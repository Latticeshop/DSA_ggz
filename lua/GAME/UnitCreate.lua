-- 讲解见 analysis/地图注释说明文档.md 附录 A.31

g_UnitCreateEventFunc = {}

-- A unit template may participate in several independent systems. Keep every callback
-- instead of letting the last registration silently replace earlier behaviour.
function RegisterUnitCreateCallback(unitType, callback)
    local unitHash = unitType
    if type(unitType) == "string" then
        exObjectRegisterCreateEvent(unitType)
        unitHash = FastHash(unitType)
    end
    local registered = g_UnitCreateEventFunc[unitHash]
    if registered == nil then
        g_UnitCreateEventFunc[unitHash] = callback
    elseif type(registered) == "function" then
        g_UnitCreateEventFunc[unitHash] = { registered, callback }
    else
        tinsert(registered, callback)
    end
end

g_CelestialDF41LimitFilter = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = { "CelestialDF41" },
})

function EnforceCelestialDF41PerPlayerLimit()
    local units, count = ObjectFindObjects(nil, nil, g_CelestialDF41LimitFilter)
    local playerDF41Count = {}
    for i = 1, count, 1 do
        local unit = units[i]
        local ownerPlayerName = ObjectPlayerScriptName(unit)
        local playerIndex = g_PlayerNameToIndex[ownerPlayerName]
        if playerIndex ~= nil then
            local limit = 1
            if GetPlayerDF41BuildLimit ~= nil then
                limit = GetPlayerDF41BuildLimit(playerIndex)
            else
                local extraQuota = 0
                if g_HextechDF41ExtraQuota ~= nil then
                    extraQuota = g_HextechDF41ExtraQuota[playerIndex]
                    if extraQuota == true then
                        extraQuota = 1
                    end
                    extraQuota = tonumber(extraQuota) or 0
                end
                limit = 1 + extraQuota
            end
            playerDF41Count[ownerPlayerName] = (playerDF41Count[ownerPlayerName] or 0) + 1
            if playerDF41Count[ownerPlayerName] > limit then
                ExecuteAction("NAMED_KILL", unit)
            end
        end
    end
    if GetPlayerDF41BuildLimit == nil and g_HextechDF41ExtraQuota == nil then
        return
    end
    -- 地编的限造脚本（DF 触发器）只认第一辆东风就会永久禁造，符文赠送的那辆
    -- 会让符文拥有者再也造不出自己的东风，因此这里按上限重新同步建造按钮。
    for playerIndex = 1, 8, 1 do
        local limit = 1
        if GetPlayerDF41BuildLimit ~= nil then
            limit = GetPlayerDF41BuildLimit(playerIndex)
        elseif g_HextechDF41ExtraQuota ~= nil then
            local extraQuota = g_HextechDF41ExtraQuota[playerIndex]
            if extraQuota == true then
                extraQuota = 1
            end
            extraQuota = tonumber(extraQuota) or 0
            limit = 1 + extraQuota
        end
        if limit > 1 then
            local allowBuild = 0
            if (playerDF41Count["Player_" .. playerIndex] or 0) < limit then
                allowBuild = 1
            end
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", "Player_" .. playerIndex,
                "CelestialDF41", allowBuild)
        end
    end
end

SchedulerModule.call_every_x_frame(EnforceCelestialDF41PerPlayerLimit, 15 * 10, nil)

g_PlayerDragonShipTypes = g_TargetGroupNames.DragonShip
g_PlayerDragonShipRecyclePrice = 5000
-- 伏龙殿落点相对基地出生点的偏移：出生点正好压在右下方帝国 MCV 的出口上，
-- 所以生成后统一往地图右上方（世界坐标 +X/+Y，六名玩家方向一致）挪开。
g_PlayerDragonShipYardOffsetX = 100
g_PlayerDragonShipYardOffsetY = 100
g_PendingPlayerDragonShips = {}
g_PlayerDragonShipAcquireCount = { 0, 0, 0, 0, 0, 0, 0, 0 }

function GetPlayerDragonShipRecycleMoney(playerIndex)
    return g_PlayerDragonShipRecyclePrice * GetRecycleRate(playerIndex)
end

function GivePlayerDragonShipRecycleMoney(ownerPlayerName, refundMoney, messageKey)
    -- 与玩家主动回收使用相同的 WorldBuilder 执行上下文，确保加钱动作实际落地。
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_GIVE_MONEY", ownerPlayerName, refundMoney)
    SetWorldBuilderThisPlayer(previous)
    exAddTextToPublicBoardForPlayer(ownerPlayerName,
        Localization.get(messageKey, refundMoney), 8)
end

function RecyclePlayerDragonShip(dragonShip, ownerPlayerName, playerIndex, messageKey)
    if not ObjectIsAlive(dragonShip) then
        return
    end
    local refundMoney = GetPlayerDragonShipRecycleMoney(playerIndex)
    if PureDrawRemoveKnownPlayerUnit ~= nil then
        PureDrawRemoveKnownPlayerUnit(ObjectGetId(dragonShip))
    end
    ExecuteAction("NAMED_DELETE", dragonShip)
    -- 生成事件可能早于引擎的购买费用结算；延迟返钱，避免退款随后被扣除。
    SchedulerModule.delay_call(GivePlayerDragonShipRecycleMoney, 2,
        { ownerPlayerName, refundMoney, messageKey })
end

function GetPlayerCelestialConstructionYardName(playerIndex)
    return "PlayerDragonShipConstructionYard_" .. playerIndex
end

function OffsetPlayerDragonShipYard(playerIndex)
    local yard = GetObjectByScriptName(GetPlayerCelestialConstructionYardName(playerIndex))
    if yard == nil then
        return
    end
    local x, y, z = ObjectGetPosition(yard)
    ObjectSetPosition(yard, x + g_PlayerDragonShipYardOffsetX,
        y + g_PlayerDragonShipYardOffsetY, z)
end

function ProcessPlayerDragonShip(createdObjId, ownerPlayerName)
    g_PendingPlayerDragonShips[createdObjId] = nil
    if not ObjectIsAlive(createdObjId) then
        return
    end
    local dragonShip = GetObjectById(createdObjId)
    ownerPlayerName = ObjectPlayerScriptName(dragonShip)
    local playerIndex = g_PlayerNameToIndex[ownerPlayerName]
    if playerIndex == nil then
        return
    end

    g_PlayerDragonShipAcquireCount[playerIndex] =
        (g_PlayerDragonShipAcquireCount[playerIndex] or 0) + 1
    if g_PlayerDragonShipAcquireCount[playerIndex] > 1 then
        RecyclePlayerDragonShip(dragonShip, ownerPlayerName, playerIndex,
            "player_dragonship.recycled")
        return
    end

    local previous = SetWorldBuilderThisPlayer(1)
    if PureDrawRemoveKnownPlayerUnit ~= nil then
        PureDrawRemoveKnownPlayerUnit(createdObjId)
    end
    ExecuteAction("NAMED_DELETE", dragonShip)
    -- 复用已验证的建筑生成通道，直接在对应玩家的基地出生点生成伏龙殿。
    ExecuteAction("CREATE_NAMED_ON_TEAM_AT_WAYPOINT_WITH_ORIENTATION",
        GetPlayerCelestialConstructionYardName(playerIndex),
        "CelestialConstructionYard",
        ownerPlayerName .. "/team" .. ownerPlayerName,
        "Player_" .. playerIndex .. "_Start",
        -3.1415926 / 4)
    OffsetPlayerDragonShipYard(playerIndex)
    SetWorldBuilderThisPlayer(previous)
    exAddTextToPublicBoardForPlayer(ownerPlayerName,
        Localization.get("player_dragonship.converted"), 8)
end

function PlayerDragonShipBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if g_PlayerNameToIndex[ownerPlayerName] == nil
        or g_PendingPlayerDragonShips[createdObjId] ~= nil then
        return
    end
    g_PendingPlayerDragonShips[createdObjId] = 1
    -- 等对象归属与形态完成结算后，再计入对应玩家的获得次数。
    SchedulerModule.delay_call(ProcessPlayerDragonShip, 2,
        { createdObjId, ownerPlayerName })
end

-- 守护者坦克只能使用激光指示器：禁用玩家和 AI 的模式切换，出生脚本仍可强制切换一次。
-- 地编动作不能在 Lua 块加载时立即执行，否则桥接层尚未注册当前的 Fname 函数。
SchedulerModule.delay_call(function()
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", "<All Players>", "SpecialPower_ToggleTargetPainter", "Disabled")
    -- 光荣级导弹巡洋舰禁用 F 技能（反潜机）。
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", "<All Players>", "SpecialPower_ToggleAimLaser", "Disabled")
    -- 神州工程师禁用 F 技能（放置维修天灯）。
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", "<All Players>", "SpecialPower_CelestialEngineerRepairDrone_A", "Disabled")
end, 1)

function ShowTimedHelp(ownerPlayerName, name, localizedText, x, y, z)
    name = format("%s_%s", ownerPlayerName, name)
    ExecuteAction("NAMED_DELETE", name)
    ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", name, "MultiplayerBeacon", format("%s/team%s", ownerPlayerName, ownerPlayerName), {
        X = x,
        Y = y,
        Z = z,
    }, 0)
    TextDoActionLocalizedOnce("NAMED_SHOW_INFOBOX", name, localizedText, 0, "")
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ExecuteAction("NAMED_DELETE", GetObjectById(id))
        end
    end, 100, {GetObjectById(GetObjectByScriptName(name))})
end

function limitCelestialBattery(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ExecuteAction("NAMED_DELETE", GetObjectById(id));
        end
    end, 15, {createdObjId})
end

function CelestialBatteryBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- 蓄元鼎要能被「缓慢掉血」打死：登记 id，让 BasicVar1.lua 的建筑无敌扫描跳过它
    g_CelestialBatteryIds = g_CelestialBatteryIds or {}
    g_CelestialBatteryIds[createdObjId] = true
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            TextDoActionLocalizedOnce("NAMED_SHOW_INFOBOX", GetObjectById(id),
                "SCRIPT:CelestialBatteryHelp", 12, "")
        end
    end, 1, {createdObjId})
end

-- 2026-12 测试项下再「删塔 + 送破甲铁卫」，还原为原生协议释放（塔放出来就留在场上）。
-- 回滚测试项时把注释段整段放开即可；原样代码也留在 analysis 的地图注释说明文档里。
function CelestialLaserTowerBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- local x, y, z = ObjectGetPosition(createdObjId)
    -- ShowTimedHelp(ownerPlayerName, "CelestialLaserTowerHelp", "SCRIPT:CelestialLaserTowerHelp", x, y, z)
    -- SchedulerModule.delay_call(function(id, playerName)
    --     if ObjectIsAlive(id) then
    --         local unit = GetObjectById(id)
    --         if playerName == nil or g_PlayerNameToIndex[playerName] == nil then
    --             playerName = ObjectPlayerScriptName(unit)
    --         end
    --         ExecuteAction("NAMED_DELETE", unit);
    --         if playerName == nil or g_PlayerNameToIndex[playerName] == nil then
    --             return
    --         end
    --         ExecuteAction("CREATE_NAMED_ON_TEAM_AT_WAYPOINT", playerName, 'CelestialAntiVehicleInfantry', playerName .. '/team' .. playerName, 'commonSpawn')
    --     end
    -- end, 5, {createdObjId, ownerPlayerName})
end

function CelestialSpaceReinforceMarkerBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    local x, y, z = ObjectGetPosition(createdObjId)
    ShowTimedHelp(ownerPlayerName, "CelestialReinforcementHelp", "SCRIPT:CelestialReinforcementHelp", x, y, z)
end

function CelestialCenturionUpgradeBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- 每当百夫长物体出生之后，先等一会（等百夫长机制初始化完毕），之后再看看是不是该给千夫长/万夫长了
    local round = exCounterGetByName("lvc")
    SchedulerModule.delay_call(function(id, bornRound)
        if ObjectIsAlive(id) then
            -- 获取拥有百夫长的步兵
            local table, count = ObjectGetAttachees(id)
            if count > 0 and ObjectIsAlive(table[1]) then
                local centurion = table[1]
                -- “百虎上将”复用原生百夫长协议来保留完整附着物和视觉效果，
                -- 但只授予基础百夫长，不参与本项目第 9 回合后的自动晋升。
                local centurionId = ObjectGetId(centurion)
                if g_HextechFiveTigerPendingTargets ~= nil
                    and g_HextechFiveTigerPendingTargets[centurionId] then
                    g_HextechFiveTigerPendingTargets[centurionId] = nil
                    return
                end
                if bornRound < 9 then
                    -- 前面几个回合不给你用千夫长
                    return
                end
                -- 看看他是不是已经是千夫长
                local attachers, attachersCount = ObjectGetAttachers(centurion)
                for i = 1, attachersCount do
                    if ObjectTemplateName(attachers[i]) == ObjectTemplateName(GetObjectById(id)) then
                        if EvaluateCondition("UNIT_HAS_OBJECT_STATUS", attachers[i], "WEAPON_UPGRADED_02") then
                            -- 已经是千夫长了
                            return
                        end
                    end
                end
                -- 如果不是千夫长，就给他千夫长
                local x, y, z = ObjectGetPosition(centurion)
                ObjectUnloadAttributeModifier(centurion, "AttributeMod_CenturionUpgradeLeaderPrevent")
                ObjectUnloadAttributeModifier(centurion, "AttributeMod_CenturionUpgradeLeaderPreventPrevent")
                ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", centurion, "EXITING_COMBINED", 0);
                ObjectCreateAndFireTempWeaponToTarget(id, "CelestialCenturionUpgradeWeapon", {
                    X = x,
                    Y = y,
                    Z = z,
                }, centurion)
                ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", centurion, "EXITING_COMBINED", 0);
            end
        end
    end, 20, {createdObjId, round})
end

function AlliedSuperWeaponBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    local playerIndex = g_PlayerNameToIndex[ownerPlayerName]
    if CenterTopBtnFunc_UnlockChronosphere(playerIndex) then
        -- 延迟再次刷新，避免建筑出生事件与顶部按钮初始化处于同一帧时被锁定按钮覆盖。
        SchedulerModule.delay_call(function(index)
            CenterTopBtnFunc_UnlockChronosphere(index)
        end, 2, {playerIndex})
    end

    SchedulerModule.delay_call(function(id, playerName)
        ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, "AlliedSuperWeapon", 0)
        if ObjectIsAlive(id) then
            ExecuteAction("NAMED_DELETE", GetObjectById(id))
        end
    end, 10, {createdObjId, ownerPlayerName})

end

function GetLimitCommandoUnitCreateFunc(commandoName, limitCount)
    g_UnitCount[FastHash(commandoName)] = { 0, 0, 0, 0, 0, 0, 0, 0 }
    return function(createdObjId, createdObjInstanceId, ownerPlayerName)
        local playerIndex = g_PlayerNameToIndex[ownerPlayerName]
        if playerIndex == nil then
            return
        end
        local countTable = g_UnitCount[createdObjInstanceId]
        if countTable == nil then
            countTable = {}
            g_UnitCount[createdObjInstanceId] = countTable
        end
        local newCount = (countTable[playerIndex] or 0) + 1
        -- %limitCount / %commandoName 的 % 是 outer-scope 前缀，不能删
        if newCount >= %limitCount then
            -- 禁止造更多的
            local previous = SetWorldBuilderThisPlayer(1)
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", ownerPlayerName, %commandoName, 0)
            SetWorldBuilderThisPlayer(previous)
        end
        countTable[playerIndex] = newCount
    end
end

function JapanPointDefenseDroneBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            local unitTable = GetObjectById(id)
            local attachees = ObjectGetAttachees(id)
            local attachee = nil
            if attachees ~= nil then
                attachee = attachees[1]
            end
            if ObjectIsAlive(attachee) then
                local currentPlayerName = ObjectPlayerScriptName(id)
                local attacheePlayerName = ObjectPlayerScriptName(attachee)
                if currentPlayerName ~= attacheePlayerName then
                    local newTeamName = format("%s/%s", attacheePlayerName, ObjectTeamName(attachee))
                    ExecuteAction("UNIT_SET_TEAM", unitTable, newTeamName)
                end
            end
            ExecuteAction("UNIT_AFFECT_OBJECT_PANEL_FLAGS", unitTable, "Indestructible", false)
        end
    end, 1, {createdObjId})
end

-- 狂热帝国武士的基础强化：生命 ×1.5（2026-12 用户要求）。
-- 所有获取途径都吃这一条（兵表出兵 / 箱子 / 符文替换），因为它挂在出生回调上；
-- 符文的额外加成另算，两者会叠乘。
-- 倍率在出生时才建，避免本节点的加载顺序早于 exAttributeModifierCreate 所在的 baselib。
function JapanKamikazeInfantryBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if g_KamikazeHealthX15Modifier == nil and exAttributeModifierCreate ~= nil then
        g_KamikazeHealthX15Modifier = exAttributeModifierCreate({ HEALTH_MULT = 1.5 }, 1)
    end
    if g_KamikazeHealthX15Modifier ~= nil then
        ObjectLoadAttributeModifier(GetObjectById(createdObjId), g_KamikazeHealthX15Modifier)
    end
    -- 电脑的狂热武士出生 5 秒后无条件开一次 F（开局板载冲锋）。
    if ownerPlayerName == "PlyrCreeps"
        or ownerPlayerName == "PlyrCivilian" then
        SchedulerModule.delay_call(function(id)
            if ObjectIsAlive(id) then
                ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY", GetObjectById(id), "Command_SpecialPowerJapanKamikazeBonzai")
            end
        end, 15 * 5, {createdObjId})
    end
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            ObjectSetCustomTargetChooserData(unit, {
                CustomFilter = g_FilterPrioritySiegeAllGroundEnemy,
                CompareFilterList = {
                    g_FilterKamikazeBonzaiEnemy,
                    g_FilterPrioritySiegeEnemyInfantry
                },
                ReverseRangeCompare = false,
                PreferTargetInsideRange = true
            })
            ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
            TrackJapanKamikazeAutoBonzai(id)
        end
    end, 1, {createdObjId})
end

-- 空军元帅的编队/脚本名判定与技能召唤登记统一在 BasicVar（IsAirMarshalAircraft）。

g_TanyaTowerBombState = g_TanyaTowerBombState or {}
g_TanyaBombTowerScriptNames = g_TanyaBombTowerScriptNames or {
    "T71", "T72", "T73", "T74",
    "T81", "T82", "T83", "T84"
}
-- 日冕使用 Lua 4；这里固定数量，不依赖 getn 或长度运算符。
g_TanyaBombTowerScriptNameCount = 8

function IsTanyaAttachedToBombTower(id)
    for i = 1, g_TanyaBombTowerScriptNameCount, 1 do
        local towerName = g_TanyaBombTowerScriptNames[i]
        local tower = GetObjectByScriptName(towerName)
        if tower ~= nil and ObjectIsAlive(tower) then
            local attachers, attacherCount = ObjectGetAttachers(tower)
            if attachers ~= nil and attacherCount ~= nil then
                for j = 1, attacherCount, 1 do
                    local attacher = attachers[j]
                    -- 当前循环只跟踪这个出生事件给出的谭雅 ID；ID 相同已经足以排除 C4 对象，
                    -- 不再额外依赖 ObjectTemplateName 的返回格式。
                    if attacher ~= nil and ObjectGetId(attacher) == id then
                        return true
                    end
                end
            end
        end
    end
    return false
end

function KillTanyaAfterTowerBomb(id)
    if g_TanyaTowerBombState[id] == nil then
        return
    end
    g_TanyaTowerBombState[id] = nil
    if ObjectIsAlive(id) then
        ExecuteAction("NAMED_DELETE", GetObjectById(id))
    end
end

function TrackTanyaTowerBomb(id)
    local state = g_TanyaTowerBombState[id]
    if state == nil then
        return
    end
    if not ObjectIsAlive(id) then
        g_TanyaTowerBombState[id] = nil
        return
    end

    -- 谭雅是 Attacher，塔是被附着对象。只认塔的 Attachers 中与当前出生 ID 匹配的对象。
    if IsTanyaAttachedToBombTower(id) then
        -- 进入爆破流程后等待 2 秒再清除，给原版 C4 留出完成时间，同时阻止再次进塔。
        SchedulerModule.delay_call(KillTanyaAfterTowerBomb, 15 * 2, {id})
        return
    end

    SchedulerModule.delay_call(TrackTanyaTowerBomb, 1, {id})
end

function TanyaTowerBombTrackerBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- 不按所有者过滤，避免单位转交或特殊生成方式导致检测根本没有启动。
    g_TanyaTowerBombState[createdObjId] = true
    SchedulerModule.delay_call(TrackTanyaTowerBomb, 1, {createdObjId})
end

function AlliedGuardianTankBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- 等技能组件初始化完成后，强制切换为激光指示器模式。
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY", GetObjectById(id), "Command_ToggleTargetPainter")
        end
    end, 1, {createdObjId})
    FarthestTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
end

function JapanTsunamiTankBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ObjectLoadAttributeModifier(GetObjectById(id), "AttributeMod_SovietCompositeArmorForLargeUnit", 999999)
        end
    end, 1, {createdObjId})
end

function CelestialKylinTankBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ObjectLoadAttributeModifier(GetObjectById(id), "AttributeMod_CenturionUpgradeLeaderLv1", 999999)
        end
    end, 1, {createdObjId})
end

g_JapanAIAirFormCommands = {
    [FastHash("JapanAntiInfantryVehicle")] = "Command_JAIV_Transform",
    [FastHash("JapanAntiInfantryVehicle_Enhanced")] = "Command_JAIV_Transform",
    [FastHash("JapanAntiAirVehicleTech1")] = "Command_JAAVT1_Transform",
    [FastHash("JapanAntiAirVehicleTech1_Enhanced")] = "Command_JAAVT1_Transform",
    [FastHash("JapanMissileMechaAdvanced")] = "Command_JapanMissileMechaAdavanced_Transform",
    [FastHash("JapanMissileMechaAdvanced_Enhanced")] = "Command_JapanMissileMechaAdavanced_Transform",
}

function JapanAIAirFormVehicleBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if ownerPlayerName ~= "PlyrCreeps" and ownerPlayerName ~= "PlyrCivilian" then
        return
    end
    local commandName = g_JapanAIAirFormCommands[createdObjInstanceId]
    SchedulerModule.delay_call(function(id, command)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            if not EvaluateCondition("UNIT_HAS_OBJECT_STATUS", unit, "AIRBORNE_TARGET") then
                ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY", unit, command)
            end
        end
    end, 1, {createdObjId, commandName})
end

g_FilterOptimizedGroundEnemy = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "INFANTRY VEHICLE HUGE_VEHICLE STRUCTURE",
    StatusBitFlagsExclude = "AIRBORNE_TARGET"
})

g_FilterOptimizedAirEnemy = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "SELECTABLE",
    StatusBitFlags = "AIRBORNE_TARGET"
})

g_FilterPrioritySiegeEnemyTank = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "VEHICLE HUGE_VEHICLE",
    Exclude = "AIRCRAFT STRUCTURE INFANTRY IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE"
})

g_FilterKamikazeBonzaiEnemy = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "VEHICLE HUGE_VEHICLE STRUCTURE",
    Exclude = "AIRCRAFT IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE",
    StatusBitFlagsExclude = "AIRBORNE_TARGET"
})

g_FilterPrioritySiegeAllGroundEnemy = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "INFANTRY VEHICLE HUGE_VEHICLE STRUCTURE",
    Exclude = "AIRCRAFT IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE"
})

g_FilterPrioritySiegeEnemyInfantry = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "INFANTRY",
    Exclude = "AIRCRAFT STRUCTURE IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE"
})

g_FilterPrioritySiegeEnemyStructure = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "STRUCTURE",
    Exclude = "IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE"
})

-- 百合子只索敌单位，并按 坦克 > 飞机 > 步兵 排序。
g_FilterYurikoEnemy = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "INFANTRY VEHICLE HUGE_VEHICLE AIRCRAFT",
    Exclude = "STRUCTURE IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE"
})

g_FilterYurikoEnemyAircraft = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "SELECTABLE",
    Exclude = "STRUCTURE IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE",
    StatusBitFlags = "AIRBORNE_TARGET"
})

-- 樱花井与鬼樱特攻机共用：飞机 > 坦克/舰船 > 步兵 > 建筑。
g_FilterSakuraPriorityEnemy = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "INFANTRY VEHICLE HUGE_VEHICLE AIRCRAFT SHIP STRUCTURE",
    Exclude = "IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE"
})

g_FilterSakuraEnemyTankOrShip = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "ENEMIES",
    Include = "VEHICLE HUGE_VEHICLE SHIP",
    Exclude = "AIRCRAFT STRUCTURE INFANTRY IGNORE_IN_AI_HUNT_TACTIC DEBRIS UNATTACKABLE NOT_AUTOACQUIRABLE"
})

function ConfigureSakuraPriorityTargetChooser(unit)
    ObjectSetCustomTargetChooserData(unit, {
        CustomFilter = g_FilterSakuraPriorityEnemy,
        CompareFilterList = {
            g_FilterYurikoEnemyAircraft,
            g_FilterSakuraEnemyTankOrShip,
            g_FilterPrioritySiegeEnemyInfantry,
            g_FilterPrioritySiegeEnemyStructure
        },
        ReverseRangeCompare = false,
        PreferTargetInsideRange = true
    })
    ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
end

-- 四类炮车使用独立的单体攻击前进，不再接受 LIGHTVEHATTACK 的队伍级刷新。
g_PrioritySiegeTankPursuitActive = g_PrioritySiegeTankPursuitActive or {
    [7] = false,
    [8] = false
}
g_PrioritySiegeUnitMode = g_PrioritySiegeUnitMode or {}
g_PrioritySiegeStructureStopRange = 700
g_PrioritySiegeIdleTeam = g_PrioritySiegeIdleTeam or {
    [7] = "PlyrCivilian/teamPlyrCivilian",
    [8] = "PlyrCreeps/teamPlyrCreeps"
}
g_PrioritySiegeAttackWaypoint = g_PrioritySiegeAttackWaypoint or {
    [7] = "TD8",
    [8] = "TD7"
}

function SetPrioritySiegeTargetChooserMode(unit, tankPursuitActive)
    if tankPursuitActive then
        ObjectSetCustomTargetChooserData(unit, {
            -- 追击状态只认坦克，避免被前排步兵卡在最大射程。
            CustomFilter = g_FilterPrioritySiegeEnemyTank,
            ReverseRangeCompare = true,
            PreferTargetInsideRange = true
        })
    else
        ObjectSetCustomTargetChooserData(unit, {
            CustomFilter = g_FilterPrioritySiegeAllGroundEnemy,
            CompareFilterList = {
                g_FilterPrioritySiegeEnemyTank,
                g_FilterPrioritySiegeEnemyInfantry,
                g_FilterPrioritySiegeEnemyStructure
            },
            ReverseRangeCompare = true,
            PreferTargetInsideRange = true
        })
    end
    ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
end

-- 注意：ObjectFindObjects 采用大范围搜索（例如：范围 700）时会有显著的性能消耗，需要谨慎使用。
-- 此函数使用 g_PrioritySiegeStructureStopRange 作为搜索半径，请确保该值设置合理。
function GetPrioritySiegeUnitMode(unit, enemyTankExists)
    local x, y, z = ObjectGetPosition(unit)
    local structures, structureCount = ObjectFindObjects(unit, {
        X = x, Y = y, Z = z,
        Radius = g_PrioritySiegeStructureStopRange,
        DistType = "CENTER_2D"
    }, g_FilterPrioritySiegeEnemyStructure)
    if structureCount > 0 then
        return "STRUCTURE_HOLD"
    end
    if enemyTankExists then
        return "TANK_PURSUIT"
    end
    return "NORMAL_ADVANCE"
end

function IsAutoChessAIPlayer(ownerPlayerName)
    return ownerPlayerName == "PlyrCreeps" or ownerPlayerName == "PlyrCivilian"
end

g_KamikazeBonzaiEnemyRange = 300
g_AutoAbilityTargetCheckInterval = 3
g_ArmybreakerAutoAbilityInterval = 15 * 10

-- 白虎「虎啸六合」/ 金甲「裂云破阵势」：有攻击目标时，把地点技能放到目标位置。
-- 地点技能用 waypoint 下发；n53/n54/n61/n62 是当前 44 图里未使用的 waypoint。
g_WhiteTigerAutoCommand = "Command_ActivateCelestialQuantumBreakSpecialPower"
g_WhiteTigerAutoPower = "SpecialPower_CelestialQuantumBreak"
g_WhiteTigerAutoWaypoint = {}
g_WhiteTigerAutoWaypoint[7] = "n53"
g_WhiteTigerAutoWaypoint[8] = "n54"
g_ArmybreakerAutoDebuffCommand = "Command_CelestialAVVT4ResistDebuff"
g_ArmybreakerAutoDebuffPower = "SpecialPower_CelestialAVVT4ResistDebuff"
g_ArmybreakerAutoDebuffWaypoint = {}
g_ArmybreakerAutoDebuffWaypoint[7] = "n61"
g_ArmybreakerAutoDebuffWaypoint[8] = "n62"

-- TargetChooser 负责筛选、距离排序和目标死亡后的重选。
-- 此处不再做范围搜索，只读取单位已有目标并尝试触发技能。
function TrackJapanKamikazeAutoBonzai(id)
    if not ObjectIsAlive(id) then
        return
    end
    local unit = GetObjectById(id)
    local target = ObjectGetTarget(unit)
    if target ~= nil
        and ObjectIsAlive(target)
        and ObjectTestTargetObjectWithFilter(unit, target, g_FilterKamikazeBonzaiEnemy)
        and ObjectsDistance2D(unit, target) <= g_KamikazeBonzaiEnemyRange then
        ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY", unit, "Command_SpecialPowerJapanKamikazeBonzai")
        -- 狂热武士开 F 后会永久保持冲锋状态；成功触发一次后无需继续检测或重复下令。
        return
    end
    SchedulerModule.delay_call(TrackJapanKamikazeAutoBonzai, g_AutoAbilityTargetCheckInterval, {id})
end

function TrackCelestialArmybreakerAutoCharge(id, unitReferenceName)
    if not ObjectIsAlive(id) then
        return
    end
    local unit = GetObjectById(id)
    local target = ObjectGetTarget(unit)
    local nextCheckInterval = g_AutoAbilityTargetCheckInterval
    if target ~= nil
        and ObjectIsAlive(target)
        and ObjectTestTargetObjectWithFilter(unit, target, g_FilterPrioritySiegeEnemyTank)
        and EvaluateCondition("UNIT_HAS_OBJECT_STATUS", unit, "IS_FIRING_WEAPON") then
        -- IS_FIRING_WEAPON 表示目标已经进入该实例当前的实际武器射程。
        local targetReferenceName = "ArmybreakerAutoFTarget_" .. id
        ExecuteAction("SET_UNIT_REFERENCE", targetReferenceName, target)
        ExecuteAction(
            "NAMED_USE_COMMANDBUTTON_ABILITY_ON_NAMED",
            unitReferenceName,
            "Command_SpecialPowerCelestialArmybreakerCharge",
            targetReferenceName
        )
        nextCheckInterval = g_ArmybreakerAutoAbilityInterval
    end
    SchedulerModule.delay_call(
        TrackCelestialArmybreakerAutoCharge,
        nextCheckInterval,
        {id, unitReferenceName}
    )
end

-- 有当前攻击目标且技能冷却已好时，把「指定地点」技能放到目标位置。
-- 每 3 帧把专用 waypoint 移到目标脚下，再对单位下发 AT_WAYPOINT 指令。
function CelestialArmybreakerBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    local sideIndex = 7
    if ownerPlayerName == "PlyrCreeps" then
        sideIndex = 8
    end
    local autoDebuffWaypoint = g_ArmybreakerAutoDebuffWaypoint[sideIndex]
    SchedulerModule.delay_call(function(id, waypointName)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            ObjectSetCustomTargetChooserData(unit, {
                CustomFilter = g_FilterPrioritySiegeAllGroundEnemy,
                CompareFilterList = {
                    g_FilterPrioritySiegeEnemyTank,
                    g_FilterPrioritySiegeEnemyInfantry,
                    g_FilterPrioritySiegeEnemyStructure
                },
                ReverseRangeCompare = false,
                PreferTargetInsideRange = true
            })
            ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
            local unitReferenceName = "ArmybreakerAutoFUnit_" .. id
            ExecuteAction("SET_UNIT_REFERENCE", unitReferenceName, unit)
            TrackCelestialAutoLocationAbility(id, unitReferenceName,
                g_ArmybreakerAutoDebuffCommand,
                g_ArmybreakerAutoDebuffPower, waypointName)
            TrackCelestialArmybreakerAutoCharge(id, unitReferenceName)
        end
    end, 1, {createdObjId, autoDebuffWaypoint})
end

function NatashaPriorityTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            ObjectSetCustomTargetChooserData(unit, {
                CustomFilter = g_FilterPrioritySiegeAllGroundEnemy,
                CompareFilterList = {
                    g_FilterPrioritySiegeEnemyInfantry,
                    g_FilterPrioritySiegeEnemyTank,
                    g_FilterPrioritySiegeEnemyStructure
                },
                ReverseRangeCompare = false,
                PreferTargetInsideRange = true
            })
            ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
        end
    end, 1, {createdObjId})
end

function YurikoPriorityTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            ObjectSetCustomTargetChooserData(unit, {
                CustomFilter = g_FilterYurikoEnemy,
                CompareFilterList = {
                    g_FilterPrioritySiegeEnemyTank,
                    g_FilterYurikoEnemyAircraft,
                    g_FilterPrioritySiegeEnemyInfantry
                },
                ReverseRangeCompare = false,
                PreferTargetInsideRange = true
            })
            ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
        end
    end, 1, {createdObjId})
end

function ConfigureNearestNoChaseTargetChooser(unit, targetFilter)
    ObjectSetCustomTargetChooserData(unit, {
        CustomFilter = targetFilter,
        ReverseRangeCompare = false,
        PreferTargetInsideRange = true
    })
    ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
end

function ConfigureFarthestNoChaseTargetChooser(unit, targetFilter)
    ObjectSetCustomTargetChooserData(unit, {
        CustomFilter = targetFilter,
        ReverseRangeCompare = true,
        PreferTargetInsideRange = true
    })
    ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
end

g_NearestNoChaseFilterByInstanceId = {
    -- VX 保留独立的最近目标与空地形态切换逻辑。
    [FastHash("JapanAntiAirVehicleTech1")] = g_FilterOptimizedGroundEnemy,
    [FastHash("JapanAntiAirVehicleTech1_Enhanced")] = g_FilterOptimizedGroundEnemy,
}

function NearestNoChaseTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    local targetFilter = g_NearestNoChaseFilterByInstanceId[createdObjInstanceId]
    SchedulerModule.delay_call(function(id, filter)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            ConfigureNearestNoChaseTargetChooser(unit, filter)
        end
    end, 1, {createdObjId, targetFilter})
end

g_FarthestNoChaseFilterByInstanceId = {
    [FastHash("PrismTank")] = g_FilterOptimizedGroundEnemy,
    [FastHash("AlliedPrismTank_Enhanced")] = g_FilterOptimizedGroundEnemy,
    [FastHash("JapanMechaX")] = g_FilterOptimizedGroundEnemy,
    [FastHash("JapanKingOniXMecha_Enhanced")] = g_FilterOptimizedGroundEnemy,
    [FastHash("AlliedAntiVehicleVehicleTech1")] = g_FilterOptimizedGroundEnemy,
    [FastHash("AlliedAntiVehicleVehicleTech1_Enhanced")] = g_FilterOptimizedGroundEnemy,
    [FastHash("CelestialHeavyAntiAirVehicleTech3")] = g_FilterOptimizedGroundEnemy,
    [FastHash("CelestialAntiVehicleVehicleTech3_EMC")] = g_FilterOptimizedGroundEnemy,
    -- 青锋导弹车的内部名虽然带 AntiAir，实际武器只能攻击地面单位。
    [FastHash("CelestialAntiAirVehicleTech3")] = g_FilterOptimizedGroundEnemy,
    [FastHash("SovietSledgehammerSPG")] = g_FilterOptimizedGroundEnemy,
    [FastHash("SovietSledgehammerSPG_Enhanced")] = g_FilterOptimizedGroundEnemy,
    [FastHash("SovietSPG")] = g_FilterOptimizedGroundEnemy,
}

function FarthestTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    local targetFilter = g_FarthestNoChaseFilterByInstanceId[createdObjInstanceId]
    SchedulerModule.delay_call(function(id, filter)
        if ObjectIsAlive(id) then
            ConfigureFarthestNoChaseTargetChooser(GetObjectById(id), filter)
        end
    end, 1, {createdObjId, targetFilter})
end

function JapanAIAirFormVehicleAndNearestNoChaseBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    JapanAIAirFormVehicleBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    NearestNoChaseTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
end

function PrioritySiegeTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    local playindex = 7
    if ownerPlayerName == "PlyrCreeps" then
        playindex = 8
    end
    SchedulerModule.delay_call(function(id, sideIndex)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            local mode = GetPrioritySiegeUnitMode(unit, g_PrioritySiegeTankPursuitActive[sideIndex])
            ExecuteAction("UNIT_SET_TEAM", unit, g_PrioritySiegeIdleTeam[sideIndex])
            SetPrioritySiegeTargetChooserMode(unit, mode == "TANK_PURSUIT")
            g_PrioritySiegeUnitMode[id] = mode
            if mode ~= "STRUCTURE_HOLD" then
                ExecuteAction("ATTACK_MOVE_NAMED_UNIT_TO", unit, g_PrioritySiegeAttackWaypoint[sideIndex])
            end
        end
    end, 1, {createdObjId, playindex})
end

g_WhiteTigerAutoQuantumBreakBorn = function(createdObjId, createdObjInstanceId, ownerPlayerName)
    PrioritySiegeTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    local sideIndex = 7
    if ownerPlayerName == "PlyrCreeps" then
        sideIndex = 8
    end
    local referenceName = "WhiteTigerAutoFUnit_" .. createdObjId
    local waypointName = g_WhiteTigerAutoWaypoint[sideIndex]
    SchedulerModule.delay_call(function(id, refName, wpName)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            if unit ~= nil then
                ExecuteAction("SET_UNIT_REFERENCE", refName, unit)
                TrackWhiteTigerAutoQuantumBreak(id, refName,
                    g_WhiteTigerAutoCommand,
                    g_WhiteTigerAutoPower, wpName)
            end
        end
    end, 1, {createdObjId, referenceName, waypointName})
end

g_MechaXAutoFBorn = function(createdObjId, createdObjInstanceId, ownerPlayerName)
    FarthestTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    local waypointName = "sd61"
    if ownerPlayerName == "PlyrCreeps" then
        waypointName = "sd62"
    end
    local referenceName = "MechaXAutoF_" .. createdObjId
    SchedulerModule.delay_call(function(id, refName, wpName)
        if ObjectIsAlive(id) then
            ExecuteAction("SET_UNIT_REFERENCE", refName, GetObjectById(id))
            TrackCelestialAutoLocationAbility(id, refName,
                "Command_TriggerMechaXMissileStrike",
                "SpecialPower_TriggerMechaXMissileStrike", wpName)
        end
    end, 1, {createdObjId, referenceName, waypointName})
end

g_AirHunterTargetByUnitId = g_AirHunterTargetByUnitId or {}

function AntiAirHunterBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if not IsAutoChessAIPlayer(ownerPlayerName) then
        return
    end
    local playindex = 7
    if ownerPlayerName == "PlyrCreeps" then
        playindex = 8
    end
    SchedulerModule.delay_call(function(id, sideIndex)
        if ObjectIsAlive(id) then
            local unit = GetObjectById(id)
            if IsAirMarshalAircraft(unit) then
                return
            end
            ExecuteAction("NAMED_STOP", unit)
            ExecuteAction("UNIT_SET_TEAM", unit, g_PrioritySiegeIdleTeam[sideIndex])
            ConfigureNearestNoChaseTargetChooser(unit, g_FilterOptimizedAirEnemy)
            g_AirHunterTargetByUnitId[id] = nil
        end
    end, 1, {createdObjId, playindex})
end

function JapanAIAirFormVehicleAndAirHunterBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    JapanAIAirFormVehicleBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    AntiAirHunterBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
end

g_UnitCount = g_UnitCount or {}
g_UnitCount[FastHash("JapanGigaFortressShipEgg")] =
    g_UnitCount[FastHash("JapanGigaFortressShipEgg")] or { 0, 0, 0, 0, 0, 0, 0, 0 }
-- ACV 不需要特殊处理了，所以下面这两个应该是没用了？
g_UnitCount[FastHash("AlliedAntiInfantryVehicle")] =
    g_UnitCount[FastHash("AlliedAntiInfantryVehicle")] or { 0, 0, 0, 0, 0, 0, 0, 0 }
g_UnitCount[FastHash("AlliedAntiInfantryVehicle_Ground")] =
    g_UnitCount[FastHash("AlliedAntiInfantryVehicle_Ground")] or { 0, 0, 0, 0, 0, 0, 0, 0 }

function UnitCountFunc(createdObjId, createdObjInstanceId, ownerPlayerName)
    if g_PlayerNameToIndex[ownerPlayerName] == nil then
        return
    end
    SchedulerModule.delay_call(function(id, instanceId, playerName)
        local playerIndex = g_PlayerNameToIndex[playerName]
        -- 超级要塞核心已统一进 UNITLIST 兵表（见附录 D.18），记账交给 SpawnGigaFortress.lua；
        -- 其余仍走独立计数槽，方便回收表按 CountType 查数量。
        if CountGigaFortressCore == nil or instanceId ~= FastHash("JapanGigaFortressShipEgg")
            or CountGigaFortressCore(playerIndex) == false then
            local count = g_UnitCount[instanceId][playerIndex];
            g_UnitCount[instanceId][playerIndex] = count + 1;
        end
        if ObjectIsAlive(id) then
            ExecuteAction("NAMED_DELETE", GetObjectById(id))
        end
    end, 8, {createdObjId, createdObjInstanceId, ownerPlayerName})

end

-- 自走棋不需要史普尼克勘查车（磁暴突袭的附带产物），出生时立即删除。
function SovietSurveyorBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if PureDrawRemoveKnownPlayerUnit ~= nil then
        PureDrawRemoveKnownPlayerUnit(createdObjId)
    end
    if ObjectIsAlive(createdObjId) then
        ExecuteAction("NAMED_DELETE", GetObjectById(createdObjId))
    end
end

g_UnitCreateEventFunc[FastHash("CelestialElectricitySale_ForCelestialPower")] = limitCelestialBattery
g_UnitCreateEventFunc[FastHash("CelestialElectricitySale_ForCelestialAdvancedPower")] = limitCelestialBattery
g_UnitCreateEventFunc[FastHash("CelestialAlliesElectricitySale_ForCelestialAdvancedPower")] = limitCelestialBattery
g_UnitCreateEventFunc[FastHash("CelestialAlliesElectricitySale_ForCelestialPower")] = limitCelestialBattery
g_UnitCreateEventFunc[FastHash("CelestialElectricitySale_ForAlliedTurbine")] = limitCelestialBattery
g_UnitCreateEventFunc[FastHash("CelestialAlliesElectricitySale_ForAlliedTurbine")] = limitCelestialBattery
g_UnitCreateEventFunc[FastHash("CelestialAlliesElectricitySale_ForSovietAdvancedPower")] = limitCelestialBattery

g_UnitCreateEventFunc[FastHash("CelestialLaserTower")] = CelestialLaserTowerBorn
g_UnitCreateEventFunc[FastHash("CelestialBattery")] = CelestialBatteryBorn
g_UnitCreateEventFunc[FastHash("CelestialSpaceReinforceMarker")] = CelestialSpaceReinforceMarkerBorn

g_UnitCreateEventFunc[FastHash("CelestialCenturionUpgradeObject")] = CelestialCenturionUpgradeBorn
g_UnitCreateEventFunc[FastHash("AlliedSuperWeapon")] = AlliedSuperWeaponBorn

g_UnitCreateEventFunc[FastHash("JapanGigaFortressShipEgg")] = UnitCountFunc
-- ACV 不需要特殊处理了
-- g_UnitCreateEventFunc[FastHash("AlliedAntiInfantryVehicle")] = UnitCountFunc
-- g_UnitCreateEventFunc[FastHash("AlliedAntiInfantryVehicle_Ground")] = UnitCountFunc

-- 三阵营英雄不再限造；保留原调用作为配置参考。
-- g_SovietCommandoLimitBorn = GetLimitCommandoUnitCreateFunc("SovietCommandoTech1", 2)
function SovietCommandoBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- g_SovietCommandoLimitBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    NatashaPriorityTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
end
g_UnitCreateEventFunc[FastHash("SovietCommandoTech1")] = SovietCommandoBorn
-- g_AlliedCommandoLimitBorn = GetLimitCommandoUnitCreateFunc("AlliedCommandoTech1", 2)
-- 射程加成必须同步加索敌视野，否则单位会在射程边缘停下却看不见目标。
if not g_TanyaRangeX125Modifier then
    g_TanyaRangeX125Modifier = exAttributeModifierCreate({ RANGE = 1.25, VISION = 1.25 }, 1)
end
function AlliedCommandoBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- g_AlliedCommandoLimitBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ObjectLoadAttributeModifier(GetObjectById(id), g_TanyaRangeX125Modifier)
        end
    end, 1, {createdObjId})
    TanyaTowerBombTrackerBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
end
g_UnitCreateEventFunc[FastHash("AlliedCommandoTech1")] = AlliedCommandoBorn
-- g_JapanCommandoLimitBorn = GetLimitCommandoUnitCreateFunc("JapanCommandoTech1", 2)
if not g_YurikoRangeX22Modifier then
    g_YurikoRangeX22Modifier = exAttributeModifierCreate({ RANGE = 2.2, VISION = 2.2 }, 1)
end
function JapanCommandoBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- g_JapanCommandoLimitBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            local yuriko = GetObjectById(id)
            ObjectLoadAttributeModifier(yuriko, g_YurikoRangeX22Modifier)
        end
    end, 1, {createdObjId})
    YurikoPriorityTargetChooserBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
end
-- 百合子的建筑索敌与类别优先级也由微操脚本持续保持。
g_UnitCreateEventFunc[FastHash("JapanCommandoTech1")] = JapanCommandoBorn

g_UnitCreateEventFunc[FastHash("JapanPointDefenseDrone")] = JapanPointDefenseDroneBorn

g_UnitCreateEventFunc[FastHash("JapanKamikazeInfantry")] = JapanKamikazeInfantryBorn

-- 鬼樱特攻机出生后永久获得 3 倍生命。
if not g_JapanInterceptorHealthX3Modifier then
    g_JapanInterceptorHealthX3Modifier = exAttributeModifierCreate({ HEALTH_MULT = 3.0 }, 1)
end
function JapanSakuraAttackRocketBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id, playerName)
        if ObjectIsAlive(id) then
            local rocket = GetObjectById(id)
            ObjectLoadAttributeModifier(rocket, g_JapanInterceptorHealthX3Modifier)
            ConfigureSakuraPriorityTargetChooser(rocket)
            -- 鬼樱脱离樱花井的默认待命队伍，加入对应阵营现有的 AI 进攻队列。
            if playerName == "PlyrCivilian" then
                ExecuteAction("UNIT_SET_TEAM", rocket, "PlyrCivilian/ATTACK")
            elseif playerName == "PlyrCreeps" then
                ExecuteAction("UNIT_SET_TEAM", rocket, "PlyrCreeps/ATTACK")
            end
        end
    end, 1, {createdObjId, ownerPlayerName})
end
g_UnitCreateEventFunc[FastHash("JapanSakuraAttackRocket")] = JapanSakuraAttackRocketBorn

function JapanKamikazeCommandTowerBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ConfigureSakuraPriorityTargetChooser(GetObjectById(id))
        end
    end, 1, {createdObjId})
end
g_UnitCreateEventFunc[FastHash("JapanKamikazeCommandTower")] = JapanKamikazeCommandTowerBorn

g_UnitCreateEventFunc[FastHash("CelestialAntiVehicleVehicleTech4")] = CelestialArmybreakerBorn
g_UnitCreateEventFunc[FastHash("CelestialAntiVehicleVehicleTech4_Enhanced")] = CelestialArmybreakerBorn
g_UnitCreateEventFunc[FastHash("CelestialAntiVehicleVehicleTech4_S01")] = CelestialArmybreakerBorn

g_UnitCreateEventFunc[FastHash("AlliedAntiVehicleVehicleTech1")] = AlliedGuardianTankBorn
g_UnitCreateEventFunc[FastHash("AlliedAntiVehicleVehicleTech1_Enhanced")] = AlliedGuardianTankBorn

g_UnitCreateEventFunc[FastHash("JapanAntiVehicleVehicleTech1")] = JapanTsunamiTankBorn
g_UnitCreateEventFunc[FastHash("JapanAntiVehicleVehicleTech1_Naval")] = JapanTsunamiTankBorn

g_UnitCreateEventFunc[FastHash("CelestialAntiVehicleVehicleTech1")] = CelestialKylinTankBorn
g_UnitCreateEventFunc[FastHash("CelestialAntiVehicleVehicleTech1_EMC")] = CelestialKylinTankBorn
g_UnitCreateEventFunc[FastHash("qilintank")] = CelestialKylinTankBorn

g_UnitCreateEventFunc[FastHash("JapanAntiInfantryVehicle")] = JapanAIAirFormVehicleAndAirHunterBorn
g_UnitCreateEventFunc[FastHash("JapanAntiInfantryVehicle_Enhanced")] = JapanAIAirFormVehicleAndAirHunterBorn
g_UnitCreateEventFunc[FastHash("JapanAntiAirVehicleTech1")] = JapanAIAirFormVehicleAndNearestNoChaseBorn
g_UnitCreateEventFunc[FastHash("JapanAntiAirVehicleTech1_Enhanced")] = JapanAIAirFormVehicleAndNearestNoChaseBorn
g_UnitCreateEventFunc[FastHash("JapanMissileMechaAdvanced")] = JapanAIAirFormVehicleAndAirHunterBorn
g_UnitCreateEventFunc[FastHash("JapanMissileMechaAdvanced_Enhanced")] = JapanAIAirFormVehicleAndAirHunterBorn

-- 配置坦克统一在射程内优先选择最远目标。
g_UnitCreateEventFunc[FastHash("PrismTank")] = FarthestTargetChooserBorn
g_UnitCreateEventFunc[FastHash("AlliedPrismTank_Enhanced")] = FarthestTargetChooserBorn
g_UnitCreateEventFunc[FastHash("JapanMechaX")] = g_MechaXAutoFBorn
g_UnitCreateEventFunc[FastHash("JapanKingOniXMecha_Enhanced")] = g_MechaXAutoFBorn
-- 动员兵：出生事件基础生命 ×1.5。
RegisterUnitCreateCallback("SovietAntiInfantryInfantry", SovietConscriptHealthX15Born)
-- 鬼王X（含 JapanKingOniXMecha_Enhanced）：出生事件基础伤害 ×0.85。
RegisterUnitCreateCallback("JapanMechaX", JapanMechaXDamageX085Born)
RegisterUnitCreateCallback("JapanKingOniXMecha_Enhanced", JapanMechaXDamageX085Born)
RegisterUnitCreateCallback("JapanMechaKing", JapanMechaKingNoCollisionBorn)
RegisterUnitCreateCallback("AlliedFutureTank", function(a,b,c) g_FutureTankAutoLaserBorn(a,b,c) end)
g_UnitCreateEventFunc[FastHash("CelestialHeavyAntiAirVehicleTech3")] = FarthestTargetChooserBorn
g_UnitCreateEventFunc[FastHash("CelestialAntiVehicleVehicleTech3_EMC")] = FarthestTargetChooserBorn
g_UnitCreateEventFunc[FastHash("CelestialAntiAirVehicleTech3")] = FarthestTargetChooserBorn
g_UnitCreateEventFunc[FastHash("SovietSledgehammerSPG")] = FarthestTargetChooserBorn
g_UnitCreateEventFunc[FastHash("SovietSledgehammerSPG_Enhanced")] = FarthestTargetChooserBorn
g_UnitCreateEventFunc[FastHash("SovietSPG")] = FarthestTargetChooserBorn

-- 海军优先索敌：名单取 UNITLIST 的海军段（LandArmySpawn 用 UNITSPSHIP 生成 step35+1..step4），
-- 滤网与出生钩子在 MICROINI_0.lua，讲解见 analysis/地图注释说明文档.md 附录 A.31。
if g_NavalPriorityUnitHashes ~= nil and UNITLIST ~= nil and step35 ~= nil and step4 ~= nil then
    for unitIndex = step35 + 1, step4, 1 do
        local unitType = UNITLIST[unitIndex]
        if unitType ~= nil then
            g_NavalPriorityUnitHashes[FastHash(unitType)] = true
            RegisterUnitCreateCallback(unitType, NavalPriorityTargetChooserBorn)
        end
    end
end

g_ScatterShellBornChance = 0.5

function ScatterShellFormBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- 只处理双方 AI 部署到战场的载具，玩家自己获得的单位不动。
    if ownerPlayerName ~= "PlyrCreeps" and ownerPlayerName ~= "PlyrCivilian" then
        return
    end
    if GetRandomNumber() >= g_ScatterShellBornChance then
        return
    end
    -- 等技能组件初始化完成后切换；Command_ToggleMIRVSpecialPower = 切换到散射炮弹。
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ExecuteAction("NAMED_USE_COMMANDBUTTON_ABILITY", GetObjectById(id),
                "Command_ToggleMIRVSpecialPower")
        end
    end, 1, {createdObjId})
end

-- 阵营攻城车与箱子炮车（郁金香、菊花）叠加 坦克 > 步兵 > 建筑 的优先级。
-- 白虎在 PrioritySiege 的基础上，额外挂「有目标就把虎啸六合放到目标位置」。
g_UnitCreateEventFunc[FastHash("CelestialAntiStructureVehicle")] = g_WhiteTigerAutoQuantumBreakBorn
g_UnitCreateEventFunc[FastHash("CelestialAntiStructureVehicle_Enhanced")] = g_WhiteTigerAutoQuantumBreakBorn
g_UnitCreateEventFunc[FastHash("SovietAntiStructureVehicle")] =
    { PrioritySiegeTargetChooserBorn, ScatterShellFormBorn }
g_UnitCreateEventFunc[FastHash("SovietAntiStructureVehicle_Enhanced")] =
    { PrioritySiegeTargetChooserBorn, ScatterShellFormBorn }
g_UnitCreateEventFunc[FastHash("SovietHeavyMortarVehicle")] =
    { PrioritySiegeTargetChooserBorn, ScatterShellFormBorn }
g_UnitCreateEventFunc[FastHash("VUMissileAntiVehicleVehicleTech1")] = PrioritySiegeTargetChooserBorn
g_UnitCreateEventFunc[FastHash("JapanAntiStructureVehicle")] = PrioritySiegeTargetChooserBorn
g_UnitCreateEventFunc[FastHash("JapanAntiStructureVehicle_Enhanced")] = PrioritySiegeTargetChooserBorn
g_UnitCreateEventFunc[FastHash("AlliedAntiStructureVehicle")] = PrioritySiegeTargetChooserBorn
g_UnitCreateEventFunc[FastHash("AlliedAntiStructureVehicle_Enhanced")] = PrioritySiegeTargetChooserBorn

-- 三种轰炸机（维护者 / 伊尔 / 金乌）全图优先打陆地炮车，其次原生索敌；细节见 MICROINI_0.lua。
if g_BomberPriorityUnitTypes ~= nil then
    for bomberIndex = 1, getn(g_BomberPriorityUnitTypes), 1 do
        RegisterUnitCreateCallback(g_BomberPriorityUnitTypes[bomberIndex],
            BomberPrioritySiegeTargetChooserBorn)
    end
end
-- 专职对空飞机使用独立编队和锁定式最近目标 AI。
g_UnitCreateEventFunc[FastHash("AlliedFighterAircraft")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("AlliedFighterAircraft_Enhanced")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("AlliedInterceptorAircraft")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("AlliedInterceptorAircraft_Enhanced")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("CelestialFighterAircraft")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("CelestialInterceptorAircraft")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("CelestialInterceptorAircraft_Enhanced")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("SovietFighterAircraft")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("SovietFighterAircraft_Enhanced")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("SovietInterceptorAircraft")] = AntiAirHunterBorn
g_UnitCreateEventFunc[FastHash("SovietInterceptorAircraft_Enhanced")] = AntiAirHunterBorn

--exObjectRegisterCreateEvent("CelestialElectricitySale_ForCelestialPower")
--exObjectRegisterCreateEvent("CelestialElectricitySale_ForCelestialAdvancedPower")
--exObjectRegisterCreateEvent("CelestialAlliesElectricitySale_ForCelestialAdvancedPower")
--exObjectRegisterCreateEvent("CelestialAlliesElectricitySale_ForCelestialPower")
--exObjectRegisterCreateEvent("CelestialElectricitySale_ForAlliedTurbine")
--exObjectRegisterCreateEvent("CelestialAlliesElectricitySale_ForAlliedTurbine")
--exObjectRegisterCreateEvent("CelestialAlliesElectricitySale_ForSovietAdvancedPower")
exObjectRegisterCreateEvent("CelestialLaserTower")
exObjectRegisterCreateEvent("CelestialBattery")
exObjectRegisterCreateEvent("CelestialSpaceReinforceMarker")

exObjectRegisterCreateEvent("CelestialCenturionUpgradeObject")
exObjectRegisterCreateEvent("AlliedSuperWeapon")
exObjectRegisterCreateEvent("JapanGigaFortressShipEgg")
-- ACV 不需要特殊处理了
-- exObjectRegisterCreateEvent("AlliedAntiInfantryVehicle")
-- exObjectRegisterCreateEvent("AlliedAntiInfantryVehicle_Ground")

exObjectRegisterCreateEvent("SovietCommandoTech1")
exObjectRegisterCreateEvent("AlliedCommandoTech1")
exObjectRegisterCreateEvent("JapanCommandoTech1")
exObjectRegisterCreateEvent("JapanPointDefenseDrone")

exObjectRegisterCreateEvent("JapanKamikazeInfantry")

exObjectRegisterCreateEvent("CelestialAntiVehicleVehicleTech4")
exObjectRegisterCreateEvent("CelestialAntiVehicleVehicleTech4_Enhanced")
exObjectRegisterCreateEvent("CelestialAntiVehicleVehicleTech4_S01")

exObjectRegisterCreateEvent("AlliedAntiVehicleVehicleTech1")
exObjectRegisterCreateEvent("AlliedAntiVehicleVehicleTech1_Enhanced")

exObjectRegisterCreateEvent("JapanAntiVehicleVehicleTech1")
exObjectRegisterCreateEvent("JapanAntiVehicleVehicleTech1_Naval")

exObjectRegisterCreateEvent("CelestialAntiVehicleVehicleTech1")
exObjectRegisterCreateEvent("CelestialAntiVehicleVehicleTech1_EMC")
exObjectRegisterCreateEvent("qilintank")

exObjectRegisterCreateEvent("JapanAntiInfantryVehicle")
exObjectRegisterCreateEvent("JapanAntiInfantryVehicle_Enhanced")
exObjectRegisterCreateEvent("JapanAntiAirVehicleTech1")
exObjectRegisterCreateEvent("JapanAntiAirVehicleTech1_Enhanced")
exObjectRegisterCreateEvent("JapanMissileMechaAdvanced")
exObjectRegisterCreateEvent("JapanMissileMechaAdvanced_Enhanced")

exObjectRegisterCreateEvent("PrismTank")
exObjectRegisterCreateEvent("AlliedPrismTank_Enhanced")
exObjectRegisterCreateEvent("JapanMechaX")
exObjectRegisterCreateEvent("CelestialHeavyAntiAirVehicleTech3")
exObjectRegisterCreateEvent("CelestialAntiVehicleVehicleTech3_EMC")
exObjectRegisterCreateEvent("CelestialAntiAirVehicleTech3")
exObjectRegisterCreateEvent("SovietSledgehammerSPG")
exObjectRegisterCreateEvent("SovietSledgehammerSPG_Enhanced")
exObjectRegisterCreateEvent("SovietSPG")

exObjectRegisterCreateEvent("CelestialAntiStructureVehicle")
exObjectRegisterCreateEvent("CelestialAntiStructureVehicle_Enhanced")
exObjectRegisterCreateEvent("SovietAntiStructureVehicle")
exObjectRegisterCreateEvent("SovietAntiStructureVehicle_Enhanced")
exObjectRegisterCreateEvent("SovietHeavyMortarVehicle")
exObjectRegisterCreateEvent("VUMissileAntiVehicleVehicleTech1")
exObjectRegisterCreateEvent("JapanAntiStructureVehicle")
exObjectRegisterCreateEvent("JapanAntiStructureVehicle_Enhanced")
exObjectRegisterCreateEvent("AlliedAntiStructureVehicle")
exObjectRegisterCreateEvent("AlliedAntiStructureVehicle_Enhanced")
exObjectRegisterCreateEvent("AlliedFighterAircraft")
exObjectRegisterCreateEvent("AlliedFighterAircraft_Enhanced")
exObjectRegisterCreateEvent("AlliedInterceptorAircraft")
exObjectRegisterCreateEvent("AlliedInterceptorAircraft_Enhanced")
exObjectRegisterCreateEvent("CelestialFighterAircraft")
exObjectRegisterCreateEvent("CelestialInterceptorAircraft")
exObjectRegisterCreateEvent("CelestialInterceptorAircraft_Enhanced")
exObjectRegisterCreateEvent("SovietFighterAircraft")
exObjectRegisterCreateEvent("SovietFighterAircraft_Enhanced")
exObjectRegisterCreateEvent("SovietInterceptorAircraft")
exObjectRegisterCreateEvent("SovietInterceptorAircraft_Enhanced")
exObjectRegisterCreateEvent("JapanSakuraAttackRocket")
exObjectRegisterCreateEvent("JapanKamikazeCommandTower")

g_PlayerDragonShipHashes = {}
for i = 1, getn(g_PlayerDragonShipTypes), 1 do
    g_PlayerDragonShipHashes[FastHash(g_PlayerDragonShipTypes[i])] = true
    RegisterUnitCreateCallback(g_PlayerDragonShipTypes[i], PlayerDragonShipBorn)
end
RegisterUnitCreateCallback("SovietSurveyor", SovietSurveyorBorn)
RegisterUnitCreateCallback("SovietSurveyor_Naval", SovietSurveyorBorn)

-- 玄冥级战列巡洋舰：F（狩猎导弹 CANSTier3HuntingMissile）已解禁（见附录 A.55），
-- 技能一开它的输出偏高，所以给这 5 个模板统一挂基础 debuff：伤害 -25% + 攻速 -50%，出生即挂、长期生效（见附录 A.57）。
g_CelestialHuntingShipTypes = {
    "CelestialAntiNavyShipTech3",
    "CelestialAntiNavyShipTech3_EMC",
    "CelestialAntiNavyShipTech3_Enhanced",
    "CelestialAntiNavyShipTech3_Firework",
    "CelestialAntiNavyShipTech3_Old",
}

-- 口径同 BUFF_1.lua 的 g_CryoLegionnaireRateOfFireX075Modifier = { RATE_OF_FIRE = 0.75 }（0.75 即变慢）。
if not g_CelestialHuntingShipDebuffModifier then
    g_CelestialHuntingShipDebuffModifier = exAttributeModifierCreate(
        { DAMAGE_MULT = 0.75, RATE_OF_FIRE = 0.5 }, 1)
end

function CelestialHuntingShipDebuffBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ObjectLoadAttributeModifier(GetObjectById(id), g_CelestialHuntingShipDebuffModifier)
        end
    end, 1, {createdObjId})
end

for i = 1, getn(g_CelestialHuntingShipTypes), 1 do
    RegisterUnitCreateCallback(g_CelestialHuntingShipTypes[i], CelestialHuntingShipDebuffBorn)
end

-- 太刀重巡洋舰 与神州一式磁轨炮重巡 基础射程与视野各 +15%。
g_JapanTaidaoTech3Types = {
    "JapanAntiNavyShipTech3",
    "JapanAntiNavyShipTech3_Enhanced",
    "CelestialSeized_JapanAntiNavyShipTech3",
}

if not g_JapanTaidaoRangeX115Modifier then
    g_JapanTaidaoRangeX115Modifier = exAttributeModifierCreate({ RANGE = 1.15, VISION = 1.15 }, 1)
end

function JapanTaidaoRangeBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            ObjectLoadAttributeModifier(GetObjectById(id), g_JapanTaidaoRangeX115Modifier)
        end
    end, 1, {createdObjId})
end

for i = 1, getn(g_JapanTaidaoTech3Types), 1 do
    RegisterUnitCreateCallback(g_JapanTaidaoTech3Types[i], JapanTaidaoRangeBorn)
end

if g_BalanceBuffTemplates ~= nil and g_BalanceBuffBorn ~= nil then
    for balanceTemplateName, balanceEntry in g_BalanceBuffTemplates do
        RegisterUnitCreateCallback(balanceTemplateName, g_BalanceBuffBorn)
    end
end

g_BattleUnitLifetimeDefaultRounds = 4

-- 覆盖默认寿命的模板（键为模板哈希）。奥林匹斯 2 回合（2026-10-11 由 1 回合延长，原版特判为 1），
-- 忒提斯与千鸟 2 回合。
g_BattleUnitLifetimeRounds = {
    [FastHash("AlliedGaintAirCraftCarrier_B")] = 2,
    [FastHash("AlliedThetisBattleShip")] = 2,
    [FastHash("JapanYumiAircraftCarrier")] = 2,
}

-- 不参与存活周期清理的非战斗模板。
g_BattleUnitLifetimeExcludedTypes = {
    [FastHash("CelestialLaserTower")] = true,
    [FastHash("CelestialBattery")] = true,
    [FastHash("CelestialSpaceReinforceMarker")] = true,
    [FastHash("CelestialCenturionUpgradeObject")] = true,
    [FastHash("AlliedSuperWeapon")] = true,
    [FastHash("JapanGigaFortressShipEgg")] = true,
    [FastHash("JapanKamikazeCommandTower")] = true,
    [FastHash("JapanPointDefenseDrone")] = true,
    [FastHash("LuckyUnitCrateSeed")] = true,
    [FastHash("UnitCrateNew")] = true,
    [FastHash("UnitCrate")] = true,
}

-- 衍生形态补登记创建事件（附录 A.110.6）：变形出来的形态不该因为「没有创建事件」而躲掉清理。
g_BattleVariantCreateOnlyTypes = {
    "AlliedAC130GunshipAircraft", "AlliedAntiAirShip_Enhanced", "AlliedAntiInfantryVehicle",
    "AlliedAntiInfantryVehicle_Ground", "AlliedAntiInfantryVehicle_Transport",
    "AlliedAntiNavyShipTech1_Enhanced", "AlliedAntiNavyShipTech3_Enhanced",
    "AlliedAntiStructureBomberAircraft_Enhanced", "AlliedAntiStructureShip_Enhanced",
    "AlliedAntiStructureVehicle_Enhanced", "AlliedAntiVehicleVehicleTech1_Enhanced",
    "AlliedAntiVehicleVehicleTech3_Enhanced", "AlliedFighterAircraft_Enhanced",
    "AlliedFighterAircraft_WithTrailSomke", "AlliedGunshipAircraft_Enhanced",
    "AlliedInterceptorAircraft_Enhanced", "AlliedPrismTank_Enhanced",
    "AlliedSupportAircraft_Enhanced", "CelestialAdvanceAircraftTech4_Enhanced",
    "CelestialAlmightlyShip_AA", "CelestialAlmightlyShip_Enhanced",
    "CelestialAlmightlyShip_FireWork", "CelestialAlmightlyShip_Old",
    "CelestialAntiAirShip_Enhanced", "CelestialAntiAirShip_Enhanced_Water",
    "CelestialAntiAirShip_Water", "CelestialAntiAirVehicle", "CelestialAntiInfantryVehicle",
    "CelestialAntiNavyShipTech3_EMC", "CelestialAntiNavyShipTech3_Enhanced",
    "CelestialAntiNavyShipTech3_Firework", "CelestialAntiNavyShipTech3_Old",
    "CelestialAntiStructureShip_Enhanced", "CelestialAntiStructureShip_Firework",
    "CelestialAntiStructureShip_Firework_2024A", "CelestialAntiStructureShip_Firework_2024B",
    "CelestialAntiStructureShip_Firework_2024C", "CelestialAntiStructureShip_Firework_2024D",
    "CelestialAntiStructureShip_Old", "CelestialAntiStructureVehicle_Enhanced",
    "CelestialAntiVehicleInfantry_EMC", "CelestialAntiVehicleVehicleTech1_EMC",
    "CelestialAntiVehicleVehicleTech3_EMC", "CelestialAntiVehicleVehicleTech4_Enhanced",
    "CelestialAntiVehicleVehicleTech4_S01", "CelestialBomberAircraft_Enhanced",
    "CelestialFighterAircraft_WithBlueTrailSomke",
    "CelestialFighterAircraft_WithRedTrailSomke", "CelestialFighterAircraft_WithTrailSomke",
    "CelestialFighterAircraft_WithWhiteTrailSomke", "CelestialInfiltrationInfantry_02",
    "CelestialInfiltrationInfantry_03", "CelestialInfiltrationInfantry_EMC",
    "CelestialInterceptorAircraft_Enhanced", "CelestialLongRangeMissileVehicle",
    "JapanAntiAirShip_Enhanced", "JapanAntiAirVehicleTech1_Enhanced",
    "JapanAntiAirVehicleTech1_Enhanced_Water", "JapanAntiInfantryVehicle_Enhanced",
    "JapanAntiInfantryVehicle_Enhanced_Water", "JapanAntiNavyShipTech3_Enhanced",
    "JapanAntiStructureShip_Enhanced", "JapanAntiStructureVehicle_Enhanced",
    "JapanAntiVehicleInfantry_Ambush", "JapanAntiVehicleShip_Enhanced",
    "JapanAntiVehicleVehicleTech1_Naval", "JapanAntiVehicleVehicleTech3_Movie",
    "JapanInterceptorAircraft_Ground", "JapanInterceptorAircraft_WarfactoryWater",
    "JapanKingOniXMecha_Enhanced", "JapanMissileMechaAdvanced_Enhanced",
    "JapanMissileMechaAdvanced_Enhanced_Water", "SovietAntiAirShip_Ground",
    "SovietAntiGroundAircraft_Enhanced", "SovietAntiGroundAttacker_Enhanced",
    "SovietAntiNavyShipTech1_AirAssault", "SovietAntiNavyShipTech1_Enhanced",
    "SovietAntiNavyShipTech2_Enhanced", "SovietAntiStructureShip_Enhanced",
    "SovietAntiStructureVehicle_Enhanced", "SovietAntiVehicleVehicleTech3_Enhanced",
    "SovietAntiVehicleVehicleTech3_WOT", "SovietAntiVehicleVehicleTech4_Enhanced",
    "SovietBomberAircraft_Movie", "SovietFighterAircraft_Enhanced",
    "SovietHeavyAntiVehicleInfantry_Enhanced", "SovietHeavyAntiVehicleVehicleTech2_Enhanced",
    "SovietInterceptorAircraft_Enhanced", "SovietSledgehammerSPG_Enhanced",
    "SovietTransportAircraft_HeavyCannon",
}
for variantCreateOnlyIndex = 1, getn(g_BattleVariantCreateOnlyTypes), 1 do
    -- 直接写字符串会报 bad argument #2 to 'call' (table expected, got string)。
    call(exObjectRegisterCreateEvent, { g_BattleVariantCreateOnlyTypes[variantCreateOnlyIndex] })
end

-- 摇光：T4 解锁前只保留当前回合部署的批次，解锁后回到默认寿命。
g_YaoguangUnitTypeHashes = {
    [FastHash("CelestialAdvanceAircraftTech4")] = true,
    [FastHash("CelestialAdvanceAircraftTech4_Enhanced")] = true,
}

g_PlayerT4TechUnlocked = g_PlayerT4TechUnlocked
    or { false, false, false, false, false, false, false, false }

function IsYaoguangBattleSideT4Unlocked(ownerPlayerName)
    local sideSeats = nil
    if ownerPlayerName == "PlyrCivilian" then
        sideSeats = g_Seat7
    elseif ownerPlayerName == "PlyrCreeps" then
        sideSeats = g_Seat8
    else
        return false
    end
    -- 每个席位一份 Player_N/UNLOCK3__N 脚本（8 人局共 8 份）是所有模式最终的 T4 科技解封入口：
    -- 标准模式的推塔/自然解锁、死亡模式的开局推塔及升本模式均会执行它。
    for seatPos = 1, 4, 1 do
        if g_PlayerT4TechUnlocked[sideSeats[seatPos]] then
            return true
        end
    end
    return false
end

-- 存活周期豁免：八个预设守护神（名单见 BasicVar 的 PresetGuardian）与技能召唤的龙船。
function IsBattleUnitLifetimeExempt(objectId, unit)
    if unit == nil then
        return false
    end
    if IsTowerGuardian ~= nil and IsTowerGuardian(unit) then
        return true
    end
    for i = 1, getn(g_TargetGroupNames.PresetGuardian), 1 do
        local guard = GetObjectByScriptName(g_TargetGroupNames.PresetGuardian[i])
        if guard ~= nil and ObjectGetId(guard) == objectId then
            return true
        end
    end
    -- 龙船家族 + 电脑方自己的攻击队 = 技能「龙行天下」召唤的船（同 IsSkillDragonShip 口径）。
    if g_PlayerDragonShipHashes[ObjectGetInstanceId(unit)] then
        local ownerName = ObjectPlayerScriptName(unit)
        local teamName = ObjectTeamName(unit)
        if (ownerName == "PlyrCivilian" or ownerName == "PlyrCreeps")
            and (teamName == "ATTACK" or teamName == ownerName .. "/ATTACK") then
            return true
        end
    end
    return false
end

-- 到期清除。引擎会回收对象 id，回调里用模板哈希和归属复核，
-- 避免误杀复用了同一 id 的新单位。
function ScheduleBattleUnitLifetimeKill(objectId, expectedInstanceId,
    ownerPlayerName, rounds, preT4Rule)
    if RoundLuaManager == nil or RoundLuaManager.DelayCallOnRoundBegin == nil then
        return
    end
    RoundLuaManager.DelayCallOnRoundBegin(
        function(id, expectedHash, sideOwnerName, isPreT4)
            if not ObjectIsAlive(id) then
                return
            end
            if ObjectGetInstanceId(id) ~= expectedHash then
                return
            end
            if ObjectPlayerScriptName(id) ~= sideOwnerName then
                return
            end
            -- 寿命到期前刚好解锁 T4 时，摇光转为默认寿命而不是被清除。
            if isPreT4 and IsYaoguangBattleSideT4Unlocked(sideOwnerName) then
                ScheduleBattleUnitLifetimeKill(id, expectedHash, sideOwnerName,
                    g_BattleUnitLifetimeDefaultRounds, false)
                return
            end
            -- 守护神与技能龙船到点也不清（永久存活）。
            local unit = GetObjectById(id)
            if IsBattleUnitLifetimeExempt(id, unit) then
                return
            end
            ExecuteAction("NAMED_KILL", unit)
        end, { objectId, expectedInstanceId, ownerPlayerName, preT4Rule }, rounds)
end

-- 只登记双方 AI 部署到战场的单位，玩家实际生产/被赠送的单位不处理。
function RegisterBattleUnitLifetime(createdObjId, createdObjInstanceId, ownerPlayerName)
    if ownerPlayerName ~= "PlyrCreeps"
        and ownerPlayerName ~= "PlyrCivilian" then
        return
    end
    if g_BattleUnitLifetimeExcludedTypes[createdObjInstanceId] then
        return
    end
    -- 守护神与技能龙船根本不登记（到期回调里还有一次判定兜底）。
    if IsBattleUnitLifetimeExempt(createdObjId, GetObjectById(createdObjId)) then
        return
    end
    if g_YaoguangUnitTypeHashes[createdObjInstanceId] then
        -- 摇光在 T4 解锁前只保留当前回合部署的批次；玩家实际生产摇光的
        -- 独立 3 个限额不受影响。
        if IsYaoguangBattleSideT4Unlocked(ownerPlayerName) then
            ScheduleBattleUnitLifetimeKill(createdObjId, createdObjInstanceId,
                ownerPlayerName, g_BattleUnitLifetimeDefaultRounds, false)
        else
            ScheduleBattleUnitLifetimeKill(createdObjId, createdObjInstanceId,
                ownerPlayerName, 1, true)
        end
        return
    end
    local rounds = g_BattleUnitLifetimeRounds[createdObjInstanceId]
    if rounds == nil then
        rounds = g_BattleUnitLifetimeDefaultRounds
    end
    ScheduleBattleUnitLifetimeKill(createdObjId, createdObjInstanceId,
        ownerPlayerName, rounds, false)
end

-- 强化形态也能触发创建事件；普通形态已由 UNITLIST 统一注册。
exObjectRegisterCreateEvent("CelestialAdvanceAircraftTech4_Enhanced")

function onUnitCreateEvent(createdObjId, createdObjInstanceId, ownerPlayerName)
    -- 存活周期是全模式底层规则，任何已注册模板的出生都要过一遍。
    RegisterBattleUnitLifetime(createdObjId, createdObjInstanceId, ownerPlayerName)
    local registered = g_UnitCreateEventFunc[createdObjInstanceId]
    if type(registered) == "function" then
        registered(createdObjId, createdObjInstanceId, ownerPlayerName)
    elseif registered ~= nil then
        for i = 1, getn(registered), 1 do
            registered[i](createdObjId, createdObjInstanceId, ownerPlayerName)
        end
    end
    -- PureDraw 使用已注册模板的统一出生观察器维护玩家单位登记。放在原有回调
    -- 之后执行，既不改变旧功能顺序，也能看到前置回调留下的脚本生成标记。
    if PureDrawOnAnyRegisteredUnitBorn ~= nil then
        PureDrawOnAnyRegisteredUnitBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    end
end
