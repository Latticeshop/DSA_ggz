-- 讲解见 analysis/地图注释说明文档.md 附录 A.22

function PureDrawIsHumanPlayer(playerIndex)
    return EvaluateCondition("PLAYER_IS_HUMAN_OR_AI_PERSONALITY", "Player_" .. playerIndex, "Human")
end

function PureDrawGetQuotaDisplayDirection(playerIndex)
    local playerPosition = exWaypointGetPos(format("Player_%d_Start", playerIndex))
    local startXTotal = 0
    for i = 1, 8, 1 do
        local startPosition = exWaypointGetPos(format("Player_%d_Start", i))
        startXTotal = startXTotal + startPosition[1]
    end
    -- 左侧出生点的海岸在基地左边，因此余额展示统一放到基地右侧。
    if playerPosition[1] < startXTotal / 8 then
        return 1
    end
    return -1
end

function PureDrawSpawnQuotaWall(playerIndex, slot)
    if not PureDrawIsHumanPlayer(playerIndex) then
        return
    end
    local p = exWaypointGetPos(format("Player_%d_Start", playerIndex))
    local direction = PureDrawGetQuotaDisplayDirection(playerIndex)
    local name = format("PureDrawQuota_%d_%d", playerIndex, slot)
    ExecuteAction("NAMED_DELETE", name)
    -- AlliedWallPiece 使用公告等待阶段已经验证过的生成通道：先在现有投票路径点创建，
    -- 再移动到基地旁。不要占用 Player_N 名称，否则会破坏原有的阅读完成判定。
    ExecuteAction("CREATE_NAMED_ON_TEAM_AT_WAYPOINT", name, "AlliedWallPiece",
        "PlyrCreeps/teamPlyrCreeps", "toupiaodian" .. playerIndex)
    local wall = GetObjectByScriptName(name)
    if wall ~= nil then
        ObjectSetPosition(wall,
            p[1] + direction * 260,
            p[2] + (slot - 3) * 38,
            p[3])
        ExecuteAction("UNIT_AFFECT_OBJECT_PANEL_FLAGS", wall, "Indestructible", true)
    end
end

function PureDrawCreateQuotaDisplay(playerIndex)
    if g_PureDrawQuotaDisplaySlots == nil then
        g_PureDrawQuotaDisplaySlots = {}
    end
    local quota = g_PureDrawQuota[playerIndex] or 0
    local displaySlots = PureDrawGetQuotaCap(playerIndex)
    local previousSlots = g_PureDrawQuotaDisplaySlots[playerIndex] or 0
    if previousSlots > displaySlots then
        displaySlots = previousSlots
    end
    if quota > displaySlots then
        displaySlots = quota
    end
    for slot = 1, displaySlots, 1 do
        ExecuteAction("NAMED_DELETE", format("PureDrawQuota_%d_%d", playerIndex, slot))
        if slot <= quota then
            PureDrawSpawnQuotaWall(playerIndex, slot)
        end
    end
    g_PureDrawQuotaDisplaySlots[playerIndex] = displaySlots
    if not PureDrawIsHumanPlayer(playerIndex) then
        return
    end
    local p = exWaypointGetPos(format("Player_%d_Start", playerIndex))
    local direction = PureDrawGetQuotaDisplayDirection(playerIndex)
    local labelName = format("PureDrawQuotaLabel_%d", playerIndex)
    ExecuteAction("NAMED_DELETE", labelName)
    ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", labelName, "MultiplayerBeacon",
        format("Player_%d/teamPlayer_%d", playerIndex, playerIndex), {
            X = p[1] + direction * 320,
            Y = p[2],
            Z = p[3],
        }, 0)
    TextDoActionLocalizedOnce("NAMED_SHOW_INFOBOX", labelName, "SCRIPT:PureDrawQuota", 0, "")
end

function PureDrawGetQuotaCap(playerIndex)
    if g_PureDrawQuotaCap == nil then
        g_PureDrawQuotaCap = {}
    end
    local cap = g_PureDrawQuotaCap[playerIndex]
    if cap == nil then
        cap = g_PureDrawConfig.ProductionQuota
        g_PureDrawQuotaCap[playerIndex] = cap
    end
    return cap
end

function PureDrawCanEnableUnit(playerIndex, info)
    -- 摇光 / 超级要塞核心只在「死亡模式 + 抽卡模式(2/3)」禁造；死亡非抽卡和抽卡功能(1)不封。
    if info.LockPlayerProduction and g_GameMode == 2
        and (g_DrawMode == 2 or g_DrawMode == 3) then
        return false
    end
    -- 禁用模式：被禁兵种不参与抽卡（双形态需全部兵种被禁，见 UNITCOUNTERINI_0.lua）。
    if BanModeIsNameBanned(info.Type) == 1 then
        return false
    end
    local round = exCounterGetByName("lvc") or 0
    if info.ProductionUnlockRound ~= nil and round < info.ProductionUnlockRound then
        return false
    end
    if g_DisableSeaArmy == 1 and info.NoNavyProductionUnlockRound ~= nil
        and round < info.NoNavyProductionUnlockRound then
        return false
    end
    if info.IsBigShip then
        local unlocked = g_PureDrawT4ShipUnlocked ~= nil
            and g_PureDrawT4ShipUnlocked[playerIndex] == true
        if not unlocked then
            -- 标准 / 升本模式的核心也可能由 T4 科技正常开放，海 3 塔标志只是其中一条解锁路径。
            -- 不能只认标志，否则工厂维护结束后会把本来可造的核心留在禁造状态。
            if info.Type ~= "JapanGigaFortressShipEgg"
                or g_PlayerHasT4TechBuilding == nil
                or not g_PlayerHasT4TechBuilding("Player_" .. playerIndex) then
                return false
            end
        end
        if info.Type ~= "JapanGigaFortressShipEgg"
            and exCounterGetByName("bigshiplimit" .. playerIndex) >= 2 then
            return false
        end
    end
    -- 生产额度按「实际生产数」卡；池子实有数到池上限（3×控制席位 + 海克斯赠送）时也不再抽，
    if info.IsYaoguang and GetPlayerYaoguangCount ~= nil and YAOGUANG_LIMIT ~= nil
        and GetPlayerYaoguangCount(playerIndex) >= YAOGUANG_LIMIT then
        return false
    end
    if info.IsYaoguang and GetPlayerPoolYaoguangCount ~= nil
        and GetPlayerYaoguangPoolCap ~= nil
        and GetPlayerPoolYaoguangCount(playerIndex) >= GetPlayerYaoguangPoolCap(playerIndex) then
        return false
    end
    return true
end

function PureDrawSetPlayerBuildability(playerIndex, enable)
    local playerName = "Player_" .. playerIndex
    for tier = 1, 4, 1 do
        local pool = g_UnitCatalogProduction[tier]
        for i = 1, getn(pool), 1 do
            local info = pool[i]
            local availability = false
            if enable and PureDrawCanEnableUnit(playerIndex, info) then
                availability = true
            end
            ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, info.Type, availability)
            local aliases = g_PureDrawProductionAliases[info.Type]
            if aliases ~= nil then
                for aliasIndex = 1, getn(aliases), 1 do
                    ExecuteAction("ALLOW_DISALLOW_ONE_BUILDING", playerName, aliases[aliasIndex], availability)
                end
            end
        end
    end
end

-- 单位创建回调触发时，引擎仍可能在本帧末尾刷新刚完成生产的建造按钮，
-- 覆盖上面的即时禁造，因此下一帧再重套用一次按钮状态。
function PureDrawReapplyExhaustedQuotaAfterProduction(playerIndex)
    if (g_DrawMode ~= 2 and g_DrawMode ~= 3)
        or (g_PureDrawQuota[playerIndex] or 0) > 0 then
        return
    end
    PureDrawSetPlayerBuildability(playerIndex, false)
end

function PureDrawRefreshQuota(playerIndex)
    g_PureDrawQuota[playerIndex] = PureDrawGetQuotaCap(playerIndex)
    PureDrawSetPlayerBuildability(playerIndex, true)
    PureDrawCreateQuotaDisplay(playerIndex)
    if PureDrawIsHumanPlayer(playerIndex) then
        exAddTextToPublicBoardForPlayer("Player_" .. playerIndex,
            Localization.get("pure_draw.quota.refreshed", g_PureDrawQuota[playerIndex]), 8)
    end
end

-- 继承：当前余额与上限一起并入；退出者上限归零，避免之后的刷新又给他补出余额。
function PureDrawTransferQuota(fromIndex, toIndex)
    if (g_DrawMode ~= 2 and g_DrawMode ~= 3) or g_PureDrawQuota == nil then
        return
    end
    if fromIndex == nil or toIndex == nil or fromIndex == toIndex then
        return
    end
    g_PureDrawQuotaCap[toIndex] = PureDrawGetQuotaCap(toIndex)
        + PureDrawGetQuotaCap(fromIndex)
    g_PureDrawQuotaCap[fromIndex] = 0
    g_PureDrawQuota[toIndex] = (g_PureDrawQuota[toIndex] or 0)
        + (g_PureDrawQuota[fromIndex] or 0)
    g_PureDrawQuota[fromIndex] = 0
    -- 退出者名下的围墙可能被引擎连同资产转给继承者；按名字重新画能一并清掉旧槽位。
    PureDrawCreateQuotaDisplay(fromIndex)
    PureDrawCreateQuotaDisplay(toIndex)
    if PureDrawReapplyPlayerQuota ~= nil then
        PureDrawReapplyPlayerQuota(toIndex)
    end
end

-- 无人继承：余额和上限一起清空，并删除旧围墙。
function PureDrawClearQuotaOnRemoval(playerIndex)
    if (g_DrawMode ~= 2 and g_DrawMode ~= 3) or g_PureDrawQuota == nil then
        return
    end
    g_PureDrawQuota[playerIndex] = 0
    if g_PureDrawQuotaCap ~= nil then
        g_PureDrawQuotaCap[playerIndex] = 0
    end
    PureDrawCreateQuotaDisplay(playerIndex)
end

function PureDrawGetBuildCost(createdObjInstanceId)
    local info = g_UnitCatalogProductionInfoByHash[createdObjInstanceId]
    if info == nil then
        return 0
    end
    for faction = 1, 4, 1 do
        for category = 1, 4, 1 do
            local units = g_RecycleBtnsMapByFaction[faction][category]
            for i = 1, getn(units), 1 do
                if units[i].Type == info.Type then
                    return units[i].Money or 0
                end
            end
        end
    end
    return 0
end

function PureDrawTryConsumeProductionQuota(createdObjId, createdObjInstanceId,
    playerIndex, ownerPlayerName, retriesLeft)
    if not ObjectIsAlive(createdObjId)
        or (g_DrawMode ~= 2 and g_DrawMode ~= 3) then
        return
    end
    local producer = ObjectGetProducerObject(createdObjId)
    if producer == nil then
        -- 无生产者的单位（箱子结果/赠送/凭空出现）不消耗生产余额。
        if retriesLeft > 0 then
            SchedulerModule.delay_call(PureDrawTryConsumeProductionQuota, 1, {
                createdObjId, createdObjInstanceId, playerIndex, ownerPlayerName, retriesLeft - 1
            })
            return
        end
        if createdObjInstanceId ~= FastHash("JapanMechaX")
            and createdObjInstanceId ~= FastHash("JapanKingOniXMecha_Enhanced") then
            return
        end
    end
    local oldQuota = g_PureDrawQuota[playerIndex] or 0
    if oldQuota <= 0 then
        -- 兜底路径也重新锁定，防止未知外部脚本或引擎时序再次打开按钮。
        PureDrawSetPlayerBuildability(playerIndex, false)
        SchedulerModule.delay_call(PureDrawReapplyExhaustedQuotaAfterProduction, 1, { playerIndex })
        if PureDrawRemoveKnownPlayerUnit ~= nil then
            PureDrawRemoveKnownPlayerUnit(createdObjId)
        end
        ExecuteAction("NAMED_DELETE", GetObjectById(createdObjId))
        exAddTextToPublicBoardForPlayer(ownerPlayerName,
            Localization.get("pure_draw.quota.exceeded"), 6)
        return
    end
    g_PureDrawProducedUnitIds[createdObjId] = true
    g_PureDrawQuota[playerIndex] = oldQuota - 1
    ExecuteAction("NAMED_DELETE", format("PureDrawQuota_%d_%d", playerIndex, oldQuota))
    exAddTextToPublicBoardForPlayer(ownerPlayerName,
        Localization.get("pure_draw.quota.remaining", g_PureDrawQuota[playerIndex]), 5)
    if g_PureDrawQuota[playerIndex] <= 0 then
        PureDrawSetPlayerBuildability(playerIndex, false)
        SchedulerModule.delay_call(PureDrawReapplyExhaustedQuotaAfterProduction, 1, { playerIndex })
    end
end
