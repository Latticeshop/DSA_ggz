-- 讲解见 analysis/地图注释说明文档.md 附录 A.13

g_LocalizationExtraText = {
    -- === 模式与入口 ===
    ["game_mode.hextech_name"] = { zh = "海克斯符文", en = "Hextech Rune" },
    ["hextech.entry"] = { zh = "海克斯符文设置：%s", en = "Hextech Rune Settings：%s" },
    ["hextech.dialog.title"] = { zh = "请选择本场海克斯符文数量", en = "Choose the number of Hextech runes" },
    ["hextech.option.0"] = { zh = "不启用海克斯", en = "Disable Hextech" },
    ["hextech.option.1"] = { zh = "本场一个海克斯", en = "One Hextech rune" },
    ["hextech.option.2"] = { zh = "本场二个海克斯", en = "Two Hextech runes" },
    ["hextech.option.3"] = { zh = "本场三个海克斯", en = "Three Hextech runes" },
    ["hextech.option.4"] = { zh = "本场四个海克斯", en = "Four Hextech runes" },
    ["hextech.back"] = { zh = "返回上一页", en = "Back" },

    -- === 面板与阶级 ===
    ["hextech.rarity.prismatic"] = { zh = "棱彩", en = "Prismatic" },
    ["hextech.rarity.gold"] = { zh = "黄金", en = "Gold" },
    ["hextech.rarity.silver"] = { zh = "白银", en = "Silver" },
    ["hextech.picked"] = { zh = "你选择了符文：%s", en = "You picked the rune：%s" },
    ["hextech.panel.title"] = { zh = "海克斯符文面板", en = "Hextech Rune Panel" },
    ["hextech.panel.close"] = { zh = "关闭", en = "Close" },
    ["hextech.error.not_enough_candidates"] = { zh = "当前阶级可用符文不足 3 个，无法生成选项", en = "Fewer than 3 eligible runes are available for this tier." },
    -- 互斥兜底（顺手的事 × 赌怪）：同一批候选可能连选两张，点选时按当时持有再拦一次。
    ["hextech.error.rune_exclusive"] = { zh = "已持有与【%s】互斥的符文，无法再选", en = "You already own a rune that excludes [%s]." },

    -- === 单位类型 ===
    ["hextech.unit_type.infantry"] = { zh = "步兵", en = "Infantry" },
    ["hextech.unit_type.vehicle"] = { zh = "载具", en = "Vehicle" },
    ["hextech.unit_type.aircraft"] = { zh = "飞机", en = "Aircraft" },
    ["hextech.unit_type.navy"] = { zh = "海军", en = "Navy" },
    ["hextech.unit_type.suffix"] = { zh = "（%s）", en = " (%s)" },

    -- === 符文名称与描述 ===
    ["hextech.rune.strength.name"] = { zh = "大力", en = "Strength" },
    ["hextech.rune.strength.desc"] = { zh = "你的 %s 单位造成的伤害提高 50％", en = "Your %s units deal 50％ increased damage." },
    ["hextech.rune.swiftness.name"] = { zh = "迅捷", en = "Swiftness" },
    ["hextech.rune.swiftness.desc"] = { zh = "你的 %s 单位攻速提高 50％", en = "Your %s units gain 50％ attack speed." },
    ["hextech.rune.hunt.name"] = { zh = "神行", en = "Godspeed" },
    ["hextech.rune.hunt.desc"] = { zh = "你的 %s 单位移动速度提高 40％", en = "Your %s units gain 40％ movement speed." },
    ["hextech.rune.scope.silver.name"] = { zh = "通用瞄准镜", en = "Universal Scope" },
    ["hextech.rune.scope.silver.desc"] = { zh = "你的 %s 单位射程提高 15％", en = "Your %s units gain 15％ range." },
    ["hextech.rune.astral_body.name"] = { zh = "星界躯体", en = "Astral Body" },
    ["hextech.rune.astral_body.desc"] = { zh = "你的 %s 单位血量提高 75％，但造成的伤害降低 25％", en = "Your %s units gain 75％ health but deal 25％ less damage." },
    ["hextech.rune.scope.gold.name"] = { zh = "万用瞄准镜", en = "Universal Scope" },
    ["hextech.rune.scope.gold.desc"] = { zh = "你的 %s 单位射程提高 25％", en = "Your %s units gain 25％ range." },
    ["hextech.rune.sea_overlord.name"] = { zh = "海上霸主", en = "Ruler of the Seas" },
    ["hextech.rune.sea_overlord.desc"] = { zh = "获得奥林匹斯级航空母舰和千鸟特攻母舰各 1 个", en = "Gain 1 Olympus-class Aircraft Carrier and 1 Yumi Aircraft Carrier." },
    ["hextech.rune.transcendent_evil.name"] = { zh = "超凡邪恶", en = "Transcendent Evil" },
    ["hextech.rune.transcendent_evil.desc"] = { zh = "你的 %s 单位的血量和造成的伤害按回合数提高3％", en = "Your %s units gain 3％ health and damage multiplied by the current round." },
    ["hextech.rune.brilliant_lights.name"] = { zh = "灯火辉煌", en = "Brilliant Lights" },
    ["hextech.rune.brilliant_lights.desc"] = { zh = "在前线防御塔前方召唤 2 个中级天灯", en = "Summon 2 intermediate repair drones in front of the frontline defense tower." },
    ["hextech.rune.scope.prismatic.name"] = { zh = "万能瞄准镜", en = "Universal Scope" },
    ["hextech.rune.scope.prismatic.desc"] = { zh = "你的 %s 单位射程提高 50％", en = "Your %s units gain 50％ range." },
    ["hextech.rune.mcv.name"] = { zh = "MCV", en = "MCV" },
    ["hextech.rune.mcv.desc"] = { zh = "获得一个未拥有阵营的 MCV，地点在自家左右水边", en = "Gain an MCV of a faction you do not own yet, placed at the water's edge on either side of your own base." },
    ["hextech.rune.oblivion_bomb.name"] = { zh = "湮灭炸弹", en = "Oblivion Bomb" },
    ["hextech.rune.oblivion_bomb.desc"] = { zh = "获得 1 次湮灭炸弹部署次数", en = "Gain 1 Oblivion Bomb deployment charge." },
    ["hextech.oblivion_bomb.hotkey_hint"] = { zh = "按'K'键部署湮灭炸弹", en = "Press 'K' to deploy an Oblivion Bomb." },
    ["hextech.rune.los_strike.name"] = { zh = "视距打击", en = "Standoff Strike" },
    ["hextech.rune.los_strike.desc"] = { zh = "获得伊尔信标部署次数，冷却为 3 回合", en = "Gain an Il Beacon deployment charge. 3-round cooldown." },
    ["hextech.il_beacon.hotkey_hint"] = { zh = "按'K'键部署伊尔攻击机", en = "Press 'K' to deploy Il attack aircraft." },
    ["hextech.il_beacon.broadcast"] = { zh = "%s方$p%dName释放了信标伊尔进行视距打击！", en = "The %s side's $p%dName deployed an Il beacon for a standoff strike!" },
    -- 工厂维护（银·K 键技能）：金额随经济倍率变档，卡面与 K 键提示都用 %d 填当前档位。
    ["hextech.rune.factory_maintenance.name"] = { zh = "工厂维护", en = "Factory Maintenance" },
    ["hextech.rune.factory_maintenance.desc"] = { zh = "获得工厂维护技能：立即获得%d资金且无法进行任何生产操作90秒", en = "Gain the Factory Maintenance skill：instantly gain %d credits and lose all production for 90 seconds." },
    ["hextech.factory_maintenance.hotkey_hint"] = { zh = "按'K'键进行'工厂维护'并获得%d资金", en = "Press 'K' for Factory Maintenance and gain %d credits." },
    ["hextech.factory_maintenance.used"] = { zh = "$p%dName启动了工厂维护：90秒内无法生产", en = "$p%dName started Factory Maintenance：no production for 90s." },
    -- 超时空突袭（符文版 · K 键）：照搬盟军第三个按钮的技能，冷却同为 3 回合。
    ["hextech.rune.chrono_raid.name"] = { zh = "超时空突袭", en = "Chrono Raid" },
    ["hextech.rune.chrono_raid.desc"] = { zh = "获得'超时空突袭'技能，冷却为 3 回合", en = "Gain the Chrono Raid skill. Press 'K' to use it. 3-round cooldown." },
    ["hextech.chrono_raid.hotkey_hint"] = { zh = "按'K'键发动超时空突袭", en = "Press 'K' for Chrono Raid." },
    -- 大生产（符文版）：纯被动协议，只给协议本体 + 钥匙基地，没有技能按钮。
    ["hextech.rune.mass_production.name"] = { zh = "大生产", en = "Mass Production" },
    ["hextech.rune.mass_production.desc"] = { zh = "获得大生产协议", en = "Gain the Mass Production protocol." },
    ["hextech.rune.burn_furry.name"] = { zh = "烧福瑞", en = "Burning Furry" },
    ["hextech.rune.burn_furry.desc"] = { zh = "回合开始时，将敌方 %d％ 的步兵变成警犬或战熊", en = "At the start of each round, %d％ of enemy infantry become police dogs or war bears." },
    ["hextech.rune.spawn_alien.name"] = { zh = "生异形", en = "Xenomorph" },
    ["hextech.rune.spawn_alien.desc"] = { zh = "回合开始时，将敌方 %d％ 的载具变成恐怖机器人", en = "At the start of each round, %d％ of enemy vehicles become Terror Drones." },
    ["hextech.rune.angler.name"] = { zh = "钓鱼佬", en = "Angler" },
    ["hextech.rune.angler.desc"] = {
        zh = "回合开始时，将敌方 %d％ 的海军变成海翼",
        en = "At the start of each round, convert %d％ of enemy navy into Sea Wings." },
    ["hextech.rune.sit_tight.name"] = { zh = "火箭飞行兵", en = "Rocket Trooper" },
    ["hextech.rune.sit_tight.desc"] = {
        zh = "回合开始时，将敌方 %d％ 的空军变成火箭天使",
        en = "At the start of each round, convert %d％ of enemy aircraft into Rocket Angels." },
    ["hextech.rune.giga_fortress.name"] = { zh = "超级要塞", en = "Giga Fortress" },
    ["hextech.rune.giga_fortress.desc"] = { zh = "获得 1 个超级要塞核心", en = "Gain 1 Giga Fortress Core." },
    ["hextech.rune.general_executioner.name"] = { zh = "将军刽子手", en = "Shogun Executioner" },
    ["hextech.rune.general_executioner.desc"] = { zh = "获得一个将军刽子手", en = "Gain one Shogun Executioner." },
    ["hextech.rune.white_tiger_roar.name"] = { zh = "虎啸六合", en = "White Tiger Roar" },
    ["hextech.rune.white_tiger_roar.desc"] = { zh = "你的白虎量子重炮现在每回合会使用技能", en = "Your White Tiger Quantum Cannons now use their ability each round." },
    ["hextech.rune.five_tiger_generals.name"] = { zh = "百虎上将", en = "Hundred Tiger Generals" },
    ["hextech.rune.five_tiger_generals.desc"] = { zh = "回合开始时，你的步兵获得一层百夫长", en = "At the start of each round, your infantry gain a layer of Centurion." },
    ["hextech.rune.quality_transformation.name"] = { zh = "质变", en = "Quality Transformation" },
    ["hextech.rune.quality_transformation.desc"] = { zh = "获得更高一阶的随机符文", en = "Gain a random rune of the next higher tier." },
    ["hextech.rune.export_domestic.name"] = { zh = "出口内销", en = "Export for Domestic Sale" },
    ["hextech.rune.export_domestic.desc"] = { zh = "你的太刀重巡洋舰单位会升级为一式磁轨炮重巡", en = "Your Tachi heavy cruisers are upgraded to Type-1 Railgun Heavy Cruisers." },
    ["hextech.rune.dual_purpose.name"] = { zh = "高平两用", en = "Dual-Purpose Artillery" },
    ["hextech.rune.dual_purpose.desc"] = { zh = "你的牛蛙战车升级为“偏流”两栖高射炮", en = "Your Bullfrogs are upgraded to Pianliu Amphibious Anti-Aircraft Guns." },
    ["hextech.rune.dragon_breathe.name"] = { zh = "榴弹凌波", en = "HE Waverider" },
    ["hextech.rune.dragon_breathe.desc"] = { zh = "你的凌波护卫战车升级为凌波火力支援战车", en = "Your Lingbo Waverider IFVs are upgraded to Waverider Fire-Support IFVs." },
    ["hextech.rune.battle_fortress.name"] = { zh = "战斗要塞", en = "Battle Fortress" },
    ["hextech.rune.battle_fortress.desc"] = { zh = "你每出四个守护者坦克，将其合成为一个特洛伊突击要塞", en = "Every 4 Guardian Tanks you field are merged into 1 Troy Assault Fortress." },
    ["hextech.rune.advanced_artillery.name"] = { zh = "先进火炮", en = "Advanced Artillery" },
    ["hextech.rune.advanced_artillery.desc"] = { zh = "你的先锋武装炮艇机“升级”为AC130版本", en = "Your Vanguard Gunships are upgraded to the AC-130 variant." },
    ["hextech.rune.five_centimeters.name"] = { zh = "秒速五厘米", en = "Five Centimeters per Second" },
    ["hextech.rune.five_centimeters.desc"] = { zh = "你的樱花回天雷升级为鬼樱特攻机", en = "Your Sakura Homing Rockets are upgraded to Ghost Sakura Strike Rockets." },
    ["hextech.rune.wheeled_cannon.name"] = { zh = "轮式大炮", en = "Wheeled Cannon" },
    ["hextech.rune.wheeled_cannon.desc"] = { zh = "你的犀牛坦克升级为ZSU-85自行防空炮", en = "Your Rhino Tanks are upgraded to ZSU-85 Self-Propelled Anti-Aircraft Guns." },
    ["hextech.rune.cloudbreaker.name"] = { zh = "穿云定海", en = "Cloudbreaker" },
    ["hextech.rune.cloudbreaker.desc"] = { zh = "获得 1 个摇光", en = "Gain 1 Yaoguang." },
    ["hextech.rune.oil_king.name"] = { zh = "石油王", en = "Oil King" },
    ["hextech.rune.oil_king.desc"] = { zh = "获得两个油井", en = "Gain two Oil Derricks." },
    ["hextech.rune.oil_tycoon.name"] = { zh = "石油佬", en = "Oil Baron" },
    ["hextech.rune.oil_tycoon.desc"] = { zh = "获得一个油井", en = "Gain one Oil Derrick." },
    ["hextech.rune.effect_consumed"] = { zh = "（已生效）", en = " (Used)" },
    -- 四维顺序固定为 血量 / 伤害 / 攻速 / 射程；目标是带弹药的飞机时多一维弹药，单开一条。
    ["hextech.rune.bonus_values"] = { zh = "(%d％血量,%d％伤害,%d％攻速,%d％射程)", en = "(%d％ hp, %d％ dmg, %d％ rof, %d％ rng)" },
    ["hextech.rune.bonus_values_ammo"] = { zh = "(%d％血量,%d％伤害,%d％攻速,%d％射程,%d％弹药)", en = "(%d％ hp, %d％ dmg, %d％ rof, %d％ rng, %d％ ammo)" },
    -- 2026-12 改名「钱钱！」：效果仍是自由贸易协议（盟军电厂额外收入）。
    ["hextech.rune.free_trade.name"] = { zh = "钱钱！", en = "Money Money!" },
    ["hextech.rune.free_trade.desc"] =
        { zh = "你的小电获得额外收入（获得自由贸易协议）",
            en = "Your small power plant gains extra income (grants the Free Trade protocol)." },
    ["hextech.rune.at_field.name"] = { zh = "AT立场", en = "AT Field" },
    ["hextech.rune.at_field.desc"] = { zh = "回合开始时，你的 %s 单位获得纳米护盾", en = "At the start of each round, your %s units gain a nano shield." },
    ["hextech.rune.at_field.ship"] = { zh = "海军", en = "Navy" },
    ["hextech.rune.buy_two_get_one.name"] = { zh = "买二送一", en = "Buy Two, Get One" },
    ["hextech.rune.buy_two_get_one.desc"] = { zh = "你的 %s 单位买二送一", en = "Your %s units：buy two, get one free." },
    ["hextech.rune.starting_funds.name"] = { zh = "启动资金", en = "Starting Funds" },
    ["hextech.rune.starting_funds.desc"] = { zh = "立即获得 %d 资金", en = "Immediately gain %d credits." },
    ["hextech.rune.cash_reward.name"] = { zh = "现金奖励", en = "Cash Bounty" },
    ["hextech.rune.cash_reward.desc"] = { zh = "获得现金奖励协议", en = "Gain the Cash Bounty protocol." },
    ["hextech.rune.cryo_satellite.name"] = { zh = "冷冻卫星", en = "Cryo Satellite" },
    ["hextech.rune.cryo_satellite.desc"] = { zh = "获得冷冻卫星协议", en = "Gain the Cryo Satellite protocol." },
    -- 霜冻地带 = 冷冻卫星协议的白银档（2 级），沿用上面「冷冻卫星」那套协议授予链路。
    ["hextech.rune.frost_zone.name"] = { zh = "霜冻地带", en = "Frost Zone" },
    ["hextech.rune.frost_zone.desc"] =
        { zh = "获得二级冷冻卫星协议", en = "Gain the Rank-2 Cryo Satellite protocol." },
    -- 日本的两条协议符文。科技名是 EmperorsRage / BalloonAttack，技能名见 16_cryo_satellite.lua。
    ["hextech.rune.emperors_rage.name"] = { zh = "天皇之怒", en = "Emperor's Rage" },
    ["hextech.rune.emperors_rage.desc"] =
        { zh = "获得二级天皇之怒协议", en = "Gain the Rank-2 Emperor's Rage protocol." },
    ["hextech.rune.balloon_bomb.name"] = { zh = "崩崩炸弹", en = "Balloon Bomb" },
    ["hextech.rune.balloon_bomb.desc"] =
        { zh = "获得三级气球炸弹协议", en = "Gain the Rank-3 Balloon Attack protocol." },
    -- 神州的两条协议符文（技能名见 16_cryo_satellite.lua，神州协议没有 Purchase_PlayerTech_ 科技锁）。
    ["hextech.rune.em_suppress.name"] = { zh = "八门金锁", en = "Eight Gates Golden Lock" },
    ["hextech.rune.em_suppress.desc"] =
        { zh = "获得三级八门金锁协议", en = "Gain the Rank-3 Eight Gates Golden Lock protocol." },
    ["hextech.rune.solar_laser_sweep.name"] = { zh = "羲和阳炎", en = "Xihe Solar Blaze" },
    ["hextech.rune.solar_laser_sweep.desc"] =
        { zh = "获得二级羲和阳炎协议", en = "Gain the Rank-2 Xihe Solar Blaze protocol." },
    ["hextech.rune.meteor_skyfire.name"] = { zh = "陨星天火", en = "Meteor Skyfire" },
    ["hextech.rune.meteor_skyfire.desc"] =
        { zh = "获得天火塔协议", en = "Gain the Skyfire Tower protocol." },
    ["hextech.rune.thunderforged_troopers.name"] = { zh = "雷铸天兵", en = "Thunderforged Troopers" },
    ["hextech.rune.thunderforged_troopers.desc"] =
        { zh = "获得三级雷铸天兵协议", en = "Gain the Rank-3 Thunderforged Troopers protocol." },
    ["hextech.rune.patrol_squadron.name"] = { zh = "巡逻中队", en = "Patrol Squadron" },
    ["hextech.rune.patrol_squadron.desc"] =
        { zh = "获得侦查扫描协议", en = "Gain the Satellite Scan protocol." },
    ["hextech.rune.takizawa_rola.name"] = { zh = "泷泽萝拉哒", en = "Takizawa Rola da!" },
    ["hextech.rune.takizawa_rola.desc"] =
        { zh = "获得三级轨道垃圾雨协议", en = "Gain the Rank-3 Orbital Refuse protocol." },
    ["hextech.rune.chicken_soup.name"] = { zh = "鸡汤来咯", en = "Here Comes the Chicken Soup" },
    ["hextech.rune.chicken_soup.desc"] = { zh = "回合开始时，敌方随机 %d 个载具或海军获得毒质腐蚀", en = "At the start of each round, %d random enemy vehicles or naval units gain Toxic Corrosion." },
    ["hextech.rune.divine_might.name"] = { zh = "神威", en = "Divine Might" },
    ["hextech.rune.divine_might.desc"] = { zh = "获得时空裂缝协议", en = "Gain the Chrono Rift protocol." },
    ["hextech.rune.radiant_bliss.name"] = { zh = "享辐", en = "Radiant Bliss" },
    ["hextech.rune.radiant_bliss.desc"] = { zh = "获得三级投毒协议", en = "Gain the tier-3 Desolator Bomb protocol." },
    ["hextech.rune.myriad_pull.name"] = { zh = "万象天引", en = "Myriad Pull" },
    ["hextech.rune.myriad_pull.desc"] = { zh = "获得磁力奇点协议", en = "Gain the Magnetic Singularity protocol." },
    -- 太空电梯 = 磁力卫星协议的棱彩档（3 级），技能名 SpecialPowerMagneticSatelliteLvl3。
    ["hextech.rune.space_elevator.name"] = { zh = "太空电梯", en = "Space Elevator" },
    ["hextech.rune.space_elevator.desc"] =
        { zh = "获得三级磁力卫星协议", en = "Gain the Rank-3 Magnetic Satellite protocol." },
    ["hextech.rune.icathia_surprise.name"] = { zh = "艾卡西亚的惊喜", en = "Icathia's Surprise" },
    ["hextech.rune.icathia_surprise.desc"] = { zh = "获得三级时空炸弹协议", en = "Gain the tier-3 Time Bomb protocol." },
    ["hextech.rune.mass_production.name"] = { zh = "大生产", en = "Mass Production" },
    ["hextech.rune.mass_production.desc"] = { zh = "获得大生产协议", en = "Gain the Mass Production protocol." },
    ["hextech.rune.safety.name"] = { zh = "安全感", en = "Sense of Security" },
    ["hextech.rune.safety.desc"] = { zh = "获得 2 个埃奎斯护盾发生器", en = "Gain 2 Aegis Shield Generators." },
    -- 兵临城下（棱彩 · 可重复）：交易市场全部氪金塔各一个，埃奎斯护盾发生器两个（一边一个）。
    ["hextech.rune.city_siege.name"] = { zh = "兵临城下", en = "Besieged" },
    ["hextech.rune.city_siege.desc"] =
        { zh = "获得交易市场的全部防御塔各一个，埃奎斯护盾发生器为 2 个",
            en = "Gain one of every market defense tower, and 2 Aegis Shield Generators." },
    ["hextech.rune.railgun_duel.name"] = { zh = "中门对狙", en = "Mid-Door Sniper Duel" },
    ["hextech.rune.railgun_duel.desc"] = { zh = "获得一个天门神弓", en = "Gain one Tianmen Bow." },
["hextech.rune.safe_suit.name"] = { zh = "安全套", en = "Safety Suit" },
["hextech.rune.safe_suit.desc"] = { zh = "获得一座护盾投射塔", en = "Gain one Shield Projection Tower." },
["hextech.rune.big_sakura_well.name"] = { zh = "大樱井", en = "Grand Sakura Well" },
["hextech.rune.big_sakura_well.desc"] = { zh = "获得一个樱花井", en = "Gain one Sakura Well." },
    ["hextech.rune.fortified.name"] = { zh = "固若金汤", en = "Fortified" },
    ["hextech.rune.fortified.desc"] = { zh = "最前端防御塔回满血量并增加 25％", en = "The frontmost defense tower is fully repaired and gains 25％ health." },
    ["hextech.rune.recycler.name"] = { zh = "破烂王", en = "Recycler" },
    ["hextech.rune.recycler.desc"] = { zh = "回收倍率提高 %d％", en = "Increase the recycling multiplier by %d％." },
    ["hextech.rune.infinite_ammo.name"] = { zh = "无限火力", en = "Infinite Ammo" },
    ["hextech.rune.infinite_ammo.desc"] = { zh = "你的 %s 单位获得无限弹药", en = "Your %s units gain unlimited ammunition." },
    ["hextech.rune.broadband_jamming.name"] = { zh = "全频段阻塞干扰", en = "Broadband Jamming" },
    ["hextech.rune.broadband_jamming.desc"] = { zh = "敌方 %s 单位射程降低 35％", en = "Enemy %s units lose 35％ range." },
    ["hextech.rune.broadband_jamming.title"] = { zh = "全频段阻塞\n干扰", en = "Broadband\nJamming" },
    ["hextech.rune.pandora_box.name"] = { zh = "潘多拉魔盒", en = "Pandora's Box" },
    ["hextech.rune.pandora_box.desc"] = { zh = "将你当前符文全部替换随机棱彩符文", en = "Replace all of your current runes with random prismatic runes." },
    ["hextech.rune.pandora_box.broadcast"] = { zh = "$p%dName打开了潘多拉魔盒：当前符文被替换为 %d 个随机棱彩符文", en = "$p%dName opened Pandora's Box：current runes were replaced by %d random prismatic runes." },
    ["hextech.rune.icathia_surprise.title"] = { zh = "艾卡西亚\n的惊喜", en = "Icathia's\nSurprise" },
    ["hextech.rune.divine_intervention.name"] = { zh = "神圣干预", en = "Divine Intervention" },
    ["hextech.rune.divine_intervention.desc"] = { zh = "己方全体单位和建筑每 30 秒获得 %s 秒铁幕", en = "All allied units and structures gain Iron Curtain for %s seconds every 30 seconds." },
    ["hextech.rune.five_thunder.name"] = { zh = "五雷天罚", en = "Five-Thunder Judgment" },
    ["hextech.rune.five_thunder.desc"] = { zh = "每 3 回合获得一次五雷天罚", en = "Gain one Five-Thunder Judgment every 3 rounds." },
    ["hextech.rune.combustion_interest.name"] = { zh = "炽燃利息", en = "Combustion Interest" },
    ["hextech.rune.combustion_interest.desc"] = { zh = "敌方每个死亡单位令你获得 %d 资金", en = "Gain %d credits whenever an enemy unit dies." },
    ["hextech.rune.war_efficiency.name"] = { zh = "以战养战", en = "War foraging" },
    ["hextech.rune.war_efficiency.desc"] = { zh = "敌方每一个单位死亡都会为下回合你的 %s 单位提供增益！每一个T1/T2/T3/T4单位分别提供%s％的血量/伤害/攻速/射程", en = "Every enemy unit death empowers your %s units next round! Each T1/T2/T3/T4 unit grants %s％ health/damage/attack speed/range." },
    -- （与 hextech.rune.bonus_values 同一处展示；数值带小数，所以槽位是 %s 而不是 %d）。
    ["hextech.rune.war_efficiency.bonus_values"] = { zh = "(本回合加成：%s％血量,%s％伤害,%s％攻速,%s％射程)", en = "(This round：%s％ health, %s％ damage, %s％ attack speed, %s％ range)" },
    ["hextech.rune.hunt_rhythm.name"] = { zh = "狩猎律动", en = "Hunt Rhythm" },
    ["hextech.rune.hunt_rhythm.desc"] = { zh = "敌方每个 %s 死亡单位，使你的一个随机 %s 单位回复 10％ 血量", en = "Each enemy %s death heals one random %s unit of yours for 10％ of its max health." },
    ["hextech.rune.time_rift.name"] = { zh = "The World", en = "The World" },
    ["hextech.rune.time_rift.desc"] = { zh = "敌方全体单位和建筑每 29 秒获得 %s 秒时停", en = "All enemy units and structures are time-stopped for %s seconds every 29 seconds." },
    ["hextech.rune.tesla_air_assault.name"] = { zh = "磁暴突袭", en = "Tesla Air Assault" },
    ["hextech.rune.tesla_air_assault.desc"] = { zh = "获得磁暴突袭协议", en = "Unlock the Tesla Air Assault protocol." },
    ["hextech.rune.tower_defense_expert.name"] = { zh = "塔防专家", en = "Tower Defense Expert" },
    ["hextech.rune.tower_defense_expert.desc"] = { zh = "你购买防御塔时无视数量限制，并且价格降低 50％", en = "Ignore defense tower limits and pay 50％ less when buying them." },
    ["hextech.rune.dice_maniac.name"] = { zh = "掷骰狂人", en = "Dice Maniac" },
    ["hextech.rune.dice_maniac.desc"] = {
        zh = "敌军在死亡时有几率掉落一个锻造器。回合开始时开启锻造器",
        en = "Enemy units have a chance to drop a Forge when they die. The Forges open at the start of the next round."
    },
    ["hextech.rune.body_forging.name"] = { zh = "锻体！", en = "Body Forging!" },
    ["hextech.rune.body_forging.desc"] = {
        zh = "你购买锻造器的价格降低 50％，并获得 3 个锻造器",
        en = "You buy Forges at 50％ of the price, and gain 3 Forges."
    },
    ["hextech.rune.ultimate_refresh.name"] = { zh = "终极刷新", en = "Ultimate Refresh" },
    ["hextech.rune.ultimate_refresh.desc"] = { zh = "第一和第二技能的使用次数各增加 1 次", en = "Increase the maximum uses of the first and second skills by 1." },
    ["hextech.rune.gambling_addict.name"] = { zh = "赌怪", en = "Gambling Addict" },
    ["hextech.rune.gambling_addict.desc"] = { zh = "获得两个随机符文", en = "Gain two random runes." },
    ["hextech.rune.ultimate_creature.name"] = { zh = "究极生物", en = "Ultimate Creature" },
    ["hextech.rune.ultimate_creature.desc"] = {
        zh = "你的一个 %s 单位进化成为究极生物！回收你当前的T1和T2单位，每回收一个T1/T2单位，分别增加7％血量和3％伤害/14％攻速和6％射程。获得一个 %s 单位",
        en = "One of your %s units evolves into an Ultimate Creature! Recycle your current T1 and T2 units; each recycled T1 unit grants 7％ health and 3％ damage, each recycled T2 unit grants 14％ attack speed and 6％ range. Gain 1 %s unit."
    },
    -- 带弹药的飞机（阿波罗/阿瑞斯/凤凰/重明/米格/苏霍伊）额外吃一维弹药，文案单开一条。
    ["hextech.rune.ultimate_creature.desc_ammo"] = {
        zh = "你的一个 %s 单位进化成为究极生物！回收你当前的T1和T2单位，每回收一个T1/T2单位，分别增加7％血量和3％伤害和1％弹药/14％攻速和6％射程。获得一个 %s 单位",
        en = "One of your %s units evolves into an Ultimate Creature! Recycle your current T1 and T2 units; each recycled T1 unit grants 7％ health, 3％ damage and 1％ ammo, each recycled T2 unit grants 14％ attack speed and 6％ range. Gain 1 %s unit."
    },
    ["hextech.rune.dongfeng_express.name"] = { zh = "东风速递", en = "Dongfeng Express" },
    ["hextech.rune.dongfeng_express.desc"] = { zh = "获得 1 辆东风洲际导弹发射车", en = "Gain 1 Dongfeng ICBM Launcher." },
    ["hextech.rune.ascension.name"] = { zh = "登神", en = "Ascension" },
    ["hextech.rune.ascension.desc"] = { zh = "你的 %s 单位只保留 1 个，多余的会自动回收，每回收一个获得一次以下随机加成：+%d％血量/+%d％伤害/+%d％攻速/+%d％射程", en = "Only 1 of your %s units is kept; every extra one is auto-recycled into one random bonus：+%d％ health / +%d％ damage / +%d％ attack speed / +%d％ range." },
    -- 带弹药的飞机把「伤害」的 10% 让给「弹药」：血量 40% / 伤害 20% / 攻速 20% / 射程 10% / 弹药 10%。
    ["hextech.rune.ascension.desc_ammo"] = { zh = "你的 %s 单位只保留 1 个，多余的会自动回收，每回收一个获得一次以下随机加成：+%d％血量/+%d％伤害/+%d％攻速/+%d％射程/+%d％弹药", en = "Only 1 of your %s units is kept; every extra one is auto-recycled into one random bonus：+%d％ health / +%d％ damage / +%d％ attack speed / +%d％ range / +%d％ ammo." },

    -- 以下为新增符文：文案此前登记在 01_rune_pool.lua，现统一并到这里。
    ["hextech.rune.banzai_charge.name"] = { zh = "万岁冲锋", en = "Banzai Charge" },
    ["hextech.rune.banzai_charge.desc"] =
        { zh = "你的帝国武士升级为狂热帝国武士",
            en = "Your Imperial Warriors are upgraded to Fanatic Imperial Warriors." },
    ["hextech.rune.ragnarok.name"] = { zh = "诸神黄昏", en = "Ragnarok" },
    ["hextech.rune.ragnarok.desc"] =
        { zh = "回合开始时，你的 %s 单位血量降为 50％，伤害增加 90％",
            en = "At the start of each round, your %s units have their health reduced to 50％ but deal 90％ more damage." },
    ["hextech.rune.goliath.name"] = { zh = "歌莉娅巨人", en = "Goliath Giant" },
    ["hextech.rune.goliath.desc"] =
        { zh = "你的 %s 单位血量提高 90％，伤害提高 25％",
            en = "Your %s units gain 90％ health and 25％ damage." },
    ["hextech.rune.shrink_ray.name"] = { zh = "天堂制造", en = "Made in Heaven" },
    ["hextech.rune.shrink_ray.desc"] =
        { zh = "每 %d 回合使敌方全体单位缩小一回合",
            en = "Every %d rounds, all enemy units are shrunk for one round." },
    ["hextech.rune.recombobulator.name"] = { zh = "变形重组器", en = "Recombobulator" },
    ["hextech.rune.recombobulator.desc"] =
        { zh = "将你当前单位池中的全部单位随机重组为同一阶的单位",
            en = "Reassemble every unit in your pool into a random unit of the same tier." },
    ["hextech.rune.upgrade_recombobulator.name"] =
        { zh = "升级重组器", en = "Upgrade Recombobulator" },
    ["hextech.rune.upgrade_recombobulator.desc"] =
        { zh = "将你当前单位池中的全部单位随机重组为高一阶的单位。T4单位为随机T4单位",
            en = "Reassemble every unit in your pool into a random unit one tier higher. T4 units are reassembled into random T4 units." },
    ["hextech.rune.poach.name"] = { zh = "挖角", en = "Poach" },
    ["hextech.rune.poach.desc"] =
        { zh = "回合结束时，你随机生成 1 个敌方拥有的单位",
            en = "At the end of each round, you randomly generate 1 unit owned by the enemy." },
    ["hextech.rune.poach.broadcast"] =
        { zh = "挖角：本次获得一个 %s 单位", en = "Poach：gained one %s this round." },
    ["hextech.rune.investment.name"] = { zh = "投资", en = "Investment" },
    ["hextech.rune.investment.desc"] =
        { zh = "失去你当前所有的金钱，获得两倍的金钱",
            en = "Lose all of your current money and gain twice that amount." },
    ["hextech.rune.investment.payout"] =
        { zh = "投资：获得 %d 金", en = "Investment：gained %d money." },
    ["hextech.rune.ten_pull.name"] = { zh = "十连", en = "Ten-Pull" },
    ["hextech.rune.ten_pull.desc"] =
        { zh = "获得 10 个随机单位，其中 1 个必定为 T4 及以上单位",
            en = "Gain 10 random units, at least one of which is tier 4 or above." },
    ["hextech.rune.lethal_tempo.name"] = { zh = "致命节奏", en = "Lethal Tempo" },
    ["hextech.rune.lethal_tempo.desc"] =
        { zh = "你的单位+40％攻速，且攻速会越打越快",
            en = "Your units gain +40％ attack speed, and keep attacking faster and faster." },
    ["hextech.rune.poach.no_source"] =
        { zh = "挖角：敌方卡池为空，本次未获得单位",
            en = "Poach：the enemy pool is empty, no unit gained." },
    ["hextech.rune.drain.name"] = { zh = "吸星大法", en = "Star Drain" },
    ["hextech.rune.drain.desc"] =
        { zh = "随机获得敌对玩家的 10 个单位",
            en = "Randomly gain 10 units from enemy players." },
    ["hextech.rune.prepare_backpack.name"] = { zh = "准备背包", en = "Backpack Ready" },
    ["hextech.rune.prepare_backpack.desc"] =
        { zh = "你下次符文选择会整体升一阶",
            en = "Your next rune selection is raised one full tier." },
    ["hextech.rune.easy_does_it.name"] = { zh = "顺手的事", en = "While I'm At It" },
    ["hextech.rune.easy_does_it.desc"] =
        { zh = "你下次符文选择可以多拿一张",
            en = "Your next rune selection lets you take one extra card." },
    ["hextech.rune.careful_selection.name"] = { zh = "精挑细选", en = "Handpicked" },
    ["hextech.rune.careful_selection.desc"] =
        { zh = "你后续选择会多一个选项",
            en = "Your future selections get one extra option." },
    -- 虚幻武器（棱彩 · 可重复获取）：选中后连弹两次单位卡，先底座后炮台。
    ["hextech.rune.illusory_weapon.name"] = { zh = "虚幻武器", en = "Illusory Weapon" },
    ["hextech.rune.illusory_weapon.desc"] =
        { zh = "选择两种单位进行组合，回合开始时赋予其虚幻武器",
            en = "Combine two units; at the start of each round the first gains an illusory weapon." },
    ["hextech.illusory.card.chassis"] =
        { zh = "选择它作为底座", en = "Choose it as the chassis." },
    ["hextech.illusory.card.turret"] =
        { zh = "选择它作为炮台", en = "Choose it as the turret." },
    ["hextech.illusory.hint.chassis"] = { zh = "请选择底座", en = "Choose a chassis." },
    ["hextech.illusory.hint.turret"] = { zh = "请选择炮台", en = "Choose a turret." },
    ["hextech.illusory.suffix"] = { zh = "（底座：%s，炮台：%s）", en = " (Chassis：%s, Turret：%s)" },
    ["hextech.illusory.picked"] = { zh = "虚幻武器：底座 %s，炮台 %s",
        en = "Illusory Weapon：chassis %s, turret %s." },
    ["hextech.illusory.error.no_units"] = { zh = "当前没有可选的单位，虚幻武器未生效",
        en = "No eligible unit is available, Illusory Weapon did not take effect." },
    -- 以一当二（棱彩 · 可重复获取）：随机指向一只可生产单位，效果复用虚幻武器的执行链路
    ["hextech.rune.one_equals_two.name"] = { zh = "以一当二", en = "One as Two" },
    ["hextech.rune.one_equals_two.desc"] =
        { zh = "你该单位的武器翻倍（单位：%s)",
            en = "Your unit gains a second copy of its weapon (unit: %s)." },
    ["hextech.rune.one_equals_two.desc_pending"] =
        { zh = "选择一个单位，使其武器翻倍",
            en = "Choose a unit to double its weapon." },
    ["hextech.one_equals_two.hint"] = { zh = "请选择单位", en = "Choose a unit." },
    ["hextech.one_equals_two.card"] =
        { zh = "选择它作为受益单位", en = "Choose it as the unit that benefits." },
    ["hextech.rune.tulip_mortar.name"] = { zh = "花来！", en = "Bring Flowers!" },
    ["hextech.rune.tulip_mortar.desc"] =
        { zh = "你的V4导弹发射车会升级为郁金香自行迫击炮",
            en = "Your V4 rocket launchers are upgraded to Tulip self-propelled mortars." },
    -- 替换单位 = 磁爆坦克（SovietAntiVehicleVehicleTech2）。替换本体在 18_basics_exchange.lua 的表里。
    ["hextech.rune.advanced_tank.name"] = { zh = "先进坦克", en = "Advanced Tank" },
    ["hextech.rune.advanced_tank.desc"] =
        { zh = "你的重锤突击炮会升级为磁爆坦克",
            en = "Your Sledgehammer assault guns are upgraded to Tesla tanks." },
    ["hextech.rune.back_to_basics.name"] = { zh = "回归基本功", en = "Back to Basics" },
    ["hextech.rune.back_to_basics.desc"] = {
        zh = "你的T1/T2 %s 单位血量、伤害提高90％，攻速、射程提高50％；你的T3/T4 %s 单位血量、伤害降低90％，攻速、射程降低50％",
        en = "Your T1/T2 %s units gain 90％ health and damage, and 50％ attack speed and range; your T3/T4 %s units lose 90％ health and damage, and 50％ attack speed and range."
    },
    -- 兵种对在候选生成时随机定好，见 01_rune_pool.lua 的 CreateRuneCandidateForPlayer。
    ["hextech.rune.equivalent_exchange.name"] = { zh = "等价交换", en = "Equivalent Exchange" },
    ["hextech.rune.equivalent_exchange.desc"] = {
        zh = "你的%s单位血量提高90％、伤害和攻速和射程提高25％；你的%s单位血量降低90％、伤害和攻速和射程降低50％",
        en = "Your %s units gain 90％ health and 25％ damage, attack speed and range; your %s units lose 90％ health and 50％ damage, attack speed and range."
    },
    ["hextech.rune.soul_interlock.name"] = { zh = "元神互锁", en = "Soul Interlock" },
    ["hextech.rune.soul_interlock.desc"] = {
        zh = "你的 %s 与 %s 的海克斯符文数值BUFF会同步生效",
        en = "Your %s and %s units' Hextech rune stat buffs take effect on both."
    },
    -- 协议进度类：落墨（银·可重复）与一言九鼎（棱彩·唯一），实现见 16_cryo_satellite.lua。
    ["hextech.rune.ink_drop.name"] = { zh = "落墨", en = "Ink Drop" },
    ["hextech.rune.ink_drop.desc"] =
        { zh = "获得 1 协议点，并解锁下一层协议",
            en = "Gain 1 protocol point and unlock the next protocol row." },
    ["hextech.rune.nine_words.name"] = { zh = "一言九鼎", en = "Word of Nine" },
    ["hextech.rune.nine_words.desc"] =
        { zh = "获得 9 协议点，并解锁五层协议",
            en = "Gain 9 protocol points and unlock five protocol rows." },
    -- 实现与公式见 18_basics_exchange.lua 的 GetArmorReduction。
    ["hextech.rune.chain_mail.name"] = { zh = "锁子甲", en = "Chain Mail" },
    ["hextech.rune.chain_mail.desc"] =
        { zh = "你的 %s 单位获得 25 点护甲",
            en = "Your %s units gain 25 armor." },
    ["hextech.rune.iron_armor.name"] = { zh = "玄铁甲", en = "Iron Armor" },
    ["hextech.rune.iron_armor.desc"] =
        { zh = "你的 %s 单位获得 50 点护甲",
            en = "Your %s units gain 50 armor." },
    ["hextech.rune.golden_scale.name"] = { zh = "金麟甲", en = "Golden Scale" },
    ["hextech.rune.golden_scale.desc"] =
        { zh = "你的 %s 单位获得 100 点护甲",
            en = "Your %s units gain 100 armor." },
    -- 装甲冲击：护甲 1:1 折伤害，换算见 18_basics_exchange.lua 的 GetArmorShockModifier。
    ["hextech.rune.armor_shock.name"] = { zh = "装甲冲击", en = "Armor Shock" },
    ["hextech.rune.armor_shock.desc"] =
        { zh = "你单位的护甲还会提供等比例的伤害加成。\n你的 %s 单位获得 25 点护甲",
            en = "Your units' armor also grants an equal share of bonus damage.\nYour %s units gain 25 armor." },
    -- 最后的轻语（棱彩 · 可重复获取）：敌方的护甲值 -50，换算与负数易伤见 18_basics_exchange.lua。
    ["hextech.rune.last_whisper.name"] = { zh = "最后的轻语", en = "Last Whisper" },
    ["hextech.rune.last_whisper.desc"] =
        { zh = "敌方 %s 单位减少 50 护甲",
            en = "Enemy %s units lose 50 armor." },
    -- 泰坦的坚决：全兵种护甲（不带兵种，所以文案里没有 %s），见 18_basics_exchange.lua。
    ["hextech.rune.titan_resolve.name"] = { zh = "泰坦的坚决", en = "Titan's Resolve" },
    ["hextech.rune.titan_resolve.desc"] =
        { zh = "你的单位获得 30 点护甲",
            en = "Your units gain 30 armor." },

    -- === 重随、广播与提示 ===
    ["hextech.reroll.available"] = { zh = "重随该符文（本次选择限用一次）", en = "Reroll this rune (once per selection)." },
    ["hextech.reroll.used"] = { zh = "本次重随机会已使用", en = "Reroll already used for this selection." },
    -- 单人游玩（全场只有 1 名真人）时按钮文案换成这条：不限次数，见 IsUnlimitedReroll。
    ["hextech.reroll.available_solo"] = { zh = "重随该符文（单人游玩·不限次数）", en = "Reroll this rune (solo play, unlimited)." },
    -- 房主把重随次数设成 3 次时：每张卡各一次。
    ["hextech.reroll.available_three"] = { zh = "重随该符文（本次每张卡各限一次）", en = "Reroll this rune (once per card this selection)." },
    -- 房主选项页（选海克斯符文数量那一页）的「重随次数」开关。
    ["hextech.reroll_mode.label"] = { zh = "重随次数：", en = "Rerolls：" },
    ["hextech.reroll_mode.1"] = { zh = "1次", en = "1" },
    ["hextech.reroll_mode.3"] = { zh = "各1次", en = "1 each" },
    ["hextech.solo.unlimited_reroll"] = { zh = "检测到单人游玩，开启无限重随符文", en = "Single-player detected：unlimited rune rerolls enabled." },
    -- 单人局里房主点了「重随次数」那一行：无限重随关掉，改按 1 / 3 次走。
    ["hextech.solo.unlimited_reroll_off"] = { zh = "已改为按次重随：无限重随关闭", en = "Switched to per-selection rerolls：unlimited rerolls off." },
    ["hextech.reroll.failed"] = { zh = "当前没有可替换的同阶符文", en = "No eligible replacement rune is available in this tier." },
    ["hextech.bonus.broadcast"] = { zh = "$p%dName通过【%s】获得了符文：%s", en = "$p%dName gained a rune from [%s]：%s." },
    -- 赌怪一次给两张，合成一条播报，避免同一句话连刷两遍。
    ["hextech.gambling_addict.broadcast"] = { zh = "$p%dName通过【%s】获得了符文：%s 和符文：%s", en = "$p%dName gained runes from [%s]：%s and %s." },
    -- 准备背包兑现时播报，%s 为升上去的那一阶（黄金 / 棱彩）。
    ["hextech.ascend.broadcast"] = { zh = "$p%dName准备背包符文生效：本次符文升到%s", en = "$p%dName's Backpack Ready took effect：this selection is raised to %s." },
    -- 顺手的事兑现时播报：多拿的那一张由玩家自己在下一次选择里点。
    ["hextech.easy_does_it.broadcast"] = { zh = "$p%dName顺手的事符文生效：本次符文可以多拿一张", en = "$p%dName's While I'm At It：you may take one extra rune this selection." },
    ["hextech.selection.hidden_hint"] = { zh = "当前有未选择的海克斯，按'J'键展开面板", en = "You have an unselected Hextech rune. Press 'J' to open the panel." },
    -- 符文事件到点后不再自动弹面板，改为全图播报一次，提醒玩家按 J 查收。
    ["hextech.selection.ready_broadcast"] = { zh = "获得一个海克斯符文，请查收~", en = "A Hextech rune is ready, press J to claim it~" },

    -- === 顶部按钮 ===
    ["button.hextech_panel.title"] = { zh = "海克斯面板", en = "Hextech Panel" },
    ["button.hextech_panel.description"] = { zh = "查看上三/下三玩家的海克斯符文", en = "View all players' Hextech runes." },

    -- === 锻造器（交易市场 2500 购买；海克斯模式下顶掉「投资 100」那一行）===
    -- 讲解见 analysis/地图注释说明文档.md 附录 A.108
    ["market.forge.buy"] = { zh = "2500购买锻造器", en = "2500: Buy a Forge." },
    -- 锻体让价格变化后改用带参数的这一条（旧 key 保留，非海克斯/无符文时还是原样）。
    ["market.forge.buy.price"] = { zh = "%d购买锻造器", en = "%d: Buy a Forge." },
    ["market.forge.name.silver"] = { zh = "白银锻造器", en = "Silver Forge" },
    ["market.forge.name.gold"] = { zh = "黄金锻造器", en = "Gold Forge" },
    ["market.forge.name.prismatic"] = { zh = "棱彩锻造器", en = "Prismatic Forge" },
    -- 买到那一刻的队内播报（走买塔同一条 g_BroadcastToSideSeats）：%d 玩家号、%s 锻造器名。
    ["market.forge.bought"] = { zh = "$p%dName购买了%s！", en = "$p%dName bought a %s!" },
    -- 「不计代价」专用：不开面板直接给属性，所以播报要把这次拿到的属性一起带上。
    ["market.forge.bought_with_stat"] =
        { zh = "$p%dName购买了%s！%s！", en = "$p%dName bought a %s! %s!" },
    ["market.forge.failed.insufficient"] = { zh = "资金不足：购买锻造器需要 2500", en = "Not enough money: a Forge costs 2500." },
    -- 锻体打折后用这一条（%d = 当前实际价格）。
    ["market.forge.failed.insufficient.price"] = { zh = "资金不足：购买锻造器需要 %d", en = "Not enough money: a Forge costs %d." },
    -- 卡片标题的数值段：卡面标题 = 这一行 + "\n" + 兵种名（与带兵种的符文标题同排版）。
    ["market.forge.stat.damage"] = { zh = "+%s%%伤害", en = "+%s%% Damage" },
    ["market.forge.stat.rate_of_fire"] = { zh = "+%s%%攻速", en = "+%s%% Attack Speed" },
    ["market.forge.stat.health"] = { zh = "+%s%%血量", en = "+%s%% Health" },
    ["market.forge.stat.speed"] = { zh = "+%s%%移速", en = "+%s%% Move Speed" },
    ["market.forge.stat.range"] = { zh = "+%s%%射程", en = "+%s%% Range" },
    ["market.forge.stat.armor"] = { zh = "+%s护甲", en = "+%s Armor" },
    -- 单位卡（单行）与小电卡（数字单独一行）。
    ["market.forge.unit"] = { zh = "随机T%s单位", en = "Random Tier %s Unit" },
    ["market.forge.power"] = { zh = "小电额外收入\n+1", en = "Power Plant\nIncome +1" },
    -- 悬浮详情（完整句子）。
    ["market.forge.desc.damage"] = { zh = "%s单位造成的伤害提高 %s%%", en = "%s units deal %s%% more damage." },
    ["market.forge.desc.rate_of_fire"] = { zh = "%s单位的攻速提高 %s%%", en = "%s units fire %s%% faster." },
    ["market.forge.desc.health"] = { zh = "%s单位的血量提高 %s%%", en = "%s units gain %s%% more health." },
    ["market.forge.desc.speed"] = { zh = "%s单位的移动速度提高 %s%%", en = "%s units move %s%% faster." },
    ["market.forge.desc.range"] = { zh = "%s单位的射程提高 %s%%", en = "%s units gain %s%% more range." },
    ["market.forge.desc.armor"] = { zh = "%s单位获得 %s 点护甲", en = "%s units gain %s armor." },
    ["market.forge.desc.unit"] = { zh = "在基地附近生成 1 个随机 T%s 单位", en = "Spawn 1 random Tier %s unit near your base." },
    ["market.forge.desc.power"] = { zh = "每座电厂每次收入额外 +1 元", en = "Every power plant pays 1 extra money per income tick." },
    -- 超时兜底与空池提示（单位卡的到货播报走回收端的 draw.unit_received，见 A.108.14）。
    ["market.forge.timeout"] = { zh = "锻造器选择超时，已自动选择：%s", en = "Forge selection timed out; auto-picked：%s." },
    ["market.forge.no_unit"] = { zh = "锻造器：当前禁兵种设置下没有可用的随机单位", en = "Forge：no random unit is available under the current ban settings." },
    -- 掷骰狂人播报，附录 A.115.1。
    ["market.forge.dice_maniac.gained"] = { zh = "上回合“掷骰狂人”获得了 %d 个锻造器！", en = "Last round “Dice Maniac” granted %d Forge(s)!" },
    -- 回收按钮上的累计展示（每类按钮只显示本兵种的锻造器数值）。
    ["recycle.forge.prefix"] = { zh = "锻造器：%s", en = "Forge：%s" },
    ["recycle.forge.power"] = { zh = "小电+%d", en = "Power +%d" },
    -- ===== 送锻造器的三张符文（Effect = "forge_draw"，附录 A.109）=====
    ["hextech.rune.forge_draw.silver.name"] = { zh = "属性！", en = "Attributes!" },
    ["hextech.rune.forge_draw.silver.desc"] = { zh = "获得4个随机阶锻造器", en = "Gain 4 random-tier Forges." },
    ["hextech.rune.forge_draw.gold.name"] = { zh = "属性叠属性", en = "Attributes on Attributes" },
    ["hextech.rune.forge_draw.gold.desc"] = { zh = "获得6个随机阶锻造器，并有更高几率开出黄金或棱彩锻造器", en = "Gain 6 random-tier Forges, with a higher chance of Gold or Prismatic ones." },
    ["hextech.rune.forge_draw.prismatic.name"] = { zh = "属性叠属性叠属性", en = "Attributes Cubed" },
    ["hextech.rune.forge_draw.prismatic.title"] = { zh = "属性叠属性\n叠属性", en = "Attributes on\nAttributes on Attributes" },
    ["hextech.rune.forge_draw.prismatic.desc"] = { zh = "获得10个随机阶锻造器，并有更高几率开出棱彩锻造器", en = "Gain 10 random-tier Forges, with a much higher chance of Prismatic ones." },
    -- 重置！：潘多拉魔盒的同族（换符文），区别是「品质不变」——每张按自己原来的稀有度重掷。
    ["hextech.rune.reset_runes.name"] = { zh = "重置！", en = "Reset!" },
    ["hextech.rune.reset_runes.desc"] = { zh = "将你当前符文全部替换为随机符文，稀有度不变", en = "Replace all of your current runes with random runes of the same rarity." },
    ["hextech.rune.reset_runes.broadcast"] = { zh = "$p%dName选择了“重置！”：当前符文被替换为 %d 个随机符文", en = "$p%dName picked “Reset!”：current runes were replaced by %d random runes." },
    -- 来个好伙计：只影响「摆候选」那一刻，不消耗次数、可以和其他升阶效果并存。
    ["hextech.rune.rune_tier_lift.name"] = { zh = "来个好伙计", en = "A Good Buddy" },
    ["hextech.rune.rune_tier_lift.desc"] = { zh = "你后续符文选择中的一项会提升一阶", en = "One of the options in each of your later rune selections is upgraded by one tier." },
    -- 不计代价：锻造器品质整体升一阶，代价是不再展开三选一面板。
    ["hextech.rune.forge_no_choice.name"] = { zh = "不计代价", en = "At All Costs" },
    ["hextech.rune.forge_no_choice.desc"] = { zh = "你的锻造器品质会提升一阶，但你无法进行选择", en = "Your Forges are one tier better, but you no longer get to choose their stat." },
    -- 报纸壳壳（金·可重复）：敌方指定兵种血量 -25%，同一兵种可再拿一份继续叠。
    ["hextech.rune.newspaper_shell.name"] = { zh = "报纸壳壳", en = "Paper Shell" },
    ["hextech.rune.newspaper_shell.desc"] = { zh = "敌方 %s 单位血量降低 25％", en = "Enemy %s units lose 25％ health." },
    -- 未来已到（棱彩·可重复）：只对持有者生效的科技 +1，末尾标注这份符文实际解锁到哪一阶。
    ["hextech.rune.future_arrived.name"] = { zh = "未来已到", en = "The Future Has Arrived" },
    ["hextech.rune.future_arrived.desc"] = { zh = "你提前解锁更高一阶科技(T%d)", en = "You unlock the next tier of technology ahead of time (T%d)." },
    ["hextech.rune.future_arrived.desc_candidate"] = { zh = "你提前解锁更高一阶科技", en = "You unlock the next tier of technology ahead of time." },
}
