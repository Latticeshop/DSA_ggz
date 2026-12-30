-- 讲解见 analysis/地图注释说明文档.md 附录 A.10

angel_money = 0
devil_money = 0
devil_surrender = 0
angel_surrender = 0

g_AlliedSuperWeaponBuilt = {
    [1] = 0,
    [2] = 0,
    [3] = 0,
    [4] = 0,
    [5] = 0,
    [6] = 0,
    [7] = 0,
    [8] = 0,
}

g_ProductionBonus_JapanGet = {
    [1] = 0,
    [2] = 0,
    [3] = 0,
    [4] = 0,
    [5] = 0,
    [6] = 0,
    [7] = 0,
    [8] = 0,
}

-- 帝国「天皇协议3级」→ 全体坦克护盾技能（第三个按钮）的解锁标志。
g_JapanShieldGet = g_JapanShieldGet or {
    [1] = 0,
    [2] = 0,
    [3] = 0,
    [4] = 0,
    [5] = 0,
    [6] = 0,
    [7] = 0,
    [8] = 0,
}

-- 苏联「磁力奇点」协议 → 第三个按钮「信标伊尔」的解锁标志。
g_SovietMagneticSingularityGet = g_SovietMagneticSingularityGet or {
    [1] = 0,
    [2] = 0,
    [3] = 0,
    [4] = 0,
    [5] = 0,
    [6] = 0,
    [7] = 0,
    [8] = 0,
}

g_ProductionBonus_SovietGet = {
    [1] = 0,
    [2] = 0,
    [3] = 0,
    [4] = 0,
    [5] = 0,
    [6] = 0,
    [7] = 0,
    [8] = 0,
}

-- 回收倍率由经济倍率决定；苏联大生产按本队已获得协议的人数统一折算。
-- 这样即使队内最低生产成本降至 65%，回收仍只返还该成本的基础比例。
g_RecycleEconomicRate = {
    [0.5] = 0.9,
    [1] = 0.7,
    [1.5] = 0.5,
    [2] = 0.35,
}
g_DefaultRecycleRate = 0.7

g_SovietProductionCostFactor = {
    [0] = 1,
    [1] = 0.75,
    [2] = 0.7,
    [3] = 0.65,
    [4] = 0.6,
}

function GetBaseRecycleRate(economicMultiplier)
    economicMultiplier = economicMultiplier or exModeGetCheatMultiplier()
    local matchedRate = g_RecycleEconomicRate[economicMultiplier]
    if matchedRate ~= nil then
        return matchedRate
    end
    return g_DefaultRecycleRate
end

-- 符文数值同样按经济倍率缩放，避免高倍经济下符文收益相对造价缩水。
g_HextechRecycleBonusRate = {
    [0.5] = 0.1,
    [1] = 0.2,
    [1.5] = 0.3,
    [2] = 0.4,
}
g_DefaultHextechRecycleBonusRate = 0.2

g_CombustionInterestMoney = {
    [0.5] = 2,
    [1] = 3,
    [1.5] = 4,
    [2] = 6,
}
g_DefaultCombustionInterestMoney = 3

g_StartingFundsMoney = {
    [0.5] = 5000,
    [1] = 10000,
    [1.5] = 15000,
    [2] = 20000,
}
g_DefaultStartingFundsMoney = 10000

function GetStartingFundsMoney()
    local matchedMoney = g_StartingFundsMoney[exModeGetCheatMultiplier()]
    if matchedMoney ~= nil then
        return matchedMoney
    end
    return g_DefaultStartingFundsMoney
end

function GetHextechRecycleBonusRate()
    local matchedRate = g_HextechRecycleBonusRate[exModeGetCheatMultiplier()]
    if matchedRate ~= nil then
        return matchedRate
    end
    return g_DefaultHextechRecycleBonusRate
end

function GetCombustionInterestMoney()
    local matchedMoney = g_CombustionInterestMoney[exModeGetCheatMultiplier()]
    if matchedMoney ~= nil then
        return matchedMoney
    end
    return g_DefaultCombustionInterestMoney
end

function GetTeamSovietProductionBonusCount(playerIndex)
    -- 8 人：按阵营座位表统计，不再「取前 3 席」（第 4 席会被漏掉，影响回收倍率）
    local sideSeats = g_SideSeatsOf(g_SeatToSide(playerIndex))
    local count = 0
    for i = 1, 4, 1 do
        if g_ProductionBonus_SovietGet[sideSeats[i]] == 1 then
            count = count + 1
        end
    end
    return count
end

function GetRecycleRate(playerIndex)
    -- 纯抽卡模式有生产余额限制，不应用大生产削减。
    if g_DrawMode == 2 or g_DrawMode == 3 then
        return GetBaseRecycleRate()
    end
    local productionBonusCount = GetTeamSovietProductionBonusCount(playerIndex)
    -- 查不到这一档就退回最高档：乘法里出现 nil 会抛
    local costFactor = g_SovietProductionCostFactor[productionBonusCount]
    if costFactor == nil then
        costFactor = g_SovietProductionCostFactor[4] or g_SovietProductionCostFactor[3] or 1
    end
    return GetBaseRecycleRate() * costFactor
end

g_ProductionBonus_JapanWeaponEnable = {
    [1] = 1,
    [2] = 1,
    [3] = 1,
    [4] = 1,
    [5] = 1,
    [6] = 1,
    [7] = 1,
    [8] = 1,
}

-- 全体护盾的目标：载具 / 大型载具 / 舰船（原口径只有 VEHICLE，实测套盾武器对舰船同样生效，
g_VehicleFilter = CreateObjectFilter({
    Rule="ANY",
    Relationship="SAME_PLAYER",
    Include="VEHICLE HUGE_VEHICLE SHIP",
})

g_MoneyBonusTargetFilter = CreateObjectFilter({
    Rule="ANY",
    Relationship="SAME_PLAYER",
    Include="VEHICLE INFANTRY HUGE_VEHICLE",
    Exclude="IGNORE_IN_AI_HUNT_TACTIC DEBRIS SHIP"
})

g_CelestialSuperWeapon_Get = {
    [1] = 0,
    [2] = 0,
    [3] = 0,
    [4] = 0,
    [5] = 0,
    [6] = 0,
    [7] = 0,
    [8] = 0,
}

g_CelestialSuperWeapon_CelestialWeaponEnable = {
    [1] = 1,
    [2] = 1,
    [3] = 1,
    [4] = 1,
    [5] = 1,
    [6] = 1,
    [7] = 1,
    [8] = 1,
}

g_angelButtonClickHistory = {}
g_evilButtonClickHistory = {}

g_CelestialEngineerRepairDroneIndex = 1;

g_VehicleInfantryAircraftFilter = CreateObjectFilter({
    Rule="ANY",
    Relationship="SAME_PLAYER",
    Include="INFANTRY VEHICLE AIRCRAFT",
})

function onCenterTopBtnClickEvent(playerName, btnIndex)
    ButtonManager:OnClick(playerName, btnIndex)
end

g_AutoSurrender = {
    PlayerInitiallyPresent = { 0, 0, 0, 0, 0, 0, 0, 0 },
    PlayerNowDied = { 0, 0, 0, 0, 0, 0, 0, 0 },
    DidPlayerAutoSurrender = { 0, 0, 0, 0, 0, 0, 0, 0 },
}
g_SurrenderUsed = g_SurrenderUsed
    or { false, false, false, false, false, false, false, false }
function CenterTopBtnFunc_InitializeAutoSurrender()
    for i = 1, 8, 1 do
        local playerName = "Player_" .. i
        -- check if player has at least one structure
        local previous = SetWorldBuilderThisPlayer(1)
        local structures, count = CopyPlayerRegisteredObjectSet(playerName, "STRUCTURES")
        SetWorldBuilderThisPlayer(previous)
        if count > 0 then
            g_AutoSurrender.PlayerInitiallyPresent[i] = 1
        end
    end
    SchedulerModule.call_every_x_frame(function()
        for i = 1, 8, 1 do
            local playerName = "Player_" .. i
            local previous = SetWorldBuilderThisPlayer(1)
            local structures, count = CopyPlayerRegisteredObjectSet(playerName, "STRUCTURES")
            SetWorldBuilderThisPlayer(previous)
            if count == 0 and g_AutoSurrender.PlayerInitiallyPresent[i] == 1
                and (g_PlayerSpectator == nil or g_PlayerSpectator[i] ~= true) then
                g_AutoSurrender.PlayerNowDied[i] = 1
                -- 自动发起一次投降
                if g_AutoSurrender.DidPlayerAutoSurrender[i] ~= 1 then
                    g_AutoSurrender.DidPlayerAutoSurrender[i] = 1
                    local previous2 = SetWorldBuilderThisPlayer(1)
                    local civilianStructures, civilianStructureCount = CopyPlayerRegisteredObjectSet("PlyrCivilian", "STRUCTURES")
                    local creepStructures, creepStructureCount = CopyPlayerRegisteredObjectSet("PlyrCreeps", "STRUCTURES")
                    SetWorldBuilderThisPlayer(previous2)
                    if civilianStructureCount > 0 and creepStructureCount > 0 then
                        RequestSurrender(i, true)
                    end
                end
            end
        end
    end, 15, nil)
end

function g_SurrenderResetVotes(side)
    if side == "angel" then
        angel_surrender = 0
    else
        devil_surrender = 0
    end
end

function g_SurrenderAddVote(side, delta)
    if side == "angel" then
        angel_surrender = angel_surrender + delta
    else
        devil_surrender = devil_surrender + delta
    end
end

function RequestSurrender(playerIndex, isAutoSurrender)
    if not g_BeginSurrenderVoteGuard(playerIndex, isAutoSurrender) then
        return false
    end
    local side, sideName, sideAiPlayer = "devil", Localization.get("side.devil"), "PlyrCivilian"
    if g_IsAngelSeat(playerIndex) then
        side, sideName, sideAiPlayer = "angel", Localization.get("side.angel"), "PlyrCreeps"
    end
    -- 每次发起都从 0 重新计票：同侧 4 席每人全局各能发起一次，
    -- 不复位会把上一轮没通过的票数带进本轮，和「本次投票投降大于战斗」的规则不符。
    g_SurrenderResetVotes(side)
    exEnableWBScript(format("%s/%s_surrender", sideAiPlayer, side))
    exAddTextToPublicBoard(Localization.get("surrender.public.start", sideName, playerIndex), 10)
    local voteText = Localization.get("surrender.vote_text")
    local voteSeats = g_SideSeatsOf(g_SeatToSide(playerIndex))
    for i = 1, 4, 1 do
        local p = voteSeats[i]
        if g_PlayerSpectator == nil or g_PlayerSpectator[p] ~= true then
            local targetPlayerName = format("Player_%d", p)
            exHideCustomBtnChoiceDialogForPlayer(targetPlayerName)
            exHideLongTextDialogForPlayer(targetPlayerName)
            exShowLongTextDialogForPlayer(targetPlayerName, 200 + p, voteText, Localization.get("surrender.choice.surrender"), Localization.get("surrender.choice.pass"), Localization.get("surrender.choice.fight"))
        end
    end
    if isAutoSurrender then
        exAddTextToPublicBoard(Localization.get("surrender.public.auto", sideName, playerIndex), 30)
        -- 基地被推平的席位由脚本代投一票"投降"，要和真人点击记在同一个计数器上。
        g_SurrenderAddVote(side, 1)
    end
    return true
end

function CenterTopBtnFunc_CreateInitialButtons(playerIndex)
    local playerName = "Player_" .. playerIndex
    local buttons = {}
    -- 技能组按「本边第几个真人」压缩发放（1v1 = 2 项、2v2 = 4 项、满 8 人 = 8 项），
    -- 不能直接用 playerIndex 取值，否则空位会把后面玩家的技能组挤到另一项上。
    local preselectedSkillIndex = BtnChoiceDialogEventFunc_GetSkillIndexForPlayer(playerIndex)
    local preselectedPlayerSkillKind = nil
    if preselectedSkillIndex ~= nil then
        preselectedPlayerSkillKind = g_PreselectedSkillIndices[preselectedSkillIndex]
    end
    local skillDisabled = (g_PreselectedSkillIndices ~= nil
        and g_PreselectedSkillIndices.IsDisabled == true)
    if not skillDisabled then
        if preselectedPlayerSkillKind ~= nil then
            CenterTopBtnFunc_CreatePlayerSkillButtons(playerIndex, preselectedPlayerSkillKind)
        else
            buttons[1] = CreateButton({
                PlayerName = playerName,
                PlayerIndex = playerIndex,
                ButtonIndex = 1,
                IconId = 'Button_Toggle_Power',
                Title = Localization.get("button.choose_skill.title"),
                Description = Localization.get("button.choose_skill.description"),
                IsEnabled = true,
                IsHighlighted = true,
                OnClick = function(self)
                    BtnChoiceDialogEventFunc_ShowPlayerChooseSkillDialog(self.PlayerName)
                    return true
                end
            })
        end
    end
    -- 第三个阵营技能按钮不再强制自身阵营：按已拥有的技能决定（见
    -- CenterTopBtnFunc_CreateFactionSkillButton）。开局未解锁时留空，解锁后出现。
    buttons[3] = CenterTopBtnFunc_CreateFactionSkillButton(playerIndex)
    buttons[4] = CreateButton({
        PlayerName = playerName,
        PlayerIndex = playerIndex,
        ButtonIndex = 4,
        IconId = 'Button_PlayerPower_FreeTrade',
        Title = Localization.get("button.market.title"),
        Description = Localization.get("button.market.description"),
        IsEnabled = true,
        OnClick = function(self)
            BtnChoiceDialogEventFunc_ShowMarketDialog(self.PlayerIndex)
            return true
        end
    })
    -- 按钮 5：海克斯面板（仅在启用海克斯符文时启用；未启用时禁用显示）
    buttons[5] = CenterTopBtnFunc_CreateHextechPanelButton(playerIndex)
    buttons[6] = CreateButton({
        PlayerName = playerName,
        PlayerIndex = playerIndex,
        ButtonIndex = 6,
        IconId = g_HuoHuo_ImageId,
        Title = Localization.get("button.surrender.title"),
        Description = Localization.get("button.surrender.description"),
        SharedCooldownId = 'surrender',
        SharedCooldownSeconds = 3,
        IsEnabled = true,
        OnClick = function(self)
            g_OpenSurrenderSpectateMenu(self.PlayerIndex)
            return true
        end
    })
    
    for i = 1, 8, 1 do
        local button = buttons[i]
        if button then
            ButtonManager:SetButton(button)
        end
    end
    -- 如果解锁事件早于按钮初始化发生，则在初始按钮创建后按已记录状态重新解锁。
    CenterTopBtnFunc_UpdatePlayer3rdButton(playerIndex)
end

-- 创建海克斯面板按钮（按钮 5）。仅在启用海克斯符文（g_EnableHextechRune == 1）时启用。
-- 点击后展开/收起海克斯面板（显示上三/下三玩家拥有的海克斯符文）。
function CenterTopBtnFunc_CreateHextechPanelButton(playerIndex)
    local playerName = "Player_" .. playerIndex
    local enabled = 0
    if g_EnableHextechRune == 1
        or (tonumber(exCounterGetByName("lvc")) or 0) >= 3 then
        enabled = 1
    end
    local button = CreateButton({
        PlayerName = playerName,
        PlayerIndex = playerIndex,
        ButtonIndex = 5,
        IconId = 'Button_SovietChiefScientist',
        Title = Localization.get("button.hextech_panel.title"),
        Description = Localization.get("button.hextech_panel.description"),
        IsEnabled = (enabled == 1),
        OnClick = function(self)
            HextechRune:TogglePanel(self.PlayerIndex)
            return true
        end
    })
    return button
end

-- 按当前 g_EnableHextechRune 刷新 6 个玩家的海克斯面板按钮（启用/禁用）。
-- 在地图加载后（g_EnableHextechRune 由开局配置决定）调用，使按钮 5 状态与配置一致。
function CenterTopBtnFunc_UpdateHextechPanelButton()
    for i = 1, 8, 1 do
        local button = CenterTopBtnFunc_CreateHextechPanelButton(i)
        if button then
            button:FormatText()
            ButtonManager:SetButton(button)
        end
    end
end

function CenterTopBtnFunc_CreatePlayerSkillButtons(playerIndex, kind)
    local buttons = {}
    if kind == 1 then
        buttons[1] = CreateDestructionButton(playerIndex)
        buttons[2] = CreateDamoclesSwordButton(playerIndex)
    elseif kind == 2 then
        buttons[1] = CreateIronCurtainButton(playerIndex)
        buttons[2] = CreateTimeStopButton(playerIndex)
    elseif kind == 3 then
        buttons[1] = CreateDragonshipButton(playerIndex)
        buttons[2] = CreateAirMarshalButton(playerIndex)
    elseif kind == 4 then
        buttons[1] = CreateSpawnArmyImmediatelyButton(playerIndex)
        buttons[2] = CreateNanoMaintainHiveButton(playerIndex)
    elseif kind == 5 then
        buttons[1] = CreateHydraButton(playerIndex)
        buttons[2] = CreateSnowstormButton(playerIndex)
    elseif kind == 6 then
        buttons[1] = CreateRepeatEnemySpecialPowerButton(playerIndex)
        buttons[2] = CreateRepeatSelfSpecialPowerButton(playerIndex)
    else
        exMessageAppendToMessageArea(Localization.get("error.invalid_kind"))
        return
    end
    local mateSeats = g_SideSeatsOf(g_SeatToSide(playerIndex))
    for j = 1, 2 do
        for k = 1, 4 do
            exAddTextToPublicBoardForPlayer("Player_" .. mateSeats[k], Localization.get("button.skill_selected", playerIndex, buttons[j].Title), 8)
        end
    end

    -- 技能组按钮打标，供 ButtonManager 的释放钩子与电脑镜像识别（见附录 D.7）
    for j = 1, 2, 1 do
        if buttons[j] ~= nil then
            buttons[j].SkillKind = kind
        end
    end
    -- “终极刷新”可能早于技能组选择获得；创建技能时补上此前累计的次数。
    if HextechRune ~= nil and HextechRune.ApplyUltimateRefreshToButtons ~= nil then
        HextechRune:ApplyUltimateRefreshToButtons(playerIndex, buttons)
    end
    ButtonManager:SetButton(buttons[1])
    ButtonManager:SetButton(buttons[2])
    -- 自选技能组模式：给对面板电脑补同一组（见附录 D.8）
    if g_OnPlayerSkillGroupAssigned ~= nil then
        g_OnPlayerSkillGroupAssigned(playerIndex, kind)
    end
end

function CenterTopBtnFunc_CreateFactionSkillButton(playerIndex)
    local playerSide = g_PlayerSide[playerIndex]
    local hasAllied = g_AlliedSuperWeaponBuilt[playerIndex] == 1
    -- 帝国护盾技能：改由「天皇协议3级」解锁。
    local hasJapan = g_JapanShieldGet ~= nil and g_JapanShieldGet[playerIndex] == 1
    local hasCelestial = g_CelestialSuperWeapon_Get[playerIndex] == 1
    -- 苏联：协议「磁力奇点」解锁的第三个按钮「信标伊尔」
    local hasIlBeacon = g_SovietMagneticSingularityGet ~= nil
        and g_SovietMagneticSingularityGet[playerIndex] == 1
    -- 拥有多个技能时以自身阵营为主
    if playerSide == 1 and hasAllied then
        return CreateChronosphereButton(playerIndex)
    elseif playerSide == 2 and hasIlBeacon then
        return CreateIlBeaconButton(playerIndex)
    elseif playerSide == 3 and hasJapan then
        return CreateJapanShieldButton(playerIndex)
    elseif playerSide == 4 and hasCelestial then
        return CreateCelestialMoraleButton(playerIndex)
    end
    -- 自身阵营技能未解锁时，先使用其它已拥有的技能
    if hasAllied then
        return CreateChronosphereButton(playerIndex)
    elseif hasIlBeacon then
        return CreateIlBeaconButton(playerIndex)
    elseif hasJapan then
        return CreateJapanShieldButton(playerIndex)
    elseif hasCelestial then
        return CreateCelestialMoraleButton(playerIndex)
    end
    return nil
end

function CenterTopBtnFunc_UpdatePlayer3rdButton(playerIndex)
    if g_PlayerSpectator ~= nil and g_PlayerSpectator[playerIndex] == true then
        return
    end
    local playerName = "Player_" .. playerIndex
    local button = CenterTopBtnFunc_CreateFactionSkillButton(playerIndex)
    if button then
        button.IsLocked = false
        button.IsEnabled = true
        -- 描述统一在这里定：超时空突袭按剩余冷却回合数重算，其余按钮沿用 UnlockedDescription
        g_ApplyUnlockedButtonDescription(button)
        button:FormatText()
        ButtonManager:SetButton(button)
    end
end

function CenterTopBtnFunc_UnlockChronosphere(playerIndex)
    if type(playerIndex) ~= "number" or playerIndex < 1 or playerIndex > 8 then
        return false
    end
    g_AlliedSuperWeaponBuilt[playerIndex] = 1
    CenterTopBtnFunc_UpdatePlayer3rdButton(playerIndex)
    return true
end

function CreateDestructionButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 1,
        IconId = 'Button_SovietTeslaMissile',
        Title = Localization.get("button.destruction.title"),
        Description = Localization.get("button.destruction.description"),
        IsEnabled = true,
        MaxUseCount = 1,
        SharedCooldownId = "destruction",
        SharedCooldownSeconds = 5,
        OnClick = function(self)
            return RequestDestruction(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

function CreateDamoclesSwordButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 2,
        IconId = 'Button_CelestialPantaOrbitalStrike',
        Title = Localization.get("button.damocles.title"),
        Description = Localization.get("button.damocles.description"),
        IsEnabled = true,
        MaxUseCount = 2,
        CooldownSeconds = 10,
        SharedCooldownId = "damoclessword",
        SharedCooldownSeconds = 10,
        OnClick = function(self)
            return RequestDamoclesSword(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

function CreateIronCurtainButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 1,
        IconId = 'Button_PlayerPower_IronCurtain',
        Title = Localization.get("button.iron_curtain.title"),
        Description = Localization.get("button.iron_curtain.description"),
        IsEnabled = true,
        MaxUseCount = 2,
        CooldownSeconds = 10,
        SharedCooldownId = "ironcurtain",
        SharedCooldownSeconds = 10,
        OnClick = function(self)
            return RequestIronCurtain(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

function CreateTimeStopButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 2,
        IconId = 'AUA_Timebelt',
        Title = Localization.get("button.time_stop.title"),
        Description = Localization.get("button.time_stop.description"),
        IsEnabled = true,
        MaxUseCount = 2,
        CooldownSeconds = 10,
        SharedCooldownId = "timestop",
        SharedCooldownSeconds = 10,
        OnClick = function(self)
            return RequestTimeStop(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

function CreateDragonshipButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 1,
        IconId = 'CEL_DragonShipLand',
        Title = Localization.get("button.dragonship.title"),
        Description = Localization.get("button.dragonship.description"),
        UnlockedDescription = Localization.get("button.dragonship.unlocked_description"),
        IsLocked = true,
        MaxUseCount = 2,
        CooldownRounds = 1,
        SharedCooldownId = "dragonship",
        SharedCooldownSeconds = 5,
        DragonshipNumber = 1,
        OnClick = function(self)
            if RequestDragonShip(self.PlayerIndex, self.DragonshipNumber) then
                self.DragonshipNumber = 2
                return true
            end
            return nil
        end,
    }
    buttonData.IsLocked = false
    buttonData.IsEnabled = true
    buttonData.Description = buttonData.UnlockedDescription
    return CreateButton(buttonData)
end

function CreateAirMarshalButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 2,
        IconId = 'Button_SovietInterceptorAircraft',
        Title = Localization.get("button.air_marshal.title"),
        Description = Localization.get("button.air_marshal.description"),
        IsEnabled = true,
        MaxUseCount = 2,
        CooldownSeconds = 10,
        SharedCooldownId = "airmarshal",
        SharedCooldownSeconds = 10,
        OnClick = function(self)
            return RequestAirMarshal(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

-- 复制己方技能：悬浮描述末尾动态拼「(上个技能是：XXX)」（无历史就不拼，见 CenterTopBtnFuncExtra）
function CreateRepeatSelfSpecialPowerButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 2,
        IconId = 'CelestialPowerPlantDetection',
        Title = Localization.get("center_top.copy_our_skill.title"),
        Description = g_GetCopySkillDescription(playerIndex, "self"),
        IsEnabled = true,
        MaxUseCount = 2,
        CooldownSeconds = 30,
        SharedCooldownId = "repeatselfspecialpower",
        SharedCooldownSeconds = 10,
        DragonshipNumber = 1,
        OnClick = function(self)
            return RequestRepeatSelfSpecialPower(self.PlayerIndex, self)
        end,
    }
    g_RegisterCopySkillButton(buttonData, "self")
    return CreateButton(buttonData)
end

function CreateRepeatEnemySpecialPowerButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 1,
        IconId = 'CelestialSonarOn',
        Title = Localization.get("center_top.copy_enemy_skill.title"),
        Description = g_GetCopySkillDescription(playerIndex, "enemy"),
        IsEnabled = true,
        MaxUseCount = 1,
        CooldownSeconds = 30,
        SharedCooldownId = "repeatenemyspecialpower",
        SharedCooldownSeconds = 10,
        DragonshipNumber = 1,
        OnClick = function(self)
            return RequestRepeatEnemySpecialPower(self.PlayerIndex, self)
        end,
    }
    g_RegisterCopySkillButton(buttonData, "enemy")
    return CreateButton(buttonData)
end

function CreateNanoMaintainHiveButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 2,
        IconId = 'Button_JapanNanoMaintainHive',
        Title = Localization.get("center_top.nano_repair.title"),
        Description = Localization.get("center_top.nano_repair.description"),
        IsEnabled = true,
        MaxUseCount = 2,
        CooldownSeconds = 10,
        SharedCooldownId = "namomaintainhive",
        SharedCooldownSeconds = 10,
        OnClick = function(self)
            return RequestNanoMaintainHive(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

-- 立即再次生成一次军队
function CreateSpawnArmyImmediatelyButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 1,
        IconId = 'Button_JapanKamikazeTeammate',
        Title = Localization.get("center_top.reinforce_army.title"),
        Description = Localization.get("center_top.reinforce_army.description"),
        IsEnabled = true,
        MaxUseCount = 2,
        CooldownSeconds = 70,
        SharedCooldownId = "SpawnArmyImmediately",
        SharedCooldownSeconds = 15,
        OnClick = function(self)
            return RequestSpawnArmyImmediately(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

function CreateCashBonusButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 1,
        IconId = 'AUA_Bribe',
        Title = Localization.get("center_top.kill_reward.title"),
        Description = Localization.get("center_top.kill_reward.description"),
        IsEnabled = true,
        MaxUseCount = 1,
        CooldownSeconds = 70,
        SharedCooldownId = "cashbonus",
        SharedCooldownSeconds = 70,
        OnClick = function(self)
            return RequestCashBonus(self.PlayerIndex)
        end,
    }
    return CreateButton(buttonData)
end

function CreateChronosphereButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 3,
        -- 阵营技能也打标，编号从 101 起避开技能组的 1..6（见附录 D.9）
        SkillKind = 101,
        IconId = 'AUA_Aegis_Shield',
        Title = Localization.get("center_top.temporal_raid.title"),
        Description = Localization.get("center_top.temporal_raid.description"),
        -- 按当时的剩余回合数重算（见 CenterTopBtnFuncExtra），这里先放 0 回合的版本。
        UnlockedDescription = Localization.get("center_top.temporal_raid.unlocked_description", 0),
        IsLocked = true,
        MaxUseCount = nil, -- 没有限制
        CooldownRounds = 3,
        SharedCooldownId = "alliedsuperweapon",
        SharedCooldownSeconds = 2,
        OnClick = function(self)
            return g_ChronoSphereOnClick(self)
        end
    }
    g_RegisterRoundCooldownButton(buttonData, 3, "center_top.temporal_raid.unlocked_description")
    return CreateButton(buttonData)
end

function CreateJapanShieldButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 3,
        SkillKind = 102,
        IconId = 'Button_PlayerPower_PointDefenseDrones',
        Title = Localization.get("center_top.japan_shield.title"),
        Description = Localization.get("center_top.japan_shield.description"),
        UnlockedDescription = Localization.get("center_top.japan_shield.unlocked_description"),
        IsLocked = true,
        MaxUseCount = nil, -- 没有限制
        CooldownSeconds = 200,
        SharedCooldownId = "japanshield",
        SharedCooldownSeconds = 5,
        OnClick = function(self)
            return RequestJapanShield(self.PlayerIndex)
        end
    }
    return CreateButton(buttonData)
end

-- 苏联阵营技能（第三个按钮）：信标伊尔 ，
function CreateIlBeaconButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 3,
        -- 阵营技能打标从 101 起（101 盟军 / 102 帝国 / 103 神州 / 104 苏联）
        SkillKind = 104,
        -- 图标沿用符文「视距打击」的伊尔图标。
        IconId = 'Portrait_SovietAntiGroundAttackerTrans',
        Title = Localization.get("center_top.il_beacon.title"),
        Description = Localization.get("center_top.il_beacon.description"),
        -- 按当时的剩余回合数重算（见 CenterTopBtnFuncExtra），这里先放 0 回合的版本。
        UnlockedDescription = Localization.get("center_top.il_beacon.unlocked_description", 0),
        IsLocked = true,
        MaxUseCount = nil, -- 没有限制
        CooldownRounds = 3,
        SharedCooldownId = "sovietilbeacon",
        SharedCooldownSeconds = 2,
        OnClick = function(self)
            return g_IlBeaconOnClick(self)
        end
    }
    g_RegisterRoundCooldownButton(buttonData, 3, "center_top.il_beacon.unlocked_description")
    return CreateButton(buttonData)
end

function CreateCelestialMoraleButton(playerIndex)
    local buttonData = {
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        ButtonIndex = 3,
        SkillKind = 103,
        IconId = 'CelestialLightningTroop_Lv3',
        Title = Localization.get("center_top.morale_boost.title"),
        Description = Localization.get("center_top.morale_boost.description"),
        UnlockedDescription = Localization.get("center_top.morale_boost.unlocked_description"),
        IsLocked = true,
        MaxUseCount = nil, -- 没有限制
        CooldownSeconds = 220,
        SharedCooldownId = "celestialmorale",
        SharedCooldownSeconds = 5,
        OnClick = function(self)
            return RequestCelestialMorale(self.PlayerIndex)
        end
    }
    return CreateButton(buttonData)
end

function RequestDestruction(playerIndex)
    local sideName = Localization.get("side.devil")
    local sideScript = "KW"
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        sideScript = "KB"
    end
    exMessageAppendToMessageArea(Localization.get("center_top.used.local_destruction", sideName, playerIndex))
    ExecuteAction("PLAY_SOUND_EFFECT", "A01_CoastalGun_ImpactExplosion")
    exEnableWBScript(sideScript)
    g_PushSkillClickHistory(playerIndex, RequestDestruction)
    return true
end

function RequestDamoclesSword(playerIndex)
    local sideName = Localization.get("side.devil")
    local sideScript = "devil_nemesisplay"
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        sideScript = "angel_nemesisplay"
    end
    exMessageAppendToMessageArea(Localization.get("center_top.used.damocles_struck", sideName, playerIndex))
    ExecuteAction("PLAY_SOUND_EFFECT", "CelestialEnergyGatling_Select")
    exEnableWBScript(sideScript)
    g_PushSkillClickHistory(playerIndex, RequestDamoclesSword)
    return true
end

g_IronCurtainExpireFrame = g_IronCurtainExpireFrame or {}

-- 符文释放前先按这两个函数过滤：已经有同类效果的单位直接跳过，由原来那条更长的租约负责到期解除。
function g_IsIronCurtainActive(unit)
    local objectId = ObjectGetId(unit)
    return objectId ~= nil
        and (g_IronCurtainExpireFrame[objectId] or 0) > GetFrame()
end

function g_ApplyIronCurtain(unit, duration)
    local objectId = ObjectGetId(unit)
    local now = GetFrame()
    if (g_IronCurtainExpireFrame[objectId] or 0) - now >= duration then
        return
    end
    ObjectLoadAttributeModifier(objectId, "AttributeModifier_IronCurtain", duration)
    g_IronCurtainExpireFrame[objectId] = now + duration
end

g_TimeStopHolders = g_TimeStopHolders or {}
g_TimeStopWatchedList = g_TimeStopWatchedList or {}
g_TimeStopWatchedMark = g_TimeStopWatchedMark or {}
g_TimeStopSweepSchedulerId = g_TimeStopSweepSchedulerId or nil

-- 时停是否还在生效：native（技能组）与 rift（时间裂隙）任一租约未到期即算持有。
function g_IsTimeStopActive(unit)
    local objectId = ObjectGetId(unit)
    if objectId == nil then
        return false
    end
    local holders = g_TimeStopHolders[objectId]
    if holders == nil then
        return false
    end
    local now = GetFrame()
    return (holders.native or 0) > now or (holders.rift or 0) > now
end

-- 把单位真正放开：清掉 PARALYZED，并让施放时挂的裂缝特效（原生写的是 1e8 帧）立刻过期。
-- 句柄一律按 id 现取，不缓存：单位阵亡后旧句柄会让引擎拿 nil 去索引它内部的表。
function g_ReleaseTimeStop(objectId, holders)
    ExecuteAction("SET_UNIT_REFERENCE", holders.ref, GetObjectById(objectId))
    ExecuteAction("NAMED_SET_DISABLED", holders.ref, "PARALYZED", "false")
    ObjectLoadAttributeModifier(objectId, "AttributeMod_ChronoRiftEffect", 1)
    holders.frozen = nil
    holders.fx = nil
end

-- holderKind 只有 native（技能组时停）与 rift（时间裂隙）两种，两个持有者都到期
-- 才真正放开 PARALYZED，避免任何一方把自己的短时长到期算到对方头上。
function g_SetTimeStopFrozen(unit, refName, holderKind, frozen, duration, fxDuration)
    if unit == nil then
        return
    end
    local objectId = ObjectGetId(unit)
    if objectId == nil then
        return
    end
    local holders = g_TimeStopHolders[objectId]
    if holders == nil then
        holders = {}
        g_TimeStopHolders[objectId] = holders
    end
    -- 解除靠调用方自己记得回来补，PARALYZED 却没有定时器，所以每个被冻过的对象
    -- 都要留下引用名给 sweep 兜底。
    holders.ref = refName
    if g_TimeStopWatchedMark[objectId] == nil then
        g_TimeStopWatchedMark[objectId] = 1
        tinsert(g_TimeStopWatchedList, objectId)
    end
    g_EnsureTimeStopSweep()
    local now = GetFrame()
    if frozen then
        ExecuteAction("SET_UNIT_REFERENCE", refName, unit)
        if now + duration > (holders[holderKind] or 0) then
            holders[holderKind] = now + duration
        end
        ExecuteAction("NAMED_SET_DISABLED", refName, "PARALYZED", "true")
        holders.frozen = 1
        -- 裂隙特效同名也只有一份，只在能延长它的时候才重新加载。
        if fxDuration > 0 and (holders.fx == nil or fxDuration > holders.fx - now) then
            ObjectLoadAttributeModifier(objectId, "AttributeMod_ChronoRiftEffect", fxDuration)
            holders.fx = now + fxDuration
        end
    else
        holders[holderKind] = 0
        if (holders.native or 0) <= now and (holders.rift or 0) <= now then
            g_ReleaseTimeStop(objectId, holders)
        end
    end
end

function g_SweepStuckTimeStopFreeze()
    local now = GetFrame()
    local list = g_TimeStopWatchedList
    local kept = 0
    for i = 1, getn(list), 1 do
        local objectId = list[i]
        local holders = nil
        if objectId ~= nil then
            holders = g_TimeStopHolders[objectId]
        end
        local keep = false
        if holders ~= nil then
            -- 存活判断只认 id，句柄等真要解除时再按 id 现取。
            if ObjectIsAlive(objectId) then
                if (holders.native or 0) > now or (holders.rift or 0) > now then
                    keep = true
                elseif holders.frozen ~= nil then
                    g_ReleaseTimeStop(objectId, holders)
                end
            end
            if not keep then
                g_TimeStopHolders[objectId] = nil
                g_TimeStopWatchedMark[objectId] = nil
            end
        end
        if keep then
            kept = kept + 1
            list[kept] = objectId
        end
    end
    for i = getn(list), kept + 1, -1 do
        list[i] = nil
    end
end

function g_EnsureTimeStopSweep()
    if g_TimeStopSweepSchedulerId ~= nil then
        return
    end
    g_TimeStopSweepSchedulerId = SchedulerModule.call_every_x_frame(function()
        g_SweepStuckTimeStopFreeze()
    end, 30, nil, {})
end

-- 技能组时停的三段（施放/周期续租/解除）都只差参数，统一收在这里。
function g_TimeStopFreezeSide(referenceObject, refPrefix, frozen, duration, fxDuration)
    local units, count = ObjectFindObjects(referenceObject, nil, FilterALLUNIT)
    for i = 1, count, 1 do
        g_SetTimeStopFrozen(units[i], refPrefix .. i, "native", frozen, duration, fxDuration)
    end
end

function RequestIronCurtain(playerIndex)
    local sideName = Localization.get("side.devil")
    local referenceObject = T74
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        referenceObject = T84
    end
    exMessageAppendToMessageArea(Localization.get("center_top.used.iron_curtain_speech", sideName, playerIndex))
    ExecuteAction("PLAY_SOUND_EFFECT", "SOV_IronCurtain_Cast")
    local units, count = ObjectFindObjects(referenceObject, nil, FilterALLUNIT)
    for i = 1, count, 1 do
        g_ApplyIronCurtain(units[i], 196)
    end
    g_PushSkillClickHistory(playerIndex, RequestIronCurtain)
    return true
end

function RequestTimeStop(playerIndex)
    local sideName = Localization.get("side.devil")
    local sideScript = "devilstop"
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        sideScript = "angelstop"
    end
    exMessageAppendToMessageArea(Localization.get("center_top.used.time_stop", sideName, playerIndex))
    ExecuteAction("PLAY_SOUND_EFFECT", "ALL_Chronosphere_Off")
    exEnableWBScript(sideScript)
    g_PushSkillClickHistory(playerIndex, RequestTimeStop)
    return true
end

function RequestDragonShip(playerIndex, count)
    if count ~=1 and count ~= 2 then
        exMessageAppendToMessageArea(Localization.get("center_top.error.dragonship_invalid_number"))
        return nil
    end

    local sideName = Localization.get("side.devil")
    local sideAIPlayer = "PlyrCivilian"
    -- local mcvHealthScript = "MCVhealthD"
    local dragonshipAngle = "0"
    local waypoint = "TD7"
    local tower = T74
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        sideAIPlayer = "PlyrCreeps"
        -- mcvHealthScript = "MCVhealthA"
        dragonshipAngle = "180"
        waypoint = "TD8"
        tower = T84
    end
    local aiTeamName = sideAIPlayer .. '/ATTACK'

    exMessageAppendToMessageArea(Localization.get("center_top.used.dragon_core_called", sideName, playerIndex))
    ExecuteAction("PLAY_SOUND_EFFECT", "CEL_DragonShip_VoicePack")
    local pos = exWaypointGetPos(waypoint)
    local x1 = pos[1];
    local y1 = pos[2];
    local z1 = pos[3];
    local positions = {
        { X = x1, Y = y1, Z = z1 },
    }
    if count == 2 then
        positions[1].Y = y1 - 150
        positions[2] = { X = x1, Y = y1 + 100, Z = z1 }
    end

    for j = 1, count, 1 do
        ExecuteAction("CREATE_OBJECT", 'CelestialMCV', aiTeamName, positions[j], dragonshipAngle)
    end
    -- exEnableWBScript(mcvHealthScript)
    local round = exCounterGetByName("lvc")
    if round > 18 then
        round = 18
    end
    local maxHealth = 8000 + max(round - 10, 0) * 5000
    local dragonships, dragonshipCount = ObjectFindObjects(tower, nil, CelestialMCV)
    for i = 1, count do
        local index = dragonshipCount - count + i
        local dragonship = dragonships[index]
        local id = ObjectGetId(dragonship)
        local str = "UnitStrRef" .. id
        local previousHp = ObjectGetCurrentHealth(dragonship)
        ExecuteAction("SET_UNIT_REFERENCE", str, dragonship)
        -- 阵营 AI 生成的定制单位，登记后符文按阵营扫描时不会把它当成玩家卡池单位。
        RegisterSkillSummonedUnit(dragonship)
        ExecuteAction("NAMED_SET_MAX_HEALTH", str, maxHealth, 'true')
        for levelindex = 1, 5, 1 do
            ExecuteAction("UNIT_GAIN_LEVEL", dragonship, 1)
        end
        local currentHp = ObjectGetCurrentHealth(dragonship)
        exMessageAppendToMessageArea(Localization.get("center_top.dragonship.hp_change", id, previousHp, currentHp))
    end

    g_PushSkillClickHistory(playerIndex, RequestDragonShip)
    return true
end

function RequestAirMarshal(playerIndex)
    local sideName = Localization.get("side.devil")
    local sideScript = "devil_air"
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        sideScript = "angel_air"
    end
    exMessageAppendToMessageArea(Localization.get("center_top.used.air_marshal", sideName, playerIndex))
    ExecuteAction("PLAY_SOUND_EFFECT", "SOV_SukhoiInterceptor_VoiceAttack")
    ExecuteAction("PLAY_SOUND_EFFECT", "CEL_NukeIncoming")
    exEnableWBScript(sideScript)

    g_PushSkillClickHistory(playerIndex, RequestAirMarshal)
    return true
end

-- 纳米维修的统一回血口径：按当前上限的 30% 治疗（NAMED_DAMAGE 传负值）。
-- 塔的血量被地图改过，所以只能用 exObjectGetMaxHealth，不能用 ObjectGetInitialHealth。
g_NanoRepairHealRate = 0.30

function g_NanoRepairHealTower(tower)
    if tower == nil or not ObjectIsAlive(tower) then
        return
    end
    local maxHp = exObjectGetMaxHealth(ObjectGetId(tower))
    if maxHp == nil or maxHp <= 0 then
        return
    end
    ExecuteAction("NAMED_DAMAGE", tower, -(maxHp * g_NanoRepairHealRate))
end

-- 地编塔按 ID 剔掉：陆地塔 T71~T74 明确不回血（立场本来就盖着它们），海塔已按脚本名单独回血。
g_NanoRepairTowerTypes = {
    "JapanPointShieldControlTower",
    "SovietHeavyAntiAirMissileTurret",
    "JapanKamikazeCommandTower",
    "AlliedAegisLargeDefenseBase",
    "CelestialEnergyRailgunBase",
}
g_NanoRepairMapTowerNames = {
    "T71", "T72", "T73", "T74", "T81", "T82", "T83", "T84",
    "T71F", "T72F", "T73F", "T81F", "T82F", "T83F",
}

function g_NanoRepairIsMapTower(objectId)
    for i = 1, getn(g_NanoRepairMapTowerNames), 1 do
        local mapTower = GetObjectByScriptName(g_NanoRepairMapTowerNames[i])
        if mapTower ~= nil and ObjectGetId(mapTower) == objectId then
            return true
        end
    end
    return false
end

-- 按模板扫本方全部同类建筑塔，比"购买时登记台账"更稳：符文免费送的、塔防专家的复数塔
function g_NanoRepairHealSideTowers(sideIndex)
    if g_NanoRepairTowerFilter == nil then
        g_NanoRepairTowerFilter = CreateObjectFilter({
            Rule = "ANY",
            Relationship = "SAME_PLAYER",
            IncludeThing = g_NanoRepairTowerTypes,
        })
    end
    local towers, count = g_SideFindObjects(sideIndex, nil, g_NanoRepairTowerFilter)
    for i = 1, count, 1 do
        local tower = towers[i]
        if tower ~= nil and not g_NanoRepairIsMapTower(ObjectGetId(tower)) then
            g_NanoRepairHealTower(tower)
        end
    end
end

-- 交易市场氪金塔的走廊落点：以本方最前排存活塔为锚点，再按横向偏移排到走廊两侧。
function g_GetMarketTowerPos(playerIndex, lateralOffset, fallbackX, fallbackY)
    local frontTower = BtnChoiceDialogEventFunc_GetFrontDefenseTower(playerIndex)
    if ObjectIsAlive(frontTower) then
        local towerX, towerY, towerZ = ObjectGetPosition(frontTower)
        return { X = towerX, Y = towerY + lateralOffset, Z = towerZ }
    end
    return { X = fallbackX, Y = fallbackY, Z = 210 }
end

function RequestNanoMaintainHive(playerIndex)
    local sideName = Localization.get("side.devil")
    local sideAIPlayer = "PlyrCivilian"
    local sideIndex = 7
    local tower = T74
    local seaTowers = { "T71F", "T72F", "T73F" }
    local seaSupportDirection = 1
    -- 前线锚点：地图整体位移后写死坐标会落偏，统一改成「本方最前排存活塔 + 偏移」计算
    local hiveOffset = 110
    local lampOffset = 310
    local positions = { X = 3000, Y = 3104, Z = 210 }
    local position2 = {
        { X = 3200, Y = 3200, Z = 210 },
        { X = 3200, Y = 3000, Z = 210 },
        { X = 3200, Y = 3300, Z = 210 },
        { X = 3200, Y = 2900, Z = 210 },
    }
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        sideAIPlayer = "PlyrCreeps"
        sideIndex = 8
        tower = T84
        seaTowers = { "T81F", "T82F", "T83F" }
        seaSupportDirection = -1
        hiveOffset = -110
        lampOffset = -310
        positions = { X = 4030, Y = 3104, Z = 210 }
        position2 = {
            { X = 3830, Y = 3200, Z = 210 },
            { X = 3830, Y = 3000, Z = 210 },
            { X = 3830, Y = 3300, Z = 210 },
            { X = 3830, Y = 2900, Z = 210 },
        }
    end
    local frontTower = BtnChoiceDialogEventFunc_GetFrontDefenseTower(playerIndex)
    if ObjectIsAlive(frontTower) then
        local towerX, towerY, towerZ = ObjectGetPosition(frontTower)
        positions = { X = towerX + hiveOffset, Y = towerY + 1.5, Z = towerZ }
        local lampLateral = { 97.5, -102.5, 197.5, -202.5 }
        for i = 1, 4, 1 do
            position2[i] = {
                X = towerX + lampOffset,
                Y = towerY + lampLateral[i],
                Z = towerZ,
            }
        end
    end

    exMessageAppendToMessageArea(Localization.get("center_top.used.nano_repair", sideName, playerIndex))
    -- 给海塔回血 30%
    for i = 1, getn(seaTowers), 1 do
        g_NanoRepairHealTower(GetObjectByScriptName(seaTowers[i]))
    end
    -- 立场覆盖之外的本方建筑塔（买的、符文免费送的）一并回血
    g_NanoRepairHealSideTowers(sideIndex)

    ExecuteAction("CREATE_OBJECT", 'JapanNanoMaintainHive', sideAIPlayer .. "/team" .. sideAIPlayer, positions, 0)
    for j = 1, 4, 1 do
        g_CelestialEngineerRepairDroneIndex = g_CelestialEngineerRepairDroneIndex + 1;
        -- 到期删除**只按这个名字删自己这一盏**，既不是"场上全部"，也不是"按阵营删本侧全部"。
        local droneName = "CelestialEngineerRepairDroneLv3" .. tostring(g_CelestialEngineerRepairDroneIndex)
        ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", droneName,
                "CelestialEngineerRepairDroneLv3",
                sideAIPlayer .. "/team" .. sideAIPlayer, position2[j], 0)
        SchedulerModule.delay_call(function(name)
            ExecuteAction("NAMED_DELETE", name)
        end, 450, {droneName})
    end

    g_PushSkillClickHistory(playerIndex, RequestNanoMaintainHive)
    return true
end

function RequestRepeatSelfSpecialPower(playerIndex, self)
    local sideName = Localization.get("side.devil")
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
    end
    -- 回溯口径与悬浮窗文案共用 g_FindCopyTargetSkill（跳过两个复制技能自己）
    local history = g_GetSkillClickHistory(playerIndex, "self")
    local destPowerFunc = g_FindCopyTargetSkill(history)
    if destPowerFunc == nil then
        if getn(history) == 0 then
            exAddTextToPublicBoardForPlayer("Player_" .. playerIndex, Localization.get("center_top.error.no_skill_to_copy"), 8)
        else
            exAddTextToPublicBoardForPlayer("Player_" .. playerIndex, Localization.get("center_top.error.no_suitable_skill"), 8)
        end
        return false
    end

    exMessageAppendToMessageArea(Localization.get("center_top.used.copy_our_skill", sideName, playerIndex))
    if destPowerFunc == RequestDragonShip then
        if RequestDragonShip(self.PlayerIndex, self.DragonshipNumber) then
            self.DragonshipNumber = 2
            return true
        end
        return nil
    end
    return destPowerFunc(playerIndex)
end

function RequestRepeatEnemySpecialPower(playerIndex, self)
    local sideName = Localization.get("side.devil")
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
    end
    local history = g_GetSkillClickHistory(playerIndex, "enemy")
    local destPowerFunc = g_FindCopyTargetSkill(history)
    if destPowerFunc == nil then
        if getn(history) == 0 then
            exAddTextToPublicBoardForPlayer("Player_" .. playerIndex, Localization.get("center_top.error.enemy_no_skill_to_copy"), 8)
        else
            exAddTextToPublicBoardForPlayer("Player_" .. playerIndex, Localization.get("center_top.error.no_suitable_skill"), 8)
        end
        return false
    end

    exMessageAppendToMessageArea(Localization.get("center_top.used.copy_enemy_skill", sideName, playerIndex))
    if destPowerFunc == RequestDragonShip then
        if RequestDragonShip(self.PlayerIndex, self.DragonshipNumber) then
            self.DragonshipNumber = 2
            return true
        end
        return nil
    end
    return destPowerFunc(playerIndex)
end

function RequestSpawnArmyImmediately(playerIndex)
    local sideName = Localization.get("side.devil")
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
    end
    exMessageAppendToMessageArea(Localization.get("center_top.used.reinforce_army", sideName, playerIndex))
    if g_IsDevilSeat(playerIndex) then
        SchedulerModule.delay_call(function()
            g_ClearReinforceArmy(7)
            UNITSPST_left (1,step1,INFANTSP,INFANTTEAM,INFANTATTACK,INFANTSPCH)
            SpawnLightVehicleBatch(UNITSPST_left, "left")
            UNITSPST_left (step2+1,step3,HEAVYVEHSP,HEAVYVEHTEAM,HEAVYVEHATTACK,HEAVYVEHSPCH)
            -- 禁海模式跟 LandArmySpawn 同口径：改用两栖陆地版 + 海翼空版，不刷船。
            if g_DisableSeaArmy == 0 then
                UNITSPSHIP_left (step35+1,step4,AIRSP,SHIPTEAM,SHIPTEAMATTACK)
            else
                SpawnNoNavyAmphibiousLand_left()
                SpawnNoNavySeaWingAir_left()
            end
            UNITSPAIRST_left (step4+1,step5,INFANTSP,AIRTEAM,AIRATTACK,INFANTSPCH)
            SpawnGigaFortressAir_left()
            SpawnLandUnit_left()

            exEnableWBScript('SHIPNOCOACT')
            exEnableWBScript('PlyrCivilian/attackHEAVYVEHVEH__7')
            exEnableWBScript('PlyrCivilian/attackINFANT__7')
            exEnableWBScript('PlyrCivilian/attackLIGHTVEH__7')
            exEnableWBScript('PlyrCivilian/ATTACKSHIP__7')
            exEnableWBScript('BUFFACTONCE')
            exEnableWBScript('ShrinkMode_Trigger')

            UNITSPAIRST_left (step3+1,step35,LIGHTVEHSP,AIRTEAM,AIRATTACK,LIGHTVEHSPCH)
            exEnableWBScript('PlyrCivilian/attackAIR__7')
            exEnableWBScript('BUFFACTONCE__AIR')
            -- 海克斯由 ShrinkMode_Trigger 统一延迟 45 帧后扫描，
            -- 此时两段补充出兵都已完成，无需再提前登记后半段单位。
        end, 5)
    else
        SchedulerModule.delay_call(function()
            g_ClearReinforceArmy(8)
            UNITSPST_right (1,step1,INFANTSP,INFANTTEAM,INFANTATTACK,INFANTSPCH)
            SpawnLightVehicleBatch(UNITSPST_right, "right")
            UNITSPST_right (step2+1,step3,HEAVYVEHSP,HEAVYVEHTEAM,HEAVYVEHATTACK,HEAVYVEHSPCH)
            if g_DisableSeaArmy == 0 then
                UNITSPSHIP_right (step35+1,step4,AIRSP,SHIPTEAM,SHIPTEAMATTACK)
            else
                SpawnNoNavyAmphibiousLand_right()
                SpawnNoNavySeaWingAir_right()
            end
            UNITSPAIRST_right (step4+1,step5,INFANTSP,AIRTEAM,AIRATTACK,INFANTSPCH)
            SpawnGigaFortressAir_right()
            SpawnLandUnit_right()

            exEnableWBScript('SHIPNOCOACT')
            exEnableWBScript('PlyrCreeps/attackHEAVYVEHVEH__8')
            exEnableWBScript('PlyrCreeps/attackINFANT__8')
            exEnableWBScript('PlyrCreeps/attackLIGHTVEH__8')
            exEnableWBScript('PlyrCreeps/ATTACKSHIP__8')
            exEnableWBScript('BUFFACTONCE')
            exEnableWBScript('ShrinkMode_Trigger')

            UNITSPAIRST_right (step3+1,step35,LIGHTVEHSP,AIRTEAM,AIRATTACK,LIGHTVEHSPCH)
            exEnableWBScript('PlyrCreeps/attackAIR__8')
            exEnableWBScript('BUFFACTONCE__AIR')
            -- 海克斯延迟扫描会在两段补充出兵完成后统一处理。
        end, 5)
    end

    g_PushSkillClickHistory(playerIndex, RequestSpawnArmyImmediately)
    return true
end

function RequestChronosphere(playerIndex)
    if g_AlliedSuperWeaponBuilt[playerIndex] ~= 1 then
        exMessageAppendToMessageArea(Localization.get("center_top.error.player_not_built_chronosphere", playerIndex))
        return false
    end
    local sideName = Localization.get("side.devil")
    local sideScript = "PlyrCivilian/devilASuper"
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        sideScript = "PlyrCreeps/angelASuper"
    end
    exMessageAppendToMessageArea(Localization.get("center_top.used.temporal_raid", sideName, playerIndex))
    ExecuteAction("PLAY_SOUND_EFFECT", "ALL_Chronosphere_Die")
    exEnableWBScript(sideScript)
    return true
end

function RequestJapanShield(playerIndex)
    -- 技能归属已从「机械化组装」改成「天皇协议3级」，判定跟着换标志。
    if g_JapanShieldGet == nil or g_JapanShieldGet[playerIndex] ~= 1 then
        exMessageAppendToMessageArea(Localization.get("center_top.error.player_not_emp_mech_protocol", playerIndex))
        return false
    end
    local sideName = Localization.get("side.devil")
    local filterObj = T74
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        filterObj = T84
    end
    
    exMessageAppendToMessageArea(Localization.get("center_top.used.emp_nano_shield", sideName, playerIndex))
    local matchedObjects, count = ObjectFindObjects(filterObj, nil, g_VehicleFilter)
    if count == 0 then
        exMessageAppendToMessageArea(Localization.get("center_top.error.no_tank_found"))
        return false
    end
    for i = 1, count, 1 do
        local current = matchedObjects[i]
        local x, y, z = ObjectGetPosition(current)
        ObjectCreateAndFireTempWeaponToTarget(filterObj, "PlayerPowerPointDefenseDronesWeapon_Individual", {
            X = x, Y = y, Z = z
        }, current)
    end

    return true
end

function RequestCashBonus(playerIndex)
    local sideName = Localization.get("side.devil")
    local filterObj = T84
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        filterObj = T74
    end

    exMessageAppendToMessageArea(Localization.get("center_top.used.kill_reward", sideName, playerIndex))
    local matchedObjects, count = ObjectFindObjects(filterObj, nil, g_MoneyBonusTargetFilter)
    if count == 0 then
        exMessageAppendToMessageArea(Localization.get("center_top.error.no_land_unit_found"))
        return false
    end
    local fireObject = GetObjectByScriptName("wan" .. tostring(playerIndex))
    for i = 1, count, 1 do
        local current = matchedObjects[i]
        local x, y, z = ObjectGetPosition(current)
        ObjectCreateAndFireTempWeaponToTarget(fireObject, "PlayerPowerProductionKickbacksWeapon_Individual", {
            X = x, Y = y, Z = z
        }, current)
    end

    g_PushSkillClickHistory(playerIndex, RequestCashBonus)
    return true
end

function RequestCelestialMorale(playerIndex)
    if g_CelestialSuperWeapon_Get[playerIndex] ~= 1 then
        exMessageAppendToMessageArea(Localization.get("center_top.error.player_not_obtained_morale", playerIndex))
        return false
    end
    local sideName = Localization.get("side.devil")
    local filterObj = T74
    if g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
        filterObj = T84
    end
    
    exMessageAppendToMessageArea(Localization.get("center_top.used.global_morale", sideName, playerIndex))
    local matchedObjects, count = ObjectFindObjects(filterObj, nil, g_VehicleInfantryAircraftFilter)
    if count == 0 then
        exMessageAppendToMessageArea(Localization.get("center_top.error.no_unit_found"))
        return false
    end
    for i = 1, count, 1 do
        local current = matchedObjects[i]
        ObjectLoadAttributeModifier(current, "AttributeMod_lightningTroop_Lv1", 270)
    end

    return true
end

local huohuo = {
    size = {126, 126},
    base64 = [[
UklGRiIeAABXRUJQVlA4WAoAAAAQAAAAfQAAfQAAQUxQSEIGAAABoLZtE+K0+uNl3tl48BR3ryOHpkoVqRerG5wWd4cku9n5EFlh9ntETAArDBARwIEM4mRDd09XKsGE
4EHVzdmN45yZPV79eKsGCBbE7q5bUtrafpFCkKD+kyUOd8bCCAyklsS5+SZJpaEbkj/FTfvbw8nJycmJkesddTEmglrUmzNXZ18tbpjllZnPHPybn+ivNgg6IXl3KMEw
EkO/bFeK53YWx66GCAoxE4Ep1PzwrxciYh9+Hq4BXT6gAIRSzBQdWDgRH+a3p9oMumx11czghpstpSh87WdO/Hr6oSdMlwkdm2OE6unD/XsoAm5fzIqfM7PtBi4NjIXT
Rqr5efE8FeJCqp48Eb+fvW70Di7h6kzuWyT0ITsGMDMjdGPFFv/bh16BE3G4gYEd609rRWfmc4gLqfpNVi6nR6ibWlu5F3aG5EomHQO9kP+oAO3LtiiE5C8ROW2GI+rI
vmdQavu4Ecxs3NyXS+tR44mI2KNXHCH1o5PQ+lumDWY20heiE8f+iogsdYedMEc5+vDInkuC2UhnRCu8KJDMU8MRKufzJxNxMBvpjKhFvdkC2amGAyQW5XcHwIyxjOiF
xEqRlTg7pFF7uYaYmfqORLPw7yLLESf4IOMVzIzUuihG4f6TIhtVcGB8trqJmcOzohfFbv08k6L2EwdIrB/WgRm3smrB6P9tSumdWpRFA+b3MDOq10Qrqpo+l3JzvVTe
09NBMOO+rRXal20p+6KjPNS2GsxIrIhSuL4vDrcrURYDzIyWc6Vw/VicHjc4KIqmU52o61Ac2yPkDNyxqxKq/hcXP7JjJJ4d2zo9ETe3q+EA0VlbNHSBUruu5PqpPGDc
EpXQ+EXcfYGykJw+FZWM4T1xeTlWDuJztmiE8NOMuH3agnLSeVEp/NwU99NUCpWrotMTUzxcMErRgKkS7lyIl7u1KPVMNELrvnhqDlEJfNQIsa/i8TR0G7e8WkmgxAeF
UL8tXme6qRg9UYgnxfsnxVAxbquDul0f/IkWiQ3viTo0bvvgrAXMHF+0RJ/wV/FjmpiROhJ9cPXIF9/DzBxbUohu5H1x3ARm3M4q9FD8mSZmDj041ue5T76HmZkxlldn
wifHTSiYEnVGbX9ImpiRXFMHLac++R5mpr6cOhz56ZPjJjAmRR+a8ImkiWP/azRk+eR7hFrONOrK+eSs7cq4aHTH9olM8CeN+L34dbl1XyFqPvTN+WJeH0QXxL+WqIPw
c8tHyjIzIs9NCbDGeUuCC/0HEuCMrv1AYxo6DzTm6WBD3WagMY1agcbRxWBD6v9AY9RO7tsBxuD6xSBjrugzA416PLNN09Tstu3Vv77uhznFnovXq4nQnOgV+uJZ/vYN
Uy/U7nomU/dFL+rOevegek2x63nPst1XRq2Co12NBi3P1pJILItIdvSJQqhe8uwtmPrPJP+ybUshRv2ThT87pgf2CDHzk4tXic+iEYM4UjV86t5pM5g50hppPdepEKGf
7q3GuRAVI7ZejBn3voaKMN0XxSjt3gsEAVqO3cr1UYkxnVCE+W7GpeU4l+jMaBSpZhQx0hlXrGEqwfG/CtHA5rM4Cpif224sJ1CKxvP6cHzi4k24CCqXXMjdIi6N+DeF
wFPZYTATGJ0Hzr5FuFzqvNCHUflvu45qHzWCcfvMSXaQykLjqUJMw9YTSv7ebgPz8ImDHxEur2pLI1RublRR6+GPKDN3/7BELLuYdYfKY36rEeNl/iZh0hwiZordWTp4
slRsuxoOqOdCI+q33jL1mG/AzEyxeqPm/tcdS+QdOw7PaoSrp38iqNpdTxCYmcGgUHX6QkbIEZr2Narc3qlEaMGebE6CS8J4tdcMRxxZUogjv8+bgc49+2L9fqQEI9YQ
YsdIHWqEaUkTc+PLv1nrPkowg53ToKkR9Wc3r1YAiI5l9xtRyk3MiEYc/igrI0kwjDmZ9AJVmzqhctbMrwwxo339teEB3bZ0YkSuf7eOuoi5Ms4eRn+KUswUmZG/9WCw
hzSU1YuR/CW/asAeIrkkijGaN+wb5MljWzVGU7oGHlD7kejGILD7qPol2nmK2AcJMISn8gGG6AtTgovqFvISWDD6V0RdvwDEzW/OJaBiidTQ2yPR2Be4/W/90BSd/fHQ
FrX9Ef9gqwVWUDgguhcAALBRAJ0BKn4AfgA+MRKHQqIhC8XflhABgliAMrvK1TM2iiJoh+G/HXHbmS7Xv5frs/23qw/TnsB/rb+uHWf/cf1D/uZ6s3/H9YP9o9QD+yf5
nrRPQZ8uv2Vf7Z/0vSkzUv+tefLwB/B/k952+CXxX+y/sh/bP/R/o/he/sP6b5POjv+T6Dfxj7Dfdf7l+2H9v/dv5C/1/gb8Ov731Bfx7+Wf4D8oP7t+3XrLdvjZT/Qe
oR7N/Qf9L/f/3c/vfoM/4Hon9a/9x9on2AfyT+h/5z+3/ul+//1B/lfBF819gD+Y/17/k/4b8qPpg/mv/D/mf9V/4P9V7XP0X/Bf9D/PfAT/L/6n/sf79/l//Z/kP//9
Znr8/a7/7+61+z//ody9CGO6UdTFF8E2BKFPIwfVqGmCtEvv9ESPQTuU+S4GRk5J80u3P8hzi+pC41pD1rcx0wo5ugc/vTREwwe22k9c+G7slkdLiYw1lJ0Qo7ifIAiS
5Mi9FozN1L9ll4bdInDeAi/PrBKA+9S0KICLh/hqnsduZEgrtQ+2vG08BFCFomS9BYY7YCB0yu8aIJBYbpRi6BEeWlq356nLORjbSKreU/Epc8rkmu57mOi7E2LQDnnu
1R9+zcI3/OGoqYnIlTF+KuGB+Z1khcqqeI5eDslLCuczqz8PeKhz9h2QX8iaPL/t7BQkEuzhYfYu7e561u7YBFx4t6TjfjOOr7foGRnjii3R3GGzJ9V8QEK5w5ceP9qg
xBZ0sxoJkRgwlBqqTM1T5bqsi5Mx/IM4vWpzi5vh24hZX/Dj+doO14RL5xenNUrEXD40jx7X4po/LHi8I4lvzvjveXdwsrH2RG6jpVYcQona8KVhZYJBmYeHgBJddqbY
+TpUiP9AAP7/j7wCAVEiJhMDLkWzTF1pDy7nZAl7vvs1DpmFITEbifZ3JZ52lvjJUxKd/OgA7wEXfpHYuisl1wvQtVvm8INOq/ctHCif+RphbHNLKM6WSAPvH6Qb+Cu8
gq3WY5TgiYBlEtFQdPN83YZjc4zJvYlmL+gF2oXZOLTPyaOzf3MXXuxlViZPQRpYGuNm/Alp77MaFlSBGL1V6wCNKxKkW3AxtfC8/cBcmdn+RniPT5wNP5y9pzJKpnno
MDcMv0glU7f3GBIO5WQwqhDs48IGWLVXu1v0YjkUIqD8t9vEH7fp+WpMPZs3Ru64uFVkt76bJEt9FjSiYXvRUTB6QZKqrTfTHQkXFQwO6nzob7xA3Sek2+/Q4ZjXd9f3
JlYCs/7y2cErjfVL42wA0wyD8Up7Uw2QV/v743Ppj0DbZTtAIr+S1yAhW34n/KMDrz0tZ7syEuNIt/xIKfocG4q6nhzPm4Z7mtnFBC+qCXuD9zBSmR60Ib5z/AmkfWN/
v3ymNQRLC8Ug7XgYCnGPBLPiX7xU6dko6zRrT1FZ5N2xZH3PatlBVPtDyXw6GmFUmsmefVJqWrxulahoB+7qHytR+op7JGy0iXHqfB2Ws3nM9+q7sVODvCbUVisH8TFg
rY36PZNrI9m61uE6TyBPE4kl+ofSIXizwXx+ICajh56f59oR9URZfa8l/Kmx3bf4MleOodSRsmvcQsgz77s0/LrIyt35lOfA3+hD6HhcqGX7RYC/fZ2y95ZZS73j1k+u
gUQGKYC422/E2XeHO3yen2KafCp0AQ7UbYoGLy5dtYoJTr+jSM8CJXe3yq/aXxOWqibQ3T1tg6TE4pnGcZ0UbV/mU+yTibTiz80vYqAAWaH917E5tYlP5lTRqRKiYPkx
hIT0a3H0pYlSRNYNwipFBt3rb45Xstx8r/1mkK++o/JOOsmOGF5ghy2nW7uia0Vk5cTadeotkN0nKI2CddoTMFpW9aebFaooR4hBWccxkM2uj1MDhLkKzMIsf4EMXmzP
jEHyd6yQThqRBirm/YjfH3ffR0ZXWRCMRQfEmV9REZezdrt1fv7SIvZBQDahOlqOk9KR5dwPhwlE548dD6RbozPQ1yuFm2ez1SnpKDp9S03xz31U0SCWwA7qk8hKX6Km
uqMHJRcwi8fJzV+LvdsFIKjP9oFs8ItpQXFtu0XKYSB87ilWUjrP3NNR0Tjac+spMVsq14yRhsqc7F7nwhOpoMLMJrXtK6/KNAX1CB+KiuROB7wI3PYkSopqnYUJ2nOP
2CjPz96aLybOj8kd6EqRy8C7gIoO2PS34ZCTPLRAANVtb860u6zO6CETf6bjo3X5BeztCSE227e01iRKtu17OEFZo7vOaX6P9lFj4qATtYmjdpRV6tJDeVvEOmp/urLo
L7f0Xbypr8yAndRrzqRXzBA//XGbx9uEznLqZO4GtrUHVMfU8ClRr9fgqFsNljoiNvMwHTF+eWcbwkBhJyunMdU1oo9GaRt4ToLpAboKfJ1bvK82QfS4yGAeF/35ZWCt
pdEVK9SPYaxGFqSYtz5HPLCvysM7o1TiUnGWchurQEC+RiKPNCSedUh//zGMoklYgSRzI0bl6FxKbPk1yrrrX5zEdZ9js6gjLgy7fk0yf5Q+2yAwybkv2XkSZpYfAOTw
walqLD/vtm1cF5tbt+DZL3pu2h+Lv5rk/LOnOdOIotmAejO2IQLJ3EtuTzKLb0ej2s72xkaoJ/DD+rFf5S1omPKt9Vc6/9UV/BtcF+wqTLc7n4pO0otgL8umvAj8waEU
T8y/Sq0cvxZmap71SWL82H9KV549K55z5FkqbNP8k/ogEL0MEybh04D3qV/I7xDpGlvIP0yuaAIyUcP+uOr9XIEdPGDZxdgTYyOXoXQ25xNqNH7GU9esTf3hsi0o8bQx
TxBQ/DEVRCMHVU4Sn1Z0HmqacwX80iiLaCX54YQzI3kPDPWPBjPadxIlyWHdKKox0SqHTo5ZXIC8JeK3/Pzn0l3qI+ZuqfYuApBSUR+juFvueUipDkKVh2F8LZkUu+vs
nz/OQl8kRH83DeSE3PZkYwLNjC7/A7pIrNZgxRuz20JHvagtrmx5RlRHA1hCZ912X1e7rtL0ONvGljeGkpjg2Ol6shyDe95BiEwGeaPUtIOPd/5KPsNzqtS5ehVH1w9D
gFzRuZoh7jSHa9PxrKZ/enMiB+q7PAyi7oiRxi+BDoad4utDuA6XDs3iR3Ibop0EzsYv45h3A9lakLRgoz48n44mpjr6bZZ/hC3ehutewZCeBPACZWVYQV26a2lXn+Cb
GxgWfmOALp6UbcOhhdzoPnPvjw3u5NJcn0Z5Im5vD9AOlc/r5oW9VcmvSnNWBVBidLUsh785d9jLv3VWmYOoTXOtbeTA4mVD9TjZ0uyLagE4XBvlp+i/zg0pkZNtrXv7
ZBG1tr7uzGfOr0qefo8sRkHiVOfo78vzHFLYyJW+slOiq7YHgB7iBgonO8nyszqTI87D6/i9nw2lQl6hBDYjm6i8GMmStKhZCMZp502E8qRg+3kfdkst7LXfy0fwHX8k
3MESA6W+3Nse0Y3ZWqTmlnHfQXh7iAeVA697IKJRDssQCNWJEQ7T25XI3oKkOzHiu0sLvwdKurf/g3f0ICh/IKwxbFExMvtqQr6NoLeyd8DMFR12Gq6pt75UhqQP24S9
ftESRlprd5Z5sidZs/ad70lRzT1Oy7E72krUlIPe8aSCIP8cuzzId1LYwVCzlANStJT/tfuXiIAmUhhRC46IWIx2Jx/We/8o8/rN1icYga46fagLdKJtTdy91gVWMzTT
f00w5sQwpcvy7MQGseBifXR7TVt9B9Ppf7AyCIQLRDAyZcIVbUj6CDG7FwTYtKQJaj80OVXNs2IOxgA7y6tvbgV8O38ZD1ewbZ0p2CNaU58byhD5C7pFrpWjIF5YC5q1
wUgRuXMRqYelu+TOLaXgCBbNs2VaKiOocoutzna6psU3m40cH/jB8HhElRFCi3nUyZ3n6Bhxa5aKNPBMFCow11MeEbf/+8H4oNb309nD+U1gpwFV98cf36vM3IZKxMcX
xAo491OUJ4rs/5Ho8EZrwzuSzc8KA60V2Xf+GJdg3peJICCskgK3kHvRO8Nnk+HKBWjly68Zfa18z0YvHXNy4dFfSkgEWdAxXThWxYl/L1nUpcNbbAThpMSQ9KQe0PVU
KIPK7+F1TgWBEvV9M0Ob+U2WhtIvBa5OxO5sfxgzr+rmzB86qsOozIRzVmiPZczqgiSS37A324OZ4eJxBFk2HHvr9cZkhGxyWNnIZkIayAR0VUftvvy424dhftMshgB0
AL/YZ/+NzWA/fxYwZitD0oYRzx4lyQjCfnuOI+Pm31Ye66ArAvXfzJGZiQRgG5sJtEF1aDUUapaHlRc2mgd2zz5yVPr1OKZDiGWn6RYYe66PCYpO3eHBiCjTUOprfGrW
f0KzGddyOLR6rfzoZPisiIQYZvH56nWMIleA0XC8gYAZ1ht/y87besaSLCjvxcPN7vLPM7k/XHBzxlikm89IM6dYf2GuJ26A8Kua23OCETZDQfcksEYVc/FgeM6Z7l3z
EvifIlWdDPFDRdh0fhWqiq6vNVoQOTfxvwCLR7z+ixSgOf+LlWaHrYgGy8Q65xKn6f3a7p46YN7DkwfdsUyQxbptKuk5tlSGoGoWhuPNmEJ90Os0KqMr63NNYCAFzpUz
xTa6P/s0WO7yOsycLYQrYfFy8xcDeOc4dwTBOUz5SHJn9trVC0xOPveYT5K9mDw5qM75eVj8dr3CMlgP44qwS6DqdHAm5m7Bsrr0U+IMo8T2bKtgKibLfZlB/4wzLheQ
O13CHKyalNoU1M7598/Ay9sq0entDobWPhdcJGfnSIrF4/PrUARfw0430Vkh2mqgcDcP/USpvgiU9sVy9YOwg/+e9J7MH/olFFwdklsK3N77DFWhUoyB2GSDnV/sJ44c
hivMqw+4fqHO3aLvpVA2eRwhB85ZgNxb7WZeSBkUq6imbQy2yUPaxeVDsXYiC3UIydy9OvB7RgdO2VnH3mE9f70PokjSZ9kGYtZlpO6Ke0bn5QY6eyUc9IgpWOQBuCop
91t6fSnzL1ZkfDxWB1f23Shmaqglq0xCplyyecUWD5H/L1782tXRb35oEYOzYNlQJZpeTdsH9KCf+FSO3Fu1H5/pMtEenUiN4aoD9UCc/MN/tIp32XwomrFFk2MTq6zq
AmvFStFHL2Unbct5rAiqbgh19ZLyuM7nBsSPmIp+yiaFsaUFfpB0/f4vsWDoFsTRLHXKTY3YxuCMntjGJaJNw+v+VHA4i7ZZmXGJGgoxUqdMA8RGN5lGvEkLVgRRXiQ+
OKkScdUaX+cA2tYSVFmpi8qzqQzch1gGtbRJ3IM7a+gJa3KR2FdwIEPLswbawdFyBxR4zQ1xOanA46T3SLcqPa207EwOqZeBkvoWXyqKe/MaE6mRygMFJT0vPX03CPtm
4fH01c/xHgNIJTJlc9UaAKXq/WVCuX4wY0duLzk+WYkV7dpfAHRLM0hVzszVei7n9GRbpEQlAor2BDnn/HXmqvU++hYWX52D8oEX2ORVagXCSVW2h5ib1pQN/SfthShj
FXpv7t5O6Ohygd4StEfGChEnxFQT/MBx6pcpCxde/P7e/c+4++EZ8Qa6yRA0mfRPEPCPpS77hrBRl2HsnfJAgHxjp3WQTyKGfGcDPpDbOoss9lFmlWwEceQALStnf9R8
9ESZme34dDy43JIaFUn/gkf0+1g1VWRFQGPo604evv9YeN6iT0NnhqKTOMirGld8buuMP21j4I8I4lCzFRb/LfDj6UG+57tqMonuq5EtYVouQhYKHKvn/P4kDbbv/cM+
Zkx4XA6AA8ocNFZiWUbotjdi88lU3d5ZYMCuGTfs5uzQnYyVbITgEnSj5zzByxi6HQDuQCaKs7GBoCl2aZJsPfnxf6FFpdjhFwmLBghAqvXB0+sEKrhSM1RoynTIFBCu
VltaRkrq+MDlFfS1ZZKvhyScuvIQ8IAbLCetmz237J+bz0ayQVt6RiCdy3QHjfOhiYrwGbpMPaVWnCng7KBMYp7WCPnLvWg5aNZ1hle4EuCckXHJku0zQIlk0bvzqM4a
GO/TdVfUhwQEjlK/xTc3/NAil3n7rz4kurn/xzWPNFRj9fvl7woLKbLg/nEVjQ7NhaFmye+44j48glyNDIuqU29t18qsFUo1x9hAwMgI6RD45vzA7QDO+Cs7r1FwaIoE
Fb9tYG75mF7XkFjGvnfXq2WdetIGUuU3I9duFrfNXeAjBpgTgXQrcNMmSGsdx8efbTbjm9CuoPymZpgY4unDzfyZ7t0RUj19g/ILf1hCD/uy0hX0uwozsFrLptteUsX5
KRVf0HFUOrn4daq8xuo6q+kjz+C0UafnJqeq9jurhmnTwZ+VvhjD2RDE9T3KkCIUiFGim516M37GjYJYb0E9e9oXh6I/U6T5e0dYhNGL+6DCes5LVvQj0JlugCbcGTO/
pn7N5yI2iZxV07VCTGftfd/GXdR2er/KjuDcLD4Ktm6ZN8ccuoGSsw3fEpMIt35s+otUQKXtzHMg1I5T88IFAjvwmtOE/5mrVm7R4ArEdfYQjsE5hbaqZTTu8C6bK1IB
0QUURirCRn4v2TGrNh4e/BtdGumvL+vwQTeZQs9Wum0+kTDYttXdClZO91j3CKjk0K9pwyTEmDRrAVuOlqt1jPfRtRd+ojfGpfxPflxajgs5PXoCzhcMA8GAOAA9cVS4
dadj4GoNpAi8uHcy7B8Clt5HdgyeXJE/NlBxaXQ58SNpurb3YpHVrQ36ZWax1sfoWmvUBFphy2C3xcXdH0T8NHRiMcssJWkW5KWRkYm6/j4qdHSHT8v/oipI0suNj6W9
Cx8SEum/T9HmiejtDuurEbQT4QeqcLDq+V+fyR4hS1hpyL5Slz8MnxuHewMBMHhVehOcd370/O/h50jJF6Ke08B2c/EBMRK4tkRrgOGYURaE3gE+gPByHvLSbsVSuphy
f6V0KFrxbDb+jUmharfNQnH+5G6BoEWK3Ea06KkxuSCW/YqeyenbMcBqegECcAMQ1v35R3EyA15yayZiMTyaHO6GPNjt8VVVdU8Efxzfw+nApr55e6j/0b/VJIlyUeyy
k3Z6aPIP4FAxkTTzNYacf30Sfu3/Jo+Ja5Zqk0+p7+b3p86LrpC428YhegaxnQ6Mz/N2e81B5fsWlHiNOpqurHZK/KAAyvyvnUVlRBDZxS+k7fV00RhhcL4g72YONh15
sow0xuPKaiIYeURDJITrQv4AYiAy9DX9ewAFuYLqga2hHhk8P6hwHm7I/yfGoTI3gSy+RkdA5ojH8PFm55OuJGdeYNe1dsLo0OSgRFLMOBT0ILF+E8t5T8UskeQH6Zry
laq/1yf2yM1SUmOZKTtnd9dgYLGJ4WAGSKACFmfS5mWWpgCgyZZJTPyEgwd0fSYNMPKz9Sh/34ajn+ffZHTWWa+uMyTCkcy6nC8DxIwrUZwLMyPcJ9D6NVYlKH4HoL96
kw+bH0rqYuQwqtJxcwjXeruoyeoEkipDLu/xTlAjsLQ0xZ1tlk04OSVtdEu1CIL/sDAyr3ovx9cABnKH61LIqJ1VIsQSMEC+c6UV+p9kJ6d2KT8K6MfmYZQKHBzJ7+MI
WcQlyv8SCtA7PIMVQYuULy5Vz9RGI0a95idlBuu4pinhER4j2Dtv/xFJfHFl1H85RGK651XpjTusWX9hUX9LspOwYKFOJsTSo6+C72hjnv8KahY/izOQ3UGbt52SC/YG
4uztQBZgI5jkVBABUf/9zM+8bOILOt1WXoszL/7JhOFsw8M+E9v/i8qCpZZTxFnHNcSEG3iiSuVOQZgtVaundrOWUh24fPCLzqRasK4L2Mj1vIMCQeNcT/rewcvSFQNl
4jUd2ebnP2DbMmOq9MvN/gw396r4iiylRBqiWFKmdnAb6MLYQsvmKgdEykBNGxv7Zu5w60IeS1yW+IXzKTGpKd8STwtevrhnMo47rRbwvaE+xcp9PE58dfdCTnvMtFGj
V8RBjeLZmEanH9kP5AQZpqsiBfvWcDcpLwtEp51s02tq99VjEEpb0PyL4Vtz30VdP5B9x2bsoaxi4Pj09p0fzcdHHaJ4uC2lmq8DgoelODtnN/GlJtHUwyF5xjyQxdhR
xurKAXJ4EKVgYoTNj8bHzXONHrz7qkEOTbHeloCv0neIRn+cK8gNAAAA
]]
}
local textureId = exTextureCreateFromBase64(huohuo.base64, "DXT5")
-- 定义自定义贴图
g_HuoHuo_ImageId = exPackedTextureImageCreate({
    Texture = textureId,
    -- 贴图在纹理中的位置
    CoordsX = 0, CoordsY = 0,
    -- 贴图的尺寸
    DimensionsX = huohuo.size[1], DimensionsY = huohuo.size[2],
    -- 源纹理的尺寸
    TextureDimensionsX = huohuo.size[1], TextureDimensionsY = huohuo.size[2],
    -- 旋转角度
    Rotated = 0
})

-- ===== 海克斯面板按钮「一直闪」提醒=====
-- 让技能栏里那个海克斯面板按钮一直闪，直到玩家真的把面板打开（HextechRune:ShowPanel 里调停）。
g_HextechPanelBtnIndex = 5             -- 顶部按钮 5 
g_HextechPanelBlinkIntervalFrames = 6  -- 6 帧 ≈ 0.4 秒切换一次
g_HextechPanelBlinkToken = {}
g_HextechPanelBlinkStep = {}
g_HextechPanelBlinkSchedulerId = {}

-- 每次切换：奇数次点亮、偶数次熄灭。令牌变了（来了新选择 / 已经停手）就让这一串自己失效。
function g_HextechPanelBlinkTick(playerIndex, token)
    if g_HextechPanelBlinkToken[playerIndex] ~= token then
        return
    end
    local step = (g_HextechPanelBlinkStep[playerIndex] or 0) + 1
    g_HextechPanelBlinkStep[playerIndex] = step
    local on = 1
    if mod(step, 2) == 0 then
        on = 0
    end
    exCenterTopBtnToggleHighLightForPlayer("Player_" .. playerIndex,
        g_HextechPanelBtnIndex, on)
end

function CenterTopBtnFunc_BlinkHextechPanelButton(playerIndex)
    if playerIndex == nil or playerIndex < 1 or playerIndex > 8 then
        return false
    end
    if g_EnableHextechRune ~= 1 then
        return false
    end
    if SchedulerModule == nil or SchedulerModule.call_every_x_frame == nil then
        return false
    end
    -- 已经在闪：换令牌把上一串停掉（无限循环不会自己结束，不回收会白烧调度器）。
    CenterTopBtnFunc_StopHextechPanelBlink(playerIndex)
    local token = (g_HextechPanelBlinkToken[playerIndex] or 0) + 1
    g_HextechPanelBlinkToken[playerIndex] = token
    g_HextechPanelBlinkStep[playerIndex] = 0
    -- repeat_num 传 nil = 无限次：一直闪到玩家开面板为止。
    g_HextechPanelBlinkSchedulerId[playerIndex] =
        SchedulerModule.call_every_x_frame(g_HextechPanelBlinkTick,
            g_HextechPanelBlinkIntervalFrames, nil, { playerIndex, token })
    return true
end

-- 停手：面板打开了、或者玩家已经不缺提醒时调用（幂等，重复调用没有副作用）。
function CenterTopBtnFunc_StopHextechPanelBlink(playerIndex)
    if playerIndex == nil or playerIndex < 1 or playerIndex > 8 then
        return false
    end
    local id = g_HextechPanelBlinkSchedulerId[playerIndex]
    if id == nil and g_HextechPanelBlinkToken[playerIndex] == nil then
        return false
    end
    -- 令牌置空 = 让这一串的回调立刻失效（即使暂停调用没生效也不会再点亮）。
    g_HextechPanelBlinkToken[playerIndex] = nil
    g_HextechPanelBlinkStep[playerIndex] = nil
    g_HextechPanelBlinkSchedulerId[playerIndex] = nil
    if id ~= nil and SchedulerModule ~= nil
        and SchedulerModule.pause_scheduler ~= nil then
        SchedulerModule.pause_scheduler(id)
    end
    exCenterTopBtnToggleHighLightForPlayer("Player_" .. playerIndex,
        g_HextechPanelBtnIndex, 0)
    return true
end
