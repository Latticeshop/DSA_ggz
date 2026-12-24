-- 自定义抽卡检测：箱被开启时先出现 CelestialEnergyRailgunAirdrop_Collapse，
-- 从碎片对象 ID 开始按连号抓取同批原生结果，不再依赖具体 DummySeed 模板名。

function PureDrawRegisterKnownPlayerUnit(unitId, instanceId)
    if unitId == nil then
        return
    end
    local known = g_PureDrawKnownPlayerUnitIds[unitId]
    if known ~= nil then
        if instanceId ~= nil then
            known.InstanceId = instanceId
        end
        return
    end
    g_PureDrawKnownPlayerUnitSerial = g_PureDrawKnownPlayerUnitSerial + 1
    g_PureDrawKnownPlayerUnitIds[unitId] = {
        Serial = g_PureDrawKnownPlayerUnitSerial,
        InstanceId = instanceId,
    }
end

function PureDrawRemoveKnownPlayerUnit(unitId)
    if unitId == nil then
        return
    end
    g_PureDrawKnownPlayerUnitIds[unitId] = nil
    g_PureDrawScriptCreatedUnitIds[unitId] = nil
end

function PureDrawIsKnownPlayerUnit(unitId)
    return g_PureDrawKnownPlayerUnitIds[unitId] ~= nil
end

-- 记录抽卡启用时已经存在的玩家单位；其他玩法仍用这份登记表区分单位来源。
function PureDrawInitializeKnownPlayerUnits()
    if g_PureDrawKnownPlayerUnitFilter == nil then
        g_PureDrawKnownPlayerUnitFilter = CreateObjectFilter({
            Relationship = "SAME_PLAYER",
            Include = "SELECTABLE",
            Exclude = "STRUCTURE",
            ExcludeThing = { "LuckyUnitCrateSeed", "UnitCrateNew", "UnitCrate" },
        })
    end
    for playerIndex = 1, 8, 1 do
        local units, count = ObjectFindObjects(P[playerIndex], nil,
            g_PureDrawKnownPlayerUnitFilter)
        for i = 1, count, 1 do
            local unitId = ObjectGetId(units[i])
            PureDrawRegisterKnownPlayerUnit(unitId, ObjectGetInstanceId(unitId))
        end
    end
end

function PureDrawOnBuildableUnitBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    local playerIndex = g_PlayerNameToIndex[ownerPlayerName]
    if (g_DrawMode ~= 2 and g_DrawMode ~= 3) or playerIndex == nil then
        return
    end
    if g_PureDrawScriptCreatedUnitIds[createdObjId] then
        g_PureDrawScriptCreatedUnitIds[createdObjId] = nil
        PureDrawRegisterKnownPlayerUnit(createdObjId, createdObjInstanceId)
        return
    end
    local producer = ObjectGetProducerObject(createdObjId)
    if producer == nil then
        if createdObjInstanceId ~= FastHash("JapanMechaX")
            and createdObjInstanceId ~= FastHash("JapanKingOniXMecha_Enhanced") then
            return
        end
    end
    PureDrawTryConsumeProductionQuota(createdObjId, createdObjInstanceId,
        playerIndex, ownerPlayerName, 3)
end

g_PureDrawRegisteredProductionHashes = {}
for tier = 1, 4, 1 do
    local pool = g_UnitCatalogProduction[tier]
    for i = 1, getn(pool), 1 do
        local unitHash = FastHash(pool[i].Type)
        if not g_PureDrawRegisteredProductionHashes[unitHash] then
            RegisterUnitCreateCallback(pool[i].Type, PureDrawOnBuildableUnitBorn)
            g_PureDrawRegisteredProductionHashes[unitHash] = true
        end
        local aliases = g_PureDrawProductionAliases[pool[i].Type]
        if aliases ~= nil then
            for aliasIndex = 1, getn(aliases), 1 do
                local aliasHash = FastHash(aliases[aliasIndex])
                if not g_PureDrawRegisteredProductionHashes[aliasHash] then
                    RegisterUnitCreateCallback(aliases[aliasIndex], PureDrawOnBuildableUnitBorn)
                    g_PureDrawRegisteredProductionHashes[aliasHash] = true
                end
            end
        end
    end
end

function PureDrawChooseFromUnitList(source)
    if source == nil then
        return nil
    end
    local eligible = {}
    for i = 1, getn(source), 1 do
        local info = source[i]
        if BanModeIsNameBanned(info.Type) == 0 then
            tinsert(eligible, info)
        end
    end
    if getn(eligible) == 0 then
        return nil
    end
    local index = floor(GetRandomNumber() * getn(eligible)) + 1
    if index > getn(eligible) then
        index = getn(eligible)
    end
    return eligible[index]
end

-- T4→T5 特殊独立池里的 CelestialMCV 是「召唤原版龙船」结果；1% MCV 特殊池里的
-- CelestialMCV 不经过这里，仍走玩家 MCV → 伏龙殿 / 回收路线。
for i = 1, getn(g_UnitCatalogSpecial), 1 do
    if g_UnitCatalogSpecial[i].Type == "CelestialMCV" then
        g_UnitCatalogSpecial[i].SummonDragonShip = true
    end
end

-- MCV 特殊单位池：四阵营基础基地车，按 g_PureDrawConfig.MvcChance（当前 1%）判定，不看科技等级。
-- 具体阵营复用 MCV 符文的持有检测：只从玩家尚未拥有阵营的基地车中随机。
g_PureDrawMvcSpecial = {
    { Type = "AlliedMCV", CustomDrawCount = 1 },
    { Type = "SovietMCV", CustomDrawCount = 1 },
    { Type = "JapanMCV", CustomDrawCount = 1 },
    { Type = "CelestialMCV", CustomDrawCount = 1 },
}

function PureDrawChooseMvcSpecial(playerName)
    local playerIndex = g_PlayerNameToIndex[playerName]
    if playerIndex == nil then
        return nil
    end
    local owned = {}
    if HextechRune ~= nil and HextechRune.GetOwnedMcvFactions ~= nil then
        owned = HextechRune:GetOwnedMcvFactions(playerIndex) or {}
    end
    local candidates = {}
    for faction = 1, 4, 1 do
        if not owned[faction] then
            tinsert(candidates, faction)
        end
    end
    if getn(candidates) == 0 then
        return nil
    end
    local index = floor(GetRandomNumber() * getn(candidates)) + 1
    if index > getn(candidates) then
        index = getn(candidates)
    end
    return g_PureDrawMvcSpecial[candidates[index]]
end

function PureDrawChooseWeightedUnit()
    local roll = GetRandomNumber() * 100
    local cumulative = 0
    local selectedTier = 4
    for tier = 1, 4, 1 do
        cumulative = cumulative + g_PureDrawConfig.TierWeights[tier]
        if roll < cumulative then
            selectedTier = tier
            break
        end
    end
    if selectedTier == 4
        and GetRandomNumber() < (g_UnitCatalogSpecialChance or 0.05) then
        local special = PureDrawChooseFromUnitList(g_UnitCatalogSpecial)
        if special ~= nil then
            return special
        end
    end
    return PureDrawChooseFromUnitList(g_UnitCatalogDraw[selectedTier])
end

function PureDrawGetPlayerTechLimit(playerName)
    local seat = g_PlayerNameToIndex[playerName]
    if seat == nil then
        return 1
    end
    local level = 1
    if HextechRune ~= nil and HextechRune.GetPlayerEffectiveTechLevel ~= nil then
        -- 含「未来已到」只给符文拥有者的科技上限提升（按已生效记录的阶数；继承不重算）。
        level = tonumber(HextechRune:GetPlayerEffectiveTechLevel(seat)) or 1
    else
        local side = nil
        if g_SeatToSide ~= nil then
            side = g_SeatToSide(seat)
        end
        if side ~= nil and AICOMP ~= nil
            and AICOMP.GetSideTechLevel ~= nil then
            level = tonumber(AICOMP.GetSideTechLevel(side)) or 1
        end
    end
    if level < 1 then
        level = 1
    end
    if level > 4 then
        level = 4
    end
    if level >= 4 and g_PlayerHasT4TechBuilding ~= nil
        and not g_PlayerHasT4TechBuilding(playerName) then
        level = 3
    end
    return level
end

-- 随科技等级：按科技阶梯权重抽阶（低阶每阶 100，下一阶惊喜 10）。
-- 上限 T1：T1 100 + T2 10；T2：T1 100 + T2 100 + T3 10；
-- T3：T1 100 + T2 100 + T3 100 + T4 10；T4：T1~T4 各 100。
-- 只有「本来就在普通 T4 池」的 T4（非下一阶惊喜）才进入 5% 特殊池；
-- 因此 T3 上限抽到的惊喜 T4 只是普通 T4，不会连锁到特殊池/T5。
function PureDrawChooseTechLimitedUnit(playerName)
    local techLimit = PureDrawGetPlayerTechLimit(playerName)
    local tierWeights = {}
    local tierPools = {}
    local totalWeight = 0
    for tier = 1, 4, 1 do
        local weight = 0
        if tier <= techLimit then
            weight = 100
        elseif tier == techLimit + 1 then
            weight = 10
        end
        if weight > 0 then
            local eligible = {}
            local source = g_UnitCatalogDraw[tier]
            if source ~= nil then
                for i = 1, getn(source), 1 do
                    local info = source[i]
                    if BanModeIsNameBanned(info.Type) == 0 then
                        tinsert(eligible, info)
                    end
                end
            end
            if getn(eligible) > 0 then
                tierWeights[tier] = weight
                tierPools[tier] = eligible
                totalWeight = totalWeight + weight
            end
        end
    end
    if totalWeight <= 0 then
        return nil
    end
    local roll = GetRandomNumber() * totalWeight
    local cumulative = 0
    local selectedTier = nil
    local selectedIsSurprise = false
    for tier = 1, 4, 1 do
        local weight = tierWeights[tier]
        if weight ~= nil then
            cumulative = cumulative + weight
            if roll < cumulative then
                selectedTier = tier
                selectedIsSurprise = (weight < 100)
                break
            end
        end
    end
    if selectedTier == nil then
        -- 浮点边界兜底：取最后一个有权重的阶级
        for tier = 4, 1, -1 do
            if tierWeights[tier] ~= nil then
                selectedTier = tier
                selectedIsSurprise = (tierWeights[tier] < 100)
                break
            end
        end
    end
    if selectedTier == nil then
        return nil
    end
    local pool = tierPools[selectedTier]
    local index = floor(GetRandomNumber() * getn(pool)) + 1
    if index > getn(pool) then
        index = getn(pool)
    end
    local info = pool[index]
    -- 只让从正常 100 权重档抽出的 T4 触发特殊池；10 权重的下一阶惊喜桶（如 T3 上限的 T4）
    -- 不触发特殊池，也不再二次连锁到 T5。这里只看中奖桶，不额外判断玩家科技等级。
    if selectedTier == 4 and not selectedIsSurprise and info.Tier == 4 then
        if GetRandomNumber() < (g_UnitCatalogSpecialChance or 0.05) then
            local special = PureDrawChooseFromUnitList(g_UnitCatalogSpecial)
            if special ~= nil then
                return special
            end
        end
    end
    return info
end

function PureDrawChooseCustomDrawUnit(playerName)
    if GetRandomNumber() < g_PureDrawConfig.MvcChance then
        local mcv = PureDrawChooseMvcSpecial(playerName)
        if mcv ~= nil then
            return mcv
        end
    end
    if g_DrawMode == 2 then
        return PureDrawChooseTechLimitedUnit(playerName)
    end
    -- 抽卡功能与抽卡模式(全随机) 保持原来的 TierWeights 随机。
    return PureDrawChooseWeightedUnit()
end

-- 抽卡特殊池开出 CelestialMCV：不发给玩家、不进 UNITLIST/UNITCOUNT，按龙行天下的
-- 前塔落点给本方 AI 的攻击队生成一条原版数值的青龙战斗核心舰（一次一条）。
function PureDrawSummonDrawnDragonShip(playerIndex)
    if playerIndex == nil then
        return false
    end
    local sideAIPlayer = "PlyrCivilian"
    local sideIndex = 7
    local waypoint = "TD7"
    local angle = "0"
    if g_IsAngelSeat(playerIndex) then
        sideAIPlayer = "PlyrCreeps"
        sideIndex = 8
        waypoint = "TD8"
        angle = "180"
    end
    local pos = exWaypointGetPos(waypoint)
    if pos == nil then
        return false
    end
    exAddTextToPublicBoard(
        Localization.get("pure_draw.dragon_ship.summoned", playerIndex), 10)
    ExecuteAction("PLAY_SOUND_EFFECT", "CEL_DragonShip_VoicePack")
    local nextObjectId = GetNextObjectId()
    ExecuteAction("CREATE_OBJECT", "CelestialMCV", sideAIPlayer .. "/ATTACK",
        { X = pos[1], Y = pos[2], Z = pos[3] }, angle)
    local dragonship = GetObjectById(nextObjectId)
    if dragonship ~= nil and ObjectIsAlive(dragonship)
        and LEVELUP ~= nil and LEVELUP[sideIndex] ~= nil then
        local levelCount = tonumber(LEVELUP[sideIndex]) or 0
        for i = 1, levelCount, 1 do
            ExecuteAction("UNIT_GAIN_LEVEL", dragonship, 1)
        end
    end
    return true
end

function PureDrawSpawnCustomUnit(playerName, x, y, z)
    local info = PureDrawChooseCustomDrawUnit(playerName)
    if info == nil then
        return
    end
    if info.SummonDragonShip == true then
        local playerIndex = g_PlayerNameToIndex[playerName]
        if playerIndex ~= nil and PureDrawSummonDrawnDragonShip(playerIndex) then
            return
        end
    end
    local spawnCount = info.CustomDrawCount or 1
    for spawnIndex = 1, spawnCount, 1 do
        g_PureDrawCustomSpawnSerial = g_PureDrawCustomSpawnSerial + 1
        local unitName = format("PureDrawCustom_%d", g_PureDrawCustomSpawnSerial)
        local nextObjectId = GetNextObjectId()
        g_PureDrawScriptCreatedUnitIds[nextObjectId] = true
        ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", unitName, info.Type,
            format("%s/team%s", playerName, playerName), { X = x, Y = y, Z = z }, 0)
        local unit = GetObjectByScriptName(unitName)
        if ObjectIsAlive(unit) then
            local actualId = ObjectGetId(unit)
            if actualId ~= nextObjectId then
                g_PureDrawScriptCreatedUnitIds[nextObjectId] = nil
                g_PureDrawScriptCreatedUnitIds[actualId] = true
            end
            PureDrawRegisterKnownPlayerUnit(actualId, FastHash(info.Type))
        else
            g_PureDrawScriptCreatedUnitIds[nextObjectId] = nil
        end
    end
end

-- 空投阵型生成时登记的实际落点；给 AI 空投结果入攻击队使用。
function PureDrawIsNearAirdropPoint(unitId)
    local x, y, z = ObjectGetPosition(unitId)
    local detectRadius = 220
    for pointIndex = 1, getn(g_PureDrawActiveAirdropPoints), 1 do
        local point = g_PureDrawActiveAirdropPoints[pointIndex]
        local dx = x - point[1]
        local dy = y - point[2]
        if dx * dx + dy * dy <= detectRadius * detectRadius then
            return true
        end
    end
    return false
end

-- 玩家抽卡箱被开启时，同一帧里的碎片与原生结果单位共享一段连续对象 ID；
-- 碎片可能在队首、中间或队尾。以碎片为锚点向两侧扫描，整批删除后补发一次抽卡。

g_PureDrawCollapseTemplateTypes = {
    "CelestialEnergyRailgunAirdrop_Collapse",
    "CelestialEnergyRailgunAirdropT4_Collapse",
}
g_PureDrawCollapseTypeHashes = {}
for i = 1, getn(g_PureDrawCollapseTemplateTypes), 1 do
    g_PureDrawCollapseTypeHashes[FastHash(g_PureDrawCollapseTemplateTypes[i])] = true
end

function PureDrawOnCrateCollapseBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if g_DrawMode == nil or g_DrawMode == 0 then
        return
    end
    if g_PureDrawCollapseBatches[createdObjId] ~= nil then
        return
    end
    local x, y, z = ObjectGetPosition(createdObjId)
    if x == nil or y == nil then
        return
    end
    -- 中央空投箱也走同一碎片模板；空投落点已有登记，不能当成玩家幸运箱拦截。
    if PureDrawIsNearAirdropPoint(createdObjId) then
        return
    end
    g_PureDrawCollapseBatches[createdObjId] = {
        X = x, Y = y, Z = z,
        Frame = GetFrame(),
        ScanRetries = 0,
    }
    SchedulerModule.delay_call(PureDrawScanCollapseBatch, 1, { createdObjId })
end

function PureDrawDeleteCollapsedBatchAgain(unitId)
    local unit = GetObjectById(unitId)
    if unit ~= nil and ObjectIsAlive(unit) then
        ExecuteAction("NAMED_DELETE", unit)
    end
end

function PureDrawScanCollapseBatch(collapseId)
    local batch = g_PureDrawCollapseBatches[collapseId]
    if batch == nil then
        return
    end
    if g_DrawMode == nil or g_DrawMode == 0 then
        g_PureDrawCollapseBatches[collapseId] = nil
        return
    end
    if GetFrame() - batch.Frame > 3 then
        g_PureDrawCollapseBatches[collapseId] = nil
        return
    end

    local capturedIds = {}
    local capturedSet = {}
    local ownerPlayerName = nil
    local spawnX, spawnY, spawnZ = batch.X, batch.Y, batch.Z
    local maxCount = g_PureDrawConfig.CollapseBatchMaxObjects
    local radiusSquared = g_PureDrawConfig.CollapseBatchRadius
        * g_PureDrawConfig.CollapseBatchRadius

    -- 碎片可能在批次最前、中间或末尾：先向前找，再向后找。
    -- 两侧都只接受同归属、离碎片 <60 且没有 producer/不在已知表的单位。
    local id = collapseId - 1
    while id >= 1 and getn(capturedIds) < maxCount do
        local object = GetObjectById(id)
        if object == nil or not ObjectIsAlive(object) then
            break
        end
        if ObjectGetId(object) ~= id then
            break
        end
        local instanceId = ObjectGetInstanceId(id)
        if g_PureDrawCollapseTypeHashes[instanceId] then
            break
        end
        local x, y, z = ObjectGetPosition(object)
        if x == nil or y == nil or (x == 0 and y == 0) then
            break
        end
        local dx = x - batch.X
        local dy = y - batch.Y
        if dx * dx + dy * dy >= radiusSquared then
            break
        end
        local unitOwner = ObjectPlayerScriptName(object)
        if g_PlayerNameToIndex[unitOwner] == nil
            or (ownerPlayerName ~= nil and ownerPlayerName ~= unitOwner)
            or g_PureDrawKnownPlayerUnitIds[id]
            or g_PureDrawScriptCreatedUnitIds[id]
            or g_PureDrawProducedUnitIds[id]
            or ObjectGetProducerObject(id) ~= nil then
            break
        end
        ownerPlayerName = unitOwner
        capturedSet[id] = true
        tinsert(capturedIds, id)
        id = id - 1
    end
    id = collapseId + 1
    while getn(capturedIds) < maxCount do
        local object = GetObjectById(id)
        if object == nil or not ObjectIsAlive(object) then
            break
        end
        if ObjectGetId(object) ~= id then
            break
        end
        local instanceId = ObjectGetInstanceId(id)
        if g_PureDrawCollapseTypeHashes[instanceId] then
            break
        end
        local x, y, z = ObjectGetPosition(object)
        if x == nil or y == nil or (x == 0 and y == 0) then
            break
        end
        local dx = x - batch.X
        local dy = y - batch.Y
        if dx * dx + dy * dy >= radiusSquared then
            break
        end
        local unitOwner = ObjectPlayerScriptName(object)
        if g_PlayerNameToIndex[unitOwner] == nil
            or (ownerPlayerName ~= nil and ownerPlayerName ~= unitOwner)
            or g_PureDrawKnownPlayerUnitIds[id]
            or g_PureDrawScriptCreatedUnitIds[id]
            or g_PureDrawProducedUnitIds[id]
            or ObjectGetProducerObject(id) ~= nil then
            break
        end
        ownerPlayerName = unitOwner
        capturedSet[id] = true
        tinsert(capturedIds, id)
        id = id + 1
    end

    -- 超级要塞（除核心外）可能不与碎片连号：只按同帧、同玩家、离碎片 <60 纳入本批。
    local frameWindow = g_PureDrawConfig.GigaFortressFrameWindow
    for i = 1, getn(g_PureDrawFortressBirthList), 1 do
        local fid = g_PureDrawFortressBirthList[i]
        local rec = g_PureDrawFortressBirths[fid]
        if rec ~= nil and not capturedSet[fid] and rec.Owner ~= nil
            and rec.Frame >= batch.Frame - frameWindow
            and rec.Frame <= batch.Frame + frameWindow
            and (ownerPlayerName == nil or ownerPlayerName == rec.Owner)
            and g_PlayerNameToIndex[rec.Owner] ~= nil then
            local object = GetObjectById(fid)
            if object ~= nil and ObjectIsAlive(object)
                and ObjectGetId(object) == fid
                and ObjectGetInstanceId(fid) == rec.InstanceId
                and not g_PureDrawKnownPlayerUnitIds[fid]
                and not g_PureDrawScriptCreatedUnitIds[fid]
                and not g_PureDrawProducedUnitIds[fid]
                and ObjectGetProducerObject(fid) == nil then
                local x, y, z = ObjectGetPosition(object)
                if x ~= nil and y ~= nil and not (x == 0 and y == 0) then
                    local dx = x - batch.X
                    local dy = y - batch.Y
                    if dx * dx + dy * dy < radiusSquared then
                        ownerPlayerName = rec.Owner
                        capturedSet[fid] = true
                        tinsert(capturedIds, fid)
                        spawnX, spawnY, spawnZ = x, y, z
                    end
                end
            end
        end
    end

    if getn(capturedIds) == 0 then
        if batch.ScanRetries < 2 then
            batch.ScanRetries = batch.ScanRetries + 1
            SchedulerModule.delay_call(PureDrawScanCollapseBatch, 1, { collapseId })
        else
            g_PureDrawCollapseBatches[collapseId] = nil
        end
        return
    end

    g_PureDrawCollapseBatches[collapseId] = nil
    for i = 1, getn(capturedIds), 1 do
        local id = capturedIds[i]
        local object = GetObjectById(id)
        if object ~= nil and ObjectIsAlive(object) then
            ExecuteAction("NAMED_DELETE", object)
        end
        SchedulerModule.delay_call(PureDrawDeleteCollapsedBatchAgain, 1, { id })
    end
    SchedulerModule.delay_call(PureDrawSpawnCustomUnit, 1,
        { ownerPlayerName, spawnX, spawnY, spawnZ })
end

for i = 1, getn(g_PureDrawCollapseTemplateTypes), 1 do
    RegisterUnitCreateCallback(g_PureDrawCollapseTemplateTypes[i],
        PureDrawOnCrateCollapseBorn)
end

function PureDrawOnGigaFortressUnitBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if g_DrawMode == nil or g_DrawMode == 0
        or g_PlayerNameToIndex[ownerPlayerName] == nil then
        return
    end
    if g_PureDrawFortressBirths[createdObjId] == nil then
        tinsert(g_PureDrawFortressBirthList, createdObjId)
    end
    g_PureDrawFortressBirths[createdObjId] = {
        Frame = GetFrame(),
        Owner = ownerPlayerName,
        InstanceId = createdObjInstanceId,
    }
end

if g_GigaFortressUnitNames ~= nil then
    for i = 1, getn(g_GigaFortressUnitNames), 1 do
        local unitType = g_GigaFortressUnitNames[i]
        if unitType ~= "JapanGigaFortressShipEgg" then
            RegisterUnitCreateCallback(unitType, PureDrawOnGigaFortressUnitBorn)
        end
    end
end

function PureDrawJoinAIAttackTeam(unitId)
    if not ObjectIsAlive(unitId) then
        return
    end
    local unit = GetObjectById(unitId)
    local actualOwnerPlayerName = ObjectPlayerScriptName(unit)
    if actualOwnerPlayerName ~= "PlyrCivilian"
        and actualOwnerPlayerName ~= "PlyrCreeps" then
        return
    end
    
    -- 确定阵营索引 (7=PlyrCivilian, 8=PlyrCreeps)
    local sideIndex = 7
    if actualOwnerPlayerName == "PlyrCreeps" then
        sideIndex = 8
    end
    
    local currentTeam = ObjectTeamName(unit)
    local attackTeam = actualOwnerPlayerName .. "/ATTACK"
    if currentTeam ~= attackTeam and currentTeam ~= "ATTACK" then
        ExecuteAction("UNIT_SET_TEAM", unit, attackTeam)
        
        -- 加入队列后，根据LEVELUP变量设置正确的星级
        -- 这样与原版逻辑保持一致：星级由玩家T4升级状态决定
        if LEVELUP and LEVELUP[sideIndex] then
            local levelCount = LEVELUP[sideIndex]
            for i = 1, levelCount, 1 do
                ExecuteAction("UNIT_GAIN_LEVEL", unit, 1)
            end
        end
    end
end

-- UNITLIST 内的常规单位优先走事件驱动；箱子专属等未知模板则由每次空投后的
-- 短时扫描补漏。两个路径共用已入队 ID，事件成功后扫描不会重复处理。
g_PureDrawSeenAIUnitIds = {}
g_PureDrawJoinedAIUnitIds = {}
g_PureDrawAIUnitScanFilter = nil
g_PureDrawAirdropAIScanUntilFrame = 0
g_PureDrawAirdropAIScanActive = nil

function PureDrawTryJoinAirdropAIUnit(unitId)
    if g_PureDrawJoinedAIUnitIds[unitId] or not ObjectIsAlive(unitId) then
        return
    end
    local unit = GetObjectById(unitId)
    local ownerPlayerName = ObjectPlayerScriptName(unit)
    if ownerPlayerName ~= "PlyrCivilian" and ownerPlayerName ~= "PlyrCreeps" then
        return
    end
    if not PureDrawIsNearAirdropPoint(unitId) then
        return
    end
    g_PureDrawJoinedAIUnitIds[unitId] = true
    PureDrawJoinAIAttackTeam(unitId)
end

function PureDrawOnAIUnitBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if g_DrawMode ~= 2 and g_DrawMode ~= 3 then
        return
    end
    if ownerPlayerName ~= "PlyrCivilian" and ownerPlayerName ~= "PlyrCreeps" then
        return
    end
    -- 部分模板的创建事件早于最终坐标初始化，延迟两帧再判断空投点位置。
    SchedulerModule.delay_call(PureDrawTryJoinAirdropAIUnit, 2, { createdObjId })
end

function PureDrawInitializeAIUnitScanFilter()
    if g_PureDrawAIUnitScanFilter == nil then
        g_PureDrawAIUnitScanFilter = CreateObjectFilter({
            Relationship = "SAME_PLAYER",
            Include = "SELECTABLE",
            Exclude = "STRUCTURE",
            ExcludeThing = {
                "LuckyUnitCrateSeed",
                "UnitCrateNew",
                "UnitCrate",
            },
        })
    end
end

function PureDrawScanNewAIUnitsNearAirdrops(markOnly)
    PureDrawInitializeAIUnitScanFilter()
    for sideIndex = 7, 8, 1 do
        local units, count = g_SideFindObjects(sideIndex, nil,
            g_PureDrawAIUnitScanFilter)
        for i = 1, count, 1 do
            local unit = units[i]
            local unitId = ObjectGetId(unit)
            if not g_PureDrawSeenAIUnitIds[unitId] then
                g_PureDrawSeenAIUnitIds[unitId] = true
                if not markOnly and not g_PureDrawJoinedAIUnitIds[unitId] then
                    PureDrawTryJoinAirdropAIUnit(unitId)
                end
            end
        end
    end
end

function PureDrawContinueAirdropAIUnitScan()
    if (g_DrawMode ~= 2 and g_DrawMode ~= 3)
        or GetFrame() > g_PureDrawAirdropAIScanUntilFrame then
        g_PureDrawAirdropAIScanActive = nil
        return
    end
    PureDrawScanNewAIUnitsNearAirdrops(nil)
    SchedulerModule.delay_call(PureDrawContinueAirdropAIUnitScan,
        g_PureDrawConfig.AirdropUnitScanInterval, {})
end

function PureDrawStartAirdropAIUnitScan()
    g_PureDrawAirdropAIScanUntilFrame = GetFrame()
        + g_PureDrawConfig.AirdropUnitScanFrames
    if g_PureDrawAirdropAIScanActive then
        return
    end
    g_PureDrawAirdropAIScanActive = true
    -- 先记录空投前已经存在的 AI 单位。之后只有扫描窗口内新出现且出生在
    -- 空投点附近的对象才会入队，避免把后来路过中央区域的旧单位误收。
    PureDrawScanNewAIUnitsNearAirdrops(true)
    SchedulerModule.delay_call(PureDrawContinueAirdropAIUnitScan,
        g_PureDrawConfig.AirdropUnitScanInterval, {})
end

-- 事件驱动只注册完整 UNITLIST，不再维护不完整且重复的 AI 箱子单位表。
g_PureDrawRegisteredAIUnitHashes = {}
for unitIndex = 1, unitcountmax, 1 do
    local unitType = UNITLIST[unitIndex]
    local unitHash = FastHash(unitType)
    if not g_PureDrawRegisteredAIUnitHashes[unitHash] then
        RegisterUnitCreateCallback(unitType, PureDrawOnAIUnitBorn)
        g_PureDrawRegisteredAIUnitHashes[unitHash] = true
    end
end
