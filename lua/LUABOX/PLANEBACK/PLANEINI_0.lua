AIRFIELD = {}
AIRFIELD[7] = GetObjectByScriptName("AIRFIELD"..7) ;
AIRFIELD[8] = GetObjectByScriptName("AIRFIELD"..8) ;
PLANELIST = {}
AIRRESP = {}
AIRRESPCH ={}
AIRRESP[7] = {}
AIRRESPCH[7] = {}
AIRRESP[8] = {}
AIRRESPCH[8] = {}
-- 空军侧只有 6 个补给点/出生点（AIRRE1x、AIR2x 都是 6 个），不是 8 个；
-- 之前误改成 8 会取到 nil 物体。这里与运行中的 payload 对齐。
for i = 1 , 6 , 1 do
    AIRRESP[7][i] = GetObjectByScriptName("AIRRE1"..i) ;
    ExecuteAction("SET_UNIT_REFERENCE","AIRRESP7"..i , AIRRESP[7][i])
    AIRRESPCH[7][i] = "AIRRESP7"..i
    AIRRESP[8][i] = GetObjectByScriptName("AIRRE2"..i) ;
    ExecuteAction("SET_UNIT_REFERENCE","AIRRESP8"..i , AIRRESP[8][i])
    AIRRESPCH[8][i] = "AIRRESP8"..i
end
local indexPLANE = 1
PLANELIST[indexPLANE] = "AlliedAntiGroundAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "AlliedAntiStructureBomberAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "AlliedFighterAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "AlliedInterceptorAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "CelestialBomberAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "CelestialFighterAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "SovietFighterAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "SovietInterceptorAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "SovietAntiGroundAttacker"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "CelestialInterceptorAircraft"
indexPLANE = indexPLANE + 1 ;
PLANELIST[indexPLANE] = "AlliedBomberAircraft"
indexPLANE = indexPLANE + 1 ;
PLANEcountmax = indexPLANE + 5
--exMessageAppendToMessageArea("LIST定义")
--exMessageAppendToMessageArea("PLANELIST[1]"..PLANELIST[1])
FilterPLANELIST = {}

for i = 1 , PLANEcountmax , 1 do
    FilterPLANELIST[i]=CreateObjectFilter({
        Rule="ANY",
        Relationship="SAME_PLAYER",
        IncludeThing = {
            PLANELIST[i],
        },
    })
end
--exMessageAppendToMessageArea("FILTER定义")

function PLANEREBORN (UNITSP,UNITTEAM,UNITATTACKTEAM,UNITCH)
    local spindex = 1
    for playindex = 7 , 8 ,1 do
        local x0, y0, z0 = ObjectGetPosition(AIRFIELD[playindex]) ;
        -- 机场锚点同样可能被引擎 bug 丢掉：坐标不可用就跳过这一侧的重生，
        -- 绝不拿 nil 坐标去扫半径 500（那会把无关的飞机误删）。
        local anchorOk = g_SpawnPointPosOk(x0, y0)
        for unitindex = 1 , PLANEcountmax , 1 do
            local TAR, count = nil, 0
            if anchorOk == 1 then
                TAR, count = g_SideFindObjects(playindex,  {
                    X=x0, Y=y0, Z=z0, Radius=500, DistType="CENTER_2D"
                }, FilterPLANELIST[unitindex])
            end
            if TAR == nil then
                count = 0
            end
            --------------------------------
            for j = 1 , count , 1 do
                ExecuteAction("NAMED_DELETE",TAR[j])
                local spawnSide = 7
                local spawnAngle = "0"
                if playindex >= 8 then
                    spawnSide = 8
                    spawnAngle = "180"
                end
                -- 出生点守卫：坏点自动顺延，6 个点全坏才跳过这一只（见 A.90）。
                g_SpawnUnitAtPoint(UNITSP, spawnSide, UNITTEAM, spindex,
                    PLANELIST[unitindex], spawnAngle)
                if spindex < 6 then
                    spindex = spindex + 1 ;
                else
                    spindex =  1 ;
                end
            end
            ---------------------------------------
        end
    end
    -------------------------------------------
    for spindex = 1 , 6 , 1 do
        if  EvaluateCondition("TEAM_HAS_UNITS", UNITTEAM[7][spindex]) then
            for levelindex = 1 , LEVELUP[7] , 1 do
                ExecuteAction("TEAM_GAIN_LEVEL",UNITTEAM[7][spindex],1)
            end
            --exMessageAppendToMessageArea("UNITCH[7][spindex]"..UNITCH[7][spindex])
            ExecuteAction("TEAM_MERGE_INTO_TEAM",UNITTEAM[7][spindex],UNITATTACKTEAM[7][spindex])
            ExecuteAction("EXIT_SPECIFIC_BUILDING", UNITCH[7][spindex] )
        end
        if  EvaluateCondition("TEAM_HAS_UNITS", UNITTEAM[8][spindex]) then
            for levelindex = 1 , LEVELUP[7] , 1 do
                ExecuteAction("TEAM_GAIN_LEVEL",UNITTEAM[8][spindex],1)
            end
            --exMessageAppendToMessageArea("UNITCH[8][spindex]"..UNITCH[8][spindex])
            ExecuteAction("TEAM_MERGE_INTO_TEAM",UNITTEAM[8][spindex],UNITATTACKTEAM[8][spindex])
            ExecuteAction("EXIT_SPECIFIC_BUILDING",UNITCH[8][spindex] )
        end
    end
    -----------------------------------------------------------
end
--exMessageAppendToMessageArea("函数定义")
