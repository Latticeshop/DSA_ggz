function SpawnNoNavyAmphibiousLand_left()
    local teslaBoatIndex = g_UnitNameToUnitIndex["SovietAntiNavyShipTech1"]
    if teslaBoatIndex ~= nil then
        UNITSPST_left(teslaBoatIndex, teslaBoatIndex, LIGHTVEHSP, LIGHTVEHTEAM, LIGHTVEHATTACK, LIGHTVEHSPCH)
    end
    -- 驱逐舰单独延迟生成，避免其两栖形态异常中断磁暴快艇的生成流程。
    SchedulerModule.delay_call(SpawnNoNavyAssaultDestroyerLand_left, 1, {})
    SchedulerModule.delay_call(SpawnNoNavyAlliedDestroyerLand_left, 1, {})
end

function SpawnNoNavyAmphibiousLand_right()
    local teslaBoatIndex = g_UnitNameToUnitIndex["SovietAntiNavyShipTech1"]
    if teslaBoatIndex ~= nil then
        UNITSPST_right(teslaBoatIndex, teslaBoatIndex, LIGHTVEHSP, LIGHTVEHTEAM, LIGHTVEHATTACK, LIGHTVEHSPCH)
    end
    SchedulerModule.delay_call(SpawnNoNavyAssaultDestroyerLand_right, 1, {})
    SchedulerModule.delay_call(SpawnNoNavyAlliedDestroyerLand_right, 1, {})
end

-- 禁海时突袭驱逐舰按 UNITCOUNT 直接在重装陆地点创建，并直接放进重装进攻队。
function SpawnNoNavyAlliedDestroyerLandForSide(seats, teamIndex, angle)
    local unitIndex = g_UnitNameToUnitIndex["AlliedAntiNavyShipTech1"]
    if unitIndex == nil then
        return
    end
    local spindex = 1
    for _si = 1, getn(seats), 1 do
        local playindex = seats[_si]
        local unitCount = UNITCOUNT[playindex][unitIndex] or 0
        for i = 1, unitCount, 1 do
            g_SpawnUnitAtPoint(HEAVYVEHSP, teamIndex, HEAVYVEHATTACK, spindex,
                "AlliedAntiNavyShipTech1", angle)
            spindex = spindex + 1
            if spindex > 6 then
                spindex = 1
            end
        end
    end
end

function SpawnNoNavyAlliedDestroyerLand_left()
    SpawnNoNavyAlliedDestroyerLandForSide(g_Seat7, 7, 0)
end

function SpawnNoNavyAlliedDestroyerLand_right()
    SpawnNoNavyAlliedDestroyerLandForSide(g_Seat8, 8, 180)
end

function SpawnNoNavyAssaultDestroyerLandForSide(seats, teamIndex, angle)
    local unitIndex = g_UnitNameToUnitIndex["AlliedAntiNavyShipTech3"]
    if unitIndex == nil then
        return
    end

    local spindex = 1
    for _si = 1, getn(seats), 1 do
        local playindex = seats[_si]
        local unitCount = UNITCOUNT[playindex][unitIndex]
        for i = 1, unitCount, 1 do
            -- 使用鬼王/联盟重型坦克的出生坐标和陆军编队，但不强制驻入出口建筑。
            -- 出生点守卫：坏点自动顺延，6 个点全坏才跳过这一只（见 A.90）。
            g_SpawnUnitAtPoint(HEAVYVEHSP, teamIndex, HEAVYVEHTEAM, spindex,
                "AlliedAntiNavyShipTech3", angle)
            spindex = spindex + 1
            if spindex > 6 then
                spindex = 1
            end
        end
    end

    for i = 1, 6, 1 do
        if EvaluateCondition("TEAM_HAS_UNITS", HEAVYVEHTEAM[teamIndex][i]) then
            for levelindex = 1, LEVELUP[teamIndex], 1 do
                ExecuteAction("TEAM_GAIN_LEVEL", HEAVYVEHTEAM[teamIndex][i], 1)
            end
            ExecuteAction("TEAM_MERGE_INTO_TEAM", HEAVYVEHTEAM[teamIndex][i], HEAVYVEHATTACK[teamIndex][i])
        end
    end
end

function SpawnNoNavyAssaultDestroyerLand_left()
    SpawnNoNavyAssaultDestroyerLandForSide(g_Seat7, 7, 0)
end

function SpawnNoNavyAssaultDestroyerLand_right()
    SpawnNoNavyAssaultDestroyerLandForSide(g_Seat8, 8, 180)
end

function SpawnNoNavyAmphibiousLand()
    SpawnNoNavyAmphibiousLand_left()
    SpawnNoNavyAmphibiousLand_right()
end

function SpawnNoNavySeaWingAir_left()
    local unitIndex = g_UnitNameToUnitIndex["JapanAntiAirShip"]
    if unitIndex ~= nil then
        UNITSPAIRST_left(unitIndex, unitIndex, LIGHTVEHSP, AIRTEAM, AIRATTACK, LIGHTVEHSPCH)
    end
end

function SpawnNoNavySeaWingAir_right()
    local unitIndex = g_UnitNameToUnitIndex["JapanAntiAirShip"]
    if unitIndex ~= nil then
        UNITSPAIRST_right(unitIndex, unitIndex, LIGHTVEHSP, AIRTEAM, AIRATTACK, LIGHTVEHSPCH)
    end
end

function SpawnNoNavySeaWingAir()
    SpawnNoNavySeaWingAir_left()
    SpawnNoNavySeaWingAir_right()
end

function SpawnSeaWingFromSeaForSide(seats, teamIndex, angle)
    local unitIndex = g_UnitNameToUnitIndex["JapanAntiAirShip"]
    if unitIndex == nil then
        return
    end
    local spindex = 1
    for _si = 1, getn(seats), 1 do
        local playindex = seats[_si]
        local unitCount = UNITCOUNT[playindex][unitIndex]
        for i = 1, unitCount, 1 do
            g_SpawnUnitAtPoint(AIRSP, teamIndex, SHIPTEAM, spindex,
                "JapanAntiAirShip", angle)
            spindex = spindex + 1
            if spindex > 6 then
                spindex = 1
            end
        end
    end
    if EvaluateCondition("TEAM_HAS_UNITS", SHIPTEAM[teamIndex]) then
        for levelindex = 1, LEVELUP[teamIndex], 1 do
            ExecuteAction("TEAM_GAIN_LEVEL", SHIPTEAM[teamIndex], 1)
        end
        ExecuteAction("TEAM_MERGE_INTO_TEAM", SHIPTEAM[teamIndex], SHIPTEAMATTACK[teamIndex])
    end
end

function SpawnSeaWingFromSea_left()
    SpawnSeaWingFromSeaForSide(g_Seat7, 7, 0)
end

function SpawnSeaWingFromSea_right()
    SpawnSeaWingFromSeaForSide(g_Seat8, 8, 180)
end

------------------------------------------------------------------------------
-- 高移速 / 抢节奏单位的 25 帧延迟批：普通载具/空军批会跳过名单里的单位，
g_FastSpawnDelayUnitNames = {
    "SovietMortarCycle",
    "SovietScoutVehicle",                   -- 恐怖机器人
    "CelestialScoutDrone",                  -- 天眼哨机
    "JapanScoutInfantry",                   -- 爆裂机器人
    "WinterArmyScoutVehicle",               -- 勘察飞轮（新槽 143）
    "SovietAntiAirShip",                    -- 牛蛙战车
    "AlliedAntiAirVehicleTech1",            -- 收尾批 137：多功能步兵战车
    "AlliedAirForceDispatchVehicle",        -- 收尾批 138：空军调度车
    "JapanAntiAirVehicleTech3",             -- 收尾批 139：帝国防空车
    "SovietPineElectronicRadarTruck",       -- 收尾批 140：电子雷达车
}
g_FastSpawnDelayUnitSet = {}
for i = 1, getn(g_FastSpawnDelayUnitNames), 1 do
    g_FastSpawnDelayUnitSet[g_FastSpawnDelayUnitNames[i]] = true
end

-- 步兵出生点在最前线：迅雷天罡 / 百合子改到与飞机护航批相同的 5 秒再出。
g_LateFrontDelayUnitNames = {
    "CelestialAntiInfantryInfantryAdvanced", -- 迅雷天罡
    "JapanCommandoTech1",                   -- 百合子
}
g_LateFrontDelayUnitSet = {}
for i = 1, getn(g_LateFrontDelayUnitNames), 1 do
    g_LateFrontDelayUnitSet[g_LateFrontDelayUnitNames[i]] = true
end

g_MortarCycleDelayFrames = 25     -- 25 帧 ≈ 0.8 秒（30 帧/秒）；调大 = 更晚出发

-- 延迟回调。mode 为 "both" 时左右一起刷（UNITSPST），"left"/"right" 只在补充军队技能里用。
function SpawnDelayedFastUnits(mode)
    if mode == nil then
        mode = "both"
    end
    local spawnST = UNITSPST
    local spawnAir = UNITSPAIRST
    if mode == "left" then
        spawnST = UNITSPST_left
        spawnAir = UNITSPAIRST_left
    elseif mode == "right" then
        spawnST = UNITSPST_right
        spawnAir = UNITSPAIRST_right
    end
    spawnST(step1+1, step2, LIGHTVEHSP, LIGHTVEHTEAM, LIGHTVEHATTACK, LIGHTVEHSPCH, "delayed")
    spawnAir(step3+1, step35, LIGHTVEHSP, AIRTEAM, AIRATTACK, LIGHTVEHSPCH, "delayed")
    spawnST(step5+1, unitcountmax, LIGHTVEHSP, LIGHTVEHTEAM, LIGHTVEHATTACK, LIGHTVEHSPCH, "delayed")
end

-- 前线步兵（迅雷天罡 / 百合子）的 5 秒延迟批：出生点仍用 INFANTSP，只改出场时间。
function SpawnLateFrontDelayUnits(mode)
    if mode == nil then
        mode = "both"
    end
    local spawnST = UNITSPST
    if mode == "left" then
        spawnST = UNITSPST_left
    elseif mode == "right" then
        spawnST = UNITSPST_right
    end
    spawnST(1, step1, INFANTSP, INFANTTEAM, INFANTATTACK, INFANTSPCH, "delayed5")
end

-- 轻型载具段的通用批：延迟名单里的车已由 SpawnDelayedFastUnits 统一晚 25 帧单独刷。
function SpawnLightVehicleBatch(spawnBatch, mode)
    spawnBatch(step1+1, step2, LIGHTVEHSP, LIGHTVEHTEAM, LIGHTVEHATTACK, LIGHTVEHSPCH)
    if mode == nil then
        mode = "both"
    end
    SchedulerModule.delay_call(SpawnDelayedFastUnits, g_MortarCycleDelayFrames, {mode})
    SchedulerModule.delay_call(SpawnLateFrontDelayUnits, g_AirEscortDelayFrames, {mode})
end

-- 空军护航批次（见附录 A.60）：非轰炸机、非摇光的飞机比空军主批提前 5 秒出场。
g_AirEscortDelayFrames = 75
g_AirEscortRunePassDelayFrames = 45

function g_AirEscortRunePass()
    -- 与 ShrinkMode_Trigger.lua 同一个开关口径：海克斯没开就整段跳过。
    if g_EnableHextechRune ~= 1 or HextechRune == nil
        or HextechRune.ApplyBattleUnitEffectPass == nil then
        return
    end
    HextechRune:ApplyBattleUnitEffectPass("本回合空军护航批次", nil, nil)
    if HextechRune.ApplyAtFieldShields ~= nil then
        HextechRune:ApplyAtFieldShields()
    end
end

-- 出兵 5 秒后单独出护航机；攻击指令和空军 buff 必须在这里就开，
-- 否则要等到 AIRSPACT 那趟（出兵后 10 秒）才生效，飞机先站桩 5 秒。
function SpawnAirEscortBatch()
    UNITSPAIRST (step3+1,step35,LIGHTVEHSP,AIRTEAM,AIRATTACK,LIGHTVEHSPCH,"escort")
    exEnableWBScript('PlyrCivilian/attackAIR__7')
    exEnableWBScript('PlyrCreeps/attackAIR__8')
    exEnableWBScript('BUFFACTONCE__AIR')
    -- 符文/AT立场：等变形载具（天狗、心神）变完形再补一趟，口径同首扫的 45 帧。
    if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
        SchedulerModule.delay_call(g_AirEscortRunePass,
            g_AirEscortRunePassDelayFrames, {})
    end
end

function LandArmySpawn()
    -- 出兵前兜底补记真人 T4 星：Player_N/LEVELUP 每秒轮询可能比本批出兵晚一拍，
    -- 会把刚建好高科的那一席拖到下一回合才生效。
    if g_SyncHumanT4StarsAtSpawn ~= nil then
        g_SyncHumanT4StarsAtSpawn()
    end
    -- 遭遇战电脑的编制同步（LUABOX/AI/AIINI_1.lua: AICOMP）：放在所有兵种批次之前，
    -- 补齐的 UNITCOUNT 当回合就能刷出来；内部按回合号去重，地编那四个 AIUNITBUILDACT 入口也调它。
    if AICOMP ~= nil and AICOMP.EnsureRound ~= nil then
        AICOMP.EnsureRound()
    end
    UNITSPST (1,step1,INFANTSP,INFANTTEAM,INFANTATTACK,INFANTSPCH)
    SpawnLightVehicleBatch(UNITSPST)
    UNITSPST (step2+1,step3,HEAVYVEHSP,HEAVYVEHTEAM,HEAVYVEHATTACK,HEAVYVEHSPCH)
    SpawnJapanMechaKingDirect()

    SpawnLandUnit()

    if g_DisableSeaArmy == 0 then
        UNITSPSHIP (step35+1,step4,AIRSP,SHIPTEAM,SHIPTEAMATTACK,AIRSPCH)
        SpawnSeaUnit()
    else
        SpawnNoNavyAmphibiousLand()
        SpawnNoNavySeaWingAir()
    end

    UNITSPAIRST (step4+1,step5,INFANTSP,AIRTEAM,AIRATTACK,INFANTSPCH)

    SpawnGigaFortressAir()

    -- 护航飞机在出兵 5 秒后单独一批；轰炸机/摇光仍走 AIRSPACT 的 10 秒批次。
    if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
        SchedulerModule.delay_call(SpawnAirEscortBatch, g_AirEscortDelayFrames, {})
    end

    exEnableWBScript('SHIPNOCOACT')
    exEnableWBScript('PlyrCivilian/attackHEAVYVEHVEH__7')
    exEnableWBScript('PlyrCivilian/attackINFANT__7')
    exEnableWBScript('PlyrCivilian/attackLIGHTVEH__7')
    exEnableWBScript('PlyrCivilian/ATTACKSHIP__7')
    exEnableWBScript('PlyrCreeps/attackHEAVYVEHVEH__8')
    exEnableWBScript('PlyrCreeps/attackINFANT__8')
    exEnableWBScript('PlyrCreeps/attackLIGHTVEH__8')
    exEnableWBScript('PlyrCreeps/ATTACKSHIP__8')
    exEnableWBScript('BUFFACTONCE')
    exEnableWBScript('ShrinkMode_Trigger')
end

-- 将军刽子手不进常规迅雷车装载，按 UNITCOUNT 在重装出生点坐标直接 CREATE_OBJECT 登场。
function SpawnJapanMechaKingDirect()
    if g_UnitNameToUnitIndex == nil or UNITCOUNT == nil then
        return
    end
    local kingIndex = g_UnitNameToUnitIndex["JapanMechaKing"]
    if kingIndex == nil or BanModeSpawnCount(kingIndex, 1) == 0 then
        return
    end
    for sideIndex = 7, 8, 1 do
        local seats = g_SideSeatsOf(sideIndex)
        local points = HEAVYVEHSP[sideIndex]
        local teams = HEAVYVEHATTACK[sideIndex]
        if seats ~= nil and points ~= nil and teams ~= nil then
            local spindex = 1
            local angle = "0"
            if sideIndex == 8 then
                angle = "180"
            end
            for seatPos = 1, getn(seats), 1 do
                local seat = seats[seatPos]
                local count = UNITCOUNT[seat][kingIndex] or 0
                for i = 1, count, 1 do
                    g_SpawnUnitAtPoint(HEAVYVEHSP, sideIndex, HEAVYVEHATTACK,
                        spindex, "JapanMechaKing", angle)
                    if spindex < 6 then
                        spindex = spindex + 1
                    else
                        spindex = 1
                    end
                end
            end
        end
    end
end

g_ReinforceClearArmyFilter = g_ReinforceClearArmyFilter or nil

-- 补充军队改为「救场」：先清掉本方剩余作战单位（保留守护神、技能召唤单位和 MCV），再刷新整批。
function g_ClearReinforceArmy(sideIndex)
    if g_ReinforceClearArmyFilter == nil then
        g_ReinforceClearArmyFilter = CreateObjectFilter({
            Rule = "ANY",
            Relationship = "SAME_PLAYER",
            Include = "SELECTABLE",
            Exclude = "STRUCTURE",
            ExcludeThing = g_CollectTargetNames({ "MCV" }),
        })
    end
    local units, count = g_SideFindObjects(sideIndex, nil, g_ReinforceClearArmyFilter)
    if units == nil then
        return
    end
    for i = 1, count, 1 do
        local unit = units[i]
        if unit ~= nil and ObjectIsAlive(unit) then
            local objectId = ObjectGetId(unit)
            local keep = false
            if g_IsPresetGuardianUnitId ~= nil and g_IsPresetGuardianUnitId(objectId) then
                keep = true
            end
            if not keep and IsSkillSummonedUnitId ~= nil and IsSkillSummonedUnitId(objectId) then
                keep = true
            end
            if not keep and IsAirMarshalAircraft ~= nil and IsAirMarshalAircraft(unit) then
                keep = true
            end
            if not keep then
                ExecuteAction("NAMED_KILL", unit)
            end
        end
    end
end

-- 将军刽子手用 exCreateObject 生成：依次尝试玩家队/本方 AI 重装进攻队，
-- 以及超级要塞同款基地出生点与本方重装出生点，避免某个队伍或落点不接受巨型单位。
function g_TrySpawnMechaKingForPlayer(playerIndex)
    local sideIndex = 7
    if g_SeatSideTable ~= nil and g_SeatSideTable[playerIndex] == 8 then
        sideIndex = 8
    end
    local playerTeam = format("Player_%d/teamPlayer_%d", playerIndex, playerIndex)
    local aiRoot = "PlyrCivilian"
    if sideIndex == 8 then
        aiRoot = "PlyrCreeps"
    end
    local positions = {}
    if HextechRune ~= nil and HextechRune.GetPlayerHomeSpawnPosition ~= nil then
        tinsert(positions, HextechRune:GetPlayerHomeSpawnPosition(playerIndex, 120, 0))
    end
    if HEAVYVEHSP ~= nil and HEAVYVEHSP[sideIndex] ~= nil
        and HEAVYVEHSP[sideIndex][1] ~= nil then
        local sx, sy, sz = ObjectGetPosition(HEAVYVEHSP[sideIndex][1])
        if sx ~= nil then
            tinsert(positions, { X = sx, Y = sy, Z = sz })
        end
    end
    local teams = { playerTeam,
        aiRoot .. "/HEAVYVEHATTACK1", aiRoot .. "/ATTACK",
        aiRoot .. "/team" .. aiRoot }
    if AI ~= nil and AI[playerIndex] == 1 then
        -- 电脑席位的符文刽子手优先归场地 AI 攻击队，才能按 AI 单位登记存活周期。
        teams = { aiRoot .. "/HEAVYVEHATTACK1", aiRoot .. "/ATTACK",
            aiRoot .. "/team" .. aiRoot, playerTeam }
    end
    for teamIndex = 1, getn(teams), 1 do
        for posIndex = 1, getn(positions), 1 do
            local objectId = exCreateObject({
                ObjectType = FastHash("JapanMechaKing"),
                TeamName = teams[teamIndex],
                Position = positions[posIndex],
                Angle = 0,
            })
            if objectId ~= nil and objectId ~= 0 then
                local spawned = GetObjectById(objectId)
                if spawned ~= nil then
                    ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", spawned, "NO_COLLISIONS", true)
                    return spawned
                end
            end
        end
    end
    -- 再兜底一次带脚本名生成（可能 exCreateObject 不接受该模板）。
    g_MechaKingSpawnSerial = (g_MechaKingSpawnSerial or 0) + 1
    for teamIndex = 1, getn(teams), 1 do
        for posIndex = 1, getn(positions), 1 do
            local referenceName = "MechaKingSpawn_" .. playerIndex .. "_"
                .. g_MechaKingSpawnSerial .. "_" .. teamIndex .. "_" .. posIndex
            ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", referenceName,
                "JapanMechaKing", teams[teamIndex], positions[posIndex], 0)
            local spawned = GetObjectByScriptName(referenceName)
            if spawned ~= nil then
                ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", spawned, "NO_COLLISIONS", true)
                return spawned
            end
        end
    end
    return nil
end

function TrackCelestialAutoLocationAbility(id, unitReferenceName, commandName,
    powerName, waypointName)
    if not ObjectIsAlive(id) then
        return
    end
    local unit = GetObjectById(id)
    local target = ObjectGetTarget(unit)
    local protocolKey = nil
    if powerName == "SpecialPower_CelestialAVVT4ResistDebuff" then
        protocolKey = "armybreaker"
    elseif powerName == "SpecialPower_TriggerMechaXMissileStrike" then
        protocolKey = "mechax"
    end
    if target ~= nil and ObjectIsAlive(target)
        and (protocolKey == nil or (g_AIHasUnitProtocol ~= nil
            and g_AIHasUnitProtocol(unit, protocolKey))) then
        local countdown = 0
        if exObjectGetSpecialCountDownFrame ~= nil then
            countdown = exObjectGetSpecialCountDownFrame(ObjectGetId(unit), powerName)
            if countdown == nil then
                countdown = 0
            end
        end
        if countdown <= 0 then
            local x, y, z = ObjectGetPosition(target)
            exWaypointSetPos(waypointName, floor(x), floor(y), floor(z))
            ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY_AT_WAYPOINT",
                unitReferenceName, commandName, waypointName)
        end
    end
    SchedulerModule.delay_call(
        TrackCelestialAutoLocationAbility,
        g_AutoAbilityTargetCheckInterval,
        {id, unitReferenceName, commandName, powerName, waypointName}
    )
end

-- 毕方、朱雀、双刃（含双刃衍生）地面索敌：
-- 400 范围内选择最近的陆地目标；当前目标失效或超出 400 时清掉并重新指派最近目标。
NearestGroundAircraftFilter = nil
function NearestGroundAircraftMICROCONTROL()
    if NearestGroundAircraftFilter == nil then
        NearestGroundAircraftFilter = CreateObjectFilter({
            Rule = "ANY",
            Relationship = "SAME_PLAYER",
            IncludeThing = {
                "CelestialSupportAircraft",
                "CelestialAttackerAircraft",
                "SovietAntiGroundAircraft",
                "SovietAntiGroundAircraft_Enhanced",
            },
        })
    end
    for playindex = 7, 8, 1 do
        local units, count = g_SideFindObjects(playindex, nil, NearestGroundAircraftFilter)
        for i = 1, count, 1 do
            local self = units[i]
            if ObjectIsAlive(self) then
                local x, y, z = ObjectGetPosition(self)
                local groundTargets, groundTargetCount = g_SideFindObjects(playindex, {
                    X = x, Y = y, Z = z, Radius = 400, DistType = "CENTER_2D"
                }, FilterLAND)
                local currentTarget = ObjectGetTarget(self)
                ConfigureNearestNoChaseTargetChooser(self, g_FilterOptimizedGroundEnemy)
                local currentGroundTargetIsValid = currentTarget ~= nil
                    and ObjectIsAlive(currentTarget)
                    and ObjectTestTargetObjectWithFilter(self, currentTarget,
                        g_FilterOptimizedGroundEnemy)
                    and ObjectsDistance2D(self, currentTarget) <= 400
                if groundTargetCount > 0 then
                    if not currentGroundTargetIsValid then
                        ClearVXTarget(self)
                        AssignVXNearestTarget(self, groundTargets, groundTargetCount)
                    end
                elseif currentTarget ~= nil then
                    ClearVXTarget(self)
                end
            end
        end
    end
end

function SovietConscriptHealthX15Born(createdObjId)
    if g_ConscriptHealthX15Modifier == nil and exAttributeModifierCreate ~= nil then
        g_ConscriptHealthX15Modifier =
            exAttributeModifierCreate({ HEALTH_MULT = 1.5 }, 1)
    end
    if g_ConscriptHealthX15Modifier ~= nil then
        local unit = GetObjectById(createdObjId)
        if unit ~= nil then
            ObjectLoadAttributeModifier(unit, g_ConscriptHealthX15Modifier)
        end
    end
end
function JapanMechaXDamageX085Born(createdObjId)
    if g_JapanMechaXDamageX085Modifier == nil and exAttributeModifierCreate ~= nil then
        g_JapanMechaXDamageX085Modifier =
            exAttributeModifierCreate({ DAMAGE_MULT = 0.85 }, 1)
    end
    if g_JapanMechaXDamageX085Modifier ~= nil then
        local unit = GetObjectById(createdObjId)
        if unit ~= nil then
            ObjectLoadAttributeModifier(unit, g_JapanMechaXDamageX085Modifier)
        end
    end
end

-- 将军刽子手（全获取路径）：出生即为无碰撞基础单位。
function JapanMechaKingNoCollisionBorn(createdObjId)
    local unit = GetObjectById(createdObjId)
    if unit ~= nil then
        ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", unit, "NO_COLLISIONS", true)
    end
end
