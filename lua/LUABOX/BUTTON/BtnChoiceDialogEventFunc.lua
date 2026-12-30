-- 讲解见 analysis/地图注释说明文档.md 附录 A.26

devil_max = 200
angel_max = 200

g_GameMode = 1;
g_EnableDeathModeEffect = 0;
g_EnableShrinkMode = 0;
g_DisableSeaArmy = 0;
g_DrawMode = 0; -- 0: disabled, 1: lucky crate, 2: pure draw (tech-limited), 3: pure draw (full random)
g_LuckyCrateMode = 0; -- compatibility flag used by the existing lucky-crate implementation
g_HextechCount = 0; -- 海克斯符文发放次数：可选 0~4，默认随局外“开启随机箱子”配置选择 0 或 3
g_HextechCountManuallySet = false; -- 房主是否在选项 5 手动设置过海克斯次数（设置过就不再被随机箱子默认值覆盖）
g_EnableHextechRune = 0; -- 海克斯符文系统是否启用（g_HextechCount > 0 时置 1）

function BtnChoiceDialogEventFunc_ApplyHostHextechSetting()
    g_EnableHextechRune = 0
    if g_HextechCount ~= nil and g_HextechCount > 0 then
        g_EnableHextechRune = 1
    end
    if CenterTopBtnFunc_UpdateHextechPanelButton ~= nil then
        CenterTopBtnFunc_UpdateHextechPanelButton()
    end
end

g_GameModeName = {
    [1] = Localization.get("game_mode.name.1"),
    [2] = Localization.get("game_mode.name.2"),
    [4] = Localization.get("game_mode.name.4"),
}

g_GameModeOptions = {
    { Name = Localization.get("game_mode.option.1.name") },
    { Name = Localization.get("game_mode.option.2.name") },
    { Name = Localization.get("game_mode.option.3.name") },
    { Name = Localization.get("game_mode.option.4.name") },
    { Name = Localization.get("game_mode.option.5.name") },
    { Name = Localization.get("game_mode.option.6.name") },
}
MARKET_DIALOG_ID_OFFSET = 100

GAMEMODE_DIALOG_ID = 201
DRAW_MODE_DIALOG_ID = 202
HEXTECH_MODE_DIALOG_ID = 203
MORE_OPTIONS_DIALOG_ID = 204

SKILL_DIALOG_ID_OFFSET = 1000
SKILL_DIALOG_ID_OFFSET2 = 2000
PURCHASE_TECH_DIALOG_ID = 701
RECYCLE_UNIT_DIALOG_ID = 801
g_SkillNames = {
    Localization.get("skill.name.1"),
    Localization.get("skill.name.2"),
    Localization.get("skill.name.3"),
    Localization.get("skill.name.4"),
    Localization.get("skill.name.5"),
    Localization.get("skill.name.6"),
}
Localization.on_language_changed(function()
    g_GameModeName = {
        [1] = Localization.get("game_mode.name.1"),
        [2] = Localization.get("game_mode.name.2"),
        [4] = Localization.get("game_mode.name.4"),
    }
    g_GameModeOptions[1].Name = Localization.get("game_mode.option.1.name")
    g_GameModeOptions[2].Name = Localization.get("game_mode.option.2.name")
    g_GameModeOptions[3].Name = Localization.get("game_mode.option.3.name")
    g_GameModeOptions[4].Name = Localization.get("game_mode.option.4.name")
    g_GameModeOptions[5].Name = Localization.get("game_mode.option.5.name")
    g_GameModeOptions[6].Name = Localization.get("game_mode.option.6.name")
    g_SkillNames = {
        Localization.get("skill.name.1"),
        Localization.get("skill.name.2"),
        Localization.get("skill.name.3"),
        Localization.get("skill.name.4"),
        Localization.get("skill.name.5"),
        Localization.get("skill.name.6"),
    }
end)
g_PreselectedSkillIndices = {}

-- 本方实际占用的玩家槽位，按座位表顺序。真人、电脑都算（电脑也吃技能组），只有空位/关闭位不算：
-- 但席位必须取自 g_Seat7 = {1,2,8,3} / g_Seat8 = {4,5,7,6}：
function BtnChoiceDialogEventFunc_GetSideOccupiedPlayerIndices(sideStartIndex)
    local playerIndices = {}
    local seats = g_Seat7
    if sideStartIndex >= 5 then
        seats = g_Seat8
    end
    for seatPos = 1, 4, 1 do
        local playerIndex = seats[seatPos]
        -- P[i] 是本图各玩家对象（UNITCOUNTERINI_0.lua 里 GetObjectByScriptName("P"..i)），空位为 nil。
        local isHuman = EvaluateCondition("PLAYER_IS_HUMAN_OR_AI_PERSONALITY",
            "Player_" .. playerIndex, "Human")
        if isHuman or (P ~= nil and P[playerIndex] ~= nil) then
            tinsert(playerIndices, playerIndex)
        end
    end
    return playerIndices
end

-- 玩家 → 技能组数组下标：按「本边第几个占位玩家」压缩编号（1..4 魔鬼、5..8 天使）。
-- 满 8 位时与 playerIndex 一一对应；有空位时不留洞 —— 1v1 用 1 / 5，2v2 用 1、2 / 5、6。
-- 空位因此不再占掉一项，对称模式两边同一序号必然抽到同一组。
function BtnChoiceDialogEventFunc_GetSkillIndexForPlayer(playerIndex)
    local sideStartIndex = 1
    if g_IsAngelSeat(playerIndex) then
        sideStartIndex = 5
    end
    local playerIndices = BtnChoiceDialogEventFunc_GetSideOccupiedPlayerIndices(sideStartIndex)
    for i = 1, getn(playerIndices), 1 do
        if playerIndices[i] == playerIndex then
            return sideStartIndex - 1 + i
        end
    end
    return nil
end

-- 房主预选/随机要定义几项技能组：按两边实到玩家数的多者（满 8 位 = 4 项、2v2 = 2 项、1v1 = 1 项），
-- 一个都认不出来（编辑器/回放）时退回 4 项。
function BtnChoiceDialogEventFunc_GetPreselectSlotCount()
    local sideCount = max(
        getn(BtnChoiceDialogEventFunc_GetSideOccupiedPlayerIndices(1)),
        getn(BtnChoiceDialogEventFunc_GetSideOccupiedPlayerIndices(5)))
    if sideCount < 1 then
        return 4
    end
    if sideCount > 4 then
        return 4
    end
    return sideCount
end

function BtnChoiceDialogEventFunc_FinishMarketTower(objectId)
    local tower = GetObjectById(objectId)
    ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", tower, "IN_SHIELD_SPHERE", 1)
    ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", tower, "UNPACKING", 0)
end

g_BuyTowerId = {
    ["JapanPointShieldControlTower"] = {
        ["angel"] = 0,
        ["evil"] = 0,
    },
    ["SovietHeavyAntiAirMissileTurret"] = {
        ["angel"] = 0,
        ["evil"] = 0,
    },
    ["JapanKamikazeCommandTower"] = {
        ["angel"] = 0,
        ["evil"] = 0,
    },
    ["CelestialEnergyRailgunBase"] = {
        ["angel"] = 0,
        ["evil"] = 0,
    },
    ["AlliedAegisLargeDefenseBase"] = {
        ["angel"] = { 0, 0 },
        ["evil"] = { 0, 0 },
    }
}
g_MarketTowerBasePrice = {
    shield = 10000, sakura = 10000, poplar = 10000, aegis = 12000, railgun = 15000,
}
g_HextechTowerDefenseExpert = g_HextechTowerDefenseExpert or { false, false, false, false, false, false, false, false }

function BtnChoiceDialogEventFunc_HasTowerDefenseExpert(playerIndex)
    return g_HextechTowerDefenseExpert ~= nil
        and g_HextechTowerDefenseExpert[playerIndex] == true
end

function BtnChoiceDialogEventFunc_GetTowerPrice(playerIndex, basePrice)
    if BtnChoiceDialogEventFunc_HasTowerDefenseExpert(playerIndex) then
        return floor(basePrice * 0.5)
    end
    return basePrice
end

-- 交易市场买塔成功后的队内播报。
function BtnChoiceDialogEventFunc_BroadcastMarketTowerBought(playerIndex, towerNameKey)
    local message = Localization.get("market.tower.bought", playerIndex,
        Localization.get(towerNameKey))
    g_BroadcastToSideSeats(playerIndex, message, 10)
end

-- 返回本方当前最前排的存活陆地防御塔；前排损失后自动依次后退到下一座塔。
function BtnChoiceDialogEventFunc_GetFrontDefenseTower(playerIndex)
    local towerNames = { "T71", "T72", "T73", "T74" }
    if g_IsAngelSeat(playerIndex) then
        towerNames = { "T81", "T82", "T83", "T84" }
    end
    for i = 1, 4, 1 do
        local tower = GetObjectByScriptName(towerNames[i])
        if ObjectIsAlive(tower) then
            return tower
        end
    end
    return nil
end

-- 从内圈往外找第一个空槽；scanLimit 以外的外圈槽位只允许塔防专家使用。
function BtnChoiceDialogEventFunc_AllocateAegisSlot(slots, scanLimit)
    for i = 1, scanLimit, 1 do
        if not ObjectIsAlive(slots[i]) then
            return i
        end
    end
    return nil
end

-- 槽位索引 → 相对走廊中心点的横向偏移：奇数索引在 +Y 侧、偶数索引在 -Y 侧，每外扩一环距离加 60。
function BtnChoiceDialogEventFunc_GetAegisLateralOffset(slotIndex)
    local ringCount = floor((slotIndex - 1) / 2)
    local lateralDirection = 1
    if slotIndex - ringCount * 2 == 2 then
        lateralDirection = -1
    end
    return lateralDirection * (126.75 + ringCount * 60)
end

g_CelestialTowerShadowFilter = nil

function BtnChoiceDialogEventFunc_GetCelestialTowerShadowFilter()
    if g_CelestialTowerShadowFilter == nil then
        g_CelestialTowerShadowFilter = CreateObjectFilter({
            Rule = "ANY",
            Relationship = "SAME_PLAYER",
            IncludeThing = { "CC_ShadowObject", "CC_ShadowParalyzer" },
        })
    end
    return g_CelestialTowerShadowFilter
end

-- 延迟回调只收 objectId（跨帧不缓存单位句柄）；这几帧里塔被打掉就跳过。
function BtnChoiceDialogEventFunc_ClearCelestialTowerCore(objectId)
    if not ObjectIsAlive(objectId) then
        return
    end
    local object = GetObjectById(objectId)
    local x, y, z = ObjectGetPosition(object)
    local shadows, count = ObjectFindObjects(object,
        {X = x, Y = y, Z = z, Radius = 5, DistType = "CENTER_2D"},
        BtnChoiceDialogEventFunc_GetCelestialTowerShadowFilter())
    for i = 1, count, 1 do
        if shadows[i] ~= nil then
            ExecuteAction("NAMED_DELETE", shadows[i])
        end
    end
end

function BtnChoiceDialogEventFunc_FinishCelestialTower(objectId)
    ObjectSetObjectStatus(GetObjectById(objectId), "POINT_DEFENSE_DRONE_ATTACHED")
    SchedulerModule.delay_call(BtnChoiceDialogEventFunc_ClearCelestialTowerCore,
        3, {objectId})
end

-- 天门神弓的取位与加成，市场购买与符文赠送共用：站在樱花井再往后一格（253.5），
-- 血量与埃奎斯同款 9000，只加射程 ×1.75、不带视野（带视野会使天弓推塔）。
function BtnChoiceDialogEventFunc_CreateCelestialRailgun(playerIndex)
    local behindDirection = -1;
    local playerOwn = "PlyrCivilian";
    local pos = {X = 2646.5, Y = 3102.5, Z = 210};
    if g_IsAngelSeat(playerIndex) then
        behindDirection = 1;
        playerOwn = "PlyrCreeps";
        pos = {X = 4403.5, Y = 3102.5, Z = 210};
    end
    local frontTower = BtnChoiceDialogEventFunc_GetFrontDefenseTower(playerIndex)
    if ObjectIsAlive(frontTower) then
        local towerX, towerY, towerZ = ObjectGetPosition(frontTower);
        pos = {X = towerX + behindDirection * 253.5, Y = towerY, Z = towerZ};
    end
    local id = exCreateObject({
        ObjectType = FastHash("CelestialEnergyRailgunBase"),
        TeamName = playerOwn.."/team"..playerOwn,
        Position = pos,
        Angle = 0,
        Health = 9000
    });
    if not g_CelestialEnergyRailgunBaseRangeX175Modifier then
        g_CelestialEnergyRailgunBaseRangeX175Modifier = exAttributeModifierCreate(
            { RANGE = 1.75 }, 1)
    end
    ObjectLoadAttributeModifier(GetObjectById(id), g_CelestialEnergyRailgunBaseRangeX175Modifier)
    -- 与其余氪金塔同款收尾：免疫冷冻 + 购买当帧即可用（见 FinishMarketTower）。
    BtnChoiceDialogEventFunc_FinishMarketTower(id)
    BtnChoiceDialogEventFunc_FinishCelestialTower(id)
    return id
end


function onUserBtnChoiceDialogEvent(playerName, btnIndex, dialogId)
    local round = exCounterGetByName("lvc")
    local previous = SetWorldBuilderThisPlayer(1)

    ButtonChoiceDialogManager:OnUserButtonChoiceDialogEvent(playerName, dialogId, btnIndex)
    
    if dialogId == 301 then
        if btnIndex == 1 then
            MsgCommand_BanSea()
        elseif btnIndex == 2 then
            MsgCommand_BanInfantry()
        end
    end

    SetWorldBuilderThisPlayer(previous)
end

-- 颜色分档在 g_PlayerColorName（lua/GAME/BasicVar1.lua），红/粉、绿/浅绿已按实际队色分开。
function BtnChoiceDialogEventFunc_TransferColorLabel(index)
    local colorName = g_PlayerColorName(index)
    if colorName == nil or colorName == "" then
        return ""
    end
    return format("(%s)", colorName)
end

function BtnChoiceDialogEventFunc_ShowMarketDialog(playerIndex)
    local dialogData = {
        DialogId = MARKET_DIALOG_ID_OFFSET + playerIndex,
        PlayerName = "Player_" .. playerIndex,
        PlayerIndex = playerIndex,
        Title = Localization.get("market.title"),
        Page = 1,
    }
    dialogData.RefreshData = function(self)
        local playerIndex = self.PlayerIndex
        local investedMax, investedMoney = devil_max, devil_money
        if g_IsAngelSeat(playerIndex) then
            investedMax, investedMoney = angel_max, angel_money
        end
        -- 开着投资功能才把「投资金额(上限)」补上去。
        if g_EnableHextechRune == 1 then
            self.Title = Localization.get("market.title")
        else
            self.Title = Localization.get("market.title_with_investment", investedMax,
                investedMoney)
        end

        -- 转账目标只列「本侧实际有人」的队友：空位没有玩家，不该出转账项（也不该能转钱进去）。
        -- 名单顺序沿用座位表，选项数会随实到人数变化，点击序号由 OnChoice 按 getn 顺延。
        local transferTargets = g_TfIdx(playerIndex)
        self.TransferTargets = transferTargets
        roles = {}
        for k = 1, 4 do
            roles[g_Seat7[k]] = Localization.get("board.role.devil" .. k)
            roles[g_Seat8[k]] = Localization.get("board.role.angel" .. k)
        end
        roleText = function(k) return roles[k] or ("Player_" .. k) end
        
        local nextInvestmentText = Localization.get("market.next_investment.devil")
        if g_IsAngelSeat(playerIndex) then
            nextInvestmentText = Localization.get("market.next_investment.angel")
        end
        nextInvestmentText = nextInvestmentText .. Localization.get("market.next_investment.benefit")

        if self.Page == 2 then
            local shieldTowerPrice = BtnChoiceDialogEventFunc_GetTowerPrice(playerIndex, g_MarketTowerBasePrice.shield)
            local sakuraWellPrice = BtnChoiceDialogEventFunc_GetTowerPrice(playerIndex, g_MarketTowerBasePrice.sakura)
            local poplarTowerPrice = BtnChoiceDialogEventFunc_GetTowerPrice(playerIndex, g_MarketTowerBasePrice.poplar)
            local aegisPrice = BtnChoiceDialogEventFunc_GetTowerPrice(playerIndex, g_MarketTowerBasePrice.aegis)
            local tianmenBowPrice = BtnChoiceDialogEventFunc_GetTowerPrice(playerIndex, g_MarketTowerBasePrice.railgun)
            self.Choices = {
                Localization.get("market.buy_shield_tower", shieldTowerPrice), -- 1
                Localization.get("market.buy_sakura_well", sakuraWellPrice), -- 2
                Localization.get("market.buy_poplar_tower", poplarTowerPrice), -- 3
                Localization.get("market.buy_aegis_shield_generator", aegisPrice), -- 4
                Localization.get("market.buy_tianmen_bow", tianmenBowPrice), -- 5
                Localization.get("market.back_to_main_page"), -- 6
            }
        else
            local choices = {}
            -- 转账项第二段 = 队友队色（颜色分档见 g_PlayerColorName），拿不到颜色就只有「恶魔2号」。
            for k = 1, getn(transferTargets) do
                local target = transferTargets[k]
                tinsert(choices, Localization.get("market.transfer.choice", roleText(target),
                    BtnChoiceDialogEventFunc_TransferColorLabel(target)))
            end
            -- 转账项之后依次是：自动转账开关 → 购买投资 → 更多防御建筑 → 回到战场。
            -- 「回到战场」按要求放到最底部（最后一个选项）。开关状态与流程见
            -- lua/GAME/BasicVar1.lua 末尾的 g_AutoTransfer* 段。
            local autoTransferText = Localization.get("market.auto_transfer.on")
            local autoState = g_AutoTransferState and g_AutoTransferState[playerIndex]
            if autoState ~= nil and autoState.Enabled == 1 then
                autoTransferText = Localization.get("market.auto_transfer.off")
            end
            tinsert(choices, autoTransferText)
            -- 锻体（棱彩符文）按持有份数打折，所以价格文案也要跟着现算的价走（附录 A.115.2）。
            if g_EnableHextechRune == 1 then
                local forgePrice = g_ForgeCost
                if g_ForgePriceForPlayer ~= nil then
                    forgePrice = g_ForgePriceForPlayer(playerIndex)
                end
                tinsert(choices, Localization.get("market.forge.buy.price", forgePrice))
            else
                tinsert(choices, nextInvestmentText)
            end
            tinsert(choices, Localization.get("market.more_defense_buildings"))
            tinsert(choices, Localization.get("market.back_to_battle"))
            self.Choices = choices
        end
        --if g_PlayerDebtCount[self.PlayerName] == 0 then
        --    local debtMoney = g_TowerDestroyProgress * 2600 + 4000;
        --    tinsert(self.Choices, format("向银行贷款 %d\n(将会3分钟无收入)", debtMoney)) -- 5
        --else
            -- 您已贷款，无法再次贷款
        --end
    end
    dialogData.OnChoice = function(self, buttonIndex)
        -- 记一下「玩家刚点过这个面板」：自动转账因资金不足自己关掉时，靠这个时间窗
        if g_AutoTransferTouch ~= nil then
            g_AutoTransferTouch[self.PlayerIndex] = GetFrame()
        end
        if self.Page == 2 then
            if buttonIndex == 1 then
                self:BuyJapanPointShieldControlTower()
                return
            elseif buttonIndex == 2 then
                self:BuyJapanKamikazeCommandTower()
                return
            elseif buttonIndex == 3 then
                self:BuySovietHeavyAntiAirMissileTurret()
                return
            elseif buttonIndex == 4 then
                self:BuyAlliedAegisLargeDefenseBase()
                return
            elseif buttonIndex == 5 then
                self:BuyCelestialEnergyRailgunBase()
                return
            elseif buttonIndex == 6 then
                self.Page = 1
            end
            self:RefreshData()
            ButtonChoiceDialogManager:ShowDialog(self)
            return
        end
        -- 转账项数量随「本侧有人」的队友数变化（1~3 项），后四项序号按 targetCount 顺延。
        local targetCount = getn(self.TransferTargets or {})
        if buttonIndex >= 1 and buttonIndex <= targetCount then
            self:TransferMoney(self.TransferTargets[buttonIndex])
        elseif buttonIndex == targetCount + 1 then
            -- 自动转账开关（文案在 RefreshData 里按当前状态切）
            g_AutoTransferToggle(self.PlayerIndex, self.PlayerName)
        elseif buttonIndex == targetCount + 2 then
            -- 海克斯模式下这一行是「2500购买锻造器」：买成功后关掉市场面板，
            if g_EnableHextechRune == 1 then
                local bought = g_ForgePurchase ~= nil
                    and g_ForgePurchase(self.PlayerIndex, self.PlayerName)
                if bought then
                    exHideCustomBtnChoiceDialogForPlayer(self.PlayerName)
                    return
                end
                self:RefreshData()
                ButtonChoiceDialogManager:ShowDialog(self)
                return
            end
            self:InvestMoney()
        elseif buttonIndex == targetCount + 3 then
            self.Page = 2
        elseif buttonIndex == targetCount + 4 then
            -- 回到战场（因此不再显示交易市场对话框）
            return
        end
        -- 重新刷新数据并显示对话框
        self:RefreshData()
        ButtonChoiceDialogManager:ShowDialog(self)
    end
    dialogData.TransferMoney = function(self, transferTargetIndex)
        if transferTargetIndex == nil then return end
        -- 手动与自动转账共用同一条流程（LUABOX/BUTTON/CenterTopBtnFuncExtra.lua 的 g_AutoTransferPay）：
        -- 成功时它还会顺手把自动转账的目标切成这一个，并把安全锁计数清零。
        g_AutoTransferPay(self.PlayerIndex, transferTargetIndex, self.PlayerName)
    end
    -- 处理购买投资
    dialogData.InvestMoney = function(self)
        local playerIndex = self.PlayerIndex
        local start = exCounterGetByName("start")
        local money = exPlayerGetCurrentMoney(self.PlayerName)
        local isInvestementMax, totalInvestedMoney = false, 0
        if g_IsDevilSeat(playerIndex) and devil_money >= devil_max then
            isInvestementMax = true
        elseif g_IsAngelSeat(playerIndex) and angel_money >= angel_max then
            isInvestementMax = true
        end
        if isInvestementMax then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.invest.failed.max"), 5)
        elseif start <= 600 then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.invest.failed.start_only"), 5)
        elseif money < 100 then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.invest.failed.insufficient"), 5)
        else
            if g_IsDevilSeat(playerIndex) then
                devil_money = devil_money + 100
                totalInvestedMoney = devil_money
            else
                angel_money = angel_money + 100
                totalInvestedMoney = angel_money
            end
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.invest.success", totalInvestedMoney), 5)
            ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, '-100')
        end
    end
    -- 处理贷款
    dialogData.TakeLoan = function(self)
        local debtMoney = g_TowerDestroyProgress * 2600 + 4000;
        ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, debtMoney)
        exMessageAppendToMessageArea(Localization.get("market.loan.message", self.PlayerIndex))
        exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.loan.success"), 10)

        g_PlayerInDebt[self.PlayerName] = 1;
        g_PlayerDebtCount[self.PlayerName] = g_PlayerDebtCount[self.PlayerName] + 1;

        SchedulerModule.delay_call(function(pName)
            g_PlayerInDebt[pName] = 0;
        end, 15 * 60 * 3, {self.PlayerName})
    end
    dialogData.BuyJapanPointShieldControlTower = function(self)
        local sideName = "evil";
        local playerOwn = "PlyrCivilian";
        local pos = g_GetMarketTowerPos(self.PlayerIndex, 84.5, 2900, 3187);
        if g_IsAngelSeat(self.PlayerIndex) then
            sideName = "angel";
            playerOwn = "PlyrCreeps";
            pos = g_GetMarketTowerPos(self.PlayerIndex, 84.5, 4150, 3187);
        end
        local objectId = g_BuyTowerId["JapanPointShieldControlTower"][sideName];
        local ignoresLimit = BtnChoiceDialogEventFunc_HasTowerDefenseExpert(self.PlayerIndex)
        if ObjectIsAlive(objectId) and not ignoresLimit then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.tower.already_exists"), 10);
            return;
        end
        local price = BtnChoiceDialogEventFunc_GetTowerPrice(self.PlayerIndex, g_MarketTowerBasePrice.shield)
        local money = exPlayerGetCurrentMoney(self.PlayerName)
        if money < price then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.funds.insufficient"), 10);
            return;
        end
        local id = exCreateObject({
            ObjectType = FastHash("JapanPointShieldControlTower"),
            TeamName = playerOwn.."/team"..playerOwn,
            Position = {X = pos.X, Y = pos.Y, Z = 210},
            Angle = 0,
            Health = 5500
        });
        if not ignoresLimit then
            g_BuyTowerId["JapanPointShieldControlTower"][sideName] = id;
        end
        local tower = GetObjectById(id);
        ObjectLoadAttributeModifier(tower,'AttributeModifier_BoxRateOfFireUp', 999999)
        ObjectLoadAttributeModifier(tower,'AttributeModifier_BoxRangeUp', 999999)
        BtnChoiceDialogEventFunc_FinishMarketTower(id)

        ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, -price);
        BtnChoiceDialogEventFunc_BroadcastMarketTowerBought(self.PlayerIndex,
            "market.tower_name.shield")

    end
    dialogData.BuySovietHeavyAntiAirMissileTurret = function(self)
        local sideName = "evil";
        local playerOwn = "PlyrCivilian";
        local pos = g_GetMarketTowerPos(self.PlayerIndex, -84.5, 2900, 3018);
        if g_IsAngelSeat(self.PlayerIndex) then
            sideName = "angel";
            playerOwn = "PlyrCreeps";
            pos = g_GetMarketTowerPos(self.PlayerIndex, -84.5, 4150, 3018);
        end
        local objectId = g_BuyTowerId["SovietHeavyAntiAirMissileTurret"][sideName];
        local ignoresLimit = BtnChoiceDialogEventFunc_HasTowerDefenseExpert(self.PlayerIndex)
        if ObjectIsAlive(objectId) and not ignoresLimit then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.tower.already_exists"), 10);
            return;
        end
        local price = BtnChoiceDialogEventFunc_GetTowerPrice(self.PlayerIndex, g_MarketTowerBasePrice.poplar)
        local money = exPlayerGetCurrentMoney(self.PlayerName)
        if money < price then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.funds.insufficient"), 10);
            return;
        end
        local id = exCreateObject({
            ObjectType = FastHash("SovietHeavyAntiAirMissileTurret"),
            TeamName = playerOwn.."/team"..playerOwn,
            Position = {X = pos.X, Y = pos.Y, Z = 210},
            Angle = 0,
            Health = 9000
        });
        if not ignoresLimit then
            g_BuyTowerId["SovietHeavyAntiAirMissileTurret"][sideName] = id;
        end
        local tower = GetObjectById(id);
        ObjectLoadAttributeModifier(tower,'AttributeModifier_MAP_Area_FireSpeed_Up', 999999)
        ObjectLoadAttributeModifier(tower,'AttributeModifier_JapanNanoEnhanceDroneReinforcement', 999999)
        -- 胡杨塔射程增加 50%，最终为基础射程的 1.5 倍；塔不会移动，视野必须同步放大才能真正打到。
        if not g_SovietHeavyAntiAirMissileTurretRangeX15Modifier then
            g_SovietHeavyAntiAirMissileTurretRangeX15Modifier = exAttributeModifierCreate(
                { RANGE = 1.5, VISION = 1.5 }, 1)
        end
        ObjectLoadAttributeModifier(tower, g_SovietHeavyAntiAirMissileTurretRangeX15Modifier)
        BtnChoiceDialogEventFunc_FinishMarketTower(id)

        ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, -price);
        BtnChoiceDialogEventFunc_BroadcastMarketTowerBought(self.PlayerIndex,
            "market.tower_name.poplar")

    end
    dialogData.BuyJapanKamikazeCommandTower = function(self)
        local sideName = "evil";
        local playerOwn = "PlyrCivilian";
        local behindDirection = -1;
        local pos = {X = 2773.25, Y = 3102.5, Z = 210};
        if g_IsAngelSeat(self.PlayerIndex) then
            sideName = "angel";
            playerOwn = "PlyrCreeps";
            behindDirection = 1;
            pos = {X = 4276.75, Y = 3102.5, Z = 210};
        end
        local frontTower = BtnChoiceDialogEventFunc_GetFrontDefenseTower(self.PlayerIndex)
        if ObjectIsAlive(frontTower) then
            local towerX, towerY, towerZ = ObjectGetPosition(frontTower);
            -- 以当前最前排存活塔为中心：左侧向左、右侧向右是后方。
            local behindDistance = 126.75;
            pos = {X = towerX + behindDirection * behindDistance, Y = towerY, Z = towerZ};
        end
        local objectId = g_BuyTowerId["JapanKamikazeCommandTower"][sideName];
        local ignoresLimit = BtnChoiceDialogEventFunc_HasTowerDefenseExpert(self.PlayerIndex)
        if ObjectIsAlive(objectId) and not ignoresLimit then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.tower.already_exists"), 10);
            return;
        end
        local price = BtnChoiceDialogEventFunc_GetTowerPrice(self.PlayerIndex, g_MarketTowerBasePrice.sakura)
        local money = exPlayerGetCurrentMoney(self.PlayerName)
        if money < price then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.funds.insufficient"), 10);
            return;
        end
        local id = exCreateObject({
            ObjectType = FastHash("JapanKamikazeCommandTower"),
            TeamName = playerOwn.."/team"..playerOwn,
            Position = {X = pos.X, Y = pos.Y, Z = pos.Z},
            Angle = 0,
            -- 与埃奎斯护盾发生器使用相同的 9000 生命值。
            Health = 9000
        });
        -- 樱花井射程增加 50%，最终为基础射程的 1.5 倍；塔不会移动，视野必须同步放大才能真正打到。
        if not g_JapanKamikazeCommandTowerRangeX15Modifier then
            g_JapanKamikazeCommandTowerRangeX15Modifier = exAttributeModifierCreate(
                { RANGE = 1.5, VISION = 1.5 }, 1)
        end
        ObjectLoadAttributeModifier(GetObjectById(id), g_JapanKamikazeCommandTowerRangeX15Modifier)
        -- 与其余氪金塔同款收尾：免疫冷冻 + 购买当帧即可用（见 FinishMarketTower）。
        BtnChoiceDialogEventFunc_FinishMarketTower(id)
        if not ignoresLimit then
            g_BuyTowerId["JapanKamikazeCommandTower"][sideName] = id;
        end
        ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, -price);
        BtnChoiceDialogEventFunc_BroadcastMarketTowerBought(self.PlayerIndex,
            "market.tower_name.sakura")
    end
    -- 天门神弓（神州防御塔）：限购 1 座，塔防专家半价且无视数量限制。
    dialogData.BuyCelestialEnergyRailgunBase = function(self)
        local sideName = "evil";
        if g_IsAngelSeat(self.PlayerIndex) then
            sideName = "angel";
        end
        local objectId = g_BuyTowerId["CelestialEnergyRailgunBase"][sideName];
        local ignoresLimit = BtnChoiceDialogEventFunc_HasTowerDefenseExpert(self.PlayerIndex)
        if ObjectIsAlive(objectId) and not ignoresLimit then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.tower.already_exists"), 10);
            return;
        end
        local price = BtnChoiceDialogEventFunc_GetTowerPrice(self.PlayerIndex, g_MarketTowerBasePrice.railgun)
        local money = exPlayerGetCurrentMoney(self.PlayerName)
        if money < price then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.funds.insufficient"), 10);
            return;
        end
        local id = BtnChoiceDialogEventFunc_CreateCelestialRailgun(self.PlayerIndex)
        if not ignoresLimit then
            g_BuyTowerId["CelestialEnergyRailgunBase"][sideName] = id;
        end
        ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, -price);
        BtnChoiceDialogEventFunc_BroadcastMarketTowerBought(self.PlayerIndex,
            "market.tower_name.tianmen_bow")
    end
    dialogData.BuyAlliedAegisLargeDefenseBase = function(self)
        local sideName = "evil";
        local playerOwn = "PlyrCivilian";
        local behindDirection = -1;
        local towerPos = {X = 2900, Y = 3102.5, Z = 210};
        if g_IsAngelSeat(self.PlayerIndex) then
            sideName = "angel";
            playerOwn = "PlyrCreeps";
            behindDirection = 1;
            towerPos = {X = 4150, Y = 3102.5, Z = 210};
        end
        local frontTower = BtnChoiceDialogEventFunc_GetFrontDefenseTower(self.PlayerIndex)
        if ObjectIsAlive(frontTower) then
            local towerX, towerY, towerZ = ObjectGetPosition(frontTower);
            towerPos = {X = towerX + behindDirection * 126.75, Y = towerY, Z = towerZ};
        end
        local ignoresLimit = BtnChoiceDialogEventFunc_HasTowerDefenseExpert(self.PlayerIndex)
        -- 同阵营三名玩家取的是同一组前排塔（T71~T74 / T81~T84），走廊是共享的，所以槽位表按 sideName 存。
        local slots = g_BuyTowerId["AlliedAegisLargeDefenseBase"][sideName];
        -- 常规配额只有内圈这两个槽，向外扩出去的槽位属于塔防专家专用，否则队友用专家扩出的外圈空位
        -- 会让没有专家的玩家也突破 2 座上限制。
        local scanLimit = getn(slots);
        if not ignoresLimit then
            scanLimit = 2;
        end
        local slotIndex = BtnChoiceDialogEventFunc_AllocateAegisSlot(slots, scanLimit)
        if slotIndex == nil then
            if not ignoresLimit then
                exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.tower.already_exists"), 10);
                return;
            end
            -- 所有槽位都被占用时才向外扩一环（塔防专家无视数量限制）。
            slotIndex = getn(slots) + 1;
            slots[slotIndex] = 0;
        end
        local price = BtnChoiceDialogEventFunc_GetTowerPrice(self.PlayerIndex, g_MarketTowerBasePrice.aegis)
        local money = exPlayerGetCurrentMoney(self.PlayerName)
        if money < price then
            exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("market.funds.insufficient"), 10);
            return;
        end
        -- 先取当前最前排存活塔的后方作为走廊中心，再按槽位索引对称填充左右两侧。
        local pos = {
            X = towerPos.X,
            Y = towerPos.Y + BtnChoiceDialogEventFunc_GetAegisLateralOffset(slotIndex),
            Z = towerPos.Z
        };
        local id = exCreateObject({
            ObjectType = FastHash("AlliedAegisLargeDefenseBase"),
            TeamName = playerOwn.."/team"..playerOwn,
            Position = {X = pos.X, Y = pos.Y, Z = pos.Z},
            Angle = 0,
            Health = 9000
        });
        slots[slotIndex] = id;
        BtnChoiceDialogEventFunc_FinishMarketTower(id)
        ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, -price);
        BtnChoiceDialogEventFunc_BroadcastMarketTowerBought(self.PlayerIndex,
            "market.tower_name.aegis")
    end

    dialogData:RefreshData()
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end

-- 本侧可转账对象：按座位表顺序、去掉自己，且只保留「真正有玩家」的座位（空位不出现）。
-- 满 8 人时 3 个；人少了自动变少（1v1 时为 0 个，市场里就没有转账项）。
function g_TfIdx(playerIndex)
    local occupied = BtnChoiceDialogEventFunc_GetSideOccupiedPlayerIndices(1)
    if g_IsAngelSeat(playerIndex) then
        occupied = BtnChoiceDialogEventFunc_GetSideOccupiedPlayerIndices(5)
    end
    local list = {}
    for k = 1, getn(occupied) do
        if occupied[k] ~= playerIndex
            and (g_PlayerSpectator == nil
                or g_PlayerSpectator[occupied[k]] ~= true) then
            tinsert(list, occupied[k])
        end
    end
    return list
end


function BtnChoiceDialogEventFunc_ShowGameModeDialog(playerName)
    local dialogData = {
        DialogId = GAMEMODE_DIALOG_ID,
        PlayerName = playerName,
        Title = Localization.get("game_mode.dialog.title"),
        Choices = {},
    }
    dialogData.RefreshData = function(self)
        self.Choices = {}
        local hasSelected = false
        for i = 1, getn(g_GameModeOptions) do
            local option = g_GameModeOptions[i]
            if i == 4 then
                -- 抽卡模式选择：显示当前状态
                local drawModeName = Localization.get("draw_mode.disabled")
                if g_DrawMode == 1 then
                    drawModeName = Localization.get("draw_mode.original")
                elseif g_DrawMode == 2 then
                    drawModeName = Localization.get("draw_mode.tech")
                elseif g_DrawMode == 3 then
                    drawModeName = Localization.get("draw_mode.random")
                end
                tinsert(self.Choices, Localization.get("draw_mode.open", drawModeName))
            elseif i == 5 then
                -- 海克斯符文设置：显示当前状态
                local hextechName = Localization.get("hextech.option.0")
                if g_HextechCount ~= nil then
                    if g_HextechCount >= 1 and g_HextechCount <= 4 then
                        hextechName = Localization.get("hextech.option." .. tostring(g_HextechCount))
                    end
                end
                tinsert(self.Choices, Localization.get("hextech.entry", hextechName))
            elseif i == 6 then
                -- 更多选项：首页条目只显示缩小模式状态。禁用摘要不放这里：
                local moreOptionsName = ""
                if g_EnableShrinkMode == 1 then
                    moreOptionsName = moreOptionsName .. Localization.get("game_mode.shrink_suffix")
                end
                tinsert(self.Choices, Localization.get("more_options.entry") .. moreOptionsName)
            elseif option.IsSelected then
                tinsert(self.Choices, option.Name .. Localization.get("game_mode.selected_suffix"))
                hasSelected = true
            else
                tinsert(self.Choices, option.Name)
            end
        end
        if hasSelected then
            tinsert(self.Choices, Localization.get("game_mode.confirm"))
        end
        self._initialized = true
    end
    dialogData.OnChoice = function(self, buttonIndex)
        local normalGameOption = g_GameModeOptions[1]
        local deathGameOption = g_GameModeOptions[2]
        local purchaseTechMode = g_GameModeOptions[3]
        -- 是否选择了确认按钮
        if buttonIndex == getn(g_GameModeOptions) + 1 then
            -- 假如选择了确认按钮，设置游戏模式
            g_EnableDeathModeEffect = self:BooleanToNumber(deathGameOption.IsSelected)
            g_LuckyCrateMode = 0
            if g_DrawMode ~= nil and g_DrawMode ~= 0 then
                g_LuckyCrateMode = 1
            end
            BtnChoiceDialogEventFunc_ApplyHostHextechSetting()
            if g_DisableSeaArmy == 1 then
                -- 火炮机车同款开局限制：禁海军时磁暴快艇（陆地形态）到第 3 回合才允许生产。
                g_NoNavyTeslaBoatUnlocked = 0
                for i = 1, 8 do
                    ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. i, "SovietAntiNavyShipTech1", 0)
                end
            end
            if purchaseTechMode.IsSelected then
                g_GameMode = 4
            elseif g_EnableDeathModeEffect == 1 then
                g_GameMode = 2
            else
                g_GameMode = 1 -- 默认标准模式
            end
            BtnChoiceDialogEventFunc_ShowHostChoosePlayerSkillModeDialog(self.PlayerName)
            return
        end
        -- 抽卡模式选择入口（选项 4）
        if buttonIndex == 4 then
            BtnChoiceDialogEventFunc_ShowDrawModeDialog(self.PlayerName)
            return
        end
        -- 海克斯符文设置入口（选项 5）
        if buttonIndex == 5 then
            BtnChoiceDialogEventFunc_ShowHextechModeDialog(self.PlayerName)
            return
        end
        -- 更多选项入口（选项 6：缩小/禁止海军）
        if buttonIndex == 6 then
            BtnChoiceDialogEventFunc_ShowMoreOptionsDialog(self.PlayerName)
            return
        end
        local option = g_GameModeOptions[buttonIndex]
        if not option then
            exMessageAppendToMessageArea(Localization.get("game_mode.error.invalid_button", self.PlayerName, buttonIndex))
            return
        end
        if not option.IsSelected then
            option.IsSelected = true
            exMessageAppendToMessageArea(Localization.get("game_mode.host.selected", option.Name))
        elseif option ~= normalGameOption then
            option.IsSelected = nil
            exMessageAppendToMessageArea(Localization.get("game_mode.host.canceled", option.Name))
        end
        if option == normalGameOption then
            -- 标准、死亡、升本是互斥的基础模式。
            deathGameOption.IsSelected = nil
            purchaseTechMode.IsSelected = nil
        elseif option == deathGameOption then
            normalGameOption.IsSelected = nil
            purchaseTechMode.IsSelected = nil
        elseif option == purchaseTechMode then
            normalGameOption.IsSelected = nil
            deathGameOption.IsSelected = nil
        end
        -- 重新刷新数据并显示对话框
        self:RefreshData()
        ButtonChoiceDialogManager:ShowDialog(self)
    end
    dialogData.BooleanToNumber = function(self, value)
        if value then
            return 1
        else
            return 0
        end
    end
    dialogData:RefreshData()
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end

-- 更多选项对话框（缩小模式 / 禁用模式）
function BtnChoiceDialogEventFunc_ShowMoreOptionsDialog(playerName)
    local dialogData = {
        DialogId = MORE_OPTIONS_DIALOG_ID,
        PlayerName = playerName,
        Title = Localization.get("more_options.dialog.title"),
        Choices = {},
    }
    dialogData.RefreshData = function(self)
        self.Choices = {
            Localization.get("more_options.shrink") .. (g_EnableShrinkMode == 1 and Localization.get("game_mode.selected_suffix") or ""),
            Localization.get("more_options.ban_mode") .. BanModeGetSummarySuffix(),
            Localization.get("more_options.unit_cap") .. UnitCapModeGetSummarySuffix(),
            Localization.get("more_options.back"),
        }
    end
    dialogData.OnChoice = function(self, buttonIndex)
        if buttonIndex == 1 then
            if g_EnableShrinkMode == 1 then
                g_EnableShrinkMode = 0
                exMessageAppendToMessageArea(Localization.get("game_mode.host.canceled", Localization.get("more_options.shrink")))
            else
                g_EnableShrinkMode = 1
                exMessageAppendToMessageArea(Localization.get("game_mode.host.selected", Localization.get("more_options.shrink")))
            end
            self:RefreshData()
            ButtonChoiceDialogManager:ShowDialog(self)
            return
        elseif buttonIndex == 2 then
            BtnChoiceDialogEventFunc_ShowBanModeDialog(self.PlayerName)
            return
        elseif buttonIndex == 3 then
            BtnChoiceDialogEventFunc_ShowUnitCapModeDialog(self.PlayerName)
            return
        elseif buttonIndex == 4 then
            BtnChoiceDialogEventFunc_ShowGameModeDialog(self.PlayerName)
            return
        end
        exMessageAppendToMessageArea(Localization.get("game_mode.error.invalid_button", self.PlayerName, buttonIndex))
    end
    dialogData:RefreshData()
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end

function BtnChoiceDialogEventFunc_ShowDrawModeDialog(playerName)
    local dialogData = {
        DialogId = DRAW_MODE_DIALOG_ID,
        PlayerName = playerName,
        Title = Localization.get("draw_mode.dialog.title"),
        Choices = {},
    }
    dialogData.RefreshData = function(self)
        self.Choices = {
            Localization.get("draw_mode.disabled"),
            Localization.get("draw_mode.original"),
            Localization.get("draw_mode.tech"),
            Localization.get("draw_mode.random"),
            Localization.get("draw_mode.back"),
        }
        if g_DrawMode >= 0 and g_DrawMode <= 3 then
            self.Choices[g_DrawMode + 1] = self.Choices[g_DrawMode + 1]
                .. Localization.get("game_mode.selected_suffix")
        end
    end
    dialogData.OnChoice = function(self, buttonIndex)
        if buttonIndex >= 1 and buttonIndex <= 4 then
            g_DrawMode = buttonIndex - 1
            g_LuckyCrateMode = 0
            if g_DrawMode ~= 0 then
                g_LuckyCrateMode = 1
            end
            -- 抽卡模式与海克斯符文是两个独立选项：这里只改抽卡，绝不联动 g_HextechCount。
            local selectedDrawModeName = Localization.get("draw_mode.disabled")
            if g_DrawMode == 1 then
                selectedDrawModeName = Localization.get("draw_mode.original")
            elseif g_DrawMode == 2 then
                selectedDrawModeName = Localization.get("draw_mode.tech")
            elseif g_DrawMode == 3 then
                selectedDrawModeName = Localization.get("draw_mode.random")
            end
            exMessageAppendToMessageArea(
                Localization.get("game_mode.host.selected", selectedDrawModeName))
            self:RefreshData()
            ButtonChoiceDialogManager:ShowDialog(self)
            return
        elseif buttonIndex == 5 then
            BtnChoiceDialogEventFunc_ShowGameModeDialog(self.PlayerName)
            return
        end
        exMessageAppendToMessageArea(Localization.get("game_mode.error.invalid_button", self.PlayerName, buttonIndex))
    end
    dialogData:RefreshData()
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end

function BtnChoiceDialogEventFunc_ShowHextechModeDialog(playerName)
    local dialogData = {
        DialogId = HEXTECH_MODE_DIALOG_ID,
        PlayerName = playerName,
        Title = Localization.get("hextech.dialog.title"),
        Choices = {},
    }
    dialogData.RefreshData = function(self)
        self.Choices = {
            Localization.get("hextech.option.0"),
            Localization.get("hextech.option.1"),
            Localization.get("hextech.option.2"),
            Localization.get("hextech.option.3"),
            Localization.get("hextech.option.4"),
            HextechRerollModeLabel(),
            Localization.get("hextech.back"),
        }
        if g_HextechCount >= 0 and g_HextechCount <= 4 then
            self.Choices[g_HextechCount + 1] = self.Choices[g_HextechCount + 1]
                .. Localization.get("game_mode.selected_suffix")
        end
    end
    dialogData.OnChoice = function(self, buttonIndex)
        if buttonIndex >= 1 and buttonIndex <= 5 then
            g_HextechCount = buttonIndex - 1
            g_HextechCountManuallySet = true
            local selectedHextechName = Localization.get("hextech.option." .. g_HextechCount)
            exMessageAppendToMessageArea(
                Localization.get("game_mode.host.selected", selectedHextechName))
            self:RefreshData()
            ButtonChoiceDialogManager:ShowDialog(self)
            return
        elseif buttonIndex == 6 then
            HextechRerollModeApply(self)
            return
        elseif buttonIndex == 7 then
            BtnChoiceDialogEventFunc_ShowGameModeDialog(self.PlayerName)
            return
        end
        exMessageAppendToMessageArea(Localization.get("game_mode.error.invalid_button", self.PlayerName, buttonIndex))
    end
    dialogData:RefreshData()
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end

function BtnChoiceDialogEventFunc_ShowHostChoosePlayerSkillModeDialog(playerName)
    local dialogData = {
        DialogId = SKILL_DIALOG_ID_OFFSET + 0, -- 0 是特殊的、房主预选技能组的对话框
        PlayerName = playerName,
        Title = Localization.get("skill_mode.dialog.title"),
        Choices = {},
    }
    dialogData.RefreshData = function(self)
        self.Choices = {}
        local preselectedSkillCount = getn(g_PreselectedSkillIndices)
        if preselectedSkillCount == 0 then
            tinsert(self.Choices, Localization.get("skill_mode.choose_yourself"))
        end
        tinsert(self.Choices, Localization.get("skill_mode.host_symmetric"))
        -- 假如房主还未选择技能，额外提供随机技能选项
        if preselectedSkillCount == 0 then
            -- 关于为什么是可重复的，
            -- 看下面 RandomSymmetricSkill 与 RandomAsymmetricSkill 里面的注释
            tinsert(self.Choices, Localization.get("skill_mode.random_symmetric"))
            tinsert(self.Choices, Localization.get("skill_mode.random_asymmetric"))
            tinsert(self.Choices, Localization.get("skill_mode.disabled"))
        end
    end
    dialogData.OnChoice = function(self, buttonIndex)
        if buttonIndex == 1 then
            if getn(g_PreselectedSkillIndices) == 0 then
                -- 让玩家自行选择技能组
                -- 可以开始游戏了
                g_PreselectedSkillIndices = {}
                BtnChoiceDialogEventFunc_InvokeStartGame()
                return
            end
            return
        end
        if buttonIndex == 2 then
            g_PreselectedSkillIndices = {}
            BtnChoiceDialogEventFunc_ShowHostChooseSkillForAllDialog(self.PlayerName)
            return
        elseif buttonIndex == 3 then
            self:RandomSkill(true)
            BtnChoiceDialogEventFunc_InvokeStartGame()
            return
        elseif buttonIndex == 4 then
            self:RandomSkill(false)
            BtnChoiceDialogEventFunc_InvokeStartGame()
            return
        elseif buttonIndex == 5 then
            -- 本场游戏禁用技能组：不预选任何技能组，标记后由按钮/播报读取
            g_PreselectedSkillIndices = {}
            g_PreselectedSkillIndices.IsDisabled = true
            BtnChoiceDialogEventFunc_InvokeStartGame()
            return
        end

    end
    -- 本方占位玩家（真人或电脑）全都抽到「复制技能」时随机改掉其中一个。下标按压缩编号取（见
    -- BtnChoiceDialogEventFunc_GetSkillIndexForPlayer）；poolOffset 供对称模式把天使侧折回共用池子。
    dialogData.EnsureSideHasNonCopySkill = function(self, sideStartIndex, copySkillIndex, poolOffset)
        local playerIndices = BtnChoiceDialogEventFunc_GetSideOccupiedPlayerIndices(sideStartIndex)
        if getn(playerIndices) < 1 then
            return
        end
        local skillIndices = {}
        local allCopy = 1
        for i = 1, getn(playerIndices), 1 do
            local skillIndex = sideStartIndex - 1 + i - poolOffset
            tinsert(skillIndices, skillIndex)
            if g_PreselectedSkillIndices[skillIndex] ~= copySkillIndex then
                allCopy = nil
            end
        end
        if allCopy then
            local targetIndex = skillIndices[self:RandomInteger(1, getn(skillIndices))]
            g_PreselectedSkillIndices[targetIndex] = self:RandomInteger(1, copySkillIndex - 1)
        end
    end

    -- （见 analysis/地图注释说明文档.md §5.3）。
    dialogData.AppendRandomSkillSide = function(self, baseIndex, sideCount, skillNamesCount)
        for i = 1, 4, 1 do
            if i <= sideCount then
                tinsert(g_PreselectedSkillIndices, self:RandomInteger(1, skillNamesCount))
            else
                tinsert(g_PreselectedSkillIndices,
                    g_PreselectedSkillIndices[baseIndex + i - sideCount])
            end
        end
    end

    dialogData.RandomSkill = function(self, isSymmetric)
        -- 复制组固定在技能选择的最后一行，随机要避开它（1..copySkillIndex-1 才是可选组）。
        local copySkillIndex = 6
        g_PreselectedSkillIndices = {}
        g_PreselectedSkillIndices.IsRandom = true
        local skillNamesCount = getn(g_SkillNames)
        -- 只按场上实际占用的槽位抽：满 8 位 = 4 项、2v2 = 2 项、1v1 = 1 项（空位不再占一项）。
        -- 电脑占的槽位也算一项（电脑同样吃技能组）；两边取人数多的那侧，对称模式两边共用同一序号池。
        local sideCount = BtnChoiceDialogEventFunc_GetPreselectSlotCount()
        self:AppendRandomSkillSide(0, sideCount, skillNamesCount)
        if isSymmetric then
            g_PreselectedSkillIndices.IsSymmetric = true
            -- 两边共用 1..sideCount 这个池子：先在池子里修正，再整体复制到 5..8 保持对称。
            self:EnsureSideHasNonCopySkill(1, copySkillIndex, 0)
            self:EnsureSideHasNonCopySkill(5, copySkillIndex, 4)
            for i = 1, 4, 1 do
                tinsert(g_PreselectedSkillIndices, g_PreselectedSkillIndices[i])
            end
        else
            g_PreselectedSkillIndices.IsSymmetric = false
            -- 不对称：天使侧独立再抽一整边（可以抽到和魔鬼侧相同的组，这是本模式的定义）。
            self:AppendRandomSkillSide(4, sideCount, skillNamesCount)
            self:EnsureSideHasNonCopySkill(1, copySkillIndex, 0)
            self:EnsureSideHasNonCopySkill(5, copySkillIndex, 0)
        end
    end
    dialogData.RandomInteger = function(self, min, max)
        -- 每次调用之前先“洗”一下随机数
        for i = 1, mod(GetFrame(), 7) do
            GetRandomNumber()
        end

        local range = max - min + 1
        local value = GetRandomNumber() * range + min
        value = floor(value)
        if value < min then
            value = min
        elseif value > max then
            value = max
        end
        return value
    end
    dialogData:RefreshData()
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end


function BtnChoiceDialogEventFunc_ShowHostChooseSkillForAllDialog(playerName)
    local dialogData = {
        DialogId = SKILL_DIALOG_ID_OFFSET2 + 0, -- 0 是特殊的、房主预选技能组的对话框
        PlayerName = playerName,
        Title = Localization.get("skill_mode.all.title"),
        Choices = {},
    }
    dialogData.RefreshData = function(self)
        self.Choices = {}
        -- 需要定义几项按实到人数算（1v1 = 1 项、2v2 = 2 项、满 6 人 = 3 项）。
        local requiredCount = BtnChoiceDialogEventFunc_GetPreselectSlotCount()
        local preselectedSkillCount = getn(g_PreselectedSkillIndices)
        if preselectedSkillCount > 0 then
            tinsert(self.Choices, Localization.get("skill_mode.cancel"))
            if preselectedSkillCount < requiredCount then
                -- 假如预选技能组还不够，继续选择
                self.Title = Localization.get("skill_mode.continue", requiredCount - preselectedSkillCount)
            end
        else
            self.Title = Localization.get("skill_mode.all.title")
        end
        for i = 1, getn(g_SkillNames) do
            local name = g_SkillNames[i]
            for j = 1, getn(g_PreselectedSkillIndices) do
                if g_PreselectedSkillIndices[j] == i then
                    name = name .. Localization.get("skill_mode.selected_suffix")
                    break
                end
            end
            tinsert(self.Choices, name)
        end
    end
    dialogData.OnChoice = function(self, buttonIndex)
        if buttonIndex == 1 and getn(g_PreselectedSkillIndices) > 0 then
            -- 假如房主点击的是“取消”，清空预选技能组
            g_PreselectedSkillIndices = {}
            -- 重新显示对话框
            self:RefreshData()
            ButtonChoiceDialogManager:ShowDialog(self)
            return
        end

        -- 假如房主选择了某个技能组
        -- 因为第一个按钮是“让玩家自行选择”，所以技能索引从 2 开始，要减去 1
        local skillIndex = buttonIndex - 1
        local preselectedSkillCount = getn(g_PreselectedSkillIndices)
        -- 但如果此时还一个技能都没选，没有第一个 取消选择 这个按钮
        if preselectedSkillCount == 0 then
            skillIndex = buttonIndex
        end
        if skillIndex < 1 or skillIndex > getn(g_SkillNames) then
            exMessageAppendToMessageArea(Localization.get("skill_mode.invalid_button", self.PlayerName, buttonIndex))
            return
        end
        local alreadySelected = false
        for i = 1, getn(g_PreselectedSkillIndices) do
            if g_PreselectedSkillIndices[i] == skillIndex then
                alreadySelected = true
                break
            end
        end
        if not alreadySelected then
            tinsert(g_PreselectedSkillIndices, skillIndex)
        end

        if getn(g_PreselectedSkillIndices) >= BtnChoiceDialogEventFunc_GetPreselectSlotCount() then
            -- 已按实到人数选够技能组，可以开始游戏了。
            -- 8 人局每侧 4 项：先补满 1..4，再整体复制到 5..8。
            for i = getn(g_PreselectedSkillIndices) + 1, 4, 1 do
                tinsert(g_PreselectedSkillIndices, g_PreselectedSkillIndices[1])
            end
            for i = 1, 4, 1 do
                tinsert(g_PreselectedSkillIndices, g_PreselectedSkillIndices[i])
            end
            -- 开始游戏
            BtnChoiceDialogEventFunc_InvokeStartGame()
            return
        end

        -- 继续选择下一个技能组
        self:RefreshData()
        ButtonChoiceDialogManager:ShowDialog(self)
    end
    dialogData:RefreshData()
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end

-- 回合时长：已还原成旧版「全模式统一 60 秒」（见 analysis/地图注释说明文档.md）。

function BtnChoiceDialogEventFunc_InvokeStartGame()
    -- 这里可以添加一些额外的逻辑，比如检查玩家是否准备好等
    local gameModeText = ''
    local skillText = ''
    -- 基础模式
    if g_GameMode == 1 then
        gameModeText = Localization.get("game_mode.standard")
    elseif g_GameMode == 2 then
        gameModeText = Localization.get("game_mode.death")
    elseif g_GameMode == 4 then
        gameModeText = Localization.get("game_mode.level_up")
    end
    -- 括号内并列功能：海克斯符文排最前，缩小/禁海随后（参考缩小模式/禁海的开局播报）
    local featureText = ''
    if g_EnableHextechRune == 1 then
        featureText = Localization.get("game_mode.hextech_name")
    end
    if g_EnableShrinkMode == 1 then
        if featureText ~= '' then
            featureText = featureText .. Localization.get("game_mode.feature_separator")
        end
        featureText = featureText .. Localization.get("game_mode.shrink_name")
    end
    if g_BanModeOrder ~= nil and BanModeNameOf ~= nil then
        for banIndex = 1, getn(g_BanModeOrder), 1 do
            if featureText ~= '' then
                featureText = featureText .. Localization.get("game_mode.feature_separator")
            end
            featureText = featureText .. BanModeNameOf(g_BanModeOrder[banIndex])
        end
    end
    if featureText ~= '' then
        gameModeText = gameModeText .. Localization.get("game_mode.feature_bracket", featureText)
    end
    -- 抽卡播报（括号外）：模式名本身已经很长，再拼上抽卡后缀会被消息区挤掉，
    local drawModeText = ''
    if g_DrawMode == 1 then
        drawModeText = Localization.get("game_mode.lucky_crate_suffix")
    elseif g_DrawMode == 2 then
        drawModeText = Localization.get("game_mode.tech_draw_suffix")
    elseif g_DrawMode == 3 then
        drawModeText = Localization.get("game_mode.random_draw_suffix")
    end
    local preselectedSkillCount = getn(g_PreselectedSkillIndices)
    -- 池子最终会补满两侧（每侧 4 项），正常开局是 8 项；6 人时代的 6 项不再匹配。
    if g_PreselectedSkillIndices.IsDisabled then
        skillText = Localization.get("game.start.skill_disabled")
    elseif preselectedSkillCount == 8 then
        if g_PreselectedSkillIndices.IsRandom then
            if g_PreselectedSkillIndices.IsSymmetric then
                skillText = Localization.get("game.start.skill_random_symmetric")
            else
                skillText = Localization.get("game.start.skill_random_asymmetric")
            end
            -- 调试版本：显示随机选择的技能组
            -- 正式发布的版本里，注释掉下面的代码，给玩家一个“惊喜”
            -- for i = 1, preselectedSkillCount do
            --     skillText = skillText .. g_SkillNames[g_PreselectedSkillIndices[i]]
            --     if i < preselectedSkillCount then
            --         skillText = skillText .. ','
            --     end
            -- end
        else
            -- 播报只报实际生效的那几组（1v1 就 1 组、2v2 就 2 组）。
            local preselectCount = BtnChoiceDialogEventFunc_GetPreselectSlotCount()
            skillText = Localization.get("game.start.skill_prefix")
            for i = 1, preselectCount do
                skillText = skillText .. g_SkillNames[g_PreselectedSkillIndices[i]]
                if i < preselectCount then
                    skillText = skillText .. ','
                end
            end
        end
    elseif preselectedSkillCount == 0 then
        skillText = Localization.get("game.start.skill_free_choice")
    else
        exMessageAppendToMessageArea(Localization.get("skill_mode.error.preselected_count", preselectedSkillCount))
        return
    end
    local beginLines = { Localization.get("game.start.begin", gameModeText) }
    if drawModeText ~= '' then
        tinsert(beginLines, drawModeText)
    end
    tinsert(beginLines, skillText)
    for i = 1, getn(beginLines), 1 do
        exMessageAppendToMessageArea(beginLines[i])
    end
    local economicMultiplier = exModeGetCheatMultiplier()
    tinsert(beginLines, Localization.get("game.start.economic_multiplier",
        economicMultiplier, GetBaseRecycleRate(economicMultiplier) * 100))
    local boardText = beginLines[1]
    for i = 2, getn(beginLines), 1 do
        boardText = boardText .. "\n" .. beginLines[i]
    end
    exAddTextToPublicBoard(boardText, 15)
    exEnableWBScript("readyForStartCam")
end

function BtnChoiceDialogEventFunc_ShowPlayerChooseSkillDialog(playerName)
    local playerIndex = g_PlayerNameToIndex[playerName]
    if type(playerIndex) ~= 'number' or playerIndex < 1 or playerIndex > 8 then
        exMessageAppendToMessageArea(Localization.get("skill_mode.player_choose.invalid_player_name"))
        return
    end
    local dialogData = {
        DialogId = SKILL_DIALOG_ID_OFFSET + g_PlayerNameToIndex[playerName],
        PlayerName = playerName,
        Title = Localization.get("skill_mode.player_choose.title"),
        Choices = {},
    }
    dialogData.OnChoice = function(self, buttonIndex)
        if buttonIndex == getn(g_SkillNames) + 1 then
            -- 假如玩家选择了退出，则不做任何操作
            return
        end
        CenterTopBtnFunc_CreatePlayerSkillButtons(g_PlayerNameToIndex[self.PlayerName], buttonIndex)
    end
    for i = 1, getn(g_SkillNames) do
        tinsert(dialogData.Choices, g_SkillNames[i])
    end
    tinsert(dialogData.Choices, Localization.get("skill_mode.player_choose.exit"))
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end

function BtnChoiceDialogEventFunc_ShowPurchaseTechDialog(playerName)
    local playerIndex = g_PlayerNameToIndex[playerName]
    if type(playerIndex) ~= 'number' or playerIndex < 1 or playerIndex > 8 then
        exMessageAppendToMessageArea(Localization.get("skill_mode.player_choose.invalid_tech_player_name"))
        return
    end
    local techLevel = g_evilTechLevel
    if g_IsAngelSeat(playerIndex) then
        techLevel = g_angelTechLevel
    end

    local dialogData = {
        DialogId = PURCHASE_TECH_DIALOG_ID + g_PlayerNameToIndex[playerName],
        PlayerName = playerName,
        Choices = {},
    }

    dialogData.getNeededMoney = function(self, techLevel3)
        local playerIndex2 = g_PlayerNameToIndex[self.PlayerName]
        local neededMoneyOriginal = g_techLevelNeededMoney[techLevel3]
        local roundRecord = g_evilTechBuyRound;
        if g_IsAngelSeat(playerIndex2) then
            roundRecord = g_angelTechBuyRound
        end
        local round = exCounterGetByName("lvc")
        local diffRound = round - roundRecord[techLevel3]
        return neededMoneyOriginal - min(g_maxTechLevelDecreaseMoney[techLevel3], diffRound * g_maxTechLevelDecreaseRate[techLevel3])
    end

    local neededMoney = dialogData:getNeededMoney(techLevel)
    dialogData.Title = Localization.get("skill_mode.purchase.tech.title", neededMoney)

    dialogData.OnChoice = function(self, buttonIndex)
        if buttonIndex == 1 then

            local previous = SetWorldBuilderThisPlayer(1)

            local playerIndex2 = g_PlayerNameToIndex[self.PlayerName]
            local techLevel2 = g_evilTechLevel
            if g_IsAngelSeat(playerIndex2) then
                techLevel2 = g_angelTechLevel
            end

            local neededMoney2 = self:getNeededMoney(techLevel2)

            local money = exPlayerGetCurrentMoney(self.PlayerName)
            if money >= neededMoney2 then
                ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, -neededMoney2)

                self:onPurchaseSuccess(playerIndex2)

            else
                exAddTextToPublicBoardForPlayer(self.PlayerName, Localization.get("skill_mode.purchase.tech.failed"), 10)
            end

            SetWorldBuilderThisPlayer(previous)
        end
    end

    dialogData.onPurchaseSuccess = function(self, pIndex)
        if g_IsAngelSeat(pIndex) then
            g_angelTechLevel = g_angelTechLevel + 1
            if g_angelTechLevel < 4 then
                for _k = 1, 4 do local i = g_Seat8[_k]
                    exAddTextToPublicBoardForPlayer("Player_" .. i, Localization.get("skill_mode.purchase.tech.success"), 20)
                    exCreateCustomButtonForPlayer("Player_" .. i, {
                        Index = 7,
                        TextureName = "AUA_Bribe",
                        Desc = Localization.get("skill_mode.purchase.tech.description", g_angelTechLevel),
                        X = 250,
                        Y = 20,
                        GroupIndex = 1,
                        AlignX = "right",
                        AlignY = "top",
                    })
                end

            else
                for _k = 1, 4 do local i = g_Seat8[_k]
                    exCustomBtnSetVisibilityForPlayer("Player_" .. i, 7, 0)
                end
            end

            -- TODO 自定义文本更新   解锁科技，解锁电厂数量

            -- 8 人：按天使座位表 g_Seat8（4/5/7/6）解锁；原先写死 4/5/6，第 4 席（Player_7）拿不到 T1~T3。
            if g_angelTechLevel == 2 then
                for _k = 1, 4 do local i = g_Seat8[_k]
                    exEnableWBScript('Player_' .. i .. '/UNLOCK1__' .. i)
                end
                LIMITPOWERC = 6
                g_angelTechBuyRound[2] = exCounterGetByName("lvc")
            elseif g_angelTechLevel == 3 then
                for _k = 1, 4 do local i = g_Seat8[_k]
                    exEnableWBScript('Player_' .. i .. '/UNLOCK2__' .. i)
                end
                LIMITPOWERC = 8
                g_angelTechBuyRound[3] = exCounterGetByName("lvc")
            elseif g_angelTechLevel == 4 then
                for _k = 1, 4 do local i = g_Seat8[_k]
                    exEnableWBScript('Player_' .. i .. '/UNLOCK3__' .. i)
                end
                LIMITPOWERC = 10
            end

            ExecuteAction("PLAY_SOUND_EFFECT", "MAP_Rescue");

            for _k = 1, 4 do local i = g_Seat8[_k]
                exCustomTextUpdateTextForPlayer("Player_" .. i, 1, Localization.get("purchase_tech.level", g_angelTechLevel))
            end


        else
            g_evilTechLevel = g_evilTechLevel + 1
            if g_evilTechLevel < 4 then
                for _k = 1, 4 do local i = g_Seat7[_k]  -- 恶魔侧
                    exAddTextToPublicBoardForPlayer("Player_" .. i, Localization.get("skill_mode.purchase.tech.success"), 20)
                    exCreateCustomButtonForPlayer("Player_" .. i, {
                        Index = 7,
                        TextureName = "AUA_Bribe",
                        Desc = Localization.get("skill_mode.purchase.tech.description", g_evilTechLevel),
                        X = 250,
                        Y = 20,
                        GroupIndex = 1,
                        AlignX = "right",
                        AlignY = "top",
                    })
                end

            else
                for _k = 1, 4 do local i = g_Seat7[_k]  -- 恶魔侧
                    exCustomBtnSetVisibilityForPlayer("Player_" .. i, 7, 0)
                end
            end

            LIMITPOWERC = LIMITPOWERC  + 2
            -- 8 人：按恶魔座位表 g_Seat7（1/2/8/3）解锁；原先写死 1/2/3，第 4 席（Player_8）拿不到 T1~T3。
            if g_evilTechLevel == 2 then
                for _k = 1, 4 do local i = g_Seat7[_k]
                    exEnableWBScript('Player_' .. i .. '/UNLOCK1__' .. i)
                end
                LIMITPOWERC = 6
                g_evilTechBuyRound[2] = exCounterGetByName("lvc")
            elseif g_evilTechLevel == 3 then
                for _k = 1, 4 do local i = g_Seat7[_k]
                    exEnableWBScript('Player_' .. i .. '/UNLOCK2__' .. i)
                end
                LIMITPOWERC = 8
                g_evilTechBuyRound[3] = exCounterGetByName("lvc")
            elseif g_evilTechLevel == 4 then
                for _k = 1, 4 do local i = g_Seat7[_k]
                    exEnableWBScript('Player_' .. i .. '/UNLOCK3__' .. i)
                end
                LIMITPOWERC = 10
            end

            ExecuteAction("PLAY_SOUND_EFFECT", "MAP_Rescue");

            for _k = 1, 4 do local i = g_Seat7[_k]  -- 恶魔侧
                exCustomTextUpdateTextForPlayer("Player_" .. i, 1, Localization.get("purchase_tech.level", g_evilTechLevel))
            end

        end
        if PureDrawReapplyPlayerQuota ~= nil then
            local firstPlayer = 1
            if g_IsAngelSeat(pIndex) then
                firstPlayer = 4
            end
            for i = firstPlayer, firstPlayer + 2, 1 do
                PureDrawReapplyPlayerQuota(i)
            end
        end
    end

    tinsert(dialogData.Choices, Localization.get("skill_mode.purchase.tech.choice.buy"))
    tinsert(dialogData.Choices, Localization.get("skill_mode.purchase.tech.choice.no_buy"))
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end

function BtnChoiceDialogEventFunc_RecycleUnitDialog(playerName)
    local playerIndex = g_PlayerNameToIndex[playerName]
    if type(playerIndex) ~= 'number' or playerIndex < 1 or playerIndex > 8 then
        exMessageAppendToMessageArea(Localization.get("skill_mode.player_choose.invalid_tech_player_name"))
        return
    end

    local dialogData = {
        DialogId = RECYCLE_UNIT_DIALOG_ID + g_PlayerNameToIndex[playerName],
        PlayerName = playerName,
        Choices = {},
    }

    local clickedUnitInfo = g_CurrentClickRecycleUnit[playerIndex]
    if clickedUnitInfo == nil then
        return
    end
    dialogData.Title = Localization.get("recycle.dialog.title", clickedUnitInfo.Name)

    dialogData.OnChoice = function(self, buttonIndex)
        if buttonIndex <= 4 then

            local previous = SetWorldBuilderThisPlayer(1)

            local playerIndex2 = g_PlayerNameToIndex[self.PlayerName]

            local recycleUnitInfo = g_CurrentClickRecycleUnit[playerIndex2]
            if recycleUnitInfo == nil then
                SetWorldBuilderThisPlayer(previous)
                return
            end
            local availableCount = GetRecycleUnitCount(playerIndex2, recycleUnitInfo)

            if availableCount > 0 then
                local count = g_RecycleUnitCount[buttonIndex];
                local leftCount = 0
                count, leftCount = RemoveRecycleUnitCount(playerIndex2, recycleUnitInfo, count)
                ExecuteAction('PLAYER_GIVE_MONEY', self.PlayerName, count * recycleUnitInfo.Money * GetRecycleRate(playerIndex2)) ;
                -- 同时也要告诉盟友（8 人：按阵营座位表遍历，不再写死三个人）
                local msg = Localization.get("recycle.message", tostring(playerIndex2), count, recycleUnitInfo.Name, tostring(leftCount));
                local mateSeats = g_SideSeatsOf(g_SeatToSide(playerIndex2))
                for matePos = 1, 4, 1 do
                    exAddTextToPublicBoardForPlayer("Player_" .. mateSeats[matePos], msg, 5);
                end
                -- 回收摇光时顺带清理超额：箱子/十连等来源顶到上限之上的那几辆自动回收（给钱 + 播报）。
                if RecycleExcessPlayerYaoguang ~= nil
                    and (recycleUnitInfo.CountType == "CelestialAdvanceAircraftTech4"
                        or recycleUnitInfo.Type == "CelestialAdvanceAircraftTech4"
                        or recycleUnitInfo.Type == "CelestialAdvanceAircraftTech4_Enhanced") then
                    RecycleExcessPlayerYaoguang(playerIndex2)
                end
            end

            SetWorldBuilderThisPlayer(previous)
        end
    end

    tinsert(dialogData.Choices, Localization.get("recycle.choice.1"))
    tinsert(dialogData.Choices, Localization.get("recycle.choice.5"))
    tinsert(dialogData.Choices, Localization.get("recycle.choice.10"))
    tinsert(dialogData.Choices, Localization.get("recycle.choice.20"))
    tinsert(dialogData.Choices, Localization.get("recycle.choice.cancel"))
    ButtonChoiceDialogManager:ShowDialog(dialogData)
end
