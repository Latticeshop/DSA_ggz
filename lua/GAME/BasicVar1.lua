-- 讲解见 analysis/地图注释说明文档.md 附录 A.39

g_PlayerCount = 8
g_SideSize = 4
g_SideSeats = {
    [7] = { 1, 2, 8, 3 },
    [8] = { 4, 5, 7, 6 },
}
g_Seat7 = { 1, 2, 8, 3 }
g_Seat8 = { 4, 5, 7, 6 }

g_SeatSideTable = {
    [1] = 7,
    [2] = 7,
    [3] = 7,
    [8] = 7,
    [4] = 8,
    [5] = 8,
    [6] = 8,
    [7] = 8,
}

-- 座位 → 阵营号（7 恶魔 / 8 天使）
function g_SeatToSide(seatIndex)
    if seatIndex == nil then
        return nil
    end
    return g_SeatSideTable[seatIndex]
end

-- 判侧便捷函数（替代 g_IsDevilSeat(playerIndex) / >= 5 这类区间比较）
function g_IsDevilSeat(seatIndex)
    return g_SeatSideTable[seatIndex] == 7
end

function g_IsAngelSeat(seatIndex)
    return g_SeatSideTable[seatIndex] == 8
end

-- TECH 节点原有 soviet/allied/japan 三个高科；神州 T4 科技建筑是导流尖塔
ExecuteAction("OBJECTLIST_ADDOBJECTTYPE", "celestialpowerplantadvanced", "htech")

g_T4TechBuildingFilter = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "SAME_PLAYER",
    IncludeThing = {
        "SovietHighTechStructure",
        "AlliedTechStructure",
        "JapanHighTechStructure",
        "CelestialPowerPlantAdvanced",
    },
})

-- 任意四阵营 T4 科技建筑之一且已经建成。T4 升星和抽卡模式的 T4 门槛都只用这一个扫描。
-- 只检查这四类建筑自身是否还在展开/建造中；其它建筑在展开不会影响结果。
function g_PlayerHasT4TechBuilding(playerName)
    if playerName == nil or g_PlayerNameToIndex == nil or P == nil then
        return false
    end
    local seat = g_PlayerNameToIndex[playerName]
    local anchor = seat ~= nil and P[seat] or nil
    if anchor == nil then
        return false
    end
    local units, count = ObjectFindObjects(anchor, nil, g_T4TechBuildingFilter)
    if units == nil then
        return false
    end
    if count == nil then
        count = getn(units)
    end
    for i = 1, count, 1 do
        local unit = units[i]
        if unit ~= nil and ObjectIsAlive(unit)
            and not EvaluateCondition("UNIT_HAS_MODELCONDITION", unit, "STRUCTURE_UNPACKING")
            and not EvaluateCondition("UNIT_HAS_OBJECT_STATUS", unit, "UNDER_CONSTRUCTION") then
            return true
        end
    end
    return false
end

-- ===== T4 升星：按该边当前仍拥有已建成 T4 建筑的玩家数动态重算 =====
function g_RefreshT4Stars()
    LEVELUP = LEVELUP or {}
    if AI == nil or P == nil then
        return false
    end
    local counts = { [7] = 0, [8] = 0 }
    for seat = 1, 8, 1 do
        if (g_PlayerSpectator == nil or g_PlayerSpectator[seat] ~= true)
            and (g_PowerSlotVacated == nil or g_PowerSlotVacated[seat] ~= 1) then
            local side = g_SeatToSide(seat)
            if side ~= nil then
                local countsThisSeat = false
                -- 真人按「自己名下至少一座已建成的 T4 科技建筑」计数；多座仍只算一人。
                if g_PlayerHasT4TechBuilding ~= nil
                    and g_PlayerHasT4TechBuilding("Player_" .. seat) then
                    countsThisSeat = true
                -- 电脑不造建筑，沿用原有口径：科技到 T4 的席位算一个持有者。
                elseif AI[seat] == 1 and AICOMP ~= nil and AICOMP.T4Rewarded ~= nil
                    and AICOMP.T4Rewarded[seat] == 1
                    and P[seat] ~= nil and ObjectIsAlive(P[seat]) then
                    countsThisSeat = true
                end
                if countsThisSeat then
                    counts[side] = counts[side] + 1
                end
            end
        end
    end
    local changed = false
    for side = 7, 8, 1 do
        local count = counts[side]
        if (tonumber(LEVELUP[side]) or 0) ~= count then
            LEVELUP[side] = count
            changed = true
        end
    end
    return changed
end

-- 兼容旧入口：地图节点和 AICOMP 仍可能调用 Award / Try。
function g_AwardT4Star(seat)
    if seat == nil then
        return false
    end
    return g_RefreshT4Stars()
end

-- 与 Player_N/LEVELUP 的条件同口径：任意一座已建成的四阵营 T4 科技建筑。
function g_PlayerCanAwardT4Star(playerName)
    return g_PlayerHasT4TechBuilding(playerName)
end

-- Player_N/LEVELUP 的 Then 调用：先确认是已经建成的 T4 建筑，再去发星。
function g_TryAwardT4Star(seat)
    if seat == nil then
        return false
    end
    return g_RefreshT4Stars()
end

-- 出兵前兜底：Player_N/LEVELUP 是每秒轮询，可能比 ACTSPUNIT 晚一拍；出兵前按当前持有者重算。
function g_SyncHumanT4StarsAtSpawn()
    return g_RefreshT4Stars()
end

-- mainloop 每 15 帧扫一次；每回合出兵前也会再扫一次。扫描是重算而不是补记，因此会掉星。
g_T4StarScanNextFrame = g_T4StarScanNextFrame or 0
function g_T4StarScanTick()
    local frame = GetFrame()
    if frame < g_T4StarScanNextFrame then
        return
    end
    g_T4StarScanNextFrame = frame + 15
    g_SyncHumanT4StarsAtSpawn()
end

-- 阵营号 → 该边座位列表（按左→右顺序）
function g_SideSeatsOf(sideIndex)
    return g_SideSeats[sideIndex]
end

-- 阵营号 → 本边第一个座位号（7 → 1，8 → 4）
function g_SideFirstSeat(sideIndex)
    local seats = g_SideSeats[sideIndex]
    if seats == nil then
        return nil
    end
    return seats[1]
end

-- 同侧第 n 人 ↔ 对面第 n 人（按各自阵营内的序号对齐）
function g_OpponentSeat(seatIndex)
    local side = g_SeatSideTable[seatIndex]
    if side == nil then
        return nil
    end
    local mine = g_SideSeats[side]
    local other = g_SideSeats[8]
    if side == 8 then
        other = g_SideSeats[7]
    end
    for n = 1, g_SideSize, 1 do
        if mine[n] == seatIndex then
            return other[n]
        end
    end
    return nil
end

-- 席位锚点（P1..P8 就是各席 MCV，7/8 号也已由地图补好）
function g_GetSeatAnchor(seatIndex)
    return GetObjectByScriptName("P" .. seatIndex)
end

-- 队内播报：只发给同一阵营（天使 / 恶魔）的座位，含发起人自己。
function g_BroadcastToSideSeats(seatIndex, message, duration)
    if message == nil then
        return
    end
    duration = duration or 10
    local seats = g_SideSeats[g_SeatSideTable[seatIndex]]
    if seats == nil then
        exAddTextToPublicBoardForPlayer("Player_" .. seatIndex, message, duration)
        return
    end
    for i = 1, getn(seats), 1 do
        local seat = seats[i]
        if seat ~= nil then
            exAddTextToPublicBoardForPlayer("Player_" .. seat, message, duration)
        end
    end
end

-- 地图脚本节点（超时空突袭之类）是「整侧生效」的，拿不到点按钮的那个座位，所以只能按阵营提示。
function g_BroadcastToSide(sideIndex, message, duration)
    if message == nil or g_SideSeats == nil then
        return
    end
    local seats = g_SideSeats[sideIndex]
    if seats == nil or getn(seats) < 1 then
        return
    end
    g_BroadcastToSideSeats(seats[1], message, duration)
end

-- 中央陆地战场的地编区域名。
g_BattlefieldAreaName = "BATTLEFIELD"

-- object 可以是 ObjectFindObjects 拿到的句柄，也可以是脚本名；areaName 省略时按中央战场判。
function g_IsObjectInArea(object, areaName)
    if object == nil then
        return false
    end
    if areaName == nil then
        areaName = g_BattlefieldAreaName
    end
    if EvaluateCondition("NAMED_INSIDE_AREA", object, areaName) then
        return true
    end
    return false
end

-- 数据源是房间里玩家自选的队色：exPlayerGetColor("Player_N") → {0~255 的 R, G, B}。
-- 解析成几何量；取不到返回 nil。
function g_PlayerColorInfo(seatIndex)
    local color = exPlayerGetColor("Player_" .. seatIndex)
    if color == nil or type(color[1]) ~= "number" or type(color[2]) ~= "number" or type(color[3]) ~= "number" then
        return nil
    end
    local red = color[1] / 255
    local green = color[2] / 255
    local blue = color[3] / 255
    local maxValue = max(red, green, blue)
    local minValue = min(red, green, blue)
    local info = {
        Max = maxValue,
        Min = minValue,
        Light = (maxValue + minValue) / 2,
        Span = maxValue - minValue,
        Hue = 0,
    }
    local span = info.Span
    if span > 0 then
        local hue = 0
        if maxValue == red then
            hue = (green - blue) / span
        elseif maxValue == green then
            hue = (blue - red) / span + 2
        else
            hue = (red - green) / span + 4
        end
        if hue < 0 then
            hue = hue + 6
        end
        info.Hue = hue * 60
    end
    return info
end

-- 分档键（绿不细分，绿/浅绿由 g_PlayerColorName 按同场比较决定）
function g_PlayerColorBucket(info)
    if info == nil then
        return nil
    end
    if info.Light < 0.1 then
        return "color.black"
    elseif info.Light > 0.95 then
        return "color.white"
    elseif info.Span == 0 then
        return "color.gray"
    end
    local saturation = 0
    if info.Light > 0.5 then
        saturation = info.Span / (2 - info.Max - info.Min)
    else
        saturation = info.Span / (info.Max + info.Min)
    end
    if saturation < 0.1 then
        return "color.gray"
    end
    local hue = info.Hue
    if hue < 12 or hue >= 345 then
        return "color.red"
    elseif hue < 42 then
        return "color.orange"
    elseif hue < 70 then
        return "color.yellow"
    elseif hue < 160 then
        return "color.green"
    elseif hue < 200 then
        return "color.cyan"
    elseif hue < 260 then
        return "color.blue"
    elseif hue < 300 then
        return "color.purple"
    end
    return "color.pink"
end

function g_PlayerColorName(seatIndex)
    local info = g_PlayerColorInfo(seatIndex)
    local bucket = g_PlayerColorBucket(info)
    if bucket == nil then
        return nil
    end
    if bucket == "color.green" and info.Max >= 0.57 then
        return Localization.get("color.light_green")
    end
    return Localization.get(bucket)
end

-- ===== 4v4：中间 AI 阵营（7=PlyrCivilian / 8=PlyrCreeps）的扫描锚点 =====
-- 注意：P[1..8] 是「座位」的 MCV 锚点，绝不能再拿 P[7]/P[8] 当阵营锚点用，
-- 否则 SAME_PLAYER 过滤会扫到 Player_7 / Player_8 自己的部队。
g_SideAnchorName = {
    [7] = "PlyrCivilian",
    [8] = "PlyrCreeps"
}
g_SideScanAnchor = {}
g_FilterSideAnchor = CreateObjectFilter({
    Rule = "ANY",
    Include = "SELECTABLE"
})

function g_GetSideScanAnchor(sideIndex)
    local anchor = g_SideScanAnchor[sideIndex]
    if anchor ~= nil and ObjectIsAlive(anchor) then
        return anchor
    end
    if sideIndex == 8 then
        anchor = GetObjectByScriptName("T84")
    else
        anchor = GetObjectByScriptName("T74")
    end
    if anchor ~= nil and ObjectIsAlive(anchor)
        and ObjectPlayerScriptName(anchor) == g_SideAnchorName[sideIndex] then
        g_SideScanAnchor[sideIndex] = anchor
        return anchor
    end
    local list, count = ObjectFindObjects(nil, nil, g_FilterSideAnchor)
    if list ~= nil then
        for i = 1, count, 1 do
            if ObjectIsAlive(list[i])
                and ObjectPlayerScriptName(list[i]) == g_SideAnchorName[sideIndex] then
                g_SideScanAnchor[sideIndex] = list[i]
                return list[i]
            end
        end
    end
    return nil
end

function g_SideFindObjectsAppend(result, seen, list, count)
    if list == nil then
        return
    end
    if type(count) ~= "number" then
        count = getn(list)
    end
    for i = 1, count, 1 do
        local object = list[i]
        if object ~= nil then
            local objectId = ObjectGetId(object)
            if objectId ~= nil and seen[objectId] == nil then
                seen[objectId] = true
                tinsert(result, object)
            end
        end
    end
end

function g_SideFindObjects(sideIndex, pos, filter)
    local anchor = nil
    if sideIndex == 7 or sideIndex == 8 then
        anchor = g_GetSideScanAnchor(sideIndex)
        if anchor ~= nil then
            local list, count = ObjectFindObjects(anchor, pos, filter)
            if list == nil then
                list = {}
            end
            if type(count) ~= "number" then
                count = getn(list)
            end
            return list, count
        end
        local seats = g_Seat7
        if sideIndex == 8 then
            seats = g_Seat8
        end
        local result = {}
        local seen = {}
        for i = 1, getn(seats), 1 do
            local seatAnchor = g_GetSeatAnchor(seats[i])
            if seatAnchor ~= nil and ObjectIsAlive(seatAnchor) then
                local list, count = ObjectFindObjects(seatAnchor, pos, filter)
                g_SideFindObjectsAppend(result, seen, list, count)
            end
        end
        return result, getn(result)
    end
    anchor = P[sideIndex]
    if anchor == nil then
        return {}, 0
    end
    local list, count = ObjectFindObjects(anchor, pos, filter)
    if list == nil then
        list = {}
    end
    if type(count) ~= "number" then
        count = getn(list)
    end
    return list, count
end

function g_IsAISideUnit(unit)
    if unit == nil then
        return 0
    end
    local ownerName = ObjectPlayerScriptName(unit)
    if ownerName == "PlyrCivilian" or ownerName == "PlyrCreeps" then
        return 1
    end
    return 0
end

-- 兜底防线：只允许把中间 AI 阵营自己的单位换进 AI 队伍，玩家单位一律不动。
function g_SetSideTeam(unit, teamName)
    if teamName ~= nil and g_IsAISideUnit(unit) == 1 then
        ExecuteAction("UNIT_SET_TEAM", unit, teamName)
    end
end

g_PlayerDebtCount = {
    ["Player_1"] = 0,
    ["Player_2"] = 0,
    ["Player_3"] = 0,
    ["Player_4"] = 0,
    ["Player_5"] = 0,
    ["Player_6"] = 0,
    ["Player_7"] = 0,
    ["Player_8"] = 0,
}

g_PlayerInDebt = {
    ["Player_1"] = 0,
    ["Player_2"] = 0,
    ["Player_3"] = 0,
    ["Player_4"] = 0,
    ["Player_5"] = 0,
    ["Player_6"] = 0,
    ["Player_7"] = 0,
    ["Player_8"] = 0,
}

g_PlayerNameToIndex = {
    ["Player_1"] = 1,
    ["Player_2"] = 2,
    ["Player_3"] = 3,
    ["Player_4"] = 4,
    ["Player_5"] = 5,
    ["Player_6"] = 6,
    ["Player_7"] = 7,
    ["Player_8"] = 8,
}

g_TargetGroupNames = g_TargetGroupNames or {}

-- 防御塔本体七种（九头蛇/冰天雪地/超时空传送落点的排除口径）。
g_TargetGroupNames.DefenseTower = {
    "CelestialBaseDefenseAdvanced",
    "CelestialBaseDefenseAdvanced_NoCore",
    "CelestialBaseDefenseAir",
    "CelestialEnergyGatlingTower",
    "AlliedHeavyArtilleryDefenseBase",
    "SovietDualPurposeCruiseMissileTurret",  
    "SovietBaseDefenseAdvanced",
    "JapanBaseDefenseAdvanced",
}

-- 帝国轻运兵车三形态（载员、清场、转化的排除口径）。
g_TargetGroupNames.Transport = {
    "JapanLightTransportVehicle",
    "JapanLightTransportVehicle_AntiTank",
    "JapanLightTransportVehicle_Kamikaze",
}

-- 三阵营各四形态 + 青龙战斗核心舰（龙船）八形态，共 20。
g_TargetGroupNames.MCV = {
    "AlliedMCV", "AlliedMCV_Enhanced", "AlliedMCV_Naval", "AlliedMCV_Enhanced_Naval",
    "SovietMCV", "SovietMCV_Enhanced", "SovietMCV_Naval", "SovietMCV_Enhanced_Naval",
    "JapanMCV", "JapanMCV_Enhanced", "JapanMCV_Naval", "JapanMCV_Enhanced_Naval",
    "CelestialMCV", "CelestialMCV_Enhanced", "CelestialMCV_Ground", "CelestialMCV_Naval",
    "CelestialMCV_Air", "CelestialMCV_Enhanced_Ground", "CelestialMCV_Enhanced_Naval",
    "CelestialMCV_Enhanced_Air",
}

-- 青龙战斗核心舰（MCV 的青龙子集；龙行天下技能召唤的也是这一族）。
g_TargetGroupNames.DragonShip = {
    "CelestialMCV", "CelestialMCV_Enhanced", "CelestialMCV_Ground", "CelestialMCV_Naval",
    "CelestialMCV_Air", "CelestialMCV_Enhanced_Ground", "CelestialMCV_Enhanced_Naval",
    "CelestialMCV_Enhanced_Air",
}

-- 非青龙的普通 MCV：仍按「基地车」排除在冰天雪地 / 九头蛇的目标池外；
g_TargetGroupNames.StandardMCV = {
    "AlliedMCV", "AlliedMCV_Enhanced", "AlliedMCV_Naval", "AlliedMCV_Enhanced_Naval",
    "SovietMCV", "SovietMCV_Enhanced", "SovietMCV_Naval", "SovietMCV_Enhanced_Naval",
    "JapanMCV", "JapanMCV_Enhanced", "JapanMCV_Naval", "JapanMCV_Enhanced_Naval",
}

-- 地编直接摆放在双方基地的 AI 阵营锚点 MCV（其它阵营的 MCV 不在此列）。
g_TargetGroupNames.AIAnchorMCV = { "AlliedMCV" }

-- 夜莺：旧代码按特殊释放载体特例排除，保持原口径。
g_TargetGroupNames.Nightingale = { "AlliedNightinaleHelicopter" }

-- 预设守护神名单（共八名）：4 个塔守护者 + 2 个海塔守卫，另加两个战役单位预设
-- JapanMechaKing7/8（不作塔守护神，先定身、第一回合删除）。
g_TargetGroupNames.PresetGuardian = {
    "overlord7", "overlord8", "t533", "t534",
    "Sea3ProtectShip7", "Sea3ProtectShip8",
    "JapanMechaKing7", "JapanMechaKing8",
}

g_TargetGroupNames.GuardianFormTemplate = {
    "Overlordtank", "JapanFortressShip", "JapanigaFortressShip",
}

-- 兵种双形态：转化符文按出生点归兵种（天狗/VX/心神/火箭天使算空军）。
g_TargetGroupNames.DualFormVehicleAir = {
    "JapanAntiInfantryVehicle",
    "JapanAntiInfantryVehicle_Enhanced",
    "JapanAntiInfantryVehicle_Enhanced_Water",
    "JapanAntiAirVehicleTech1",
    "JapanAntiAirVehicleTech1_Enhanced",
    "JapanAntiAirVehicleTech1_Enhanced_Water",
    "JapanMissileMechaAdvanced",
    "JapanMissileMechaAdvanced_Enhanced",
    "JapanMissileMechaAdvanced_Enhanced_Water",
}
g_TargetGroupNames.DualFormAirNavy = {
    "JapanAntiAirShip", "JapanAntiAirShip_Enhanced",
    "JapanFortressShip", "JapanGigaFortress_Land",
}
g_TargetGroupNames.DualFormInfantryAir = {
    "JapanAntiVehicleInfantryTech3",
}

-- 近战/贴身自爆单位（用户裁定 2026-11-16）：这些单位没有远程输出，
-- 海克斯侧凡是"要点名一个能打远处的单位"的地方（如虚幻武器的炮台池）都按这张表剔掉。
g_TargetGroupNames.MeleeUnit = {
    "AlliedScoutInfantry",                      -- 警犬
    "AlliedScoutInfantry_Enhanced",
    "SovietScoutInfantry",                      -- 战熊
    "SovietScoutInfantry_Enhanced",
    "JapanScoutInfantry",                       -- 爆裂机器人（蜻蜓）
    "JapanScoutInfantry_Enhanced",
    "JapanInterceptorAircraft",                 -- 樱花回天雷
    "JapanInterceptorAircraft_Enhanced",
    "JapanInterceptorAircraft_Ground",          -- 樱花回天雷（陆基形态）
    "JapanInterceptorAircraft_WarfactoryWater", -- 樱花回天雷（船坞/水上形态）
    "CelestialAntiVehicleVehicleTech4",         -- 破军金甲
    "CelestialAntiVehicleVehicleTech4_Enhanced",
    "CelestialAntiVehicleVehicleTech4_S01",
    "SovietBomberAircraft",                     -- 基洛夫飞艇
    "SovietBomberAircraft_Enhanced",
    "SovietBomberAircraft_Movie",
    "JapanSentinelVehicle",                     -- 钢铁浪人（近战格斗，衍生形态靠前缀匹配一并覆盖）
}

-- 近战判定：表内任一名字 + 它的衍生形态（前缀匹配）。
function g_IsMeleeUnitType(unitType)
    if unitType == nil then
        return false
    end
    local names = g_TargetGroupNames.MeleeUnit
    if names == nil then
        return false
    end
    for i = 1, getn(names), 1 do
        local name = names[i]
        if unitType == name or strfind(unitType, name) == 1 then
            return true
        end
    end
    return false
end

-- 无限火力开放的六族对空战斗机（基础型）及其全部形态。
g_TargetGroupNames.AmmoAircraftFamily = {
    "AlliedFighterAircraft", "AlliedInterceptorAircraft",
    "CelestialFighterAircraft", "CelestialInterceptorAircraft",
    "SovietFighterAircraft", "SovietInterceptorAircraft",
}
g_TargetGroupNames.InfiniteAmmoAircraft = {
    "AlliedFighterAircraft", "AlliedFighterAircraft_Enhanced",
    "AlliedFighterAircraft_WithTrailSomke",
    "AlliedInterceptorAircraft", "AlliedInterceptorAircraft_Enhanced",
    "CelestialFighterAircraft",
    "CelestialFighterAircraft_WithBlueTrailSomke",
    "CelestialFighterAircraft_WithRedTrailSomke",
    "CelestialFighterAircraft_WithTrailSomke",
    "CelestialFighterAircraft_WithWhiteTrailSomke",
    "CelestialInterceptorAircraft", "CelestialInterceptorAircraft_Enhanced",
    "SovietFighterAircraft", "SovietFighterAircraft_Enhanced",
    "SovietInterceptorAircraft", "SovietInterceptorAircraft_Enhanced",
}

function g_AppendTargetNames(dest, groupName)
    local names = g_TargetGroupNames[groupName]
    if names == nil then
        return dest
    end
    for i = 1, getn(names), 1 do
        tinsert(dest, names[i])
    end
    return dest
end

function g_CollectTargetNames(groupNames)
    local result = {}
    for i = 1, getn(groupNames), 1 do
        local names = g_TargetGroupNames[groupNames[i]]
        if names ~= nil then
            for j = 1, getn(names), 1 do
                tinsert(result, names[j])
            end
        end
    end
    return result
end

-- PureDraw 的 MCV 检测与其他排除口径统一读这张表。
g_MCVTypes = g_TargetGroupNames.MCV

-- 空军元帅苏霍伊的专用飞行编队。主口径是技能召唤登记（地编脚本生成时登记），
-- BASE 编队与 angel1..8/devil1..8 脚本名是出生回调早于登记时的后备判定。
g_AirMarshalTeamNames = {
    ["BASE"] = true,
    ["PlyrCivilian/BASE"] = true,
    ["PlyrCreeps/BASE"] = true,
}

function IsAirMarshalAircraft(unit)
    if unit == nil then
        return false
    end
    if IsSkillSummonedUnitId ~= nil and IsSkillSummonedUnitId(ObjectGetId(unit)) then
        return true
    end
    if g_AirMarshalTeamNames[ObjectTeamName(unit)] then
        return true
    end
    local unitId = ObjectGetId(unit)
    for i = 1, 8, 1 do
        local angelUnit = GetObjectByScriptName("angel" .. i)
        if angelUnit ~= nil and ObjectGetId(angelUnit) == unitId then
            return true
        end
        local devilUnit = GetObjectByScriptName("devil" .. i)
        if devilUnit ~= nil and ObjectGetId(devilUnit) == unitId then
            return true
        end
    end
    return false
end


g_SkillSummonedUnits = g_SkillSummonedUnits or {}

function RegisterSkillSummonedUnit(unit)
    if unit ~= nil and ObjectIsAlive(unit) then
        g_SkillSummonedUnits[ObjectGetId(unit)] = unit
    end
end

function IsSkillSummonedUnitId(objectId)
    local unit = g_SkillSummonedUnits[objectId]
    if unit == nil then
        return false
    end
    if not ObjectIsAlive(unit) or ObjectGetId(unit) ~= objectId then
        g_SkillSummonedUnits[objectId] = nil
        return false
    end
    return true
end

-- 塔摧毁进度  TODO
g_TowerDestroyProgress = 0;

-- 守护者系统必须在开局初始化。塔毁触发器不能依赖延迟启用的回合清场脚本。
g_TowerGuardianUnitIds = g_TowerGuardianUnitIds or {}
-- 地编原始展示体的对象 id。塔毁后 SpawnTowerGuardian 生成的守护神不在表里，
g_TowerGuardianDisplayIds = g_TowerGuardianDisplayIds or {}
g_FirstRoundGuardianDeleteNames = {
    "JapanMechaKing7", "JapanMechaKing8", "overlord7", "overlord8",
}
g_PinnedPresetGuardianNames = {
    "JapanMechaKing7", "JapanMechaKing8",
}

function RegisterTowerGuardian(unit)
    if ObjectIsAlive(unit) then
        g_TowerGuardianUnitIds[ObjectGetId(unit)] = 1
    end
end

function IsTowerGuardian(unit)
    return unit ~= nil and g_TowerGuardianUnitIds[ObjectGetId(unit)] ~= nil
end

-- 删掉/换掉守护者前必须解除登记：引擎会复用对象 id，留下的 id 会让新单位被当成守护者，
function UnregisterTowerGuardian(unit)
    if unit ~= nil and g_TowerGuardianUnitIds ~= nil then
        local objectId = ObjectGetId(unit)
        g_TowerGuardianUnitIds[objectId] = nil
        if g_TowerGuardianDisplayIds ~= nil then
            g_TowerGuardianDisplayIds[objectId] = nil
        end
    end
end

-- 八个预设守护神统一判定：先查动态登记（塔毁后召唤的），再按固定脚本名兜底
-- （塔未毁时的展示体，以及引擎回收 id 后仍按名字命中的同名单位）。
function g_IsPresetGuardianUnitId(objectId)
    if objectId == nil then
        return false
    end
    if g_TowerGuardianUnitIds ~= nil and g_TowerGuardianUnitIds[objectId] ~= nil then
        return true
    end
    if GetObjectByScriptName == nil then
        return false
    end
    for i = 1, getn(g_TargetGroupNames.PresetGuardian), 1 do
        local preset = GetObjectByScriptName(g_TargetGroupNames.PresetGuardian[i])
        if preset ~= nil and ObjectGetId(preset) == objectId then
            return true
        end
    end
    return false
end

function g_IsPresetGuardianUnit(unit)
    if unit == nil then
        return false
    end
    return g_IsPresetGuardianUnitId(ObjectGetId(unit))
end

-- 海塔守卫要到解锁 T4 舰后才由脚本创建，加载期按名字取不到，只登记已存在的展示体。
for i = 1, getn(g_TargetGroupNames.PresetGuardian), 1 do
    local preset = GetObjectByScriptName(g_TargetGroupNames.PresetGuardian[i])
    if preset ~= nil then
        RegisterTowerGuardian(preset)
        g_TowerGuardianDisplayIds[ObjectGetId(preset)] = true
    end
end

-- 后续 GetIllusoryParkPosition 只读这份快照，缺快照才落到自己的静态坐标兜底。
g_TowerGuardianParkAnchorNames = { "overlord7", "overlord8" }
g_TowerGuardianPresetPositions = g_TowerGuardianPresetPositions or {}
if not g_TowerGuardianPresetPositionsCaptured then
    g_TowerGuardianPresetPositionsCaptured = true
    for i = 1, getn(g_TowerGuardianParkAnchorNames), 1 do
        local anchorName = g_TowerGuardianParkAnchorNames[i]
        local anchor = GetObjectByScriptName(anchorName)
        if anchor ~= nil and ObjectIsAlive(anchor) then
            local x, y, z = ObjectGetPosition(anchor)
            if x ~= nil and y ~= nil then
                g_TowerGuardianPresetPositions[anchorName] = {
                    X = x, Y = y, Z = z or 0,
                }
            end
        end
    end
end

-- 开局到第一回合之间先取消其移动命令并钉住，只禁止移动、允许转向；玩家通过符文生成的
-- JapanMechaKing 叫 MechaKingSpawn_*，不在此名单里，仍可正常行动。
for i = 1, getn(g_PinnedPresetGuardianNames), 1 do
    local preset = GetObjectByScriptName(g_PinnedPresetGuardianNames[i])
    if preset ~= nil and ObjectIsAlive(preset) then
        ExecuteAction("NAMED_STOP", preset)
        ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", preset,
            "IMMOBILE_ALLOW_ROTATE", 1)
    end
end

-- LuaBridge 的全局函数不能捕获外层 local，过滤器也必须放在全局作用域。
g_TowerAreaKillFilter = CreateObjectFilter({
    Relationship="SAME_PLAYER",
    Include="SELECTABLE",
    Exclude="STRUCTURE",
})

function KillPlayerUnitsInAreaExceptTowerGuardians(playerReference, areaName)
    local units, count = ObjectFindObjects(playerReference, nil, g_TowerAreaKillFilter)
    for i = 1, count, 1 do
        if not IsTowerGuardian(units[i])
            and EvaluateCondition("NAMED_INSIDE_AREA", units[i], areaName) then
            ExecuteAction("NAMED_KILL", units[i])
        end
    end
end

function ToggleTowerGuardianFortress(objectName, objectId, state)
    local fortress = GetObjectByScriptName(objectName)
    if ObjectIsAlive(fortress)
        and ObjectGetId(fortress) == objectId
        and IsTowerGuardian(fortress) then
        ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", objectName,
            "TRANSFORMATION_TOGGLE_STATE", state)
        SchedulerModule.delay_call(ToggleTowerGuardianFortress, 75,
            { objectName, objectId, 1 - state })
    end
end


function SpawnTowerGuardian(objectName, objectType, sourceTeam, attackTeam,
    spawnWaypoint, scale, orientation, infoBoxText, isFortress)
    local position = exWaypointGetPos(spawnWaypoint)
    ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", objectName,
        objectType, sourceTeam,
        { X=position[1], Y=position[2], Z=position[3] + 5 }, orientation)

    local guardian = GetObjectByScriptName(objectName)
    if not ObjectIsAlive(guardian) then
        return
    end

    local guardianId = ObjectGetId(guardian)
    RegisterTowerGuardian(guardian)
    g_TowerGuardianDisplayIds[guardianId] = nil
    exObjectSetFixedScale(guardianId, scale)
    TextDoActionLocalized("NAMED_SHOW_INFOBOX", objectName, infoBoxText, "0", "")

    if isFortress then
        ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY", objectName,
            "Command_ToggleJapanFortressShipTransformMode")
        ExecuteAction("UNIT_CLEAR_MODELCONDITION", objectName, "USER_1")
        ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", objectName,
            "TRANSFORMATION_TOGGLE_STATE", 0)
        SchedulerModule.delay_call(ToggleTowerGuardianFortress, 75,
            { objectName, guardianId, 1 })
    end

    -- 原本靠地编 ATTACK__7/8 的 TEAM_SET_EXPERIENCE_POINTS("ATTACK", 99999) 满星，
    -- 那条会连带给一切进 ATTACK 队的新单位强行升星，已删除；守护神改为 lua 直接指定 5 星。
    for levelindex = 1, 5, 1 do
        ExecuteAction("UNIT_GAIN_LEVEL", guardian, 1)
    end

    ExecuteAction("TEAM_MERGE_INTO_TEAM", sourceTeam, attackTeam)
end

function ReplaceTowerGuardian(objectName, objectType, sourceTeam, attackTeam,
    spawnWaypoint, scale, orientation, infoBoxText, isFortress)
    local displayUnit = GetObjectByScriptName(objectName)
    -- 展示体还在（哪怕正在死亡动画里）就先解除登记并删掉：同名对象必须先腾出来。
    if displayUnit ~= nil then
        UnregisterTowerGuardian(displayUnit)
        ExecuteAction("NAMED_DELETE", displayUnit)
    end

    -- 展示体已经不在了也要照常生成
    SchedulerModule.delay_call(SpawnTowerGuardian, 1, {
        objectName, objectType, sourceTeam, attackTeam,
        spawnWaypoint, scale, orientation, infoBoxText, isFortress
    })
end

function g_RemoveFirstRoundGuardianDisplays()
    for i = 1, getn(g_FirstRoundGuardianDeleteNames), 1 do
        local unit = GetObjectByScriptName(g_FirstRoundGuardianDeleteNames[i])
        if unit ~= nil and ObjectIsAlive(unit)
            and g_TowerGuardianDisplayIds[ObjectGetId(unit)] then
            UnregisterTowerGuardian(unit)
            ExecuteAction("NAMED_DELETE", unit)
        end
    end
end

-- 玩家建筑无碰撞（NO_COLLISIONS）：P1~P8 名下建筑周期补状态，中间 AI（PlyrCivilian/PlyrCreeps）不算。

-- 扫描周期：15 帧 = 1 秒，75 帧 = 5 秒（与 RescueBlockedProductions 的解卡周期同频）。
g_BuildingNoCollisionsIntervalFrames = g_BuildingNoCollisionsIntervalFrames or 15 * 5

-- 额外归属：默认空（中间 AI 的塔不动）。加 "PlyrCivilian"/"PlyrCreeps" 可一并处理。
g_BuildingNoCollisionsExtraOwnerNames = g_BuildingNoCollisionsExtraOwnerNames or {}

-- 全图建筑。DEBRIS 是残骸，不算建筑。
g_BuildingNoCollisionsFilter = g_BuildingNoCollisionsFilter or CreateObjectFilter({
    Rule = "ANY",
    Include = "STRUCTURE",
    Exclude = "DEBRIS",
})

-- 归属判定：只认 P1~P8（Player_1..Player_8）。
-- PlyrCivilian / PlyrCreeps / Neutral 等其它脚本名一律不算。
function g_IsBuildingNoCollisionsOwner(ownerName)
    if type(ownerName) ~= "string" then
        return false
    end
    if g_BuildingNoCollisionsExtraOwnerNames[ownerName] then
        return true
    end
    if g_PlayerNameToIndex ~= nil and g_PlayerNameToIndex[ownerName] ~= nil then
        return true
    end
    -- g_PlayerNameToIndex 还没加载时的兜底（本文件正常会先定义它）。
    return strfind(ownerName, "^Player_[1-8]$") ~= nil
end

-- 扫一轮：把还没 NO_COLLISIONS 的玩家建筑补上，返回本轮补了多少个。
function g_BuildingNoCollisionsSweep()
    local structures, count = ObjectFindObjects(nil, nil, g_BuildingNoCollisionsFilter)
    if structures == nil then
        return 0
    end
    if type(count) ~= "number" then
        count = getn(structures)
    end
    local appliedCount = 0
    for i = 1, count, 1 do
        local structure = structures[i]
        if structure ~= nil
            and g_IsBuildingNoCollisionsOwner(ObjectPlayerScriptName(structure))
            and not EvaluateCondition("UNIT_HAS_OBJECT_STATUS", structure, "NO_COLLISIONS") then
            ObjectSetObjectStatus(structure, "NO_COLLISIONS")
            appliedCount = appliedCount + 1
        end
    end
    return appliedCount
end

-- === 玩家建筑无敌（血量口径）===
g_BuildingInvincibleMaxHealth = g_BuildingInvincibleMaxHealth or 100000000

function g_MakePlayerBuildingsInvincible()
    if exObjectGetMaxHealth == nil then
        return 0
    end
    local structures, count = ObjectFindObjects(nil, nil, g_BuildingNoCollisionsFilter)
    if structures == nil then
        return 0
    end
    if type(count) ~= "number" then
        count = getn(structures)
    end
    local appliedCount = 0
    for i = 1, count, 1 do
        local structure = structures[i]
        if structure ~= nil
            and g_IsBuildingNoCollisionsOwner(ObjectPlayerScriptName(structure)) then
            local objectId = ObjectGetId(structure)
            local maxHealth = exObjectGetMaxHealth(objectId)
            -- 蓄元鼎例外：它的机制就是「缓慢掉血 → 死亡返还资金」，顶成 1 亿血以后永远死不了、
            local isBattery = g_CelestialBatteryIds ~= nil
                and g_CelestialBatteryIds[objectId] ~= nil
            if not isBattery
                and maxHealth ~= nil and maxHealth < g_BuildingInvincibleMaxHealth then
                -- 建筑大多是玩家造出来的，没有脚本名，只能用 SET_UNIT_REFERENCE 现设引用名
                -- （同款写法见 HextechRune/04_buff.lua 的 ClampRagnarokUnitHealth）。
                local reference = "building_invincible_" .. objectId
                ExecuteAction("SET_UNIT_REFERENCE", reference, structure)
                -- 第三个参数 TRUE = 连当前血量一起顶满；没顶满时再按百分比补一刀。
                ExecuteAction("NAMED_SET_MAX_HEALTH", reference,
                    g_BuildingInvincibleMaxHealth, "TRUE")
                local currentHealth = exObjectGetCurrentHealth(objectId)
                if currentHealth ~= nil
                    and currentHealth < g_BuildingInvincibleMaxHealth then
                    ExecuteAction("UNIT_SET_HEALTH", reference, 100)
                end
                appliedCount = appliedCount + 1
            end
        end
    end
    return appliedCount
end

-- mainloop 每帧调用；只在首帧注册一次：先立即扫一遍，之后交给 SchedulerModule 每 75 帧跑一次。
-- 不在加载期直接注册，是因为本节点的加载顺序可能早于 baselib/SchedulerModule。
function g_BuildingNoCollisionsTick()
    if g_BuildingNoCollisionsRegistered == 1 then
        return
    end
    if SchedulerModule == nil or SchedulerModule.call_every_x_frame == nil then
        return
    end
    g_BuildingNoCollisionsRegistered = 1
    g_BuildingNoCollisionsSweep()
    g_MakePlayerBuildingsInvincible()
    SchedulerModule.call_every_x_frame(g_BuildingNoCollisionsSweep,
        g_BuildingNoCollisionsIntervalFrames, nil)
    SchedulerModule.call_every_x_frame(g_MakePlayerBuildingsInvincible,
        g_BuildingNoCollisionsIntervalFrames, nil)
end

-- === 卖船区（地编脚本树 GAME/SHIPMONEY 的 GETSHIP__7 / GETSHIP__8）===
--   · 一次只扫一遍「全图舰船」（Include=SHIP，物量很小），按脚本名认归属，
g_SellShipZones = {
    -- 天使侧（side 8 = PlyrCreeps）的卖船区，卖掉的船给天使侧各座席发钱
    { Owner = "PlyrCreeps", Area = "BRsea7", Side = 8 },
    -- 恶魔侧（side 7 = PlyrCivilian）的卖船区
    { Owner = "PlyrCivilian", Area = "BRsea8", Side = 7 },
}
g_SellShipMoney = 300
g_SellShipScanIntervalFrames = 30
g_SellShipNextScanFrame = g_SellShipNextScanFrame or 0
g_SellShipDisabledWBScripts = g_SellShipDisabledWBScripts or 0

g_SellShipFilter = g_SellShipFilter or CreateObjectFilter({
    Rule = "ANY",
    Include = "SHIP",
})

-- === 多形态单位白名单===
g_TargetGroupNames.SellShipExtraName = {
    -- 帝国 海翼 / 天翼：潜艇 ↔ 飞机双形态共用 JapanAntiAirShip* 模板，
    -- 升空后带 AIRBORNE_TARGET，老口径会把它当成「天上的飞机」跳过。
    "JapanAntiAirShip",
    -- 盟军 ACV：船厂产的水陆两栖形态是 AlliedAntiInfantryVehicle_Transport
    -- （引擎大类是载具，Include=SHIP 抓不到；陆地形态 _Ground 进不了水区）。
    "AlliedAntiInfantryVehicle",
    -- 帝国海啸坦克水上形态 JapanAntiVehicleVehicleTech1_Naval（两栖坦克，落水后算海军）。
    "JapanAntiVehicleVehicleTech1_Naval",
    -- 苏联磁爆快艇（T1 海军）：_Enhanced / _AirAssault 两个形态一并覆盖。
    "SovietAntiNavyShipTech1",
    -- 盟军突袭驱逐舰（水陆两栖）。
    "AlliedAntiNavyShipTech1",
    -- 苏联牛蛙战车：水面形态 SovietAntiAirShip，陆地形态 _Ground。
    "SovietAntiAirShip",
    -- 神州磁弩防空系统 ↔ 磁弩高射炮（近防形态），同族两个形态一起覆盖。
    "CelestialShipNearDefense",
    -- 神州凌波系列（凌波护卫战车水陆形态 / 火力支援 / 龙息炮 / 青锋两栖导弹战车
    -- CelestialWaveriderIFV_ATGM），实测都带两栖形态。
    "CelestialWaveriderIFV",
}

function g_IsSellShipExtraName(unitType)
    if unitType == nil then
        return false
    end
    local names = g_TargetGroupNames.SellShipExtraName
    if names == nil then
        return false
    end
    for i = 1, getn(names), 1 do
        local name = names[i]
        if unitType == name or strfind(unitType, name) == 1 then
            return true
        end
    end
    return false
end

-- 第二趟扫描用：白名单里那些模板的引擎大类可能是载具（海啸 _Naval / 凌波 / ACV 水上形态）而不是船。
g_SellShipExtraScanFilter = g_SellShipExtraScanFilter or CreateObjectFilter({
    Rule = "ANY",
    Include = "VEHICLE HUGE_VEHICLE AIRCRAFT",
})

function g_SellShipDisableWBScripts()
    if g_SellShipDisabledWBScripts == 1 then
        return
    end
    g_SellShipDisabledWBScripts = 1
    -- 裸脚本 id 就够（与 exEnableWBScript("DeathMode") / exDisableWBScript("NATURALUNLOCK__1") 同一种写法）。
    exDisableWBScript("GETSHIP__7")
    exDisableWBScript("GETSHIP__8")
end

-- onlyExtra == 1 表示这一趟只处理白名单里的多形态单位（其余对象直接跳过）。
function g_SellShipProcessList(filter, onlyExtra)
    if filter == nil then
        return 0
    end
    local ships, count = ObjectFindObjects(nil, nil, filter)
    if ships == nil then
        return 0
    end
    if type(count) ~= "number" then
        count = getn(ships)
    end

    local sold = 0
    for i = 1, count, 1 do
        local ship = ships[i]
        local isExtra = false
        if ship ~= nil then
            -- 白名单判定放在最前面：第二趟扫的是全图载具，先按模板名筛掉绝大多数再谈别的。
            isExtra = g_IsSellShipExtraName(ObjectTemplateName(ship))
            if onlyExtra == 1 and not isExtra then
                ship = nil
            end
        end
        if ship ~= nil and ObjectIsAlive(ship) then
            local ownerName = ObjectPlayerScriptName(ship)
            local zone = nil
            for z = 1, getn(g_SellShipZones), 1 do
                if g_SellShipZones[z].Owner == ownerName then
                    zone = g_SellShipZones[z]
                    break
                end
            end
            -- 排除 AIRBORNE_TARGET —— 飞行形态的模板是船，但在天上不该被卖；
            if zone ~= nil
                and (isExtra
                    or not EvaluateCondition("UNIT_HAS_OBJECT_STATUS", ship, "AIRBORNE_TARGET"))
                and EvaluateCondition("NAMED_INSIDE_AREA", ship, zone.Area) then
                -- 与原实现一样走「击杀」：死亡事件、掉落、播报口径都不变。
                ExecuteAction("NAMED_KILL", ship)
                sold = sold + 1
                -- 每卖一艘结算一次；座席表按阵营号取（4v4 与 3v3 各自的座席表都自动对得上）。
                local seats = nil
                if g_SideSeatsOf ~= nil then
                    seats = g_SideSeatsOf(zone.Side)
                end
                if seats ~= nil then
                    for s = 1, getn(seats), 1 do
                        ExecuteAction("PLAYER_GIVE_MONEY", "Player_" .. seats[s], g_SellShipMoney)
                    end
                end
            end
        end
    end
    return sold
end

-- 返回本轮卖掉的船数。
function g_SellShipSweep()
    g_SellShipDisableWBScripts()

    local frame = GetFrame()
    if frame < g_SellShipNextScanFrame then
        return 0
    end
    g_SellShipNextScanFrame = frame + g_SellShipScanIntervalFrames

    return g_SellShipProcessList(g_SellShipFilter, 0)
        + g_SellShipProcessList(g_SellShipExtraScanFilter, 1)
end

-- mainloop 每帧调用；只注册一次周期扫描（不在加载期注册，理由同 g_BuildingNoCollisionsTick）。
function g_SellShipTick()
    g_SellShipDisableWBScripts()
    if g_SellShipRegistered == 1 then
        return
    end
    if SchedulerModule == nil or SchedulerModule.call_every_x_frame == nil then
        return
    end
    g_SellShipRegistered = 1
    SchedulerModule.call_every_x_frame(g_SellShipSweep, g_SellShipScanIntervalFrames, nil)
end

-- === 停用「最前方的苏霍伊把后方载具空投到前线」（早期防堵车手段）===
function g_DisableLegacySukhoiAirdrop()
    if g_LegacySukhoiAirdropDisabled == 1 then
        return
    end
    g_LegacySukhoiAirdropDisabled = 1
    exDisableWBScript("AIRDROP__7")
    exDisableWBScript("AIRDROP__8")
end

-- === 回合内「后排 → 前线」自动搬运 ===
-- 讲解见 analysis/地图注释说明文档.md 附录 A.86（额度公式、回合末保证、摊帧、各字段含义）。
g_RearPush = g_RearPush or {}
g_RearPush.Enable = 1                 -- 总开关：0 = 整体关闭
g_RearPush.StartDelaySeconds = 55     -- 回合开始后多少秒开始搬（窗口 = 回合长度 − 55 秒）
g_RearPush.TickFrames = 15            -- 每秒额度多少帧内摊完（15 帧 = 1 秒 @15fps）
g_RearPush.DefaultRoundSeconds = 60   -- 还没量到上一回合时长时先按这个估（只影响第 1、2 回合）
g_RearPush.MinPerTick = 1             -- 每秒额度下限（区内非空时）
g_RearPush.MaxPerTick = 0             -- 每秒额度上限；0 = 不限
g_RearPush.LandingTries = 4           -- 随机落点重试次数
g_RearPush.LandingMargin = 12         -- 落点内缩（四块区的顶点有几格抖动，内缩后必定在区内）
g_RearPush.MinTowerDist = 90          -- 落点离自家一塔的最小距离
g_RearPush.DisableLegacySukhoiAirdrop = 0  -- 1 = 额外从 lua 侧强制停掉旧的苏霍伊空投（默认靠地编 IsActive=false）
g_LegacySukhoiAirdropDisabled = g_LegacySukhoiAirdropDisabled or 0
g_RearPushRound = nil
g_RearPushNextFrame = nil
g_RearPushScanFrame = nil             -- 本次扫描所在帧（算「本秒还剩几帧」用）
g_RearPushQueue = {}                  -- [配对序号] = { units = {...}, next = 1, front, rect }
g_RearPushRoundStartFrame = nil       -- 本回合开始（lvc 翻页）那一帧
g_RearPushLastRoundFrames = nil       -- 上一回合实测时长（帧），用来预测本回合何时结束
g_RearPushAnnounceDone = nil          -- 本回合的开窗公告是否已播

-- 四组配对。Back / Front 与地编区域同名；BackBox 是后排区的外接矩形，
-- 只用来做便宜预筛（真正判定仍走 NAMED_INSIDE_AREA，区域形状随便改都跟得上）。
g_RearPushPairs = {
    { Owner = "PlyrCivilian", Back = "BRland7", Front = "Fland7",
      BackBox = { X1 = 959, Y1 = 1783, X2 = 2549, Y2 = 3874 } },
    { Owner = "PlyrCivilian", Back = "BRsea7", Front = "Fsea7",
      BackBox = { X1 = -78, Y1 = 3860, X2 = 2095, Y2 = 5658 } },
    { Owner = "PlyrCreeps", Back = "BRland8", Front = "Fland8",
      BackBox = { X1 = 4501, Y1 = 1775, X2 = 6071, Y2 = 3857 } },
    { Owner = "PlyrCreeps", Back = "BRsea8", Front = "Fsea8",
      BackBox = { X1 = 4999, Y1 = 3855, X2 = 7183, Y2 = 5639 } },
}

-- 前排落点区的外接矩形（与地编里那 4 块区同坐标；改了区域要同步改这里）。
-- TX/TY = 自家一塔（或海塔）的位置，落点要避开它；FX/FY = 兜底落点（一定在区域里）。
g_RearPushRect = {
    Fland7 = { X1 = 2891, Y1 = 2052, X2 = 3226, Y2 = 3569, TX = 2906, TY = 2814, FX = 3010, FY = 2814 },
    Fland8 = { X1 = 3806, Y1 = 2042, X2 = 4171, Y2 = 3563, TX = 4159, TY = 2814, FX = 4050, FY = 2814 },
    Fsea7  = { X1 = 2494, Y1 = 4011, X2 = 2984, Y2 = 5508, TX = 2692, TY = 4796, FX = 2760, FY = 4796 },
    Fsea8  = { X1 = 4101, Y1 = 4014, X2 = 4625, Y2 = 5495, TX = 4410, TY = 4789, FX = 4340, FY = 4789 },
}

g_RearPushFilter = g_RearPushFilter or nil

-- 只搬单位：排除建筑；AI 锚点 MCV / 运输机 / 夜莺不碰（与清场脚本同一套排除）。
function g_GetRearPushFilter()
    if g_RearPushFilter == nil then
        g_RearPushFilter = CreateObjectFilter({
            Rule = "ANY",
            ExcludeThing = g_CollectTargetNames({ "Transport", "Nightingale", "AIAnchorMCV" }),
            Include = "SELECTABLE",
            Exclude = "STRUCTURE",
        })
    end
    return g_RearPushFilter
end

-- [a, b] 闭区间随机整数
function g_RearPushRandInt(a, b)
    if b <= a then
        return a
    end
    return a + floor(GetRandomNumber() * (b - a + 1))
end

function g_RearPushInBox(box, x, y)
    return x >= box.X1 and x <= box.X2 and y >= box.Y1 and y <= box.Y2
end

-- 每秒额度 = ceil(存量 / 距回合结束还剩几秒)：剩余 1 秒时就是「剩下的全搬」。
-- 回合长度优先取上一回合实测值（只增不减 ⇒ 截止线偏早，只会提前搬完），量不到时按 DefaultRoundSeconds。
function g_RearPushBatchSize(available)
    if available <= 0 then
        return 0
    end
    local left = 1
    if g_RearPushRoundStartFrame ~= nil then
        local roundFrames = g_RearPushLastRoundFrames
        if roundFrames == nil then
            roundFrames = g_RearPush.DefaultRoundSeconds * g_RearPush.TickFrames
        end
        left = floor((g_RearPushRoundStartFrame + roundFrames - GetFrame())
            / g_RearPush.TickFrames)
        if left < 1 then
            left = 1
        end
    end
    local n = floor((available + left - 1) / left)   -- 等价于 ceil(available / left)
    if n < g_RearPush.MinPerTick then
        n = g_RearPush.MinPerTick
    end
    if g_RearPush.MaxPerTick > 0 and n > g_RearPush.MaxPerTick then
        n = g_RearPush.MaxPerTick
    end
    if n > available then
        n = available
    end
    return n
end

-- 把一只单位搬到前排落点区。**只写 x/y，不写高度**：引擎自己会把单位贴到地形高度
function g_RearPushMoveOne(unit, frontArea, rect)
    local x, y = ObjectGetPosition(unit)
    if x == nil then
        return false
    end
    local m = g_RearPush.LandingMargin
    local loX, hiX = rect.X1 + m, rect.X2 - m
    local loY, hiY = rect.Y1 + m, rect.Y2 - m
    for i = 1, g_RearPush.LandingTries, 1 do
        local nx = g_RearPushRandInt(loX, hiX)
        local ny = g_RearPushRandInt(loY, hiY)
        local dx = nx - rect.TX
        local dy = ny - rect.TY
        if (dx * dx + dy * dy) >= (g_RearPush.MinTowerDist * g_RearPush.MinTowerDist) then
            ObjectSetPosition(unit, nx, ny)
            -- 顶点有几格抖动，这里再问一句区域兜底；不合格就再抽一次
            if EvaluateCondition("NAMED_INSIDE_AREA", unit, frontArea) then
                return true
            end
        end
    end
    -- 兜底：贴到自家一塔前方（这个位置一定在区域内）。
    ObjectSetPosition(unit, rect.FX, rect.FY)
    return false
end

-- 需要返航换弹的空军：**一律不搬运**（不看弹量，只按模板名认人）。
-- 判定走引擎侧过滤器（IncludeThing），所以派生形态必须逐字写全 —— 本图其它过滤器同规矩，
-- Evacuate 命令，但**不是弹药机**，实测不该拦，故意不收。
g_RearPushRearmVariants = {
    "AlliedAntiGroundAircraft",
    "AlliedAntiStructureBomberAircraft",
    "AlliedAntiStructureBomberAircraft_Enhanced",
    "AlliedAvengerAttackAircraft",
    "AlliedBomberAircraft",
    "AlliedFighterAircraft",
    "AlliedFighterAircraft_Enhanced",
    "AlliedFighterAircraft_WithTrailSomke",
    "AlliedInterceptorAircraft",
    "AlliedInterceptorAircraft_Enhanced",
    "AlliedInterceptorAircraftTech3",
    "CelestialBomberAircraft",
    "CelestialBomberAircraft_Enhanced",
    "CelestialBomberAircraft_ChangeMode",
    "CelestialBomberAircraft_RandomChangeMode",
    "CelestialFighterAircraft",
    "CelestialFighterAircraft_WithBlueTrailSomke",
    "CelestialFighterAircraft_WithRedTrailSomke",
    "CelestialFighterAircraft_WithTrailSomke",
    "CelestialFighterAircraft_WithWhiteTrailSomke",
    "CelestialInterceptorAircraft",
    "CelestialInterceptorAircraft_Enhanced",
    "SovietAntiGroundAttacker",
    "SovietAntiGroundAttacker_Enhanced",
    "SovietFighterAircraft",
    "SovietFighterAircraft_Enhanced",
    "SovietInterceptorAircraft",
    "SovietInterceptorAircraft_Enhanced",
}

g_RearPushRearmFilter = g_RearPushRearmFilter or nil
function g_GetRearPushRearmFilter()
    if g_RearPushRearmFilter == nil then
        g_RearPushRearmFilter = CreateObjectFilter({
            Rule = "ANY",
            IncludeThing = g_RearPushRearmVariants,
        })
    end
    return g_RearPushRearmFilter
end

-- 每秒扫一次全图建 4 条待搬队列（搬运由 g_RearPushPumpQueue 摊到帧里）。
function g_RearPushBuildQueue()
    -- 先摆满 4 条空队列：某组这一秒为 0 只时也不能把数组挖空，否则 getn 会截断后续组。
    g_RearPushQueue = {}
    for p = 1, getn(g_RearPushPairs), 1 do
        g_RearPushQueue[p] = { units = {}, next = 1 }
    end
    local list, total = ObjectFindObjects(nil, nil, g_GetRearPushFilter())
    if list == nil or total == nil or total <= 0 then
        return
    end
    -- 换弹机名单：按模板名精确匹配（含全部衍生形态），命中的一律不搬。
    local rearmIds = {}
    local rearmList, rearmCount = ObjectFindObjects(nil, nil, g_GetRearPushRearmFilter())
    if rearmList ~= nil and rearmCount ~= nil then
        for i = 1, rearmCount, 1 do
            if rearmList[i] ~= nil then
                rearmIds[ObjectGetId(rearmList[i])] = true
            end
        end
    end
    -- 一次全图扫描，顺手按四组后排区分桶
    local buckets = {}
    for i = 1, getn(g_RearPushPairs), 1 do
        buckets[i] = {}
    end
    for i = 1, total, 1 do
        local unit = list[i]
        if unit ~= nil and ObjectIsAlive(unit)
                and (g_IsPresetGuardianUnit == nil or not g_IsPresetGuardianUnit(unit)) then
            local x, y = ObjectGetPosition(unit)
            if x ~= nil then
                for p = 1, getn(g_RearPushPairs), 1 do
                    local pair = g_RearPushPairs[p]
                    if g_RearPushInBox(pair.BackBox, x, y)
                            and EvaluateCondition("NAMED_INSIDE_AREA", unit, pair.Back) then
                        -- 摸进后排的敌对单位、玩家 Player_x 的单位一律不动；换弹机（含衍生形态）一律不搬。
                        if ObjectPlayerScriptName(unit) == pair.Owner
                                and rearmIds[ObjectGetId(unit)] == nil then
                            tinsert(buckets[p], unit)
                        end
                        break
                    end
                end
            end
        end
    end
    -- 逐组抽本秒额度，部分洗牌后入队
    for p = 1, getn(g_RearPushPairs), 1 do
        local pair = g_RearPushPairs[p]
        local rect = g_RearPushRect[pair.Front]
        local bucket = buckets[p]
        if rect ~= nil and bucket ~= nil then
            local n = g_RearPushBatchSize(getn(bucket))
            local picked = {}
            for k = 1, n, 1 do
                local j = k + g_RearPushRandInt(0, getn(bucket) - k)
                local tmp = bucket[k]
                bucket[k] = bucket[j]
                bucket[j] = tmp
                tinsert(picked, bucket[k])
            end
            if getn(picked) > 0 then
                g_RearPushQueue[p] = { units = picked, next = 1,
                                       front = pair.Front, rect = rect }
            end
        end
    end
end

-- 把队列摊到「本秒剩下的帧」里：每帧只搬 ceil(队列剩余 / 剩余帧数)。
function g_RearPushPumpQueue(frame)
    if g_RearPushScanFrame == nil then
        return
    end
    local framesLeft = g_RearPush.TickFrames - (frame - g_RearPushScanFrame) + 1
    if framesLeft < 1 then
        framesLeft = 1
    end
    for p = 1, getn(g_RearPushQueue), 1 do
        local q = g_RearPushQueue[p]
        if q ~= nil then
            local count = getn(q.units) - q.next + 1
            if count > 0 then
                local n = floor((count + framesLeft - 1) / framesLeft)
                for k = 1, n, 1 do
                    local unit = q.units[q.next]
                    q.next = q.next + 1
                    -- 扫描到搬运之间隔了最多 1 秒，中途死掉的跳过。
                    if unit ~= nil and ObjectIsAlive(unit) then
                        g_RearPushMoveOne(unit, q.front, q.rect)
                    end
                end
            end
        end
    end
end

-- mainloop 每帧调用：lvc 翻页就重置窗口起点；到点扫一次建队列，其余帧把队列摊完。
function g_RearPushTick()
    if g_RearPush == nil then
        return
    end
    -- 备用开关，默认 0（真正的停用在 ScriptsData.json 的 AIRDROP__7/__8 → FINDSIN IsActive=false）
    if g_RearPush.DisableLegacySukhoiAirdrop == 1 and g_DisableLegacySukhoiAirdrop ~= nil then
        g_DisableLegacySukhoiAirdrop()
    end
    if g_RearPush.Enable ~= 1 then
        return
    end
    local round = exCounterGetByName("lvc")
    if round == nil or round < 1 then
        return
    end
    local frame = GetFrame()
    if g_RearPushRound ~= round then
        -- 新回合：StartDelaySeconds 秒后才开始搬（截止线由 g_RearPushBatchSize 按回合剩余时间反算）
        if g_RearPushRoundStartFrame ~= nil and g_RearPushRound ~= nil
                and g_RearPushRound >= 2 then
            g_RearPushLastRoundFrames = frame - g_RearPushRoundStartFrame
        end
        g_RearPushRoundStartFrame = frame
        g_RearPushRound = round
        g_RearPushNextFrame = frame + g_RearPush.StartDelaySeconds * 15
        g_RearPushScanFrame = nil
        g_RearPushQueue = {}
        g_RearPushAnnounceDone = nil
        return
    end
    if g_RearPushNextFrame == nil then
        return
    end
    if frame < g_RearPushNextFrame then
        -- 本秒内：继续把上一步建的队列摊完
        g_RearPushPumpQueue(frame)
        return
    end
    -- 开窗那一帧全屏播一条公告（每回合一次）
    if g_RearPushAnnounceDone ~= 1 then
        g_RearPushAnnounceDone = 1
        exAddTextToPublicBoard(
            Localization.get("alert.rear_push.start", g_RearPush.StartDelaySeconds), 8)
    end
    -- 到点：扫一次建队列，当帧就搬掉 1/剩余帧数
    g_RearPushNextFrame = frame + g_RearPush.TickFrames
    g_RearPushScanFrame = frame
    g_RearPushBuildQueue()
    g_RearPushPumpQueue(frame)
end
