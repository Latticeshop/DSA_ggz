-- 海克斯溢出节点（HextechRuneExtra）—— 讲解见 analysis/地图注释说明文档.md 附录 A.84

-- 本节点比 04_buff.lua 先加载，这里先把表建出来，下面的方法与原有方法都直接用。
HextechRune = HextechRune or {}

-- ===== 未来已到：只对符文拥有者生效的科技上限权限 =====
function HextechRune:GetRecordedFutureTechTier(rune)
    if rune == nil or rune.Effect ~= HextechRune.FutureTechRuneEffect then
        return nil
    end
    local tier = tonumber(rune.UnlockedTechTier)
    if tier == nil then
        return nil
    end
    if tier < 1 then
        tier = 1
    elseif tier > 4 then
        tier = 4
    end
    return tier
end

function HextechRune:GetPlayerBaseTechLevel(playerIndex)
    if playerIndex == nil then
        return 1
    end
    local side = nil
    if self.GetPlayerSideIndex ~= nil then
        side = self:GetPlayerSideIndex(playerIndex)
    elseif g_SeatToSide ~= nil then
        side = g_SeatToSide(playerIndex)
    end
    local level = 1
    if side ~= nil and AICOMP ~= nil and AICOMP.GetSideTechLevel ~= nil then
        level = tonumber(AICOMP.GetSideTechLevel(side)) or 1
    end
    if level < 1 then
        level = 1
    elseif level > 4 then
        level = 4
    end
    return level
end

function HextechRune:GetPlayerEffectiveTechLevel(playerIndex)
    if playerIndex == nil then
        return 1
    end
    self:EnsurePlayerRuneState(playerIndex)
    local level = self:GetPlayerBaseTechLevel(playerIndex)
    local owned = self.PlayerOwnedRunes[playerIndex]
    for i = 1, getn(owned), 1 do
        local tier = self:GetRecordedFutureTechTier(owned[i])
        if tier ~= nil and tier > level then
            level = tier
        end
    end
    if level < 1 then
        level = 1
    elseif level > 4 then
        level = 4
    end
    return level
end

function HextechRune:GetFutureTechNextTier(playerIndex)
    local level = self:GetPlayerEffectiveTechLevel(playerIndex) + 1
    if level > 4 then
        level = 4
    end
    return level
end

function HextechRune:ApplyFutureTechArrival(playerIndex, rune)
    if rune == nil or rune.Effect ~= HextechRune.FutureTechRuneEffect then
        return
    end
    -- AddOwnedRune 已先把这份（尚无 UnlockedTechTier）放进持有表，所以读到的是未加它之前的有效科技。
    rune.UnlockedTechTier = self:GetFutureTechNextTier(playerIndex)
end

function HextechRune:GetFutureTechDisplayTier(rune, playerIndex)
    local recorded = self:GetRecordedFutureTechTier(rune)
    if recorded ~= nil then
        return recorded
    end
    return self:GetFutureTechNextTier(playerIndex)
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
        if rune.Rarity == rarity and factionAllowed and not rune.Disabled
            -- 「未来已到」只在标准模式出现：死亡/缩小(死亡效果)/升本模式都不发。
            and (not rune.OnlyStandardMode or g_GameMode == 1)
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

-- 「来个好伙计」：本次候选里随机一张升一阶（白银档 → 一张黄金、黄金档 → 一张棱彩）。
function HextechRune:ApplyRuneTierLiftToOptions(playerIndex, options, rarity)
    if options == nil or rarity == nil or rarity <= 1 then
        return false
    end
    if not self:HasOwnedRuneEffect(playerIndex, "rune_tier_lift") then
        return false
    end
    local count = getn(options)
    if count < 1 then
        return false
    end
    -- 洗一个 1..count 的尝试顺序（Lua 4.0 没有 table.shuffle，手写一遍 Fisher-Yates）。
    local order = {}
    for i = 1, count, 1 do
        order[i] = i
    end
    for i = count, 2, -1 do
        local j = self:RandomIndex(i)
        local swap = order[i]
        order[i] = order[j]
        order[j] = swap
    end
    for k = 1, count, 1 do
        local optionIndex = order[k]
        local pool = self:BuildFilteredPool(playerIndex, rarity - 1)
        local replacement = nil
        local rolls = 0
        while getn(pool) > 0 and rolls < 32 do
            rolls = rolls + 1
            local pickIndex = self:RandomIndex(getn(pool))
            local candidate = pool[pickIndex]
            tremove(pool, pickIndex)
            if not self:IsRuneInCurrentOptions(options, candidate, optionIndex) then
                replacement = candidate
                break
            end
        end
        if replacement ~= nil then
            options[optionIndex] = replacement
            return true
        end
    end
    return false
end

--「重置！」潘多拉魔盒的同族（换符文），区别是**品质不变**：面板上每张符文按它自己原来的稀有度重掷
-- 连「重置！」自己也算在内（它自己是黄金 → 换出一张随机黄金）。
HextechRune.ResetRunesMaxRolls = 64

-- 从指定稀有度的池子里随机抽一张：排除重置自己，其余照正式筛池口径。
function HextechRune:PickResetRune(playerIndex, rarity)
    local pool = self:BuildFilteredPool(playerIndex, rarity)
    local candidates = {}
    local count = 0
    for i = 1, getn(pool), 1 do
        -- 重置自己已经在 NonRepeatableRuneIds 里、正常抽不到，这里双保险。
        if pool[i].Effect ~= "reset_runes" then
            count = count + 1
            candidates[count] = pool[i]
        end
    end
    if count < 1 then
        return nil
    end
    return candidates[self:RandomIndex(count)]
end

function HextechRune:ApplyResetRunes(playerIndex, rune, slotIndex)
    if self.RemoveVisibleSlotOwnedRunes == nil then
        return
    end
    if slotIndex == nil then
        slotIndex = self.CurrentGrantSlot[playerIndex]
    end
    -- 槽位不明就什么都不换（与潘多拉同一口径：只替换它所属的那一条槽位）。
    if slotIndex == nil then
        return
    end
    self:EnsureRuneSlotState(slotIndex)
    -- 先记下每张被换掉的符文自己的稀有度：换出来的张数按这张表来。
    local slotRunes = self.PlayerSlotOwnedRunes[slotIndex]
    local rarities = {}
    local convertCount = 0
    for i = 1, getn(slotRunes), 1 do
        if not self:IsPanelHiddenRune(slotRunes[i]) then
            convertCount = convertCount + 1
            rarities[convertCount] = slotRunes[i].Rarity
        end
    end
    if convertCount < 1 then
        return
    end
    -- 先作废面板可见的那几张（各自的效果/挂起次数由 DetachOwnedRune 一起清），再逐张换出同阶符文。
    self:RemoveVisibleSlotOwnedRunes(playerIndex, slotIndex)
    self.PlayerOwnedRuneIds[playerIndex][self:GetRuneOwnershipId(rune)] = true
    local granted = 0
    local rolls = 0
    while granted < convertCount and rolls < self.ResetRunesMaxRolls do
        rolls = rolls + 1
        local candidate = self:PickResetRune(playerIndex, rarities[granted + 1])
        if candidate == nil then
            -- 这一档的池子被阵营/兵种/唯一符文掏空了：跳过这一张，继续换下一档。
            rarities[granted + 1] = nil
            granted = granted + 1
        elseif self:AddOwnedRune(playerIndex, candidate, slotIndex) then
            -- 换出来的符文走完整入池 + 生效链路（赠送单位/建筑、协议、一次性技能都照常触发）。
            granted = granted + 1
            self:OnRuneChosen(playerIndex, candidate)
        end
    end
    -- 全图播报一句：换了几个。
    exAddTextToPublicBoard(Localization.get("hextech.rune.reset_runes.broadcast",
        playerIndex, granted), 10)
end

-- 「报纸壳壳」敌方指定兵种血量 -35%（HEALTH_MULT 0.65），**可重复获取**：同一兵种再拿一份就再乘一次 0.65。
if not g_HextechEnemyHealthX065Modifier then
    g_HextechEnemyHealthX065Modifier = exAttributeModifierCreate({ HEALTH_MULT = 0.65 }, 1)
end

HextechRune.NewspaperShellApplied = HextechRune.NewspaperShellApplied or {}

function HextechRune:ApplyNewspaperShell(playerIndex, rune, sourceName)
    if rune == nil or rune.UnitType == nil then
        return
    end
    local filter = self.UnitTypeFilters[rune.UnitType]
    if filter == nil then
        return
    end
    local enemySideIndex = self:GetEnemySideIndex(playerIndex)
    local effectInstanceId = "P" .. tostring(playerIndex) .. ":"
        .. self:GetRuneEffectInstanceId(rune)
    if self.NewspaperShellApplied[effectInstanceId] == nil then
        self.NewspaperShellApplied[effectInstanceId] = {}
    end
    local applied = self.NewspaperShellApplied[effectInstanceId]
    local units, count = g_SideFindObjects(enemySideIndex, nil, filter)
    for i = 1, count, 1 do
        local unit = units[i]
        local objectId = ObjectGetId(unit)
        local previous = applied[objectId]
        if not self:IsPresetMapUnit(unit)
            and (previous == nil or previous ~= unit) then
            ObjectLoadAttributeModifier(unit, g_HextechEnemyHealthX065Modifier,
                self.PersistentBuffDuration)
            applied[objectId] = unit
        end
    end
end

-- 新单位出场后补挂：与 ApplyAllBroadbandJamming 同一处调用
function HextechRune:ApplyAllNewspaperShell(sourceName)
    for playerIndex = 1, 8, 1 do
        self:EnsurePlayerRuneState(playerIndex)
        local owned = self.PlayerOwnedRunes[playerIndex]
        for runeIndex = 1, getn(owned), 1 do
            local rune = owned[runeIndex]
            if rune.Effect == "newspaper_shell" then
                self:ApplyNewspaperShell(playerIndex, rune, sourceName)
            end
        end
    end
end

-- ===== 兵临城下（棱彩 · 可重复 · 不占用购买名额）=====
function HextechRune:GrantMarketPoplarTower(playerIndex)
    if g_GetMarketTowerPos == nil then
        return nil
    end
    local playerOwn = "PlyrCivilian"
    local pos = g_GetMarketTowerPos(playerIndex, -84.5, 2900, 3018)
    if g_IsAngelSeat(playerIndex) then
        playerOwn = "PlyrCreeps"
        pos = g_GetMarketTowerPos(playerIndex, -84.5, 4150, 3018)
    end
    local id = exCreateObject({
        ObjectType = FastHash("SovietHeavyAntiAirMissileTurret"),
        TeamName = playerOwn .. "/team" .. playerOwn,
        Position = { X = pos.X, Y = pos.Y, Z = 210 },
        Angle = 0,
        Health = 9000,
    })
    if id == nil then
        return nil
    end
    local tower = GetObjectById(id)
    ObjectLoadAttributeModifier(tower, "AttributeModifier_MAP_Area_FireSpeed_Up", 999999)
    ObjectLoadAttributeModifier(tower, "AttributeModifier_JapanNanoEnhanceDroneReinforcement", 999999)
    if not g_SovietHeavyAntiAirMissileTurretRangeX15Modifier then
        g_SovietHeavyAntiAirMissileTurretRangeX15Modifier = exAttributeModifierCreate(
            { RANGE = 1.5, VISION = 1.5 }, 1)
    end
    ObjectLoadAttributeModifier(tower, g_SovietHeavyAntiAirMissileTurretRangeX15Modifier)
    BtnChoiceDialogEventFunc_FinishMarketTower(id)
    return id
end

function HextechRune:GrantCitySiegeTowers(playerIndex)
    self:GrantDefenseTower(playerIndex, "JapanPointShieldControlTower")
    self:GrantDefenseTower(playerIndex, "JapanKamikazeCommandTower")
    self:GrantMarketPoplarTower(playerIndex)
    if BtnChoiceDialogEventFunc_CreateCelestialRailgun ~= nil then
        BtnChoiceDialogEventFunc_CreateCelestialRailgun(playerIndex)
    end
    -- 埃奎斯 ×2：与安全感同一条路（左右各一个，独立台账）
    self:GrantSafetyAegisTowers(playerIndex)
end

-- ===== 以一当二：选中后弹单位卡自己挑=====
-- 与「虚幻武器」共用同一套单位卡流程（17_death_triggers.lua 的 IllusoryPending + Stage 3），
function HextechRune:BuildOneEqualsTwoTargetPool(playerIndex)
    if g_PlayerSide == nil or g_RecycleBtnsMapByFaction == nil
        or g_UnitNameToUnitIndex == nil then
        return nil
    end
    local factionPool = g_RecycleBtnsMapByFaction[g_PlayerSide[playerIndex]]
    if factionPool == nil then
        return nil
    end
    -- 与原来的随机指派同口径：替换型双向排除 + 策划禁圈 + 只留本阵营可生产单位。
    local excluded, ownedReplacement = self:GetReplacementTargetFilter(playerIndex)
    for unitType, banned in self.RuneTargetExcludedTypes do
        excluded[unitType] = true
    end
    local producible, aliasOnly = self:BuildBuyTwoGetOneTargetFilter()
    local candidates = self:CollectBuyTwoGetOneCandidates(factionPool, producible,
        aliasOnly, excluded, ownedReplacement)
    if getn(candidates) == 0 then
        -- 生产池数据缺失时退回不带白名单的那一档，保证卡面还是弹得出来。
        candidates = self:CollectBuyTwoGetOneCandidates(factionPool, nil, nil,
            excluded, ownedReplacement)
    end
    local types = {}
    for i = 1, getn(candidates), 1 do
        tinsert(types, candidates[i].Type)
    end
    return types
end

-- 选中符文后调用：延迟 3 帧弹单位卡（等符文卡面拆掉，与虚幻武器同一节奏）。
function HextechRune:StartOneEqualsTwoSelection(playerIndex, rune)
    if rune == nil then
        return false
    end
    self.IllusoryPending[playerIndex] = { Stage = 3, Rune = rune }
    SchedulerModule.delay_call(function(startPlayerIndex)
        HextechRune:ShowIllusoryCards(startPlayerIndex, 3)
    end, 3, { playerIndex })
    return true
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
    -- 未来已到：拿到那一刻把本次解锁到的科技阶数记在这份实例上（继承只带走记录，不重算）。
    if rune.Effect == HextechRune.FutureTechRuneEffect and self.ApplyFutureTechArrival ~= nil then
        self:ApplyFutureTechArrival(playerIndex, rune)
    end
    -- 战斗要塞：拿到这张就先把卡池里已有的 4 的倍数合成掉（余数保留），
    -- 之后由入池回调继续累计（实现见 05_ultimate_creature.lua 末尾）。
    if rune.Effect == "battle_fortress_merge" and self.OnBattleFortressChosen ~= nil then
        self:OnBattleFortressChosen(playerIndex)
    end
    if rune.Effect == "pandora_box" and self.ApplyPandoraBox ~= nil then
        self:ApplyPandoraBox(playerIndex, rune, slotIndex)
    end
    -- 重置！：同族的「换符文」，区别是每张按自己原来的稀有度重掷（见 04_buff.lua）。
    if rune.Effect == "reset_runes" and self.ApplyResetRunes ~= nil then
        self:ApplyResetRunes(playerIndex, rune, slotIndex)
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

-- 虎啸六合：每回合按符文持有者 UNITLIST 里的白虎数量，给该阵营总计 F 次数。
HextechRune.WhiteTigerRuneId = "gold_white_tiger_roar"
HextechRune.WhiteTigerRemainingUses = HextechRune.WhiteTigerRemainingUses or {}

function HextechRune:RefreshWhiteTigerRuneUses(sideIndex)
    if self.WhiteTigerRemainingUses == nil then
        self.WhiteTigerRemainingUses = {}
    end
    local uses = 0
    local unitIndex = nil
    if g_UnitNameToUnitIndex ~= nil then
        unitIndex = g_UnitNameToUnitIndex["CelestialAntiStructureVehicle"]
    end
    if unitIndex ~= nil and UNITCOUNT ~= nil then
        local sideSeats = self:GetSidePlayerRange(sideIndex)
        for seatPos = 1, getn(sideSeats), 1 do
            local slotIndex = sideSeats[seatPos]
            self:EnsureRuneSlotState(slotIndex)
            if self.PlayerSlotOwnedRuneIds[slotIndex][self.WhiteTigerRuneId] then
                local pool = UNITCOUNT[slotIndex]
                if pool ~= nil then
                    uses = uses + (pool[unitIndex] or 0)
                end
            end
        end
    end
    self.WhiteTigerRemainingUses[sideIndex] = uses
    return uses
end

function TrackWhiteTigerAutoQuantumBreak(id, unitReferenceName, commandName,
    powerName, waypointName)
    if not ObjectIsAlive(id) then
        return
    end
    local unit = GetObjectById(id)
    local sideIndex = 7
    if ObjectPlayerScriptName(unit) == "PlyrCreeps" then
        sideIndex = 8
    end
    local remaining = 0
    if HextechRune ~= nil and HextechRune.WhiteTigerRemainingUses ~= nil then
        remaining = HextechRune.WhiteTigerRemainingUses[sideIndex] or 0
    end
    if remaining > 0 then
        local target = ObjectGetTarget(unit)
        if target ~= nil and ObjectIsAlive(target) then
            local countdown = 0
            if exObjectGetSpecialCountDownFrame ~= nil then
                countdown = exObjectGetSpecialCountDownFrame(id, powerName) or 0
            end
            if countdown <= 0 then
                local x, y, z = ObjectGetPosition(target)
                exWaypointSetPos(waypointName, floor(x), floor(y), floor(z))
                ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY_AT_WAYPOINT",
                    unitReferenceName, commandName, waypointName)
                HextechRune.WhiteTigerRemainingUses[sideIndex] = remaining - 1
            end
        end
    end
    SchedulerModule.delay_call(TrackWhiteTigerAutoQuantumBreak,
        g_AutoAbilityTargetCheckInterval,
        {id, unitReferenceName, commandName, powerName, waypointName})
end

-- 带兵种标题拆成两行；事件卡与缩小后的总览卡都可避免标题越界。
function HextechRune:GetRuneCompactTitle(rune)
    if rune == nil then
        return ""
    end
    -- 虚幻武器的单位卡：标题就是单位名（太长时由字号分支缩小）。
    if rune.Effect == "illusory_card" then
        return rune.UnitDisplayName or ""
    end
    if rune.CompactTitleKey ~= nil then
        return Localization.get(rune.CompactTitleKey)
    end
    local name = Localization.get(rune.NameKey)
    if rune.Effect == "broadband_jamming" then
        local title = Localization.get("hextech.rune.broadband_jamming.title")
        if rune.UnitType ~= nil then
            return title .. "\n" .. self:GetRuneUnitTypeLabel(rune)
        end
        return title
    end
    if rune.UnitType ~= nil then
        if rune.UnitType2 ~= nil then
            -- 等价交换：「兵种1/」占一行、受损兵种另起一行，别合回一行
            -- （四个全角字会被卡面自动折行，断在兵种名中间）。
            return name .. "\n" .. self:GetRuneUnitTypeLabel(rune) .. "/\n"
                .. self:GetRuneUnitTypeLabel2(rune)
        end
        return name .. "\n" .. self:GetRuneUnitTypeLabel(rune)
    end
    -- 艾卡西亚的惊喜：七字太长，按「四字标题」排版拆成 艾卡西亚 / 的惊喜 两行。
    if rune.Effect == "grant_time_bomb" then
        return Localization.get("hextech.rune.icathia_surprise.title")
    end
    return name
end

function HextechRune:IsSingleLineFiveCharTitle(rune)
    if rune == nil then
        return false
    end
    -- 虚幻武器的假符文卡（标题是单位名）不参与：它的居中另有独立分支，别跟着动。
    if rune.Effect == "illusory_card" then
        return false
    end
    if self.GetRuneCompactTitle == nil or self.GetTextMaxCharacterCount == nil then
        return false
    end
    local title = self:GetRuneCompactTitle(rune)
    if title == nil then
        return false
    end
    if strfind(title, "\n") ~= nil then
        return false
    end
    return self:GetTextMaxCharacterCount(title) == 5
end

-- 标题字号随卡片尺寸同比缩放。
function HextechRune:GetRuneTitleFontSize(rune, cardSize)
    local baseSize = 16
    -- 虚幻武器的单位卡不做任何特殊化：字号与居中分档完全走符文卡那一套。
    if rune ~= nil and rune.Effect == "broadband_jamming" then
        baseSize = 12
    elseif rune ~= nil and rune.UnitType ~= nil then
        baseSize = 14
    elseif self:IsSingleLineFiveCharTitle(rune) then
        baseSize = 14
    end
    local result = floor(baseSize * cardSize / 200)
    if result < 3 then
        result = 3
    end
    return result
end
