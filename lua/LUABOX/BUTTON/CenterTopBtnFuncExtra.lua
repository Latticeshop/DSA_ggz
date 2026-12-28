-- 讲解见 analysis/地图注释说明文档.md 附录 A.40

-- 第 6 组技能：九头蛇万岁 + 冰天雪地。

g_EnemyFieldUnitFilter = nil

function g_GetEnemyFieldUnitFilter()
    if g_EnemyFieldUnitFilter == nil then
        g_EnemyFieldUnitFilter = CreateObjectFilter({
            Rule="ANY",
            Relationship="SAME_PLAYER",
            Include="SELECTABLE",
            Exclude="STRUCTURE",
            ExcludeThing=g_CollectTargetNames({"DefenseTower", "Transport", "StandardMCV"}),
        })
    end
    return g_EnemyFieldUnitFilter
end

-- 从 1..count 里不重复地随机抽 pickCount 个下标。
function g_PickRandomIndices(count, pickCount)
    local pool = {}
    for i = 1, count, 1 do
        pool[i] = i
    end
    local picked = {}
    local size = count
    for k = 1, pickCount, 1 do
        if size < 1 then
            break
        end
        local index = floor(GetRandomNumber() * size) + 1
        tinsert(picked, pool[index])
        pool[index] = pool[size]
        pool[size] = nil
        size = size - 1
    end
    return picked
end

function g_GetEnemyBattlefieldContext(playerIndex, skipIronCurtain, skipSkillSummoned)
    local context = {
        sideAIPlayer = "PlyrCivilian",
        sideIndex = 7,
        enemyTower = T84,
        units = {},
        total = 0,
    }
    if g_IsAngelSeat(playerIndex) then
        context.sideAIPlayer = "PlyrCreeps"
        context.sideIndex = 8
        context.enemyTower = T74
    end
    if context.enemyTower == nil then
        return context
    end
    local candidates, count = ObjectFindObjects(context.enemyTower, nil, g_GetEnemyFieldUnitFilter())
    for i = 1, count, 1 do
        local unit = candidates[i]
        if ObjectIsAlive(unit) and not g_IsPresetGuardianUnit(unit)
            and not (skipIronCurtain and g_IsIronCurtainActive(unit))
            and not (skipSkillSummoned and IsSkillSummonedUnitId(ObjectGetId(unit))) then
            context.total = context.total + 1
            context.units[context.total] = unit
        end
    end
    return context
end

-- 把一只单位的冷冻条灌满：按「当前最大血量 × 2」灌，符文血量加成（HEALTH_MULT）也算在内。
-- exObjectGetMaxHealth 比 ObjectGetInitialHealth 贵约 5 倍，但一次施放只按单位数调一遍。
function g_FillUnitCryoToFreeze(unit)
    if unit == nil or not ObjectIsAlive(unit) then
        return false
    end
    local objectId = ObjectGetId(unit)
    if objectId == nil then
        return false
    end
    local amount = g_SnowstormCryoFillFallback
    local maxHealth = exObjectGetMaxHealth(objectId)
    if maxHealth ~= nil and maxHealth > 0 then
        -- 桥接给的是浮点，exObjectDealSecondaryDamage 收整数，取整避免精度告警。
        amount = floor(maxHealth * 2)
    end
    exObjectDealSecondaryDamage(objectId, amount)
    return true
end

function g_FreezeAllEnemyFieldUnits(playerIndex)
    local context = g_GetEnemyBattlefieldContext(playerIndex, false, true)
    for i = 1, getn(context.units), 1 do
        g_FillUnitCryoToFreeze(context.units[i])
    end
end

-- ===== 九头蛇万岁：心控比例随回合衰减 =====
-- 技能是第 3 回合才发放的，所以基数取 60%，即**第一次能用到时正好 60%**，
-- 想改衰减速度只动 PercentPerRound；想改首回合数值只动 BasePercent（第 3 回合起算）。
g_HydraControlBasePercent = 66
g_HydraControlPercentPerRound = 2

-- 本回合的心控比例（整数百分比），下限 0：归零之后技能照样能放，只是心控 0 个单位。
function g_GetHydraControlPercent()
    local round = tonumber(exCounterGetByName("lvc")) or 0
    local percent = g_HydraControlBasePercent - round * g_HydraControlPercentPerRound
    if percent < 0 then
        return 0
    end
    return percent
end

-- 心控数量 = 场上敌方单位数 × 比例，**向下取整**：
function g_GetHydraControlCount(total)
    return floor(total * g_GetHydraControlPercent() / 100)
end

-- 所以这里登记句柄，再挂一个「每回合开始」的常驻回调统一重刷文案。
-- 刷新前按 ButtonManager 自己的口径确认这只按钮还在面板上（被换掉/重选技能组后不再复活它）。
g_HydraButtons = {}
function g_RefreshHydraButtonTexts()
    local percent = g_GetHydraControlPercent()
    for playerIndex = 1, 8, 1 do
        local button = g_HydraButtons[playerIndex]
        if button ~= nil
            and ButtonManager:GetButton(button.PlayerName, button.ButtonIndex) == button then
            button.Description = Localization.get("button.hydra.description", percent)
            button:FormatText()
            ButtonManager:SetButton(button)
        end
    end
end

function g_RegisterHydraButton(playerIndex, buttonData)
    if g_HydraButtonsRegistered == nil then
        g_HydraButtonsRegistered = true
        if RoundLuaManager ~= nil and RoundLuaManager.CallOnEveryRoundBegin ~= nil then
            RoundLuaManager.CallOnEveryRoundBegin(function()
                g_RefreshHydraButtonTexts()
            end, {})
        end
    end
    g_HydraButtons[playerIndex] = buttonData
end

function CreateHydraButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 1,
        IconId = 'Button_AlliedInfiltrationInfantry_on',
        Title = Localization.get("button.hydra.title"),
        Description = Localization.get("button.hydra.description",
            g_GetHydraControlPercent()),
        IsEnabled = true,
        MaxUseCount = 1,
        CooldownSeconds = 70,
        SharedCooldownId = "hydra",
        SharedCooldownSeconds = 10,
        OnClick = function(self)
            return RequestHydra(self.PlayerIndex)
        end,
    }
    g_RegisterHydraButton(playerIndex, buttonData)
    return CreateButton(buttonData)
end

function CreateSnowstormButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 2,
        IconId = 'Button_PlayerPower_CryoSatellite3',
        Title = Localization.get("button.snowstorm.title"),
        Description = Localization.get("button.snowstorm.description"),
        IsEnabled = true,
        MaxUseCount = 2,
        CooldownSeconds = 70,
        SharedCooldownId = "snowstorm",
        SharedCooldownSeconds = 10,
        OnClick = function(self)
            return RequestSnowstorm(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

-- 能不能被九头蛇策反：排除对象与转化型符文一致 —— 登神 / 究极生物圈中的单位不参与。
-- 判定直接复用 18_basics_exchange.lua 的 IsConversionRuneBuffTargetUnit（它同时查
-- 究极生物的 UltimateCreatureRegisteredUnits 与登神的 g_NoStructureBuffUnitIds），
-- 免得两边各维护一份名单、以后加符文又漏一个。符文节点万一没加载则放行（保持旧行为）。
function g_IsHydraControllableUnit(unit)
    if unit == nil or not ObjectIsAlive(unit) then
        return false
    end
    if HextechRune ~= nil and HextechRune.IsConversionRuneBuffTargetUnit ~= nil then
        return not HextechRune:IsConversionRuneBuffTargetUnit(unit)
    end
    return true
end

function RequestHydra(playerIndex)
    local sideName = Localization.get("side.devil")
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
    end
    local context = g_GetEnemyBattlefieldContext(playerIndex, true, true)
    -- 登神 / 究极生物圈中的那台不参与策反：那两张符文把加成、体积和信息框都叠在唯一
    -- 一只身上，被换过来等于让对面白练（转化型符文早就是这个口径，见
    -- 18_basics_exchange.lua 的 IsConversionRuneBuffTargetUnit）。这里复用同一份判定，
    -- 不再各自维护名单；候选表按筛完的结果重新计数，心控比例才对得上「可策反的单位数」。
    local candidates = {}
    local candidateCount = 0
    for i = 1, context.total, 1 do
        local unit = context.units[i]
        if g_IsHydraControllableUnit(unit) then
            candidateCount = candidateCount + 1
            candidates[candidateCount] = unit
        end
    end
    -- 心控数量 = 可策反的存活敌方单位数 × 本回合比例（60% 起每回合 -2%，30 回合归 0），向下取整。
    local picked = g_PickRandomIndices(candidateCount,
        g_GetHydraControlCount(candidateCount))
    local attackTeam = context.sideAIPlayer .. "/ATTACK"
    local controlled = 0
    for k = 1, getn(picked), 1 do
        local unit = candidates[picked[k]]
        if unit ~= nil and ObjectIsAlive(unit) then
            -- 只转归属不进进攻队列的话，单位会原地待命，看起来像没生效。
            ExecuteAction("NAMED_TRANSFER_OWNERSHIP_PLAYER", unit, context.sideAIPlayer)
            ExecuteAction("UNIT_SET_TEAM", unit, attackTeam)
            -- 兜底：万一某只登神/究极生物单位没被上面的判定拦住（例如符文节点尚未加载），
            -- 也要把它从微操登记表里注销，否则每帧会被换回原阵营的待命队。
            local objectId = ObjectGetId(unit)
            if g_NoStructureBuffUnitIds ~= nil then
                g_NoStructureBuffUnitIds[objectId] = nil
            end
            controlled = controlled + 1
        end
    end

    exMessageAppendToMessageArea(Localization.get("center_top.used.hydra", sideName, playerIndex))
    exMessageAppendToMessageArea(Localization.get("center_top.hydra.controlled_count", controlled))

    g_PushSkillClickHistory(playerIndex, RequestHydra)
    return true
end

g_SnowstormFieldFreezeDelayFrames = 4
-- 取不到最大血量时的兜底灌值（远大于任何单位最大血量，多灌的部分被 2× 上限钳制）。
g_SnowstormCryoFillFallback = 60000

-- g_SnowstormSpellbookFilter = CreateObjectFilter({
--     Rule = "ANY",
--     IncludeThing = { "playerspellbook" },
-- })
--
-- function g_GetSpellbookByOwner(playerName)
--     local books, count = ObjectFindObjects(nil, nil, g_SnowstormSpellbookFilter)
--     for i = 1, count, 1 do
--         if ObjectIsAlive(books[i]) and ObjectPlayerScriptName(books[i]) == playerName then
--             return books[i]
--         end
--     end
--     return nil
-- end
--
-- function g_CastSnowstorm(casterRef, targets)
--     for i = 1, getn(targets), 1 do
--         local entry = targets[i]
--         if ObjectIsAlive(entry.Id) then
--             -- 每发前清一次冷却，否则一发之后全被卫星自身的冷却挡住。
--             ExecuteAction("NAMED_SET_SPECIAL_POWER_COUNTDOWN", casterRef,
--                 g_SnowstormPowerName, 0)
--             ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY_ON_NAMED", casterRef,
--                 g_SnowstormCommandName, entry.Ref)
--         end
--     end
-- end

function RequestSnowstorm(playerIndex)
    local sideName = Localization.get("side.devil")
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
    end
    local context = g_GetEnemyBattlefieldContext(playerIndex, false, true)
    if context.total < 1 then
        exAddTextToPublicBoardForPlayer("Player_" .. playerIndex,
            Localization.get("center_top.error.no_unit_to_freeze"), 8)
        return false
    end

    -- 主效果：敌方场上全部单位（不含建筑/防御塔/地编守护神）冷冻条灌满。
    SchedulerModule.delay_call(g_FreezeAllEnemyFieldUnits,
        g_SnowstormFieldFreezeDelayFrames, { playerIndex })


    exMessageAppendToMessageArea(Localization.get("center_top.used.snowstorm", sideName, playerIndex))

    g_PushSkillClickHistory(playerIndex, RequestSnowstorm)
    return true
end

-- ===== 复制技能组：悬浮窗末尾动态展示「(上个技能是：XXX)」 =====
g_CopySkillButtons = g_CopySkillButtons or {}
g_SkillClickDisplayNameKeys = nil

-- 技能函数 → 标题文案键。整张表在第一次用到时才建：本文件可能先于 CenterTopBtnFunc.lua 加载，
-- 加载期把还没定义的 Request 函数当表键会取到 nil，Lua 4 里 t[nil] = ... 直接报错，故逐个判空。
function g_BuildSkillClickDisplayNameKeys()
    local keys = {}
    if RequestDestruction ~= nil then keys[RequestDestruction] = "button.destruction.title" end
    if RequestDamoclesSword ~= nil then keys[RequestDamoclesSword] = "button.damocles.title" end
    if RequestIronCurtain ~= nil then keys[RequestIronCurtain] = "button.iron_curtain.title" end
    if RequestTimeStop ~= nil then keys[RequestTimeStop] = "button.time_stop.title" end
    if RequestDragonShip ~= nil then keys[RequestDragonShip] = "button.dragonship.title" end
    if RequestAirMarshal ~= nil then keys[RequestAirMarshal] = "button.air_marshal.title" end
    if RequestNanoMaintainHive ~= nil then keys[RequestNanoMaintainHive] = "center_top.nano_repair.title" end
    if RequestSpawnArmyImmediately ~= nil then keys[RequestSpawnArmyImmediately] = "center_top.reinforce_army.title" end
    if RequestCashBonus ~= nil then keys[RequestCashBonus] = "center_top.kill_reward.title" end
    if RequestHydra ~= nil then keys[RequestHydra] = "button.hydra.title" end
    if RequestSnowstorm ~= nil then keys[RequestSnowstorm] = "button.snowstorm.title" end
    g_SkillClickDisplayNameKeys = keys
    return keys
end

-- 技能函数 → 本地化名字。没登记过的技能返回 nil，悬浮窗就不加后缀。
function g_GetSkillDisplayName(skillFunc)
    if skillFunc == nil then
        return nil
    end
    local keys = g_SkillClickDisplayNameKeys
    if keys == nil then
        keys = g_BuildSkillClickDisplayNameKeys()
    end
    local titleKey = keys[skillFunc]
    if titleKey == nil then
        return nil
    end
    return Localization.get(titleKey)
end

-- 复制技能实际读的那张历史表：copyKind = "self" 取本边、"enemy" 取对面。
function g_GetSkillClickHistory(playerIndex, copyKind)
    local isAngelSide = g_IsAngelSeat(playerIndex)
    if copyKind == "enemy" then
        isAngelSide = not isAngelSide
    end
    if isAngelSide then
        return g_angelButtonClickHistory
    end
    return g_evilButtonClickHistory
end

-- 从历史末尾往前回溯到最近一次「非复制技能」的释放
function g_FindCopyTargetSkill(history)
    if history == nil then
        return nil
    end
    for i = getn(history), 1, -1 do
        local skillFunc = history[i]
        if skillFunc ~= nil and skillFunc ~= RequestRepeatSelfSpecialPower
            and skillFunc ~= RequestRepeatEnemySpecialPower then
            return skillFunc
        end
    end
    return nil
end

-- 复制按钮的完整描述 = 本地化正文 + 换行 + 「(上个技能是：XXX)」；没有可复制技能就只给正文。
function g_GetCopySkillDescription(playerIndex, copyKind)
    local descriptionKey = "center_top.copy_our_skill.description"
    if copyKind == "enemy" then
        descriptionKey = "center_top.copy_enemy_skill.description"
    end
    local base = Localization.get(descriptionKey)
    local targetName = g_GetSkillDisplayName(
        g_FindCopyTargetSkill(g_GetSkillClickHistory(playerIndex, copyKind)))
    if targetName == nil then
        return base
    end
    return format("%s\n%s", base, Localization.get("center_top.copy_skill.last_skill", targetName))
end

-- 复制按钮登记表：同一玩家同一按钮位只留最新那只（重选技能组会重建按钮）。
function g_RegisterCopySkillButton(buttonData, copyKind)
    buttonData.CopyKind = copyKind
    local list = g_CopySkillButtons
    for i = 1, getn(list), 1 do
        local old = list[i]
        if old.PlayerName == buttonData.PlayerName and old.ButtonIndex == buttonData.ButtonIndex then
            list[i] = buttonData
            return
        end
    end
    tinsert(list, buttonData)
end

-- 历史一变就按登记表重刷文案。只刷还挂在面板上的那只：重选技能组后旧按钮会被别的按钮顶掉，
function g_RefreshCopySkillButtonTexts()
    local list = g_CopySkillButtons
    for i = 1, getn(list), 1 do
        local button = list[i]
        if button.CopyKind ~= nil
            and ButtonManager:GetButton(button.PlayerName, button.ButtonIndex) == button then
            local description = g_GetCopySkillDescription(button.PlayerIndex, button.CopyKind)
            if description ~= button.Description then
                button.Description = description
                button:FormatText()
                ButtonManager:SetButton(button)
            end
        end
    end
end

-- 所有技能释放的末尾都走这里：记一条历史 + 刷新同侧/对侧复制按钮的悬浮文案。
function g_PushSkillClickHistory(playerIndex, skillFunc)
    if g_IsDevilSeat(playerIndex) then
        tinsert(g_evilButtonClickHistory, skillFunc)
    else
        tinsert(g_angelButtonClickHistory, skillFunc)
    end
    g_RefreshCopySkillButtonTexts()
end

Localization.on_language_changed(function()
    g_RefreshCopySkillButtonTexts()
    g_RefreshRoundCooldownButtonTexts()
end, {})

-- ===== 阵营技能按钮：描述里动态显示「剩余冷却时间：X回合」 =====
g_RoundCooldownButtons = g_RoundCooldownButtons or {}
g_RoundCooldownWatcherRegistered = false

-- 描述第二行 = 「剩余冷却时间：X回合」，模板里的 %d 由剩余回合数填（0 = 已就绪）。
function g_ApplyRoundCooldownButtonDescription(button)
    if button.CooldownDescriptionKey == nil then
        return
    end
    button.Description = Localization.get(button.CooldownDescriptionKey, button.CooldownRoundsLeft or 0)
end

-- 第三按钮（阵营技能）解锁后的统一入口：有动态描述的自己重算，其余沿用 UnlockedDescription。
function g_ApplyUnlockedButtonDescription(button)
    if button.RoundCooldownRounds ~= nil then
        g_ApplyRoundCooldownButtonDescription(button)
        return
    end
    button.Description = button.UnlockedDescription
end

function g_RefreshRoundCooldownButtonTexts()
    local list = g_RoundCooldownButtons
    for i = 1, getn(list), 1 do
        local button = list[i]
        -- 只刷还挂在面板上的那只（按钮被重建后旧表留在登记表里，不能把它复活回来）。
        if not button.IsLocked
            and ButtonManager:GetButton(button.PlayerName, button.ButtonIndex) == button then
            g_ApplyRoundCooldownButtonDescription(button)
            button:FormatText()
            ButtonManager:SetButton(button)
        end
    end
end

-- 每次回合开始：剩余回合数 -1，然后重刷文案（未解锁的按钮保持「请建造…」那句）。
function g_TickRoundCooldownButtons()
    local list = g_RoundCooldownButtons
    for i = 1, getn(list), 1 do
        local button = list[i]
        local roundsLeft = button.CooldownRoundsLeft or 0
        if roundsLeft > 0 then
            button.CooldownRoundsLeft = roundsLeft - 1
        end
    end
    g_RefreshRoundCooldownButtonTexts()
end

function g_RegisterRoundCooldownButton(button, totalRounds, descriptionKey)
    button.RoundCooldownRounds = totalRounds
    button.CooldownRoundsLeft = 0
    button.CooldownDescriptionKey = descriptionKey
    if not g_RoundCooldownWatcherRegistered and RoundLuaManager ~= nil
        and RoundLuaManager.CallOnEveryRoundBegin ~= nil then
        g_RoundCooldownWatcherRegistered = true
        RoundLuaManager.CallOnEveryRoundBegin(function()
            g_TickRoundCooldownButtons()
        end, {})
    end
    local list = g_RoundCooldownButtons
    for i = 1, getn(list), 1 do
        local old = list[i]
        if old.PlayerName == button.PlayerName and old.ButtonIndex == button.ButtonIndex then
            list[i] = button
            return
        end
    end
    tinsert(list, button)
end

-- 放成功才把剩余回合数置满，描述由 ButtonManager 紧接着的 FormatText 带进悬浮窗。
function g_ChronoSphereOnClick(button)
    if not RequestChronosphere(button.PlayerIndex) then
        return false
    end
    button.CooldownRoundsLeft = button.RoundCooldownRounds or 0
    g_ApplyRoundCooldownButtonDescription(button)
    return true
end

-- 苏联·信标伊尔（协议「磁力奇点」解锁的第三个按钮）
function g_IlBeaconOnClick(button)
    if HextechRune == nil or HextechRune.DeployIlBeaconByButton == nil then
        return false
    end
    if not HextechRune:DeployIlBeaconByButton(button.PlayerIndex) then
        return false
    end
    button.CooldownRoundsLeft = button.RoundCooldownRounds or 0
    g_ApplyRoundCooldownButtonDescription(button)
    return true
end

-- === 交易市场·自动转账（面板开关在 BtnChoiceDialogEventFunc_ShowMarketDialog）===
-- 口径：面板里开启后，玩家**手动转账成功**一次就把那一次的对象记成自动目标；此后每 1 秒
-- （15 帧 = 1 秒）重复一次完全相同的转账（扣款 + 到账 + 个人播报，和手动转账同一套流程）。
-- 中途手动转给别人，目标立刻换成那一个；余额不足就这一拍静默跳过。
--
-- **每个座席完全独立**：状态按座位号分开存（g_AutoTransferState[playerIndex]），表里记着这一位
-- 的完整玩家名（state.PlayerName）；转账的那几个动作全部只带「出钱的自己」和「收钱的目标」两个
-- 显式玩家名，不读也不写任何「当前玩家」上下文，所以 A 开着自动转账绝不会动到 B 的钱。
--
-- **资金不足安全锁**：连续 g_AutoTransferGiveUpTicks 拍（20 拍 = 20 秒）都没能正常转账，就自动
-- 关掉并播报，选项文案同时变回「开启自动转账」。
g_AutoTransferState = g_AutoTransferState or {}
g_AutoTransferAmount = 1000
g_AutoTransferIntervalFrames = 15
g_AutoTransferGiveUpTicks = 20
g_AutoTransferRegistered = g_AutoTransferRegistered or 0

-- 取这一位玩家的完整名字：优先用开关时记下的，兜底才拼 "Player_N"。
function g_AutoTransferPlayerName(playerIndex)
    local state = g_AutoTransferState[playerIndex]
    if state ~= nil and state.PlayerName ~= nil then
        return state.PlayerName
    end
    return "Player_" .. playerIndex
end

-- 转账本体：手动（面板点选项）与自动（周期扫描）共用。成功 true，余额不足 false。
-- 目标越界或等于自己一律放弃，杜绝串号；成功的自动转账顺便清零安全锁计数。
function g_AutoTransferPay(playerIndex, targetIndex, playerName)
    if playerIndex == nil or targetIndex == nil then
        return false
    end
    if targetIndex == playerIndex or targetIndex < 1 or targetIndex > 8 then
        return false
    end
    playerName = playerName or g_AutoTransferPlayerName(playerIndex)
    if exPlayerGetCurrentMoney(playerName) < g_AutoTransferAmount then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("market.transfer.insufficient"), 5)
        return false
    end
    local amountText = "" .. g_AutoTransferAmount
    ExecuteAction("PLAYER_GIVE_MONEY", "Player_" .. targetIndex, amountText)
    ExecuteAction("PLAYER_GIVE_MONEY", playerName, "-" .. amountText)
    exAddTextToPublicBoardForPlayer(playerName,
        Localization.get("market.transfer.success", targetIndex), 5)
    local state = g_AutoTransferState[playerIndex]
    if state ~= nil then
        state.FailTicks = 0
        if state.Enabled == 1 then
            state.Target = targetIndex
        end
    end
    return true
end

-- 面板文案跟着状态变：把这一位正开着的市场对话框按新状态重建一遍。
-- 只在「刚点过面板」的窗口内重建（g_AutoTransferTouchWindowFrames），因为对话框管理器没有
-- 「已关闭」的通知（_activeDialogs 里留着上一次的实例），无脑重建会把玩家已经关掉的面板又弹出来。
g_AutoTransferTouch = g_AutoTransferTouch or {}
g_AutoTransferTouchWindowFrames = 75

function g_AutoTransferRefreshDialog(playerIndex)
    if g_AutoTransferTouch == nil or g_AutoTransferTouch[playerIndex] == nil then
        return
    end
    if GetFrame() - g_AutoTransferTouch[playerIndex] > g_AutoTransferTouchWindowFrames then
        return
    end
    if ButtonChoiceDialogManager == nil or ButtonChoiceDialogManager._activeDialogs == nil
        or MARKET_DIALOG_ID_OFFSET == nil then
        return
    end
    local dialog = ButtonChoiceDialogManager._activeDialogs[MARKET_DIALOG_ID_OFFSET + playerIndex]
    if dialog == nil or dialog.PlayerName == nil then
        return
    end
    if type(dialog.RefreshData) == "function" then
        dialog:RefreshData()
        ButtonChoiceDialogManager:ShowDialog(dialog)
    end
end

-- 关掉某一位的自动转账（手动关 / 资金不足自动关共用）。reason 决定播报哪一条。
function g_AutoTransferOff(playerIndex, reason)
    local state = g_AutoTransferState[playerIndex]
    if state == nil then
        return
    end
    state.Enabled = 0
    state.Target = nil
    state.FailTicks = 0
    local playerName = g_AutoTransferPlayerName(playerIndex)
    if reason == "insufficient" then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("market.auto_transfer.auto_off", g_AutoTransferGiveUpTicks), 8)
    else
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("market.auto_transfer.disabled"), 5)
    end
    -- 手动关不用重建：OnChoice 走完开关后本来就会 RefreshData + ShowDialog（避免同帧弹两次）。
    if reason ~= "manual" then
        g_AutoTransferRefreshDialog(playerIndex)
    end
end

-- 每 1 秒扫一遍：只处理「自己开着 + 自己有目标」的那一位；这一拍没转出去就记一次失败
-- （钱不够是主因，目标非法也会被算进来；钱够时由 Pay 自己清零）。
function g_AutoTransferSweep()
    for playerIndex = 1, 8, 1 do
        local state = g_AutoTransferState[playerIndex]
        if state ~= nil and state.Enabled == 1 and state.Target ~= nil then
            local playerName = g_AutoTransferPlayerName(playerIndex)
            local ok = false
            -- 钱不够就不调 Pay（Pay 会播「余额不足」，自动那一侧要保持静默）。
            if exPlayerGetCurrentMoney(playerName) >= g_AutoTransferAmount then
                ok = g_AutoTransferPay(playerIndex, state.Target, playerName)
            end
            if not ok then
                state.FailTicks = (state.FailTicks or 0) + 1
                if state.FailTicks >= g_AutoTransferGiveUpTicks then
                    g_AutoTransferOff(playerIndex, "insufficient")
                end
            end
        end
    end
end

-- 周期扫描只注册一次。SchedulerModule 在 baselib，本节点加载期可能还没就绪，
-- 所以不放在加载期，而是等玩家第一次点「开启自动转账」时再注册。
function g_AutoTransferEnsureLoop()
    if g_AutoTransferRegistered == 1 then
        return
    end
    if SchedulerModule == nil or SchedulerModule.call_every_x_frame == nil then
        return
    end
    g_AutoTransferRegistered = 1
    SchedulerModule.call_every_x_frame(g_AutoTransferSweep, g_AutoTransferIntervalFrames, nil)
end

-- 面板开关：开 → 记下这一位的名字、播报「已开启…」并等一次手动转账上膛；
-- 关 → 走 g_AutoTransferOff（清目标 + 播报 + 刷新文案）。
function g_AutoTransferToggle(playerIndex, playerName)
    local state = g_AutoTransferState[playerIndex]
    if state == nil then
        state = { Enabled = 0, Target = nil, FailTicks = 0 }
        g_AutoTransferState[playerIndex] = state
    end
    if playerName ~= nil then
        state.PlayerName = playerName
    end
    if state.Enabled == 1 then
        g_AutoTransferOff(playerIndex, "manual")
        return
    end
    state.Enabled = 1
    state.FailTicks = 0
    exAddTextToPublicBoardForPlayer(g_AutoTransferPlayerName(playerIndex),
        Localization.get("market.auto_transfer.enabled"), 5)
    g_AutoTransferEnsureLoop()
end

-- === 海克斯符文赠送的顶部技能组（从 lua/GAME/HextechRune/04_buff.lua 迁出）===
-- 为什么在这：04_buff 是全树最紧的 payload（去注释后 65,483 B，只剩 53 B），而这一组
-- 「拿符文 → 授予原生技能按钮」的实现和本节点原有的九头蛇万岁 / 冰天雪地属于同一类，
-- 放这里既能给 04 腾出 ~6.9KB，也不用新开节点（新节点还要地编再建一次同名 Script 节点）。
-- 搬迁是透明的：这些函数只被 HextechRune:OnRuneChosen 的运行时分支调用，
-- 函数名是全局方法（HextechRune:XXX），后加载的节点定义完照样能调到。

function HextechRune:SetFiveThunderAvailability(playerIndex, availability)
    local playerName = "Player_" .. playerIndex
    local previous = SetWorldBuilderThisPlayer(1)
    -- 首发与 0cd 属于同一套原生技能流程，开放和冷却必须同步控制。
    -- 触发检测会检查两段，但命中后也同步禁用两段，避免 0cd 持续运行。
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
        self.FiveThunderFirstPower, availability)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
        self.FiveThunderRepeatPower, availability)
    SetWorldBuilderThisPlayer(previous)
end

function HextechRune:SetFiveThunderFirstAvailability(playerIndex, availability)
    local playerName = "Player_" .. playerIndex
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
        self.FiveThunderFirstPower, availability)
    SetWorldBuilderThisPlayer(previous)
end

function HextechRune:GrantFiveThunderPowers(playerIndex)
    local playerName = "Player_" .. playerIndex
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_GRANT_SPECIAL_POWER", self.FiveThunderFirstPower, playerName)
    ExecuteAction("PLAYER_GRANT_SPECIAL_POWER", self.FiveThunderRepeatPower, playerName)
    SetWorldBuilderThisPlayer(previous)
end

function HextechRune:SetFiveThunderCountdown(playerIndex, seconds)
    local playerName = "Player_" .. playerIndex
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", playerName,
        self.FiveThunderFirstPower, seconds)
    ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", playerName,
        self.FiveThunderRepeatPower, seconds)
    SetWorldBuilderThisPlayer(previous)
end


function HextechRune:GrantFiveThunder(playerIndex)
    if self.FiveThunderState[playerIndex] == nil then
        self.FiveThunderState[playerIndex] = {}
    end
    local state = self.FiveThunderState[playerIndex]
    state.Owned = true
    state.Ready = true
    state.ReadyRound = nil
    state.WaitingForTriggerClear = false

    -- 两段都显式授予并同步开放：首发负责玩家选点，0cd 完成原生连发。
    self:GrantFiveThunderPowers(playerIndex)
    self:SetFiveThunderCountdown(playerIndex, 0)
    self:SetFiveThunderAvailability(playerIndex, "Available")
    self:EnsureFiveThunderMonitor()
end

function HextechRune:CheckFiveThunderTriggered()
    for playerIndex = 1, 8, 1 do
        local state = self.FiveThunderState[playerIndex]
        if state ~= nil and state.Owned then
            local playerName = "Player_" .. playerIndex
            local firstTriggered = EvaluateCondition("PLAYER_TRIGGERED_SPECIAL_POWER",
                playerName, self.FiveThunderFirstPower)
            local repeatTriggered = EvaluateCondition("PLAYER_TRIGGERED_SPECIAL_POWER",
                playerName, self.FiveThunderRepeatPower)
            if state.WaitingForTriggerClear then
                if not firstTriggered and not repeatTriggered then
                    self:SetFiveThunderCountdown(playerIndex, 0)
                    self:SetFiveThunderAvailability(playerIndex, "Available")
                    state.WaitingForTriggerClear = false
                    state.Ready = true
                    state.ReadyRound = nil
                end
            elseif state.Ready and (firstTriggered or repeatTriggered) then
                state.Ready = false
                state.ReadyRound = exCounterGetByName("lvc")
                    + self.FiveThunderCooldownRounds
                -- 首发只负责开启本次原生五连发；检测到输出段后只关闭
                -- 首发入口，保留 0cd 连发段，让引擎完整走完后续四次落雷。
                self:SetFiveThunderFirstAvailability(playerIndex, "Disabled")
            end
        end
    end
end


function HextechRune:EnsureFiveThunderMonitor()
    if self.FiveThunderMonitorSchedulerId ~= nil then
        return
    end
    self.FiveThunderMonitorSchedulerId = SchedulerModule.call_every_x_frame(function()
        HextechRune:CheckFiveThunderTriggered()
    end, 1, nil, {})
end

function HextechRune:OnFiveThunderRoundBegin(round)
    for playerIndex = 1, 8, 1 do
        local state = self.FiveThunderState[playerIndex]
        if state ~= nil and state.Owned and not state.Ready
            and not state.WaitingForTriggerClear and state.ReadyRound ~= nil
            and round >= state.ReadyRound then
            state.WaitingForTriggerClear = true
        end
    end
end

function HextechRune:GrantCashRewardProtocol(playerIndex)
    local playerName = "Player_" .. playerIndex
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_LOCK_PLAYER_TECH", playerName,
        self.CashRewardPlayerTech, 0)
    ExecuteAction("PLAYER_GRANT_SPECIAL_POWER", self.CashRewardSpecialPower, playerName)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
        self.CashRewardSpecialPower, "Available")
    ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", playerName,
        self.CashRewardSpecialPower, 0)
    SetWorldBuilderThisPlayer(previous)
    -- 技能实例由 PLAYER_GRANT_SPECIAL_POWER 延迟创建；同帧的 Available 可能只
    -- 改到全局禁用记录而没有改到新按钮，因此下一帧再对持有者单独解禁一次。
    SchedulerModule.delay_call(function(index)
        local delayedPlayerName = "Player_" .. index
        local delayedPrevious = SetWorldBuilderThisPlayer(1)
        ExecuteAction("PLAYER_LOCK_PLAYER_TECH", delayedPlayerName,
            HextechRune.CashRewardPlayerTech, 0)
        ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", delayedPlayerName,
            HextechRune.CashRewardSpecialPower, "Available")
        ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", delayedPlayerName,
            HextechRune.CashRewardSpecialPower, 0)
        SetWorldBuilderThisPlayer(delayedPrevious)
    end, 1, {playerIndex})
end

-- 磁暴突袭符文：暂不启用（实测直接赋予该协议会有0cd问题），代码保留待后续开发。
-- 取得符文只做两件事：授予协议、解禁按钮；冷却与释放节奏全部交给原版。
function HextechRune:GrantTeslaAirAssault(playerIndex)
    local playerName = "Player_" .. playerIndex
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_GRANT_SPECIAL_POWER", self.TeslaAirAssaultPower, playerName)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
        self.TeslaAirAssaultPower, "Available")
    SetWorldBuilderThisPlayer(previous)
end

function HextechRune:GrantYaoguang(playerIndex)
    -- 赠送的摇光不占生产限造，但要同步多开一个单位池位（见 MONEYINI_3 的池上限口径）。
    if RecordPlayerGrantedYaoguang ~= nil then
        RecordPlayerGrantedYaoguang(playerIndex, 1)
    end
    self:MarkNextSpawnAsKnownPureDrawUnit()
    ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", "",
        "CelestialAdvanceAircraftTech4",
        format("Player_%d/teamPlayer_%d", playerIndex, playerIndex),
        self:GetPlayerHomeSpawnPosition(playerIndex, 120, 80), 0)
end

-- 出生点仍与超级要塞相同（偏移 120, 0）。
function HextechRune:GrantMechaKing(playerIndex)
    if g_TrySpawnMechaKingForPlayer == nil then
        return
    end
    g_TrySpawnMechaKingForPlayer(playerIndex)
end

function HextechRune:GrantOlympusCarrier(playerIndex)
    self:MarkNextSpawnAsKnownPureDrawUnit()
    ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", "",
        "AlliedGaintAirCraftCarrier_B",
        format("Player_%d/teamPlayer_%d", playerIndex, playerIndex),
        self:GetPlayerHomeSpawnPosition(playerIndex, 120, -80), 0)
    self:MarkNextSpawnAsKnownPureDrawUnit()
    ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", "",
        "JapanYumiAircraftCarrier",
        format("Player_%d/teamPlayer_%d", playerIndex, playerIndex),
        self:GetPlayerHomeSpawnPosition(playerIndex, 120, 80), 0)
end

-- ============ 侦查扫描协议（Purchase_PlayerTech_Allied_SatelliteSweep）============
g_SatelliteSweepPower = "SpecialPowerSatelliteSweep"
g_SatelliteSweepProtocolTech = "Purchase_PlayerTech_Allied_SatelliteSweep"
g_SatelliteSweepRawTech = "PlayerTech_Allied_SatelliteSweep"
g_SatelliteSweepRewardUnit = "AlliedAntiGroundAircraft"
g_SatelliteSweepUnlockRound = 3
g_SatelliteSweepLatched = g_SatelliteSweepLatched or {}
g_SatelliteSweepAnnounced = g_SatelliteSweepAnnounced or {}
g_SatelliteSweepLocked = g_SatelliteSweepLocked or {}
-- 第 3 回合及以后才第一次取得协议：下一帧再清零原生初始 CD（等技能实例就绪）。
g_SatelliteSweepReadyPending = g_SatelliteSweepReadyPending or {}
-- 解锁后到第一次真正释放之前：持续校验并补施「Available + COUNTDOWN 0」。
g_SatelliteSweepAwaitingFirstCast = g_SatelliteSweepAwaitingFirstCast or {}

-- 当前回合号（与 CelestialCenturionUpgradeCD.lua 同一口径）。
function g_SatelliteSweepCurrentRound()
    if exCounterGetByName == nil then
        return 1
    end
    local round = tonumber(exCounterGetByName("lvc"))
    if round == nil then
        return 1
    end
    return round
end

-- 播报里的阵营名（恶魔/天使）：直接用 Upgrade.lua 的 PlayerSideName，与其它协议播报同源。
function g_SatelliteSweepSideName(playerIndex)
    local playerName = "Player_" .. playerIndex
    if PlayerSideName ~= nil and PlayerSideName[playerName] ~= nil then
        return PlayerSideName[playerName]
    end
    return ""
end

-- 协议首次可用时把原生 Countdown 清零并开放。
function g_SatelliteSweepMakeReady(playerIndex)
    if IsPlayerSpectating(playerIndex) then
        return
    end
    local playerName = "Player_" .. playerIndex
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
        g_SatelliteSweepPower, "Available")
    ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", playerName,
        g_SatelliteSweepPower, 0)
    SetWorldBuilderThisPlayer(previous)
end

-- 往兵表里加一只维护者：池子在下一回合出兵时生效，所以等于「后续所有回合都有」。
function g_GrantSatelliteSweepReward(playerIndex)
    local unitIndex = nil
    if g_UnitNameToUnitIndex ~= nil then
        unitIndex = g_UnitNameToUnitIndex[g_SatelliteSweepRewardUnit]
    end
    if unitIndex == nil or UNITCOUNT == nil or UNITCOUNT[playerIndex] == nil then
        return false
    end
    UNITCOUNT[playerIndex][unitIndex] = (tonumber(UNITCOUNT[playerIndex][unitIndex]) or 0) + 1
    if ANYUNITCOUNT ~= nil and ANYUNITCOUNT[playerIndex] ~= nil then
        ANYUNITCOUNT[playerIndex] = (tonumber(ANYUNITCOUNT[playerIndex]) or 0) + 1
    end
    return true
end

-- 每次释放：兵表 +1，并把规则说明发给本人（只有真的用了才播）。
function g_SatelliteSweepOnCast(playerIndex)
    if IsPlayerSpectating(playerIndex) then
        return
    end
    g_GrantSatelliteSweepReward(playerIndex)
    if exAddTextToPublicBoardForPlayer ~= nil then
        exAddTextToPublicBoardForPlayer("Player_" .. playerIndex,
            Localization.get("satellite_sweep.reward"), 8)
    end
end

-- 取得协议（Upgrade.lua 的 onPlayerGetTechEvent 调）：播一次取得播报；
function g_OnSatelliteSweepProtocolAcquired(playerIndex)
    if playerIndex == nil then
        return
    end
    if IsPlayerSpectating(playerIndex) then
        return
    end
    local round = g_SatelliteSweepCurrentRound()
    if g_SatelliteSweepAnnounced[playerIndex] == nil then
        g_SatelliteSweepAnnounced[playerIndex] = true
        local key = "upgrade.tech.satellite_sweep"
        if round < g_SatelliteSweepUnlockRound then
            key = "upgrade.tech.satellite_sweep_locked"
        end
        if exMessageAppendToMessageArea ~= nil then
            exMessageAppendToMessageArea(
                Localization.get(key, g_SatelliteSweepSideName(playerIndex), playerIndex))
        end
        if round >= g_SatelliteSweepUnlockRound then
            g_SatelliteSweepReadyPending[playerIndex] = true
        end
    end
    if round < g_SatelliteSweepUnlockRound then
        g_SatelliteSweepLocked[playerIndex] = true
        ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", "Player_" .. playerIndex,
            g_SatelliteSweepPower, "Disabled")
    end
end

-- 每帧一次（由 mainloop.lua 调用）：到回合解禁 + 解锁后按次给轰炸机。
function g_SatelliteSweepTick()
    if EvaluateCondition == nil then
        return
    end
    local round = g_SatelliteSweepCurrentRound()
    for playerIndex = 1, 8, 1 do
        local playerName = "Player_" .. playerIndex
        -- 取得兜底：科技事件万一没触发（继承/复活等），锁定回合内再探一次（购买型与原生型两个名字都试）。
        if g_SatelliteSweepAnnounced[playerIndex] == nil
            and round < g_SatelliteSweepUnlockRound then
            if EvaluateCondition("PLAYER_HAS_PLAYER_TECH",
                playerName, g_SatelliteSweepProtocolTech)
                or EvaluateCondition("PLAYER_HAS_PLAYER_TECH",
                    playerName, g_SatelliteSweepRawTech) then
                g_OnSatelliteSweepProtocolAcquired(playerIndex)
            end
        end
        local triggered = false
        if g_SatelliteSweepLocked[playerIndex] ~= nil then
            if round >= g_SatelliteSweepUnlockRound then
                g_SatelliteSweepLocked[playerIndex] = nil
                g_SatelliteSweepReadyPending[playerIndex] = nil
                g_SatelliteSweepMakeReady(playerIndex)
                g_SatelliteSweepAwaitingFirstCast[playerIndex] = true
            else
                -- 锁着时把闩锁清掉，免得解锁那一帧把残留的按下状态误算成一次释放。
                g_SatelliteSweepLatched[playerIndex] = nil
            end
        elseif g_SatelliteSweepReadyPending[playerIndex] ~= nil then
            g_SatelliteSweepReadyPending[playerIndex] = nil
            g_SatelliteSweepMakeReady(playerIndex)
            g_SatelliteSweepAwaitingFirstCast[playerIndex] = true
        else
            triggered = EvaluateCondition("PLAYER_TRIGGERED_SPECIAL_POWER",
                playerName, g_SatelliteSweepPower)
            if triggered then
                if g_SatelliteSweepLatched[playerIndex] == nil then
                    g_SatelliteSweepLatched[playerIndex] = true
                    g_SatelliteSweepOnCast(playerIndex)
                end
                -- 已经真的释放出来了：停掉首次解锁自愈，之后正常走 120 秒冷却。
                g_SatelliteSweepAwaitingFirstCast[playerIndex] = nil
            elseif g_SatelliteSweepLatched[playerIndex] ~= nil then
                -- 闩锁落下才能算「下一次释放」，否则一次释放会被连续计数。
                g_SatelliteSweepLatched[playerIndex] = nil
            end
        end
        -- 首次真正释放前持续校验（只对真人席位；AI 席位解锁一次就够）。
        if g_SatelliteSweepLocked[playerIndex] == nil and not triggered
            and g_SatelliteSweepAwaitingFirstCast[playerIndex] ~= nil
            and (AI == nil or AI[playerIndex] ~= 1) then
            g_SatelliteSweepRepairFirstCast(playerIndex)
        end
    end
end

-- ============ 锻造器（Forge）：交易市场 2500 购买，海克斯模式顶掉「投资 100」那一行 ============
-- 完整讲解见 analysis/地图注释说明文档.md 附录 A.108。设计口径（2026-12）：
HextechRune = HextechRune or {}

g_ForgeCost = 2500

-- 锻体（棱彩·不可重复）的折扣价：每份把价格减半，多份就是 (1/2)^份数（附录 A.115.2）。
-- 份数由「持有符文实例数」现算（含队友退出后继承过来的），不落状态，所以整局任何时候都对得上。
function g_ForgePriceForPlayer(playerIndex)
    local copies = 0
    if playerIndex ~= nil and HextechRune ~= nil
        and HextechRune.GetOwnedRuneCountByEffect ~= nil then
        copies = HextechRune:GetOwnedRuneCountByEffect(playerIndex, "forge_discount") or 0
    end
    local price = g_ForgeCost
    for i = 1, copies, 1 do
        price = floor(price * 0.5)
    end
    if price < 1 then
        price = 1
    end
    return price
end
-- 抽品质的基础权重（白银/黄金/棱彩 = 50/40/10）。实际权重 = 这张表 + 玩家所持符文的。Weight 字段保留成文档口径，不参与计算。
g_ForgeRarityRolls = {
    { Rarity = 3, Weight = 50 },
    { Rarity = 2, Weight = 40 },
    { Rarity = 1, Weight = 10 },
}
-- ForgeRarityShift 偏移（属性叠属性 / 属性叠属性叠属性），见 g_ForgeGetRarityWeights。
g_ForgeRarityBase = { 50, 40, 10 }
-- 1 倍经济口径；Rarity 3=白银 2=黄金 1=棱彩（与 HextechRune.RarityNames 同号）。棱彩没有移速档。
g_ForgeStatTable = {
    [3] = { dmg = 5, as = 5, hp = 5, spd = 10, rng = 2, armor = 2, power = 1, unitTier = 2 },
    [2] = { dmg = 10, as = 10, hp = 10, spd = 20, rng = 4, armor = 5, power = 1, unitTier = 3 },
    [1] = { dmg = 20, as = 20, hp = 20, spd = 0, rng = 10, armor = 10, power = 1, unitTier = 4 },
}
g_ForgeRarityNameKey = {
    [3] = "market.forge.name.silver",
    [2] = "market.forge.name.gold",
    [1] = "market.forge.name.prismatic",
}
-- 属性顺序同时决定池子顺序与回收按钮上的展示顺序。
g_ForgeStatKinds = { "dmg", "as", "hp", "spd", "rng", "armor" }
g_ForgeStatTextKey = {
    dmg = "market.forge.stat.damage", as = "market.forge.stat.rate_of_fire",
    hp = "market.forge.stat.health", spd = "market.forge.stat.speed",
    rng = "market.forge.stat.range", armor = "market.forge.stat.armor",
}
g_ForgeStatDescKey = {
    dmg = "market.forge.desc.damage", as = "market.forge.desc.rate_of_fire",
    hp = "market.forge.desc.health", spd = "market.forge.desc.speed",
    rng = "market.forge.desc.range", armor = "market.forge.desc.armor",
}
g_ForgeUnitTypes = { "infantry", "vehicle", "aircraft", "navy" }

-- 自定义 index 段：1000 起（200~946 已被海克斯符文页/面板/回收按钮占满）。
g_ForgeCardBtnBase = 1000   -- 玩家 i 的第 j 张卡：1000 + (i-1)*3 + j → 1001~1024
g_ForgeIconBtnBase = 1030   -- 同上图标按钮 → 1031~1054
g_ForgeTextBase = 1060      -- 卡标题文字 → 1061~1084
g_ForgeOptionsPerPage = 3
-- 持「精挑细选」时摆 4 张（叠加不会更多：这一条只认「有没有」，见下面 g_ForgeGetOptionCount）。
g_ForgeMaxOptions = 4
-- 第 4 张卡专用的独立号段：不挪动 1~3 张那套既有排布（1001~1024 / 1031~1054 / 1061~1084），
-- 1100~1129 这一段此前没有任何模块使用。
g_ForgeExtraCardBase = 1100
g_ForgeExtraIconBase = 1110
g_ForgeExtraTextBase = 1120
g_ForgeCardWidth = 200
g_ForgeCardHeight = 200
g_ForgeCardSpacing = 30
g_ForgeIconSize = 52
g_ForgeCenterX = 583
-- 比海克斯符文页整体下移 40：两页同时开着时能分辨出上面那排是符文、下面这排是锻造器。
g_ForgeCenterY = 424
g_ForgeTimeoutFrames = 15 * 60 * 5   -- 5 分钟（仓库惯例 15 帧 = 1 秒）
g_ForgeModifierDuration = 9999       -- 与 HextechRune.PersistentBuffDuration 同口径
-- 标题居中补偿（唯一调参旋钮）：GetCenteredTextLeftX 用「视觉字宽 × 字号 × 1.65」估宽，
g_ForgeTitleCenterFactor = 0.30

-- 状态：纯全局表（Lua 4.0 无闭包捕获；关面板、换回合都不丢）
g_ForgeQueue = {}          -- [玩家] = { {Rarity=..}, ... } 待选择队列
g_ForgeCurrent = {}        -- [玩家] = { Rarity=.., Options={..}, Token=.. } 当前展开页
g_ForgeToken = {}          -- [玩家] = 递增令牌（超时回调靠它判断"还是不是这一页"）
g_ForgeCardShown = {}      -- [玩家] = true：屏幕上当前摆着这一玩家的锻造器卡（关页只在此时删）
g_ForgeShownCount = {}     -- [玩家] = 这一页摆了几张（删卡时按实际张数删，别去碰没建过的 4 号位）
g_ForgeStats = {}          -- [玩家][兵种] = { dmg=, as=, hp=, spd=, rng= }（已折算好的生效值）
g_ForgeArmor = {}          -- [玩家][兵种] = 护甲点数（同样已折算）
g_ForgePowerBatch = {}     -- [玩家] = 小电每厂每次额外收入（nil = 0）
g_ForgeModifierCache = {}  -- [玩家][缓存键] = { Sig=.., Modifier=.. }（数值变了才重建）

function g_ForgeModeMultiplier()
    if exModeGetCheatMultiplier == nil then
        return 1
    end
    local multiplier = tonumber(exModeGetCheatMultiplier())
    if multiplier == nil or multiplier <= 0 then
        return 1
    end
    return multiplier
end

-- 百分比显示：2.5 → "2.5"、5 → "5"（去掉浮点尾巴）
function g_ForgeFormatPercent(value)
    if value == nil then
        return "0"
    end
    local text = format("%.2f", value)
    while strlen(text) > 1 and strsub(text, strlen(text), strlen(text)) == "0" do
        text = strsub(text, 1, strlen(text) - 1)
    end
    if strsub(text, strlen(text), strlen(text)) == "." then
        text = strsub(text, 1, strlen(text) - 1)
    end
    return text
end

-- 数值段：护甲是点数不带 %，其余都是百分比；护甲按经济倍率折算后可以是小数
--（如 2 倍经济黄金档 = 2.5），统一用去尾零的两位小数格式化，不能用 %d 截断。
function g_ForgeValueText(kind, value)
    return g_ForgeFormatPercent(value)
end

-- 池子：6 类属性 × 当前可用兵种 + 单位卡（棱彩再 + 小电卡）。
-- 禁兵种模式直接把整个兵种的 6 项剔掉，避免选出用不上的属性。
function g_ForgeBuildPool(rarity)
    local pool = {}
    local stats = g_ForgeStatTable[rarity]
    if stats == nil then
        return pool
    end
    for unitIndex = 1, getn(g_ForgeUnitTypes), 1 do
        local unitType = g_ForgeUnitTypes[unitIndex]
        if BanModeIsTypeEnabled == nil or BanModeIsTypeEnabled(unitType) == 1 then
            for kindIndex = 1, getn(g_ForgeStatKinds), 1 do
                local kind = g_ForgeStatKinds[kindIndex]
                local value = stats[kind]
                if value ~= nil and value > 0 then
                    tinsert(pool, { Kind = kind, UnitType = unitType })
                end
            end
        end
    end
    tinsert(pool, { Kind = "unit" })
    if rarity == 1 then
        tinsert(pool, { Kind = "power" })
    end
    return pool
end

-- 从池子里抽 N 项（默认 3，「精挑细选」4），互不重复
function g_ForgeDrawOptions(playerIndex, rarity)
    local pool = g_ForgeBuildPool(rarity)
    local options = {}
    for i = 1, g_ForgeGetOptionCount(playerIndex), 1 do
        if getn(pool) == 0 then
            break
        end
        local pick = HextechRune:RandomIndex(getn(pool))
        pool[pick].Rarity = rarity
        pool[pick].LateMultiplier = g_ForgeGetLateMultiplier()
        tinsert(options, pool[pick])
        tremove(pool, pick)
    end
    return options
end

-- 卡面标题：属性档是两行（数值行 + 兵种行，与带兵种的符文标题同排版），单位卡单行。
function g_ForgeOptionTitle(option, rarity)
    local stats = g_ForgeStatTable[rarity]
    if option.Kind == "unit" then
        return Localization.get("market.forge.unit", format("%d", stats.unitTier))
    elseif option.Kind == "power" then
        return Localization.get("market.forge.power",
            format("%d", g_ForgeGetPowerGain(option, rarity)))
    end
    local value = g_ForgeScaleValue(stats[option.Kind], option.Kind, option.LateMultiplier)
    return Localization.get(g_ForgeStatTextKey[option.Kind],
        g_ForgeValueText(option.Kind, value)) .. "\n"
        .. Localization.get("hextech.unit_type." .. option.UnitType)
end

-- 单行标签：播报 / 悬浮框第一行用（标题里带换行，不适合直接塞进一句话）
function g_ForgeOptionLabel(option, rarity)
    local stats = g_ForgeStatTable[rarity]
    if option.Kind == "unit" then
        return Localization.get("market.forge.unit", format("%d", stats.unitTier))
    elseif option.Kind == "power" then
        return Localization.get("recycle.forge.power",
            g_ForgeGetPowerGain(option, rarity))
    end
    local value = g_ForgeScaleValue(stats[option.Kind], option.Kind, option.LateMultiplier)
    return Localization.get(g_ForgeStatTextKey[option.Kind],
        g_ForgeValueText(option.Kind, value))
        .. Localization.get("hextech.unit_type.suffix",
            Localization.get("hextech.unit_type." .. option.UnitType))
end

function g_ForgeOptionDesc(option, rarity)
    local stats = g_ForgeStatTable[rarity]
    if option.Kind == "unit" then
        return Localization.get("market.forge.desc.unit", format("%d", stats.unitTier))
    elseif option.Kind == "power" then
        return Localization.get("market.forge.desc.power",
            format("%d", g_ForgeGetPowerGain(option, rarity)))
    end
    local value = g_ForgeScaleValue(stats[option.Kind], option.Kind, option.LateMultiplier)
    return Localization.get(g_ForgeStatDescKey[option.Kind],
        Localization.get("hextech.unit_type." .. option.UnitType),
        g_ForgeValueText(option.Kind, value))
end

-- 叠加无效：这里只判有没有这张符文，份数再多也还是 4 张（与符文候选四选一同口径）。
function g_ForgeGetOptionCount(playerIndex)
    if playerIndex ~= nil and HextechRune ~= nil
        and HextechRune.HasOwnedRuneEffect ~= nil
        and HextechRune:HasOwnedRuneEffect(playerIndex, "extra_rune_option") then
        return g_ForgeMaxOptions
    end
    return g_ForgeOptionsPerPage
end

function g_ForgeGetCardBtnIndex(playerIndex, optionIndex)
    if optionIndex > g_ForgeOptionsPerPage then
        return g_ForgeExtraCardBase + playerIndex
    end
    return g_ForgeCardBtnBase
        + (playerIndex - 1) * g_ForgeOptionsPerPage + optionIndex
end

function g_ForgeGetIconBtnIndex(playerIndex, optionIndex)
    if optionIndex > g_ForgeOptionsPerPage then
        return g_ForgeExtraIconBase + playerIndex
    end
    return g_ForgeIconBtnBase
        + (playerIndex - 1) * g_ForgeOptionsPerPage + optionIndex
end

function g_ForgeGetTextIndex(playerIndex, optionIndex)
    if optionIndex > g_ForgeOptionsPerPage then
        return g_ForgeExtraTextBase + playerIndex
    end
    return g_ForgeTextBase
        + (playerIndex - 1) * g_ForgeOptionsPerPage + optionIndex
end

-- 一张卡 = 稀有度卡框按钮 + 锻造器图标按钮 + 标题文字（与海克斯三选一同构）
function g_ForgeCreateCard(playerIndex, optionIndex, rarity, option, count)
    if count == nil or count < 1 then
        count = g_ForgeOptionsPerPage
    end
    local playerName = "Player_" .. playerIndex
    local btnIndex = g_ForgeGetCardBtnIndex(playerIndex, optionIndex)
    local iconBtnIndex = g_ForgeGetIconBtnIndex(playerIndex, optionIndex)
    local textIndex = g_ForgeGetTextIndex(playerIndex, optionIndex)
    local optionRarity = option.Rarity or rarity
    local title = g_ForgeOptionTitle(option, optionRarity)
    local hoverDesc = g_ForgeOptionLabel(option, optionRarity) .. "\n"
        .. g_ForgeOptionDesc(option, optionRarity)
    local totalWidth = g_ForgeCardWidth * count
        + g_ForgeCardSpacing * (count - 1)
    local startX = g_ForgeCenterX - totalWidth / 2
    local x = startX + (optionIndex - 1) * (g_ForgeCardWidth + g_ForgeCardSpacing)
    local y = g_ForgeCenterY - g_ForgeCardHeight / 2 - 30
    local frameImageId = HextechRune.RarityFrameImageIds[optionRarity]
    exCreateCustomButtonForPlayer(playerName, {
        Index = btnIndex,
        TextureName = frameImageId,
        Desc = hoverDesc,
        X = x,
        Y = y,
        SizeX = g_ForgeCardWidth,
        SizeY = g_ForgeCardHeight,
        GroupIndex = btnIndex,
        AlignX = "left",
        AlignY = "top",
    })
    exCreateCustomButtonForPlayer(playerName, {
        Index = iconBtnIndex,
        TextureName = g_ForgeGetIconId(optionRarity),
        Desc = hoverDesc,
        X = x + (g_ForgeCardWidth - g_ForgeIconSize) / 2,
        Y = y + 20,
        SizeX = g_ForgeIconSize,
        SizeY = g_ForgeIconSize,
        GroupIndex = iconBtnIndex,
        AlignX = "left",
        AlignY = "top",
    })
    -- 重建时引擎默认深度不稳定：固定图标压在卡框上方。
    exCustomBtnGroupSortDepthAboveAnotherGroup(iconBtnIndex, btnIndex)
    -- 两行标题用 14 号、单行用 16 号（与 GetRuneTitleFontSize 的 200 宽卡同档）。
    local fontSize = 16
    if strfind(title, "\n") ~= nil then
        fontSize = 14
    end
    -- 按「最宽一行的视觉字宽」补一个右移量 —— 见 g_ForgeTitleCenterFactor 的注释。
    local titleCenterX = x + g_ForgeCardWidth / 2
        + HextechRune:GetTextMaxVisualUnits(title) * fontSize
        * g_ForgeTitleCenterFactor
    exCreateCustomTextForPlayer(playerName, {
        Index = textIndex,
        Content = title,
        X = HextechRune:GetCenteredTextLeftX(titleCenterX, title, fontSize),
        Y = y + 108,
        Color = 16777215,
        Size = fontSize,
        AlignX = "left",
        AlignY = "top",
    })
end

function g_ForgeClearCards(playerIndex)
    -- 只在「确实摆过一页」时才去删：没建过的 index 不去碰，避免依赖引擎对不存在按钮的容错。
    if g_ForgeCardShown[playerIndex] ~= true then
        return
    end
    g_ForgeCardShown[playerIndex] = nil
    local playerName = "Player_" .. playerIndex
    -- 按「这一页实际摆过的张数」清（3 或 4），没建过的 4 号位不去碰。
    local shownCount = g_ForgeShownCount[playerIndex] or g_ForgeOptionsPerPage
    g_ForgeShownCount[playerIndex] = nil
    for optionIndex = 1, shownCount, 1 do
        local btnIndex = g_ForgeGetCardBtnIndex(playerIndex, optionIndex)
        local iconBtnIndex = g_ForgeGetIconBtnIndex(playerIndex, optionIndex)
        exCustomBtnSetVisibilityForPlayer(playerName, btnIndex, 0)
        exCustomBtnRemoveForPlayer(playerName, btnIndex)
        exCustomBtnSetVisibilityForPlayer(playerName, iconBtnIndex, 0)
        exCustomBtnRemoveForPlayer(playerName, iconBtnIndex)
        exCustomTextUpdateVisibilityForPlayer(playerName,
            g_ForgeGetTextIndex(playerIndex, optionIndex), 0)
    end
end

function g_ForgeEnsureQueue(playerIndex)
    if g_ForgeQueue[playerIndex] == nil then
        g_ForgeQueue[playerIndex] = {}
    end
    return g_ForgeQueue[playerIndex]
end

-- 电脑玩家（无人操作的座位）拿到锻造器时不展开三选一面板，直接随机选一项 ——
function g_ForgeIsHumanSeat(playerIndex)
    if HextechRune ~= nil and HextechRune.IsHumanPlayer ~= nil then
        return HextechRune:IsHumanPlayer(playerIndex)
    end
    return true
end

function g_ForgeAutoPickForComputer(playerIndex, rarity, price)
    local options = g_ForgeDrawOptions(playerIndex, rarity)
    if getn(options) == 0 then
        -- 池子被禁兵种掏空：按实付价退回并跳过（与展开页同一兜底）。
        ExecuteAction('PLAYER_GIVE_MONEY', "Player_" .. playerIndex, price or g_ForgeCost)
        return false
    end
    local option = options[HextechRune:RandomIndex(getn(options))]
    local optionRarity = option.Rarity or rarity
    -- 电脑行为**不播报**：与电脑抽海克斯符文（GrantRandomRuneToComputer 全程静默）同一口径。
    g_ForgeApplyOption(playerIndex, option, optionRarity)
    -- 回收按钮上的累计值跟着刷新（电脑自己也看不到，但面板上是真实数据）。
    if RefreshRecycleBtnsForPlayer ~= nil then
        RefreshRecycleBtnsForPlayer(playerIndex)
    end
    -- 队列里还有就继续（属性叠属性叠属性会连开 6 / 10 次，不能只解一个）。
    g_ForgeShowNextInQueue(playerIndex)
    return true
end

-- 「不计代价」的玩家：和电脑玩家一样不开三选一面板，直接随机给一项属性。播报末尾接上这次拿到的属性。
function g_ForgeAutoPickNoChoice(playerIndex, rarity, price)
    local options = g_ForgeDrawOptions(playerIndex, rarity)
    if getn(options) == 0 then
        ExecuteAction('PLAYER_GIVE_MONEY', "Player_" .. playerIndex, price or g_ForgeCost)
        return false
    end
    local option = options[HextechRune:RandomIndex(getn(options))]
    local optionRarity = option.Rarity or rarity
    local label = g_ForgeApplyOption(playerIndex, option, optionRarity)
    if g_BroadcastToSideSeats ~= nil then
        g_BroadcastToSideSeats(playerIndex, Localization.get(
            "market.forge.bought_with_stat", playerIndex,
            Localization.get(g_ForgeRarityNameKey[rarity]), label), 10)
    end
    if RefreshRecycleBtnsForPlayer ~= nil then
        RefreshRecycleBtnsForPlayer(playerIndex)
    end
    -- 队列里还有就继续（与电脑那条路一样，一份一份解）。
    g_ForgeShowNextInQueue(playerIndex)
    return true
end

-- 展开队首。正在选（Current 还在）时不展开下一个：一个选完才轮到下一个。
function g_ForgeShowNextInQueue(playerIndex)
    if g_ForgeCurrent[playerIndex] ~= nil then
        return false
    end
    local queue = g_ForgeQueue[playerIndex]
    if queue == nil or getn(queue) == 0 then
        return false
    end
    local head = queue[1]
    tremove(queue, 1)
    -- 电脑玩家：不建卡、不展开面板，直接随机选一项。
    if not g_ForgeIsHumanSeat(playerIndex) then
        return g_ForgeAutoPickForComputer(playerIndex, head.Rarity, head.Price)
    end
    if g_ForgeIsNoChoicePlayer(playerIndex) then
        return g_ForgeAutoPickNoChoice(playerIndex, head.Rarity, head.Price)
    end
    return g_ForgeShowPage(playerIndex, head.Rarity, head.Price)
end

function g_ForgeShowPage(playerIndex, rarity, price)
    local options = g_ForgeDrawOptions(playerIndex, rarity)
    if getn(options) == 0 then
        -- 池子被禁兵种掏空（禁 3 类仍至少剩一个兵种，理论上到不了这里）：按实付价退回并跳过。
        ExecuteAction('PLAYER_GIVE_MONEY', "Player_" .. playerIndex, price or g_ForgeCost)
        return false
    end
    if g_ForgeApplyRuneTierLift ~= nil then
        g_ForgeApplyRuneTierLift(playerIndex, options, rarity)
    end
    g_ForgeToken[playerIndex] = (g_ForgeToken[playerIndex] or 0) + 1
    local token = g_ForgeToken[playerIndex]
    g_ForgeCurrent[playerIndex] = {
        Rarity = rarity,
        Options = options,
        Token = token,
    }
    g_ForgeClearCards(playerIndex)
    for i = 1, getn(options), 1 do
        g_ForgeCreateCard(playerIndex, i, rarity, options[i], getn(options))
    end
    g_ForgeCardShown[playerIndex] = true
    g_ForgeShownCount[playerIndex] = getn(options)
    -- 5 分钟安全锁：每玩家、每次展开各一颗令牌，手动选完令牌自然失效。
    if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
        SchedulerModule.delay_call(g_ForgeTimeoutTick, g_ForgeTimeoutFrames,
            { playerIndex, token })
    end
    return true
end

-- 超时兜底：令牌还对得上、且这一页还没选 → 随机选一项
function g_ForgeTimeoutTick(playerIndex, token)
    local current = g_ForgeCurrent[playerIndex]
    if current == nil or current.Token ~= token then
        return
    end
    g_ForgeChoose(playerIndex, HextechRune:RandomIndex(getn(current.Options)), true)
end

-- 「不计代价」：锻造器品质升一阶 —— 白银档概率整份均分给黄金与棱彩。
g_ForgeNoChoiceEffect = "forge_no_choice"

function g_ForgeIsNoChoicePlayer(playerIndex)
    if playerIndex == nil then
        return false
    end
    if HextechRune == nil or HextechRune.HasOwnedRuneEffect == nil then
        return false
    end
    return HextechRune:HasOwnedRuneEffect(playerIndex, g_ForgeNoChoiceEffect)
end

-- 本次抽品质用的权重：基础 50/40/10，再叠加玩家持有符文给的偏移，负数统一归零。
function g_ForgeGetRarityWeights(playerIndex)
    local weights = { g_ForgeRarityBase[1], g_ForgeRarityBase[2], g_ForgeRarityBase[3] }
    local owned = nil
    if HextechRune ~= nil and HextechRune.PlayerOwnedRunes ~= nil then
        owned = HextechRune.PlayerOwnedRunes[playerIndex]
    end
    if owned ~= nil then
        for i = 1, getn(owned), 1 do
            local shift = owned[i].ForgeRarityShift
            if shift ~= nil then
                weights[1] = weights[1] + (shift[1] or 0)
                weights[2] = weights[2] + (shift[2] or 0)
                weights[3] = weights[3] + (shift[3] or 0)
            end
        end
    end
    for i = 1, 3, 1 do
        if weights[i] < 0 then
            weights[i] = 0
        end
    end
    -- 已经为 0 的档位没有可搬的余量，这里只搬真正剩下的那部分，搬完照旧归一化。
    if weights[1] > 0 and g_ForgeIsNoChoicePlayer(playerIndex) then
        local movedSilver = weights[1] / 2
        weights[1] = 0
        weights[2] = weights[2] + movedSilver
        weights[3] = weights[3] + movedSilver
    end
    local total = 0
    for i = 1, 3, 1 do
        total = total + weights[i]
    end
    if total <= 0 then
        return { 1, 1, 1 }
    end
    return weights
end

function g_ForgeRollRarity(playerIndex)
    local weights = g_ForgeGetRarityWeights(playerIndex)
    local total = weights[1] + weights[2] + weights[3]
    local roll = GetRandomNumber() * total
    local accumulated = 0
    for i = 1, getn(g_ForgeRarityRolls), 1 do
        accumulated = accumulated + weights[i]
        if roll < accumulated then
            return g_ForgeRarityRolls[i].Rarity
        end
    end
    return g_ForgeRarityRolls[1].Rarity
end

-- 入队一次（不扣钱）：市场购买与符文赠送都走这里，所以品质一定按买家当前权重抽。
function g_ForgeEnqueueDraw(playerIndex, price)
    local rarity = g_ForgeRollRarity(playerIndex)
    tinsert(g_ForgeEnsureQueue(playerIndex),
        { Rarity = rarity, Price = price or g_ForgeCost })
    return rarity
end

-- 延迟展开队首：避开当前这一帧的收尾（符文页拆按钮 / 点击回调里重建按钮）。
function g_ForgeShowQueueLater(playerIndex, frames)
    if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
        SchedulerModule.delay_call(g_ForgeShowNextInQueue, frames or 15, { playerIndex })
    else
        g_ForgeShowNextInQueue(playerIndex)
    end
end

-- ===== 掷骰狂人的掉落暂存（附录 A.115.1）=====
-- 品质在入队时才抽（g_ForgeEnqueueDraw → g_ForgeRollRarity），与市场买锻造器同一套权重。
g_ForgeDiceManiacPending = {}
-- 每回合硬上限（不看品质）：兜住 4 份继承叠满 + 大战回合的极端情况。10 个 ≈ 25,000 元标价。
g_ForgeDiceManiacRoundCap = 10

-- 记一个名额（不抽品质、不建卡）；触顶后本回合后续判定直接丢弃，不累到下回合。
function g_ForgeQueueDiceManiacDrop(playerIndex)
    if playerIndex == nil then
        return false
    end
    local count = g_ForgeDiceManiacPending[playerIndex] or 0
    if count >= g_ForgeDiceManiacRoundCap then
        return false
    end
    g_ForgeDiceManiacPending[playerIndex] = count + 1
    return true
end

-- 回合开始结算（02_event.lua 的 OnRoundBegin 调用）：把上回合攒下的名额逐个入队（免费、品质现抽），
-- 队列本身一次只摆一页，选完一页由 g_ForgeChoose 接着摆下一张。
function g_ForgeRollDiceManiacDrops()
    for playerIndex = 1, 8, 1 do
        local count = g_ForgeDiceManiacPending[playerIndex]
        g_ForgeDiceManiacPending[playerIndex] = nil
        if count ~= nil and count > 0 then
            g_ForgeRegisterHandler()
            for i = 1, count, 1 do
                g_ForgeEnqueueDraw(playerIndex, 0)
            end
            -- 单人播报：只有本人能看到（小字，10 秒）。
            if exAddTextToPublicBoardForPlayer ~= nil then
                exAddTextToPublicBoardForPlayer("Player_" .. playerIndex,
                    Localization.get("market.forge.dice_maniac.gained", count), 10)
            end
            -- 45 帧（3 秒）：等回合开始的播报 / 符文页收尾走完再摆卡。
            g_ForgeShowQueueLater(playerIndex, 45)
        end
    end
end

-- 买到那一刻的队内播报（与买防御塔同一条通道）。
function g_ForgeBroadcastPurchase(playerIndex, rarity)
    if g_BroadcastToSideSeats == nil then
        return
    end
    g_BroadcastToSideSeats(playerIndex, Localization.get("market.forge.bought",
        playerIndex, Localization.get(g_ForgeRarityNameKey[rarity])), 10)
end

-- 购买入口（交易市场那一行调用）：扣钱 → 抽品质 → 入队 → 队列空闲就立刻展开。
function g_ForgePurchase(playerIndex, playerName)
    if g_EnableHextechRune ~= 1 then
        return false
    end
    if playerName == nil then
        playerName = "Player_" .. playerIndex
    end
    g_ForgeRegisterHandler()
    local price = g_ForgePriceForPlayer(playerIndex)
    local money = exPlayerGetCurrentMoney(playerName)
    if money == nil or tonumber(money) < price then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("market.forge.failed.insufficient.price", price), 5)
        return false
    end
    ExecuteAction('PLAYER_GIVE_MONEY', playerName, '-' .. price)
    local rarity = g_ForgeEnqueueDraw(playerIndex, price)
    if not g_ForgeIsNoChoicePlayer(playerIndex) then
        g_ForgeBroadcastPurchase(playerIndex, rarity)
    end
    -- 市场那一行也是在点击回调里调用的：同样延迟一帧以上再摆卡，避免与按钮收尾打架。
    g_ForgeShowQueueLater(playerIndex, 15)
    return true
end

-- 应用一项：属性进统计表；护甲同时写进 18_basics_exchange 的非符文护甲账本。
function g_ForgeApplyOption(playerIndex, option, rarity)
    -- B7（附录 A.111.12）：锻造器加成也可能在回合中途拿到，
    if HextechRune ~= nil then
        HextechRune.AssignmentSkipIds = {}
    end
    local stats = g_ForgeStatTable[rarity]
    if option.Kind == "unit" then
        g_ForgeGrantUnit(playerIndex, stats.unitTier)
        return Localization.get("market.forge.unit", format("%d", stats.unitTier))
    elseif option.Kind == "power" then
        g_ForgePowerBatch[playerIndex] = (g_ForgePowerBatch[playerIndex] or 0)
            + g_ForgeGetPowerGain(option, rarity)
        return Localization.get("recycle.forge.power", g_ForgePowerBatch[playerIndex])
    end
    local value = g_ForgeScaleValue(stats[option.Kind], option.Kind, option.LateMultiplier)
    local unitType = option.UnitType
    if option.Kind == "armor" then
        if g_ForgeArmor[playerIndex] == nil then
            g_ForgeArmor[playerIndex] = {}
        end
        g_ForgeArmor[playerIndex][unitType] =
            (g_ForgeArmor[playerIndex][unitType] or 0) + value
        if HextechRune ~= nil and HextechRune.AddPlayerUnitTypeArmorFlat ~= nil then
            HextechRune:AddPlayerUnitTypeArmorFlat(playerIndex, unitType, value)
        end
    else
        if g_ForgeStats[playerIndex] == nil then
            g_ForgeStats[playerIndex] = {}
        end
        local unitStats = g_ForgeStats[playerIndex][unitType]
        if unitStats == nil then
            unitStats = { dmg = 0, as = 0, hp = 0, spd = 0, rng = 0 }
            g_ForgeStats[playerIndex][unitType] = unitStats
        end
        unitStats[option.Kind] = (unitStats[option.Kind] or 0) + value
    end
    return g_ForgeOptionLabel(option, rarity)
end

function g_ForgeChoose(playerIndex, optionIndex, isTimeout)
    local current = g_ForgeCurrent[playerIndex]
    if current == nil then
        return false
    end
    local option = current.Options[optionIndex]
    if option == nil then
        return false
    end
    local rarity = current.Rarity
    local optionRarity = option.Rarity or rarity
    g_ForgeCurrent[playerIndex] = nil
    g_ForgeClearCards(playerIndex)
    local label = g_ForgeApplyOption(playerIndex, option, optionRarity)
    -- 属性类的效果直接看四个回收按钮的悬浮框）。
    if isTimeout then
        exAddTextToPublicBoardForPlayer("Player_" .. playerIndex,
            Localization.get("market.forge.timeout", label), 10)
    end
    -- 回收按钮上的累计值跟着刷新（四个分类各刷自己那一份）。
    if RefreshRecycleBtnsForPlayer ~= nil then
        RefreshRecycleBtnsForPlayer(playerIndex)
    end
    -- 所以下一张一律延迟 15 帧再摆。
    g_ForgeShowQueueLater(playerIndex, 15)
    return true
end

-- 随机单位：池子与重组器完全同源（阶级池 + T4 的稀有池 5%），禁兵种/禁海自动过滤。
function g_ForgeGrantUnit(playerIndex, tier)
    if HextechRune == nil or HextechRune.GetRecombobulatorPool == nil then
        return nil
    end
    local pool = HextechRune:GetRecombobulatorPool("tier", tier)
    if tier >= 4 and getn(pool) > 0
        and GetRandomNumber() < HextechRune.RecombobulatorRareChance then
        local rarePool = HextechRune:GetRecombobulatorPool("rare")
        if getn(rarePool) > 0 then
            pool = rarePool
        end
    end
    if getn(pool) == 0 then
        -- 兜底往下找一阶（禁兵种/禁海把该阶池子掏空时）
        for fallbackTier = tier - 1, 1, -1 do
            pool = HextechRune:GetRecombobulatorPool("tier", fallbackTier)
            if getn(pool) > 0 then
                break
            end
        end
    end
    local playerName = "Player_" .. playerIndex
    if getn(pool) == 0 then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("market.forge.no_unit"), 8)
        return nil
    end
    local unitIndex = pool[HextechRune:RandomIndex(getn(pool))]
    local unitType = UNITLIST[unitIndex]
    -- 摇光走「赠送」口径：要同步多开一个单位池位，否则会被池上限压掉。
    if unitType == "CelestialAdvanceAircraftTech4"
        and RecordPlayerGrantedYaoguang ~= nil then
        RecordPlayerGrantedYaoguang(playerIndex, 1)
    end
    HextechRune:GrantPoachUnit(playerIndex, unitIndex, 1)
    return unitType
end

-- 单兵种修正器（多份锻造器已经在统计表里做加法，一个兵种只需要一个修正器）。
-- 返回 nil 表示这个兵种还没吃到任何属性锻造器。
function g_ForgeGetUnitModifier(playerIndex, unitType)
    local bucket = g_ForgeStats[playerIndex]
    if bucket == nil then
        return nil
    end
    local total = bucket[unitType]
    if total == nil then
        return nil
    end
    local dmg = total.dmg or 0
    local as = total.as or 0
    local hp = total.hp or 0
    local rng = total.rng or 0
    -- 只看这四项：移速由 g_ForgeGetUnitSpeedModifier 单独出修正器，只买了移速的兵种这里返回 nil。
    if dmg == 0 and as == 0 and hp == 0 and rng == 0 then
        return nil
    end
    local cache = g_ForgeModifierCache[playerIndex]
    if cache == nil then
        cache = {}
        g_ForgeModifierCache[playerIndex] = cache
    end
    -- 签名里不含 spd：移速已经拆到单独的 g_ForgeGetUnitSpeedModifier，这枚只管另外四个。
    local signature = dmg .. "|" .. as .. "|" .. hp .. "|" .. rng
    local entry = cache[unitType]
    if entry ~= nil and entry.Sig == signature then
        return entry.Modifier
    end
    local modifier = exAttributeModifierCreate({
        DAMAGE_MULT = 1 + dmg / 100,
        RATE_OF_FIRE = 1 + as / 100,
        HEALTH_MULT = 1 + hp / 100,
        RANGE = 1 + rng / 100,
        VISION = 1 + rng / 100,
    }, 1)
    cache[unitType] = { Sig = signature, Modifier = modifier }
    return modifier
end

-- 实测：移速必须**单独一枚只带 SPEED 的修正器**，和其它属性塞在同一枚里会被吃掉
g_ForgeSpeedModifierCache = {}

function g_ForgeGetUnitSpeedModifier(playerIndex, unitType)
    local bucket = g_ForgeStats[playerIndex]
    if bucket == nil then
        return nil
    end
    local total = bucket[unitType]
    if total == nil then
        return nil
    end
    local spd = total.spd or 0
    if spd <= 0 then
        return nil
    end
    local cache = g_ForgeSpeedModifierCache[playerIndex]
    if cache == nil then
        cache = {}
        g_ForgeSpeedModifierCache[playerIndex] = cache
    end
    local entry = cache[unitType]
    if entry ~= nil and entry.Value == spd then
        return entry.Modifier
    end
    local modifier = exAttributeModifierCreate({ SPEED = 1 + spd / 100 }, 1)
    cache[unitType] = { Value = spd, Modifier = modifier }
    return modifier
end

-- 出兵/补充军队时挂载（04_buff.lua 的 ApplyOwnedRunesToNewAssignments 调）。
-- 帝国那几只双形态单位（天狗 = 载具+飞机、海翼 = 海军+空军）本来就该同时吃到两条线的加成，
HextechRune.ApplyForgeBuffToAssignments = function(self, assignments, typeLookup)
    if g_EnableHextechRune ~= 1 then
        return
    end
    if assignments == nil or typeLookup == nil then
        return
    end
    for i = 1, getn(assignments), 1 do
        local assignment = assignments[i]
        local unit = assignment.Unit
        if unit ~= nil and ObjectIsAlive(unit) then
            local applied = assignment.AppliedRunes
            if applied == nil then
                applied = {}
                assignment.AppliedRunes = applied
            end
            if applied.forge == nil then
                local objectId = ObjectGetId(unit)
                local appliedCount = 0
                for unitTypeIndex = 1, getn(g_ForgeUnitTypes), 1 do
                    local unitType = g_ForgeUnitTypes[unitTypeIndex]
                    local lookup = typeLookup[unitType]
                    if lookup ~= nil and lookup[objectId] == true then
                        local modifier = g_ForgeGetUnitModifier(assignment.PlayerIndex,
                            unitType)
                        if modifier ~= nil then
                            ObjectLoadAttributeModifier(unit, modifier,
                                g_ForgeModifierDuration)
                            appliedCount = appliedCount + 1
                        end
                        -- 移速单独一枚（见 g_ForgeGetUnitSpeedModifier）：与银·疾驰同款单键写法。
                        local speedModifier = g_ForgeGetUnitSpeedModifier(
                            assignment.PlayerIndex, unitType)
                        if speedModifier ~= nil then
                            ObjectLoadAttributeModifier(unit, speedModifier,
                                g_ForgeModifierDuration)
                            appliedCount = appliedCount + 1
                        end
                    end
                end
                if appliedCount > 0 then
                    applied.forge = true
                end
            end
        end
    end
end

-- 回收按钮上的累计展示（每个兵种各一份；没买过返回空串 → 按钮只显示原本文案）
function g_ForgeGetSummaryText(playerIndex, unitType)
    local parts = {}
    local bucket = g_ForgeStats[playerIndex]
    local stats = bucket ~= nil and bucket[unitType] or nil
    if stats ~= nil then
        for kindIndex = 1, getn(g_ForgeStatKinds), 1 do
            local kind = g_ForgeStatKinds[kindIndex]
            local value = stats[kind] or 0
            if value > 0 then
                tinsert(parts, Localization.get(g_ForgeStatTextKey[kind],
                    g_ForgeValueText(kind, value)))
            end
        end
    end
    local armorTable = g_ForgeArmor[playerIndex]
    if armorTable ~= nil and (armorTable[unitType] or 0) > 0 then
        tinsert(parts, Localization.get(g_ForgeStatTextKey.armor,
            g_ForgeValueText("armor", armorTable[unitType])))
    end
    if getn(parts) == 0 then
        return ""
    end
    local joined = parts[1]
    for i = 2, getn(parts), 1 do
        joined = joined .. " " .. parts[i]
    end
    return Localization.get("recycle.forge.prefix", joined)
end

-- 点击分派：卡框按钮与图标按钮都算点这张卡（与海克斯三选一同口径）
function g_ForgeHandleClick(playerName, index)
    local playerIndex = nil
    local optionIndex = nil
    if index > g_ForgeCardBtnBase
        and index <= g_ForgeCardBtnBase + g_ForgeOptionsPerPage * 8 then
        local offset = index - g_ForgeCardBtnBase - 1
        playerIndex = floor(offset / g_ForgeOptionsPerPage) + 1
        optionIndex = mod(offset, g_ForgeOptionsPerPage) + 1
    elseif index > g_ForgeIconBtnBase
        and index <= g_ForgeIconBtnBase + g_ForgeOptionsPerPage * 8 then
        local offset = index - g_ForgeIconBtnBase - 1
        playerIndex = floor(offset / g_ForgeOptionsPerPage) + 1
        optionIndex = mod(offset, g_ForgeOptionsPerPage) + 1
    elseif index > g_ForgeExtraCardBase
        and index <= g_ForgeExtraCardBase + 8 then
        -- 精挑细选的第 4 张（卡框）
        playerIndex = index - g_ForgeExtraCardBase
        optionIndex = g_ForgeOptionsPerPage + 1
    elseif index > g_ForgeExtraIconBase
        and index <= g_ForgeExtraIconBase + 8 then
        -- 精挑细选的第 4 张（图标按钮）
        playerIndex = index - g_ForgeExtraIconBase
        optionIndex = g_ForgeOptionsPerPage + 1
    else
        return nil
    end
    if playerIndex == nil or optionIndex == nil then
        return nil
    end
    if playerName ~= "Player_" .. playerIndex then
        return nil
    end
    if g_ForgeCurrent[playerIndex] == nil then
        return nil
    end
    g_ForgeChoose(playerIndex, optionIndex, false)
    return true
end

-- ButtonManager 的处理器是一个列表，这里额外挂一个，不影响海克斯符文那条。
function g_ForgeRegisterHandler()
    if g_ForgeHandlerRegistered then
        return
    end
    if ButtonManager == nil or ButtonManager.RegisterCustomButtonHandler == nil then
        return
    end
    g_ForgeHandlerRegistered = true
    ButtonManager:RegisterCustomButtonHandler(g_ForgeHandleClick)
end

-- ===== 锻体（棱彩·不可重复，附录 A.115.2）：拿到时送 3 个锻造器 =====
-- 折扣本身不落状态，价格永远按「持有份数」现算（见文件头的 g_ForgePriceForPlayer）；
-- 这里只负责一次性发次数，走的是与「属性！」完全相同的路径。
function HextechRune.GrantForgeDiscount(self, playerIndex)
    self:GrantForgeDraws(playerIndex, { ForgeDrawCount = 3 })
end

-- ===== 符文赠送锻造器次数（属性！/ 属性叠属性 / 属性叠属性叠属性，见 01_rune_pool.lua）=====
function HextechRune.GrantForgeDraws(self, playerIndex, rune)
    if g_EnableHextechRune ~= 1 then
        return
    end
    g_ForgeRegisterHandler()
    local count = rune.ForgeDrawCount or 1
    if count < 1 then
        return
    end
    for i = 1, count, 1 do
        g_ForgeEnqueueDraw(playerIndex)
    end
    -- 延迟一帧再展开：选符文那一刻符文页正在拆按钮，同一帧里插卡会跟它的收尾打架。
    if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
        SchedulerModule.delay_call(g_ForgeShowNextInQueue, 15, { playerIndex })
    else
        g_ForgeShowNextInQueue(playerIndex)
    end
end
