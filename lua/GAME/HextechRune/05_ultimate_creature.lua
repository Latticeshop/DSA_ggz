-- 讲解见 analysis/地图注释说明文档.md 附录 A.12

-- 海克斯符文“究极生物”：献祭玩家池里的 T1/T2 单位（T3 及以上保留不动），
-- 并在每回合出兵时强化该玩家 1 只随机 T3/T4 单位。

HextechRune = HextechRune or {}

HextechRune.UltimateCreatureStates = HextechRune.UltimateCreatureStates or {}
HextechRune.UltimateCreatureEmperorsRageModifier =
    "AttributeModifer_JapanEmperorsResolve_L1"
HextechRune.UltimateCreatureScale = 1.3
-- 赋值模式：只回收 T1/T2 单位来强化，T3 及以上原样留在单位池里。
-- 目标是带弹药的飞机时，T1 每个再给 +1% 弹药（判定见 06_ascension.lua 的 AmmoAircraftUnitTypes）。
HextechRune.UltimateCreatureT1HealthPercent = 7
HextechRune.UltimateCreatureT1DamagePercent = 3
HextechRune.UltimateCreatureT1AmmoPercent = 1
HextechRune.UltimateCreatureT2RateOfFirePercent = 14
HextechRune.UltimateCreatureT2RangePercent = 6
HextechRune.UltimateCreatureRegisteredUnits =
    HextechRune.UltimateCreatureRegisteredUnits or {}

HextechRune.UltimateCreatureTargetTypes = {
    -- 盟军
    "AlliedCryoLegionnaire",                -- 冰冻军团
    "AlliedCommandoTech1",                  -- 谭雅
    "AlliedAntiStructureVehicle",           -- 雅典娜炮
    "AlliedAntiVehicleVehicleTech3",        -- 幻影坦克
    "AlliedInterceptorAircraft",            -- 阿瑞斯截击机
    "AlliedAntiNavyShipTech3",              -- 波塞冬巡洋舰
    "AlliedFutureTank",                     -- 未来坦克 X-1
    "AlliedBattleFortress",                 -- 特洛伊要塞
    "AlliedGunshipAircraft",                -- 先锋炮艇机
    "AlliedAntiStructureShip",              -- 航母
    "AlliedThetisBattleShip",               -- 忒提斯战列舰
    -- 苏联
    "SovietCommandoTech1",                  -- 娜塔莎
    "SovietAntiStructureVehicle",           -- V4 导弹发射车
    "SovietAntiVehicleVehicleTech3",        -- 天启坦克
    "VUMissileAntiVehicleVehicleTech1",     -- “菊花”导弹车
    "SovietHeavyMortarVehicle",             -- 郁金香自行迫击炮
    "SovietInterceptorAircraft",            -- 苏霍伊截击机
    "SovietTransportAircraft",              -- 纤夫运输直升机
    "SovietAntiNavyShipTech3",              -- 光荣级导弹巡洋舰
    "SovietAntiVehicleVehicleTech4",        -- 联盟重型坦克（新联盟，玩家可生产）
    "Overlordtank",                         -- 联盟重型坦克（旧联盟，箱子单位；与上面同名不同 ID）
    "SovietBomberAircraft",                 -- 基洛夫飞艇
    "SovietTransportAircraft_HeavyCannon",  -- 武装纤夫
    "SovietAntiStructureShip",              -- 无畏级武库舰
    -- 帝国
    "JapanAntiVehicleInfantryTech3",            -- 火箭天使
    "JapanCommandoTech1",                       -- 欧米伽百合子
    "JapanMissileMechaAdvanced",                -- 心神机甲
    "JapanAntiVehicleVehicleTech3",             -- 鬼王
    "JapanAntiStructureVehicle",                -- 波能坦克
    "JapanAntiNavyShipTech3",                   -- 太刀重巡洋舰
    "CelestialSeized_JapanAntiNavyShipTech3",   -- 一式磁轨炮重巡
    "JapanMechaX",                              -- 鬼王X
    "JapanAntiStructureShip",                   -- 将军战列舰
    -- 神州
    "CelestialAntiInfantryInfantryAdvanced",    -- 迅雷天罡
    "CelestialAntiVehicleVehicleTech3",         -- 祝融攻坚战车
    "CelestialHeavyAntiAirVehicleTech3",        -- 祝融雷铳战车
    "CelestialAntiStructureVehicle",            -- 白虎量子重炮运载车
    "CelestialInterceptorAircraft",             -- 重明截击机
    "CelestialAdvanceAircraftTech4",            -- 摇光巡天炮
    "CelestialAntiNavyShipTech3",               -- 玄冥级战列巡洋舰
    "CelestialAntiVehicleVehicleTech4",         -- 破军金甲
    "CelestialAntiStructureShip",               -- 玄武级攻击潜艇
}

-- 禁海模式（g_DisableSeaArmy == 1）不用单独过滤：舰船由 BanModeIsNameBanned 按 navy 类型拦。

-- 卡面单位名兜底：地编 ID 与引擎名称键不一致的单位，ObjectsTranslate 会原样返回 ID
-- （旧联盟 Overlordtank 就是这种），这里登记回收表已经在用的名称键。
HextechRune.UnitDisplayNameKeys = {
    Overlordtank = "unit.SovietOverlordtank",
}

function HextechRune:PickUltimateCreatureDisplayName(unitType)
    local nameKey = self.UnitDisplayNameKeys[unitType]
    if nameKey ~= nil then
        return Localization.recycle(nameKey)
    end
    return Localization.ObjectsTranslate(unitType)
end

-- 玩家持有出口内销时太刀一律以一式形态入池，圈中原形态就永远进化不出来。
function HextechRune:PickUltimateCreatureTarget(excluded)
    if g_UnitNameToUnitIndex == nil then
        return nil
    end
    local types = self.UltimateCreatureTargetTypes
    local candidates = {}
    for i = 1, getn(types), 1 do
        local unitType = types[i]
        local unitIndex = g_UnitNameToUnitIndex[unitType]
        if unitIndex ~= nil
            and BanModeIsNameBanned(unitType) == 0
            and (excluded == nil or excluded[unitType] == nil) then
            tinsert(candidates, {
                Type = unitType,
                UnitIndex = unitIndex,
                Name = self:PickUltimateCreatureDisplayName(unitType),
            })
        end
    end
    if getn(candidates) == 0 then
        return nil
    end
    return candidates[self:RandomIndex(getn(candidates))]
end

HextechRune.NonProductionUnitTier = {
    -- T1：增援步兵、功能与空投形态
    JapanKamikazeInfantry = 1,             -- 狂热帝国武士
    AlliedHumveeVehicle = 1,               -- 机枪悍马
    AlliedHumveeVehicle_Ranger = 1,
    AlliedGrizzlyMainBattleTank = 1,       -- 灰熊坦克
    AlliedRangerInfantry = 1,              -- 游骑兵（原生箱子结果，玩家不可生产）
    AlliedRangerInfantry_AirAssault = 1,
    VUAntiInfantryVehicleTech1 = 1,        -- “蝾螈”步兵战车
    SovietAntiAirVehicle = 1,              -- 石勒喀河自行高射炮
    SovietAntiAirVehicle_Transport = 1,
    CelestialSaluteGun = 1,                -- 神州礼炮
    CelestialForkLiftVehicle = 1,          -- 神州军用叉车
    CelestialMBT99A = 1,                   -- 貔貅破阵战车—甲型
    CelestialMBT99B = 1,                   -- 貔貅破阵战车—乙型
    CelestialEngineerRepairDrone = 1,      -- 维修天灯（灯火辉煌召唤 Lv2）
    CelestialEngineerRepairDroneLv2 = 1,
    CelestialEngineerRepairDroneLv3 = 1,
    WinterArmyKoelAttackUAV = 1,           -- 蜂鸟侦查无人机
    WinterArmyScoutVehicle = 1,            -- 勘察飞轮
    SovietWeatherBalloon = 1,              -- 民用气象飞艇
    CelestialShipNearDefenseMissileTurret = 1, -- 磁弩高射炮近防形态
    CelestialFireworkTrigger = 1,          -- 天眼哨机烟花形态
    CelestialWaveriderIFV_Water = 1,       -- 凌波护卫战车（水陆形态）
    CelestialWaveriderIFV_Mortar = 1,      -- 凌波火力支援战车
    CelestialWaveriderIFV_DragonBreathe = 1, -- 凌波龙息炮重型战车
    CelestialAntiInfantryVehicle_B_Heavy = 1,
    CelestialAntiInfantryVehicle_Dropped = 1,
    CelestialAntiInfantryVehicle_HeavyTransport = 1,
    CelestialAirDrop_Land = 1,             -- 凌波空投形态
    JapanLightTransportVehicle = 1,        -- 迅雷运输艇
    JapanLightTransportVehicle_AntiTank = 1,
    JapanLightTransportVehicle_Kamikaze = 1,
    SovietSurveyor = 1,                    -- 史普尼克勘查车
    SovietSurveyor_Naval = 1,
    -- T2：不可生产的二线战斗单位
    AlliedInfiltrationInfantry = 2,        -- 间谍
    AlliedPacifierFAV = 2,                 -- 平定者
    AlliedArtilleryVehicle = 2,
    RheinEntenteNimravusMBT = 2,           -- 莱茵豹主战坦克
    RheinEntentePalaeoloxodonTD = 2,       -- 菱齿象坦克歼击车
    VUBmptVehicle = 2,                     -- BMPT 坦克支援车
    SovietHeavyAntiAirVehicleTech2 = 2,    -- ZSU-85 自行防空炮
    VUAntiAirVehicleTech1 = 2,             -- “偏流”两栖高射炮
    VUAntiVehicleVehicleTech1 = 2,         -- “章鱼”突击炮
    WinterArmyReaperHeavyMecha = 2,        -- 收割机甲
    SovietAntiVehicleVehicleTech2 = 2,     -- 磁爆坦克
    SovietAntiVehicleVehicleTech1 = 2,     -- 铁锤坦克
    CelestialWheeledAssaultVehicle = 2,    -- 玄铁歼击车
    SovietHeavyGrinder = 2,                -- 粉碎者
    SovietGrinderVehicleCorona = 2,
    AlliedAvengerAttackAircraft = 2,       -- 复仇者攻击机
    AlliedNightinaleHelicopter = 2,        -- 夜莺直升机
    AlliedLandingCraftAirCushion = 2,      -- 气垫登陆舰
    AlliedLandingCraftAirCushion_Ranger = 2,
    CelestialWaveriderIFV_ATGM = 2,        -- 青锋两栖导弹战车
    -- T3：不可生产的重火力与运输单位
    VUMissileAntiVehicleVehicleTech1 = 3,  -- “菊花”导弹车
    SovietHeavyMortarVehicle = 3,          -- 郁金香自行迫击炮
    SovietHeavyTransportAircraft = 3,      -- 鲁斯兰大型运输机
    JapanSakuraAttackRocket = 3,           -- 鬼樱特攻机
    CelestialSeized_JapanAntiNavyShipTech3 = 3, -- 一式磁轨炮重巡
    -- T4：超级要塞与要塞变体
    AlliedThetisBattleShip = 4,            -- 忒提斯战列舰
    Overlordtank = 4,                      -- 联盟重型坦克
    Overlordtank_SpitfireEngineer = 4,
    JapanGigaFortress_Land = 4,            -- 超级要塞（大头轰炸形态）
    JapanFortressShip = 4,                 -- 超级要塞（空中形态）
    -- T5：按 T4 结算的超阶单位
    CelestialMCV = 5,                      -- 青龙战斗核心舰
    CelestialMCV_Air = 5,
    CelestialMCV_Ground = 5,
    CelestialMCV_Naval = 5,
    CelestialMCV_Enhanced = 5,
    CelestialMCV_Enhanced_Air = 5,
    CelestialMCV_Enhanced_Ground = 5,
    CelestialMCV_Enhanced_Naval = 5,
    CelestialDF41 = 5,                     -- 东风洲际导弹发射车
    AlliedGaintAirCraftCarrier_B = 5,      -- 奥林匹斯级航空母舰
    JapanYumiAircraftCarrier = 5,          -- 千鸟特攻母舰
    JapanMechaKing = 5,                    -- 将军刽子手（T5 隐藏单位）
}

-- 生产别名形态默认继承来源单位的阶级，重炮纤夫按策划表比来源高一级，
-- 又不进抽卡池（进池就会被空投抽中），所以在这里覆盖，优先级高于抽卡池。
HextechRune.ProductionFormTierOverride = {
    SovietTransportAircraft_HeavyCannon = 4, -- 重炮纤夫（纤夫的武装形态，不可生产）
}

-- 查回收价：先查阵营回收表，再查箱子模板表。
function HextechRune:GetUltimateCreatureRecycleMoney(unitType)
    if g_RecycleBtnsMapByFaction ~= nil then
        for faction = 1, 4, 1 do
            local factionMap = g_RecycleBtnsMapByFaction[faction]
            if factionMap ~= nil then
                for category = 1, 4, 1 do
                    local unitInfos = factionMap[category]
                    if unitInfos ~= nil then
                        for i = 1, getn(unitInfos), 1 do
                            local info = unitInfos[i]
                            if info.Type == unitType or info.CountType == unitType then
                                return tonumber(info.Money) or 0
                            end
                        end
                    end
                end
            end
        end
    end
    if g_CrateUnits ~= nil then
        for category = 1, 4, 1 do
            local unitInfos = g_CrateUnits[category]
            if unitInfos ~= nil then
                for i = 1, getn(unitInfos), 1 do
                    if unitInfos[i].Type == unitType then
                        return tonumber(unitInfos[i].Money) or 0
                    end
                end
            end
        end
    end
    return 0
end

-- 究极生物与以战养战共用这一个判定入口，优先级见 NonProductionUnitTier 上方的说明。
function HextechRune:GetUltimateCreatureUnitTier(unitType)
    local override = self.ProductionFormTierOverride[unitType]
    if override ~= nil then
        if override > 4 then
            return 4
        end
        return override
    end

    if g_PureDrawUnitInfoByHash ~= nil then
        local info = g_PureDrawUnitInfoByHash[FastHash(unitType)]
        if info ~= nil and info.Tier ~= nil then
            return info.Tier
        end
    end

    local tier = self.NonProductionUnitTier[unitType]
    if tier ~= nil then
        if tier > 4 then
            return 4
        end
        return tier
    end

    if string ~= nil and string.find ~= nil then
        if string.find(unitType, "Tech4", 1, true) ~= nil then
            return 4
        elseif string.find(unitType, "Tech3", 1, true) ~= nil then
            return 3
        elseif string.find(unitType, "Tech2", 1, true) ~= nil then
            return 2
        elseif string.find(unitType, "Tech1", 1, true) ~= nil then
            return 1
        end
    end

    local money = self:GetUltimateCreatureRecycleMoney(unitType)
    if money > 3000 then
        return 4
    elseif money > 1800 then
        return 3
    elseif money > 1000 then
        return 2
    end
    return 1
end

-- 只清掉 T1/T2 两种：T3 及以上（含按 T4 结算的超阶单位、超级要塞核心的独立计数槽）
-- 一律保留不动。返回 { T1 数量, T2 数量 }，并按实际扣掉的数量修正 ANYUNITCOUNT。
function HextechRune:SacrificeUnitPoolForUltimateCreature(playerIndex)
    local tierCounts = { 0, 0 }
    local removedTotal = 0
    for unitIndex = 1, unitcountmax, 1 do
        local count = tonumber(UNITCOUNT[playerIndex][unitIndex]) or 0
        if count > 0 then
            local tier = self:GetUltimateCreatureUnitTier(UNITLIST[unitIndex])
            if tier <= 2 then
                tierCounts[tier] = tierCounts[tier] + count
                removedTotal = removedTotal + count
                UNITCOUNT[playerIndex][unitIndex] = 0
                if CRATEUNITCOUNT ~= nil and CRATEUNITCOUNT[playerIndex] ~= nil then
                    CRATEUNITCOUNT[playerIndex][unitIndex] = 0
                end
            end
        end
    end

    if removedTotal > 0 then
        local armyTotal = (tonumber(ANYUNITCOUNT[playerIndex]) or 0) - removedTotal
        if armyTotal < 0 then
            armyTotal = 0
        end
        ANYUNITCOUNT[playerIndex] = armyTotal
    end
    return tierCounts
end

-- 数值展示不走全图播报了：玩家打开海克斯面板看这张符文时，由 01_rune_pool.lua 的
-- 血量/伤害来自献祭的 T1 数量，攻速/射程来自 T2 数量；没有献祭到任何单位就不挂后缀。
function HextechRune:GetUltimateCreatureBonusText(playerIndex)
    if playerIndex == nil then
        return nil
    end
    local state = self.UltimateCreatureStates[playerIndex]
    if state == nil or state.TierCounts == nil then
        return nil
    end
    local tierCounts = state.TierCounts
    if tierCounts[1] + tierCounts[2] <= 0 then
        return nil
    end
    local health = tierCounts[1] * self.UltimateCreatureT1HealthPercent
    local damage = tierCounts[1] * self.UltimateCreatureT1DamagePercent
    -- 攻速按实际生效值展示：种子被回收后每少 1 个扣 1 份（见本文件末尾 SeedAttackSpeedPenalty 段）。
    local rateOfFireCount = tierCounts[2]
        - self:GetSeedAttackSpeedPenalty(playerIndex, "ultimate_creature")
    if rateOfFireCount < 0 then
        rateOfFireCount = 0
    end
    local rateOfFire = rateOfFireCount * self.UltimateCreatureT2RateOfFirePercent
    local range = tierCounts[2] * self.UltimateCreatureT2RangePercent
    if state.HasAmmo then
        return Localization.get("hextech.rune.bonus_values_ammo",
            health, damage, rateOfFire, range,
            tierCounts[1] * self.UltimateCreatureT1AmmoPercent)
    end
    return Localization.get("hextech.rune.bonus_values",
        health, damage, rateOfFire, range)
end

function HextechRune:CreateUltimateCreature(playerIndex, rune)
    local hasAmmo = self:IsAmmoAircraftUnitType(rune.TargetUnitType)
    local tierCounts = self:SacrificeUnitPoolForUltimateCreature(playerIndex)
    self.UltimateCreatureStates[playerIndex] = {
        TierCounts = tierCounts,
        UnitIndex = rune.TargetUnitIndex,
        UnitType = rune.TargetUnitType,
        HasAmmo = hasAmmo,
    }

    -- 目标单位在选卡那一刻随机定好（见 CreateRuneCandidateForPlayer 的 minTier 分支）。
    -- T3 及以上的池子不再清空，所以这里按「加一只」补进池子，而不是清空后重设。
    local current = tonumber(UNITCOUNT[playerIndex][rune.TargetUnitIndex]) or 0
    UNITCOUNT[playerIndex][rune.TargetUnitIndex] = current + 1
    ANYUNITCOUNT[playerIndex] = (tonumber(ANYUNITCOUNT[playerIndex]) or 0) + 1
    if CheckPlayerYaoguangPoolCap ~= nil then
        CheckPlayerYaoguangPoolCap(playerIndex)
    end
    if TrimPlayerUnitPoolToCap ~= nil then
        TrimPlayerUnitPoolToCap(playerIndex, nil, 0)
    end
    -- 攻速扣减记账从这一张符文开始重新算，基准数对齐到刚补进来的那只种子单位。
    self:ResetSeedAttackSpeedPenalty(playerIndex, "ultimate_creature")
    self:EnsureSeedAttackSpeedPenaltyScheduler()
end

-- 八个预设守护神的判定统一在 BasicVar（g_IsPresetGuardianUnitId）。
function HextechRune:IsPresetMapUnitId(objectId)
    if g_IsPresetGuardianUnitId == nil then
        return false
    end
    return g_IsPresetGuardianUnitId(objectId)
end

function HextechRune:IsPresetMapUnit(unit)
    if unit == nil then
        return false
    end
    return self:IsPresetMapUnitId(ObjectGetId(unit))
end

function HextechRune:IsUltimateCreatureRegistered(unit)
    if not ObjectIsAlive(unit) then
        return false
    end
    local objectId = ObjectGetId(unit)
    local entry = self.UltimateCreatureRegisteredUnits[objectId]
    if entry == nil or entry.Unit == nil or not ObjectIsAlive(entry.Unit) then
        return false
    end
    local registeredObjectId = entry.ObjectId or ObjectGetId(entry.Unit)
    return registeredObjectId == objectId
end

function HextechRune:CleanupUltimateCreatureRegistrations()
    for objectId, entry in self.UltimateCreatureRegisteredUnits do
        if entry.Unit == nil or not ObjectIsAlive(entry.Unit)
            or (entry.ObjectId or ObjectGetId(entry.Unit)) ~= objectId then
            self.UltimateCreatureRegisteredUnits[objectId] = nil
        end
    end
end

-- NAMED_SHOW_INFOBOX 与天界守护者使用同一套命名对象信息框机制。
-- 目标单位不是地编预命名单位，因此先按对象ID建立唯一单位引用，再显示本地化文案。
function HextechRune:ShowUltimateCreatureInfoBox(unit)
    local objectId = ObjectGetId(unit)
    local unitReference = "HextechUltimateCreature_" .. tostring(objectId)
    ExecuteAction("SET_UNIT_REFERENCE", unitReference, unit)
    TextDoActionLocalizedOnce("NAMED_SHOW_INFOBOX", unitReference,
        "SCRIPT:UltimateCreature", 0, "")
    return unitReference
end

function HextechRune:ApplyUltimateCreatureToUnit(unit, state, playerIndex)
    if not ObjectIsAlive(unit) then
        return false
    end
    if self:IsPresetMapUnit(unit) then
        return false
    end
    if self:IsUltimateCreatureRegistered(unit) then
        return false
    end

    -- 每只究极生物使用独立的动态Modifier实例，避免同一实例在不同对象间
    -- 表现为全场唯一或后加载者覆盖前一只。
    local tierCounts = state.TierCounts
    -- T1 数量 → 血量/伤害，T2 数量 → 攻速/射程。射程必须与索敌视野同倍率，
    -- 否则单位会在射程边缘停下却看不见目标。
    local rangeBonus = 1 + tierCounts[2] * self.UltimateCreatureT2RangePercent / 100
    -- 种子单位被回收扣掉的份数只作用在攻速上（见本文件末尾的 SeedAttackSpeedPenalty 段）：
    local rateOfFireCount = tierCounts[2]
        - self:GetSeedAttackSpeedPenalty(playerIndex, "ultimate_creature")
    if rateOfFireCount < 0 then
        rateOfFireCount = 0
    end
    local modifier = exAttributeModifierCreate({
        HEALTH_MULT = 1 + tierCounts[1] * self.UltimateCreatureT1HealthPercent / 100,
        DAMAGE_MULT = 1 + tierCounts[1] * self.UltimateCreatureT1DamagePercent / 100,
        RATE_OF_FIRE = 1 + rateOfFireCount * self.UltimateCreatureT2RateOfFirePercent / 100,
        RANGE = rangeBonus,
        VISION = rangeBonus,
    }, 1)
    ObjectLoadAttributeModifier(unit, modifier,
        self.PersistentBuffDuration)
    -- 目标是带弹药的飞机时，T1 献祭数量按 1% 放大当前弹量（走武器槽，不走 Modifier）。
    if state.HasAmmo then
        self:ApplyAmmoBonusToUnit(unit,
            1 + tierCounts[1] * self.UltimateCreatureT1AmmoPercent / 100)
    end
    -- 只加载天皇之怒一级的实际数值，不释放其范围武器和地面特效。
    ObjectLoadAttributeModifier(unit,
        self.UltimateCreatureEmperorsRageModifier,
        self.PersistentBuffDuration)
    -- 复用塔防守护者的固定缩放接口，只放大模型表现。
    exObjectSetFixedScale(ObjectGetId(unit), self.UltimateCreatureScale)
    -- 与数值BUFF同步，为每只实际进化成功的究极生物建立自己的常驻信息框。
    local infoBoxReference = self:ShowUltimateCreatureInfoBox(unit)
    self.UltimateCreatureRegisteredUnits[ObjectGetId(unit)] = {
        Unit = unit,
        ObjectId = ObjectGetId(unit),
        PlayerIndex = playerIndex,
        Modifier = modifier,
        InfoBoxReference = infoBoxReference,
    }
    RegisterNoStructureBuffUnit(unit, self:GetPlayerSideIndex(playerIndex))
    return true
end

-- ===== MCV 阵营归属（04_buff.lua: GrantForeignMCV 用；04 是本树最紧的 payload）=====
-- 四个阵营 → MCV 模板名前缀 / 建造场模板名，与 g_PlayerSide 的 1..4 同口径。
-- 判定「这个玩家有没有某族」要同时看**基地车**（抽卡抽到的还没展开）和**建造场**（已展开的）。
HextechRune.McvFactionPrefixes = { "Allied", "Soviet", "Japan", "Celestial" }
-- 建造场模板名 = 前缀 + "ConstructionYard" + 后缀。引擎里同一个建造场有好几个命名变体
-- （展开后的强化态、倒塌态、海军态都各有自己的模板），全按后缀组合登记，别只认基础名。
HextechRune.McvYardSuffixes = {
    "", "_Enhanced", "_Collapse", "_Enhanced_Collapse",
    "_Naval", "_Enhanced_Naval", "_Collapse_Naval", "_Enhanced_Collapse_Naval",
}
HextechRune.McvFactionHashes = nil
HextechRune.McvScanFilter = nil

-- FastHash(模板名) → 阵营号：g_TargetGroupNames.MCV 的 20 个形态按前缀折阵营，
-- 建造场按「前缀 + 后缀」逐个生成。两张表一起懒建。
-- 扫描器只用引擎的大类（建筑 + 载具/舰船），命中哪个阵营全靠 hash 表认，不依赖名字列表的长度。
function HextechRune:EnsureMcvScanTables()
    if self.McvFactionHashes ~= nil then
        return
    end
    local hashes = {}
    local all = g_TargetGroupNames.MCV
    local yardSuffixes = self.McvYardSuffixes
    for faction = 1, 4, 1 do
        local prefix = self.McvFactionPrefixes[faction]
        local prefixLength = strlen(prefix)
        for s = 1, getn(yardSuffixes), 1 do
            hashes[FastHash(prefix .. "ConstructionYard" .. yardSuffixes[s])] = faction
        end
        for i = 1, getn(all), 1 do
            if strsub(all[i], 1, prefixLength) == prefix then
                hashes[FastHash(all[i])] = faction
            end
        end
    end
    self.McvFactionHashes = hashes
    self.McvScanFilter = CreateObjectFilter({
        Rule = "ANY", Relationship = "SAME_PLAYER",
        Include = "STRUCTURE VEHICLE HUGE_VEHICLE SHIP",
    })
end

-- 这个玩家名下现有的基地车 / 建造场分属哪些阵营（集合形式：Faction = true）。
function HextechRune:GetPlayerMcvFactions(playerIndex)
    local found = {}
    local anchor = nil
    if g_GetSeatAnchor ~= nil then
        anchor = g_GetSeatAnchor(playerIndex)
    end
    if anchor == nil then
        anchor = P[playerIndex]
    end
    if anchor == nil or not ObjectIsAlive(anchor) then
        return found
    end
    self:EnsureMcvScanTables()
    local list, count = ObjectFindObjects(anchor, nil, self.McvScanFilter)
    if type(count) ~= "number" then
        count = getn(list) or 0
    end
    for i = 1, count, 1 do
        if list[i] ~= nil and ObjectIsAlive(list[i]) then
            local faction = self.McvFactionHashes[ObjectGetInstanceId(list[i])]
            if faction ~= nil then
                found[faction] = true
            end
        end
    end
    return found
end

-- 名额：每名玩家每回合只进化一只究极生物。原先只用函数内的 appliedPlayers，
-- 一回合的两趟出兵扫描各持一份，第二趟会再给一只，所以改走跨扫描的回合名额表。
function HextechRune:ApplyUltimateCreatures(assignments)
    self:CleanupUltimateCreatureRegistrations()
    self:EnsureSeedAttackSpeedPenaltyScheduler()

    for i = 1, getn(assignments), 1 do
        local assignment = assignments[i]
        local playerIndex = assignment.PlayerIndex
        local state = self.UltimateCreatureStates[playerIndex]
        if state ~= nil
            and assignment.UnitIndex == state.UnitIndex
            and not self:IsRoundSlotTaken(playerIndex, "ultimate_creature")
            and self:IsCurrentAssignment(assignment.Unit, assignment) then
            if self:ApplyUltimateCreatureToUnit(assignment.Unit, state,
                playerIndex) then
                assignment.UltimateCreatureGranted = true
                self:MarkRoundSlot(playerIndex, "ultimate_creature",
                    assignment.Unit)
            end
        end
    end
end

-- ===== 战斗要塞（银）：卡池里每 4 辆守护者坦克合成 1 座特洛伊突击要塞 =====
HextechRune.BattleFortressRune = {
    SourceType = "AlliedAntiVehicleVehicleTech1",
    ResultType = "AlliedBattleFortress",
    PerGroup = 4,
}

function HextechRune:HasBattleFortressRune(playerIndex)
    self:EnsurePlayerRuneState(playerIndex)
    local owned = self.PlayerOwnedRunes[playerIndex]
    for i = 1, getn(owned), 1 do
        if owned[i].Effect == "battle_fortress_merge" then
            return true
        end
    end
    return false
end

-- 卡池里这种单位现在有几辆。优先用回收侧的官方取数（超级要塞这类走独立计数槽），
-- 取不到再退回 UNITCOUNT 直读。
function HextechRune:CountBattleFortressSource(playerIndex, unitType, unitIndex)
    local unitInfo = self:FindAscensionUnitInfo(playerIndex, unitType)
    if unitInfo ~= nil and GetRecycleUnitCount ~= nil then
        return tonumber(GetRecycleUnitCount(playerIndex, unitInfo)) or 0, unitInfo
    end
    if UNITCOUNT == nil or UNITCOUNT[playerIndex] == nil or unitIndex == nil then
        return 0, nil
    end
    return tonumber(UNITCOUNT[playerIndex][unitIndex]) or 0, nil
end

-- 从卡池扣掉 amount 辆，返回真正扣掉的辆数（口径与吸星大法一致：能走
-- RemoveRecycleUnitCount 就走它，箱子标记跟着一起扣）。
function HextechRune:RemoveBattleFortressSource(playerIndex, unitType, unitIndex, amount)
    local _, unitInfo = self:CountBattleFortressSource(playerIndex, unitType, unitIndex)
    local removed = 0
    for i = 1, amount, 1 do
        if unitInfo ~= nil and RemoveRecycleUnitCount ~= nil then
            local done = RemoveRecycleUnitCount(playerIndex, unitInfo, 1)
            if (tonumber(done) or 0) <= 0 then
                break
            end
        else
            local count = 0
            if UNITCOUNT ~= nil and UNITCOUNT[playerIndex] ~= nil
                and unitIndex ~= nil then
                count = tonumber(UNITCOUNT[playerIndex][unitIndex]) or 0
            end
            if count <= 0 then
                break
            end
            UNITCOUNT[playerIndex][unitIndex] = count - 1
            if ANYUNITCOUNT ~= nil and ANYUNITCOUNT[playerIndex] ~= nil then
                ANYUNITCOUNT[playerIndex] = ANYUNITCOUNT[playerIndex] - 1
            end
        end
        if CRATEUNITCOUNT ~= nil and CRATEUNITCOUNT[playerIndex] ~= nil
            and unitIndex ~= nil then
            local crateCount = tonumber(CRATEUNITCOUNT[playerIndex][unitIndex]) or 0
            if crateCount > 0 then
                CRATEUNITCOUNT[playerIndex][unitIndex] = crateCount - 1
            end
        end
        removed = removed + 1
    end
    return removed
end

-- 往卡池加要塞。合成本身让总数变少（-4+1），所以不复查单位上限。
function HextechRune:AddBattleFortressResult(playerIndex, unitIndex, amount)
    if UNITCOUNT == nil or UNITCOUNT[playerIndex] == nil or unitIndex == nil then
        return false
    end
    UNITCOUNT[playerIndex][unitIndex] =
        (tonumber(UNITCOUNT[playerIndex][unitIndex]) or 0) + amount
    if ANYUNITCOUNT ~= nil and ANYUNITCOUNT[playerIndex] ~= nil then
        ANYUNITCOUNT[playerIndex] = (tonumber(ANYUNITCOUNT[playerIndex]) or 0) + amount
    end
    if CheckPlayerYaoguangPoolCap ~= nil then
        CheckPlayerYaoguangPoolCap(playerIndex)
    end
    return true
end

-- 把该玩家卡池里攒够的 4 辆守护者坦克逐组合成，返回本次合成的座数。
function HextechRune:TryMergeBattleFortress(playerIndex)
    if playerIndex == nil or not self:HasBattleFortressRune(playerIndex) then
        return 0
    end
    local config = self.BattleFortressRune
    local sourceIndex = self:LookupUnitPoolIndex(config.SourceType)
    local resultIndex = self:LookupUnitPoolIndex(config.ResultType)
    if resultIndex == nil then
        return 0
    end
    local perGroup = config.PerGroup
    local merged = 0
    -- 上限 64 次防死循环：池子里最多 4×64 = 256 辆，远超任何一局的真实量。
    while merged < 64 do
        local count = self:CountBattleFortressSource(playerIndex, config.SourceType,
            sourceIndex)
        if count < perGroup then
            break
        end
        if self:RemoveBattleFortressSource(playerIndex, config.SourceType,
            sourceIndex, perGroup) < perGroup then
            break
        end
        if not self:AddBattleFortressResult(playerIndex, resultIndex, 1) then
            break
        end
        merged = merged + 1
    end
    return merged
end

function HextechRune:TryMergeBattleFortressAll()
    for playerIndex = 1, 8, 1 do
        self:TryMergeBattleFortress(playerIndex)
    end
end

-- 拿到符文：先把卡池里已有的 4 的倍数合成掉（余数留在池里继续累计）。
function HextechRune:OnBattleFortressChosen(playerIndex)
    self:EnsureBattleFortressScheduler()
    self:TryMergeBattleFortress(playerIndex)
end

-- 入池回调（UNITCOUNTERINI_0.lua 的 unitgetcountanddelet 每收进一辆车调一次）：
-- 只关心守护者坦克那一格，其余立刻返回。
function HextechRune:OnPoolUnitCollected(playerIndex, unitIndex)
    local sourceIndex = self:LookupUnitPoolIndex(self.BattleFortressRune.SourceType)
    if sourceIndex == nil or unitIndex ~= sourceIndex then
        return
    end
    self:TryMergeBattleFortress(playerIndex)
end

-- 兜底扫描：每 10 秒一次（没持有这张符文时每个人都是一次空转）。
function HextechRune:EnsureBattleFortressScheduler()
    if self.BattleFortressScanStarted then
        return
    end
    if SchedulerModule == nil or SchedulerModule.call_every_x_frame == nil then
        return
    end
    self.BattleFortressScanStarted = true
    SchedulerModule.call_every_x_frame(function()
        HextechRune:TryMergeBattleFortressAll()
    end, 15 * 10, nil)
end

-- 载入就挂上兜底扫描（没人持有这张符文时只是一次空转；继承来的符文也靠它兜住）。
HextechRune:EnsureBattleFortressScheduler()

HextechRune.SeedAttackSpeedPenalty = HextechRune.SeedAttackSpeedPenalty or {}
HextechRune.SeedPoolTracker = HextechRune.SeedPoolTracker or {}
HextechRune.SeedPenaltyScanIntervalFrames = 30

function HextechRune:GetSeedAttackSpeedPenalty(playerIndex, effect)
    local byEffect = self.SeedAttackSpeedPenalty[playerIndex]
    if byEffect == nil then
        return 0
    end
    return byEffect[effect] or 0
end

function HextechRune:AddSeedAttackSpeedPenalty(playerIndex, effect, count)
    if count == nil or count <= 0 then
        return
    end
    if self.SeedAttackSpeedPenalty[playerIndex] == nil then
        self.SeedAttackSpeedPenalty[playerIndex] = {}
    end
    local byEffect = self.SeedAttackSpeedPenalty[playerIndex]
    byEffect[effect] = (byEffect[effect] or 0) + count
end

-- 这只符文指定的单位此刻在玩家 unitlist（卡池）里还有几个；没持有该符文时返回 nil。
-- 走回收表口径（GetRecycleUnitCount），超级要塞那类用 CountType 独立计数槽的单位也对得上。
function HextechRune:GetRuneSeedPooledUnitCount(playerIndex, effect)
    if playerIndex == nil or UNITCOUNT == nil or UNITCOUNT[playerIndex] == nil then
        return nil
    end
    if effect == "ultimate_creature" then
        local state = self.UltimateCreatureStates[playerIndex]
        if state == nil or state.UnitType == nil then
            return nil
        end
        local unitInfo = self:FindAscensionUnitInfo(playerIndex, state.UnitType)
        if unitInfo ~= nil then
            return tonumber(GetRecycleUnitCount(playerIndex, unitInfo)) or 0
        end
        if state.UnitIndex == nil then
            return 0
        end
        return tonumber(UNITCOUNT[playerIndex][state.UnitIndex]) or 0
    end
    local rune = self:GetAscensionRune(playerIndex)
    if rune == nil or rune.TargetUnitType == nil then
        return nil
    end
    return self:GetAscensionPooledCount(playerIndex, rune)
end

-- 给「系统自己搬走单位」的路径用（登神把多余种子转层数、种子因为别的原因被删），
-- 这些减少不是玩家回收，不该扣攻速。
function HextechRune:RefreshSeedPoolBaseline(playerIndex, effect)
    local count = self:GetRuneSeedPooledUnitCount(playerIndex, effect)
    if count == nil then
        return
    end
    if self.SeedPoolTracker[playerIndex] == nil then
        self.SeedPoolTracker[playerIndex] = {}
    end
    self.SeedPoolTracker[playerIndex][effect] = count
end

-- 刚拿到符文时把扣减清零，并把基准数对齐到当下的池内数量。
function HextechRune:ResetSeedAttackSpeedPenalty(playerIndex, effect)
    if self.SeedAttackSpeedPenalty[playerIndex] ~= nil then
        self.SeedAttackSpeedPenalty[playerIndex][effect] = nil
    end
    self:RefreshSeedPoolBaseline(playerIndex, effect)
end

function HextechRune:ScanPlayerSeedAttackSpeedPenalty(playerIndex, effect)
    local count = self:GetRuneSeedPooledUnitCount(playerIndex, effect)
    if count == nil then
        return
    end
    if self.SeedPoolTracker[playerIndex] == nil then
        self.SeedPoolTracker[playerIndex] = {}
    end
    local tracker = self.SeedPoolTracker[playerIndex]
    local last = tracker[effect]
    if last ~= nil and count < last then
        self:AddSeedAttackSpeedPenalty(playerIndex, effect, last - count)
    end
    -- 增加不返还扣减（扣到 0% 为止），但基准数要跟着涨，否则下一次减少会被多算。
    tracker[effect] = count
end

function HextechRune:ScanSeedAttackSpeedPenalty()
    for playerIndex = 1, 8, 1 do
        self:ScanPlayerSeedAttackSpeedPenalty(playerIndex, "ascension")
        self:ScanPlayerSeedAttackSpeedPenalty(playerIndex, "ultimate_creature")
    end
end

function HextechRune:EnsureSeedAttackSpeedPenaltyScheduler()
    if self.SeedPenaltyScanStarted then
        return
    end
    if SchedulerModule == nil or SchedulerModule.call_every_x_frame == nil then
        return
    end
    self.SeedPenaltyScanStarted = true
    SchedulerModule.call_every_x_frame(function()
        HextechRune:ScanSeedAttackSpeedPenalty()
    end, self.SeedPenaltyScanIntervalFrames, nil)
end

HextechRune:EnsureSeedAttackSpeedPenaltyScheduler()
