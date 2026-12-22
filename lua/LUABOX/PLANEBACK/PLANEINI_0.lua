-- 空军换弹（附录 A.114）：飞机打空弹药 → 引擎让飞机返航 → 落在本方机场换弹区 →
AIRFIELD = AIRFIELD or {}
AIRFIELD[7] = AIRFIELD[7] or GetObjectByScriptName("AIRFIELD" .. 7)
AIRFIELD[8] = AIRFIELD[8] or GetObjectByScriptName("AIRFIELD" .. 8)

-- 换弹区判定：只认「己方阵营 + 飞机类别」，靠类别过滤器而不是模板名单。
g_RearmZoneFilter = g_RearmZoneFilter or CreateObjectFilter({
    Rule = "ANY",
    Relationship = "SAME_PLAYER",
    Include = "AIRCRAFT",
})
-- 半径与旧 PLANEREBORN（500）、玄冥信标的换弹判定同口径。
g_RearmZoneRadius = 500
-- 武器槽上限：与 17_death_triggers 的 IllusoryAmmoWeaponIndexMax 同口径（飞机最多 6 个槽）。
g_RearmWeaponMax = 6
-- 硬点上限：日冕的弹药机（轰炸机/攻击机，含伊尔）弹药挂在 hardpoint 1~2 上，
-- 读法与 MICROINI_0.lua 的 BomberHasWeaponAmmo / 18_basics_exchange 的 LimitIlBeaconAmmo 同口径。
g_RearmHardpointMax = 2
-- ordering 上限：伊尔的弹仓在 ordering 2，必须扫到第二层。
g_RearmOrderMax = 2

-- 观测到的「模板 × ordering × 硬点 × 槽」最大弹药量：上限 API 读不到时拿它当上限。
g_RearmObservedMax = g_RearmObservedMax or {}

function g_RearmSlotKey(unit, ordering, hardpoint, weaponIndex)
    return tostring(ObjectGetInstanceId(unit)) .. "|" .. tostring(ordering) .. "|"
        .. tostring(hardpoint) .. "|" .. tostring(weaponIndex)
end

-- 引擎这几个弹药 API 会**一次返回多个值**（第二项是字符串），所以绝不能写
-- `tonumber(API(...))` —— 那会把第二个返回值也当成 tonumber 的参数，抛`bad argument #2 to 'tonumber'` 
function g_RearmToNumber(value)
    if value == nil then
        return nil
    end
    if type(value) == "number" then
        return value
    end
    if type(value) == "string" then
        local text = strsub(value, 1, strlen(value))
        local result = 0
        local digits = 0
        for i = 1, strlen(text), 1 do
            local code = strbyte(text, i)
            if code >= 48 and code <= 57 then
                result = result * 10 + (code - 48)
                digits = digits + 1
            elseif digits > 0 then
                break
            end
        end
        if digits > 0 then
            return result
        end
    end
    return nil
end

-- 补满弹药。返回 wrote（真的写入了弹药）/ full（现在已经是满弹）。
-- 目标值口径：优先用 API 上限，读不到就退回观测上限；上限为 0 或都读不到则不写。
function g_RearmRefillAmmo(unit)
    if unit == nil or ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount == nil
        or ObjectSetWeaponSetUpdateWeaponCurrentAmmoCount == nil then
        return false, false
    end
    local wrote = false
    local sawSlot = false
    local allFull = true
    for ordering = 1, g_RearmOrderMax, 1 do
        for hardpoint = 1, g_RearmHardpointMax, 1 do
            for weaponIndex = 1, g_RearmWeaponMax, 1 do
                local rawCurrent = ObjectGetWeaponSetUpdateWeaponCurrentAmmoCount(
                    unit, hardpoint, ordering, weaponIndex)
                local current = g_RearmToNumber(rawCurrent)
                if current ~= nil then
                    sawSlot = true
                    local key = g_RearmSlotKey(unit, ordering, hardpoint, weaponIndex)
                    local observed = g_RearmObservedMax[key]
                    if observed == nil or current > observed then
                        g_RearmObservedMax[key] = current
                        observed = current
                    end
                    local maxAmmo = nil
                    if ObjectGetWeaponSetUpdateWeaponMaxAmmoCount ~= nil then
                        local rawMax = ObjectGetWeaponSetUpdateWeaponMaxAmmoCount(
                            unit, hardpoint, ordering, weaponIndex)
                        maxAmmo = g_RearmToNumber(rawMax)
                    end
                    local target = maxAmmo
                    if target == nil or target < 1 then
                        target = observed
                    elseif observed ~= nil and target > observed then
                        g_RearmObservedMax[key] = target
                    end
                    if target ~= nil and target < 1 then
                        target = nil
                    end
                    if target == nil then
                        allFull = false
                    elseif current < target then
                        ObjectSetWeaponSetUpdateWeaponCurrentAmmoCount(
                            unit, hardpoint, ordering, weaponIndex, target)
                        -- 写完之后把观测上限抬到目标值，否则上限读不到的槽下次会以 0 为参照。
                        if observed == nil or observed < target then
                            g_RearmObservedMax[key] = target
                        end
                        wrote = true
                    end
                end
            end
        end
    end
    if not sawSlot then
        return false, false
    end
    return wrote, (allFull or wrote)
end

-- 重新出发：先清掉「返航/落地待命」的旧命令，再给一条攻击移动令（路径点与炮车 AI 同一张表）。
function g_RearmRelaunch(unit, sideIndex)
    local waypoint = nil
    if g_PrioritySiegeAttackWaypoint ~= nil then
        waypoint = g_PrioritySiegeAttackWaypoint[sideIndex]
    end
    if waypoint == nil then
        return false
    end
    ExecuteAction("NAMED_STOP", unit)
    if ObjectSetTargetChooserNextAutoAcquireDelay ~= nil then
        ObjectSetTargetChooserNextAutoAcquireDelay(unit, 0)
    end
    ExecuteAction("ATTACK_MOVE_NAMED_UNIT_TO", unit, waypoint)
    return true
end

g_RearmPushOn = 0

-- 函数名沿用 PLANEREBORN：两个 WB 脚本（PLANEREBORN / PLANEREBORN__1，每 5 秒评估一次）
-- 还在调它，签名保持不变；原来那 4 个参数（出生点表 / 队伍 / 攻击队 / 队伍引用）现在不再使用。
function PLANEREBORN(UNITSP, UNITTEAM, UNITATTACKTEAM, UNITCH)
    for sideIndex = 7, 8, 1 do
        local airfield = AIRFIELD[sideIndex]
        if airfield ~= nil then
            local x0, y0, z0 = ObjectGetPosition(airfield)
            -- 机场锚点被引擎 bug 丢掉时坐标不可用：跳过这一侧，绝不拿 nil 坐标去扫半径。
            if g_SpawnPointPosOk == nil or g_SpawnPointPosOk(x0, y0) == 1 then
                local units, count = g_SideFindObjects(sideIndex, {
                    X = x0, Y = y0, Z = z0,
                    Radius = g_RearmZoneRadius,
                    DistType = "CENTER_2D",
                }, g_RearmZoneFilter)
                if units ~= nil and count ~= nil and count > 0 then
                    for i = 1, count, 1 do
                        local plane = units[i]
                        if plane ~= nil and ObjectIsAlive(plane) then
                            local wrote, full = g_RearmRefillAmmo(plane)
                            -- 机场补弹完成：同一批（含各机型混编）在轰炸机侧置位，
                            -- 下一拍整体重新随机分单（见 19_extra.lua 的轰炸机段）。
                            if wrote and g_BomberAssignmentRebuildBySide ~= nil
                                and IsBomberPriorityUnit ~= nil
                                and IsBomberPriorityUnit(plane) then
                                g_BomberAssignmentRebuildBySide[sideIndex] = true
                                -- 已经在这里消费过「补弹」事件，别让下一拍再置一次、
                                -- 连着洗两轮牌。
                                if g_BomberEmptyByUnitId ~= nil then
                                    g_BomberEmptyByUnitId[ObjectGetId(plane)] = nil
                                end
                            end
                            if g_RearmPushOn == 1 and (wrote or full) then
                                g_RearmRelaunch(plane, sideIndex)
                            end
                        end
                    end
                end
            end
        end
    end
end
