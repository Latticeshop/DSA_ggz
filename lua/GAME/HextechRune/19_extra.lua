-- 海克斯溢出节点（HextechRuneExtra）—— 讲解见 analysis/地图注释说明文档.md 附录 A.84

-- 本节点比 04_buff.lua 先加载，这里先把表建出来，下面的探针与原有方法都直接用。
HextechRune = HextechRune or {}

-- ============================================================================
-- 性能探针（附录 A.110.4）
--
-- 目的：符文「每回合扫描 → 分配 → 挂载」这条链到底有多贵，量化后再优化。
-- 引擎没有暴露墙钟时间（全仓只有 GetFrame()，而一趟扫描是同步跑完的、帧号不变），
-- 所以这里记的是**计数器**：扫了几次对象集、遍历了几个槽、认领了几只单位、挂了几次修正器。
-- 这些数字在优化前后必须同口径可比。
--
-- 开关：HextechRune.PerfProbeOn = 0 关闭（关闭后所有探针函数第一行就返回，几乎没有开销）。
-- 输出：每趟扫描一行，写进游戏消息区（`exMessageAppendToMessageArea`），形如
--   [HPF] 第7回合固定出兵 | scan=2 slot=0 obj=41 unit=0 assign=0 rune=0 forge=0 armor=0 lookup=0 skip=1 | 累计scan=1590
-- ============================================================================
HextechRune.PerfProbeOn = 0
HextechRune.PerfCounters = {}
HextechRune.PerfTotalScan = 0
HextechRune.PerfPassTag = nil

function HextechRune:PerfReset()
    local counters = {
        scan = 0,     -- 引擎对象集扫描次数（g_SideFindObjects / ObjectFindObjects）
        slot = 0,     -- 逐个兵种槽扫描的次数（优化目标：212 → 0）
        obj = 0,      -- 扫描命中的对象个数累计
        unit = 0,     -- 本次新登记（认领）的战斗单位数
        assign = 0,   -- 交给符文挂载的 assignment 条数
        rune = 0,     -- 成功挂上的「单位×符文」次数
        forge = 0,    -- 锻造器数值挂载次数
        armor = 0,    -- 护甲换算挂载次数
        lookup = 0,   -- BuildAllBattleUnitTypeLookup 调用次数
        skip = 0,     -- B3/B4 早退次数（没有新单位、连 typeLookup 都没建）
    }
    self.PerfCounters = counters
    return counters
end

function HextechRune:PerfAdd(key, n)
    if self.PerfProbeOn ~= 1 then
        return
    end
    if self.PerfCounters[key] == nil then
        self.PerfCounters[key] = 0
    end
    self.PerfCounters[key] = self.PerfCounters[key] + (n or 1)
end

function HextechRune:PerfBeginPass(tag)
    if self.PerfProbeOn ~= 1 then
        return
    end
    self.PerfPassTag = tag
    self:PerfReset()
end

-- 一趟结束：打一行日志并把 scan 累加进总数。
function HextechRune:PerfEndPass()
    if self.PerfProbeOn ~= 1 then
        return
    end
    local c = self.PerfCounters
    self.PerfTotalScan = self.PerfTotalScan + (c.scan or 0)
    if exMessageAppendToMessageArea == nil then
        return
    end
    exMessageAppendToMessageArea(format(
        "[HPF] %s | scan=%d slot=%d obj=%d unit=%d assign=%d rune=%d forge=%d armor=%d lookup=%d skip=%d | 累计scan=%d",
        tostring(self.PerfPassTag or "?"), c.scan or 0, c.slot or 0, c.obj or 0,
        c.unit or 0, c.assign or 0, c.rune or 0, c.forge or 0, c.armor or 0,
        c.lookup or 0, c.skip or 0, self.PerfTotalScan))
    self.PerfPassTag = nil
end

-- 默认展开全部允许兵种；个别符文可用 UnitTypes 限制当前已经开放的版本。
-- 例如无限火力目前只开放飞机，以后只需扩展其 UnitTypes 即可增加其他兵种。
HextechRune = HextechRune or {}

function HextechRune:GetRuneCandidateUnitTypes(playerIndex, rune)
    if rune.UnitTypes == nil then
        return self:GetAvailableUnitTypes(playerIndex)
    end
    local result = {}
    for i = 1, getn(rune.UnitTypes), 1 do
        local unitType = rune.UnitTypes[i]
        if BanModeIsTypeEnabled(unitType) == 1 then
            tinsert(result, unitType)
        end
    end
    return result
end

function HextechRune:RandomIndex(count)
    if count <= 1 then
        return 1
    end
    local index = floor(GetRandomNumber() * count) + 1
    if index < 1 then
        index = 1
    elseif index > count then
        index = count
    end
    return index
end

-- 本槽位已经收到过几次正式符文选择（0 起算）。潘多拉魔盒这类「只在前几次出现」的符文用它筛池。
function HextechRune:GetGrantSlotFormalSelectionCount(playerIndex)
    local slotIndex = self.CurrentGrantSlot[playerIndex] or playerIndex
    return self.SlotFormalSelectionCount[slotIndex] or 0
end

function HextechRune:BuildFilteredPool(playerIndex, rarity)
    self:EnsurePlayerRuneState(playerIndex)
    local filtered = {}
    for i = 1, getn(self.RunePool), 1 do
        local rune = self.RunePool[i]
        local factionAllowed = self:IsRuneFactionAvailable(playerIndex, rune)
        if rune.Rarity == rarity and factionAllowed
            and (not rune.RequiresSea or BanModeIsTypeEnabled("navy") == 1)
            -- 通用兵种约束：只对某个兵种有效的符文（含 grant_* 直接生成单位的），该兵种被禁
            -- 时就不入池 —— 赠送路径不过出兵函数，漏声明会绕过整套禁用判定（见 §4.5.1）。
            and (rune.RequiresType == nil or BanModeIsTypeEnabled(rune.RequiresType) == 1)
            -- 「多兵种任一可用即可」的符文（例如鸡汤来咯对载具或海军都生效）：
            -- 列出的兵种全被禁才不入池。
            and (rune.RequiresAnyType == nil
                or BanModeTypesAllBanned == nil
                or BanModeTypesAllBanned(rune.RequiresAnyType) ~= 1)
            -- 元神互锁要从可用兵种里随机抽两个配成同步组，凑不出两个时整张不发
            -- （禁用页最多同时禁 3 项，禁到 3 项就只剩一个兵种，这张牌等于空牌）。
            and (not rune.RequireTwoUnitTypes
                or getn(self:GetAvailableUnitTypes(playerIndex)) >= 2)
            and (not rune.ExcludeInShrinkMode or g_EnableShrinkMode ~= 1)
            -- 本场已无下一次正式事件时，这类「只对下一次起作用」的符文不发。
            and (not rune.ExcludeOnLastFormalRound or self:HasNextFormalEvent())
            -- 玩家的第一次正式选择里，这类「前期过强 / 依赖已有单位池」的符文不发（与回合数无关）。
            and (not rune.ExcludeOnFirstFormalSelection
                or not self:IsFirstFormalSelection(playerIndex))
            -- 「只在前面几次正式选择出现」的符文（潘多拉魔盒只给第 2、3 次，避免开局换掉整池）。
            and (rune.ExcludeFromFormalSelectionCount == nil
                or self:GetGrantSlotFormalSelectionCount(playerIndex)
                    < rune.ExcludeFromFormalSelectionCount)
            -- 与已持有的符文互斥时同样不发（顺手的事 × 赌怪，避免单人整局超过 5 张）。
            and not self:IsRuneExclusiveBlocked(playerIndex, rune)
            -- 资金门槛：判的是**抽卡这一刻**的现金（潘多拉魔盒要求 ≥ 5000），不够就整张不进池。
            and (rune.RequiresPlayerMoney == nil
                or (self.GetPlayerCurrentMoney ~= nil
                    and self:GetPlayerCurrentMoney(playerIndex) >= rune.RequiresPlayerMoney)) then
            if rune.NeedsUnitTypePair then
                -- 等价交换这一类：兵种对在候选里定死，一次事件只出 1 个候选，
                -- 不像普通兵种符文那样把每个兵种各展开一份（否则会霸占整个棱彩池）。
                local candidate = self:CreateRuneCandidateForPlayer(playerIndex, rune, nil)
                if candidate ~= nil and candidate.UnitType2 ~= nil
                    and self:IsRuneCandidateAvailable(playerIndex, candidate) then
                    tinsert(filtered, candidate)
                end
            elseif rune.NeedsUnitType then
                local availableTypes = self:GetRuneCandidateUnitTypes(playerIndex, rune)
                for typeIndex = 1, getn(availableTypes), 1 do
                    local candidate = self:CreateRuneCandidateForPlayer(playerIndex, rune,
                        availableTypes[typeIndex])
                    if self:IsRuneCandidateAvailable(playerIndex, candidate) then
                        tinsert(filtered, candidate)
                    end
                end
            else
                local candidate = self:CreateRuneCandidateForPlayer(playerIndex, rune, nil)
                if candidate ~= nil and self:IsRuneCandidateAvailable(playerIndex, candidate) then
                    tinsert(filtered, candidate)
                end
            end
        end
    end
    return filtered
end

-- 某玩家是否持有指定 Effect 的符文。
function HextechRune:HasOwnedRuneEffect(playerIndex, effect)
    if effect == nil then
        return false
    end
    self:EnsurePlayerRuneState(playerIndex)
    local owned = self.PlayerOwnedRunes[playerIndex]
    for i = 1, getn(owned), 1 do
        if owned[i].Effect == effect then
            return true
        end
    end
    return false
end

-- 这次选择摆几张候选：默认 3 张；持有精挑细选就摆 4 张（每人一份，不叠加）。
function HextechRune:GetRuneOptionDrawCount(playerIndex)
    if self:HasOwnedRuneEffect(playerIndex, "extra_rune_option") then
        return self.MaxOptionsPerPlayer or 4
    end
    return 3
end

function HextechRune:PickThreeRunes(playerIndex, rarity)
    local pool = self:BuildFilteredPool(playerIndex, rarity)
    -- 不足目标张数时按实际张数发（有几张展示几张），只有 0 张才放弃本次事件。
    if getn(pool) < 1 then
        return nil
    end
    local picked = {}
    local drawCount = getn(pool)
    local drawLimit = self:GetRuneOptionDrawCount(playerIndex)
    if drawCount > drawLimit then
        drawCount = drawLimit
    end
    for i = 1, drawCount, 1 do
        -- 互斥剔除可能把池子清空，抽到一半没牌了就按实际张数发。
        if getn(pool) < 1 then
            break
        end
        local poolIndex = self:RandomIndex(getn(pool))
        local chosen = pool[poolIndex]
        tinsert(picked, chosen)
        tremove(pool, poolIndex)
        -- 互斥的两张（例如共用 K 键的湮灭炸弹与视距打击）不进同一批候选：
        local dropIndex = getn(pool)
        while dropIndex >= 1 do
            if self:IsRunePairExclusive(chosen, pool[dropIndex]) then
                tremove(pool, dropIndex)
            end
            dropIndex = dropIndex - 1
        end
    end
    return picked
end

-- 遭遇战电脑不操作符文选择界面，直接从自身筛选后的同阶池中等概率抽取一个。
-- 与真人三选一使用同一套阵营、禁海、兵种版本和不可重复规则。
function HextechRune:PickOneRune(playerIndex, rarity)
    local pool = self:BuildFilteredPool(playerIndex, rarity)
    if getn(pool) < 1 then
        return nil
    end
    return pool[self:RandomIndex(getn(pool))]
end

function HextechRune:AddOwnedRune(playerIndex, rune, slotIndex)
    -- 槽位展示数据：正常选择时槽位就是玩家自己；退出继承后的额外选择由调用方传 slotIndex。
    if slotIndex == nil then
        slotIndex = self.CurrentGrantSlot[playerIndex]
    end
    if slotIndex == nil then
        slotIndex = playerIndex
    end
    self:EnsurePlayerRuneState(playerIndex)
    -- 必须在写入聚合表之前初始化槽位，否则会把刚加的这一条再复制一次。
    self:EnsureRuneSlotState(slotIndex)
    local ownershipId = self:GetRuneOwnershipId(rune)
    if self:IsRuneNonRepeatable(rune)
        and self.PlayerOwnedRuneIds[playerIndex][ownershipId] then
        return false
    end
    local ownedCount = (self.PlayerOwnedRuneCounts[playerIndex][ownershipId] or 0) + 1
    self.PlayerOwnedRuneCounts[playerIndex][ownershipId] = ownedCount
    self.PlayerOwnedRuneIds[playerIndex][ownershipId] = true
    rune.OwnedInstanceId = ownershipId .. "#" .. tostring(ownedCount)
    -- 席位归属：同名多份按「席内相加、跨席取最大」统计（见附录 A.59）。
    rune.OwnedSlotIndex = slotIndex
    tinsert(self.PlayerOwnedRunes[playerIndex], rune)
    tinsert(self.PlayerSlotOwnedRunes[slotIndex], rune)
    self.PlayerSlotOwnedRuneIds[slotIndex][ownershipId] = true
    -- B7（附录 A.111.12）：新符文可能改变认领配额，把「本回合没人配得上」的跳过表清空。
    self.AssignmentSkipIds = {}
    -- 战斗要塞：拿到这张就先把卡池里已有的 4 的倍数合成掉（余数保留），
    -- 之后由入池回调继续累计（实现见 05_ultimate_creature.lua 末尾）。
    if rune.Effect == "battle_fortress_merge" and self.OnBattleFortressChosen ~= nil then
        self:OnBattleFortressChosen(playerIndex)
    end
    if rune.Effect == "pandora_box" and self.ApplyPandoraBox ~= nil then
        self:ApplyPandoraBox(playerIndex, rune, slotIndex)
    end
    -- 这张符文没有选卡步骤，所以拿到就装钩子并立刻补一次，实现见 17_death_triggers.lua。
    if rune.Effect == "one_equals_two" then
        if self.EnsureIllusoryRoundHook ~= nil then
            self:EnsureIllusoryRoundHook()
        end
        if self.RefreshIllusoryBindings ~= nil then
            self:RefreshIllusoryBindings()
        end
    end
    return true
end

-- 退出继承：把一条符文并进继承者的“效果聚合”，槽位展示列表保持原样。
function HextechRune:TransferOwnedRuneToPlayer(playerIndex, rune)
    self:EnsurePlayerRuneState(playerIndex)
    local ownershipId = self:GetRuneOwnershipId(rune)
    local ownedCount = (self.PlayerOwnedRuneCounts[playerIndex][ownershipId] or 0) + 1
    self.PlayerOwnedRuneCounts[playerIndex][ownershipId] = ownedCount
    self.PlayerOwnedRuneIds[playerIndex][ownershipId] = true
    -- 用继承者名下的新序号，避免与继承者已有的同 ID 副本撞实例 ID 而少叠一层。
    rune.OwnedInstanceId = ownershipId .. "#" .. tostring(ownedCount)
    tinsert(self.PlayerOwnedRunes[playerIndex], rune)
    -- B7（附录 A.111.12）：新符文可能改变认领配额，把「本回合没人配得上」的跳过表清空。
    self.AssignmentSkipIds = {}
end

HextechRune.RoundSlots = HextechRune.RoundSlots or {}

function HextechRune:GetBattleRoundIndex()
    return tonumber(exCounterGetByName("lvc")) or 0
end

-- 该玩家本回合的名额是否已被占用。名额上的单位已经死了就当场收回，避免新单位拿不到。
function HextechRune:IsRoundSlotTaken(playerIndex, slotName)
    local slot = self.RoundSlots[playerIndex]
    if slot == nil or slot.Name ~= slotName then
        return false
    end
    if slot.Round ~= self:GetBattleRoundIndex() then
        return false
    end
    local unit = GetObjectById(slot.ObjectId)
    if unit == nil or not ObjectIsAlive(unit) then
        self.RoundSlots[playerIndex] = nil
        return false
    end
    return true
end

function HextechRune:MarkRoundSlot(playerIndex, slotName, unit)
    if playerIndex == nil or unit == nil then
        return
    end
    self.RoundSlots[playerIndex] = {
        Name = slotName,
        Round = self:GetBattleRoundIndex(),
        ObjectId = ObjectGetId(unit)
    }
end

-- 符文条目与互斥判定留在这里，效果层不再往这个节点里加。

-- 开发测试用：按 Id 直接取符文池里的原始模板，绕过筛池（发版前与 02_event.lua 的
-- ShowOpeningTestEvent 一并删除，见 analysis/自走棋海克斯系统/hextech_dev_test_backup.md）。
function HextechRune:FindRuneById(runeId)
    for i = 1, getn(self.RunePool), 1 do
        if self.RunePool[i].Id == runeId then
            return self.RunePool[i]
        end
    end
    return nil
end

HextechRune.OpeningTestUnitTypes = {
    gold_ragnarok = "aircraft",
    -- 上一轮用过的留档：prismatic_scope = "vehicle"（己方载具射程 +50%）。
}

-- 取测试卡兵种：表里登记了就用登记值（该兵种被禁时自动跳过），没登记就在当前可抽兵种里随机一个。
function HextechRune:GetOpeningTestUnitType(playerIndex, template)
    if template == nil then
        return nil
    end
    local fixed = nil
    if self.OpeningTestUnitTypes ~= nil then
        fixed = self.OpeningTestUnitTypes[template.Id]
    end
    local types = self:GetRuneCandidateUnitTypes(playerIndex, template)
    if getn(types) <= 0 then
        return fixed
    end
    for i = 1, getn(types), 1 do
        if fixed ~= nil and types[i] == fixed then
            return fixed
        end
    end
    return types[self:RandomIndex(getn(types))]
end

-- ===== 棱彩·超时空突袭：符文专属的 K 键技能 =====
-- 与按钮**完全独立**：不读 g_AlliedSuperWeaponBuilt，也不碰按钮的那几张冷却表，各算各的。
HextechRune.ChronoRaidCooldownRounds = 3
g_HextechChronoRaidCooldown = g_HextechChronoRaidCooldown or { 0, 0, 0, 0, 0, 0, 0, 0 }
g_HextechChronoRaidUsedThisRound = g_HextechChronoRaidUsedThisRound or {}
HextechRune.ChronoRaidHintTextIndexBase = 940
HextechRune.ChronoRaidHintCenterX = 683
HextechRune.ChronoRaidHintY = 104
HextechRune.ChronoRaidHintFontSize = 16

function HextechRune:HasChronoRaidRune(playerIndex)
    if playerIndex == nil then
        return false
    end
    self:EnsurePlayerRuneState(playerIndex)
    local owned = self.PlayerOwnedRunes[playerIndex]
    for i = 1, getn(owned), 1 do
        if owned[i].Effect == "grant_chrono_raid" then
            return true
        end
    end
    return false
end

function HextechRune:GetChronoRaidCooldown(playerIndex)
    return g_HextechChronoRaidCooldown[playerIndex] or 0
end

function HextechRune:HideChronoRaidHint(playerIndex)
    exCustomTextUpdateVisibilityForPlayer("Player_" .. playerIndex,
        self.ChronoRaidHintTextIndexBase + playerIndex, 0)
end

-- 提示文本只在「有这张符文 + 本回合没放过 + 冷却已好」时挂出来。先隐藏再按需重建，
-- 左边界每次都按 GetCenteredTextLeftX 现算，字数变了是整行居中改宽度，不会横向跳。
function HextechRune:RefreshChronoRaidHint(playerIndex)
    local playerName = "Player_" .. playerIndex
    local textIndex = self.ChronoRaidHintTextIndexBase + playerIndex
    exCustomTextUpdateVisibilityForPlayer(playerName, textIndex, 0)
    if not self:HasChronoRaidRune(playerIndex) then
        return
    end
    if g_HextechChronoRaidUsedThisRound[playerIndex] then
        return
    end
    if self:GetChronoRaidCooldown(playerIndex) > 0 then
        return
    end
    local hint = Localization.get("hextech.chrono_raid.hotkey_hint")
    exCreateCustomTextForPlayer(playerName, {
        Index = textIndex,
        Content = hint,
        X = self:GetCenteredTextLeftX(self.ChronoRaidHintCenterX, hint,
            self.ChronoRaidHintFontSize),
        Y = self.ChronoRaidHintY,
        Color = 16777215,
        Size = self.ChronoRaidHintFontSize,
        AlignX = "left",
        AlignY = "top",
    })
end

function HextechRune:OnChronoRaidChosen(playerIndex)
    self:RefreshChronoRaidHint(playerIndex)
end

-- 放一次：先落状态（本回合已用 + 冷却 + 摘提示），再播报 + 开侧脚本。
function HextechRune:DeployChronoRaid(playerIndex)
    if playerIndex == nil then
        return false
    end
    if not self:HasChronoRaidRune(playerIndex) then
        return false
    end
    if g_HextechChronoRaidUsedThisRound[playerIndex] then
        return false
    end
    if self:GetChronoRaidCooldown(playerIndex) > 0 then
        return false
    end
    -- 状态先落地：这一步之后，同一帧里再进几次热键回调都只会看到「已用 + 冷却中」。
    g_HextechChronoRaidUsedThisRound[playerIndex] = true
    g_HextechChronoRaidCooldown[playerIndex] = self.ChronoRaidCooldownRounds
    self:HideChronoRaidHint(playerIndex)
    local sideName = Localization.get("side.devil")
    local sideScript = "PlyrCivilian/devilASuper"
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        sideScript = "PlyrCreeps/angelASuper"
    end
    exMessageAppendToMessageArea(
        Localization.get("center_top.used.temporal_raid", sideName, playerIndex))
    ExecuteAction("PLAY_SOUND_EFFECT", "ALL_Chronosphere_Die")
    exEnableWBScript(sideScript)
    return true
end

function HextechRune:HandleChronoRaidHotKey(playerName)
    for playerIndex = 1, 8, 1 do
        if playerName == "Player_" .. playerIndex then
            return self:DeployChronoRaid(playerIndex)
        end
    end
    return false
end

-- 回合开始：先清「本回合已用」，再冷却 -1，好了就把提示重新挂出来（与视距打击同一时机）。
function HextechRune:OnChronoRaidRoundBegin(round)
    for playerIndex = 1, 8, 1 do
        g_HextechChronoRaidUsedThisRound[playerIndex] = nil
        local cooldown = g_HextechChronoRaidCooldown[playerIndex] or 0
        if cooldown > 0 then
            g_HextechChronoRaidCooldown[playerIndex] = cooldown - 1
        end
        self:RefreshChronoRaidHint(playerIndex)
    end
end

-- 继承：冷却跟着走（谁手上有这张符文的冷却听谁的），提示按新座位重挂。
function HextechRune:TransferChronoRaidCooldown(fromIndex, toIndex)
    if fromIndex == nil or toIndex == nil then
        return
    end
    g_HextechChronoRaidCooldown[toIndex] = g_HextechChronoRaidCooldown[fromIndex] or 0
    g_HextechChronoRaidCooldown[fromIndex] = 0
    self:HideChronoRaidHint(fromIndex)
    self:RefreshChronoRaidHint(toIndex)
end

