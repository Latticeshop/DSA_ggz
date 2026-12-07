
g_Name_ShipIndex = 1;

-- 超级要塞只在登场时随机一次形态：50% 飞行船只，50% 大头轰炸。
-- 如需调整概率，只修改这个值（0.0 至 1.0）。
g_GigaFortressBigHeadSpawnChance = 0.5

function EnsureGigaFortressAirForm(objectName)
    local unit = GetObjectByScriptName(objectName)
    if ObjectIsAlive(unit)
        and not EvaluateCondition("UNIT_HAS_OBJECT_STATUS", unit, "AIRBORNE_TARGET") then
        ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY", unit, "Command_ToggleJapanFortressShipTransformMode")
        ExecuteAction("UNIT_CLEAR_MODELCONDITION", unit, "USER_1")
        ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", unit, "TRANSFORMATION_TOGGLE_STATE", 0)
    end
end

-- 池子出兵生成的要塞 id 记在这里：PureDraw/01_crate_event.lua 的 create 计数钩子要跳过它们。
-- 兵表（UNITCOUNT）里这一个要塞在「核心入池」时已经算过一次，生成实体再算一次就会越打越多
g_GigaFortressPoolSpawnIds = g_GigaFortressPoolSpawnIds or {}

-- 引擎会回收 objectId，留下过期的标记会让将来某个无关单位误跳过记账。
function g_ClearGigaFortressPoolSpawnMark(objectId)
    if g_GigaFortressPoolSpawnIds ~= nil and objectId ~= nil then
        g_GigaFortressPoolSpawnIds[objectId] = nil
    end
end

function MarkGigaFortressPoolSpawn(objectName, preSpawnId)
    if g_GigaFortressPoolSpawnIds == nil then
        return
    end
    if preSpawnId ~= nil then
        g_GigaFortressPoolSpawnIds[preSpawnId] = true
        SchedulerModule.delay_call(g_ClearGigaFortressPoolSpawnMark, 60, { preSpawnId })
    end
    if GetObjectByScriptName == nil then
        return
    end
    local unit = GetObjectByScriptName(objectName)
    if unit == nil then
        return
    end
    local objectId = ObjectGetId(unit)
    if objectId == nil then
        return
    end
    g_GigaFortressPoolSpawnIds[objectId] = true
    SchedulerModule.delay_call(g_ClearGigaFortressPoolSpawnMark, 60, { objectId })
end

function SpawnRandomGigaFortress(name, team, spawnPos)
    if BanModeIsNameBanned ~= nil and BanModeIsNameBanned("JapanFortressShip") == 1 then
        return
    end
    local preSpawnId = nil
    if GetNextObjectId ~= nil then
        preSpawnId = GetNextObjectId()
    end
    local isBigHead = GetRandomNumber() < g_GigaFortressBigHeadSpawnChance
    if isBigHead then
        -- JapanGigaFortress_Land 才是大头轰炸形态，使用陆地载具出生点。
        ExecuteAction("UNIT_SPAWN_NAMED_OBJECT_ON_TEAM_AT_NAMED_OBJECT_LOCATION",
            name, "JapanGigaFortress_Land", team, spawnPos)
        MarkGigaFortressPoolSpawn(name, preSpawnId)
        return
    end

    -- 空中要塞也从 LIGHTVEH 陆地出生点登场，避免从海面生成。
    -- 生成后立即变形，再在第 1、30 帧复查，避免首次指令丢失。
    ExecuteAction("UNIT_SPAWN_NAMED_OBJECT_ON_TEAM_AT_NAMED_OBJECT_LOCATION",
        name, "JapanFortressShip", team, spawnPos)
    MarkGigaFortressPoolSpawn(name, preSpawnId)
    EnsureGigaFortressAirForm(name)
    SchedulerModule.delay_call(EnsureGigaFortressAirForm, 1, {name})
    SchedulerModule.delay_call(EnsureGigaFortressAirForm, 30, {name})
end

-- 超级要塞已统一进 UNITLIST 兵表（UNITCOUNTERINI_0.lua 第 135 格），旧的独立计数槽 g_UnitCount
-- 整体退役（见附录 D.18）。这一格只存数量，实际生成仍由本文件的专用函数负责。
function GetGigaFortressUnitIndex()
    if g_UnitNameToUnitIndex == nil then
        return nil
    end
    return g_UnitNameToUnitIndex["JapanGigaFortressShipEgg"]
end

function GetGigaFortressCount(playerIndex)
    local unitIndex = GetGigaFortressUnitIndex()
    if unitIndex == nil or UNITCOUNT == nil or UNITCOUNT[playerIndex] == nil then
        return 0
    end
    return tonumber(UNITCOUNT[playerIndex][unitIndex]) or 0
end

-- 核心实体入池：UnitCreate.lua 的 UnitCountFunc 在生成 8 帧后调这里，然后再把核心实体删掉。
-- 所以这里必须和 UNITCOUNT 成对累加，否则超级要塞只进兵表不进部队数量（见附录 D.20）。
function CountGigaFortressCore(playerIndex)
    local unitIndex = GetGigaFortressUnitIndex()
    if unitIndex == nil or UNITCOUNT == nil or UNITCOUNT[playerIndex] == nil then
        return false
    end
    UNITCOUNT[playerIndex][unitIndex] =
        (tonumber(UNITCOUNT[playerIndex][unitIndex]) or 0) + 1
    if ANYUNITCOUNT ~= nil and ANYUNITCOUNT[playerIndex] ~= nil then
        ANYUNITCOUNT[playerIndex] = (tonumber(ANYUNITCOUNT[playerIndex]) or 0) + 1
    end
    -- 单位上限：超级要塞核心也算一个单位，入池后压回每人上限。
    if TrimPlayerUnitPoolToCap ~= nil then
        TrimPlayerUnitPoolToCap(playerIndex, nil, 0)
    end
    return true
end

function SpawnGigaFortressAir()
    SpawnGigaFortressAir_left()
    SpawnGigaFortressAir_right()
end

-- 兼容部分旧地图脚本中大小写不同的调用名；Lua 函数名区分大小写。
function spawnGigafortressAir()
    SpawnGigaFortressAir()
end

function SpawnGigaFortressAir_left()
    local _seatsDemon = g_SideSeatsOf(7)
for _si = 1, 4 do
    local i = _seatsDemon[_si]
        local teamIndex = g_SeatToSide(i)
        local landSpawnPosPrefix = "LIGHTVEH" .. tostring(teamIndex - 6)
        local angle = 0;
        if teamIndex == 8 then
            angle = 180
        end
        for j = 1, GetGigaFortressCount(i) do
            local suffix = mod(j, 6);
            if suffix == 0 then
                suffix = 6;
            end
            local spawnPos = landSpawnPosPrefix .. tostring(suffix)
            local name = "AIShip_" .. tostring(g_Name_ShipIndex);
            SpawnRandomGigaFortress(name, AIRTEAM[teamIndex][suffix], spawnPos)

            g_Name_ShipIndex = g_Name_ShipIndex + 1;

        end
    end

    for spindex = 1 , 6 , 1 do
        if  EvaluateCondition("TEAM_HAS_UNITS", AIRTEAM[7][spindex]) then
            for levelindex = 1 , (LEVELUP[7] or 0) , 1 do
                ExecuteAction("TEAM_GAIN_LEVEL",AIRTEAM[7][spindex],1)
            end
            ExecuteAction("TEAM_MERGE_INTO_TEAM",AIRTEAM[7][spindex],AIRATTACK[7][spindex])
        end
    end

end

function SpawnGigaFortressAir_right()
    local _seatsAngel = g_SideSeatsOf(8)
for _si = 1, 4 do
    local i = _seatsAngel[_si]
        local teamIndex = g_SeatToSide(i)
        local landSpawnPosPrefix = "LIGHTVEH" .. tostring(teamIndex - 6)
        local angle = 0;
        if teamIndex == 8 then
            angle = 180
        end
        for j = 1, GetGigaFortressCount(i) do
            local suffix = mod(j, 6);
            if suffix == 0 then
                suffix = 6;
            end
            local spawnPos = landSpawnPosPrefix .. tostring(suffix)
            local name = "AIShip_" .. tostring(g_Name_ShipIndex);
            SpawnRandomGigaFortress(name, AIRTEAM[teamIndex][suffix], spawnPos)

            g_Name_ShipIndex = g_Name_ShipIndex + 1;

        end
    end

    for spindex = 1 , 6 , 1 do
        if  EvaluateCondition("TEAM_HAS_UNITS", AIRTEAM[8][spindex]) then
            for levelindex = 1 , (LEVELUP[8] or 0) , 1 do
                ExecuteAction("TEAM_GAIN_LEVEL",AIRTEAM[8][spindex],1)
            end
            ExecuteAction("TEAM_MERGE_INTO_TEAM",AIRTEAM[8][spindex],AIRATTACK[8][spindex])
        end
    end

end
