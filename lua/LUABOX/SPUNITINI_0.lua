LEVELUP = LEVELUP or {}
for i = 7 , 8 , 1 do
    LEVELUP[i] = LEVELUP[i] or 0
end

-- ===== 出生点容错（讲解见 analysis/地图注释说明文档.md 附录 A.90）=====
g_SpawnPointMapLimit = 7800        -- 地图 775×775 格 ⇒ 世界坐标上限约 7750，留一点余量
g_SpawnPointBad = g_SpawnPointBad or {}       -- ["物体id"] = 1，坏点只判一次
g_SpawnPointAlerted = g_SpawnPointAlerted or {} -- 播报去重
g_SpawnPointAlertCount = g_SpawnPointAlertCount or 0
g_SpawnPointAlertMax = 8           -- 一局最多播 8 条，别刷屏

-- 坐标是否在地图内：nil / 0 / 越界都算坏
function g_SpawnPointPosOk(x, y)
    if x == nil or y == nil then
        return 0
    end
    x = tonumber(x)
    y = tonumber(y)
    if x == nil or y == nil then
        return 0
    end
    if x <= 0 or y <= 0 then
        return 0
    end
    if x >= g_SpawnPointMapLimit or y >= g_SpawnPointMapLimit then
        return 0
    end
    return 1
end

function g_SpawnPointAlert(key)
    if g_SpawnPointAlerted[tostring(key)] == 1 then
        return
    end
    g_SpawnPointAlerted[tostring(key)] = 1
    if g_SpawnPointAlertCount >= g_SpawnPointAlertMax then
        return
    end
    g_SpawnPointAlertCount = g_SpawnPointAlertCount + 1
    if g_Alert ~= nil then
        g_Alert("alert.spawn_point.lost", key)
    end
end

-- 出生点可用 = 对象非空 + 没被判死 + 存活 + 坐标在地图内。
-- 坏结果按 ObjectGetId 缓存：出生对象是静态地编物体，丢了不会自己回来，
-- 好点则每次都实测（多一次 ObjectIsAlive，代价可以忽略）。
function g_SpawnPointUsable(points, sideIndex, pointIndex)
    local object = nil
    if points ~= nil and points[sideIndex] ~= nil then
        object = points[sideIndex][pointIndex]
    end
    if object == nil then
        return 0
    end
    local objectId = ObjectGetId(object)
    if objectId == nil then
        return 0
    end
    if g_SpawnPointBad[objectId] == 1 then
        return 0
    end
    if not ObjectIsAlive(object) then
        g_SpawnPointBad[objectId] = 1
        g_SpawnPointAlert(objectId)
        return 0
    end
    local x, y, z = ObjectGetPosition(object)
    if g_SpawnPointPosOk(x, y) == 0 then
        g_SpawnPointBad[objectId] = 1
        g_SpawnPointAlert(objectId)
        return 0
    end
    return 1
end

-- 从 startIndex 起在 1..6 之间环形找第一个可用出生点；全坏返回 nil
function g_ResolveSpawnIndex(points, sideIndex, startIndex)
    local step = 0
    local pointIndex = startIndex
    while step < 6 do
        while pointIndex > 6 do
            pointIndex = pointIndex - 6
        end
        if g_SpawnPointUsable(points, sideIndex, pointIndex) == 1 then
            return pointIndex
        end
        pointIndex = pointIndex + 1
        step = step + 1
    end
    return nil
end

-- teams 既可能是「[侧][点] 二级表」（陆/空各点各队），也可能是「[侧] = 队名」（舰船单队），
-- 两种都吃。返回实际使用的点号；6 个点全坏返回 nil，调用方继续推进游标即可。
function g_SpawnUnitAtPoint(points, sideIndex, teams, pointIndex, unitType, angle)
    local resolved = g_ResolveSpawnIndex(points, sideIndex, pointIndex)
    if resolved == nil then
        return nil
    end
    local team = teams
    if teams ~= nil and type(teams) == "table" then
        if type(teams[sideIndex]) == "table" then
            team = teams[sideIndex][resolved]
        else
            team = teams[sideIndex]
        end
    end
    local x, y, z = ObjectGetPosition(points[sideIndex][resolved])
    ExecuteAction("CREATE_OBJECT", unitType, team, {X=x,Y=y,Z=z}, angle)
    return resolved
end

function UNITSPST (unitmin,unitmax,UNITSP,UNITTEAM,UNITATTACKTEAM,UNITCH)
    UNITSPST_left(unitmin,unitmax,UNITSP,UNITTEAM,UNITATTACKTEAM,UNITCH)
    UNITSPST_right(unitmin,unitmax,UNITSP,UNITTEAM,UNITATTACKTEAM,UNITCH)
end

function UNITSPST_left (unitmin,unitmax,UNITSP,UNITTEAM,UNITATTACKTEAM,UNITCH)
    local spindex = 1
    for unitindex = unitmin , unitmax , 1 do
        -- 禁用模式：该槽位全部兵种都被禁时整槽不出兵（上限 0 让内层直接空转）。
        for _si = 1 , BanModeSpawnCount(unitindex, getn(g_Seat7)) , 1 do
            local playindex = g_Seat7[_si]
            local spiunitcount = UNITCOUNT[playindex][unitindex]
            if spiunitcount > 0 then
                ------------------------------------
                for i = 1 , spiunitcount , 1 do
                    --------------------------------
                    -- 出生点守卫：坏点自动顺延，6 个点全坏才跳过这一只（见 A.90）。
                    g_SpawnUnitAtPoint(UNITSP, 7, UNITTEAM, spindex, UNITLIST[unitindex], "0")
                    if spindex < 6 then
                        spindex = spindex + 1 ;
                    else
                        spindex =  1 ;
                    end
                    ----------------------------------------------
                end
                ---------------------------------------
            end
        end
    end
    -------------------------------------------
    for spindex = 1 , 6 , 1 do
        if  EvaluateCondition("TEAM_HAS_UNITS", UNITTEAM[7][spindex]) then
            --  exMessageAppendToMessageArea("UNITCH[7][spindex]"..UNITCH[7][spindex])
            ExecuteAction("TEAM_GARRISON_SPECIFIC_BUILDING_INSTANTLY", UNITTEAM[7][spindex] ,UNITCH[7][spindex] )
            for levelindex = 1 , LEVELUP[7] , 1 do
                ExecuteAction("TEAM_GAIN_LEVEL",UNITTEAM[7][spindex],1)
            end
            ExecuteAction("TEAM_MERGE_INTO_TEAM",UNITTEAM[7][spindex],UNITATTACKTEAM[7][spindex])
            ExecuteAction("EXIT_SPECIFIC_BUILDING", UNITCH[7][spindex] )
        end
    end
    -----------------------------------------------------------
end

function UNITSPST_right (unitmin,unitmax,UNITSP,UNITTEAM,UNITATTACKTEAM,UNITCH)
    local spindex = 1
    for unitindex = unitmin , unitmax , 1 do
        for _si = 1 , BanModeSpawnCount(unitindex, getn(g_Seat8)) , 1 do
            local playindex = g_Seat8[_si]
            local spiunitcount = UNITCOUNT[playindex][unitindex]
            if spiunitcount > 0 then
                ------------------------------------
                for i = 1 , spiunitcount , 1 do
                    --------------------------------
                    -- 出生点守卫：坏点自动顺延，6 个点全坏才跳过这一只（见 A.90）。
                    g_SpawnUnitAtPoint(UNITSP, 8, UNITTEAM, spindex, UNITLIST[unitindex], "180")
                    if spindex < 6 then
                        spindex = spindex + 1 ;
                    else
                        spindex =  1 ;
                    end
                    ----------------------------------------------
                end
                ---------------------------------------
            end
        end
    end
    -------------------------------------------
    for spindex = 1 , 6 , 1 do
        if  EvaluateCondition("TEAM_HAS_UNITS", UNITTEAM[8][spindex]) then
            --  exMessageAppendToMessageArea("UNITCH[8][spindex]"..UNITCH[8][spindex])
            ExecuteAction("TEAM_GARRISON_SPECIFIC_BUILDING_INSTANTLY", UNITTEAM[8][spindex] , UNITCH[8][spindex] )
            for levelindex = 1 , LEVELUP[8] , 1 do
                ExecuteAction("TEAM_GAIN_LEVEL",UNITTEAM[8][spindex],1)
            end
            ExecuteAction("TEAM_MERGE_INTO_TEAM",UNITTEAM[8][spindex],UNITATTACKTEAM[8][spindex])
            ExecuteAction("EXIT_SPECIFIC_BUILDING",UNITCH[8][spindex] )
        end
    end
    -----------------------------------------------------------
end



