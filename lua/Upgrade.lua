Airpower = FastHash("PlayerTech_Allied_AirPower")
HighTechnology = FastHash("PlayerTech_Allied_HighTechnology")
CrushPuppies = FastHash('PlayerTech_Soviet_CrushPuppies')
TerrorDroneEggs = FastHash('PlayerTech_Soviet_TerrorDroneEggs')
NavalPower = FastHash('PlayerTech_Japan_NavalPower')
EnhancedKamikaze = FastHash('PlayerTech_Japan_EnhancedKamikaze')
AdvancedMissilePacks = FastHash('PlayerTech_Japan_AdvancedMissilePacks')
ElectromagneticGun = FastHash('PlayerTech_Celestial_ElectromagneticGun')
ProductionBonus = FastHash('PlayerTech_ProductionBonus_Allies')
PlayerTech_Celestial_PowerSealOffId = FastHash('PlayerTech_Celestial_PowerSealOff')
PlayerTech_ProductionBonus_SovietId = FastHash('PlayerTech_ProductionBonus_Soviet')
PlayerTech_ProductionBonus_JapanId = FastHash('PlayerTech_ProductionBonus_Japan')
-- 现金奖励协议（苏联）：原生 SpecialPower_ProductionKickbacks 已在 JSON 里对 8 名玩家全部禁用
g_CashRewardProtocolOwners = g_CashRewardProtocolOwners or {}
CashRewardTech = FastHash('PlayerTech_Soviet_ProductionKickbacks')
CashRewardPurchaseTech = FastHash('Purchase_PlayerTech_Soviet_ProductionKickbacks')
-- 苏联磁力奇点协议：解锁第三个按钮「信标伊尔」（见 CenterTopBtnFunc.lua 的 CreateIlBeaconButton）。
-- 原生协议本身不动，这里只是多送一个协议技能；买协议与拿到科技都算一次获取，故两个 hash 都收。
MagneticSingularityTech = FastHash('PlayerTech_Soviet_MagneticSingularity')
MagneticSingularityPurchaseTech = FastHash('Purchase_PlayerTech_Soviet_MagneticSingularity')
-- 帝国「机械化组装」（最底层协议，PlayerTech_ProductionBonus_Japan）与「天皇协议3级」：
ProductionBonusJapanPurchase = FastHash('Purchase_PlayerTech_ProductionBonus_Japan')
JapanEmperorsRage3Tech = FastHash('PlayerTech_Japan_EmperorsRage_Rank3')
JapanEmperorsRage3PurchaseTech = FastHash('Purchase_PlayerTech_Japan_EmperorsRage_Rank3')
-- 盟军「侦查扫描」协议：，第 3 回合由 CenterTopBtnFuncExtra.lua 的 g_SatelliteSweepTick 解禁。
SatelliteSweepTech = FastHash('PlayerTech_Allied_SatelliteSweep')
SatelliteSweepPurchaseTech = FastHash('Purchase_PlayerTech_Allied_SatelliteSweep')
-- 单位 F 的协议解锁：元神互锁 / 交换单位 / 火箭协议。
-- 神州协议在协议表里以 SpecialPower 名显示，同时兼容可能由科技名触发的情况。
UnitProtocolQuantumBreakLink = FastHash('SpecialPower_CelestialQuantumBreak/Link')
UnitProtocolQuantumLink = FastHash('SpecialPower_CelestialQuantumLink')
UnitProtocolQuantumLinkTech = FastHash('PlayerTech_Celestial_QuantumLink')
UnitProtocolQuantumLinkPurchase = FastHash('Purchase_PlayerTech_Celestial_QuantumLink')
ChronoSwapTech = FastHash('PlayerTech_Allied_ChronoSwap')
ChronoSwapPurchase = FastHash('Purchase_PlayerTech_Allied_ChronoSwap')
AdvancedMissilePacksPurchase = FastHash('Purchase_PlayerTech_Japan_AdvancedMissilePacks')
PowerSealOffPurchaseTech = FastHash('Purchase_PlayerTech_Celestial_PowerSealOff')

-- 场上 AI（PlyrCivilian/PlyrCreeps）是否已拿到某种单位协议。
-- 协议按玩家获得，但 AI 阵营单位是 AI 名下，因此按 AI 阵营记一份同步标志。
g_AIUnitProtocolGet = g_AIUnitProtocolGet or { [7] = {}, [8] = {} }

function g_AIHasUnitProtocol(unit, key)
    if unit == nil or g_AIUnitProtocolGet == nil then
        return false
    end
    local owner = ObjectPlayerScriptName(unit)
    local sideIndex = nil
    if owner == "PlyrCivilian" then
        sideIndex = 7
    elseif owner == "PlyrCreeps" then
        sideIndex = 8
    end
    if sideIndex == nil or g_AIUnitProtocolGet[sideIndex] == nil then
        return false
    end
    return g_AIUnitProtocolGet[sideIndex][key] == true
end

g_AIUnitProtocolSeats = g_AIUnitProtocolSeats or {}
g_AIUnitProtocolSynced = g_AIUnitProtocolSynced or {}
g_AIUnitProtocolPowers = {
    -- 元神互锁 / 交换单位的原生主动技能在 JSON 已对全玩家禁用；只保留单位 F 解锁。
    armybreaker = {},
    futuretank = {},
    mechax = { "SpecialPowerJapanAdvancedMissilePacks" },
}
g_AIUnitProtocolDisabledPowers = {
    armybreaker = { "SpecialPower_CelestialQuantumLink" },
    futuretank = { "SpecialPowerChronoSwapSelect", "SpecialPowerChronoSwapTeleport" },
}

function g_DisableUnitProtocolActiveSkills(playerName, key)
    local powers = g_AIUnitProtocolDisabledPowers[key]
    if powers == nil then
        return
    end
    for i = 1, getn(powers), 1 do
        ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName, powers[i], "Disabled")
    end
end

-- 遭遇战电脑席位（Player_N，AI[seat] == 1）开局默认科技/协议。
-- 这些只发给电脑席位，不发给 PlyrCivilian/PlyrCreeps 场边 AI，也不播报消息区。
g_AIStartDefaultUpgrades = {
    "Upgrade_AlliedAirPower",
    "Upgrade_AlliedHighTechnology",
    "Upgrade_SovietCrushPuppiesPower",
    "Upgrade_SovietTerrorDroneEggs",
    "Upgrade_JapanNavalPower",
    "Upgrade_JapanEnhancedKamikaze",
    "Upgrade_JapanAdvancedMissilePacks",
    "Upgrade_CelestialEMG",
    "Upgrade_AlliedMissileIntercept",
    "Upgrade_AlliedPrismTankReduceSpeed",
    "Upgrade_AlliedAircraftAutoDivideBombs",
    "Upgrade_AlliedAdvancedPrismEquipment",
    "Upgrade_AlliedCommandControlSystem",
    "Upgrade_AlliedAircraftCarrierDrone",
    "Upgrade_SovietMissileIntercept",
    "Upgrade_SovietCompositeArmor",
    "Upgrade_SovietImprovedTeslaCoil",
    "Upgrade_SovietMultiModeGuidance",
    "Upgrade_JapanSubmarineAttack",
    "Upgrade_JapanMechaRush",
    "Upgrade_JapanNanoTransmissionStructure",
    "Upgrade_JapanNanoSustainingForceField",
    "Upgrade_CelestialSpeedUpdate",
    "Upgrade_CelestialSupplyElectricitySystem",
    "Upgrade_CelestialAuxiliaryAimingSystem",
    "Upgrade_CelestialLodestarDevice",
    "Upgrade_JapanIntelligentAmmunition",
    "Upgrade_SovietGloriousArmedForce",
    "Upgrade_AlliedCryoWeaponArray",
    "Upgrade_SovietAdvancedTeslaCoil",
}
g_AIStartDefaultUnitProtocols = { "armybreaker", "futuretank", "mechax" }

function g_GrantAIStartDefaults()
    if g_AIStartDefaultsGranted then
        return
    end
    if AI == nil or g_SeatSideTable == nil then
        return
    end
    g_AIStartDefaultsGranted = true
    g_AIStartDefaultsGranting = true
    for seat = 1, 8, 1 do
        if AI[seat] == 1 then
            local playerName = "Player_" .. seat
            local computerPlayer = nil
            if PlayerToComputer ~= nil then
                computerPlayer = PlayerToComputer[playerName]
            end
            for i = 1, getn(g_AIStartDefaultUpgrades), 1 do
                ExecuteAction("GIVE_PLAYER_UPGRADE", playerName,
                    g_AIStartDefaultUpgrades[i])
                if computerPlayer ~= nil then
                    ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer,
                        g_AIStartDefaultUpgrades[i])
                end
            end
            local sideIndex = g_SeatSideTable[seat]
            if sideIndex ~= nil then
                if g_AIUnitProtocolGet[sideIndex] == nil then
                    g_AIUnitProtocolGet[sideIndex] = {}
                end
                for i = 1, getn(g_AIStartDefaultUnitProtocols), 1 do
                    local key = g_AIStartDefaultUnitProtocols[i]
                    g_AIUnitProtocolGet[sideIndex][key] = true
                    g_AIUnitProtocolSeats[key] = g_AIUnitProtocolSeats[key] or {}
                    g_AIUnitProtocolSeats[key][seat] = true
                    local powers = g_AIUnitProtocolPowers[key]
                    if powers ~= nil then
                        for j = 1, getn(powers), 1 do
                            ExecuteAction("PLAYER_GRANT_SPECIAL_POWER", powers[j], playerName)
                            ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
                                powers[j], "Available")
                            if computerPlayer ~= nil then
                                ExecuteAction("PLAYER_GRANT_SPECIAL_POWER",
                                    powers[j], computerPlayer)
                                ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY",
                                    computerPlayer, powers[j], "Available")
                            end
                        end
                    end
                    g_DisableUnitProtocolActiveSkills(playerName, key)
                    if computerPlayer ~= nil then
                        g_DisableUnitProtocolActiveSkills(computerPlayer, key)
                    end
                    g_AIUnitProtocolSynced[tostring(sideIndex) .. ":" .. key] = true
                end
            end
        end
    end
    g_AIStartDefaultsGranting = nil
end

function g_OnUnitProtocolAcquired(playerName, seatIndex, sideName, computerPlayer, key)
    if g_AIUnitProtocolGet == nil then
        g_AIUnitProtocolGet = { [7] = {}, [8] = {} }
    end
    local sideIndex = g_SeatSideTable ~= nil and g_SeatSideTable[seatIndex] or 7
    if g_AIUnitProtocolGet[sideIndex] == nil then
        g_AIUnitProtocolGet[sideIndex] = {}
    end
    g_AIUnitProtocolGet[sideIndex][key] = true
    local seats = g_AIUnitProtocolSeats[key]
    if seats == nil then
        seats = {}
        g_AIUnitProtocolSeats[key] = seats
    end
    if seats[seatIndex] ~= true then
        seats[seatIndex] = true
        exMessageAppendToMessageArea(Localization.get(
            "upgrade.tech.unit_protocol_" .. key, sideName, seatIndex))
    end
    g_DisableUnitProtocolActiveSkills(playerName, key)
    if computerPlayer ~= nil then
        g_DisableUnitProtocolActiveSkills(computerPlayer, key)
    end
    local syncKey = tostring(sideIndex) .. ":" .. key
    if g_AIUnitProtocolSynced[syncKey] == true then
        return
    end
    g_AIUnitProtocolSynced[syncKey] = true
    local powers = g_AIUnitProtocolPowers[key]
    if powers ~= nil then
        for i = 1, getn(powers), 1 do
            ExecuteAction("PLAYER_GRANT_SPECIAL_POWER", powers[i], computerPlayer)
            ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY",
                computerPlayer, powers[i], "Available")
        end
    end
    if key == "mechax" then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_JapanAdvancedMissilePacks")
    end
end

-- 协议/科技播报后，把只存在于“玩家席位”上的协议同步给同阵营的电脑席位。
-- 这里补的是按钮/经济/建造权限这类按席位记的协议效果。
function g_GetAISeatsOnSide(sideIndex)
    local seats = {}
    if AI == nil or g_SeatSideTable == nil then
        return seats
    end
    for seat = 1, 8, 1 do
        if AI[seat] == 1 and g_SeatSideTable[seat] == sideIndex then
            tinsert(seats, seat)
        end
    end
    return seats
end

function g_SyncProductionBonusAlliedToAISeats(sideIndex, computerPlayer)
    local seats = g_GetAISeatsOnSide(sideIndex)
    for i = 1, getn(seats), 1 do
        local markerName = "PlayerA_" .. seats[i]
        if GetObjectByScriptName(markerName) == nil then
            ExecuteAction("CREATE_NAMED_ON_TEAM_AT_WAYPOINT", markerName,
                "AlliedWallPiece", computerPlayer .. "/team" .. computerPlayer,
                "jiaoyidian")
        end
    end
end

function g_SyncProductionBonusJapanToAISeats(sideIndex)
    local seats = g_GetAISeatsOnSide(sideIndex)
    g_ProductionBonus_JapanGet = g_ProductionBonus_JapanGet or {}
    for i = 1, getn(seats), 1 do
        g_ProductionBonus_JapanGet[seats[i]] = 1
    end
end

function g_SyncJapanShieldToAISeats(sideIndex)
    local seats = g_GetAISeatsOnSide(sideIndex)
    g_JapanShieldGet = g_JapanShieldGet or {}
    for i = 1, getn(seats), 1 do
        local seat = seats[i]
        if g_JapanShieldGet[seat] ~= 1 then
            g_JapanShieldGet[seat] = 1
            if CenterTopBtnFunc_UpdatePlayer3rdButton ~= nil then
                CenterTopBtnFunc_UpdatePlayer3rdButton(seat)
            end
        end
    end
end

function g_SyncCashRewardToAISeats(sideIndex)
    local seats = g_GetAISeatsOnSide(sideIndex)
    g_CashRewardProtocolOwners = g_CashRewardProtocolOwners or {}
    for i = 1, getn(seats), 1 do
        g_CashRewardProtocolOwners[seats[i]] = true
    end
end

function g_SyncMagneticSingularityToAISeats(sideIndex)
    local seats = g_GetAISeatsOnSide(sideIndex)
    g_SovietMagneticSingularityGet = g_SovietMagneticSingularityGet or {}
    for i = 1, getn(seats), 1 do
        local seat = seats[i]
        if g_SovietMagneticSingularityGet[seat] ~= 1 then
            g_SovietMagneticSingularityGet[seat] = 1
            if CenterTopBtnFunc_UpdatePlayer3rdButton ~= nil then
                CenterTopBtnFunc_UpdatePlayer3rdButton(seat)
            end
        end
    end
end

function g_SyncPowerSealOffToAISeats(sideIndex, computerPlayer, round)
    if round < 3 then
        return
    end
    if computerPlayer ~= nil then
        ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", computerPlayer, "CelestialBattery", 1)
    end
    local seats = g_GetAISeatsOnSide(sideIndex)
    for i = 1, getn(seats), 1 do
        ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. seats[i], "CelestialBattery", 1)
    end
end

function g_SyncSatelliteSweepToAISeats(sideIndex)
    if g_SatelliteSweepPower == nil or g_SatelliteSweepAnnounced == nil then
        return
    end
    local round = g_SatelliteSweepCurrentRound()
    local seats = g_GetAISeatsOnSide(sideIndex)
    for i = 1, getn(seats), 1 do
        local seat = seats[i]
        local playerName = "Player_" .. seat
        ExecuteAction("PLAYER_GRANT_SPECIAL_POWER", g_SatelliteSweepPower, playerName)
        g_SatelliteSweepAnnounced[seat] = true
        if round < g_SatelliteSweepUnlockRound then
            g_SatelliteSweepLocked[seat] = true
            ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
                g_SatelliteSweepPower, "Disabled")
        else
            ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
                g_SatelliteSweepPower, "Available")
            ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", playerName,
                g_SatelliteSweepPower, 0)
        end
    end
end

-- 首次真正释放前持续校验：解锁那一帧的引擎状态可能又被原生冷却刷新。
-- 倒计时还没归零就重施 MakeReady；已经归零只补 Available，不再碰 CD。
function g_SatelliteSweepRepairFirstCast(playerIndex)
    if IsPlayerSpectating ~= nil and IsPlayerSpectating(playerIndex) then
        return
    end
    local spellbookId = g_PlayerSpellBookId
        and g_PlayerSpellBookId[playerIndex] or 0
    local countdown = nil
    if exObjectGetSpecialCountDownFrame ~= nil and spellbookId ~= 0 then
        countdown = exObjectGetSpecialCountDownFrame(spellbookId,
            g_SatelliteSweepPower)
    end
    if countdown ~= nil and countdown <= 0 then
        ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY",
            "Player_" .. playerIndex, g_SatelliteSweepPower, "Available")
    else
        g_SatelliteSweepMakeReady(playerIndex)
    end
end

-- 只锁观战者自己的协议树按钮；不碰 PLAYER_SPECIAL_POWER_AVAILABILITY，
-- 避免误伤正常玩家的协议技能和超武。
g_SpectatorLockedProtocols = {
    "PlayerTech_Allied_AirPower",
    "PlayerTech_Allied_ChronoRift_Rank1",
    "PlayerTech_Allied_ChronoRift_Rank2",
    "PlayerTech_Allied_ChronoRift_Rank3",
    "PlayerTech_Allied_ChronoSwap",
    "PlayerTech_Allied_CryoSatellite_Rank1",
    "PlayerTech_Allied_CryoSatellite_Rank2",
    "PlayerTech_Allied_CryoSatellite_Rank3",
    "PlayerTech_Allied_HighTechnology",
    "PlayerTech_Allied_PrecisionStrike",
    "PlayerTech_Allied_SatelliteSweep",
    "PlayerTech_Allied_TimeBomb_Rank1",
    "PlayerTech_Allied_TimeBomb_Rank2",
    "PlayerTech_Allied_TimeBomb_Rank3",
    "PlayerTech_Celestial_ElectromagneticGun",
    "PlayerTech_Celestial_PowerSealOff",
    "PlayerTech_Celestial_QuantumLink",
    "PlayerTech_Generic_LuckyUnitCrate",
    "PlayerTech_Generic_LuckyUnitCrateX10",
    "PlayerTech_Generic_Rank_1",
    "PlayerTech_Generic_Rank_10",
    "PlayerTech_Generic_Rank_2",
    "PlayerTech_Generic_Rank_3",
    "PlayerTech_Generic_Rank_4",
    "PlayerTech_Generic_Rank_5",
    "PlayerTech_Generic_Rank_6",
    "PlayerTech_Generic_Rank_7",
    "PlayerTech_Generic_Rank_8",
    "PlayerTech_Generic_Rank_9",
    "PlayerTech_Japan_AdvancedMissilePacks",
    "PlayerTech_Japan_Ambush",
    "PlayerTech_Japan_BalloonAttack_Rank1",
    "PlayerTech_Japan_BalloonAttack_Rank2",
    "PlayerTech_Japan_BalloonAttack_Rank3",
    "PlayerTech_Japan_EmperorsRage_Rank1",
    "PlayerTech_Japan_EmperorsRage_Rank2",
    "PlayerTech_Japan_EmperorsRage_Rank3",
    "PlayerTech_Japan_EnhancedKamikaze",
    "PlayerTech_Japan_FinalSquadron_Rank1",
    "PlayerTech_Japan_FinalSquadron_Rank2",
    "PlayerTech_Japan_FinalSquadron_Rank3",
    "PlayerTech_Japan_NavalPower",
    "PlayerTech_Japan_PointDefenseDrones",
    "PlayerTech_ProductionBonus_Allies",
    "PlayerTech_ProductionBonus_Japan",
    "PlayerTech_ProductionBonus_Soviet",
    "PlayerTech_Soviet_CrushPuppies",
    "PlayerTech_Soviet_DesolatorBomb_Rank1",
    "PlayerTech_Soviet_DesolatorBomb_Rank2",
    "PlayerTech_Soviet_DesolatorBomb_Rank3",
    "PlayerTech_Soviet_IrradiateTarget",
    "PlayerTech_Soviet_MagneticSatellite_Rank_1",
    "PlayerTech_Soviet_MagneticSatellite_Rank_2",
    "PlayerTech_Soviet_MagneticSatellite_Rank_3",
    "PlayerTech_Soviet_MagneticSingularity",
    "PlayerTech_Soviet_OrbitalRefuse_Rank1",
    "PlayerTech_Soviet_OrbitalRefuse_Rank2",
    "PlayerTech_Soviet_OrbitalRefuse_Rank3",
    "PlayerTech_Soviet_ProductionKickbacks",
    "PlayerTech_Soviet_TerrorDroneEggs",
    "Purchase_PlayerTech_Allied_AirPower",
    "Purchase_PlayerTech_Allied_ChronoRift_Rank1",
    "Purchase_PlayerTech_Allied_ChronoRift_Rank2",
    "Purchase_PlayerTech_Allied_ChronoRift_Rank3",
    "Purchase_PlayerTech_Allied_ChronoSwap",
    "Purchase_PlayerTech_Allied_CryoSatellite_Rank1",
    "Purchase_PlayerTech_Allied_CryoSatellite_Rank2",
    "Purchase_PlayerTech_Allied_CryoSatellite_Rank3",
    "Purchase_PlayerTech_Allied_HighTechnology",
    "Purchase_PlayerTech_Allied_PrecisionStrike",
    "Purchase_PlayerTech_Allied_SatelliteSweep",
    "Purchase_PlayerTech_Allied_TimeBomb_Rank1",
    "Purchase_PlayerTech_Allied_TimeBomb_Rank2",
    "Purchase_PlayerTech_Allied_TimeBomb_Rank3",
    "Purchase_PlayerTech_Celestial_PowerSealOff",
    "Purchase_PlayerTech_Celestial_QuantumLink",
    "Purchase_PlayerTech_Japan_AdvancedMissilePacks",
    "Purchase_PlayerTech_Japan_Ambush",
    "Purchase_PlayerTech_Japan_BalloonAttack_Rank1",
    "Purchase_PlayerTech_Japan_BalloonAttack_Rank2",
    "Purchase_PlayerTech_Japan_BalloonAttack_Rank3",
    "Purchase_PlayerTech_Japan_EmperorsRage_Rank1",
    "Purchase_PlayerTech_Japan_EmperorsRage_Rank2",
    "Purchase_PlayerTech_Japan_EmperorsRage_Rank3",
    "Purchase_PlayerTech_Japan_EnhancedKamikaze",
    "Purchase_PlayerTech_Japan_FinalSquadron_Rank1",
    "Purchase_PlayerTech_Japan_FinalSquadron_Rank2",
    "Purchase_PlayerTech_Japan_FinalSquadron_Rank3",
    "Purchase_PlayerTech_Japan_NavalPower",
    "Purchase_PlayerTech_Japan_PointDefenseDrones",
    "Purchase_PlayerTech_ProductionBonus_Allies",
    "Purchase_PlayerTech_ProductionBonus_Japan",
    "Purchase_PlayerTech_ProductionBonus_Soviet",
    "Purchase_PlayerTech_Soviet_CrushPuppies",
    "Purchase_PlayerTech_Soviet_DesolatorBomb_Rank1",
    "Purchase_PlayerTech_Soviet_DesolatorBomb_Rank2",
    "Purchase_PlayerTech_Soviet_DesolatorBomb_Rank3",
    "Purchase_PlayerTech_Soviet_IrradiateTarget",
    "Purchase_PlayerTech_Soviet_MagneticSatellite_Rank_1",
    "Purchase_PlayerTech_Soviet_MagneticSatellite_Rank_2",
    "Purchase_PlayerTech_Soviet_MagneticSatellite_Rank_3",
    "Purchase_PlayerTech_Soviet_MagneticSingularity",
    "Purchase_PlayerTech_Soviet_OrbitalRefuse_Rank1",
    "Purchase_PlayerTech_Soviet_OrbitalRefuse_Rank2",
    "Purchase_PlayerTech_Soviet_OrbitalRefuse_Rank3",
    "Purchase_PlayerTech_Soviet_ProductionKickbacks",
    "Purchase_PlayerTech_Soviet_TerrorDroneEggs",
}

function g_LockSpectatorProtocolButtons(playerIndex)
    if g_SpectatorLockedProtocols == nil or playerIndex == nil then
        return
    end
    local playerName = "Player_" .. playerIndex
    for i = 1, getn(g_SpectatorLockedProtocols), 1 do
        ExecuteAction("PLAYER_LOCK_PLAYER_TECH", playerName,
            g_SpectatorLockedProtocols[i], 1)
    end
end

-- 帝国全体坦克护盾技能（第三个按钮）的解锁标志，由天皇协议3级置位。
g_JapanShieldGet = g_JapanShieldGet or {}
-- 机械化组装：每回合开始给自己发一笔资金，判定用既有的 g_ProductionBonus_JapanGet（同一条协议的持有标志）。
exTogglePlayerGetTechEvent(1)

-- 机械化组装每回合发的钱（0.5 倍 1000 / 1 倍 1500 / 1.5 倍 2000 / 2 倍 3000，按 exModeGetCheatMultiplier 现取）。
g_JapanAssemblyIncomeFallback = { [0.5] = 1000, [1] = 1500, [1.5] = 2000, [2] = 3000 }
function GetJapanAssemblyIncome()
    if HextechRune ~= nil and HextechRune.GetFactoryMaintenanceMoney ~= nil then
        return HextechRune:GetFactoryMaintenanceMoney()
    end
    local matched = g_JapanAssemblyIncomeFallback[exModeGetCheatMultiplier()]
    if matched ~= nil then
        return matched
    end
    return 1500
end

-- 回合开始结算（由 huihe/spawn_0.lua 的 RoundLuaManager.CallOnEveryRoundBegin 调用）。
function PayJapanAssemblyIncome()
    if g_ProductionBonus_JapanGet == nil then
        return
    end
    local income = GetJapanAssemblyIncome()
    for i = 1, 8, 1 do
        if g_ProductionBonus_JapanGet[i] == 1 then
            ExecuteAction("PLAYER_GIVE_MONEY", "Player_" .. i, income)
        end
    end
end

PlayerSideName = Localization.map("player_side_name")
Localization.on_language_changed(function()
    PlayerSideName = Localization.map("player_side_name")
end)

PlayerIndex = {
    ["Player_1"] = 1,
    ["Player_2"] = 2,
    ["Player_3"] = 3,
    ["Player_4"] = 4,
    ["Player_5"] = 5,
    ["Player_6"] = 6,
    ["Player_7"] = 7,
    ["Player_8"] = 8,
}

-- 开局自动分队：座位号 → 该席所属阵营的 AI 队名。44 图出生点是连续两段，
-- 下沿 Player_1~4 归恶魔 PlyrCivilian，上沿 Player_5~8 归天使 PlyrCreeps。
PlayerToComputer = {
    ["Player_1"] = "PlyrCivilian",
    ["Player_2"] = "PlyrCivilian",
    ["Player_3"] = "PlyrCivilian",
    ["Player_4"] = "PlyrCreeps",
    ["Player_5"] = "PlyrCreeps",
    ["Player_6"] = "PlyrCreeps",
    ["Player_7"] = "PlyrCreeps",
    ["Player_8"] = "PlyrCivilian",
}

function onPlayerGetTechEvent(playerName, techInstanceId)
    local i = PlayerIndex[playerName]
    if IsPlayerSpectating ~= nil and IsPlayerSpectating(i) then
        if g_LockSpectatorProtocolButtons ~= nil then
            g_LockSpectatorProtocolButtons(i)
            if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
                SchedulerModule.delay_call(g_LockSpectatorProtocolButtons, 2, { i })
            end
        end
        return
    end
    local sideName = PlayerSideName[playerName];
    local previous = SetWorldBuilderThisPlayer(1)
    local computerPlayer = PlayerToComputer[playerName]
    if techInstanceId == Airpower then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_AlliedAirPower")
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.airpower", sideName, i))
    elseif techInstanceId == HighTechnology then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_AlliedHighTechnology")
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.high_technology", sideName, i))
    elseif techInstanceId == CrushPuppies then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_SovietCrushPuppiesPower")
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.crush_puppies", sideName, i))
    elseif techInstanceId == TerrorDroneEggs then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_SovietTerrorDroneEggs")
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.terror_drone_eggs", sideName, i))
    elseif techInstanceId == NavalPower then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_JapanNavalPower")
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.naval_power", sideName, i))
    elseif techInstanceId == EnhancedKamikaze then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_JapanEnhancedKamikaze")
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.enhanced_kamikaze", sideName, i))
    elseif techInstanceId == AdvancedMissilePacks
        or techInstanceId == AdvancedMissilePacksPurchase then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_JapanAdvancedMissilePacks")
        g_OnUnitProtocolAcquired(playerName, i, sideName, computerPlayer, "mechax")
    elseif techInstanceId == UnitProtocolQuantumBreakLink
        or techInstanceId == UnitProtocolQuantumLink
        or techInstanceId == UnitProtocolQuantumLinkTech
        or techInstanceId == UnitProtocolQuantumLinkPurchase then
        g_OnUnitProtocolAcquired(playerName, i, sideName, computerPlayer, "armybreaker")
    elseif techInstanceId == ChronoSwapTech
        or techInstanceId == ChronoSwapPurchase then
        g_OnUnitProtocolAcquired(playerName, i, sideName, computerPlayer, "futuretank")
    elseif techInstanceId == ElectromagneticGun then
        ExecuteAction("GIVE_PLAYER_UPGRADE", computerPlayer, "Upgrade_CelestialEMG")
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.electromagnetic_gun", sideName, i))
    elseif techInstanceId == PlayerTech_Celestial_PowerSealOffId
        or techInstanceId == PowerSealOffPurchaseTech then
        local round = exCounterGetByName("lvc")
        local sideIndex = g_SeatSideTable[i]
        if round >= 3 then
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "CelestialBattery", 1)
            g_SyncPowerSealOffToAISeats(sideIndex, computerPlayer, round)
            exMessageAppendToMessageArea(Localization.get("upgrade.tech.power_seal_off_now", sideName, i))
        else
            SchedulerModule.call_every_x_frame(function(pName, side, aiPlayer)
                local round1 = exCounterGetByName("lvc")
                if round1 >= 3 then
                    ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", pName, "CelestialBattery", 1)
                    g_SyncPowerSealOffToAISeats(side, aiPlayer, round1)
                end
            end, 30, nil, {playerName, sideIndex, computerPlayer})
            exMessageAppendToMessageArea(Localization.get("upgrade.tech.power_seal_off_later", sideName, i))
        end
    elseif techInstanceId == SatelliteSweepTech
        or techInstanceId == SatelliteSweepPurchaseTech then
        -- 侦查扫描协议：拿到的那一刻播一次报 + 前 2 回合禁技能（实现在 CenterTopBtnFuncExtra.lua 尾部）。
        if g_OnSatelliteSweepProtocolAcquired ~= nil then
            g_OnSatelliteSweepProtocolAcquired(i)
        end
        g_SyncSatelliteSweepToAISeats(g_SeatSideTable[i])
    elseif techInstanceId == ProductionBonus then
        ExecuteAction("CREATE_NAMED_ON_TEAM_AT_WAYPOINT", 'PlayerA_' .. i, 'AlliedWallPiece', computerPlayer .. '/team' .. computerPlayer, "jiaoyidian")
        g_SyncProductionBonusAlliedToAISeats(g_SeatSideTable[i], computerPlayer)
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.production_bonus_allied", sideName, i))
    elseif techInstanceId == PlayerTech_ProductionBonus_JapanId
        or techInstanceId == ProductionBonusJapanPurchase then
        local assemblyIncome = GetJapanAssemblyIncome()
        exMessageAppendToMessageArea(Localization.get(
            "upgrade.tech.production_bonus_japan", sideName, i, assemblyIncome));
        g_ProductionBonus_JapanGet[g_PlayerNameToIndex[playerName]] = 1
        g_ProductionBonus_JapanGet[i] = 1
        g_SyncProductionBonusJapanToAISeats(g_SeatSideTable[i])
    elseif techInstanceId == JapanEmperorsRage3Tech
        or techInstanceId == JapanEmperorsRage3PurchaseTech then
        -- 天皇协议3级：全体坦克护盾技能从机械化组装挪到这里，解锁第三个按钮。
        if g_JapanShieldGet == nil then
            g_JapanShieldGet = {}
        end
        if g_JapanShieldGet[i] ~= 1 then
            g_JapanShieldGet[i] = 1
            exMessageAppendToMessageArea(Localization.get(
                "upgrade.tech.japan_emperors_rage3", sideName, i))
            if CenterTopBtnFunc_UpdatePlayer3rdButton ~= nil then
                CenterTopBtnFunc_UpdatePlayer3rdButton(i)
            end
        end
        g_SyncJapanShieldToAISeats(g_SeatSideTable[i])
    elseif techInstanceId == PlayerTech_ProductionBonus_SovietId then
        exMessageAppendToMessageArea(Localization.get("upgrade.tech.production_bonus_soviet", sideName, i));
        g_ProductionBonus_SovietGet[g_PlayerNameToIndex[playerName]] = 1
        -- 大生产按全阵营持有席位数计数，玩家持有已对同侧 AI 生效，不能给 AI 席位重复置位。
    elseif techInstanceId == CashRewardTech or techInstanceId == CashRewardPurchaseTech then
        if g_CashRewardProtocolOwners[i] ~= true then
            g_CashRewardProtocolOwners[i] = true
            exMessageAppendToMessageArea(Localization.get("upgrade.tech.cash_reward", sideName, i))
        end
        g_SyncCashRewardToAISeats(g_SeatSideTable[i])
    elseif techInstanceId == MagneticSingularityTech
        or techInstanceId == MagneticSingularityPurchaseTech then
        -- 符文那条由 16_cryo_satellite.lua 在授予前打上 g_MagneticSingularityViaRune，这里读到就整条跳过：
        local viaRune = g_MagneticSingularityViaRune ~= nil
            and g_MagneticSingularityViaRune[i] == true
        g_SyncMagneticSingularityToAISeats(g_SeatSideTable[i])
        if not viaRune then
            g_SovietMagneticSingularityGet = g_SovietMagneticSingularityGet
                or { 0, 0, 0, 0, 0, 0, 0, 0 }
            if g_SovietMagneticSingularityGet[i] ~= 1 then
                g_SovietMagneticSingularityGet[i] = 1
                exMessageAppendToMessageArea(
                    Localization.get("upgrade.tech.magnetic_singularity", sideName, i))
                if CenterTopBtnFunc_UpdatePlayer3rdButton ~= nil then
                    CenterTopBtnFunc_UpdatePlayer3rdButton(i)
                end
            end
        end
    end
    SetWorldBuilderThisPlayer(previous)

end

-- Upgrade completed notifications.
-- Localization keys are derived from the upgrade name: upgrade.<UpgradeName>
local upgrades = {
    "Upgrade_AlliedMissileIntercept",
    "Upgrade_AlliedPrismTankReduceSpeed",
    "Upgrade_AlliedAircraftAutoDivideBombs",
    "Upgrade_AlliedAdvancedPrismEquipment",
    "Upgrade_AlliedCommandControlSystem",
    "Upgrade_AlliedAircraftCarrierDrone",

    "Upgrade_SovietMissileIntercept",
    "Upgrade_SovietCompositeArmor",
    "Upgrade_SovietImprovedTeslaCoil",
    "Upgrade_SovietMultiModeGuidance",

    "Upgrade_JapanSubmarineAttack",
    "Upgrade_JapanMechaRush",
    "Upgrade_JapanNanoTransmissionStructure",
    "Upgrade_JapanNanoSustainingForceField",

    "Upgrade_CelestialSpeedUpdate",
    "Upgrade_CelestialSupplyElectricitySystem",
    "Upgrade_CelestialAuxiliaryAimingSystem",

    "Upgrade_CelestialLodestarDevice",
    "Upgrade_JapanIntelligentAmmunition",
    "Upgrade_SovietGloriousArmedForce",

    "Upgrade_AlliedCryoWeaponArray",
    "Upgrade_SovietAdvancedTeslaCoil",
}
RANK3_NAME = "Upgrade_CelestialTech_RANK3"
RANK3_ID = FastHash(RANK3_NAME)

-- lookup: id -> {name, msg}
local upgradeLookup = {}
-- build lookup + register events
for i = 1, getn(upgrades) do
    local name = upgrades[i]

    local id = FastHash(name)
    upgradeLookup[id] = {
        Name = name,
        MessageKey = "upgrade." .. name,
    }

    exRegisterUpgradeCompleteEvent(name)
end
exRegisterUpgradeCompleteEvent(RANK3_NAME)

function onPlayerUpgradeCompleteEvent(playerName, upgradeInstanceId, objectId)
    if g_AIStartDefaultsGranting then
        return
    end
    local playerIndex = PlayerIndex[playerName];
    if IsPlayerSpectating ~= nil and IsPlayerSpectating(playerIndex) then
        return
    end

    local factionName = PlayerSideName[playerName]
    local targetPlayer = PlayerToComputer[playerName]

    -- "$pXName"
    local playerToken = "$p" .. playerIndex .. "Name"

    -- Special case
    if upgradeInstanceId == RANK3_ID then
        local previous = SetWorldBuilderThisPlayer(1)

        ExecuteAction("ALLOW_DISALLOW_ONE_UPGRADE", playerName, RANK3_NAME, 'false')
        SetWorldBuilderThisPlayer(previous)
        return
    end

    -- O(1) lookup
    local entry = %upgradeLookup[upgradeInstanceId]
    if not entry then
        _ALERT("Unknown upgrade completed: " .. upgradeInstanceId)
        return
    end

    local previous = SetWorldBuilderThisPlayer(1)

    ExecuteAction("GIVE_PLAYER_UPGRADE", targetPlayer, entry.Name)

    exMessageAppendToMessageArea(
        factionName .. playerToken .. Localization.get(entry.MessageKey)
    )

    SetWorldBuilderThisPlayer(previous)
end
