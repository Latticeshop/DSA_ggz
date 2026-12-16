-- 讲解见 analysis/地图注释说明文档.md 附录 A.3

-- 海克斯符文系统：首批正式符文池与候选抽取。
-- 抽取顺序：先确定全场稀有度，再按玩家状态筛池，最后无放回抽取 3 个。

HextechRune = HextechRune or {}

HextechRune.RunePool = {
    -- 白银
    { Id = "silver_strength", Rarity = 3, NameKey = "hextech.rune.strength.name",
        DescKey = "hextech.rune.strength.desc", Effect = "damage", NeedsUnitType = true,
        Icon = "Button_PlayerPower_EmperorRage3" },
    { Id = "silver_swiftness", Rarity = 3, NameKey = "hextech.rune.swiftness.name",
        DescKey = "hextech.rune.swiftness.desc", Effect = "rate_of_fire", NeedsUnitType = true,
        Icon = "Upgrade_CelestialSpeedUpdate" },
    { Id = "silver_hunt", Rarity = 3, NameKey = "hextech.rune.hunt.name",
        DescKey = "hextech.rune.hunt.desc", Effect = "speed", NeedsUnitType = true,
        Icon = "SUA_Grinder_TurboBoost" },
    { Id = "silver_scope", Rarity = 3, NameKey = "hextech.rune.scope.silver.name",
        DescKey = "hextech.rune.scope.silver.desc", Effect = "range_silver", NeedsUnitType = true,
        Icon = "AUA_Tank_TargetPainter" },
    { Id = "silver_astral_body", Rarity = 3,
        NameKey = "hextech.rune.astral_body.name",
        DescKey = "hextech.rune.astral_body.desc", Effect = "astral_body",
        NeedsUnitType = true, Icon = "SovietCompositeArmorUpgrade" },
    { Id = "silver_mcv", Rarity = 3, NameKey = "hextech.rune.mcv.name",
        DescKey = "hextech.rune.mcv.desc", Effect = "grant_foreign_mcv",
        Icon = "Button_JapanMCV" },
    { Id = "silver_giga_fortress", Rarity = 3,
        NameKey = "hextech.rune.giga_fortress.name",
        DescKey = "hextech.rune.giga_fortress.desc", Effect = "grant_giga_fortress",
        RequiresType = "aircraft",
        Icon = "Button_JapanGigaFortressShip" },
    { Id = "silver_five_tiger_generals", Rarity = 3,
        NameKey = "hextech.rune.five_tiger_generals.name",
        DescKey = "hextech.rune.five_tiger_generals.desc",
        Effect = "five_tiger_generals", RequiresType = "infantry",
        Icon = "CelestialCenturion" },
    { Id = "silver_quality_transformation", Rarity = 3,
        NameKey = "hextech.rune.quality_transformation.name",
        DescKey = "hextech.rune.quality_transformation.desc",
        Effect = "quality_transformation", UpgradeRarity = 2,
        Icon = "CAAT4_Transform" },
    { Id = "silver_export_domestic", Rarity = 3,
        NameKey = "hextech.rune.export_domestic.name",
        DescKey = "hextech.rune.export_domestic.desc",
        Effect = "upgrade_tachi_cruiser", RequiredFaction = 3,
        RequiresType = "navy",
        Icon = "Button_JapanAntiNavyShipTech3" },
    { Id = "silver_dual_purpose", Rarity = 3,
        NameKey = "hextech.rune.dual_purpose.name",
        DescKey = "hextech.rune.dual_purpose.desc",
        Effect = "upgrade_bullfrog", RequiredFaction = 2,
        RequiresType = "vehicle",
        Icon = "Button_VDVAntiAirVehicleTech1" },
    { Id = "silver_dragon_breathe", Rarity = 3,
        NameKey = "hextech.rune.dragon_breathe.name",
        DescKey = "hextech.rune.dragon_breathe.desc",
        Effect = "upgrade_waverider_dragon_breathe", RequiredFaction = 4,
        RequiresType = "vehicle",
        Icon = "Button_CelestialWaveriderIFV_Mortar" },
    -- 战斗要塞（银）：卡池里每攒够 4 辆守护者坦克，自动合成 1 座特洛伊突击要塞。
    { Id = "silver_battle_fortress", Rarity = 3,
        NameKey = "hextech.rune.battle_fortress.name",
        DescKey = "hextech.rune.battle_fortress.desc",
        Effect = "battle_fortress_merge", RequiredFaction = 1,
        RequiresType = "vehicle",
        Icon = "Button_AlliedBattleFortress" },
    { Id = "silver_advanced_artillery", Rarity = 3,
        NameKey = "hextech.rune.advanced_artillery.name",
        DescKey = "hextech.rune.advanced_artillery.desc",
        Effect = "upgrade_vanguard_gunship", RequiredFaction = 1,
        RequiresType = "aircraft",
        Icon = "Button_AlliedHarbingerGunship" },
    { Id = "silver_banzai_charge", Rarity = 3,
        NameKey = "hextech.rune.banzai_charge.name",
        DescKey = "hextech.rune.banzai_charge.desc",
        Effect = "upgrade_imperial_warrior", RequiredFaction = 3,
        RequiresType = "infantry",
        Icon = "Button_JapanKamikazeBonzai" },
    { Id = "silver_wheeled_cannon", Rarity = 3,
        NameKey = "hextech.rune.wheeled_cannon.name",
        DescKey = "hextech.rune.wheeled_cannon.desc",
        Effect = "upgrade_rhino_tank", RequiredFaction = 2,
        RequiresType = "vehicle",
        Icon = "Button_SovietHeavyAntiAirVehicleTech2" },
    { Id = "silver_investment", Rarity = 3,
        NameKey = "hextech.rune.investment.name",
        DescKey = "hextech.rune.investment.desc",
        Effect = "investment", Icon = "Button_CelestialRefinery" },
    { Id = "silver_hunt_rhythm", Rarity = 3,
        NameKey = "hextech.rune.hunt_rhythm.name",
        DescKey = "hextech.rune.hunt_rhythm.desc",
        Effect = "hunt_rhythm", NeedsUnitType = true,
        Icon = "Button_CelestialSupportAircraft_Skill" },
    -- ExcludeOnLastFormalRound 使它不会出现在本场最后一次选择里（那时已无下一次）。
    { Id = "silver_prepare_backpack", Rarity = 3,
        NameKey = "hextech.rune.prepare_backpack.name",
        DescKey = "hextech.rune.prepare_backpack.desc",
        Effect = "prepare_backpack", ExcludeOnLastFormalRound = true,
        Icon = "SUA_Unpack" },
    -- 精挑细选：持有后每次符文选择多给一张候选（三选一变四选一，不叠加）。
    { Id = "silver_careful_selection", Rarity = 3,
        NameKey = "hextech.rune.careful_selection.name",
        DescKey = "hextech.rune.careful_selection.desc",
        Effect = "extra_rune_option", ExcludeOnLastFormalRound = true,
        Icon = "Button_PlayerPower_RoboticAssembly" },
    -- 石油佬：石油王（gold_oil_king）的低阶版本，只给 1 个油井。同一个 GrantOilDerricks，
    -- 份数参数不同；可重复（多选几次就是多几个油井），与石油王一致不进 NonRepeatableRuneIds。
    { Id = "silver_oil_tycoon", Rarity = 3,
        NameKey = "hextech.rune.oil_tycoon.name",
        DescKey = "hextech.rune.oil_tycoon.desc",
        Effect = "oil_tycoon", ExcludeOnLastFormalRound = true,
        Icon = "Button_PlayerPower_FreeTrade" },
    { Id = "silver_tulip_mortar", Rarity = 3,
        NameKey = "hextech.rune.tulip_mortar.name",
        DescKey = "hextech.rune.tulip_mortar.desc",
        Effect = "upgrade_v4_tulip", RequiredFaction = 2,
        RequiresType = "vehicle",
        Icon = "Button_SovietHeavyMortarVehicle" },
    -- 这里的 Effect 必须与那两处一致。磁爆坦克的本体是 SovietTeslaTank 变体，图标取回收界面同款。
    { Id = "silver_advanced_tank", Rarity = 3,
        NameKey = "hextech.rune.advanced_tank.name",
        DescKey = "hextech.rune.advanced_tank.desc",
        Effect = "upgrade_sledgehammer_tank", RequiredFaction = 2,
        RequiresType = "vehicle",
        Icon = "Button_SovietTeslaTank_small" },
    -- 「时空裂缝2级」、图标随档位换 ChronoRift2，Id 也跟着改（详见设计文档 §7 当日条目）。
    { Id = "silver_divine_might", Rarity = 3,
        NameKey = "hextech.rune.divine_might.name",
        DescKey = "hextech.rune.divine_might.desc", Effect = "grant_chrono_rift",
        Icon = "Button_PlayerPower_ChronoRift2" },
    -- 协议授予·银·天皇之怒：日本「天皇协议2级」。非日本玩家才抽得到
    { Id = "silver_emperors_rage", Rarity = 3,
        NameKey = "hextech.rune.emperors_rage.name",
        DescKey = "hextech.rune.emperors_rage.desc", Effect = "grant_emperors_rage",
        Icon = "Button_PlayerPower_EmperorRage2" },
    -- 协议授予·银·崩崩炸弹：日本「气球炸弹3级」。
    { Id = "silver_balloon_bomb", Rarity = 3,
        NameKey = "hextech.rune.balloon_bomb.name",
        DescKey = "hextech.rune.balloon_bomb.desc", Effect = "grant_balloon_bomb",
        Icon = "Button_PlayerPower_BalloonAttack3" },
    -- 协议授予·银·羲和阳炎：神州「羲和阳炎2级」。
    { Id = "silver_solar_laser_sweep", Rarity = 3,
        NameKey = "hextech.rune.solar_laser_sweep.name",
        DescKey = "hextech.rune.solar_laser_sweep.desc", Effect = "grant_celestial_laser_sweep",
        Icon = "CelestialSatelliteLaserSweep_Lv2" },
    -- 由黄金降为白银：效果不动，只跟着白银档的权重走。
    { Id = "silver_chicken_soup", Rarity = 3,
        NameKey = "hextech.rune.chicken_soup.name",
        DescKey = "hextech.rune.chicken_soup.desc", Effect = "irradiate_enemy_vehicle",
        -- 目标口径 = 引擎意义上的载具 / 舰船：只要载具、海军还有一个没被禁就能抽到，
        -- 两个都被禁（禁载具 + 禁海同开）才整张不入池。
        RequiresAnyType = { "vehicle", "navy" },
        Icon = "Button_PlayerPower_IrradiateTarget" },
    { Id = "silver_easy_does_it", Rarity = 3,
        NameKey = "hextech.rune.easy_does_it.name",
        DescKey = "hextech.rune.easy_does_it.desc",
        Effect = "easy_does_it", ExcludeOnLastFormalRound = true,
        ExclusiveRuneIds = { prismatic_gambling_addict = true },
        Icon = "AUA_Unpack" },
    { Id = "silver_recycler", Rarity = 3, NameKey = "hextech.rune.recycler.name",
        DescKey = "hextech.rune.recycler.desc", Effect = "recycler",
        Icon = "Button_AlliedSalvageShip" },
    -- 工厂维护（银·K 键技能）：拿钱换 90 秒禁造，可反复用。K 键各自互斥，
    { Id = "silver_factory_maintenance", Rarity = 3,
        NameKey = "hextech.rune.factory_maintenance.name",
        DescKey = "hextech.rune.factory_maintenance.desc",
        Effect = "grant_factory_maintenance",
        ExclusiveRuneIds = { gold_oblivion_bomb = true, gold_los_strike = true,
            prismatic_chrono_raid = true },
        Icon = "Portrait_CelestialForkLiftVehicle" },
    -- 属性！：一次送 4 次锻造器（品质概率沿用基础 50/40/10），可以重复获取、次数叠加。
    -- 2026-12 由 3 次提到 4 次（用户要求）。
    { Id = "silver_forge_draw", Rarity = 3,
        NameKey = "hextech.rune.forge_draw.silver.name",
        DescKey = "hextech.rune.forge_draw.silver.desc",
        Effect = "forge_draw", ForgeDrawCount = 4,
        Icon = g_HextechForgeSilverId },

    -- 黄金
    -- 选到其中一张后本局另外的K键不再入池
    { Id = "gold_oblivion_bomb", Rarity = 2,
        NameKey = "hextech.rune.oblivion_bomb.name",
        DescKey = "hextech.rune.oblivion_bomb.desc", Effect = "grant_oblivion_bomb",
        ExclusiveRuneIds = { gold_los_strike = true, silver_factory_maintenance = true,
            prismatic_chrono_raid = true },
        Icon = "Button_PlayerPower_Telekenetic" },
    -- 视距打击：每回合 +1 次「伊尔信标」部署次数，按 K 放出携带轰炸信标的伊尔攻击机。
    -- 苏联专属（RequiredFaction = 2）：伊尔是苏联机型，别的阵营拿了也放不出对应单位。
    { Id = "gold_los_strike", Rarity = 2,
        NameKey = "hextech.rune.los_strike.name",
        DescKey = "hextech.rune.los_strike.desc", Effect = "grant_il_beacon",
        RequiredFaction = 2,
        ExclusiveRuneIds = { gold_oblivion_bomb = true,
            silver_factory_maintenance = true, prismatic_chrono_raid = true },
        Icon = "Button_SovietAntiGroundAttacker" },
    -- 烧福瑞：只对敌方步兵生效（禁步兵时对面没有步兵，整张下架）。
    { Id = "gold_burn_furry", Rarity = 1,
        NameKey = "hextech.rune.burn_furry.name",
        DescKey = "hextech.rune.burn_furry.desc",
        Effect = "burn_furry", RequiresType = "infantry",
        Icon = "Button_SovietScoutInfantry_small" },
    -- 生异形：与烧福瑞同款回合转化，目标换成敌方载具（禁载具时整张下架）。
    { Id = "gold_spawn_alien", Rarity = 1,
        NameKey = "hextech.rune.spawn_alien.name",
        DescKey = "hextech.rune.spawn_alien.desc",
        Effect = "spawn_alien", RequiresType = "vehicle",
        Icon = "Button_SovietScoutVehicle_small" },
    -- 钓鱼佬：与烧福瑞同款回合转化，目标换成敌方海军（禁海时整张下架）。
    { Id = "gold_angler", Rarity = 1,
        NameKey = "hextech.rune.angler.name",
        DescKey = "hextech.rune.angler.desc",
        Effect = "angler", RequiresType = "navy",
        Icon = "Button_JapanAntiShipAircraft_air" },
    { Id = "prismatic_sit_tight", Rarity = 1,
        NameKey = "hextech.rune.sit_tight.name",
        DescKey = "hextech.rune.sit_tight.desc",
        Effect = "sit_tight", RequiresType = "aircraft",
        Icon = "Button_JapanAntiVehicleInfantryTech3" },
    { Id = "gold_cloudbreaker", Rarity = 2, NameKey = "hextech.rune.cloudbreaker.name",
        DescKey = "hextech.rune.cloudbreaker.desc", Effect = "grant_yaoguang",
        -- 摇光是 UNITLIST 槽 103（飞机段），按纯空军算：禁空军时这张符文不入池。
        RequiresType = "aircraft",
        Icon = "Button_CelestialAdvancedAircraftTech4" },
    -- 将军刽子手（银）：赠一个将军刽子手，可重复；和变形重组器一样第一次正式选择不发。
    { Id = "gold_general_executioner", Rarity = 3,
        NameKey = "hextech.rune.general_executioner.name",
        DescKey = "hextech.rune.general_executioner.desc",
        Effect = "grant_mecha_king", RequiresType = "vehicle",
        ExcludeOnFirstFormalSelection = true,
        Icon = "Button_JapanMechaKing" },
    -- 虎啸六合（金，唯一）：按符文拥有者 UNITLIST 的白虎数量，每回合共享 F 次数。
    { Id = "gold_white_tiger_roar", Rarity = 2,
        NameKey = "hextech.rune.white_tiger_roar.name",
        DescKey = "hextech.rune.white_tiger_roar.desc",
        Effect = "white_tiger_roar", RequiredFaction = 4, RequiresType = "vehicle",
        Icon = "CelestialQuantumBreak" },
    { Id = "gold_oil_king", Rarity = 2, NameKey = "hextech.rune.oil_king.name",
        DescKey = "hextech.rune.oil_king.desc", Effect = "oil_king",
        Icon = "Button_PlayerPower_FreeTrade" },
    { Id = "gold_buy_two_get_one", Rarity = 2, NameKey = "hextech.rune.buy_two_get_one.name",
        DescKey = "hextech.rune.buy_two_get_one.desc", Effect = "buy_two_get_one",
        Icon = "Button_JapanAntiInfantryInfantry" },
    { Id = "gold_starting_funds", Rarity = 2, NameKey = "hextech.rune.starting_funds.name",
        DescKey = "hextech.rune.starting_funds.desc", Effect = "starting_funds",
        Icon = "AUA_Bribe" },
    { Id = "gold_safety", Rarity = 2,
        NameKey = "hextech.rune.safety.name",
        DescKey = "hextech.rune.safety.desc", Effect = "safety",
        Icon = "Button_AlliedAegisLargeDefenseBase" },
    -- 与安全感同类：即时赠送建筑，可重复获取，不占用交易市场的购买名额。
    { Id = "gold_railgun_duel", Rarity = 2,
        NameKey = "hextech.rune.railgun_duel.name",
        DescKey = "hextech.rune.railgun_duel.desc", Effect = "grant_railgun",
        Icon = "Button_CelestialEnergyRailgunBase" },
    -- 白银·安全套 / 白银·大樱井：即时赠送一座防御塔，
    { Id = "silver_safe_suit", Rarity = 3,
        NameKey = "hextech.rune.safe_suit.name",
        DescKey = "hextech.rune.safe_suit.desc", Effect = "grant_shield_tower",
        Icon = "Button_JapanPointShieldControlTower" },
    { Id = "silver_big_sakura_well", Rarity = 3,
        NameKey = "hextech.rune.big_sakura_well.name",
        DescKey = "hextech.rune.big_sakura_well.desc", Effect = "grant_sakura_well",
        Icon = "Button_JapanKamikazeCommandTower" },
    -- 协议授予·银·霜冻地带：盟军「冷冻卫星2级」。
    { Id = "gold_frost_zone", Rarity = 3,
        NameKey = "hextech.rune.frost_zone.name",
        DescKey = "hextech.rune.frost_zone.desc", Effect = "grant_cryo_satellite",
        Icon = "Button_PlayerPower_CryoSatellite2" },
    -- 协议授予·金·八门金锁：神州「八门金锁3级」。
    -- 2026-12 用户要求：**符文**整条下架
    -- 要恢复就把下面这一段和 NonRepeatableRuneIds 里的同名项一起放开。
    -- { Id = "gold_em_suppress", Rarity = 2,
    --     NameKey = "hextech.rune.em_suppress.name",
    --     DescKey = "hextech.rune.em_suppress.desc", Effect = "grant_celestial_em_suppress",
    --     Icon = "CelestialEMSuppressField_Lv3" },
    { Id = "gold_fortified", Rarity = 2, NameKey = "hextech.rune.fortified.name",
        DescKey = "hextech.rune.fortified.desc", Effect = "fortified",
        Icon = "Button_CelestialAntiVehicleInfantry_Skill" },
    { Id = "gold_scope", Rarity = 2, NameKey = "hextech.rune.scope.gold.name",
        DescKey = "hextech.rune.scope.gold.desc", Effect = "range_gold", NeedsUnitType = true,
        Icon = "AUA_Tank_TargetPainter" },
    { Id = "gold_transcendent_evil", Rarity = 2,
        NameKey = "hextech.rune.transcendent_evil.name",
        DescKey = "hextech.rune.transcendent_evil.desc",
        Effect = "transcendent_evil", NeedsUnitType = true,
        Icon = "Button_PlayerPower_EmperorRage3" },
    { Id = "gold_brilliant_lights", Rarity = 2,
        NameKey = "hextech.rune.brilliant_lights.name",
        DescKey = "hextech.rune.brilliant_lights.desc",
        Effect = "brilliant_lights", Icon = "CelestialEngineerDroneSpecialPower" },
    { Id = "gold_quality_transformation", Rarity = 2,
        NameKey = "hextech.rune.quality_transformation.name",
        DescKey = "hextech.rune.quality_transformation.desc",
        Effect = "quality_transformation", UpgradeRarity = 1,
        Icon = "CAAT4_Transform" },
    { Id = "gold_combustion_interest", Rarity = 2,
        NameKey = "hextech.rune.combustion_interest.name",
        DescKey = "hextech.rune.combustion_interest.desc",
        Effect = "combustion_interest", Icon = "Button_PlayerPower_ProductionKickback" },
    -- 死亡触发类：与炽燃利息共用一条死亡转发。
    { Id = "gold_ascension", Rarity = 2,
        NameKey = "hextech.rune.ascension.name",
        DescKey = "hextech.rune.ascension.desc",
        Effect = "ascension", Icon = "JapanAVVT4Heal" },
    { Id = "gold_ragnarok", Rarity = 2,
        NameKey = "hextech.rune.ragnarok.name",
        DescKey = "hextech.rune.ragnarok.desc",
        Effect = "ragnarok", NeedsUnitType = true,
        Icon = "CelestialLightningTroop_Lv2" },
    { Id = "gold_poach", Rarity = 2,
        NameKey = "hextech.rune.poach.name",
        DescKey = "hextech.rune.poach.desc",
        Effect = "poach", Icon = "Portrait_CelestialSaluteGun" },
    { Id = "gold_recombobulator", Rarity = 2,
        NameKey = "hextech.rune.recombobulator.name",
        DescKey = "hextech.rune.recombobulator.desc",
        Effect = "recombobulator_same", ExcludeOnFirstFormalSelection = true,
        Icon = "JUA_Nanotech_Upgrade1" },
    -- 可重复获取：每获得一次就立刻吸取一次。
    { Id = "gold_drain", Rarity = 2,
        NameKey = "hextech.rune.drain.name",
        DescKey = "hextech.rune.drain.desc",
        Effect = "drain", Icon = "Button_PlayerPower_MagneticSingularity" },
    { Id = "gold_soul_interlock", Rarity = 2,
        NameKey = "hextech.rune.soul_interlock.name",
        DescKey = "hextech.rune.soul_interlock.desc",
        Effect = "soul_interlock", NeedsUnitTypePair = true,
        RequireTwoUnitTypes = true,
        Icon = "CelestialQuantumLink" },

    { Id = "gold_ten_pull", Rarity = 1,
        NameKey = "hextech.rune.ten_pull.name",
        DescKey = "hextech.rune.ten_pull.desc",
        Effect = "ten_pull", Icon = "JUA_Archer_Barrage" },
    -- 艾卡西亚的惊喜：盟军三级时空炸弹协议；苏联玩家选到它时同样由钥匙基地解锁。
    { Id = "gold_icathia_surprise", Rarity = 2,
        NameKey = "hextech.rune.icathia_surprise.name",
        DescKey = "hextech.rune.icathia_surprise.desc",
        Effect = "grant_time_bomb", Icon = "Button_PlayerPower_TimeBomb3" },
    -- 属性叠属性：送 6 次锻造器，品质概率 -10 / +5 / +5（白银 40、黄金 45、棱彩 15）。
    { Id = "gold_forge_draw", Rarity = 2,
        NameKey = "hextech.rune.forge_draw.gold.name",
        DescKey = "hextech.rune.forge_draw.gold.desc",
        Effect = "forge_draw", ForgeDrawCount = 6,
        ForgeRarityShift = { -10, 5, 5 },
        Icon = g_HextechForgeGoldId },
    -- 重置！：把「自身 + 当前槽位面板上看得见的符文」按**各自原来的稀有度**
    -- 随机换成新符文（白银换白银、黄金换黄金），整池重掷但品质不变。代价是 2000 的资金门槛。在第2、 3 次正式选择里出现。
    { Id = "gold_reset_runes", Rarity = 2,
        NameKey = "hextech.rune.reset_runes.name",
        DescKey = "hextech.rune.reset_runes.desc", Effect = "reset_runes",
        ExcludeOnFirstFormalSelection = true,
        ExcludeFromFormalSelectionCount = 3,
        RequiresPlayerMoney = 2000,
        Icon = "Button_PlayerPowerAlliedChronoAccelerate" },
    -- 来个好伙计）：之后每次摆符文候选时，随机把其中一张升一阶
    { Id = "gold_rune_tier_lift", Rarity = 2,
        NameKey = "hextech.rune.rune_tier_lift.name",
        DescKey = "hextech.rune.rune_tier_lift.desc", Effect = "rune_tier_lift",
        Icon = "Button_SovietEngineer_small" },
    -- 不计代价：锻造器品质整体升一阶 —— 白银档的概率整份均分给黄金与棱彩，代价是买锻造器不再展开三选一面板，随机直接给一项
    { Id = "gold_forge_no_choice", Rarity = 2,
        NameKey = "hextech.rune.forge_no_choice.name",
        DescKey = "hextech.rune.forge_no_choice.desc", Effect = "forge_no_choice",
        Icon = "SUA_Kirov_Afterburners" },
    -- 报纸壳壳：敌方指定兵种血量 -35%，**可重复获取**（同一兵种再拿一份则再乘一次
    { Id = "gold_newspaper_shell", Rarity = 2,
        NameKey = "hextech.rune.newspaper_shell.name",
        DescKey = "hextech.rune.newspaper_shell.desc", Effect = "newspaper_shell",
        NeedsUnitType = true,
        Icon = "Button_AlliedAntiVehicleVehicleTech1_on" },

    -- 棱彩
    -- 属性叠属性叠属性：送 10 次锻造器，品质概率 -10 / -10 / +20（白银 40、黄金 30、棱彩 30）。
    { Id = "prismatic_forge_draw", Rarity = 1,
        NameKey = "hextech.rune.forge_draw.prismatic.name",
        DescKey = "hextech.rune.forge_draw.prismatic.desc",
        CompactTitleKey = "hextech.rune.forge_draw.prismatic.title",
        Effect = "forge_draw", ForgeDrawCount = 10,
        ForgeRarityShift = { -10, -10, 20 },
        Icon = g_HextechForgePrismaticId },
    -- 虚幻武器：选中后连弹两次单位卡（先底座后炮台），回合开始给场上每个底座补一个隐形炮台。可重复获取。
    { Id = "prismatic_illusory_weapon", Rarity = 1,
        NameKey = "hextech.rune.illusory_weapon.name",
        DescKey = "hextech.rune.illusory_weapon.desc", Effect = "illusory_weapon",
        Icon = "SUA_Tank_LeechBeam" },
    -- 以一当二：与登神/究极生物同一族「随机指向一只可生产单位」的符文（TargetUnitType 见
    { Id = "prismatic_one_equals_two", Rarity = 1,
        NameKey = "hextech.rune.one_equals_two.name",
        DescKey = "hextech.rune.one_equals_two.desc",
        Effect = "one_equals_two", Icon = "CelestialHuntingMissileOff" },
    -- 最后的轻语：同族「敌方兵种」的削甲符文，可重复获取。削的是敌方该兵种的**护甲值**
    { Id = "prismatic_last_whisper", Rarity = 1,
        NameKey = "hextech.rune.last_whisper.name",
        DescKey = "hextech.rune.last_whisper.desc",
        Effect = "last_whisper", NeedsUnitType = true,
        Icon = "CelestialShipAAMissile" },
    { Id = "prismatic_infinite_ammo", Rarity = 1, NameKey = "hextech.rune.infinite_ammo.name",
        DescKey = "hextech.rune.infinite_ammo.desc", Effect = "infinite_ammo", NeedsUnitType = true,
        UnitTypes = { "aircraft" },
        ExcludedFaction = 3,
        Icon = "Button_SovietInterceptorAircraft" },
    { Id = "prismatic_scope", Rarity = 1, NameKey = "hextech.rune.scope.prismatic.name",
        DescKey = "hextech.rune.scope.prismatic.desc", Effect = "range_prismatic", NeedsUnitType = true,
        Icon = "AUA_Tank_TargetPainter" },
    { Id = "prismatic_lethal_tempo", Rarity = 1,
        NameKey = "hextech.rune.lethal_tempo.name",
        DescKey = "hextech.rune.lethal_tempo.desc",
        Effect = "lethal_tempo", Icon = "Portrait_CelestialAntiVehicleVehicleTech3" },
    -- 可重复获取；稀有池与隐性特等奖概率见 10_recombobulator.lua。
    -- ExcludeOnFirstFormalSelection：与金色变形重组器同口径，玩家第一次选择不发（见上条注释）。
    { Id = "prismatic_upgrade_recombobulator", Rarity = 1,
        NameKey = "hextech.rune.upgrade_recombobulator.name",
        DescKey = "hextech.rune.upgrade_recombobulator.desc",
        Effect = "recombobulator_upgrade", ExcludeOnFirstFormalSelection = true,
        Icon = "JUA_Nanotech_Upgrade2" },
    { Id = "prismatic_broadband_jamming", Rarity = 1,
        NameKey = "hextech.rune.broadband_jamming.name",
        DescKey = "hextech.rune.broadband_jamming.desc", Effect = "broadband_jamming",
        NeedsUnitType = true,
        Icon = "Upgrade_AlliedAircraftCarrierDrone" },
    -- 金·超时空突袭：照搬盟军第三个按钮上的「超时空突袭」（同图标同侧脚本），
    -- 做成符文专属的 K 键技能，与按钮完全独立（各算各的冷却、互不影响）。非盟军阵营才能抽到（盟军自己已经有那个按钮）；
    { Id = "prismatic_chrono_raid", Rarity = 2,
        NameKey = "hextech.rune.chrono_raid.name",
        DescKey = "hextech.rune.chrono_raid.desc", Effect = "grant_chrono_raid",
        ExcludedFaction = 1,
        ExclusiveRuneIds = { gold_oblivion_bomb = true, gold_los_strike = true,
            silver_factory_maintenance = true },
        Icon = "AUA_Aegis_Shield" },
    -- 2026-12 实测：光给苏联基地车 key 可能不够（非苏联玩家拿到后没实际降价效果），
    -- 先整条注释掉不上线；要恢复就把下面这一段和 NonRepeatableRuneIds 里的同名项一起放开。
    -- { Id = "prismatic_mass_production", Rarity = 1,
    --     NameKey = "hextech.rune.mass_production.name",
    --     DescKey = "hextech.rune.mass_production.desc", Effect = "grant_mass_production",
    --     ExcludedFaction = 2,
    --     Icon = "Button_PlayerPower_MassProduction" },
    -- 潘多拉魔盒：把**当前槽位**的符文全部替换成随机棱彩符文。
    -- 满足 5000 只是「有机会抽到」，不是「满足就必发」——进池后仍要走随机无放回抽取；
    { Id = "prismatic_pandora_box", Rarity = 1,
        NameKey = "hextech.rune.pandora_box.name",
        DescKey = "hextech.rune.pandora_box.desc", Effect = "pandora_box",
        ExcludeOnFirstFormalSelection = true,
        ExcludeFromFormalSelectionCount = 3,
        RequiresPlayerMoney = 5000,
        Icon = "CelestialMinerUnpack" },
    -- 太空电梯：苏联「磁力卫星3级」协议（协议分档，技能名按 ProtocolEnum 的 Lvl3 档）。
    { Id = "prismatic_space_elevator", Rarity = 1,
        NameKey = "hextech.rune.space_elevator.name",
        DescKey = "hextech.rune.space_elevator.desc",
        Effect = "grant_magnetic_satellite",
        AllowOwnFactionProtocol = true,
        Icon = "Button_PlayerPower_MagneticSatellite3" },
    -- 兵临城下（棱彩 · 可重复 · 不占用交易市场的购买名额）：氪金塔各送一个，埃奎斯护盾发生器送 2 个。
    { Id = "prismatic_city_siege", Rarity = 1,
        NameKey = "hextech.rune.city_siege.name",
        DescKey = "hextech.rune.city_siege.desc",
        Effect = "grant_city_siege_towers",
        Icon = "Portrait_SovietHighTechStructure" },
    { Id = "prismatic_divine_intervention", Rarity = 1,
        NameKey = "hextech.rune.divine_intervention.name",
        DescKey = "hextech.rune.divine_intervention.desc", Effect = "divine_intervention",
        Icon = "Button_PlayerPower_IronCurtain" },
    -- 五雷天罚：2026-10-13 由彩降金（Rarity 1 → 2）。Id 前缀不跟着改（同 gold_ten_pull
    -- 的先例：改稀有度只动 Rarity，Id 一旦改名要连着排除名单与文档一起动，得不偿失）。
    { Id = "prismatic_five_thunder", Rarity = 2,
        NameKey = "hextech.rune.five_thunder.name",
        DescKey = "hextech.rune.five_thunder.desc", Effect = "five_thunder",
        RequiredFaction = 4, Icon = "Button_CelestialPantaOrbitalStrike" },
    { Id = "prismatic_tower_defense_expert", Rarity = 1,
        NameKey = "hextech.rune.tower_defense_expert.name",
        DescKey = "hextech.rune.tower_defense_expert.desc",
        Effect = "tower_defense_expert",
        Icon = "Button_JapanPointShieldControlTower" },
    { Id = "prismatic_ultimate_refresh", Rarity = 1,
        NameKey = "hextech.rune.ultimate_refresh.name",
        DescKey = "hextech.rune.ultimate_refresh.desc",
        Effect = "ultimate_refresh", Icon = "Button_PlayerPower_PointDefenseDrones" },
    { Id = "prismatic_gambling_addict", Rarity = 1,
        NameKey = "hextech.rune.gambling_addict.name",
        DescKey = "hextech.rune.gambling_addict.desc",
        Effect = "gambling_addict", ExclusiveRuneIds = { silver_easy_does_it = true },
        Icon = "Button_PlayerPower_FreeTrade" },
    -- 掷骰狂人（棱彩）：每次单位死亡按 10‰/份 掉落一个锻造器，每回合上限 10 个；掉落只记账，回合开始才开启。
    { Id = "prismatic_dice_maniac", Rarity = 1,
        NameKey = "hextech.rune.dice_maniac.name",
        DescKey = "hextech.rune.dice_maniac.desc",
        Effect = "dice_maniac", Icon = g_HextechForgePrismaticId },
    -- 锻体！（棱彩）：锻造器购买价 ×50%（多份按 (1/2)^份数 叠加），拿到时立刻送 3 个锻造器。
    { Id = "prismatic_body_forging", Rarity = 1,
        NameKey = "hextech.rune.body_forging.name",
        DescKey = "hextech.rune.body_forging.desc",
        Effect = "forge_discount", ForgeGrantCount = 3,
        Icon = "JapanAVVT4Missile" },
    { Id = "prismatic_ultimate_creature", Rarity = 1,
        NameKey = "hextech.rune.ultimate_creature.name",
        DescKey = "hextech.rune.ultimate_creature.desc",
        Effect = "ultimate_creature", Icon = "Button_RedKingOni" },
    { Id = "prismatic_sea_overlord", Rarity = 1,
        NameKey = "hextech.rune.sea_overlord.name",
        DescKey = "hextech.rune.sea_overlord.desc", Effect = "grant_olympus_carrier",
        RequiresSea = true, ExcludeOnFirstFormalSelection = true,
        Icon = "Button_AlliedGaintAircraftCarrier" },
    { Id = "prismatic_dongfeng_express", Rarity = 1,
        NameKey = "hextech.rune.dongfeng_express.name",
        DescKey = "hextech.rune.dongfeng_express.desc",
        Effect = "grant_dongfeng_express", Icon = "Button_CelestialDF41" },
    { Id = "prismatic_war_efficiency", Rarity = 1,
        NameKey = "hextech.rune.war_efficiency.name",
        DescKey = "hextech.rune.war_efficiency.desc",
        Effect = "war_efficiency", NeedsUnitType = true,
        Icon = "Button_CelestialArmybreakerSwordSlash" },
    { Id = "prismatic_time_rift", Rarity = 1,
        NameKey = "hextech.rune.time_rift.name",
        DescKey = "hextech.rune.time_rift.desc",
        Effect = "time_rift", Icon = "Button_PlayerPower_ChronoRift1" },
    { Id = "prismatic_shrink_ray", Rarity = 1,
        NameKey = "hextech.rune.shrink_ray.name",
        DescKey = "hextech.rune.shrink_ray.desc",
        Effect = "shrink_ray", ExcludeInShrinkMode = true,
        Icon = "AUA_Shrink_Beam" },
    { Id = "prismatic_goliath", Rarity = 1,
        NameKey = "hextech.rune.goliath.name",
        DescKey = "hextech.rune.goliath.desc",
        Effect = "goliath", NeedsUnitType = true,
        Icon = "Button_CelestialAntiVehicleVehicleTech4" },
    { Id = "prismatic_back_to_basics", Rarity = 1,
        NameKey = "hextech.rune.back_to_basics.name",
        DescKey = "hextech.rune.back_to_basics.desc",
        Effect = "back_to_basics", NeedsUnitType = true,
        ExcludeOnFirstFormalSelection = true,
        Icon = "SUA_Twinblade_Evacuate" },
    -- 等价交换：兵种1 受益、兵种2 受损。两个兵种在生成候选那一刻一次性随机定好
    -- 持有判定按基础 Id（GetRuneOwnershipId），不按兵种对，避免靠重随叠着拿多份。
    { Id = "prismatic_equivalent_exchange", Rarity = 1,
        NameKey = "hextech.rune.equivalent_exchange.name",
        DescKey = "hextech.rune.equivalent_exchange.desc",
        Effect = "equivalent_exchange", NeedsUnitTypePair = true,
        Icon = "Button_PlayerPower_ChronoSwap" },
    { Id = "prismatic_radiant_bliss", Rarity = 2,
        NameKey = "hextech.rune.radiant_bliss.name",
        DescKey = "hextech.rune.radiant_bliss.desc",
        Effect = "grant_desolator_bomb", Icon = "Button_PlayerPower_DesolatorBomb3" },
    -- 兵种被禁时 GetRuneCandidateUnitTypes 自动把该版本去掉，不需要另写 RequiresType。
    { Id = "gold_at_field", Rarity = 2,
        NameKey = "hextech.rune.at_field.name",
        DescKey = "hextech.rune.at_field.desc",
        Effect = "at_field", NeedsUnitType = true,
        UnitTypes = { "vehicle", "navy" },
        Icon = "Button_JapanNanoSustainingForceField" },
    -- 万象天引：苏联磁力奇点协议，同款钥匙基地解锁。2026-10-24 由彩降金（Id 前缀不跟着改）。
    { Id = "prismatic_myriad_pull", Rarity = 2,
        NameKey = "hextech.rune.myriad_pull.name",
        DescKey = "hextech.rune.myriad_pull.desc",
        Effect = "grant_magnetic_singularity", Icon = "Button_PlayerPower_MagneticSingularity" },
    { Id = "gold_free_trade", Rarity = 2,
        NameKey = "hextech.rune.free_trade.name",
        DescKey = "hextech.rune.free_trade.desc",
        Effect = "grant_free_trade", ExcludedFaction = 1,
        Icon = "SUA_Harvester_NormalMode" },
    -- 落墨（银）：协议点 + 协议层数。可重复 —— 每多一份就再 +1 点、再往下开一层，
    { Id = "silver_ink_drop", Rarity = 3,
        NameKey = "hextech.rune.ink_drop.name",
        DescKey = "hextech.rune.ink_drop.desc",
        Effect = "protocol_point_ink",
        Icon = "Button_CelestialCore" },
    -- 一言九鼎（棱彩）：+9 协议点、解锁 5 层协议。不可重复，见 NonRepeatableRuneIds。
    { Id = "prismatic_nine_words", Rarity = 1,
        NameKey = "hextech.rune.nine_words.name",
        DescKey = "hextech.rune.nine_words.desc",
        Effect = "protocol_point_nine",
        Icon = "Button_CelestialTechStructure" },
    -- ===== 护甲类=====
    -- 玩家侧只认「护甲值」，换算成 ARMOR 的公式在 18_basics_exchange.lua（GetArmorReduction）：
    -- 三张都可重复：多份直接在护甲值上加算，边际效益递减，永远堆不到 100%。
    { Id = "silver_chain_mail", Rarity = 3,
        NameKey = "hextech.rune.chain_mail.name",
        DescKey = "hextech.rune.chain_mail.desc",
        Effect = "armor_light", NeedsUnitType = true,
        Icon = "CelestialArmorBreakerToggleATGUN" },
    { Id = "gold_iron_armor", Rarity = 2,
        NameKey = "hextech.rune.iron_armor.name",
        DescKey = "hextech.rune.iron_armor.desc",
        Effect = "armor_heavy", NeedsUnitType = true,
        Icon = "SovietCompositeArmorUpgrade" },
    { Id = "prismatic_golden_scale", Rarity = 1,
        NameKey = "hextech.rune.golden_scale.name",
        DescKey = "hextech.rune.golden_scale.desc",
        Effect = "armor_prismatic", NeedsUnitType = true,
        Icon = "Button_CelestialWarship" },
    -- 装甲冲击（黄金）：护甲族的一员，给 25 点护甲，另外把这份护甲的护甲值 1:1 折成伤害——
    -- 换算在 18_basics_exchange.lua 的 ApplyArmorToAssignment 里，和 ARMOR 一起挂。
    { Id = "armor_shock", Rarity = 2,
        NameKey = "hextech.rune.armor_shock.name",
        DescKey = "hextech.rune.armor_shock.desc",
        Effect = "armor_shock", NeedsUnitType = true,
        Icon = "JUA_Kagami_Armor" },
    -- 泰坦的坚决（棱彩）：全兵种护甲。
    -- 护甲点数对每个兵种各算一次（GetPlayerAllTypeArmorPoints），不会漏也不会双算。
    { Id = "titan_resolve", Rarity = 1,
        NameKey = "hextech.rune.titan_resolve.name",
        DescKey = "hextech.rune.titan_resolve.desc",
        Effect = "titan_resolve",
        Icon = "AUA_Destroyer_BlackHoleArmor" },
    -- 秒速五厘米（棱彩）：帝国专属，樱花回天雷整体替换为鬼樱特攻机。
    { Id = "silver_five_centimeters", Rarity = 1,
        NameKey = "hextech.rune.five_centimeters.name",
        DescKey = "hextech.rune.five_centimeters.desc",
        Effect = "upgrade_sakura_rocket", RequiredFaction = 3,
        RequiresType = "aircraft",
        ExcludeOnFirstFormalSelection = true,
        Icon = "Portrait_JapanInterceptorAircraft_air" },
}

-- 只有列在这里的基础符文，才会在玩家持有后永久从该玩家后续候选池排除。
-- 同一轮三选一仍由 PickThreeRunes 的无放回抽取保证互不重复。
HextechRune.NonRepeatableRuneIds = {
    silver_export_domestic = true,
    silver_dual_purpose = true,
    silver_dragon_breathe = true,
    silver_advanced_artillery = true,
    silver_banzai_charge = true,
    -- 花来！：重复持有只是把同一个替换再做一遍，入池替换按持有与否判定，天然无叠加。
    silver_tulip_mortar = true,
    -- 先进坦克：同属替换型，第二份不产生任何额外效果。
    silver_advanced_tank = true,
    -- 秒速五厘米：同属替换型，第二份不产生任何额外效果。
    silver_five_centimeters = true,
    -- 轮式大炮：同属替换型，第二份不产生任何额外效果。
    silver_wheeled_cannon = true,
    -- 准备背包：每人一份升阶机会；第二份在「下一次已是本场最后一次」时也无从兑现。
    silver_prepare_backpack = true,
    -- 精挑细选：每人一份；两份会把四选一叠成五选一，一次选择看得太多反而失去取舍。
    silver_careful_selection = true,
    -- 顺手的事：每人一份；两份会把「下一次多拿一张」叠在同一处，整局张数还会顶到 6。
    silver_easy_does_it = true,
    -- 工厂维护：技能本身可反复用，第二份只是同一套 K 键技能，没有额外作用。
    silver_factory_maintenance = true,
    -- 战斗要塞：合兵规则只有一套，第二份不再提供任何额外合成，故唯一。
    silver_battle_fortress = true,
    -- 元神互锁：同步组只有一组，第二份没有额外作用，故唯一。
    gold_soul_interlock = true,
    gold_white_tiger_roar = true,
    -- 烧福瑞：队友各持一份按 25/50/75% 叠加，同一名玩家第二份不再加档。
    gold_burn_furry = true,
    -- 生异形 / 钓鱼佬 / 火箭飞行兵（原樱落）：与烧福瑞同口径，队友各持一份按 25/50/75% 叠加，第二份不再加档。
    gold_spawn_alien = true,
    gold_angler = true,
    prismatic_sit_tight = true,
    -- 百虎上将：改成「名下全部步兵」后不再按份数给名额，第二份没有任何额外作用。
    silver_five_tiger_generals = true,
    gold_fortified = true,
    gold_transcendent_evil = true,
    -- 破烂王
    silver_recycler = true,
    silver_divine_might = true,
    -- 全频段阻塞干扰已改成四兵种版本，可重复获取（同一兵种重复拿则叠加削程），故不列入排除。
    prismatic_divine_intervention = true,
    prismatic_infinite_ammo = true,
    gold_combustion_interest = true,
    prismatic_tower_defense_expert = true,
    prismatic_gambling_addict = true,
    prismatic_ultimate_creature = true,
    prismatic_five_thunder = true,
    prismatic_dongfeng_express = true,
    gold_ascension = true,
    gold_ragnarok = true,
    -- 挖角：每人唯一，多份等于每回合多拿单位，故列入排除名单。
    gold_poach = true,
    -- 致命节奏：每人唯一，本方全体单位同吃一份修正器，重复没有意义。
    prismatic_lethal_tempo = true,
    -- 回归基本功：整体改写 T1~T4 的强度榜，多份只会让 T3/T4 被压得更狠，故唯一。
    prismatic_back_to_basics = true,
    -- 等价交换：一份就已经把两个兵种分别推到极端，重复只会放大两极分化，故唯一。
    prismatic_equivalent_exchange = true,
    -- 以战养战改为玩家独立且可重复获取：多份只叠加在自己的单位上，故不列入排除。
    prismatic_time_rift = true,
    prismatic_shrink_ray = true,
    -- 狩猎律动：每个兵种各限一份（带兵种，判重键是 Id:兵种；同一兵种重复等于每次死亡多治一只）。
    silver_hunt_rhythm = true,
    -- 享辐 / 万象天引 / 艾卡西亚的惊喜 / 自由贸易：协议授予类，重复授予只会互相重置冷却。
    prismatic_radiant_bliss = true,
    prismatic_myriad_pull = true,
    -- 太空电梯：同为协议授予类，第二份只会把磁力卫星的冷却重置回 0。
    prismatic_space_elevator = true,
    gold_icathia_surprise = true,
    gold_free_trade = true,
    -- 其余协议符文同口径：第二份不产生新能力，只会把同一个技能冷却清零。
    gold_frost_zone = true,
    silver_emperors_rage = true,
    silver_balloon_bomb = true,
    -- 八门金锁：符文已整条注释下架，这里跟着一起注释；恢复时两处一起放开。
    -- gold_em_suppress = true,
    silver_solar_laser_sweep = true,
    -- AT立场：兵种版按 OwnershipId 判重（Id:UnitType），载具与舰船各自独立占位。
    gold_at_field = true,
    -- 一言九鼎：+9 协议点、开 5 层协议，多份等于把协议树直接买空，故唯一。
    prismatic_nine_words = true,
    -- 潘多拉魔盒：整槽符文一次性换成随机棱彩，第二份再换一次等于白送整池，故唯一。
    prismatic_pandora_box = true,
    -- 超时空突袭：一套 K 键技能 + 一份冷却，第二份没有任何额外作用，故唯一。
    prismatic_chrono_raid = true,
    -- 掷骰狂人：概率按份数叠加，正常抽取只该给一份（继承仍可能叠到 2~4 份，见 A.115.1）。
    prismatic_dice_maniac = true,
    -- 锻体：价格折扣按 (1/2)^份数 叠，同样只该给一份。
    prismatic_body_forging = true,
    -- 重置！：整槽符文一次性全体重掷，第二份只在原地多掷一次，等于白送一轮，故唯一。
    gold_reset_runes = true,
    -- 来个好伙计：不消耗次数、永久生效，第二份没有任何额外作用，故唯一。
    gold_rune_tier_lift = true,
    -- 不计代价：白银概率已经归零，第二份无从再扣，故唯一。
    gold_forge_no_choice = true,
    -- 大生产：协议解锁类（同上面那批协议符文），第二份只会把科技锁再解一次。
    -- prismatic_mass_production = true,   -- 与池条目一起暂不启用（实测可能不光需要苏联基地车 key）
    -- prismatic_tesla_air_assault = true, -- 磁暴突袭符文：暂不启用
}

-- 登神与究极生物的目标黑名单。
-- 买二送一不受影响，仍然可以圈它们。强化形态今天就没有卡池索引、进不了候选
HextechRune.RuneTargetExcludedTypes = {
    AlliedBomberAircraft = true,                    -- 世纪轰炸机
    AlliedAntiStructureBomberAircraft = true,       -- 世纪轰炸机（对建筑）
    AlliedAntiStructureBomberAircraft_Enhanced = true,
    AlliedAntiGroundAircraft = true,                -- 维护者轰炸机
    AlliedChronoBeacon_Vindicator = true,           -- 维护者轰炸机（信标形态，防御性条目）
    SovietAntiGroundAttacker = true,                -- 伊尔攻击机
    SovietAntiGroundAttacker_Enhanced = true,
    CelestialBomberAircraft = true,                 -- 金乌轰炸机
    CelestialBomberAircraft_Enhanced = true,
    AlliedScoutInfantry = true,                     -- 将军犬
    SovietScoutInfantry = true,                     -- 熊
    SovietScoutVehicle = true,                      -- 恐怖机器人
    JapanScoutInfantry = true,                      -- 爆裂机器人（蜻蜓）
    CelestialScoutDrone = true,                     -- 天眼哨机
    AlliedAntiVehicleVehicleTech1 = true,           -- 守护者坦克
    AlliedAntiVehicleVehicleTech1_Enhanced = true,
    JapanInterceptorAircraft = true,                -- 樱花回天雷
    JapanSakuraAttackRocket = true,                 -- 鬼樱特攻机
    AlliedAntiNavalScout = true,                    -- 海豚
}

-- 指定单位型符文的「同族」表：家族里的模板在玩家认知上是同一个单位。
HextechRune.RuneTargetFamilies = {
    AlliedAntiInfantryVehicle = "acv",
    AlliedAntiInfantryVehicle_Ground = "acv",
    AlliedAntiInfantryVehicle_Transport = "acv",
}
-- 家族卡面显示用的模板名（登神不区分形态，只显示本体名字，不带「陆军/海军」前缀）。
HextechRune.RuneTargetFamilyDisplay = { acv = "AlliedAntiInfantryVehicle" }

-- 该兵种槽所属的家族名；不在家族里返回 nil。
function HextechRune:GetRuneTargetFamilyName(unitIndex)
    if unitIndex == nil or UNITLIST == nil then
        return nil
    end
    -- 本引擎对 nil 键查表会直接抛错，槽位越界。
    local unitType = UNITLIST[unitIndex]
    if unitType == nil then
        return nil
    end
    local family = self.RuneTargetFamilies
    if family == nil then
        return nil
    end
    return family[unitType]
end

-- 「指定单位型」的比较口径：同一个槽、或同族不同槽，都算命中。
function HextechRune:IsSameRuneTarget(unitIndex, targetUnitIndex)
    if unitIndex == nil or targetUnitIndex == nil then
        return false
    end
    if unitIndex == targetUnitIndex then
        return true
    end
    local mine = self:GetRuneTargetFamilyName(unitIndex)
    if mine == nil then
        return false
    end
    return mine == self:GetRuneTargetFamilyName(targetUnitIndex)
end

-- 目标命中的全部兵种槽：单槽返回 1 个，家族返回家族内全部槽。
function HextechRune:GetRuneTargetUnitIndexes(targetUnitIndex)
    local result = {}
    if targetUnitIndex == nil or UNITLIST == nil then
        return result
    end
    tinsert(result, targetUnitIndex)
    local family = self.RuneTargetFamilies
    local familyName = self:GetRuneTargetFamilyName(targetUnitIndex)
    if familyName == nil or family == nil then
        return result
    end
    for unitIndex = 1, getn(UNITLIST), 1 do
        if unitIndex ~= targetUnitIndex
            and family[UNITLIST[unitIndex]] == familyName then
            tinsert(result, unitIndex)
        end
    end
    return result
end

HextechRune.PlayerOwnedRunes = HextechRune.PlayerOwnedRunes or {}
HextechRune.PlayerOwnedRuneIds = HextechRune.PlayerOwnedRuneIds or {}
HextechRune.PlayerOwnedRuneCounts = HextechRune.PlayerOwnedRuneCounts or {}
HextechRune.PlayerOptions = HextechRune.PlayerOptions or {}
-- 槽位展示数据：玩家退出后，槽位保留原符文，但名字换成继承者。
HextechRune.PlayerSlotOwnedRunes = HextechRune.PlayerSlotOwnedRunes or {}
HextechRune.PlayerSlotOwnedRuneIds = HextechRune.PlayerSlotOwnedRuneIds or {}
HextechRune.PlayerSlotOwner = HextechRune.PlayerSlotOwner or {}
HextechRune.CurrentGrantSlot = HextechRune.CurrentGrantSlot or {}
HextechRune.SlotFormalSelectionCount = HextechRune.SlotFormalSelectionCount or {}

function HextechRune:EnsurePlayerRuneState(playerIndex)
    if self.PlayerOwnedRunes[playerIndex] == nil then
        self.PlayerOwnedRunes[playerIndex] = {}
    end
    if self.PlayerOwnedRuneIds[playerIndex] == nil then
        self.PlayerOwnedRuneIds[playerIndex] = {}
    end
    if self.PlayerOwnedRuneCounts[playerIndex] == nil then
        self.PlayerOwnedRuneCounts[playerIndex] = {}
    end
end

-- 槽位初始为空；所有符文都通过 AddOwnedRune 同时写入聚合表与槽位展示表。
function HextechRune:EnsureRuneSlotState(slotIndex)
    if slotIndex == nil then
        return
    end
    if self.PlayerSlotOwner[slotIndex] == nil then
        self.PlayerSlotOwner[slotIndex] = slotIndex
    end
    if self.PlayerSlotOwnedRunes[slotIndex] == nil then
        self.PlayerSlotOwnedRunes[slotIndex] = {}
        self.PlayerSlotOwnedRuneIds[slotIndex] = {}
    end
end

function HextechRune:CopyRuneForCandidate(rune, unitType)
    return {
        Id = rune.Id,
        Rarity = rune.Rarity,
        NameKey = rune.NameKey,
        DescKey = rune.DescKey,
        Effect = rune.Effect,
        UnitType = unitType,
        -- 等价交换的第二个兵种（受损方）；其余符文为 nil。
        UnitType2 = rune.UnitType2,
        Icon = rune.Icon,
        TargetUnitType = rune.TargetUnitType,
        TargetUnitIndex = rune.TargetUnitIndex,
        TargetUnitName = rune.TargetUnitName,
        RequiresSea = rune.RequiresSea,
        -- 候选只用于展示与判重，兵种约束是在 BuildFilteredPool 里按**原始符文**判的；
        -- 一并带上只为让候选与定义保持一致（海军的旧写法 RequiresSea 同样如此）。
        RequiresType = rune.RequiresType,
        RequiresAnyType = rune.RequiresAnyType,
        RequiredFaction = rune.RequiredFaction,
        ExcludedFaction = rune.ExcludedFaction,
        UpgradeRarity = rune.UpgradeRarity,
        -- 互斥名单必须跟着候选一起走：02_event.lua 的点击兜底是拿**候选**去判的，
        ExclusiveRuneIds = rune.ExclusiveRuneIds,
        -- 送锻造器的三张符文（属性！/ 属性叠属性 / 属性叠属性叠属性）：这三个字段必须跟着候选一起走 （见附录 A.109）。
        ForgeDrawCount = rune.ForgeDrawCount,
        ForgeRarityShift = rune.ForgeRarityShift,
        CompactTitleKey = rune.CompactTitleKey,
    }
end

function HextechRune:BuildBuyTwoGetOneTargetFilter()
    if self.BuyTwoGetOneProducibleTypes ~= nil then
        return self.BuyTwoGetOneProducibleTypes, self.BuyTwoGetOneAliasOnlyTypes
    end
    local producible = {}
    local producibleCount = 0
    if g_PureDrawBuildableUnitPool ~= nil then
        for tier = 1, 4, 1 do
            local tierPool = g_PureDrawBuildableUnitPool[tier]
            if tierPool ~= nil then
                for i = 1, getn(tierPool), 1 do
                    local unitType = tierPool[i].Type
                    if unitType ~= nil and producible[unitType] == nil then
                        producible[unitType] = true
                        producibleCount = producibleCount + 1
                    end
                end
            end
        end
    end
    if producibleCount == 0 then
        -- 生产池尚未加载或数据缺失：不缓存、不启用白名单，退回原有行为，
        -- 避免把整个候选池清空导致“买二送一”从三选一里消失。
        return nil, nil
    end
    local aliasOnly = {}
    if g_PureDrawProductionAliases ~= nil then
        for baseType, aliases in g_PureDrawProductionAliases do
            for i = 1, getn(aliases), 1 do
                local alias = aliases[i]
                if alias ~= nil and producible[alias] == nil then
                    aliasOnly[alias] = true
                end
            end
        end
    end
    self.BuyTwoGetOneProducibleTypes = producible
    self.BuyTwoGetOneAliasOnlyTypes = aliasOnly
    return producible, aliasOnly
end

-- 玩家已持有的“买二送一”指定的单位类型。“买二送一”本身可重复选择，
-- 但同一玩家的两个买二送一不能圈同一个单位，否则等于把同一份进度叠了两遍。
function HextechRune:GetOwnedBuyTwoGetOneTargetTypes(playerIndex)
    self:EnsurePlayerRuneState(playerIndex)
    local owned = self.PlayerOwnedRunes[playerIndex]
    local result = {}
    for i = 1, getn(owned), 1 do
        local rune = owned[i]
        if rune.Effect == "buy_two_get_one" and rune.TargetUnitType ~= nil then
            result[rune.TargetUnitType] = true
        end
    end
    return result
end

-- 按效果统计玩家当前持有的符文张数。摇光池上限用「持有几张穿云定海（grant_yaoguang）」加席位，
function HextechRune:GetOwnedRuneCountByEffect(playerIndex, effect)
    if playerIndex == nil or effect == nil then
        return 0
    end
    if self.EnsurePlayerRuneState ~= nil then
        self:EnsurePlayerRuneState(playerIndex)
    end
    local owned = self.PlayerOwnedRunes[playerIndex]
    if owned == nil then
        return 0
    end
    local count = 0
    for i = 1, getn(owned), 1 do
        if owned[i] ~= nil and owned[i].Effect == effect then
            count = count + 1
        end
    end
    return count
end

function HextechRune:GetReplacementTargetFilter(playerIndex)
    self:EnsurePlayerRuneState(playerIndex)
    local blocked = {}
    local ownedReplacement = {}
    for i = 1, getn(self.UnitReplacementRunes), 1 do
        local entry = self.UnitReplacementRunes[i]
        if self.PlayerOwnedRuneIds[playerIndex][entry.RuneId] then
            blocked[entry.SourceType] = true
            ownedReplacement[entry.ReplacementType] = true
        else
            blocked[entry.ReplacementType] = true
        end
    end
    return blocked, ownedReplacement
end

-- 单位名 → 池槽位的安全查表：全局表可能尚未初始化，键也可能为 nil，而本引擎不接受 nil 键。
function HextechRune:LookupUnitPoolIndex(unitType)
    if g_UnitNameToUnitIndex == nil or unitType == nil then
        return nil
    end
    return g_UnitNameToUnitIndex[unitType]
end

function HextechRune:GetReplacementTargetName(playerIndex, unitType)
    local info = self:FindAscensionUnitInfo(playerIndex, unitType)
    if info ~= nil and info.Name ~= nil then
        return info.Name
    end
    return self:PickUltimateCreatureDisplayName(unitType)
end

function HextechRune:RemapReplacedRuneTargets(playerIndex)
    self:EnsurePlayerRuneState(playerIndex)
    -- 本引擎（RA3LuaBridge 方言）对 nil 键查表会直接抛「table index is nil」，不像 PC 版 Lua 4.0 那样
    -- 安静返回 nil；所以下面所有「可能为 nil 的变量当键」的地方都必须先判空（否则一拿替换型符文就报错）。
    local replacements = self.UnitReplacementRunes
    if replacements == nil then
        return
    end
    local mapped = {}
    for i = 1, getn(replacements), 1 do
        local entry = replacements[i]
        if entry ~= nil and entry.SourceType ~= nil
            and self.PlayerOwnedRuneIds[playerIndex][entry.RuneId] ~= nil then
            mapped[entry.SourceType] = entry
        end
    end
    local owned = self.PlayerOwnedRunes[playerIndex]
    if owned == nil then
        return
    end
    for i = 1, getn(owned), 1 do
        local rune = owned[i]
        if rune ~= nil then
            -- 只有指定单位型（登神 / 买二送一 / 究极生物）才有 TargetUnitType，其余全是 nil。
            local targetType = rune.TargetUnitType
            if targetType ~= nil then
                local entry = mapped[targetType]
                if entry ~= nil and (rune.Effect == "ascension"
                    or rune.Effect == "buy_two_get_one") then
                    rune.TargetUnitType = entry.ReplacementType
                    rune.TargetUnitIndex = self:LookupUnitPoolIndex(entry.ReplacementType)
                        or rune.TargetUnitIndex
                    rune.TargetUnitName = self:GetReplacementTargetName(playerIndex,
                        entry.ReplacementType)
                end
            end
        end
    end
    local states = nil
    if g_HextechBuyTwoGetOne ~= nil then
        states = g_HextechBuyTwoGetOne[playerIndex]
    end
    if states == nil then
        return
    end
    for i = 1, getn(states), 1 do
        local state = states[i]
        if state ~= nil and state.UnitType ~= nil then
            local entry = mapped[state.UnitType]
            if entry ~= nil and entry.ReplacementType ~= nil then
                state.UnitType = entry.ReplacementType
                state.UnitIndex = self:LookupUnitPoolIndex(entry.ReplacementType)
                    or state.UnitIndex
                state.UnitName = self:GetReplacementTargetName(playerIndex,
                    entry.ReplacementType)
            end
        end
    end
end

function HextechRune:PickBuyTwoGetOneTarget(playerIndex, excluded, ownedReplacement)
    if g_PlayerSide == nil or g_RecycleBtnsMapByFaction == nil
        or g_UnitNameToUnitIndex == nil then
        return nil
    end
    local faction = g_PlayerSide[playerIndex]
    local factionPool = g_RecycleBtnsMapByFaction[faction]
    if factionPool == nil then
        return nil
    end
    local producible, aliasOnly = self:BuildBuyTwoGetOneTargetFilter()
    local candidates = self:CollectBuyTwoGetOneCandidates(factionPool, producible, aliasOnly,
        excluded, ownedReplacement)
    if getn(candidates) == 0 and producible ~= nil then
        -- 保证符文仍然出现在三选一里（宁可目标偏弱，也不要整张符文消失）。
        candidates = self:CollectBuyTwoGetOneCandidates(factionPool, nil, nil, excluded,
            ownedReplacement)
    end
    if getn(candidates) == 0 then
        return nil
    end
    return candidates[self:RandomIndex(getn(candidates))]
end

function HextechRune:BuildLockedTargetUnitTypes()
    if self.LockedTargetUnitTypes ~= nil then
        return self.LockedTargetUnitTypes
    end
    local locked = {}
    if g_PureDrawBuildableUnitPool ~= nil then
        for tier = 1, 4, 1 do
            local tierPool = g_PureDrawBuildableUnitPool[tier]
            if tierPool ~= nil then
                for i = 1, getn(tierPool), 1 do
                    local info = tierPool[i]
                    if info.LockPlayerProduction then
                        locked[info.Type] = true
                        local aliases = nil
                        if g_PureDrawProductionAliases ~= nil then
                            aliases = g_PureDrawProductionAliases[info.Type]
                        end
                        if aliases ~= nil then
                            for aliasIndex = 1, getn(aliases), 1 do
                                locked[aliases[aliasIndex]] = true
                            end
                        end
                    end
                end
            end
        end
    end
    self.LockedTargetUnitTypes = locked
    if g_PureDrawBuildableUnitPool == nil then
        -- 生产池还没加载，这次的结果不作数，留给下次重新构建。
        self.LockedTargetUnitTypes = nil
    end
    return locked
end

-- 汇总自身阵营四类回收表里“可计数 + 可生产”的单位，并按单位类型去重。
-- ownedReplacement 放行玩家已持有替换符文的那只升级形态（它不在抽卡池里）。
function HextechRune:CollectBuyTwoGetOneCandidates(factionPool, producible, aliasOnly,
    excluded, ownedReplacement)
    local locked = self:BuildLockedTargetUnitTypes()
    local seen = {}
    local candidates = {}
    for category = 1, 4, 1 do
        if BanModeRecycleCategoryEnabled(category) == 1 then
            local units = factionPool[category]
            if units ~= nil then
                for i = 1, getn(units), 1 do
                    local info = units[i]
                    local countType = info.CountType or info.Type
                    local unitIndex = g_UnitNameToUnitIndex[countType]
                    local allowed = producible == nil
                        or (producible[countType] == true and aliasOnly[countType] == nil)
                        or (ownedReplacement ~= nil and ownedReplacement[countType] == true)
                    if unitIndex ~= nil and info.ExcludedFromBonusPool ~= true
                        and allowed and locked[countType] == nil
                        and seen[countType] == nil
                        and (excluded == nil or excluded[countType] == nil) then
                        seen[countType] = true
                        tinsert(candidates, {
                            Type = countType,
                            UnitIndex = unitIndex,
                            Name = info.Name or Localization.ObjectsTranslate(countType),
                        })
                    end
                end
            end
        end
    end
    return candidates
end

-- ignoreFaction：跳过全部阵营判定。正式流程一律传 nil（照常判定），只有开发测试事件
-- （见 analysis/自走棋海克斯系统/hextech_dev_test_backup.md）按原样贴回时才会传 true。
function HextechRune:IsRuneFactionAvailable(playerIndex, rune, ignoreFaction)
    if ignoreFaction then
        return true
    end
    local faction = nil
    if g_PlayerSide ~= nil then
        faction = g_PlayerSide[playerIndex]
    end
    -- 协议类符文不给「自己阵营的协议」：协议归属读 16_cryo_satellite.lua 的
    -- ProtocolGrants[rune.Effect].Faction，新增协议符文只改那张表就自动生效。
    if faction ~= nil and rune.Effect ~= nil and self.ProtocolGrants ~= nil then
        local grant = self.ProtocolGrants[rune.Effect]
        if grant ~= nil and grant.Faction == faction
            and not rune.AllowOwnFactionProtocol then
            return false
        end
    end
    if faction ~= nil and rune.ExcludedFaction ~= nil
        and faction == rune.ExcludedFaction then
        return false
    end
    if rune.RequiredFaction == nil then
        return true
    end
    return faction ~= nil and faction == rune.RequiredFaction
end

function HextechRune:CreateRuneCandidateForPlayer(playerIndex, rune, unitType,
        ignoreFaction)
    if not self:IsRuneFactionAvailable(playerIndex, rune, ignoreFaction) then
        return nil
    end
    local candidate = self:CopyRuneForCandidate(rune, unitType)
    if rune.NeedsUnitTypePair then
        -- 等价交换：候选生成这一刻一次性抽定「受益兵种 + 受损兵种」，两者必然不同；
        -- 禁海配置下 GetRuneCandidateUnitTypes 已经把海军去掉，所以禁海时只在三种兵种里抽。
        local types = self:GetRuneCandidateUnitTypes(playerIndex, rune)
        if getn(types) < 2 then
            return nil
        end
        local buffIndex = self:RandomIndex(getn(types))
        -- 受损兵种在「去掉受益兵种后的 n-1 个」里抽，保证两个兵种不会撞在一起。
        local debuffIndex = self:RandomIndex(getn(types) - 1)
        if debuffIndex >= buffIndex then
            debuffIndex = debuffIndex + 1
        end
        candidate.UnitType = types[buffIndex]
        candidate.UnitType2 = types[debuffIndex]
    end
    -- 以一当二（2026-12 改）：不再在摇卡这一刻随机圈单位，改成选中后弹单位卡让玩家自己挑
    if candidate.Effect == "buy_two_get_one" or candidate.Effect == "ascension"
        or candidate.Effect == "ultimate_creature" then
        -- 替换型符文的双向排除：未持有的升级形态造不出来，持有的原形态不再入池。
        local excluded, ownedReplacement = self:GetReplacementTargetFilter(playerIndex)
        -- “买二送一”可重复选择，但同一个玩家的两个买二送一不能圈同一个单位；
        -- 登神不做这项排除，允许与买二送一指向同一个单位。
        if candidate.Effect == "buy_two_get_one" then
            local ownedTargets = self:GetOwnedBuyTwoGetOneTargetTypes(playerIndex)
            for targetType, owned in ownedTargets do
                excluded[targetType] = true
            end
        end
        -- 登神 / 究极生物额外剔掉策划裁决不圈的单位（买二送一不受影响）。
        if candidate.Effect == "ascension" or candidate.Effect == "ultimate_creature" then
            for unitType, banned in self.RuneTargetExcludedTypes do
                excluded[unitType] = true
            end
        end
        -- 究极生物的目标不走阵营回收表，改用策划表 T3/T4 的独立名单，且不分阵营；
        -- 买二送一同口径：走本阵营的回收表（= 玩家可生产的单位）。
        local target
        if candidate.Effect == "ultimate_creature" then
            target = self:PickUltimateCreatureTarget(excluded)
        else
            target = self:PickBuyTwoGetOneTarget(playerIndex, excluded, ownedReplacement)
        end
        if target == nil then
            return nil
        end
        candidate.TargetUnitType = target.Type
        candidate.TargetUnitIndex = target.UnitIndex
        candidate.TargetUnitName = target.Name
        -- 登神不区分同族形态（ACV 陆军/海军）：卡面只显示家族本体名字，不带形态前缀。
        if candidate.Effect == "ascension" then
            local familyName = self:GetRuneTargetFamilyName(target.UnitIndex)
            local displayType = nil
            if familyName ~= nil then
                displayType = self.RuneTargetFamilyDisplay[familyName]
            end
            if displayType ~= nil then
                local displayName = Localization.recycle("unit." .. displayType)
                if displayName ~= nil then
                    candidate.TargetUnitName = displayName
                end
            end
        end
    end
    return candidate
end

function HextechRune:GetRuneOwnershipId(rune)
    if rune.UnitType2 ~= nil then
        return rune.Id
    end
    if rune.UnitType ~= nil then
        return rune.Id .. ":" .. rune.UnitType
    end
    return rune.Id
end

function HextechRune:IsRuneNonRepeatable(rune)
    return rune ~= nil and self.NonRepeatableRuneIds[rune.Id] == true
end

-- 不上面板的即时奖励入口：质变 / 赌怪。它们的效果在拿到的那一刻就兑现了，面板只展示
-- 它们产出的符文（口径见 02_event.lua 的 CreatePanelRuneRow）。潘多拉换符文时这类也不算、也不会被换掉。
function HextechRune:IsPanelHiddenRune(rune)
    return rune ~= nil
        and (rune.Effect == "quality_transformation" or rune.Effect == "gambling_addict")
end

-- 面板张数只是**展示口径**（一格 5 张，见 02_event.lua 的 PanelMaxRuneCount）：

function HextechRune:IsRuneCandidateAvailable(playerIndex, rune)
    if not self:IsRuneNonRepeatable(rune) then
        return true
    end
    return not self.PlayerOwnedRuneIds[playerIndex][self:GetRuneOwnershipId(rune)]
end

function HextechRune:IsRuneExclusiveBlocked(playerIndex, rune)
    if rune == nil or rune.ExclusiveRuneIds == nil then
        return false
    end
    self:EnsurePlayerRuneState(playerIndex)
    local owned = self.PlayerOwnedRunes[playerIndex]
    for i = 1, getn(owned), 1 do
        if rune.ExclusiveRuneIds[owned[i].Id] ~= nil then
            return true
        end
    end
    return false
end

-- 两张符文任意一方把另一方登记进 ExclusiveRuneIds 就算互斥。推荐双向登记（这样
-- 持有后互相都不再入池），单边登记也能拦住同一批候选。
function HextechRune:IsRunePairExclusive(runeA, runeB)
    if runeA == nil or runeB == nil then
        return false
    end
    if runeA.ExclusiveRuneIds ~= nil and runeA.ExclusiveRuneIds[runeB.Id] ~= nil then
        return true
    end
    if runeB.ExclusiveRuneIds ~= nil and runeB.ExclusiveRuneIds[runeA.Id] ~= nil then
        return true
    end
    return false
end

-- 元神互锁：持有者的「同步组」= 那张符文候选生成时随机定下的两个兵种。
-- 判定每次都实时查持有状态，所以先拿到的 buff 与后拿到的 buff 走同一组同步。
function HextechRune:GetInterlockUnitTypes(playerIndex)
    if playerIndex == nil then
        return nil
    end
    self:EnsurePlayerRuneState(playerIndex)
    local owned = self.PlayerOwnedRunes[playerIndex]
    for i = 1, getn(owned), 1 do
        local rune = owned[i]
        if rune.Effect == "soul_interlock" and rune.UnitType ~= nil
            and rune.UnitType2 ~= nil then
            local set = {}
            set[rune.UnitType] = true
            set[rune.UnitType2] = true
            return set
        end
    end
    return nil
end

-- 传一个兵种进来：它在同步组里就返回组内的另一个兵种，否则返回 nil。
function HextechRune:GetInterlockPartnerType(playerIndex, unitType)
    if unitType == nil then
        return nil
    end
    local set = self:GetInterlockUnitTypes(playerIndex)
    if set == nil or set[unitType] == nil then
        return nil
    end
    for other, owned in set do
        if other ~= unitType then
            return other
        end
    end
    return nil
end

-- 可重复符文每次选择都获得独立实例 ID，用于持续效果的单位级加载标记。
function HextechRune:GetRuneEffectInstanceId(rune)
    if rune.OwnedInstanceId ~= nil then
        return rune.OwnedInstanceId
    end
    return self:GetRuneOwnershipId(rune)
end

-- 个别符文的兵种名换个说法：AT立场的海军档按用户口径显示「舰船」。
HextechRune.UnitTypeLabelKeyOverrides = {
    at_field = { navy = "hextech.rune.at_field.ship" },
}

function HextechRune:GetRuneUnitTypeLabel(rune)
    if rune == nil or rune.UnitType == nil then
        return ""
    end
    -- 单个符文的兵种名可以换个说法（AT立场的海军档按用户口径显示「舰船」）。
    local override = self.UnitTypeLabelKeyOverrides[rune.Effect]
    if override ~= nil and override[rune.UnitType] ~= nil then
        return Localization.get(override[rune.UnitType])
    end
    return Localization.get("hextech.unit_type." .. rune.UnitType)
end

-- 等价交换的第二个兵种（受损方）；只有一个兵种槽的符文返回空串。
function HextechRune:GetRuneUnitTypeLabel2(rune)
    if rune == nil or rune.UnitType2 == nil then
        return ""
    end
    return Localization.get("hextech.unit_type." .. rune.UnitType2)
end

function HextechRune:GetRuneDisplayName(rune)
    if rune == nil then
        return ""
    end
    -- 虚幻武器的两次单位选卡：卡面没有 NameKey，直接显示单位名。
    if rune.Effect == "illusory_card" then
        return rune.UnitDisplayName or ""
    end
    local name = Localization.get(rune.NameKey)
    if rune.UnitType ~= nil then
        if rune.UnitType2 ~= nil then
            -- 两个兵种一起写进后缀，悬浮详情一眼能看出谁受益、谁受损。
            name = name .. Localization.get("hextech.unit_type.suffix",
                self:GetRuneUnitTypeLabel(rune) .. "/" .. self:GetRuneUnitTypeLabel2(rune))
            return name
        end
        name = name .. Localization.get("hextech.unit_type.suffix", self:GetRuneUnitTypeLabel(rune))
    end
    return name
end

-- 动态描述：playerIndex 是“符文详情的视角玩家”。三选一卡传选择者自己（候选符文还没到手），
-- 面板详情传符文的持有者。只有需要按持有状态算数值的符文会用到它。
function HextechRune:GetRuneDescriptionBase(rune, playerIndex)
    if rune == nil then
        return ""
    end
    -- 虚幻武器的单位卡：卡框颜色已经表示阶级，描述里不再重复写稀有度。
    if rune.Effect == "illusory_card" then
        if rune.Stage == 1 then
            return Localization.get("hextech.illusory.card.chassis")
        end
        -- Stage 3 = 以一当二的单位卡（与虚幻武器共用同一套卡面与点选流程）。
        if rune.Stage == 3 then
            return Localization.get("hextech.one_equals_two.card")
        end
        return Localization.get("hextech.illusory.card.turret")
    end
    if rune.UnitType ~= nil then
        local label = self:GetRuneUnitTypeLabel(rune)
        -- 等价交换：一段文案里两个兵种槽，受益兵种在前、受损兵种在后。
        if rune.UnitType2 ~= nil then
            return Localization.get(rune.DescKey, label,
                self:GetRuneUnitTypeLabel2(rune))
        end
        -- 狩猎律动的敌我两侧各有一个兵种槽。
        if rune.Effect == "hunt_rhythm" then
            return Localization.get(rune.DescKey, label, label)
        end
        -- 回归基本功：加成段与削弱段各写一个兵种槽，两处填同一个兵种。
        if rune.Effect == "back_to_basics" then
            return Localization.get(rune.DescKey, label, label)
        end
        -- 以战养战的每单位百分比随对局经济倍率变化，卡面按当前档位显示 1% 或 0.5%。
        if rune.Effect == "war_efficiency" then
            return Localization.get(rune.DescKey, label,
                self:FormatWarEfficiencyPercent(self:GetWarEfficiencyBonusPerDeath() * 100))
        end
        return Localization.get(rune.DescKey, label)
    elseif rune.Effect == "buy_two_get_one" or rune.Effect == "ascension"
        or rune.Effect == "one_equals_two" then
        -- 以一当二：选中后才弹单位卡让玩家自己挑，卡面阶段还没有单位名。
        if rune.Effect == "one_equals_two" and rune.TargetUnitName == nil then
            return Localization.get("hextech.rune.one_equals_two.desc_pending")
        end
        local targetName = rune.TargetUnitName or rune.TargetUnitType or "?"
        if rune.Effect == "ascension" then
            -- 登神每回收一只只随机命中一维，各档数值相同，按目标单位阶级显示。
            local percent = self:GetAscensionTierPercent(rune.TargetUnitType)
            if self:IsAmmoAircraftUnitType(rune.TargetUnitType) then
                -- 带弹药的飞机多一维「弹药」。
                return Localization.get("hextech.rune.ascension.desc_ammo", targetName,
                    percent, percent, percent, percent, percent)
            end
            return Localization.get(rune.DescKey, targetName,
                percent, percent, percent, percent)
        end
        return Localization.get(rune.DescKey, targetName)
    elseif rune.Effect == "ultimate_creature" then
        -- 简介里“进化为究极生物”与“获得一个单位”共用同一个随机目标，占位两处。
        local targetName = rune.TargetUnitName or rune.TargetUnitType or "?"
        if self:IsAmmoAircraftUnitType(rune.TargetUnitType) then
            return Localization.get("hextech.rune.ultimate_creature.desc_ammo",
                targetName, targetName)
        end
        return Localization.get(rune.DescKey, targetName, targetName)
    elseif rune.Effect == "recycler" then
        return Localization.get(rune.DescKey, floor(GetHextechRecycleBonusRate() * 100 + 0.5))
    elseif rune.Effect == "combustion_interest" then
        return Localization.get(rune.DescKey, GetCombustionInterestMoney())
    elseif rune.Effect == "starting_funds" then
        return Localization.get(rune.DescKey, GetStartingFundsMoney())
    elseif rune.Effect == "shrink_ray" then
        return Localization.get(rune.DescKey, self:GetShrinkRayDisplayRounds(playerIndex))
    elseif rune.Effect == "burn_furry" then
        -- 转化比例随本方（含队友）份数变化，卡面按拿到之后的份数显示 25/50/75。
        return Localization.get(rune.DescKey,
            self:GetBurnFurryDisplayPercent(playerIndex))
    elseif rune.Effect == "spawn_alien" then
        return Localization.get(rune.DescKey,
            self:GetConversionRuneDisplayPercent(playerIndex, self.SpawnAlienRuneId))
    elseif rune.Effect == "angler" then
        return Localization.get(rune.DescKey,
            self:GetConversionRuneDisplayPercent(playerIndex, self.AnglerRuneId))
    elseif rune.Effect == "sit_tight" then
        return Localization.get(rune.DescKey,
            self:GetConversionRuneDisplayPercent(playerIndex, self.SitTightRuneId))
    elseif rune.Effect == "divine_intervention" then
        return Localization.get(rune.DescKey,
            self:GetDivineInterventionDisplaySeconds(playerIndex))
    elseif rune.Effect == "time_rift" then
        return Localization.get(rune.DescKey,
            self:GetTimeRiftDisplaySeconds(playerIndex))
    elseif rune.Effect == "irradiate_enemy_vehicle" then
        -- 份数可叠加：本方（含队友）持 N 份每回合就投毒 N 台，卡面按当前份数显示。
        return Localization.get(rune.DescKey,
            self:GetIrradiateDisplayCount(playerIndex))
    elseif rune.Effect == "grant_factory_maintenance" then
        -- 金额随经济倍率变档（0.5/1/1.5/2 倍 = 1000/1500/2000/3000），与 K 键提示同一口径。
        return Localization.get(rune.DescKey, self:GetFactoryMaintenanceMoney())
    end
    return Localization.get(rune.DescKey)
end

-- ===== 一次性符文的「已生效」标记 =====
-- 记的是「玩家 + 实例 ID」（OwnedInstanceId = 归属 ID#第几份），同名多份各记各的。
HextechRune.ConsumableRuneEffects = {
    prepare_backpack = true,
    easy_does_it = true,
}
HextechRune.ConsumedRuneInstanceIds = HextechRune.ConsumedRuneInstanceIds or {}

function HextechRune:GetConsumedRuneKey(playerIndex, rune)
    if rune == nil or rune.OwnedInstanceId == nil then
        return nil
    end
    return "P" .. playerIndex .. ":" .. rune.OwnedInstanceId
end

function HextechRune:IsRuneEffectConsumed(playerIndex, rune)
    if playerIndex == nil or rune == nil
        or self.ConsumableRuneEffects[rune.Effect] == nil then
        return false
    end
    local key = self:GetConsumedRuneKey(playerIndex, rune)
    if key == nil then
        return false
    end
    return self.ConsumedRuneInstanceIds[key] == true
end

-- 用掉一次：按持有顺序把这一效果里最早还没标记的那份标上（先选的先生效）。
function HextechRune:MarkRuneEffectConsumed(playerIndex, effect)
    if playerIndex == nil or self.ConsumableRuneEffects[effect] == nil then
        return false
    end
    self:EnsurePlayerRuneState(playerIndex)
    local owned = self.PlayerOwnedRunes[playerIndex]
    for i = 1, getn(owned), 1 do
        local rune = owned[i]
        if rune.Effect == effect then
            local key = self:GetConsumedRuneKey(playerIndex, rune)
            if key ~= nil and self.ConsumedRuneInstanceIds[key] ~= true then
                self.ConsumedRuneInstanceIds[key] = true
                return true
            end
        end
    end
    return false
end

-- 直接把**指定这一份**标成已生效（不看顺序）。继承转移会重排实例号，
function HextechRune:MarkRuneEffectConsumedByRune(playerIndex, rune)
    if playerIndex == nil or rune == nil then
        return false
    end
    if self.ConsumableRuneEffects[rune.Effect] == nil then
        return false
    end
    local key = self:GetConsumedRuneKey(playerIndex, rune)
    if key == nil then
        return false
    end
    self.ConsumedRuneInstanceIds[key] = true
    return true
end

-- 究极生物 / 登神 / 以战养战的累计数值：以前每回合走全图播报，现在只在符文详情末尾挂后缀
-- 只对这三种符文分发，其余符文一律返回 nil（不挂后缀）。
function HextechRune:GetRuneBonusValuesText(rune, playerIndex)
    if rune == nil or playerIndex == nil or rune.Effect == nil then
        return nil
    end
    if rune.Effect == "ultimate_creature" then
        return self:GetUltimateCreatureBonusText(playerIndex)
    elseif rune.Effect == "ascension" then
        return self:GetAscensionBonusText(playerIndex, rune)
    elseif rune.Effect == "war_efficiency" then
        return self:GetWarEfficiencyBonusText(playerIndex, rune)
    elseif rune.Effect == "illusory_weapon" then
        -- 虚幻武器：末尾补「（底座：X，炮台：Y）」，实现见 17_death_triggers.lua 末尾。
        return self:GetIllusoryBonusText(playerIndex, rune)
    end
    return nil
end

function HextechRune:GetRuneDescription(rune, playerIndex)
    local desc = self:GetRuneDescriptionBase(rune, playerIndex)
    -- 一次性效果已经吃掉了：末尾补「（已生效）」，面板里一眼能看出哪张用过了。
    if self:IsRuneEffectConsumed(playerIndex, rune) then
        desc = desc .. Localization.get("hextech.rune.effect_consumed")
    end
    -- 究极生物 / 登神 / 以战养战：末尾补当前累计数值，例：(21%血量,9%伤害,28%攻速,12%射程)。
    local bonusText = self:GetRuneBonusValuesText(rune, playerIndex)
    if bonusText ~= nil then
        desc = desc .. bonusText
    end
    return desc
end

-- 份数 → 文案里的名义秒数。默认口径是神圣干预：基础 3 秒、每多一份 +1.5 秒；
-- 时间裂隙单独传基础 4 秒、每多一份 +2 秒（1/2/3 份 = 4/6/8 秒）。
function HextechRune:GetRuneBuffDurationText(copies, baseSeconds, perCopySeconds)
    baseSeconds = baseSeconds or 3
    perCopySeconds = perCopySeconds or 1.5
    local seconds = baseSeconds + perCopySeconds * (copies - 1)
    if seconds == floor(seconds) then
        return format("%d", seconds)
    end
    return format("%.1f", seconds)
end

-- 详情视角换算份数：三选一卡传选择者（候选还没到手，按拿到后 +1 份展示），
-- 面板详情传持有者（已到手，按当前份数展示）。视角缺失时退回单份口径。
function HextechRune:GetRuneDisplayCopyCount(playerIndex, runeId)
    if playerIndex == nil then
        return 1
    end
    self:EnsurePlayerRuneState(playerIndex)
    local copies = self:GetSideOwnedRuneCount(self:GetPlayerSideIndex(playerIndex),
        runeId)
    if not self.PlayerOwnedRuneIds[playerIndex][runeId] then
        copies = copies + 1
    end
    return copies
end

-- 带兵种标题拆成两行；事件卡与缩小后的总览卡都可避免标题越界。
function HextechRune:GetRuneCompactTitle(rune)
    if rune == nil then
        return ""
    end
    -- 虚幻武器的单位卡：标题就是单位名（太长时由字号分支缩小）。
    if rune.Effect == "illusory_card" then
        return rune.UnitDisplayName or ""
    end
    if rune.CompactTitleKey ~= nil then
        return Localization.get(rune.CompactTitleKey)
    end
    local name = Localization.get(rune.NameKey)
    if rune.Effect == "broadband_jamming" then
        local title = Localization.get("hextech.rune.broadband_jamming.title")
        if rune.UnitType ~= nil then
            return title .. "\n" .. self:GetRuneUnitTypeLabel(rune)
        end
        return title
    end
    if rune.UnitType ~= nil then
        if rune.UnitType2 ~= nil then
            -- 等价交换：「兵种1/」占一行、受损兵种另起一行，别合回一行
            -- （四个全角字会被卡面自动折行，断在兵种名中间）。
            return name .. "\n" .. self:GetRuneUnitTypeLabel(rune) .. "/\n"
                .. self:GetRuneUnitTypeLabel2(rune)
        end
        return name .. "\n" .. self:GetRuneUnitTypeLabel(rune)
    end
    -- 艾卡西亚的惊喜：七字太长，按「四字标题」排版拆成 艾卡西亚 / 的惊喜 两行。
    if rune.Effect == "grant_time_bomb" then
        return Localization.get("hextech.rune.icathia_surprise.title")
    end
    return name
end

-- 五字单行标题（超时空突袭 / 潘多拉魔盒 / 变形重组器 / 升级重组器 / 泰坦的坚决 /
-- 秒速五厘米 / 火箭飞行兵）—— 与带兵种版共用 14 档。
function HextechRune:IsSingleLineFiveCharTitle(rune)
    if rune == nil then
        return false
    end
    -- 虚幻武器的假符文卡（标题是单位名）不参与：它的居中另有独立分支，别跟着动。
    if rune.Effect == "illusory_card" then
        return false
    end
    if self.GetRuneCompactTitle == nil or self.GetTextMaxCharacterCount == nil then
        return false
    end
    local title = self:GetRuneCompactTitle(rune)
    if title == nil then
        return false
    end
    if strfind(title, "\n") ~= nil then
        return false
    end
    return self:GetTextMaxCharacterCount(title) == 5
end

-- 标题字号随卡片尺寸同比缩放。
function HextechRune:GetRuneTitleFontSize(rune, cardSize)
    local baseSize = 16
    -- 虚幻武器的单位卡不做任何特殊化：字号与居中分档完全走符文卡那一套。
    if rune ~= nil and rune.Effect == "broadband_jamming" then
        baseSize = 12
    elseif rune ~= nil and rune.UnitType ~= nil then
        baseSize = 14
    elseif self:IsSingleLineFiveCharTitle(rune) then
        baseSize = 14
    end
    local result = floor(baseSize * cardSize / 200)
    if result < 3 then
        result = 3
    end
    return result
end
