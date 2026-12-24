-- 讲解见 analysis/地图注释说明文档.md 附录 A.21（数值口径）/ A.110（出生钩子改造）

-- 模板名 → { Mods = { { "修正器名或句柄", 时长 }, ... }, Ammo = 弹药数或 nil }
g_BalanceBuffTemplates = {}
-- 模板哈希（ObjectGetInstanceId）→ 同一张 entry；首次使用时才建，避免依赖 FastHash 的加载时机。
g_BalanceBuffByHash = nil

function g_BalanceBuffRegister(names, mods, ammo)
    for i = 1, getn(names), 1 do
        local entry = g_BalanceBuffTemplates[names[i]]
        if entry == nil then
            entry = { Mods = {}, Ammo = nil }
            g_BalanceBuffTemplates[names[i]] = entry
        end
        for j = 1, getn(mods), 1 do
            local mod = mods[j]
            -- 同一个模板被两组名单撞到时（例如超级要塞 / 鬼王X 同时在各组名单里），
            -- XML 同名修正器重复 load 只是刷新时长，这里直接去重，省一次引擎调用。
            local exists = nil
            for k = 1, getn(entry.Mods), 1 do
                if entry.Mods[k][1] == mod[1] then
                    exists = true
                    break
                end
            end
            if not exists then
                tinsert(entry.Mods, mod)
            end
        end
        if ammo ~= nil then
            entry.Ammo = ammo
        end
    end
end

function g_BalanceBuffGetEntryByHash(templateHash)
    if templateHash == nil then
        return nil
    end
    if g_BalanceBuffByHash == nil then
        local map = {}
        for templateName, entry in g_BalanceBuffTemplates do
            map[FastHash(templateName)] = entry
        end
        g_BalanceBuffByHash = map
    end
    return g_BalanceBuffByHash[templateHash]
end

-- 给一只单位挂上它这个模板该有的全部修正器。
function g_BalanceBuffApply(objectId)
    if objectId == nil then
        return false
    end
    local templateHash = ObjectGetInstanceId(objectId)
    local entry = g_BalanceBuffGetEntryByHash(templateHash)
    if entry == nil then
        return false
    end
    local unit = GetObjectById(objectId)
    if unit == nil then
        return false
    end
    g_BalanceBuffApplyAmmo(unit, entry.Ammo)
    for i = 1, getn(entry.Mods), 1 do
        local mod = entry.Mods[i]
        if mod[2] ~= nil then
            ObjectLoadAttributeModifier(unit, mod[1], mod[2])
        else
            ObjectLoadAttributeModifier(unit, mod[1])
        end
    end
    return true
end

-- 弹药单独拆出来：出生 1 帧时武器槽可能还没初始化，出生钩子会在 20 帧后再补一次。
function g_BalanceBuffApplyAmmo(unit, ammo)
    if unit == nil or ammo == nil or ObjectSetWeaponSetUpdateWeaponCurrentAmmoCount == nil then
        return
    end
    ObjectSetWeaponSetUpdateWeaponCurrentAmmoCount(unit, ammo, ammo, ammo, ammo)
end

-- 出生钩子：GAME/UnitCreate.lua 里逐模板 RegisterUnitCreateCallback 到这个名字。
function g_BalanceBuffBorn(createdObjId, createdObjInstanceId, ownerPlayerName)
    if SchedulerModule == nil or SchedulerModule.delay_call == nil then
        g_BalanceBuffApply(createdObjId)
        return
    end
    -- 与玄冥 / 太刀同款：等属性初始化完再挂（1 帧）。
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            g_BalanceBuffApply(id)
        end
    end, 1, {createdObjId})
    -- 弹药类（瑶光 / 渗透步兵）在出生 1 帧时武器槽可能还没就绪，20 帧后再补一次；
    -- 重复设置弹药没有副作用。
    SchedulerModule.delay_call(function(id)
        if ObjectIsAlive(id) then
            local entry = g_BalanceBuffGetEntryByHash(ObjectGetInstanceId(id))
            if entry ~= nil and entry.Ammo ~= nil then
                g_BalanceBuffApplyAmmo(GetObjectById(id), entry.Ammo)
            end
        end
    end, 20, {createdObjId})
end

-- 0.5 扫描口径探针（附录 A.110.10）
g_BalanceBuffProbeOn = 0
g_BalanceBuffScanScans = 0
g_BalanceBuffScanHits = 0
g_BalanceBuffScanLoads = 0
g_BalanceBuffScanFlushPending = false

function g_BalanceBuffScanFlush()
    g_BalanceBuffScanFlushPending = false
    if g_BalanceBuffProbeOn ~= 1 then
        return
    end
    if g_BalanceBuffScanScans <= 0 then
        return
    end
    if exMessageAppendToMessageArea ~= nil then
        exMessageAppendToMessageArea(format(
            "[BAL] 全图扫描激活 | 扫描=%d 命中单位=%d 挂载=%d",
            g_BalanceBuffScanScans, g_BalanceBuffScanHits, g_BalanceBuffScanLoads))
    end
    g_BalanceBuffScanScans = 0
    g_BalanceBuffScanHits = 0
    g_BalanceBuffScanLoads = 0
end

function g_BalanceBuffScanTick()
    if g_BalanceBuffProbeOn ~= 1 then
        return
    end
    if g_BalanceBuffScanFlushPending then
        return
    end
    g_BalanceBuffScanFlushPending = true
    if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
        SchedulerModule.delay_call(g_BalanceBuffScanFlush, 1, {})
    else
        g_BalanceBuffScanFlush()
    end
end

-- 全图扫描补挂（旧 *BUFF() 入口共用）：对过滤器命中的每个对象走同一套挂载。
function g_BalanceBuffApplyByFilter(filter)
    if filter == nil then
        return
    end
    local TAR, COUNTX = ObjectFindObjects(nil, nil, filter)
    if TAR == nil or COUNTX == nil then
        return
    end
    if g_BalanceBuffProbeOn == 1 then
        g_BalanceBuffScanScans = g_BalanceBuffScanScans + 1
        g_BalanceBuffScanHits = g_BalanceBuffScanHits + COUNTX
        g_BalanceBuffScanTick()
    end
    for i = 1, COUNTX, 1 do
        if g_BalanceBuffApply(ObjectGetId(TAR[i])) then
            if g_BalanceBuffProbeOn == 1 then
                g_BalanceBuffScanLoads = g_BalanceBuffScanLoads + 1
            end
        end
    end
end

-- 哨兵战车一族（多形态）：通用攻击强化。
-- 破军金甲 / 鬼王X 的基础 BUFF 已清空，不再列入本组。
g_BalanceNamesSentinel = {
    "JapanSentinelVehicle", "JapanAntiVehicleVehicleTech3",
    "JapanMissileMechaAdvanced",
    "AlliedAntiVehicleVehicleTech1", "CelestialAntiVehicleVehicleTech1",
    "JapanAntiVehicleVehicleTech1", "SovietHeavyAntiVehicleVehicleTech2",
    -- 衍生形态（g_PureDrawProductionAliases）
    "JapanAntiVehicleVehicleTech3_Movie",
    "JapanMissileMechaAdvanced_Enhanced", "JapanMissileMechaAdvanced_Enhanced_Water",
    "AlliedAntiVehicleVehicleTech1_Enhanced", "CelestialAntiVehicleVehicleTech1_EMC",
    "JapanAntiVehicleVehicleTech1_Naval", "SovietHeavyAntiVehicleVehicleTech2_Enhanced",
}
FilterJapanSentinelVehicle = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesSentinel,
})

-- 瑶光（长距离反步兵）：弹药上限 10 + 射程 / 两种射速强化。
g_BalanceNamesLongRangeAntiInfantry = {
    "JapanInfiltrationInfantry",
}
FilterLONGRANGEANTIINFANT = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesLongRangeAntiInfantry,
})

-- 重锤 / 激萌 / 宫女：伤害 -25%。
g_BalanceNamesDamageDown75 = {
    "SovietSledgehammerSPG", "CelestialAlmightlyShip",
    -- 衍生形态（g_PureDrawProductionAliases）；这条是减益，形态也必须一起减，
    -- 否则变成「转成强化形态就躲掉 25% 伤害惩罚」。
    "SovietSledgehammerSPG_Enhanced", "CelestialAlmightlyShip_AA",
    "CelestialAlmightlyShip_Enhanced", "CelestialAlmightlyShip_FireWork",
    "CelestialAlmightlyShip_Old",
}
FilterDamange75Percent = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesDamageDown75,
})

-- 青锋：只有射程强化。
g_BalanceNamesLongRangeMissile = {
    "CelestialLongRangeMissileVehicle_B", "CelestialLongRangeMissileVehicle",
}
FilterCelestialLongRangeMissileVehicle = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesLongRangeMissile,
})

-- 天狗：伤害 ×1.5（AttributeMod_AlliedPrismAttackBoost）+ 射程 ×1.25。
g_BalanceNamesMiddleEnhance = {
    "JapanAntiAirVehicleTech1",
    -- 衍生形态（g_PureDrawProductionAliases）
    "JapanAntiAirVehicleTech1_Enhanced",
    "JapanAntiAirVehicleTech1_Enhanced_Water",
}
FilterMIDDLEENHANCE = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesMiddleEnhance,
})

-- 岚影刺：只吃祝融射速，不叠加通用强化。
g_BalanceNamesLanYingCi = {
    "JapanAntiVehicleInfantryTech3",
}
FilterJapanAntiVehicleInfantryTech3 = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesLanYingCi,
})

-- 破甲铁卫：只剩射程 ×1.25（伤害加成已整条移除）。
g_BalanceNamesIronGuard = {
    "CelestialAntiVehicleInfantry",
    -- 衍生形态（g_PureDrawProductionAliases）
    "CelestialAntiVehicleInfantry_EMC",
}
FilterCELESTIALIRONGUARD = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesIronGuard,
})

-- 龙炎军：伤害 ×1.25。
if not g_CelestialDragonfireDamageX125Modifier then
    g_CelestialDragonfireDamageX125Modifier =
        exAttributeModifierCreate({ DAMAGE_MULT = 1.25 }, 1)
end
g_BalanceNamesCelestialDragonfire = {
    "CelestialAntiInfantryInfantry",
}
FilterCELESTIALDRAGONFIRE = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesCelestialDragonfire,
})

-- 迅雷天罡（神州 T3 步兵）：基础射程 +15%（倍率 1.15，视野同倍率）。
if not g_CelestialThunderGangModifier then
    g_CelestialThunderGangModifier = exAttributeModifierCreate({
        RANGE = 1.15,
        VISION = 1.15,
    }, 1)
end
g_BalanceNamesCelestialThunderGang = {
    "CelestialAntiInfantryInfantryAdvanced",
}
FilterCELESTIALTHUNDERGANG = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesCelestialThunderGang,
})

-- 雅典娜炮（含强化/时空信标衍生）：基础伤害 ×0.85（-15%）。
if not g_AlliedAntiStructureVehicleDamageX085Modifier then
    g_AlliedAntiStructureVehicleDamageX085Modifier =
        exAttributeModifierCreate({ DAMAGE_MULT = 0.85 }, 1)
end
g_BalanceNamesAlliedAntiStructureVehicle = {
    "AlliedAntiStructureVehicle", "AlliedAntiStructureVehicle_Enhanced",
    "AlliedAntiStructureVehicleChronoBeacon_Enhanced",
}
FilterAlliedAntiStructureVehicle = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesAlliedAntiStructureVehicle,
})

-- 祝融雷铳（神州 T3 防空战车）：基础伤害 ×1.25（= +25%；由 ×1.5 下调 0.25）。
if not g_CelestialHeavyAntiAirDamageX125Modifier then
    g_CelestialHeavyAntiAirDamageX125Modifier = exAttributeModifierCreate({ DAMAGE_MULT = 1.25 }, 1)
end
g_BalanceNamesCelestialHeavyAntiAir = {
    "CelestialHeavyAntiAirVehicleTech3",
}

-- 对地/支援机一族：伤害 ×1.5 + 射程 ×1.25。
g_BalanceNamesAntiGroundAircraft = {
    "CelestialAttackerAircraft", "AlliedSupportAircraft", "SovietAntiGroundAircraft",
    "SovietAntiGroundAttacker", "CelestialSupportAircraft",
    -- 衍生形态（g_PureDrawProductionAliases）
    "AlliedSupportAircraft_Enhanced", "SovietAntiGroundAircraft_Enhanced",
    "SovietAntiGroundAttacker_Enhanced",
}
FilterANTIGROUNDAIRCRAFT = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesAntiGroundAircraft,
})

-- 大型强化组：攻击强化 + 特斯拉强化 + 射程 ×1.25。
g_BalanceNamesLargeEnhance = {
    -- 它改吃下方的磁爆组（伤害 ×2 + 射程 ×1.25，无生命）。
    "CelestialBomberAircraft",
    "AlliedGunshipAircraft",
    -- 衍生形态（g_PureDrawProductionAliases）
    "CelestialBomberAircraft_Enhanced",
    -- 先锋炮艇机的其余形态故意不列：标准型吃这里的 1.5 倍生命，其余形态由
    -- g_BalanceNamesAlliedGunshipAll 统一给 2 倍。
}
FilterLARGEENHANCE = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesLargeEnhance,
})

-- 新旧联盟（新联盟坦克 / 旧联盟重型坦克，含衍生）：仅血量 ×1.5（+50%）。
if not g_AllianceHPX15Modifier then
    g_AllianceHPX15Modifier = exAttributeModifierCreate({ HEALTH_MULT = 1.5 }, 1)
end
g_BalanceNamesAllianceHP = {
    "SovietAntiVehicleVehicleTech4", "SovietAntiVehicleVehicleTech4_Enhanced",
    "Overlordtank", "Overlordtank_SpitfireEngineer",
}
FilterAllianceHP = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesAllianceHP,
})

-- 破军金甲（含衍生）：基础伤害 ×0.5（-50%）。
if not g_CelestialArmybreakerDamageX050Modifier then
    g_CelestialArmybreakerDamageX050Modifier =
        exAttributeModifierCreate({ DAMAGE_MULT = 0.5 }, 1)
end
g_BalanceNamesCelestialArmybreakerDamageDown = {
    "CelestialAntiVehicleVehicleTech4",
    "CelestialAntiVehicleVehicleTech4_Enhanced",
    "CelestialAntiVehicleVehicleTech4_S01",
}
FilterCelestialArmybreakerDamageDown = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesCelestialArmybreakerDamageDown,
})

-- 基洛夫：200% 移速 Buff 叠加蜻蜓的 50% 减速，最终为 150% 移速。
g_BalanceNamesSovietBomber = {
    "SovietBomberAircraft",
    "SovietBomberAircraft_Movie",
}
FilterSovietBomberAircraft = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesSovietBomber,
})

-- 先锋武装炮艇机的普通、强化、AC-130 和信标形态统一给 2 倍生命。
g_BalanceNamesAlliedGunshipAll = {
    "AlliedGunshipAircraft",
    "AlliedGunshipAircraft_Enhanced",
    "AlliedAC130GunshipAircraft",
    "AlliedChronoBeacon_Harbinger",
}
FilterAlliedGunshipAircraftAll = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesAlliedGunshipAll,
})

-- 苏霍伊：生命 ×2 + 特斯拉强化 + 射程 ×1.25。
g_BalanceNamesSovietInterceptor = {
    "SovietInterceptorAircraft",
    "SovietInterceptorAircraft_Enhanced",
}
FilterSovietInterceptorAircraft = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesSovietInterceptor,
})

-- 崇明截击机：射程下调 25%，保留原射程的 0.75 倍。
g_BalanceNamesCelestialInterceptor = {
    "CelestialInterceptorAircraft",
    "CelestialInterceptorAircraft_Enhanced",
}
FilterCelestialInterceptorAircraft = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesCelestialInterceptor,
})

-- 阿瑞斯截击机：攻速 ×1.5（2026-12 新增基础 BUFF）。派生形态必须逐字写全 —— 判定走引擎侧
g_BalanceNamesAlliedInterceptor = {
    "AlliedInterceptorAircraft",
    "AlliedInterceptorAircraft_Enhanced",
    "AlliedInterceptorAircraftTech3",
}
FilterAlliedInterceptorAircraft = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesAlliedInterceptor,
})

-- 冷冻军团：保留生命、伤害和 25% 攻速削减，不加载任何射程 Buff。
g_BalanceNamesCryoLegionnaire = {
    "AlliedCryoLegionnaire",
}
FilterAlliedCryoLegionnaire = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesCryoLegionnaire,
})

-- 樱花回天雷：覆盖空中、地面和船厂水面三种形态，生命值提升为 3 倍，伤害 -40%。
g_BalanceNamesJapanInterceptor = {
    "JapanInterceptorAircraft",
    "JapanInterceptorAircraft_Ground",
    "JapanInterceptorAircraft_WarfactoryWater",
}
FilterJapanInterceptorAircraft = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesJapanInterceptor,
})

--   磁爆部队：伤害 ×1.75 + 射程 ×1.25                    （FilterTeslaInfantry）
--   磁爆坦克：伤害 ×1.75 + 射程 ×1.25 + 生命 ×1.5（同犀牛） （FilterTeslaTank）
--   磁暴快艇：伤害 ×1.25 + 攻速 ×1.25，**不给射程**        （FilterTeslaBoat）
g_BalanceNamesTeslaInfantry = {
    "SovietHeavyAntiVehicleInfantry", "SovietHeavyAntiVehicleInfantry_Enhanced",
}
FilterTeslaInfantry = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesTeslaInfantry,
})

g_BalanceNamesTeslaTank = {
    "SovietAntiVehicleVehicleTech2",
}
FilterTeslaTank = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesTeslaTank,
})

g_BalanceNamesTeslaBoat = {
    "SovietAntiNavyShipTech1",
    "SovietAntiNavyShipTech1_AirAssault", "SovietAntiNavyShipTech1_Enhanced",
}
FilterTeslaBoat = CreateObjectFilter({
    Rule = "ANY",
    IncludeThing = g_BalanceNamesTeslaBoat,
})

if not g_SukhoiHealthX2Modifier then
    g_SukhoiHealthX2Modifier = exAttributeModifierCreate({ HEALTH_MULT = 2.0 }, 1)
end
if not g_CelestialInterceptorRangeX075Modifier then
    g_CelestialInterceptorRangeX075Modifier = exAttributeModifierCreate({ RANGE = 0.75 }, 1)
end
if not g_AlliedInterceptorRateOfFireX15Modifier then
    g_AlliedInterceptorRateOfFireX15Modifier = exAttributeModifierCreate(
        { RATE_OF_FIRE = 1.5 }, 1)
end
if not g_CryoLegionnaireRateOfFireX075Modifier then
    g_CryoLegionnaireRateOfFireX075Modifier = exAttributeModifierCreate({ RATE_OF_FIRE = 0.75 }, 1)
end
if not g_JapanInterceptorHealthX3Modifier then
    g_JapanInterceptorHealthX3Modifier = exAttributeModifierCreate({ HEALTH_MULT = 3.0 }, 1)
end
if not g_JapanInterceptorDamageX060Modifier then
    g_JapanInterceptorDamageX060Modifier = exAttributeModifierCreate({ DAMAGE_MULT = 0.6 }, 1)
end
if not g_AlliedGunshipHealthX2Modifier then
    g_AlliedGunshipHealthX2Modifier = exAttributeModifierCreate({ HEALTH_MULT = 2.0 }, 1)
end
if not g_TeslaDamageX125Modifier then
    g_TeslaDamageX125Modifier = exAttributeModifierCreate({ DAMAGE_MULT = 1.25 }, 1)
end
if not g_TeslaDamageX175Modifier then
    g_TeslaDamageX175Modifier = exAttributeModifierCreate({ DAMAGE_MULT = 1.75 }, 1)
end
if not g_SovietTeslaBoatRateOfFireX125Modifier then
    g_SovietTeslaBoatRateOfFireX125Modifier = exAttributeModifierCreate({ RATE_OF_FIRE = 1.25 }, 1)
end
-- 天火塔基础 DEBUFF（附录 A.110.11）：伤害 -50%。天火塔是协议放的塔，
if not g_CelestialLaserTowerDamageX050Modifier then
    g_CelestialLaserTowerDamageX050Modifier = exAttributeModifierCreate({ DAMAGE_MULT = 0.5 }, 1)
end

g_BalanceBuffRegister(g_BalanceNamesSentinel, {
    { "AttributeMod_GunshipBOSSAIUnitCheat", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesLongRangeAntiInfantry, {
    { "AttributeModifier_BoxRangeUp", 9999 },
    { "AttributeModifier_CelestialZhuRongRapidFire", 9999 },
    { "AttributeModifier_CelestialInterceptorRapidFire", 9999 },
}, 10)
g_BalanceBuffRegister(g_BalanceNamesDamageDown75, {
    { "AttributeModifier_BoxDamageMultDown", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesLongRangeMissile, {
    { "AttributeModifier_BoxRangeUp", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesMiddleEnhance, {
    { "AttributeMod_AlliedPrismAttackBoost", 9999 },
    { "AttributeModifier_BoxRangeUp", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesLanYingCi, {
    { "AttributeModifier_CelestialZhuRongRapidFire", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesIronGuard, {
    { "AttributeModifier_BoxRangeUp", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesCelestialDragonfire, {
    { g_CelestialDragonfireDamageX125Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesCelestialThunderGang, {
    { g_CelestialThunderGangModifier },
})
g_BalanceBuffRegister(g_BalanceNamesAlliedAntiStructureVehicle, {
    { g_AlliedAntiStructureVehicleDamageX085Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesCelestialHeavyAntiAir, {
    { g_CelestialHeavyAntiAirDamageX125Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesAntiGroundAircraft, {
    { "AttributeMod_AlliedPrismAttackBoost", 9999 },
    { "AttributeModifier_BoxRangeUp", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesLargeEnhance, {
    { "AttributeMod_GunshipBOSSAIUnitCheat", 9999 },
    { "AttributeMod_AlliedTeslaBoost", 9999 },
    { "AttributeModifier_BoxRangeUp", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesAllianceHP, {
    { g_AllianceHPX15Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesCelestialArmybreakerDamageDown, {
    { g_CelestialArmybreakerDamageX050Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesSovietBomber, {
    { "AttributeModifier_JapanAntiVehicleVehicleTech3RushAttack", 9999 },
    { "AttributeMod_JapanScoutInfantrySlowAttached", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesAlliedGunshipAll, {
    { g_AlliedGunshipHealthX2Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesSovietInterceptor, {
    { g_SukhoiHealthX2Modifier },
    { "AttributeMod_AlliedTeslaBoost", 9999 },
    { "AttributeModifier_BoxRangeUp", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesCelestialInterceptor, {
    { g_CelestialInterceptorRangeX075Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesAlliedInterceptor, {
    { g_AlliedInterceptorRateOfFireX15Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesCryoLegionnaire, {
    { "AttributeMod_GunshipBOSSAIUnitCheat", 9999 },
    { "AttributeMod_AlliedTeslaBoost", 9999 },
    { g_CryoLegionnaireRateOfFireX075Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesJapanInterceptor, {
    { g_JapanInterceptorHealthX3Modifier },
    { g_JapanInterceptorDamageX060Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesTeslaTank, {
    { g_TeslaDamageX175Modifier, 9999 },
    { "AttributeModifier_BoxRangeUp", 9999 },
    { "AttributeMod_GunshipBOSSAIUnitCheat", 9999 },
})
g_BalanceBuffRegister(g_BalanceNamesTeslaBoat, {
    { g_TeslaDamageX125Modifier },
    { g_SovietTeslaBoatRateOfFireX125Modifier },
})
g_BalanceBuffRegister(g_BalanceNamesTeslaInfantry, {
    { g_TeslaDamageX175Modifier, 9999 },
    { "AttributeModifier_BoxRangeUp", 9999 },
})
-- 天火塔（CelestialLaserTower）：伤害 -50%（附录 A.110.11）。
g_BalanceBuffRegister({ "CelestialLaserTower" }, {
    { g_CelestialLaserTowerDamageX050Modifier },
})

function JapanSentinelVehicleBUFF()
    g_BalanceBuffApplyByFilter(FilterJapanSentinelVehicle)
end

function LONGRANGEANTIINFANTBUFF()
    g_BalanceBuffApplyByFilter(FilterLONGRANGEANTIINFANT)
end

function JapanAntiStructureVehicleBUFF()
    g_BalanceBuffApplyByFilter(FilterDamange75Percent)
end

function CelestialLongRangeMissileVehicleBUFF()
    g_BalanceBuffApplyByFilter(FilterCelestialLongRangeMissileVehicle)
end

function MIDDLEENHANCEBUFF()
    g_BalanceBuffApplyByFilter(FilterMIDDLEENHANCE)
    g_BalanceBuffApplyByFilter(FilterJapanAntiVehicleInfantryTech3)
    g_BalanceBuffApplyByFilter(FilterCELESTIALIRONGUARD)
    CELESTIALDRAGONFIREBUFF()
end

function ANTIGROUNDAIRCRAFTBUFF()
    g_BalanceBuffApplyByFilter(FilterANTIGROUNDAIRCRAFT)
end

function CELESTIALDRAGONFIREBUFF()
    g_BalanceBuffApplyByFilter(FilterCELESTIALDRAGONFIRE)
end

function TESLABOOSTBUFF()
    g_BalanceBuffApplyByFilter(FilterTeslaInfantry)
end

function ALLIEDINTERCEPTORBUFF()
    g_BalanceBuffApplyByFilter(FilterAlliedInterceptorAircraft)
end

function LARGEENHANCEBUFF()
    g_BalanceBuffApplyByFilter(FilterLARGEENHANCE)
    g_BalanceBuffApplyByFilter(FilterSovietBomberAircraft)
    g_BalanceBuffApplyByFilter(FilterAlliedGunshipAircraftAll)
    g_BalanceBuffApplyByFilter(FilterSovietInterceptorAircraft)
    g_BalanceBuffApplyByFilter(FilterCelestialInterceptorAircraft)
    g_BalanceBuffApplyByFilter(FilterAlliedCryoLegionnaire)
    g_BalanceBuffApplyByFilter(FilterJapanInterceptorAircraft)
    g_BalanceBuffApplyByFilter(FilterTeslaTank)
    g_BalanceBuffApplyByFilter(FilterTeslaBoat)
    g_BalanceBuffApplyByFilter(FilterAlliedInterceptorAircraft)
    TESLABOOSTBUFF()
end
