-- 讲解见 analysis/地图注释说明文档.md 附录 A.9

-- 纯抽卡模式配置。Tier 权重合计必须为 100。
g_PureDrawConfig = {
    ProductionQuota = 5,
    RefreshRounds = 3,
    -- 玩家技能箱 100% 转自定义结果；十连空投箱仍不进入本拦截链。
    CustomDrawChance = 1.0,
    AirdropCheckFrames = 15 * 60,
    AirdropUnitScanFrames = 15 * 5,
    AirdropUnitScanInterval = 2,
    -- 每次空投检查有 5% 概率触发十连。
    AirdropChance = 0.05,
    TierWeights = { 37, 50, 10, 3 },
    -- MCV 作为特殊单位，所有自定义抽卡模式统一 1%，不看科技等级；
    -- 只从玩家未拥有阵营的基地车里随机。
    MvcChance = 0.01,
    CollapseBatchRadius = 60,
    CollapseBatchMaxObjects = 24,
    GigaFortressFrameWindow = 1,
}

g_PureDrawProductionAliases = {
    ["AlliedAntiAirShip"] = { "AlliedAntiAirShip_Enhanced" },
    ["AlliedAntiInfantryVehicle"] = { "AlliedAntiInfantryVehicle_Ground", "AlliedAntiInfantryVehicle_Transport" },
    ["AlliedAntiInfantryVehicle_Ground"] = {
        "AlliedAntiInfantryVehicle",
        "AlliedAntiInfantryVehicle_Transport",
    },
    ["AlliedAntiNavyShipTech1"] = { "AlliedAntiNavyShipTech1_Enhanced" },
    ["AlliedAntiNavyShipTech3"] = { "AlliedAntiNavyShipTech3_Enhanced" },
    ["AlliedAntiStructureBomberAircraft"] = { "AlliedAntiStructureBomberAircraft_Enhanced" },
    ["AlliedAntiStructureShip"] = { "AlliedAntiStructureShip_Enhanced" },
    ["AlliedAntiStructureVehicle"] = { "AlliedAntiStructureVehicle_Enhanced" },
    ["AlliedAntiVehicleVehicleTech1"] = { "AlliedAntiVehicleVehicleTech1_Enhanced" },
    ["AlliedAntiVehicleVehicleTech3"] = { "AlliedAntiVehicleVehicleTech3_Enhanced" },
    ["AlliedFighterAircraft"] = { "AlliedFighterAircraft_Enhanced", "AlliedFighterAircraft_WithTrailSomke" },
    ["AlliedGunshipAircraft"] = { "AlliedAC130GunshipAircraft", "AlliedGunshipAircraft_Enhanced" },
    ["AlliedInterceptorAircraft"] = { "AlliedInterceptorAircraft_Enhanced" },
    ["AlliedSupportAircraft"] = { "AlliedSupportAircraft_Enhanced" },
    ["CelestialAdvanceAircraftTech4"] = { "CelestialAdvanceAircraftTech4_Enhanced" },
    ["CelestialAlmightlyShip"] = { "CelestialAlmightlyShip_AA", "CelestialAlmightlyShip_Enhanced", "CelestialAlmightlyShip_FireWork", "CelestialAlmightlyShip_Old" },
    ["CelestialAntiAirShip"] = { "CelestialAntiAirVehicle", "CelestialAntiAirShip_Enhanced", "CelestialAntiAirShip_Enhanced_Water", "CelestialAntiAirShip_Water" },
    ["CelestialAntiInfantryVehicle_B"] = { "CelestialAntiInfantryVehicle" },
    ["CelestialAntiNavyShipTech3"] = { "CelestialAntiNavyShipTech3_EMC", "CelestialAntiNavyShipTech3_Enhanced", "CelestialAntiNavyShipTech3_Firework", "CelestialAntiNavyShipTech3_Old" },
    ["CelestialAntiStructureShip"] = { "CelestialAntiStructureShip_Enhanced", "CelestialAntiStructureShip_Firework", "CelestialAntiStructureShip_Firework_2024A", "CelestialAntiStructureShip_Firework_2024B", "CelestialAntiStructureShip_Firework_2024C", "CelestialAntiStructureShip_Firework_2024D", "CelestialAntiStructureShip_Old" },
    ["CelestialAntiStructureVehicle"] = { "CelestialAntiStructureVehicle_Enhanced" },
    ["CelestialAntiVehicleInfantry"] = { "CelestialAntiVehicleInfantry_EMC" },
    ["CelestialAntiVehicleVehicleTech1"] = { "CelestialAntiVehicleVehicleTech1_EMC" },
    ["CelestialAntiVehicleVehicleTech3"] = { "CelestialAntiVehicleVehicleTech3_EMC" },
    ["CelestialAntiVehicleVehicleTech4"] = { "CelestialAntiVehicleVehicleTech4_Enhanced", "CelestialAntiVehicleVehicleTech4_S01" },
    ["CelestialBomberAircraft"] = { "CelestialBomberAircraft_Enhanced" },
    ["CelestialFighterAircraft"] = { "CelestialFighterAircraft_WithBlueTrailSomke", "CelestialFighterAircraft_WithRedTrailSomke", "CelestialFighterAircraft_WithTrailSomke", "CelestialFighterAircraft_WithWhiteTrailSomke" },
    ["CelestialInfiltrationInfantry"] = { "CelestialInfiltrationInfantry_02", "CelestialInfiltrationInfantry_03", "CelestialInfiltrationInfantry_EMC" },
    ["CelestialInterceptorAircraft"] = { "CelestialInterceptorAircraft_Enhanced" },
    ["CelestialLongRangeMissileVehicle_B"] = { "CelestialLongRangeMissileVehicle" },
    ["JapanAntiAirShip"] = { "JapanAntiAirShip_Enhanced" },
    ["JapanAntiAirVehicleTech1"] = { "JapanAntiAirVehicleTech1_Enhanced", "JapanAntiAirVehicleTech1_Enhanced_Water" },
    ["JapanAntiInfantryVehicle"] = { "JapanAntiInfantryVehicle_Enhanced", "JapanAntiInfantryVehicle_Enhanced_Water" },
    ["JapanAntiNavyShipTech3"] = { "JapanAntiNavyShipTech3_Enhanced" },
    ["JapanAntiStructureShip"] = { "JapanAntiStructureShip_Enhanced" },
    ["JapanAntiStructureVehicle"] = { "JapanAntiStructureVehicle_Enhanced" },
    ["JapanAntiVehicleInfantry"] = { "JapanAntiVehicleInfantry_Ambush" },
    ["JapanAntiVehicleShip"] = { "JapanAntiVehicleShip_Enhanced" },
    ["JapanAntiVehicleVehicleTech1"] = { "JapanAntiVehicleVehicleTech1_Naval" },
    ["JapanAntiVehicleVehicleTech3"] = { "JapanAntiVehicleVehicleTech3_Movie" },
    ["JapanInterceptorAircraft"] = { "JapanInterceptorAircraft_Ground", "JapanInterceptorAircraft_WarfactoryWater" },
    ["JapanMechaX"] = { "JapanKingOniXMecha_Enhanced" },
    ["JapanMissileMechaAdvanced"] = { "JapanMissileMechaAdvanced_Enhanced", "JapanMissileMechaAdvanced_Enhanced_Water" },
    ["SovietAntiAirShip"] = { "SovietAntiAirShip_Ground" },
    ["SovietAntiGroundAircraft"] = { "SovietAntiGroundAircraft_Enhanced" },
    ["SovietAntiGroundAttacker"] = { "SovietAntiGroundAttacker_Enhanced" },
    ["SovietAntiNavyShipTech1"] = { "SovietAntiNavyShipTech1_AirAssault", "SovietAntiNavyShipTech1_Enhanced" },
    ["SovietAntiNavyShipTech2"] = { "SovietAntiNavyShipTech2_Enhanced" },
    ["SovietAntiStructureShip"] = { "SovietAntiStructureShip_Enhanced" },
    ["SovietAntiStructureVehicle"] = { "SovietAntiStructureVehicle_Enhanced" },
    ["SovietAntiVehicleVehicleTech3"] = { "SovietAntiVehicleVehicleTech3_Enhanced", "SovietAntiVehicleVehicleTech3_WOT" },
    ["SovietAntiVehicleVehicleTech4"] = { "SovietAntiVehicleVehicleTech4_Enhanced" },
    ["SovietBomberAircraft"] = { "SovietBomberAircraft_Movie" },
    ["SovietFighterAircraft"] = { "SovietFighterAircraft_Enhanced" },
    ["SovietHeavyAntiVehicleInfantry"] = { "SovietHeavyAntiVehicleInfantry_Enhanced" },
    ["SovietHeavyAntiVehicleVehicleTech2"] = { "SovietHeavyAntiVehicleVehicleTech2_Enhanced" },
    ["SovietInterceptorAircraft"] = { "SovietInterceptorAircraft_Enhanced" },
    ["SovietSledgehammerSPG"] = { "SovietSledgehammerSPG_Enhanced" },
    ["SovietTransportAircraft"] = { "SovietTransportAircraft_HeavyCannon" },
    ["prismtank"] = { "AlliedPrismTank_Enhanced" },
}

g_PureDrawQuota = { 0, 0, 0, 0, 0, 0, 0, 0 }
-- 每名玩家的生产余额上限：初始 5；继承一名队友时，把对方的当前余额和上限一起并入。
g_PureDrawQuotaCap = { 5, 5, 5, 5, 5, 5, 5, 5 }
-- 上一次画出的围墙槽位数，用于继承/退出时清理超过新上限的旧槽位。
g_PureDrawQuotaDisplaySlots = { 0, 0, 0, 0, 0, 0, 0, 0 }
g_PureDrawAirdropCrateIds = {}
-- 本局实际成功生成过的空投落点。AI 箱子结果的入队识别只检查这里，避免把
-- 尚未抽中的阵型点也算作有效空投区域。
g_PureDrawActiveAirdropPoints = {}
g_PureDrawScriptCreatedUnitIds = {}
-- 玩家单位登记：值为本模式分配的独立流水号。其他玩法用这份登记区分单位来源。
g_PureDrawKnownPlayerUnitIds = {}
g_PureDrawKnownPlayerUnitSerial = 0
-- 已确认由玩家生产且成功消耗余额的单位。周期回收时据此排除 producer 异常为空的生产单位。
g_PureDrawProducedUnitIds = {}
g_PureDrawLastRound = -1
g_PureDrawT4ShipUnlocked = g_PureDrawT4ShipUnlocked
    or { false, false, false, false, false, false, false, false }
g_PureDrawRegisteredProductionHashes = {}
g_PureDrawAirdropSerial = 0
g_PureDrawCustomSpawnSerial = 0
g_PureDrawCollapseBatches = {}
g_PureDrawFortressBirths = {}
g_PureDrawFortressBirthList = {}

-- 空投十连阵型。每个阵型都直接保存相对战场中心的 {X, Y} 偏移；生成箱子和
-- 后续空投单位检测共用这份数据，避免增加阵型后两处坐标不同步。
g_PureDrawAirdropFormations = {
    -- 圆圈：圆心 1 个，半径 140 的圆周上均匀分布 9 个。
    {
        { 0, 0 },
        { 140, 0 },
        { 107.24, 89.99 },
        { 24.30, 137.87 },
        { -70, 121.24 },
        { -131.56, 47.88 },
        { -131.56, -47.88 },
        { -70, -121.24 },
        { 24.30, -137.87 },
        { 107.24, -89.99 },
    },
    -- 两边各 5 个：左右两列对称排列，中间留出争夺空间。
    {
        { -180, -160 }, { -180, -80 }, { -180, 0 }, { -180, 80 }, { -180, 160 },
        { 180, -160 }, { 180, -80 }, { 180, 0 }, { 180, 80 }, { 180, 160 },
    },
    -- 对称棱形：十个点沿棱形外框左右、上下完全对称。
    {
        { 0, -210 },
        { -70, -140 }, { 70, -140 },
        { -140, -70 }, { 140, -70 },
        { -140, 70 }, { 140, 70 },
        { -70, 140 }, { 70, 140 },
        { 0, 210 },
    },
    -- 五角星：外圈五点、内圈五点，内外顶点交错。
    {
        { 0, -210 },
        { 52.90, -72.81 },
        { 199.72, -64.89 },
        { 85.60, 27.81 },
        { 123.43, 169.89 },
        { 0, 90 },
        { -123.43, 169.89 },
        { -85.60, 27.81 },
        { -199.72, -64.89 },
        { -52.90, -72.81 },
    },
    -- X 形：四条斜向臂各两点，中央再放一对近心点，避免箱子重叠。
    {
        { -200, -200 }, { -100, -100 },
        { 100, 100 }, { 200, 200 },
        { -200, 200 }, { -100, 100 },
        { 100, -100 }, { 200, -200 },
        { -35, 0 }, { 35, 0 },
    },
    -- 同心图形：外六边形六点、内菱形四点。
    {
        { 210, 0 }, { 105, 181.87 }, { -105, 181.87 },
        { -210, 0 }, { -105, -181.87 }, { 105, -181.87 },
        { 0, -85 }, { 85, 0 }, { 0, 85 }, { -85, 0 },
    },
    -- 正十边形：十个点均匀分布在半径 210 的圆周上，无中心箱。
    {
        { 0, -210 }, { 123.43, -169.89 },
        { 199.72, -64.89 }, { 199.72, 64.89 },
        { 123.43, 169.89 }, { 0, 210 },
        { -123.43, 169.89 }, { -199.72, 64.89 },
        { -199.72, -64.89 }, { -123.43, -169.89 },
    },
    -- 螺旋对称：外圈五点和内圈五点错开 36 度，内圈半径更大于五角星。
    {
        { 0, -210 }, { 199.72, -64.89 }, { 123.43, 169.89 },
        { -123.43, 169.89 }, { -199.72, -64.89 },
        { 79.03, -108.92 }, { 128.39, 41.72 }, { 0, 135 },
        { -128.39, 41.72 }, { -79.03, -108.92 },
    },
}

g_UnitCatalogProductionInfoByHash = {}
for tier = 1, 4, 1 do
    local pool = g_UnitCatalogProduction[tier]
    for i = 1, getn(pool), 1 do
        local info = pool[i]
        g_UnitCatalogProductionInfoByHash[FastHash(info.Type)] = info
        local aliases = g_PureDrawProductionAliases[info.Type]
        if aliases ~= nil then
            for aliasIndex = 1, getn(aliases), 1 do
                local aliasType = aliases[aliasIndex]
                g_UnitCatalogProductionSet[aliasType] = true
                g_UnitCatalogProductionInfoByHash[FastHash(aliasType)] = info
            end
        end
    end
end
