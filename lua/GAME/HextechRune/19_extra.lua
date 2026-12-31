-- 海克斯溢出节点（HextechRuneExtra）—— 讲解见 analysis/地图注释说明文档.md 附录 A.84

-- 本节点比 04_buff.lua 先加载，这里先把表建出来，下面的方法与原有方法都直接用。
HextechRune = HextechRune or {}

-- ===== 未来已到：按基础科技 + 持有份数领先，上限 T4 =====
function HextechRune:GetFutureTechCopyCount(playerIndex)
    if playerIndex == nil then
        return 0
    end
    self:EnsurePlayerRuneState(playerIndex)
    local count = 0
    local owned = self.PlayerOwnedRunes[playerIndex]
    for i = 1, getn(owned), 1 do
        if owned[i].Effect == HextechRune.FutureTechRuneEffect then
            count = count + 1
        end
    end
    return count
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
    local level = self:GetPlayerBaseTechLevel(playerIndex)
        + self:GetFutureTechCopyCount(playerIndex)
    if level < 1 then
        level = 1
    elseif level > 4 then
        level = 4
    end
    return level
end

-- 把「未来已到」的科技上限落到该席位真实的建造许可上：
function HextechRune:EnableFutureTechUnlockScripts(playerIndex, targetTier)
    if playerIndex == nil or targetTier == nil then
        return false
    end
    targetTier = tonumber(targetTier) or 1
    if targetTier < 2 then
        return false
    end
    if targetTier > 4 then
        targetTier = 4
    end
    local playerName = "Player_" .. playerIndex
    for tier = 1, targetTier - 1, 1 do
        exEnableWBScript(playerName .. "/UNLOCK" .. tier .. "__" .. playerIndex)
    end
    -- 推塔解锁的同款收尾：抽卡模式的按钮可造性由余额统一重套，科技放开后要重算一次。
    if PureDrawReapplyPlayerQuota ~= nil then
        PureDrawReapplyPlayerQuota(playerIndex)
    end
    return true
end

HextechRune.FutureTechUnlockedTier = HextechRune.FutureTechUnlockedTier or {}
HextechRune.FutureTechSyncIntervalFrames = 15
HextechRune.FutureTechSyncNextFrame = HextechRune.FutureTechSyncNextFrame or 0

function HextechRune:SyncFutureTechUnlockScripts(playerIndex)
    if playerIndex == nil or self:GetFutureTechCopyCount(playerIndex) <= 0 then
        return false
    end
    local targetTier = self:GetPlayerEffectiveTechLevel(playerIndex)
    local openedTier = self.FutureTechUnlockedTier[playerIndex] or 1
    if targetTier <= openedTier then
        return false
    end
    if not self:EnableFutureTechUnlockScripts(playerIndex, targetTier) then
        return false
    end
    self.FutureTechUnlockedTier[playerIndex] = targetTier
    return true
end

function HextechRune:TickFutureTechSync()
    local frame = GetFrame()
    if frame < (self.FutureTechSyncNextFrame or 0) then
        return
    end
    self.FutureTechSyncNextFrame = frame + self.FutureTechSyncIntervalFrames
    for playerIndex = 1, 8, 1 do
        if self:GetFutureTechCopyCount(playerIndex) > 0 then
            self:SyncFutureTechUnlockScripts(playerIndex)
        end
    end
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

-- 退出继承时已经展开的候选页：按原候选直接恢复，不重新筛池，
-- 也不再触发准备背包/来个好伙计等展开瞬间的效果。
function HextechRune:ShowStoredRuneOptionsForPlayer(playerIndex, event)
    local options = event.Options
    if options == nil or getn(options) < 1 then
        return false
    end
    local slotIndex = event.Slot or playerIndex
    self.CurrentGrantSlot[playerIndex] = slotIndex
    self.PlayerOptionSlot[playerIndex] = slotIndex
    self.PlayerOptionRarity[playerIndex] = event.Rarity
    self.PlayerOptions[playerIndex] = options
    self.PlayerOptionCount[playerIndex] = getn(options)
    -- 重随状态随这一页一起继承，不重置成新的一页。
    self.PlayerRerollUsed[playerIndex] = event.RerollUsed
    self.PlayerRerollUsedOptions[playerIndex] = event.RerollUsedOptions
    self.PlayerRerollHistory[playerIndex] = event.RerollHistory
    -- 顺手的事仍按“下一次选择”计数；此时和普通展开页一样只挂上机会，点击才扣。
    if (self.PendingExtraRunePick[playerIndex] or 0) > 0 and getn(options) >= 2 then
        self.PlayerExtraPickRemaining[playerIndex] = 1
        exAddTextToPublicBoard(Localization.get("hextech.easy_does_it.broadcast",
            playerIndex), 10)
    else
        self.PlayerExtraPickRemaining[playerIndex] = nil
    end
    for i = 1, getn(options), 1 do
        local rune = options[i]
        local cardRarity = rune.Rarity or event.Rarity
        self:CreateOptionBox(playerIndex, i, cardRarity,
            self.RarityFrameImageIds[cardRarity], rune)
        self:CreateRerollButton(playerIndex, i)
    end
    self.PlayerSelectionVisible[playerIndex] = true
    self:HideSelectionHint(playerIndex)
    if CenterTopBtnFunc_BlinkHextechPanelButton ~= nil then
        CenterTopBtnFunc_BlinkHextechPanelButton(playerIndex)
    end
    return true
end

-- 本槽位已经收到过几次正式符文选择（0 起算）。潘多拉魔盒这类「只在前几次出现」的符文用它筛池。
function HextechRune:GetGrantSlotFormalSelectionCount(playerIndex)
    local slotIndex = self.CurrentGrantSlot[playerIndex] or playerIndex
    return self.SlotFormalSelectionCount[slotIndex] or 0
end

-- 统一存款门槛：MoneyGates[当前选择序号] 优先，其次 MoneyGates.Default；
-- NeedsUnitType 符文可用 MoneyGatesByUnitType[兵种] 覆盖该分支；旧字段兼容兜底。
function HextechRune:GetRuneMoneyRequirement(rune, playerIndex, unitType)
    if rune == nil or playerIndex == nil then
        return 0
    end
    local gates = rune.MoneyGates
    if unitType ~= nil and rune.MoneyGatesByUnitType ~= nil then
        local branchGates = rune.MoneyGatesByUnitType[unitType]
        if branchGates ~= nil then
            gates = branchGates
        end
    end
    if gates ~= nil then
        local selectionIndex = self:GetGrantSlotFormalSelectionCount(playerIndex) + 1
        local required = gates[selectionIndex]
        if required == nil then
            required = gates.Default
        end
        return tonumber(required) or 0
    end
    return tonumber(rune.RequiresPlayerMoney) or 0
end

function HextechRune:HasEnoughMoneyForRune(rune, playerIndex, unitType)
    local requiredMoney = self:GetRuneMoneyRequirement(rune, playerIndex, unitType)
    if requiredMoney <= 0 then
        return true
    end
    return self.GetPlayerCurrentMoney ~= nil
        and self:GetPlayerCurrentMoney(playerIndex) >= requiredMoney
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
            -- 「多兵种任一可用即可」的符文（例如鸡汤来咯按引擎载具标签生效）：列出的兵种全被禁才不入池。
            and (rune.RequiresAnyType == nil
                or BanModeTypesAllBanned == nil
                or BanModeTypesAllBanned(rune.RequiresAnyType) ~= 1)
            -- 与技能组按钮联动的符文（如「终极刷新」）：本场禁用技能组时不入池，免得发到空牌。
            and (not rune.RequiresSkillGroup
                or g_PreselectedSkillIndices == nil
                or g_PreselectedSkillIndices.IsDisabled ~= true)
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
            -- 「只在前面几次正式选择出现」的通用限制（当前实际靠存款门槛控制，字段保留备用）。
            and (rune.ExcludeFromFormalSelectionCount == nil
                or self:GetGrantSlotFormalSelectionCount(playerIndex)
                    < rune.ExcludeFromFormalSelectionCount)
            -- 与已持有的符文互斥时同样不发（顺手的事 × 赌怪，避免单人整局超过 5 张）。
            and not self:IsRuneExclusiveBlocked(playerIndex, rune) then
            if rune.NeedsUnitTypePair then
                -- 等价交换这一类：兵种对在候选里定死，一次事件只出 1 个候选，
                -- 不像普通兵种符文那样把每个兵种各展开一份（否则会霸占整个棱彩池）。
                local candidate = self:CreateRuneCandidateForPlayer(playerIndex, rune, nil)
                if candidate ~= nil and candidate.UnitType2 ~= nil
                    and self:IsRuneCandidateAvailable(playerIndex, candidate)
                    and self:HasEnoughMoneyForRune(rune, playerIndex) then
                    tinsert(filtered, candidate)
                end
            elseif rune.NeedsUnitType then
                local availableTypes = self:GetRuneCandidateUnitTypes(playerIndex, rune)
                for typeIndex = 1, getn(availableTypes), 1 do
                    local unitType = availableTypes[typeIndex]
                    local candidate = self:CreateRuneCandidateForPlayer(playerIndex, rune,
                        unitType)
                    if self:IsRuneCandidateAvailable(playerIndex, candidate)
                        and self:HasEnoughMoneyForRune(rune, playerIndex, unitType) then
                        tinsert(filtered, candidate)
                    end
                end
            else
                local candidate = self:CreateRuneCandidateForPlayer(playerIndex, rune, nil)
                if candidate ~= nil and self:IsRuneCandidateAvailable(playerIndex, candidate)
                    and self:HasEnoughMoneyForRune(rune, playerIndex) then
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

-- 「来个好伙计」：符文候选里随机一张升一阶（白银档 → 一张黄金、黄金档 → 一张棱彩）。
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

-- 「来个好伙计」：本页随机一项锻造器升一档，保留原类型并把数值换到高一档。
function g_ForgeApplyRuneTierLift(playerIndex, options, rarity)
    if options == nil or rarity == nil or rarity <= 1 then
        return false
    end
    if HextechRune == nil or HextechRune.HasOwnedRuneEffect == nil
        or not HextechRune:HasOwnedRuneEffect(playerIndex, "rune_tier_lift") then
        return false
    end
    local higherStats = g_ForgeStatTable[rarity - 1]
    if higherStats == nil then
        return false
    end
    local count = getn(options)
    local order = {}
    for i = 1, count, 1 do
        order[i] = i
    end
    for i = count, 2, -1 do
        local j = HextechRune:RandomIndex(i)
        local swap = order[i]
        order[i] = order[j]
        order[j] = swap
    end
    for k = 1, count, 1 do
        local option = options[order[k]]
        if option ~= nil and option.Kind ~= nil then
            local canUpgrade = false
            if option.Kind == "unit" then
                canUpgrade = true
            elseif option.Kind ~= "power" and (higherStats[option.Kind] or 0) > 0 then
                canUpgrade = true
            end
            if canUpgrade then
                option.Rarity = rarity - 1
                return true
            end
        end
    end
    return false
end

-- 锻造器后期数值：第23回合起指定数值项基数翻倍，之后每10回合再翻倍。
g_ForgeLateScaleStartRound = 23
g_ForgeLateScaleInterval = 10

function g_ForgeGetLateMultiplier(round)
    round = tonumber(round)
    if round == nil then
        round = tonumber(exCounterGetByName("lvc")) or 0
    end
    if round < g_ForgeLateScaleStartRound then
        return 1
    end
    return floor(2 ^ (floor((round - g_ForgeLateScaleStartRound)
        / g_ForgeLateScaleInterval) + 1))
end

-- 第 23 回合起每 10 回合倍率翻一次，翻倍当回合给全场播报一条。
g_ForgeLateScaleAnnouncedRound = g_ForgeLateScaleAnnouncedRound or nil

function g_ForgeAnnounceLateScale(round)
    round = tonumber(round)
    if round == nil then
        round = tonumber(exCounterGetByName("lvc")) or 0
    end
    if g_EnableHextechRune ~= 1 then
        return
    end
    if round < g_ForgeLateScaleStartRound then
        return
    end
    if mod(round - g_ForgeLateScaleStartRound, g_ForgeLateScaleInterval) ~= 0 then
        return
    end
    if g_ForgeLateScaleAnnouncedRound == round then
        return
    end
    g_ForgeLateScaleAnnouncedRound = round
    exAddTextToPublicBoard(Localization.get("market.forge.late_scale.broadcast"), 10)
end

function g_ForgeScaleValue(value, kind, lateScale)
    if value == nil then
        return 0
    end
    local result = value / g_ForgeModeMultiplier()
    if kind == "dmg" or kind == "as" or kind == "rng" then
        if lateScale == nil then
            lateScale = g_ForgeGetLateMultiplier()
        end
        result = result * lateScale
    end
    return result
end

function g_ForgeGetPowerGain(option, rarity)
    local stats = g_ForgeStatTable[rarity]
    local base = 1
    if stats ~= nil and stats.power ~= nil then
        base = stats.power
    end
    local lateScale = nil
    if option ~= nil then
        lateScale = option.LateMultiplier
    end
    if lateScale == nil then
        lateScale = g_ForgeGetLateMultiplier()
    end
    return base * lateScale
end

function g_ForgeGetIconId(rarity)
    if rarity == 1 then
        return g_HextechForgePrismaticId
    elseif rarity == 2 then
        return g_HextechForgeGoldId
    end
    return g_HextechForgeSilverId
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

-- 「报纸壳壳」敌方指定兵种血量 -25%（HEALTH_MULT 0.75），**可重复获取**：同一兵种再拿一份就再乘一次 0.75。
if not g_HextechEnemyHealthX075Modifier then
    g_HextechEnemyHealthX075Modifier = exAttributeModifierCreate({ HEALTH_MULT = 0.75 }, 1)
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
            ObjectLoadAttributeModifier(unit, g_HextechEnemyHealthX075Modifier,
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
    -- 未来已到：拿一份就多领先一阶；基础科技之后变化由 TickFutureTechSync 追平。
    if rune.Effect == HextechRune.FutureTechRuneEffect then
        self:SyncFutureTechUnlockScripts(playerIndex)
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
    -- 未来已到：继承后按新持有者的基础科技与份数重新计算，并补上解锁脚本。
    if rune.Effect == HextechRune.FutureTechRuneEffect then
        self:SyncFutureTechUnlockScripts(playerIndex)
    end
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
HextechRune.WhiteTigerAutoUnits = HextechRune.WhiteTigerAutoUnits or {}
HextechRune.WhiteTigerAutoPending = HextechRune.WhiteTigerAutoPending or {}
HextechRune.WhiteTigerAutoBlockedUntil = HextechRune.WhiteTigerAutoBlockedUntil or {}
HextechRune.WhiteTigerAutoTickerStarted = HextechRune.WhiteTigerAutoTickerStarted or {}
g_WhiteTigerAutoCastTimeoutFrames = 30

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
    -- 新一轮清掉上一轮未确认的释放尝试，避免跨回合误扣或误等。
    self.WhiteTigerAutoPending[sideIndex] = nil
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
    local list = HextechRune.WhiteTigerAutoUnits[sideIndex]
    if list == nil then
        list = {}
        HextechRune.WhiteTigerAutoUnits[sideIndex] = list
    end
    local found = false
    for i = 1, getn(list), 1 do
        if list[i].Id == id then
            found = true
            break
        end
    end
    if not found then
        tinsert(list, {
            Id = id,
            Ref = unitReferenceName,
            Command = commandName,
            Power = powerName,
            Waypoint = waypointName,
        })
    end
    if HextechRune.WhiteTigerAutoTickerStarted[sideIndex] ~= true then
        HextechRune.WhiteTigerAutoTickerStarted[sideIndex] = true
        SchedulerModule.delay_call(TickWhiteTigerAutoQuantumBreak,
            g_AutoAbilityTargetCheckInterval, { sideIndex })
    end
end

-- 只监控是否真正释放：释放成功（技能进入冷却）才扣 1 次；超时未释放不扣次数，
-- 拉黑该白虎一小段时间并转去找其它可用白虎。不清除引擎单位冷却。
function TickWhiteTigerAutoQuantumBreak(sideIndex)
    local list = HextechRune.WhiteTigerAutoUnits[sideIndex]
    if list == nil then
        list = {}
        HextechRune.WhiteTigerAutoUnits[sideIndex] = list
    end
    local alive = {}
    for i = 1, getn(list), 1 do
        if ObjectIsAlive(list[i].Id) then
            tinsert(alive, list[i])
        end
    end
    HextechRune.WhiteTigerAutoUnits[sideIndex] = alive
    if getn(alive) < 1 then
        HextechRune.WhiteTigerAutoTickerStarted[sideIndex] = false
        return
    end
    local remaining = 0
    if HextechRune ~= nil and HextechRune.WhiteTigerRemainingUses ~= nil then
        remaining = HextechRune.WhiteTigerRemainingUses[sideIndex] or 0
    end
    if remaining > 0 then
        local pending = HextechRune.WhiteTigerAutoPending[sideIndex]
        if pending ~= nil then
            if not ObjectIsAlive(pending.UnitId) then
                HextechRune.WhiteTigerAutoPending[sideIndex] = nil
            else
                local countdown = 0
                if exObjectGetSpecialCountDownFrame ~= nil then
                    countdown = exObjectGetSpecialCountDownFrame(pending.UnitId,
                        pending.Power) or 0
                end
                if countdown > 0 then
                    -- 确认已释放：只扣 1 次。
                    HextechRune.WhiteTigerRemainingUses[sideIndex] = remaining - 1
                    HextechRune.WhiteTigerAutoPending[sideIndex] = nil
                elseif GetFrame() - pending.StartFrame >= g_WhiteTigerAutoCastTimeoutFrames then
                    -- 超时仍未释放：不扣次数，改找其它可用白虎。
                    HextechRune.WhiteTigerAutoBlockedUntil[pending.UnitId] =
                        GetFrame() + g_WhiteTigerAutoCastTimeoutFrames
                    HextechRune.WhiteTigerAutoPending[sideIndex] = nil
                end
            end
        else
            local frame = GetFrame()
            for i = 1, getn(alive), 1 do
                local entry = alive[i]
                local blockedUntil = HextechRune.WhiteTigerAutoBlockedUntil[entry.Id] or 0
                if blockedUntil <= frame then
                    local unit = GetObjectById(entry.Id)
                    if unit ~= nil and ObjectIsAlive(entry.Id) then
                        local target = ObjectGetTarget(unit)
                        if target ~= nil and ObjectIsAlive(target) then
                            local countdown = 0
                            if exObjectGetSpecialCountDownFrame ~= nil then
                                countdown = exObjectGetSpecialCountDownFrame(entry.Id,
                                    entry.Power) or 0
                            end
                            if countdown <= 0 then
                                local x, y, z = ObjectGetPosition(target)
                                exWaypointSetPos(entry.Waypoint, floor(x), floor(y), floor(z))
                                ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY_AT_WAYPOINT",
                                    entry.Ref, entry.Command, entry.Waypoint)
                                HextechRune.WhiteTigerAutoPending[sideIndex] = {
                                    UnitId = entry.Id,
                                    Power = entry.Power,
                                    StartFrame = frame,
                                }
                                break
                            end
                        end
                    end
                end
            end
        end
    end
    SchedulerModule.delay_call(TickWhiteTigerAutoQuantumBreak,
        g_AutoAbilityTargetCheckInterval,
        { sideIndex })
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

-- 轰炸机全图索敌优先攻敌方陆地炮车。
-- 名单收四种轰炸机：维护者（含超时空信标形态）、伊尔攻击机、金乌轰炸机、樱花回天雷（含陆基/船坞形态）。
g_BomberPriorityUnitTypes = {
    "AlliedAntiGroundAircraft",             -- 维护者轰炸机
    "AlliedChronoBeacon_Vindicator",        -- 维护者轰炸机（超时空信标形态）
    "SovietAntiGroundAttacker",             -- 伊尔攻击机
    "SovietAntiGroundAttacker_Enhanced",    -- 伊尔攻击机（升级形态）
    "CelestialBomberAircraft",              -- 金乌轰炸机
    "CelestialBomberAircraft_Enhanced",     -- 金乌轰炸机（升级形态）
    "JapanInterceptorAircraft",             -- 樱花回天雷
    "JapanInterceptorAircraft_Ground",      -- 樱花回天雷（陆基形态）
    "JapanInterceptorAircraft_WarfactoryWater" -- 樱花回天雷（船坞/水上形态）
}

-- 模板哈希缓存：机场补弹后 PLANEINI 用它判断「这一架是不是轰炸机」，
-- 是的话给该侧置一次重新分单（不按机型拆批）。
g_BomberPriorityUnitHashes = g_BomberPriorityUnitHashes or {}
for bomberTypeIndex = 1, getn(g_BomberPriorityUnitTypes), 1 do
    g_BomberPriorityUnitHashes[FastHash(g_BomberPriorityUnitTypes[bomberTypeIndex])] = true
end

function IsBomberPriorityUnit(unit)
    return unit ~= nil
        and g_BomberPriorityUnitHashes[ObjectGetInstanceId(unit)] == true
end

-- 维护者系（含超时空信标形态）：没有炮车目标时回原生编队；回到本方机场范围后再入轰炸机队列。
g_BomberVindicatorHashes = g_BomberVindicatorHashes or {}
g_BomberVindicatorHashes[FastHash("AlliedAntiGroundAircraft")] = true
g_BomberVindicatorHashes[FastHash("AlliedChronoBeacon_Vindicator")] = true
g_BomberNativeReleasedByUnitId = g_BomberNativeReleasedByUnitId or {}

-- 优先档：敌方陆地炮车 + 对空单位，同级同池。对空名单含全部衍生形态；
g_FilterBomberPrioritySiegeVehicle = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    IncludeThing = {
        -- 陆地炮车
        "CelestialAntiStructureVehicle",             -- 白虎量子重炮运载车
        "CelestialAntiStructureVehicle_Enhanced",
        "SovietAntiStructureVehicle",                -- V4 导弹发射车
        "SovietAntiStructureVehicle_Enhanced",
        "JapanAntiStructureVehicle",                 -- 波能坦克
        "JapanAntiStructureVehicle_Enhanced",
        "AlliedAntiStructureVehicle",                -- 雅典娜炮
        "AlliedAntiStructureVehicle_Enhanced",
        "AlliedChronoBeacon_AthenaCannon",           -- 雅典娜炮（超时空信标形态）
        "SovietHeavyMortarVehicle",                  -- 郁金香自行迫击炮
        "VUMissileAntiVehicleVehicleTech1",          -- “菊花”导弹车
        "AlliedPacifierFAV",                         -- 平定者
        "AlliedArtilleryVehicle",                    -- 平定者（旧形态）

        -- 对空单位（与炮车同级同池；含全部衍生）
        "SovietAntiAirShip",                         -- 牛蛙战车
        "SovietAntiAirShip_Ground",
        "CelestialAntiAirShip",                      -- 磁弩
        "CelestialAntiAirShip_Water",
        "CelestialAntiAirShip_Enhanced",
        "CelestialAntiAirShip_Enhanced_Water",
        "CelestialAntiAirVehicle",                   -- 磁弩高射炮
        "CelestialShipNearDefenseMissileTurret",     -- 磁弩高射炮（另一形态）
        "SovietAntiAirVehicle",                      -- 石勒喀河自行高射炮
        "SovietAntiAirVehicle_Transport",
        "AlliedAntiAirShip",                         -- 水翼船
        "AlliedAntiAirShip_Enhanced",
        "AlliedChronoBeacon_Hydrofoil",              -- 水翼船（超时空信标形态）
        "JapanAntiAirVehicleTech1",                  -- VX（陆上 / 空中同一模板）
        "JapanAntiAirVehicleTech1_Enhanced",
        "JapanAntiAirVehicleTech1_Enhanced_Water",
        "SovietHeavyAntiAirVehicleTech2",            -- ZSU-85自行防空炮
        "VUAntiAirVehicleTech1",                     -- “偏流”两栖高射炮
        "WinterArmyReaperHeavyMecha",                -- 收割机甲
        "winterarmyreaperheavymecha",                -- 收割机甲（单位ID写法）
        "CelestialHeavyAntiAirVehicleTech3",         -- 祝融雷铳
        "CelestialAntiVehicleVehicleTech3_EMC"       -- 祝融雷铳战车（EMC）
    }
})

-- 自己方轰炸机的过滤器只需要一个：阵营由 g_SideFindObjects 的锚点（PlyrCivilian / PlyrCreeps）
-- 决定，SAME_PLAYER 是相对锚点算的，和 FilterPrioritySiegeVehicle 同一套写法。
g_FilterBomberPrioritySelf = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "SAME_PLAYER",
    IncludeThing = g_BomberPriorityUnitTypes
})

-- 必须排除 UNATTACKABLE / NOT_AUTOACQUIRABLE / IGNORE_IN_AI_HUNT_TACTIC：
-- 最近的那个「目标」如果落在这些对象上，压过去的攻击令会被引擎判无效，
g_FilterBomberFallbackGroundEnemy = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "INFANTRY VEHICLE HUGE_VEHICLE STRUCTURE",
    Exclude = "AIRCRAFT SHIP DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE IGNORE_IN_AI_HUNT_TACTIC",
    StatusBitFlagsExclude = "AIRBORNE_TARGET"
})

-- 就近档的第一优先：只挑有生力量，建筑留到没有部队时才打（免得轰炸机去啃墙）。
g_FilterBomberFallbackGroundUnit = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "INFANTRY VEHICLE HUGE_VEHICLE",
    Exclude = "AIRCRAFT SHIP DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE IGNORE_IN_AI_HUNT_TACTIC",
    StatusBitFlagsExclude = "AIRBORNE_TARGET"
})

-- 轰炸机只写 CompareFilterList、不写 CustomFilter：能打谁完全交回引擎，
-- 轰炸机会自己飞过去，而不是先就近随便找个步兵开火。
function ConfigureBomberPriorityTargetChooser(unit)
    ObjectSetCustomTargetChooserData(unit, {
        CompareFilterList = { g_FilterBomberPrioritySiegeVehicle },
        ReverseRangeCompare = false,
        PreferTargetInsideRange = false
    })
    ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
end

function BomberPrioritySiegeTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if ownerPlayerName ~= "PlyrCreeps" and ownerPlayerName ~= "PlyrCivilian" then
        return
    end
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ConfigureBomberPriorityTargetChooser(GetObjectById(id))
        end
    end, 1, {createdObjId})
end

-- 引擎索敌扫描半径未必够到全图，所以再用一次“整侧只查一遍全图”的搜索把轰炸机拽过去。
-- 扫描周期 3 帧：与 TGMICRO 的节拍，
g_BomberPrioritySiegeScanIntervalFrames = 3
g_BomberPrioritySiegeNextScanFrame = g_BomberPrioritySiegeNextScanFrame or 0
g_BomberPrioritySiegeTargetByUnitId = g_BomberPrioritySiegeTargetByUnitId or {}
g_BomberAmmoSlotByUnitId = g_BomberAmmoSlotByUnitId or {}
-- 本侧轰炸机当前的按就近分单表 / 是否要重排（机场补弹、目标或机群变化时重排）
g_BomberAssignmentPlanBySide = g_BomberAssignmentPlanBySide or {}
g_BomberAssignmentRebuildBySide = g_BomberAssignmentRebuildBySide or {}
-- 弹药打空的轰炸机：等它补满弹药回来，给同一侧开新一轮分单
g_BomberEmptyByUnitId = g_BomberEmptyByUnitId or {}

-- 弹药打空的轰炸机会自动回机场补给；这时候压攻击令会把补给流程顶掉，
function BomberHasWeaponAmmo(self, selfId)
    if ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount == nil then
        return true
    end
    local slot = g_BomberAmmoSlotByUnitId[selfId]
    if slot ~= nil then
        local ammo = ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount(
            self, slot.Hardpoint, slot.Ordering, slot.WeaponIndex)
        if ammo ~= nil then
            return ammo ~= 0
        end
        g_BomberAmmoSlotByUnitId[selfId] = nil
    end
    local sawWeapon = false
    for hardpoint = 1, 2, 1 do
        for weaponIndex = 1, 6, 1 do
            local ammo = ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount(
                self, hardpoint, 1, weaponIndex)
            if ammo ~= nil then
                sawWeapon = true
                if ammo ~= 0 then
                    g_BomberAmmoSlotByUnitId[selfId] = {
                        Hardpoint = hardpoint,
                        Ordering = 1,
                        WeaponIndex = weaponIndex
                    }
                    return true
                end
            end
        end
    end
    -- 一个武器都读不到（单位没有 WeaponSetUpdate 组件）：不拦，交给引擎判断。
    return not sawWeapon
end

-- 不在攻击编队里的轰炸机 = 被摘进 idle 队的那些（例如视距打击召唤的信标机）。
-- 常规轰炸机那样把目标交回原生逻辑，得补一个保底目标，否则它会呆在原地不动也不开火。
function IsBomberTeamDetached(self)
    local teamName = ObjectTeamName(self)
    if teamName == nil then
        return false
    end
    if teamName == DEFAULTIDLETEAM[7] or teamName == DEFAULTIDLETEAM[8] then
        return true
    end
    -- 日冕的编队名有全名和短名两种写法，idle 队的短名是这两个。
    return teamName == "teamPlyrCivilian" or teamName == "teamPlyrCreeps"
end

function GetBomberSideIndex(self)
    if ObjectPlayerScriptName(self) == "PlyrCreeps" then
        return 8
    end
    return 7
end

-- 摘出去之前记一下原来在哪支编队：弹药打空时要塞回去，好让引擎的返航补给流程接管。
g_BomberOriginalTeamByUnitId = g_BomberOriginalTeamByUnitId or {}

function DetachBomberFromAttackTeam(self, selfId)
    if IsBomberTeamDetached(self) then
        return
    end
    g_BomberOriginalTeamByUnitId[selfId] =
        g_BomberOriginalTeamByUnitId[selfId] or ObjectTeamName(self)
    ExecuteAction("NAMED_STOP", self)
    ObjectSetAssignedTarget(self, nil)
    g_SetSideTeam(self, DEFAULTIDLETEAM[GetBomberSideIndex(self)])
end

-- 弹药打空：塞回原编队，把返航补给交给引擎。摘出编队的飞机没人指挥，
-- 压攻击令又会顶掉补给流程，所以这一步必须做，否则它会一直挂在原地发呆。
function ReattachBomberForRearm(self, selfId)
    local originalTeam = g_BomberOriginalTeamByUnitId[selfId]
    if originalTeam == nil and IsOrdinaryVindicatorBomber(self) then
        -- 原队名丢失时的兜底：普通维护者回原生空军攻击队（不是 idle 队）。
        originalTeam = GetBomberNativeAirTeam(self)
    end
    if originalTeam == nil or not IsBomberTeamDetached(self) then
        return
    end
    g_BomberOriginalTeamByUnitId[selfId] = nil
    ExecuteAction("NAMED_STOP", self)
    ObjectSetAssignedTarget(self, nil)
    g_SetSideTeam(self, originalTeam)
end

function IsVindicatorBomber(unit)
    if unit == nil then
        return false
    end
    return g_BomberVindicatorHashes[ObjectGetInstanceId(unit)] == true
end

-- 普通维护者：只有它走「释放回原生 AIRATTACK 队」这条路。
g_BomberOrdinaryVindicatorHashes = g_BomberOrdinaryVindicatorHashes or {}
g_BomberOrdinaryVindicatorHashes[FastHash("AlliedAntiGroundAircraft")] = true

function IsOrdinaryVindicatorBomber(unit)
    return unit ~= nil
        and g_BomberOrdinaryVindicatorHashes[ObjectGetInstanceId(unit)] == true
end

function GetBomberNativeAirTeam(self)
    local sideIndex = GetBomberSideIndex(self)
    if AIRATTACK ~= nil and AIRATTACK[sideIndex] ~= nil
        and AIRATTACK[sideIndex][1] ~= nil then
        return AIRATTACK[sideIndex][1]
    end
    return nil
end

function IsBomberAtOwnAirfield(self, sideIndex)
    if self == nil or sideIndex == nil then
        return false
    end
    local airfield = nil
    if AIRFIELD ~= nil then
        airfield = AIRFIELD[sideIndex]
    end
    if airfield == nil and GetObjectByScriptName ~= nil then
        airfield = GetObjectByScriptName("AIRFIELD" .. sideIndex)
    end
    if airfield == nil then
        return false
    end
    local ux, uy = ObjectGetPosition(self)
    local ax, ay = ObjectGetPosition(airfield)
    if ux == nil or ax == nil then
        return false
    end
    local radius = g_RearmZoneRadius or 500
    local dx = ux - ax
    local dy = uy - ay
    return dx * dx + dy * dy <= radius * radius
end

function ReleaseVindicatorBomberToNative(self, selfId)
    local hadTarget = (g_BomberPrioritySiegeTargetByUnitId[selfId] ~= nil)
    if g_BomberPrioritySiegeTargetByUnitId[selfId] ~= nil then
        g_BomberPrioritySiegeTargetByUnitId[selfId] = nil
        ObjectSetAssignedTarget(self, nil)
    end
    if IsOrdinaryVindicatorBomber(self) then
        -- 真正交回原生 AI：去掉轰炸机专属排序表，让引擎默认索敌接管。
        ObjectSetCustomTargetChooserData(self, nil)
        if g_BomberPriorityChooserConfiguredByUnitId ~= nil then
            g_BomberPriorityChooserConfiguredByUnitId[selfId] = nil
        end
    elseif hadTarget then
        ConfigureBomberPriorityTargetChooser(self)
    end
    ReattachBomberForRearm(self, selfId)
end

function CleanupStaleBomberNativeFlags()
    for unitId, releasedFlag in g_BomberNativeReleasedByUnitId do
        if not ObjectIsAlive(unitId) then
            g_BomberNativeReleasedByUnitId[unitId] = nil
        end
    end
    for unitId, emptyFlag in g_BomberEmptyByUnitId do
        if not ObjectIsAlive(unitId) then
            g_BomberEmptyByUnitId[unitId] = nil
        end
    end
end

-- 没有炮车时的保底目标：最近的可攻击地面单位（含建筑、不含空中 —— 轰炸机打不了飞机）。
-- 候选按「侧 + 帧」缓存：引擎的敌对关系是按玩家算的，同一侧所有轰炸机的可攻击集合完全相同，
g_BomberFallbackCache = g_BomberFallbackCache or { Frame = nil, BySide = {} }

function GetBomberSideFallbackCandidates(self, sideIndex)
    local frame = GetFrame()
    if g_BomberFallbackCache.Frame ~= frame then
        g_BomberFallbackCache.Frame = frame
        g_BomberFallbackCache.BySide = {}
    end
    local cached = g_BomberFallbackCache.BySide[sideIndex]
    if cached ~= nil then
        return cached.List, cached.Count
    end
    local list = {}
    local count = 0
    -- 只用「能锁得住」的过滤器（见 g_FilterBomberFallbackGroundEnemy 的注释）。
    if g_FilterBomberFallbackGroundUnit ~= nil then
        list, count = ObjectFindObjects(self, nil, g_FilterBomberFallbackGroundUnit)
    end
    if count == 0 and g_FilterBomberFallbackGroundEnemy ~= nil then
        list, count = ObjectFindObjects(self, nil, g_FilterBomberFallbackGroundEnemy)
    end
    if count == 0 and g_FilterOptimizedGroundEnemy ~= nil then
        list, count = ObjectFindObjects(self, nil, g_FilterOptimizedGroundEnemy)
    end
    if count == 0 and FilterALLENEMYUNIT ~= nil then
        list, count = ObjectFindObjects(self, nil, FilterALLENEMYUNIT)
    end
    g_BomberFallbackCache.BySide[sideIndex] = { List = list, Count = count }
    return list, count
end

function FindNearestBomberFallbackTarget(self, sideIndex)
    if sideIndex == nil then
        sideIndex = GetBomberSideIndex(self)
    end
    local list, count = GetBomberSideFallbackCandidates(self, sideIndex)
    return FindNearestTargetFromList(self, list, count)
end

-- target 是这一轮「就近分单」分到的那个优先目标；为 nil 表示这一轮没分到（场上没有优先目标了）。
function UpdateBomberPrioritySiegeTarget(self, target, sideIndex)
    local selfId = ObjectGetId(self)
    if sideIndex == nil then
        sideIndex = GetBomberSideIndex(self)
    end
    if not BomberHasWeaponAmmo(self, selfId) then
        -- 弹药打空的轰炸机要自己飞回机场补给，这时候压攻击令会把返航顶掉。
        g_BomberEmptyByUnitId[selfId] = true
        ReattachBomberForRearm(self, selfId)
        return
    end
    if g_BomberEmptyByUnitId[selfId] then
        -- 补弹完成：同一侧这轮重新分单（同一批补弹的轰炸机一起参与）。
        g_BomberEmptyByUnitId[selfId] = nil
        g_BomberAssignmentRebuildBySide[sideIndex] = true
    end
    local current = ObjectGetTarget(self)
    local currentId = nil
    if current ~= nil and ObjectIsAlive(current) then
        currentId = ObjectGetId(current)
    end
    if IsVindicatorBomber(self)
        and (target == nil
            or (g_BomberPrioritySiegeTargetByUnitId[selfId] ~= nil
                and currentId == nil)) then
        ReleaseVindicatorBomberToNative(self, selfId)
        if not IsBomberAtOwnAirfield(self, sideIndex) then
            g_BomberNativeReleasedByUnitId[selfId] = true
        end
        return
    end
    if target == nil then
        -- 没分到炮车（场上炮车已经清空）：退化为「最近目标」，和制空机一个口径。
        -- 这一档仍由脚本压目标而不是交回引擎 —— 交回引擎就是各挑各的、全撞在同一只身上，
        -- 那正是「轰炸机有点蠢」的来源。
        target = FindNearestBomberFallbackTarget(self, sideIndex)
        -- 粘性（附录 A.114.12）：目标还活着、还能锁、且新目标不是明显更近，就不换。
        -- 每 3 帧换一次目标 = 每 3 帧重下一次攻击令，飞机会原地转圈，一发都投不出去。
        if target ~= nil and current ~= nil and currentId ~= nil
            and ObjectGetId(target) ~= currentId
            and ObjectIsAlive(current)
            and (g_FilterBomberFallbackGroundEnemy == nil
                or ObjectTestTargetObjectWithFilter(self, current,
                    g_FilterBomberFallbackGroundEnemy))
            and ObjectsDistance2D(self, current) <= ObjectsDistance2D(self, target) * 1.5 then
            target = current
        end
    end
    if target == nil then
        -- 让引擎的编队推进接管，免得摘队以后永久挂在半空。
        ReattachBomberForRearm(self, selfId)
        if g_BomberPrioritySiegeTargetByUnitId[selfId] ~= nil then
            g_BomberPrioritySiegeTargetByUnitId[selfId] = nil
            ObjectSetAssignedTarget(self, nil)
            ConfigureBomberPriorityTargetChooser(self)
        end
        return
    end
    -- 要压目标了：先确保它不在公共编队里，否则引擎的编队攻击令会把目标顶掉。
    if not IsBomberTeamDetached(self) then
        DetachBomberFromAttackTeam(self, selfId)
        currentId = nil
    end
    local targetId = ObjectGetId(target)
    if currentId ~= nil and targetId == currentId then
        -- 目标没变就不重复下令，免得抖航路。
        g_BomberPrioritySiegeTargetByUnitId[selfId] = targetId
        return
    end
    ObjectSetAssignedTarget(self, target)
    ExecuteAction("NAMED_ATTACK_NAMED", self, target)
    g_BomberPrioritySiegeTargetByUnitId[selfId] = targetId
end

-- 索敌器只需配一次：原生索敌是「压目标失败」时的兜底，仍按炮车优先排序。
g_BomberPriorityChooserConfiguredByUnitId =
    g_BomberPriorityChooserConfiguredByUnitId or {}

function EnsureBomberPriorityTargetChooser(unit)
    local unitId = ObjectGetId(unit)
    if unitId == nil or g_BomberPriorityChooserConfiguredByUnitId[unitId] then
        return
    end
    g_BomberPriorityChooserConfiguredByUnitId[unitId] = true
    ConfigureBomberPriorityTargetChooser(unit)
end

-- 把「本轮参与统分的所有轰炸机」按就近原则分给目标：
-- 所有机型混在同一个池子里。
function BuildBomberAssignmentPlan(active, activeCount, sieges, siegeCount, sideIndex)
    local bomberIds = {}
    local distance = {}
    for i = 1, activeCount, 1 do
        bomberIds[i] = ObjectGetId(active[i])
        distance[i] = {}
    end
    local nearestDistance = {}
    for j = 1, siegeCount, 1 do
        local nearest = nil
        for i = 1, activeCount, 1 do
            local d = ObjectsDistance2D(active[i], sieges[j])
            distance[i][j] = d
            if nearest == nil or d < nearest then
                nearest = d
            end
        end
        nearestDistance[j] = nearest
    end
    -- 目标按「到最近轰炸机的距离」升序；并列保持原顺序，不引入随机。
    local targetOrder = {}
    for j = 1, siegeCount, 1 do
        targetOrder[j] = j
    end
    for a = 2, siegeCount, 1 do
        local j = targetOrder[a]
        local key = nearestDistance[j]
        local b = a - 1
        while b >= 1 and nearestDistance[targetOrder[b]] > key do
            targetOrder[b + 1] = targetOrder[b]
            b = b - 1
        end
        targetOrder[b + 1] = j
    end
    -- 每个目标的名额：不足时只取最前排；充足时均分（最多差 1）。
    local capacity = {}
    if activeCount <= siegeCount then
        for k = 1, activeCount, 1 do
            capacity[targetOrder[k]] = 1
        end
    else
        local base = floor(activeCount / siegeCount)
        local extra = activeCount - base * siegeCount
        for k = 1, siegeCount, 1 do
            local j = targetOrder[k]
            if k <= extra then
                capacity[j] = base + 1
            else
                capacity[j] = base
            end
        end
    end
    -- 每次取全局最短的「未分配机 → 还有名额的目标」配对。
    local slotByBomberId = {}
    local assignedCount = {}
    local bomberUsed = {}
    for assignIndex = 1, activeCount, 1 do
        local bestI = nil
        local bestJ = nil
        local bestD = nil
        for i = 1, activeCount, 1 do
            if not bomberUsed[i] then
                local row = distance[i]
                for j = 1, siegeCount, 1 do
                    local cap = capacity[j]
                    if cap ~= nil and (assignedCount[j] or 0) < cap then
                        local d = row[j]
                        if bestD == nil or d < bestD then
                            bestI = i
                            bestJ = j
                            bestD = d
                        end
                    end
                end
            end
        end
        if bestI == nil then
            break
        end
        bomberUsed[bestI] = true
        assignedCount[bestJ] = (assignedCount[bestJ] or 0) + 1
        slotByBomberId[bomberIds[bestI]] = bestJ
    end
    local targetIds = {}
    for i = 1, siegeCount, 1 do
        targetIds[i] = ObjectGetId(sieges[i])
    end
    local plan = {
        ActiveCount = activeCount,
        TargetCount = siegeCount,
        TargetIds = targetIds,
        SlotByBomberId = slotByBomberId,
    }
    g_BomberAssignmentPlanBySide[sideIndex] = plan
    return plan
end

function BomberAssignmentPlanIsValid(plan, active, activeCount, sieges, siegeCount)
    if plan == nil or plan.ActiveCount ~= activeCount
        or plan.TargetCount ~= siegeCount then
        return false
    end
    for i = 1, activeCount, 1 do
        if plan.SlotByBomberId[ObjectGetId(active[i])] == nil then
            return false
        end
    end
    local targetSeen = {}
    for i = 1, siegeCount, 1 do
        targetSeen[ObjectGetId(sieges[i])] = true
    end
    for i = 1, siegeCount, 1 do
        if targetSeen[plan.TargetIds[i]] == nil then
            return false
        end
    end
    return true
end

function AssignBomberTargets(bombers, bomberCount, sieges, siegeCount, sideIndex)
    if bomberCount == nil or bomberCount <= 0 then
        return
    end
    local hasTargets = (siegeCount ~= nil and siegeCount > 0)
    local active = {}
    local activeCount = 0
    for i = 1, bomberCount, 1 do
        local bomber = bombers[i]
        local bomberId = ObjectGetId(bomber)
        local isVindicator = IsVindicatorBomber(bomber)
        local atAirfield = false
        local released = (g_BomberNativeReleasedByUnitId[bomberId] == true)
        if isVindicator then
            atAirfield = IsBomberAtOwnAirfield(bomber, sideIndex)
            if released and atAirfield then
                g_BomberNativeReleasedByUnitId[bomberId] = nil
                released = false
            end
        end
        if isVindicator and released then
            -- 维护者已回原生编队，等它回到本方机场范围（空载）再入轰炸机队列。
            -- 上一拍 UNIT_SET_TEAM 可能还没落地：若它此刻仍在 idle 队，继续重试回队。
            if IsBomberTeamDetached(bomber) then
                ReleaseVindicatorBomberToNative(bomber, bomberId)
            end
        else
            activeCount = activeCount + 1
            active[activeCount] = bomber
        end
    end
    if not hasTargets then
        g_BomberAssignmentPlanBySide[sideIndex] = nil
        -- 没有优先目标：非维护者照旧退化为「最近目标」那一档（带粘性）。
        for i = 1, activeCount, 1 do
            local bomber = active[i]
            EnsureBomberPriorityTargetChooser(bomber)
            UpdateBomberPrioritySiegeTarget(bomber, nil, sideIndex)
        end
        return
    end
    if activeCount < 1 then
        return
    end
    -- 目标/机群变化或机场补弹（由 UpdateBomberPrioritySiegeTarget 置位）才重排；
    -- 其余时间沿用上一轮，避免每 3 帧重新分单把攻击令抖掉。
    local plan = g_BomberAssignmentPlanBySide[sideIndex]
    local rebuild = (g_BomberAssignmentRebuildBySide[sideIndex] == true)
        or not BomberAssignmentPlanIsValid(plan, active, activeCount, sieges, siegeCount)
    if rebuild then
        plan = BuildBomberAssignmentPlan(active, activeCount, sieges, siegeCount, sideIndex)
    end
    g_BomberAssignmentRebuildBySide[sideIndex] = nil
    local targetById = {}
    for i = 1, siegeCount, 1 do
        targetById[ObjectGetId(sieges[i])] = sieges[i]
    end
    for i = 1, activeCount, 1 do
        local bomber = active[i]
        local bomberId = ObjectGetId(bomber)
        local slot = plan.SlotByBomberId[bomberId]
        local target = nil
        if slot ~= nil then
            target = targetById[plan.TargetIds[slot]]
        end
        -- 索敌器的排序表每架都要有：炮车清空后原生索敌还会按「炮车优先」排序。
        EnsureBomberPriorityTargetChooser(bomber)
        UpdateBomberPrioritySiegeTarget(bomber, target, sideIndex)
    end
end

-- 每 3 帧（TGMICRO 周期）只做一件最便宜的事：看自己压着的那台优先目标还在不在。
function BomberPrioritySiegeWatchdog()
    if g_BomberPrioritySiegeTargetByUnitId == nil then
        return
    end
    for unitId, targetId in g_BomberPrioritySiegeTargetByUnitId do
        local bomber = GetObjectById(unitId)
        if bomber == nil or not ObjectIsAlive(bomber) then
            -- 引擎会复用对象 id，死机不清理就会拿旧目标一直触发重扫。
            g_BomberPrioritySiegeTargetByUnitId[unitId] = nil
        else
            local target = GetObjectById(targetId)
            if target == nil or not ObjectIsAlive(target) then
                -- 目标没了：把下一次全图扫描提前到本拍，重新就近分单 + 下令都走原来那条路。
                g_BomberPrioritySiegeNextScanFrame = 0
                return
            end
        end
    end
end

-- 每 3 帧（TGMICRO 周期，与空军其它微操同节拍）整侧扫一遍轰炸机与优先目标
-- （炮车 + 对空单位，同一张池子），然后统一分配目标。
function BomberPrioritySiegeMICROCONTROL()
    if g_FilterBomberPrioritySiegeVehicle == nil or g_FilterBomberPrioritySelf == nil then
        return
    end
    local frame = GetFrame()
    if frame < g_BomberPrioritySiegeNextScanFrame then
        return
    end
    g_BomberPrioritySiegeNextScanFrame = frame + g_BomberPrioritySiegeScanIntervalFrames
    CleanupStaleBomberNativeFlags()
    for playindex = 7, 8, 1 do
        local bombers, bomberCount = g_SideFindObjects(playindex, nil,
            g_FilterBomberPrioritySelf)
        local sieges, siegeCount = g_SideFindObjects(playindex, nil,
            g_FilterBomberPrioritySiegeVehicle)
        AssignBomberTargets(bombers, bomberCount, sieges, siegeCount, playindex)
    end
end
