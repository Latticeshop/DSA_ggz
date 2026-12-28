-- 讲解见 analysis/地图注释说明文档.md 附录 A.34

LIMITPOWERC = 4
FLAGENPOWER = {}
for i = 1, 8, 1 do
    FLAGENPOWER[i] = 1
end

g_CachedPlayersPowerPlantLimit = {}

g_PowerSlotPresent = g_PowerSlotPresent or {}
g_PowerSlotController = g_PowerSlotController or {}
g_PowerSlotVacated = g_PowerSlotVacated or {}
g_PowerPlayerStructureIds = g_PowerPlayerStructureIds or {}
g_PowerSlotInitialized = g_PowerSlotInitialized or 0
-- 死亡由 PlayerSpellBook 死亡事件触发；事件后隔几秒只复查一轮，不做周期扫描。
g_PowerSlotDeathPending = g_PowerSlotDeathPending or {}
g_PowerSlotDeathScheduled = g_PowerSlotDeathScheduled or {}
g_PowerDeathRecheckFrames = 45
-- 选择观战但没有真正退出的玩家：保留 Px 基地车与身份；实际建筑/单位转走，兵池计数留下。
g_PlayerSpectator = g_PlayerSpectator or { false, false, false, false, false, false, false, false }

-- 协议点游戏仍会给，但观战者不能再使用任何协议/超级武器/单位特殊技能。
g_SpectatorDisabledSpecialPowers = {
    "SpecialPowerAirPower",
    "SpecialPowerAlliedBattleShipSuppressBarrage",
    "SpecialPowerAlliedFreeTrade",
    "SpecialPowerAlliedMissileCrisis",
    "SpecialPowerCelestialArmybreakerAssault",
    "SpecialPowerCelestialArmybreakerCharge",
    "SpecialPowerCelestialArmybreakerStab",
    "SpecialPowerCelestialEMTurretDrop",
    "SpecialPowerCelestialSatelliteLaserSweep_Lv1",
    "SpecialPowerCelestialSatelliteLaserSweep_Lv2",
    "SpecialPowerCelestialSatelliteLaserSweep_Lv3",
    "SpecialPowerChronoRiftSelectLvl1",
    "SpecialPowerChronoRiftSelectLvl2",
    "SpecialPowerChronoRiftSelectLvl3",
    "SpecialPowerChronoSwapSelect",
    "SpecialPowerChronoSwapTeleport",
    "SpecialPowerCrushPuppies",
    "SpecialPowerCryoSatelliteLvl1",
    "SpecialPowerCryoSatelliteLvl2",
    "SpecialPowerCryoSatelliteLvl3",
    "SpecialPowerEvacuateShipPassengers",
    "SpecialPowerFinalSquadron_L1",
    "SpecialPowerFinalSquadron_L2",
    "SpecialPowerFinalSquadron_L3",
    "SpecialPowerHighTechnology",
    "SpecialPowerIronCurtain",
    "SpecialPowerJapanAdvancedMissilePacks",
    "SpecialPowerJapanAmbush",
    "SpecialPowerJapanBalloonAttack_L1",
    "SpecialPowerJapanBalloonAttack_L2",
    "SpecialPowerJapanBalloonAttack_L3",
    "SpecialPowerJapanEmperorsResolve_L1",
    "SpecialPowerJapanEmperorsResolve_L2",
    "SpecialPowerJapanEmperorsResolve_L3",
    "SpecialPowerJapanEnhancedKamikaze",
    "SpecialPowerJapanKamikazeBonzai",
    "SpecialPowerJapanNavalPower",
    "SpecialPowerJapanRoboticAssembly",
    "SpecialPowerMagneticSatelliteLvl1",
    "SpecialPowerMagneticSatelliteLvl2",
    "SpecialPowerMagneticSatelliteLvl3",
    "SpecialPowerMagneticSingularity",
    "SpecialPowerNanoSwarmHive",
    "SpecialPowerOrbitalRefuse_Rank1",
    "SpecialPowerOrbitalRefuse_Rank2",
    "SpecialPowerOrbitalRefuse_Rank3",
    "SpecialPowerPrecisionStrike",
    "SpecialPowerRheinEntenteParalyzedShooting",
    "SpecialPowerRheinEntenteSmokeCamouflage",
    "SpecialPowerSatelliteSweep",
    "SpecialPowerSovietMassProduction",
    "SpecialPowerSovietTeslaImpact",
    "SpecialPowerTerrorDroneEggs",
    "SpecialPowerTimeBombLvl1",
    "SpecialPowerTimeBombLvl2",
    "SpecialPowerTimeBombLvl3",
    "SpecialPowerWinterArmyAssaultAttack",
    "SpecialPowerWinterArmyFlamestrike",
    "SpecialPower_ABAToggleHeavyRocket",
    "SpecialPower_ActivateFire",
    "SpecialPower_AlliedChronoAccelerate",
    "SpecialPower_AlliedFutureTankLaserWeapon",
    "SpecialPower_CUBomberSwitchWeapon",
    "SpecialPower_CelestialAVVT4ResistDebuff",
    "SpecialPower_CelestialCenturionUpgrade",
    "SpecialPower_CelestialEngineerRepairDrone_A",
    "SpecialPower_CelestialOrbitalStrike",
    "SpecialPower_CelestialOrbitalStrike0cd",
    "SpecialPower_CelestialPantaOrbitalStrike",
    "SpecialPower_CelestialPowerSealOff",
    "SpecialPower_CelestialQuantumBreak",
    "SpecialPower_CelestialQuantumBreak/Link",
    "SpecialPower_CelestialQuantumLink",
    "SpecialPower_CelestialSpaceReinforce",
    "SpecialPower_Celestial_EMSuppressField_Lv1",
    "SpecialPower_Celestial_EMSuppressField_Lv2",
    "SpecialPower_Celestial_EMSuppressField_Lv3",
    "SpecialPower_Celestial_ElectromagneticGun",
    "SpecialPower_CelestiallightningTroopUpgrade_Lv1",
    "SpecialPower_CelestiallightningTroopUpgrade_Lv2",
    "SpecialPower_CelestiallightningTroopUpgrade_Lv3",
    "SpecialPower_DesolatorBomb_Level1",
    "SpecialPower_DesolatorBomb_Level2",
    "SpecialPower_DesolatorBomb_Level3",
    "SpecialPower_IrradiateTarget",
    "SpecialPower_JANSTier3CombatMode",
    "SpecialPower_JapanNanoMaintainHive",
    "SpecialPower_LuckyUnitCrate",
    "SpecialPower_LuckyUnitCrateX10",
    "SpecialPower_PointDefenseDrones",
    "SpecialPower_ProductionKickbacks",
    "SpecialPower_SUAttackerSwitchWeapon",
    "SpecialPower_SovietTeslaAirAssault",
    "SpecialPower_ToggleAimLaser",
    "SpecialPower_ToggleSiegeArtillery",
    "SpecialPower_ToggleTargetPainter",
    "SpecialPower_TriggerMechaXMissileStrike",
}

YAOGUANG_LIMIT = 3
FLAGENYAOGUANG = { 1, 1, 1, 1, 1, 1, 1, 1 }
g_PlayerProducedYaoguangCount = g_PlayerProducedYaoguangCount or { 0, 0, 0, 0, 0, 0, 0, 0 }

GUARDIAN_TANK_LIMIT = 3
FLAGENGUARDIANTANK = { 1, 1, 1, 1, 1, 1, 1, 1 }

function GetPlayerYaoguangCount(playindex)
    return tonumber(g_PlayerProducedYaoguangCount[playindex]) or 0
end

function RecordPlayerProducedYaoguang(playindex, count)
    local addCount = tonumber(count) or 0
    if addCount <= 0 then
        return
    end
    -- 实际计数不强行截成 3：若引擎同帧完成超额单位，必须保留真实数量，
    -- 防止只回收一个就错误解锁。对外剩余额度由下方函数严格夹在 0~3。
    g_PlayerProducedYaoguangCount[playindex] = GetPlayerYaoguangCount(playindex) + addCount
end

function RemovePlayerProducedYaoguangFromPool(playindex, removedCount)
    local producedCount = GetPlayerYaoguangCount(playindex)
    local reduceCount = tonumber(removedCount) or 0
    if reduceCount < 0 then
        reduceCount = 0
    end
    if reduceCount > producedCount then
        reduceCount = producedCount
    end
    g_PlayerProducedYaoguangCount[playindex] = producedCount - reduceCount
end

-- 池内实有摇光数量（只读单位池计数；箱子/海克斯赠送与重组器产出的摇光也在里面）。
function GetPlayerPoolYaoguangCount(playindex)
    if UNITCOUNT == nil or UNITCOUNT[playindex] == nil or g_UnitNameToUnitIndex == nil then
        return 0
    end
    local unitIndex = g_UnitNameToUnitIndex["CelestialAdvanceAircraftTech4"]
    if unitIndex == nil then
        return 0
    end
    return tonumber(UNITCOUNT[playindex][unitIndex]) or 0
end

function ReconcilePlayerProducedYaoguang(playindex)
    if g_PlayerProducedYaoguangCount == nil then
        return
    end
    local poolCount = GetPlayerPoolYaoguangCount(playindex)
    if GetPlayerYaoguangCount(playindex) > poolCount then
        g_PlayerProducedYaoguangCount[playindex] = poolCount
    end
end

function GetPlayerYaoguangRemainingProductionQuota(playindex)
    local remaining = YAOGUANG_LIMIT - GetPlayerYaoguangCount(playindex)
    if remaining < 0 then
        remaining = 0
    elseif remaining > YAOGUANG_LIMIT then
        remaining = YAOGUANG_LIMIT
    end
    return remaining
end

-- ===== 摇光单位池上限与超额自动回收 =====
-- 超出的部分按回收价自动卖掉（给钱 + 播报，同神州龙船 / MCV 的自动回收），保证池内 <= 上限。
g_YaoguangExcessRecyclePrice = 5000
-- 海克斯「穿云定海」赠送的摇光：每送一辆多开一个池位，且不计入生产限造。
g_PlayerGrantedYaoguangCount = g_PlayerGrantedYaoguangCount or { 0, 0, 0, 0, 0, 0, 0, 0 }

function GetPlayerGrantedYaoguangCount(playindex)
    return tonumber(g_PlayerGrantedYaoguangCount[playindex]) or 0
end

function RecordPlayerGrantedYaoguang(playindex, count)
    local addCount = tonumber(count) or 0
    if addCount <= 0 then
        return
    end
    g_PlayerGrantedYaoguangCount[playindex] =
        GetPlayerGrantedYaoguangCount(playindex) + addCount
end

-- 海克斯「穿云定海」（Effect = grant_yaoguang）赠送的池位：按「当前持有几张该符文」算，
-- 保证符文被消耗时不会把已经送到的摇光当成超额卖掉。
function GetPlayerYaoguangRuneBonusSlots(playindex)
    local runeCount = 0
    if HextechRune ~= nil and HextechRune.GetOwnedRuneCountByEffect ~= nil then
        runeCount = tonumber(
            HextechRune:GetOwnedRuneCountByEffect(playindex, "grant_yaoguang")) or 0
    end
    local grantedCount = GetPlayerGrantedYaoguangCount(playindex)
    if grantedCount > runeCount then
        return grantedCount
    end
    return runeCount
end

-- 摇光池上限：固定 3 辆 +「穿云定海」符文池位。席位不再作为单位上限继承：
-- 单位不随退出转移，继承者不能因为多控制一个席位就多出 3 个摇光池位。
function GetPlayerYaoguangPoolCap(playindex)
    local cap = YAOGUANG_LIMIT + GetPlayerYaoguangRuneBonusSlots(playindex)
    if g_PowerSlotInitialized ~= 1 then
        local produced = GetPlayerYaoguangCount(playindex)
        if produced > cap then
            cap = produced
        end
    end
    return cap
end

-- 先扣非生产来源（箱子 / 赠送 / 重组器），只有连生产部分都超了才动限造计数，
-- 否则卖掉箱子摇光反而把生产额度又放回去，会变成「造 → 超 → 卖」的循环刷钱。
function RecycleExcessPlayerYaoguang(playerIndex)
    if playerIndex == nil or UNITCOUNT == nil or g_UnitNameToUnitIndex == nil then
        return 0
    end
    local unitIndex = g_UnitNameToUnitIndex["CelestialAdvanceAircraftTech4"]
    if unitIndex == nil then
        return 0
    end
    -- 先把生产计数夹回池内实有数量，下面的「非生产部分」才算得准。
    if ReconcilePlayerProducedYaoguang ~= nil then
        ReconcilePlayerProducedYaoguang(playerIndex)
    end
    local poolCount = GetPlayerPoolYaoguangCount(playerIndex)
    local excess = poolCount - GetPlayerYaoguangPoolCap(playerIndex)
    if excess <= 0 then
        return 0
    end
    local nonProduced = poolCount - GetPlayerYaoguangCount(playerIndex)
    if nonProduced < 0 then
        nonProduced = 0
    end
    local fromProduced = excess - nonProduced
    if fromProduced < 0 then
        fromProduced = 0
    end
    UNITCOUNT[playerIndex][unitIndex] = poolCount - excess
    if ANYUNITCOUNT ~= nil then
        local anyCount = (tonumber(ANYUNITCOUNT[playerIndex]) or 0) - excess
        if anyCount < 0 then
            anyCount = 0
        end
        ANYUNITCOUNT[playerIndex] = anyCount
    end
    if fromProduced > 0 and RemovePlayerProducedYaoguangFromPool ~= nil then
        RemovePlayerProducedYaoguangFromPool(playerIndex, fromProduced)
    end
    local rate = 1
    if GetRecycleRate ~= nil then
        rate = tonumber(GetRecycleRate(playerIndex)) or 1
    end
    local money = floor(excess * g_YaoguangExcessRecyclePrice * rate + 0.5)
    local previous = nil
    if SetWorldBuilderThisPlayer ~= nil then
        previous = SetWorldBuilderThisPlayer(1)
    end
    ExecuteAction("PLAYER_GIVE_MONEY", "Player_" .. playerIndex, money)
    if previous ~= nil then
        SetWorldBuilderThisPlayer(previous)
    end
    exAddTextToPublicBoardForPlayer("Player_" .. playerIndex,
        Localization.get("yaoguang.excess.recycled", excess, money), 8)
    return excess
end

g_YaoguangRecyclingGuard = g_YaoguangRecyclingGuard or 0

function RecycleAllExcessPlayerYaoguang()
    -- 重入保护：下面会由 LIMITYAOGUANG 调用，卖出后又需要重新同步建造按钮。
    if g_YaoguangRecyclingGuard == 1 then
        return 0
    end
    g_YaoguangRecyclingGuard = 1
    local totalSold = 0
    for playindex = 1, 8, 1 do
        totalSold = totalSold + RecycleExcessPlayerYaoguang(playindex)
    end
    g_YaoguangRecyclingGuard = 0
    return totalSold
end

-- 单位池（UNITCOUNT）每次更新后的复查入口：先把生产计数夹回池内实有数量，再卖掉超上限的部分。
function CheckPlayerYaoguangPoolCap(playerIndex)
    if playerIndex == nil or g_YaoguangRecyclingGuard == 1 then
        return 0
    end
    if ReconcilePlayerProducedYaoguang == nil
        or RecycleExcessPlayerYaoguang == nil then
        return 0
    end
    if g_EnsureYaoguangExcessScan ~= nil then
        g_EnsureYaoguangExcessScan()
    end
    g_YaoguangRecyclingGuard = 1
    ReconcilePlayerProducedYaoguang(playerIndex)
    local sold = RecycleExcessPlayerYaoguang(playerIndex)
    g_YaoguangRecyclingGuard = 0
    return sold
end

function CheckAllPlayersYaoguangPoolCap()
    if g_YaoguangRecyclingGuard == 1 then
        return 0
    end
    local totalSold = 0
    for playindex = 1, 8, 1 do
        totalSold = totalSold + CheckPlayerYaoguangPoolCap(playindex)
    end
    return totalSold
end

-- 兜底周期扫描：只在真的超额时才动钱、才播报，正常对局不会触发。
g_YaoguangExcessScanStarted = false

function g_EnsureYaoguangExcessScan()
    if g_YaoguangExcessScanStarted then
        return
    end
    if SchedulerModule == nil or SchedulerModule.call_every_x_frame == nil then
        return
    end
    g_YaoguangExcessScanStarted = true
    SchedulerModule.call_every_x_frame(RecycleAllExcessPlayerYaoguang, 15 * 10, nil)
end

g_EnsureYaoguangExcessScan()

-- ===== 单位上限模式（房主在「更多选项 → 单位上限」里选，0 = 无数量限制）=====
g_UnitCapMode = g_UnitCapMode or 0
g_UnitCapExcessDefaultPrice = 500
g_UnitCapPriceCache = nil
g_UnitCapScanStarted = false

function GetUnitCapLimit()
    local mode = tonumber(g_UnitCapMode) or 0
    if mode <= 0 then
        return 0
    end
    return mode
end

-- 池内单位类型的回收单价：一次性把三张回收表（4 阵营 × 4 兵种 + 箱子表）拍平成 type → Money，
-- 之后 O(1) 查表；查不到的按 500 兜底。
function EnsureUnitCapPriceCache()
    if g_UnitCapPriceCache ~= nil then
        return g_UnitCapPriceCache
    end
    if g_RecycleBtnsMapByFaction == nil then
        return {}
    end
    local cache = {}
    for faction = 1, 4, 1 do
        local byCategory = g_RecycleBtnsMapByFaction[faction]
        if byCategory ~= nil then
            for category = 1, 4, 1 do
                local list = byCategory[category]
                if list ~= nil then
                    for i = 1, getn(list), 1 do
                        if list[i] ~= nil and list[i].Type ~= nil and cache[list[i].Type] == nil then
                            cache[list[i].Type] = tonumber(list[i].Money) or g_UnitCapExcessDefaultPrice
                        end
                    end
                end
            end
        end
    end
    if g_CrateUnits ~= nil then
        for category = 1, 4, 1 do
            local list = g_CrateUnits[category]
            if list ~= nil then
                for i = 1, getn(list), 1 do
                    if list[i] ~= nil and list[i].Type ~= nil and cache[list[i].Type] == nil then
                        cache[list[i].Type] = tonumber(list[i].Money) or g_UnitCapExcessDefaultPrice
                    end
                end
            end
        end
    end
    g_UnitCapPriceCache = cache
    return cache
end

function GetUnitPoolUnitPrice(unitType)
    if unitType == nil then
        return g_UnitCapExcessDefaultPrice
    end
    local cache = EnsureUnitCapPriceCache()
    return tonumber(cache[unitType]) or g_UnitCapExcessDefaultPrice
end


g_LocalizedCountersApplied = 0

function EnsureLocalizedMapTexts()
    if g_LocalizedCountersApplied ~= 0 then
        return
    end
    if TextDoActionLocalized == nil then
        return
    end
    g_LocalizedCountersApplied = 1
    TextDoActionLocalized("DISPLAY_COUNTER", "POWERLIMNIT", "SCRIPT: POWERLIMIT")
    TextDoActionLocalized("DISPLAY_COUNTER", "POWERLIMNITCELESTIAL", "SCRIPT:POWERLIMNITCELESTIAL")
    TextDoActionLocalized("DISPLAY_COUNTER", "lvc", "SCRIPT:Round")
    TextDoActionLocalized("NAMED_SHOW_INFOBOX", "HOME", "SCRIPT:learn", "0", "")
end

-- 刷新计分板标题里的「单位上限」显示（房主改设置后立刻生效）
function UpdateUnitCapHud(playerIndex, force)
    EnsureLocalizedMapTexts()
    if boardact ~= nil then
        boardact()
    end
end

function UpdateUnitCapHudAll(force)
    EnsureLocalizedMapTexts()
    if boardact ~= nil then
        boardact()
    end
end

-- 把玩家单位池压回上限（每人固定值，见 g_UnitCapMode）。返回 回收数, 返还金额。
-- 这一批不够补平（池子本来就超了 / 批里的槽位已被摇光回收卖掉）再从**整池随机**补齐。
function TrimPlayerUnitPoolToCap(playerIndex, batchIndexes, batchCount)
    local cap = GetUnitCapLimit()
    if cap <= 0 then
        return 0, 0
    end
    if playerIndex == nil or UNITCOUNT == nil or UNITCOUNT[playerIndex] == nil then
        return 0, 0
    end
    local total = 0
    if ANYUNITCOUNT ~= nil then
        total = tonumber(ANYUNITCOUNT[playerIndex]) or 0
    end
    local excess = total - cap
    if excess <= 0 then
        return 0, 0
    end
    local removed = 0
    local money = 0
    local rate = 1
    if GetRecycleRate ~= nil then
        rate = tonumber(GetRecycleRate(playerIndex)) or 1
    end

    -- 候选表：先只装这一批的槽位（同兵种会有重复项），卖空一个就剔掉一个。
    local pending = {}
    local pendingCount = 0
    local batchSize = tonumber(batchCount) or 0
    if batchIndexes ~= nil then
        for k = 1, batchSize, 1 do
            local slotIndex = batchIndexes[k]
            local slotCount = nil
            if slotIndex ~= nil then
                slotCount = UNITCOUNT[playerIndex][slotIndex]
            end
            if slotCount ~= nil and slotCount > 0 then
                pendingCount = pendingCount + 1
                pending[pendingCount] = slotIndex
            end
        end
    end
    -- 这批卖光了还不够，就换成整池的候选。
    local pooled = false
    local maxSlot = 0
    if unitcountmax ~= nil then
        maxSlot = unitcountmax
    end
    while removed < excess do
        if pendingCount <= 0 then
            if pooled then
                break
            end
            pooled = true
            for slotIndex = 1, maxSlot, 1 do
                local slotCount = UNITCOUNT[playerIndex][slotIndex]
                if slotCount ~= nil and slotCount > 0 then
                    pendingCount = pendingCount + 1
                    pending[pendingCount] = slotIndex
                end
            end
            if pendingCount <= 0 then
                break
            end
        end
        local pick = floor(GetRandomNumber() * pendingCount) + 1
        if pick < 1 then
            pick = 1
        elseif pick > pendingCount then
            pick = pendingCount
        end
        local slotIndex = pending[pick]
        local slotCount = UNITCOUNT[playerIndex][slotIndex]
        if slotCount ~= nil and slotCount > 0 then
            UNITCOUNT[playerIndex][slotIndex] = slotCount - 1
            removed = removed + 1
            local unitType = nil
            if UNITLIST ~= nil then
                unitType = UNITLIST[slotIndex]
            end
            money = money + GetUnitPoolUnitPrice(unitType) * rate
        end
        if UNITCOUNT[playerIndex][slotIndex] == nil or UNITCOUNT[playerIndex][slotIndex] <= 0 then
            tremove(pending, pick)
            pendingCount = pendingCount - 1
        end
    end

    if removed <= 0 then
        return 0, 0
    end
    if ANYUNITCOUNT ~= nil then
        local leftTotal = total - removed
        if leftTotal < 0 then
            leftTotal = 0
        end
        ANYUNITCOUNT[playerIndex] = leftTotal
    end
    money = floor(money + 0.5)
    local previous = nil
    if SetWorldBuilderThisPlayer ~= nil then
        previous = SetWorldBuilderThisPlayer(1)
    end
    ExecuteAction("PLAYER_GIVE_MONEY", "Player_" .. playerIndex, money)
    if previous ~= nil then
        SetWorldBuilderThisPlayer(previous)
    end
    exAddTextToPublicBoardForPlayer("Player_" .. playerIndex,
        Localization.get("unit_cap.excess.recycled", cap, removed, money), 8)
    -- 摇光生产计数跟池子实有数量对账（被单位上限收掉的那几辆不该再占限造额度）。
    if ReconcilePlayerProducedYaoguang ~= nil then
        ReconcilePlayerProducedYaoguang(playerIndex)
    end
    UpdateUnitCapHud(playerIndex, true)
    return removed, money
end

function TrimAllPlayersUnitPoolToCap()
    if GetUnitCapLimit() <= 0 then
        return
    end
    for playerIndex = 1, 8, 1 do
        TrimPlayerUnitPoolToCap(playerIndex, nil, 0)
    end
end

-- 单位上限不生效时也要刷，否则「最大电厂数量」会一直停在开局那个 0。
function g_UnitCapPeriodicTick()
    TrimAllPlayersUnitPoolToCap()
    UpdateUnitCapHudAll()
end

-- 每 150 帧（≈10 秒）扫一遍 8 个玩家，任何没挂到触发点的入池路径最迟这里收掉。
function g_EnsureUnitCapScan()
    if g_UnitCapScanStarted then
        return
    end
    if SchedulerModule == nil or SchedulerModule.call_every_x_frame == nil then
        return
    end
    g_UnitCapScanStarted = true
    SchedulerModule.call_every_x_frame(g_UnitCapPeriodicTick, 15 * 10, nil)
end

function LIMITYAOGUANG()
    g_EnsureYaoguangExcessScan()
    -- 先清掉箱子 / 十连 / 重组器塞进池子的超额摇光，再按池子现算额度开关按钮。
    if RecycleAllExcessPlayerYaoguang ~= nil then
        RecycleAllExcessPlayerYaoguang()
    end
    for playindex = 1, 8, 1 do
        ReconcilePlayerProducedYaoguang(playindex)
        local remainingQuota = GetPlayerYaoguangRemainingProductionQuota(playindex)
        local playerName = "Player_" .. playindex
        if remainingQuota <= 0 and FLAGENYAOGUANG[playindex] == 1 then
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "CelestialAdvanceAircraftTech4", 0)
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "CelestialAdvanceAircraftTech4_Enhanced", 0)
            FLAGENYAOGUANG[playindex] = 0
            if RescueBlockedProductions_DoRescue then
                local blocked = {}
                blocked[tostring(FastHash("CelestialAdvanceAircraftTech4"))] = true
                blocked[tostring(FastHash("CelestialAdvanceAircraftTech4_Enhanced"))] = true
                RescueBlockedProductions_DoRescue(playerName, blocked)
            end
        elseif remainingQuota > 0 and FLAGENYAOGUANG[playindex] == 0 then
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "CelestialAdvanceAircraftTech4", 1)
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "CelestialAdvanceAircraftTech4_Enhanced", 1)
            FLAGENYAOGUANG[playindex] = 1
        end
    end
end

function GetPlayerGuardianTankCount(playindex)
    local savedCount = 0
    if g_UnitNameToUnitIndex ~= nil and UNITCOUNT ~= nil then
        local unitIndex = g_UnitNameToUnitIndex["AlliedAntiVehicleVehicleTech1"]
        if unitIndex ~= nil and UNITCOUNT[playindex] ~= nil then
            savedCount = tonumber(UNITCOUNT[playindex][unitIndex]) or 0
        end
    end
    local units, pendingCount = ObjectFindObjects(P[playindex], nil, FilterPlayerGuardianTank)
    pendingCount = tonumber(pendingCount) or 0
    return savedCount + pendingCount
end

function LIMITGUARDIANTANK()
    for playindex = 1, 8, 1 do
        local count = GetPlayerGuardianTankCount(playindex)
        local playerName = "Player_" .. playindex
        if count >= GUARDIAN_TANK_LIMIT and FLAGENGUARDIANTANK[playindex] == 1 then
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "AlliedAntiVehicleVehicleTech1", 0)
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "AlliedAntiVehicleVehicleTech1_Enhanced", 0)
            FLAGENGUARDIANTANK[playindex] = 0
            if RescueBlockedProductions_DoRescue then
                local blocked = {}
                blocked[tostring(FastHash("AlliedAntiVehicleVehicleTech1"))] = true
                blocked[tostring(FastHash("AlliedAntiVehicleVehicleTech1_Enhanced"))] = true
                RescueBlockedProductions_DoRescue(playerName, blocked)
            end
        elseif count < GUARDIAN_TANK_LIMIT and FLAGENGUARDIANTANK[playindex] == 0 then
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "AlliedAntiVehicleVehicleTech1", 1)
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "AlliedAntiVehicleVehicleTech1_Enhanced", 1)
            FLAGENGUARDIANTANK[playindex] = 1
        end
    end
end

-- ===== 玩家退出/死亡后的小电份额转交 =====
-- 份额与“开局存在的玩家席位”挂钩，不与 MCV/额外基地挂钩；
-- 每个席位一份 = LIMITPOWERC + 1（全局统一按非神州电厂基础）。
function GetPowerSlotSideIndex(playerIndex)
    if playerIndex ~= nil and g_IsDevilSeat(playerIndex) then
        return 7
    end
    return 8
end

function IsValidPowerSlotPlayerIndex(playerIndex)
    return playerIndex ~= nil and playerIndex >= 1 and playerIndex <= 8
end

-- 一个席位的份额：非神州 = LIMITPOWERC + 1（预设 1 座 + 可再建 LIMITPOWERC 座）；
-- 神州 = LIMITPOWERC（神州小电给钱更多，基础额度天生少一个，固有设计）。
function GetPowerSeatShare(seatIndex)
    if seatIndex ~= nil and g_PlayerSide ~= nil and g_PlayerSide[seatIndex] ~= nil then
        if g_PlayerSide[seatIndex] == 4 then
            return LIMITPOWERC
        end
        return LIMITPOWERC + 1
    end
    -- 阵营表还没就绪时按老判定：名下有非神州电厂/电厂蛋才算非神州席位。
    if P ~= nil and seatIndex ~= nil and P[seatIndex] ~= nil then
        local plants, plantCount = ObjectFindObjects(P[seatIndex], nil, FilterPowerPlantOrEggNotCelestial)
        if plantCount > 0 then
            return LIMITPOWERC + 1
        end
    end
    return LIMITPOWERC
end

-- 真实小电上限：把该玩家实际控制的每个席位的份额加起来（继承后跟着控制器走）。
-- 购买科技界面用它显示，显示值与实际限额永远同源。
function GetPlayerPowerPlantLimit(playerIndex)
    local limit = 0
    if g_PowerSlotPresent ~= nil and g_PowerSlotController ~= nil then
        for slotIndex = 1, 8, 1 do
            if g_PowerSlotPresent[slotIndex] == 1
                and g_PowerSlotController[slotIndex] == playerIndex then
                limit = limit + GetPowerSeatShare(slotIndex)
            end
        end
    end
    if limit < 1 then
        limit = GetPowerSeatShare(playerIndex)
    end
    return limit
end

-- 界面参照值：第 2 行「己方电厂最大数量」恒按非神州算，第 3 行「己方神州电厂最大数量」
-- 恒按神州算，与查看者是哪一方无关；份数按实际控制的席位算，所以继承后两行会一起变多。
function GetPlayerPowerPlantReferenceLimit(playerIndex, celestial)
    local slotCount = 0
    if g_PowerSlotPresent ~= nil and g_PowerSlotController ~= nil then
        for slotIndex = 1, 8, 1 do
            if g_PowerSlotPresent[slotIndex] == 1
                and g_PowerSlotController[slotIndex] == playerIndex then
                slotCount = slotCount + 1
            end
        end
    end
    if slotCount < 1 then
        slotCount = 1
    end
    if celestial == 1 then
        return slotCount * LIMITPOWERC
    end
    return slotCount * (LIMITPOWERC + 1)
end

-- 东风 DF41 建造上限：固定 1 辆 + 东风速递额外额度。
function GetPlayerDF41BuildLimit(playerIndex)
    local baseLimit = 1
    local extraQuota = 0
    if g_HextechDF41ExtraQuota ~= nil then
        extraQuota = g_HextechDF41ExtraQuota[playerIndex]
        if extraQuota == true then
            extraQuota = 1
        end
        extraQuota = tonumber(extraQuota) or 0
    end
    return baseLimit + extraQuota
end

-- 只把 Player_1..Player_8（8 席）认成有效归属；PlyrCivilian/PlyrCreeps 等返回 nil。
function GetPowerSlotOwnerIndex(unit)
    if unit == nil or not ObjectIsAlive(unit) then
        return nil
    end
    if ObjectPlayerScriptName == nil or g_PlayerNameToIndex == nil then
        return nil
    end
    local ownerName = ObjectPlayerScriptName(unit)
    if ownerName == nil then
        return nil
    end
    return g_PlayerNameToIndex[ownerName]
end

function IsPowerSlotAvailableBeneficiary(candidateIndex, vacatedIndex, sideIndex)
    return IsValidPowerSlotPlayerIndex(candidateIndex)
        and candidateIndex ~= vacatedIndex
        and g_PowerSlotPresent[candidateIndex] == 1
        and g_PowerSlotVacated[candidateIndex] ~= 1
        and (g_PlayerSpectator == nil or g_PlayerSpectator[candidateIndex] ~= true)
        and GetPowerSlotSideIndex(candidateIndex) == sideIndex
end

function AddPowerSnapshotId(ids, seen, obj)
    if obj == nil or not ObjectIsAlive(obj) then
        return
    end
    local objectId = ObjectGetId(obj)
    if seen[objectId] ~= nil then
        return
    end
    seen[objectId] = 1
    local instanceId = nil
    if exObjectGetInstanceId ~= nil then
        instanceId = exObjectGetInstanceId(objectId)
    end
    tinsert(ids, { Id = objectId, InstanceId = instanceId })
end

-- 只快照指定玩家当前拥有的建筑/电厂；merge=true 时保留退出前的旧条目。
function SnapshotPowerPlayerStructures(playerIndex, merge)
    if playerIndex == nil or g_PowerSlotPresent[playerIndex] ~= 1
        or g_PowerSlotVacated[playerIndex] == 1 then
        return
    end
    local ids = {}
    local seen = {}
    local oldIds = g_PowerPlayerStructureIds[playerIndex]
    if merge and oldIds ~= nil then
        for i = 1, getn(oldIds), 1 do
            local entry = oldIds[i]
            if seen[entry.Id] == nil then
                seen[entry.Id] = 1
                tinsert(ids, entry)
            end
        end
    end
    if CopyPlayerRegisteredObjectSet ~= nil then
        local previous = nil
        if SetWorldBuilderThisPlayer ~= nil then
            previous = SetWorldBuilderThisPlayer(1)
        end
        local structures, count = CopyPlayerRegisteredObjectSet(
            "Player_" .. playerIndex, "STRUCTURES")
        if previous ~= nil then
            SetWorldBuilderThisPlayer(previous)
        end
        if structures ~= nil then
            for i = 1, count, 1 do
                AddPowerSnapshotId(ids, seen, structures[i])
            end
        end
    end
    -- 只有 P[i] 仍归原玩家时才按电厂过滤器补；否则会扫到继承者的电厂。
    if P ~= nil and P[playerIndex] ~= nil and ObjectIsAlive(P[playerIndex])
        and GetPowerSlotOwnerIndex(P[playerIndex]) == playerIndex then
        local plants, plantCount = ObjectFindObjects(
            P[playerIndex], nil, FilterAnyPowerPlantOrEgg)
        if plants ~= nil then
            for i = 1, plantCount, 1 do
                AddPowerSnapshotId(ids, seen, plants[i])
            end
        end
    end
    g_PowerPlayerStructureIds[playerIndex] = ids
end

function InitPowerSlotTransfers()
    if g_PowerSlotInitialized == 1 then
        return
    end
    if P == nil or g_PlayerNameToIndex == nil then
        return
    end
    for slotIndex = 1, 8, 1 do
        g_PowerSlotPresent[slotIndex] = 0
        g_PowerSlotController[slotIndex] = nil
        g_PowerSlotVacated[slotIndex] = 0
        g_PowerPlayerStructureIds[slotIndex] = {}
        g_PowerSlotDeathPending[slotIndex] = nil
        g_PowerSlotDeathScheduled[slotIndex] = nil
        -- P[i] 只在开局有对应玩家时存在；空位从开局就不参与份额。
        if P[slotIndex] ~= nil then
            g_PowerSlotPresent[slotIndex] = 1
            g_PowerSlotController[slotIndex] = slotIndex
        end
    end
    g_PowerSlotInitialized = 1
end

-- 把退出者当时控制的所有席位（含之前继承来的）一起交给新继承者。
function AssignPowerSlotController(vacatedIndex, beneficiaryIndex)
    for slotIndex = 1, 8, 1 do
        if g_PowerSlotController[slotIndex] == vacatedIndex then
            g_PowerSlotController[slotIndex] = beneficiaryIndex
        end
    end
    g_PowerSlotVacated[vacatedIndex] = 1
    g_PowerPlayerStructureIds[vacatedIndex] = {}
    g_PowerSlotDeathPending[vacatedIndex] = nil
    g_PowerSlotDeathScheduled[vacatedIndex] = nil
end

-- 资产被销毁或找不到继承者：这些席位不再贡献上限。
function ClearPowerSlotController(vacatedIndex)
    for slotIndex = 1, 8, 1 do
        if g_PowerSlotController[slotIndex] == vacatedIndex then
            g_PowerSlotController[slotIndex] = nil
        end
    end
    g_PowerSlotVacated[vacatedIndex] = 1
    g_PowerPlayerStructureIds[vacatedIndex] = {}
    g_PowerSlotDeathPending[vacatedIndex] = nil
    g_PowerSlotDeathScheduled[vacatedIndex] = nil
end

function FindPowerSlotBeneficiary(vacatedIndex)
    local sideIndex = GetPowerSlotSideIndex(vacatedIndex)

    -- 1. P[i] 当前归属
    if P ~= nil then
        local ownerIndex = GetPowerSlotOwnerIndex(P[vacatedIndex])
        if IsPowerSlotAvailableBeneficiary(ownerIndex, vacatedIndex, sideIndex) then
            return ownerIndex
        end
    end

    -- 2. wan[i] 当前归属
    if GetObjectByScriptName ~= nil then
        local wan = GetObjectByScriptName("wan" .. vacatedIndex)
        local ownerIndex = GetPowerSlotOwnerIndex(wan)
        if IsPowerSlotAvailableBeneficiary(ownerIndex, vacatedIndex, sideIndex) then
            return ownerIndex
        end
    end

    -- 3. 退出前建筑快照：这些建筑现在归谁，取数量最多的同侧玩家
    local snapshot = g_PowerPlayerStructureIds[vacatedIndex]
    if snapshot ~= nil and getn(snapshot) > 0 then
        local tally = {}
        for i = 1, getn(snapshot), 1 do
            local entry = snapshot[i]
            local obj = nil
            if GetObjectById ~= nil then
                obj = GetObjectById(entry.Id)
            end
            if obj ~= nil and ObjectIsAlive(obj) then
                local instanceMatches = true
                if entry.InstanceId ~= nil and exObjectGetInstanceId ~= nil then
                    instanceMatches = exObjectGetInstanceId(entry.Id) == entry.InstanceId
                end
                if instanceMatches then
                    local ownerIndex = GetPowerSlotOwnerIndex(obj)
                    if IsPowerSlotAvailableBeneficiary(ownerIndex, vacatedIndex, sideIndex) then
                        tally[ownerIndex] = (tally[ownerIndex] or 0) + 1
                    end
                end
            end
        end
        local bestIndex = nil
        local bestCount = 0
        for candidate = 1, 8, 1 do
            local candidateCount = tally[candidate] or 0
            if candidateCount > bestCount then
                bestCount = candidateCount
                bestIndex = candidate
            end
        end
        if bestIndex ~= nil then
            return bestIndex
        end
    end

    -- 4. 同侧只剩一名尚未退出的队友时，直接交给他
    local teammateCount = 0
    local lastTeammateIndex = nil
    for candidate = 1, 8, 1 do
        if candidate ~= vacatedIndex
            and GetPowerSlotSideIndex(candidate) == sideIndex
            and g_PowerSlotPresent[candidate] == 1
            and g_PowerSlotVacated[candidate] ~= 1 then
            teammateCount = teammateCount + 1
            lastTeammateIndex = candidate
        end
    end
    if teammateCount == 1 then
        return lastTeammateIndex
    end

    return nil
end

-- ===== 退出玩家资产转交：只在该席位第一次判定退出时执行一次 =====
function TransferRuneCountArray(sourceTable, fromIndex, toIndex)
    if sourceTable == nil then
        return
    end
    local fromValues = sourceTable[fromIndex]
    if fromValues == nil then
        return
    end
    local toValues = sourceTable[toIndex]
    if toValues == nil then
        toValues = {}
        sourceTable[toIndex] = toValues
    end
    for i = 1, getn(fromValues), 1 do
        toValues[i] = (toValues[i] or 0) + (fromValues[i] or 0)
        fromValues[i] = 0
    end
end

function TransferRuneNamedCounts(sourceTable, fromIndex, toIndex)
    if sourceTable == nil then
        return
    end
    local fromValues = sourceTable[fromIndex]
    if fromValues == nil then
        return
    end
    local toValues = sourceTable[toIndex]
    if toValues == nil then
        toValues = {}
        sourceTable[toIndex] = toValues
    end
    for key, value in fromValues do
        if type(value) == "number" then
            toValues[key] = (toValues[key] or 0) + value
            fromValues[key] = 0
        end
    end
end

function ZeroPlayerUnitPools(fromIndex)
    if UNITCOUNT == nil or UNITCOUNT[fromIndex] == nil then
        return
    end
    local maxUnitIndex = 200
    if unitcountmax ~= nil then
        maxUnitIndex = unitcountmax
    end
    for unitIndex = 1, maxUnitIndex, 1 do
        UNITCOUNT[fromIndex][unitIndex] = 0
        if CRATEUNITCOUNT ~= nil and CRATEUNITCOUNT[fromIndex] ~= nil then
            CRATEUNITCOUNT[fromIndex][unitIndex] = 0
        end
    end
    if g_PlayerProducedYaoguangCount ~= nil then
        g_PlayerProducedYaoguangCount[fromIndex] = 0
    end
    if g_PlayerGrantedYaoguangCount ~= nil then
        g_PlayerGrantedYaoguangCount[fromIndex] = 0
    end
    if ANYUNITCOUNT ~= nil then
        ANYUNITCOUNT[fromIndex] = 0
    end
    if g_HextechDF41ExtraQuota ~= nil then
        g_HextechDF41ExtraQuota[fromIndex] = nil
    end
    if PureDrawClearQuotaOnRemoval ~= nil then
        PureDrawClearQuotaOnRemoval(fromIndex)
    elseif g_PureDrawQuota ~= nil then
        g_PureDrawQuota[fromIndex] = 0
        if g_PureDrawQuotaCap ~= nil then
            g_PureDrawQuotaCap[fromIndex] = 0
        end
    end
end

function IsPlayerSpectating(playerIndex)
    if g_PlayerSpectator == nil or playerIndex == nil then
        return false
    end
    return g_PlayerSpectator[playerIndex] == true
end

function g_DisableSpectatorSpecialPowers(playerIndex)
    if g_SpectatorDisabledSpecialPowers == nil then
        return
    end
    local playerName = "Player_" .. playerIndex
    for i = 1, getn(g_SpectatorDisabledSpecialPowers), 1 do
        ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
            g_SpectatorDisabledSpecialPowers[i], "Disabled")
    end
end

g_SpectatorSpecialPowerNextFrame = g_SpectatorSpecialPowerNextFrame or 0
function g_TickSpectatorSpecialPowers()
    local frame = GetFrame()
    if frame < g_SpectatorSpecialPowerNextFrame then
        return
    end
    g_SpectatorSpecialPowerNextFrame = frame + 15
    if g_PlayerSpectator == nil then
        return
    end
    for playerIndex = 1, 8, 1 do
        if g_PlayerSpectator[playerIndex] == true then
            g_DisableSpectatorSpecialPowers(playerIndex)
        end
    end
end

function TransferPowerSlotControllerOnly(fromIndex, toIndex)
    if g_PowerSlotController ~= nil then
        for slotIndex = 1, 8, 1 do
            if g_PowerSlotController[slotIndex] == fromIndex then
                g_PowerSlotController[slotIndex] = toIndex
            end
        end
    end
    if g_PowerPlayerStructureIds ~= nil then
        g_PowerPlayerStructureIds[fromIndex] = {}
    end
    if g_PowerSlotDeathPending ~= nil then
        g_PowerSlotDeathPending[fromIndex] = nil
    end
    if g_PowerSlotDeathScheduled ~= nil then
        g_PowerSlotDeathScheduled[fromIndex] = nil
    end
end

function TransferPlayerObjectsForSpectate(fromIndex, toIndex)
    if P == nil or CopyPlayerRegisteredObjectSet == nil then
        return false
    end
    local fromName = "Player_" .. fromIndex
    local toName = "Player_" .. toIndex
    local toTeam = format("Player_%d/teamPlayer_%d", toIndex, toIndex)
    local anchor = P[fromIndex]
    local skipIds = {}
    if anchor ~= nil then
        skipIds[ObjectGetId(anchor)] = true
    end
    -- Px / PlayerSpellBook / BOMB / wan / angel / devil 是玩家身份或技能锚点，
    -- 不是可继承的建筑/单位资产：转走会把玩家判死或把技能按钮带过去。
    if g_PlayerSpellBookId ~= nil and g_PlayerSpellBookId[fromIndex] ~= nil then
        skipIds[g_PlayerSpellBookId[fromIndex]] = true
    end
    if BOMBID ~= nil and BOMBID[fromIndex] ~= nil then
        skipIds[BOMBID[fromIndex]] = true
    end
    local markerNames = { "wan", "angel", "devil" }
    for markerIndex = 1, 3, 1 do
        local marker = GetObjectByScriptName(markerNames[markerIndex] .. fromIndex)
        if marker ~= nil then
            skipIds[ObjectGetId(marker)] = true
        end
    end
    local previous = SetWorldBuilderThisPlayer(1)
    local structures = CopyPlayerRegisteredObjectSet(fromName, "STRUCTURES")
    local units = CopyPlayerRegisteredObjectSet(fromName, "UNITS")
    SetWorldBuilderThisPlayer(previous)
    if structures ~= nil then
        for i = 1, getn(structures), 1 do
            local unit = structures[i]
            if unit ~= nil and ObjectIsAlive(unit)
                and skipIds[ObjectGetId(unit)] ~= true then
                ExecuteAction("NAMED_TRANSFER_OWNERSHIP_PLAYER", unit, toName)
                ExecuteAction("UNIT_SET_TEAM", unit, toTeam)
            end
        end
    end
    if units ~= nil then
        for i = 1, getn(units), 1 do
            local unit = units[i]
            if unit ~= nil and ObjectIsAlive(unit)
                and skipIds[ObjectGetId(unit)] ~= true then
                ExecuteAction("NAMED_TRANSFER_OWNERSHIP_PLAYER", unit, toName)
                ExecuteAction("UNIT_SET_TEAM", unit, toTeam)
            end
        end
    end
    return true
end

function TransferPlayerStateForSpectate(fromIndex, toIndex)
    if fromIndex == nil or toIndex == nil or fromIndex == toIndex then
        return false
    end
    if g_PlayerSpectator ~= nil and g_PlayerSpectator[fromIndex] == true then
        return false
    end
    if g_PowerSlotVacated ~= nil and g_PowerSlotVacated[fromIndex] == 1 then
        return false
    end
    if P == nil or P[fromIndex] == nil or not ObjectIsAlive(P[fromIndex])
        or P[toIndex] == nil or not ObjectIsAlive(P[toIndex]) then
        return false
    end
    if g_AutoTransferOff ~= nil then
        g_AutoTransferOff(fromIndex, "manual")
    end
    local fromName = "Player_" .. fromIndex
    local toName = "Player_" .. toIndex
    local money = tonumber(exPlayerGetCurrentMoney(fromName)) or 0
    g_PlayerSpectator[fromIndex] = true
    TransferPlayerObjectsForSpectate(fromIndex, toIndex)
    TransferPowerSlotControllerOnly(fromIndex, toIndex)
    TransferPlayerRuneState(fromIndex, toIndex)
    if PureDrawTransferQuota ~= nil then
        PureDrawTransferQuota(fromIndex, toIndex)
    end
    if money ~= 0 then
        local previous = SetWorldBuilderThisPlayer(1)
        ExecuteAction("PLAYER_GIVE_MONEY", fromName, -money)
        ExecuteAction("PLAYER_GIVE_MONEY", toName, money)
        SetWorldBuilderThisPlayer(previous)
    end
    ExecuteAction("PLAYER_DISABLE_BASE_CONSTRUCTION", fromName)
    ExecuteAction("PLAYER_DISABLE_UNIT_CONSTRUCTION", fromName)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", fromName,
        "SpecialPower_LuckyUnitCrate", "Disabled")
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", fromName,
        "SpecialPower_LuckyUnitCrateX10", "Disabled")
    ObjectSetObjectStatus(P[fromIndex], "UNSELECTABLE")
    g_DisableSpectatorSpecialPowers(fromIndex)
    return true
end

function TransferPlayerRuneState(fromIndex, toIndex)
    if HextechRune == nil then
        return
    end
    if HextechRune.TransferPlayerSlotRunes ~= nil then
        HextechRune:TransferPlayerSlotRunes(fromIndex, toIndex)
    end
    -- 各符文自带的按玩家台账：能加的加，能搬的搬。
    if g_HextechRecycleBonus ~= nil then
        g_HextechRecycleBonus[toIndex] = (g_HextechRecycleBonus[toIndex] or 0)
            + (g_HextechRecycleBonus[fromIndex] or 0)
        g_HextechRecycleBonus[fromIndex] = 0
    end
    if g_HextechOblivionBombCharges ~= nil then
        g_HextechOblivionBombCharges[toIndex] =
            (g_HextechOblivionBombCharges[toIndex] or 0)
            + (g_HextechOblivionBombCharges[fromIndex] or 0)
        g_HextechOblivionBombCharges[fromIndex] = 0
        if HextechRune.RefreshOblivionBombHint ~= nil then
            HextechRune:RefreshOblivionBombHint(toIndex)
        end
    end
    if g_HextechIlBeaconCharges ~= nil then
        g_HextechIlBeaconCharges[toIndex] =
            (g_HextechIlBeaconCharges[toIndex] or 0)
            + (g_HextechIlBeaconCharges[fromIndex] or 0)
        g_HextechIlBeaconCharges[fromIndex] = 0
        -- 冷却跟着一起搬：谁手上有次数听谁的。
        if g_HextechIlBeaconCooldown ~= nil then
            g_HextechIlBeaconCooldown[toIndex] =
                g_HextechIlBeaconCooldown[fromIndex] or 0
            g_HextechIlBeaconCooldown[fromIndex] = 0
        end
        if HextechRune.RefreshIlBeaconHint ~= nil then
            HextechRune:RefreshIlBeaconHint(toIndex)
        end
    end
    if HextechRune.TransferChronoRaidCooldown ~= nil then
        HextechRune:TransferChronoRaidCooldown(fromIndex, toIndex)
    end
    if g_HextechOilDerrickSerial ~= nil then
        g_HextechOilDerrickSerial[toIndex] =
            (g_HextechOilDerrickSerial[toIndex] or 0)
            + (g_HextechOilDerrickSerial[fromIndex] or 0)
        g_HextechOilDerrickSerial[fromIndex] = 0
    end
    if g_HextechTowerDefenseExpert ~= nil and g_HextechTowerDefenseExpert[fromIndex] then
        g_HextechTowerDefenseExpert[toIndex] = true
        g_HextechTowerDefenseExpert[fromIndex] = false
    end
    if g_HextechBuyTwoGetOne ~= nil and g_HextechBuyTwoGetOne[fromIndex] ~= nil then
        if g_HextechBuyTwoGetOne[toIndex] == nil then
            g_HextechBuyTwoGetOne[toIndex] = {}
        end
        local fromStates = g_HextechBuyTwoGetOne[fromIndex]
        local toStates = g_HextechBuyTwoGetOne[toIndex]
        for i = 1, getn(fromStates), 1 do
            tinsert(toStates, fromStates[i])
        end
        g_HextechBuyTwoGetOne[fromIndex] = nil
    end
    if HextechRune.WarEfficiencyPending ~= nil then
        TransferRuneCountArray(HextechRune.WarEfficiencyPending, fromIndex, toIndex)
    end
    if HextechRune.WarEfficiencyActive ~= nil then
        TransferRuneCountArray(HextechRune.WarEfficiencyActive, fromIndex, toIndex)
    end
    if HextechRune.WarEfficiencyApplied ~= nil
        and HextechRune.WarEfficiencyApplied[fromIndex] ~= nil then
        if HextechRune.WarEfficiencyApplied[toIndex] == nil then
            HextechRune.WarEfficiencyApplied[toIndex] = {}
        end
        local fromApplied = HextechRune.WarEfficiencyApplied[fromIndex]
        local toApplied = HextechRune.WarEfficiencyApplied[toIndex]
        for unitType, appliedUnits in fromApplied do
            if toApplied[unitType] == nil then
                toApplied[unitType] = {}
            end
            for objectId, applied in appliedUnits do
                toApplied[unitType][objectId] = applied
            end
        end
        HextechRune.WarEfficiencyApplied[fromIndex] = nil
    end
    if HextechRune.AscensionStacks ~= nil then
        HextechRune.AscensionStacks[toIndex] =
            (HextechRune.AscensionStacks[toIndex] or 0)
            + (HextechRune.AscensionStacks[fromIndex] or 0)
        HextechRune.AscensionStacks[fromIndex] = nil
    end
    if HextechRune.AscensionBonusCounts ~= nil then
        TransferRuneNamedCounts(HextechRune.AscensionBonusCounts, fromIndex, toIndex)
    end
    if HextechRune.UltimateCreatureStates ~= nil then
        if HextechRune.UltimateCreatureStates[toIndex] == nil then
            HextechRune.UltimateCreatureStates[toIndex] =
                HextechRune.UltimateCreatureStates[fromIndex]
        end
        HextechRune.UltimateCreatureStates[fromIndex] = nil
    end
    if HextechRune.RoundSlots ~= nil then
        if HextechRune.RoundSlots[toIndex] == nil then
            HextechRune.RoundSlots[toIndex] = HextechRune.RoundSlots[fromIndex]
        end
        HextechRune.RoundSlots[fromIndex] = nil
    end
    if HextechRune.FiveThunderState ~= nil
        and HextechRune.FiveThunderState[fromIndex] ~= nil then
        if HextechRune.FiveThunderState[toIndex] == nil then
            HextechRune.FiveThunderState[toIndex] = HextechRune.FiveThunderState[fromIndex]
        end
        HextechRune.FiveThunderState[fromIndex] = nil
    end
    -- 继承来的替换型符文也要作用到继承者的登神 / 买二送一目标上。
    if HextechRune.RemapReplacedRuneTargets ~= nil then
        HextechRune:RemapReplacedRuneTargets(toIndex)
    end
end

function ClearPlayerRuneState(fromIndex)
    if HextechRune == nil then
        return
    end
    if HextechRune.ClearPlayerSlotRunes ~= nil then
        HextechRune:ClearPlayerSlotRunes(fromIndex)
    end
    if g_HextechRecycleBonus ~= nil then
        g_HextechRecycleBonus[fromIndex] = 0
    end
    if g_HextechOblivionBombCharges ~= nil then
        g_HextechOblivionBombCharges[fromIndex] = 0
    end
    if g_HextechIlBeaconCharges ~= nil then
        g_HextechIlBeaconCharges[fromIndex] = 0
        if g_HextechIlBeaconCooldown ~= nil then
            g_HextechIlBeaconCooldown[fromIndex] = 0
        end
        if HextechRune.RefreshIlBeaconHint ~= nil then
            HextechRune:RefreshIlBeaconHint(fromIndex)
        end
    end
    if g_HextechUltimateRefreshCount ~= nil then
        g_HextechUltimateRefreshCount[fromIndex] = 0
    end
    if g_HextechBuyTwoGetOne ~= nil then
        g_HextechBuyTwoGetOne[fromIndex] = nil
    end
    if HextechRune.WarEfficiencyPending ~= nil then
        HextechRune.WarEfficiencyPending[fromIndex] = nil
        HextechRune.WarEfficiencyActive[fromIndex] = nil
        HextechRune.WarEfficiencyApplied[fromIndex] = nil
    end
    if HextechRune.AscensionStacks ~= nil then
        HextechRune.AscensionStacks[fromIndex] = nil
        HextechRune.AscensionBonusCounts[fromIndex] = nil
    end
    if HextechRune.UltimateCreatureStates ~= nil then
        HextechRune.UltimateCreatureStates[fromIndex] = nil
    end
    if HextechRune.RoundSlots ~= nil then
        HextechRune.RoundSlots[fromIndex] = nil
    end
    if HextechRune.FiveThunderState ~= nil then
        HextechRune.FiveThunderState[fromIndex] = nil
    end
end

function TransferPlayerAssets(vacatedIndex, beneficiaryIndex)
    if g_PowerSlotVacated[vacatedIndex] == 1 then
        return
    end
    if beneficiaryIndex == nil or beneficiaryIndex == vacatedIndex then
        return
    end
    g_PowerSlotVacated[vacatedIndex] = 1
    -- 先保证小电份额一定跟着走；符文随后接管。
    AssignPowerSlotController(vacatedIndex, beneficiaryIndex)
    TransferPlayerRuneState(vacatedIndex, beneficiaryIndex)
    if PureDrawTransferQuota ~= nil then
        PureDrawTransferQuota(vacatedIndex, beneficiaryIndex)
    end
end

function LosePlayerAssets(vacatedIndex)
    if g_PowerSlotVacated[vacatedIndex] == 1 then
        return
    end
    g_PowerSlotVacated[vacatedIndex] = 1
    ClearPowerSlotController(vacatedIndex)
    ZeroPlayerUnitPools(vacatedIndex)
    ClearPlayerRuneState(vacatedIndex)
end

-- 法术书死亡事件：先快照，再隔几秒复查一轮继承者；不做周期扫描。
function OnPlayerSpellBookDied(ownerPlayerName, dyingObjId)
    if g_PowerSlotInitialized ~= 1 then
        InitPowerSlotTransfers()
    end
    if g_PowerSlotInitialized ~= 1 then
        return
    end
    local playerIndex = nil
    if g_PlayerSpellBookId ~= nil and dyingObjId ~= nil then
        for i = 1, 8, 1 do
            if g_PlayerSpellBookId[i] == dyingObjId then
                playerIndex = i
                break
            end
        end
    end
    if playerIndex == nil and ownerPlayerName ~= nil
        and g_PlayerNameToIndex ~= nil then
        playerIndex = g_PlayerNameToIndex[ownerPlayerName]
    end
    if not IsValidPowerSlotPlayerIndex(playerIndex)
        or g_PowerSlotPresent[playerIndex] ~= 1
        or g_PowerSlotVacated[playerIndex] == 1 then
        return
    end
    g_PowerSlotDeathPending[playerIndex] = 1
    -- 死亡当帧先记下建筑/电厂，后面按它们的新归属找继承者。
    SnapshotPowerPlayerStructures(playerIndex, true)
    -- 引擎转交可能是立刻完成的：先试一次，拿到就当场继承。
    local beneficiaryIndex = FindPowerSlotBeneficiary(playerIndex)
    if beneficiaryIndex ~= nil then
        TransferPlayerAssets(playerIndex, beneficiaryIndex)
        return
    end
    -- 没拿到就隔几秒复查一轮；不排周期扫描。
    if g_PowerSlotDeathScheduled[playerIndex] ~= 1 then
        g_PowerSlotDeathScheduled[playerIndex] = 1
        if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
            SchedulerModule.delay_call(ProcessPowerSlotDeath,
                g_PowerDeathRecheckFrames, { playerIndex })
        else
            ProcessPowerSlotDeath(playerIndex)
        end
    end
end

-- 事件后复查：能确定继承者就转交，否则按“无人继承”让资产消失。
function ProcessPowerSlotDeath(playerIndex)
    g_PowerSlotDeathScheduled[playerIndex] = nil
    if g_PowerSlotDeathPending[playerIndex] ~= 1
        or g_PowerSlotVacated[playerIndex] == 1 then
        g_PowerSlotDeathPending[playerIndex] = nil
        return
    end
    local beneficiaryIndex = FindPowerSlotBeneficiary(playerIndex)
    if beneficiaryIndex ~= nil then
        TransferPlayerAssets(playerIndex, beneficiaryIndex)
    else
        LosePlayerAssets(playerIndex)
    end
    g_PowerSlotDeathPending[playerIndex] = nil
end

function LIMITPOWER()
    -- MONEYINI/LIMITACT 的执行顺序早于 UNITCOUNTERINI 时，P 尚未初始化。
    if P == nil then
        return
    end

    InitPowerSlotTransfers()

    for playindex = 1, 8, 1 do
        g_CachedPlayersPowerPlantLimit[playindex] = 0
    end

    if g_PowerSlotInitialized == 1 then
        for slotIndex = 1, 8, 1 do
            if g_PowerSlotPresent[slotIndex] == 1 then
                local controllerIndex = g_PowerSlotController[slotIndex]
                if IsValidPowerSlotPlayerIndex(controllerIndex) then
                    g_CachedPlayersPowerPlantLimit[controllerIndex] =
                        (g_CachedPlayersPowerPlantLimit[controllerIndex] or 0)
                        + GetPowerSeatShare(slotIndex)
                end
            end
        end
    else
        -- P 或 g_PlayerNameToIndex 尚未就绪：先按活着的 P 席位给临时上限，避免开局锁死。
        for playindex = 1, 8, 1 do
            if P[playindex] ~= nil and ObjectIsAlive(P[playindex]) then
                g_CachedPlayersPowerPlantLimit[playindex] = GetPowerSeatShare(playindex)
            end
        end
    end
    for playindex = 1, 8, 1 do
        local currentLimit = g_CachedPlayersPowerPlantLimit[playindex] or 0
        local Power, count = ObjectFindObjects(P[playindex], nil, FilterAnyPowerPlantOrEgg)
        if Power ~= nil then
            if count >= currentLimit and FLAGENPOWER[playindex] == 1 then
                --exMessageAppendToMessageArea("LIMLT")
                ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playindex, "alliedpowerplant", 0)
                ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playindex, "celestialpowerplant", 0)
                ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playindex, "SovietPowerPlant", 0)
                ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playindex, "japanpowerplantegg", 0)
                FLAGENPOWER[playindex] = 0
            elseif count < currentLimit and FLAGENPOWER[playindex] == 0 then
                ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playindex, "alliedpowerplant", 1)
                ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playindex, "celestialpowerplant", 1)
                ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playindex, "SovietPowerPlant", 1)
                ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playindex, "japanpowerplantegg", 1)
                FLAGENPOWER[playindex] = 1
                --exMessageAppendToMessageArea("RE")
            end
        end
    end
    LIMITYAOGUANG()
    -- 单位上限 / 当前数量跟着 g_UnitCapMode 与 ANYUNITCOUNT 走（值没变就不重发文本）。
    UpdateUnitCapHudAll()
    g_EnsureUnitCapScan()
end
