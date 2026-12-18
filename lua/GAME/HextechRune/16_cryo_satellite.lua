-- 讲解见 analysis/地图注释说明文档.md 附录 A.29

HextechRune = HextechRune or {}

-- ============ 协议授予类符文（键名即符文 Effect，04_buff.lua 按这张表派发）============
-- 新增一张协议符文：这里加一行 + 01_rune_pool.lua 加条目 + 03_text.lua 加文案，派发无需改动。
-- 表里的 Faction 同时是抽卡过滤依据（不给本阵营协议），讲解见文档 8.1。
HextechRune.ProtocolGrants = {
    -- 银·霜冻地带：盟军「冷冻卫星2级」。（冷冻卫星1/2/3 级 ↔ Lvl1/Lvl2/Lvl3）。
    grant_cryo_satellite = {
        PlayerTech = "PlayerTech_Allied_CryoSatellite_Rank2",
        SpecialPower = "SpecialPowerCryoSatelliteLvl2",
        Faction = 1, YardType = "AlliedConstructionYard" },
    -- 银·神威：2026-10-14 由「时空裂缝3级」降为「时空裂缝2级」（原 gold_divine_might）；
    -- 科技名取地编选项去掉 Purchase_ 前缀，技能名按 ProtocolEnum 的 Lvl2 档对齐。
    grant_chrono_rift = {
        PlayerTech = "PlayerTech_Allied_ChronoRift_Rank2",
        SpecialPower = "SpecialPowerChronoRiftSelectLvl2",
        Faction = 1, YardType = "AlliedConstructionYard" },
    -- 金·现金奖励：苏联协议。苏联玩家自己的基地就够解锁、符文不再额外给基地；
    cash_reward = {
        PlayerTech = "PlayerTech_Soviet_ProductionKickbacks",
        SpecialPower = "SpecialPower_ProductionKickbacks",
        Faction = 2, YardType = "SovietConstructionYard" },
    grant_desolator_bomb = {
        PlayerTech = "PlayerTech_Soviet_DesolatorBomb_Rank3",
        SpecialPower = "SpecialPower_DesolatorBomb_Level3",
        Faction = 2, YardType = "SovietConstructionYard" },
    -- 棱彩·万象天引：苏联磁力奇点，协议不分档、技能名没有 Rank 后缀。
    grant_magnetic_singularity = {
        PlayerTech = "PlayerTech_Soviet_MagneticSingularity",
        SpecialPower = "SpecialPowerMagneticSingularity",
        Faction = 2, YardType = "SovietConstructionYard" },
    -- 棱彩·太空电梯：苏联「磁力卫星3级」。科技名取地编选项去掉 Purchase_ 前缀
    grant_magnetic_satellite = {
        PlayerTech = "PlayerTech_Soviet_MagneticSatellite_Rank_3",
        SpecialPower = "SpecialPowerMagneticSatelliteLvl3",
        Faction = 2, YardType = "SovietConstructionYard" },
    -- 金·艾卡西亚的惊喜：盟军三级时空炸弹。苏联玩家靠地图外钥匙基地解锁，盟军玩家本机即通。
    grant_time_bomb = {
        PlayerTech = "PlayerTech_Allied_TimeBomb_Rank3",
        SpecialPower = "SpecialPowerTimeBombLvl3",
        Faction = 1, YardType = "AlliedConstructionYard" },
    -- 银·天皇之怒：日本「天皇协议2级」。
    grant_emperors_rage = {
        PlayerTech = "PlayerTech_Japan_EmperorsRage_Rank2",
        SpecialPower = "SpecialPowerJapanEmperorsResolve_L2",
        Faction = 3, YardType = "JapanConstructionYard" },
    -- 银·崩崩炸弹：日本「气球炸弹3级」（ProtocolEnum 的 RANK5 段）。
    grant_balloon_bomb = {
        PlayerTech = "PlayerTech_Japan_BalloonAttack_Rank3",
        SpecialPower = "SpecialPowerJapanBalloonAttack_L3",
        Faction = 3, YardType = "JapanConstructionYard" },
    -- 金·八门金锁：神州「八门金锁3级」。
    grant_celestial_em_suppress = {
        SpecialPower = "SpecialPower_Celestial_EMSuppressField_Lv3",
        Faction = 4, YardType = "CelestialConstructionYard" },
    -- 银·羲和阳炎：神州「羲和阳炎2级」。
    grant_celestial_laser_sweep = {
        SpecialPower = "SpecialPowerCelestialSatelliteLaserSweep_Lv2",
        Faction = 4, YardType = "CelestialConstructionYard" },
    -- 银·陨星天火：神州「陨星天火（天火塔）」。神州协议没有科技锁，只列技能名。
    grant_celestial_em_turret_drop = {
        SpecialPower = "SpecialPowerCelestialEMTurretDrop",
        Faction = 4, YardType = "CelestialConstructionYard" },
    -- 金·雷铸天兵：神州「雷铸天兵：万乘 lv3」。
    grant_celestial_lightning_troop_lv3 = {
        SpecialPower = "SpecialPower_CelestiallightningTroopUpgrade_Lv3",
        Faction = 4, YardType = "CelestialConstructionYard" },
    -- 银·巡逻中队：盟军「侦查扫描」。科技名取地编选项去掉 Purchase_ 前缀。
    grant_allied_satellite_sweep = {
        PlayerTech = "PlayerTech_Allied_SatelliteSweep",
        SpecialPower = "SpecialPowerSatelliteSweep",
        Faction = 1, YardType = "AlliedConstructionYard" },
    -- 金·泷泽萝拉哒：苏联「轨道垃圾 3 级」。
    grant_soviet_orbital_refuse_rank3 = {
        PlayerTech = "PlayerTech_Soviet_OrbitalRefuse_Rank3",
        SpecialPower = "SpecialPowerOrbitalRefuse_Rank3",
        Faction = 2, YardType = "SovietConstructionYard" },
}

-- 钥匙基地的停泊点，实测确认在地图外。
HextechRune.ProtocolYardOffmapX = 3324.27
HextechRune.ProtocolYardOffmapY = 8979.87

-- 钥匙基地的名字按「阵营 + 持有者」：同一方的多张协议卡共用一把钥匙（盟军神威 / 冷冻卫星 /
-- 时空炸弹，苏联现金奖励 / 投毒 / 磁力奇点，神州八门金锁 / 羲和阳炎），已经有就不再生成第二栋。
function GetHextechProtocolYardName(playerName, faction)
    return "HextechProtocolYard_" .. faction .. "_" .. playerName
end

-- 禁用走 HELD 位而不是 UNPACKING：HELD 是本图开局永久禁用 NANO1/NANO2 用的同一位。
function HextechRune.DisableProtocolYard(yardName)
    local yard = GetObjectByScriptName(yardName)
    if yard ~= nil then
        -- 脚本生成的建筑会挂 UNPACKING（建造 / 展开期）状态位。先清掉让建筑算落成，
        -- 再挂 HELD 才是「已落成但禁用」的最终态（否则展开流程会把 HELD 改回去）。
        ExecuteAction("UNIT_CHANGE_OBJECT_STATUS", yard, "UNPACKING", 0)
    end
    ExecuteAction("NAMED_SET_DISABLED", yardName, "HELD", 1)
end

-- playerIndex 为 nil 表示场地中间的 AI 阵营（PlyrCivilian/PlyrCreeps）：这类侧没有自己的
-- Player_N_Start 航点，借 Player_1_Start 读一下地面高度就行（归属只由 team 参数决定）。
function HextechRune:EnsureProtocolYard(playerName, grant, playerIndex, keepUsable)
    -- 本阵营的协议本来就不生成钥匙基地。抽卡侧已经过滤掉「自己阵营的协议符文」，
    -- 这里留着是第二道保险（例如别处直接调用 GrantProtocolToPlayer 时）。
    if playerIndex ~= nil and g_PlayerSide ~= nil
        and g_PlayerSide[playerIndex] == grant.Faction then
        return
    end
    local name = GetHextechProtocolYardName(playerName, grant.Faction)
    if GetObjectByScriptName(name) ~= nil then
        return
    end
    local waypoint = "Player_1_Start"
    if playerIndex ~= nil then
        waypoint = "Player_" .. playerIndex .. "_Start"
    end
    -- 直接按坐标在地图外生成建造厂建筑本体（不走 CREATE_NAMED_..._AT_WAYPOINT 那条
    local wp = exWaypointGetPos(waypoint)
    local z = 0
    if wp ~= nil and wp[3] ~= nil then
        z = wp[3]
    end
    ExecuteAction("UNIT_SPAWN_NAMED_LOCATION_ORIENTATION", name, grant.YardType,
        playerName .. "/team" .. playerName,
        { X = self.ProtocolYardOffmapX, Y = self.ProtocolYardOffmapY, Z = z }, 0)
    local yard = GetObjectByScriptName(name)
    if yard == nil then
        return
    end
    if keepUsable then
        return
    end
    SchedulerModule.delay_call(HextechRune.DisableProtocolYard, 3, { name })
end

-- 赋予手法与 04_buff.lua 的 GrantCashRewardProtocol 相同：先解掉科技显式锁，否则授予后图标仍置灰
-- （神州协议没有科技锁，PlayerTech 缺省时跳过这一步）。
-- 授予对象既可以是玩家（Player_N），也可以是场地中间的 AI 阵营（PlyrCivilian/PlyrCreeps）。
function HextechRune:GrantProtocolToPlayer(playerName, grantKey, playerIndex, skipYard)
    local grant = self.ProtocolGrants[grantKey]
    if grant == nil then
        return
    end
    -- 符文侧给的协议（万象天引 → 苏联磁力奇点）：只给协议本体（科技 + 原生技能）
    if playerIndex ~= nil and grantKey == "grant_magnetic_singularity" then
        g_MagneticSingularityViaRune = g_MagneticSingularityViaRune or {}
        g_MagneticSingularityViaRune[playerIndex] = true
    end
    local previous = SetWorldBuilderThisPlayer(1)
    -- 继承时基地已经由引擎转交给新玩家，不再按新玩家名字生成第二栋。
    if not skipYard then
        self:EnsureProtocolYard(playerName, grant, playerIndex)
    end
    if grant.PlayerTech ~= nil then
        ExecuteAction("PLAYER_LOCK_PLAYER_TECH", playerName, grant.PlayerTech, 0)
    end
    ExecuteAction("PLAYER_GRANT_SPECIAL_POWER", grant.SpecialPower, playerName)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName,
        grant.SpecialPower, "Available")
    ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", playerName,
        grant.SpecialPower, 0)
    SetWorldBuilderThisPlayer(previous)
    -- 神州钥匙基地会解锁中继站（CelestialOutpost）的 F 升级按钮；授予后立刻再禁一遍。
    if grant.Faction == 4 and PureDrawDisableAllCelestialOutpostUpgradeButtons ~= nil then
        PureDrawDisableAllCelestialOutpostUpgradeButtons()
    end
    if grantKey == "grant_allied_satellite_sweep" then
        if g_OnSatelliteSweepProtocolAcquired ~= nil then
            g_OnSatelliteSweepProtocolAcquired(playerIndex)
        end
        if g_SyncSatelliteSweepToAISeats ~= nil and g_SeatSideTable ~= nil then
            g_SyncSatelliteSweepToAISeats(g_SeatSideTable[playerIndex])
        end
        -- 这里 2 帧后再补禁一次。
        if g_SatelliteSweepLocked ~= nil and g_SatelliteSweepLocked[playerIndex] ~= nil then
            SchedulerModule.delay_call(HextechRune.ReapplySatelliteSweepLock, 2,
                { playerIndex })
        end
    end
    -- 技能实例由 GRANT 延迟创建，同帧的 Available 可能只改到全局禁用记录，下一帧再解禁一次。
    if grant.PlayerTech == nil then
        SchedulerModule.delay_call(HextechRune.ReunlockSpecialPower, 1,
            {playerName, grant.SpecialPower})
    else
        SchedulerModule.delay_call(HextechRune.ReunlockProtocol, 1,
            {playerName, grant.PlayerTech, grant.SpecialPower})
    end
end

function HextechRune.ReapplySatelliteSweepLock(playerIndex)
    if playerIndex == nil or g_SatelliteSweepLocked == nil
        or g_SatelliteSweepLocked[playerIndex] == nil then
        return
    end
    if g_SatelliteSweepCurrentRound ~= nil
        and g_SatelliteSweepCurrentRound() >= (g_SatelliteSweepUnlockRound or 3) then
        return
    end
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", "Player_" .. playerIndex,
        g_SatelliteSweepPower, "Disabled")
end

function HextechRune:GrantProtocol(playerIndex, grantKey)
    self:GrantProtocolToPlayer("Player_" .. playerIndex, grantKey, playerIndex)
end

-- 退出继承：协议是逐玩家授予的，必须给继承者重新授予科技/技能；基地已自动转交，不再重建。
-- 落墨 / 一言九鼎 不走这里：它们是「拿一份发一份」，在 TransferPlayerSlotRunes 里逐份补发，
-- 详见那里的注释（每份都要发，不能按 Effect 去重）。
function HextechRune:IsInheritedProtocolRune(rune)
    if rune == nil then
        return false
    end
    if self.ProtocolGrants[rune.Effect] ~= nil then
        return true
    end
    return rune.Effect == "grant_free_trade"
        or rune.Effect == "grant_mass_production"
end

function HextechRune:ReregisterInheritedProtocol(playerIndex, rune)
    if rune == nil then
        return
    end
    local effect = rune.Effect
    if self.ProtocolGrants[effect] ~= nil then
        self:GrantProtocolToPlayer("Player_" .. playerIndex, effect, playerIndex, true)
    elseif effect == "grant_free_trade" then
        self:GrantFreeTrade(playerIndex)
    elseif effect == "grant_mass_production" then
        self:GrantMassProduction(playerIndex, true)
    end
end

-- 延迟解禁：只补解锁与可用性，不再重复 GRANT（重复授予会把冷却打回原形）。
function HextechRune.ReunlockProtocol(playerName, playerTech, specialPower)
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_LOCK_PLAYER_TECH", playerName, playerTech, 0)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName, specialPower, "Available")
    ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", playerName, specialPower, 0)
    SetWorldBuilderThisPlayer(previous)
end

-- 只补技能那两项的延迟解禁：神州协议没有科技锁（PlayerTech 缺省）。
function HextechRune.ReunlockSpecialPower(playerName, specialPower)
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_SPECIAL_POWER_AVAILABILITY", playerName, specialPower, "Available")
    ExecuteAction("PLAYER_SET_SPECIAL_POWER_COUNTDOWN", playerName, specialPower, 0)
    SetWorldBuilderThisPlayer(previous)
end

-- 只解科技锁的延迟解禁（被动协议没有技能按钮，不能走 ReunlockProtocol 的技能那两步）。
function HextechRune.ReunlockPlayerTech(playerName, playerTech)
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_LOCK_PLAYER_TECH", playerName, playerTech, 0)
    SetWorldBuilderThisPlayer(previous)
end

-- 讲解见 analysis/地图注释说明文档.md 8.2（没有技能按钮；钥匙基地见下一行）
HextechRune.MassProductionPlayerTech = "PlayerTech_ProductionBonus_Soviet"
HextechRune.MassProductionYard = { Faction = 2, YardType = "SovietConstructionYard" }

function HextechRune:GrantMassProduction(playerIndex, skipYard)
    local playerName = "Player_" .. playerIndex
    local alreadyMarked = false
    if g_ProductionBonus_SovietGet ~= nil
        and g_ProductionBonus_SovietGet[playerIndex] == 1 then
        alreadyMarked = true
    end
    -- 顺序与 GrantProtocolToPlayer 一致：先把钥匙基地立起来，再解科技锁。
    local previous = SetWorldBuilderThisPlayer(1)
    if not skipYard then
        self:EnsureProtocolYard(playerName, self.MassProductionYard, playerIndex)
    end
    ExecuteAction("PLAYER_LOCK_PLAYER_TECH", playerName,
        self.MassProductionPlayerTech, 0)
    SetWorldBuilderThisPlayer(previous)
    SchedulerModule.delay_call(HextechRune.ReunlockPlayerTech, 1,
        {playerName, self.MassProductionPlayerTech})
    SchedulerModule.delay_call(HextechRune.ReunlockPlayerTech, 60,
        {playerName, self.MassProductionPlayerTech})
    local techEventFired = false
    if g_ProductionBonus_SovietGet == nil then
        g_ProductionBonus_SovietGet = {}
    end
    if g_ProductionBonus_SovietGet ~= nil then
        techEventFired = g_ProductionBonus_SovietGet[playerIndex] == 1
        g_ProductionBonus_SovietGet[playerIndex] = 1
    end
    -- 与苏联玩家自己点出这条协议同一句播报；引擎若已经派人来过，就不要再播一遍。
    if not alreadyMarked and not techEventFired then
        local sideName = ""
        if PlayerSideName ~= nil and PlayerSideName[playerName] ~= nil then
            sideName = PlayerSideName[playerName]
        end
        exMessageAppendToMessageArea(Localization.get(
            "upgrade.tech.production_bonus_soviet", sideName, playerIndex))
    end
end

-- 讲解见 analysis/地图注释说明文档.md 8.6（走正常获取协议流程，但不发基地车）
HextechRune.FreeTradePlayerTech = "PlayerTech_ProductionBonus_Allies"

function HextechRune:GrantFreeTrade(playerIndex)
    local playerName = "Player_" .. playerIndex
    -- 自由贸易的持有判定就是 Upgrade.lua 生成的那块地标墙块 PlayerA_<i>，
    local markerName = "PlayerA_" .. playerIndex
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_LOCK_PLAYER_TECH", playerName,
        self.FreeTradePlayerTech, 0)
    local createdHere = false
    if GetObjectByScriptName(markerName) == nil then
        local computerPlayer = "PlyrCivilian"
        if PlayerToComputer ~= nil and PlayerToComputer[playerName] ~= nil then
            computerPlayer = PlayerToComputer[playerName]
        end
        ExecuteAction("CREATE_NAMED_ON_TEAM_AT_WAYPOINT", markerName,
            "AlliedWallPiece", computerPlayer .. "/team" .. computerPlayer,
            "jiaoyidian")
        createdHere = GetObjectByScriptName(markerName) ~= nil
    end
    SetWorldBuilderThisPlayer(previous)
    -- 引擎若自己已经把标记建出来（说明协议事件照常触发了），就不要再播一遍。
    if createdHere then
        local sideName = ""
        if PlayerSideName ~= nil and PlayerSideName[playerName] ~= nil then
            sideName = PlayerSideName[playerName]
        end
        exMessageAppendToMessageArea(Localization.get(
            "upgrade.tech.production_bonus_allied", sideName, playerIndex))
    end
end

-- 讲解见 analysis/地图注释说明文档.md 8.7（金·AT立场：每回合给本人载具/舰船套纳米护盾）。
-- 实测口径：这件武器只对载具与舰船生效，步兵/飞机怎么调都不出盾，所以这张卡只开放这两个兵种。
HextechRune.AtFieldShieldWeapon = "PlayerPowerPointDefenseDronesWeapon_Individual"
-- 目标兵种就写在 rune.UnitType 上，滤网直接取 UnitTypeFilters[UnitType]。
HextechRune.AtFieldShielded = HextechRune.AtFieldShielded or {}
HextechRune.AtFieldShieldedRound = nil

function HextechRune:GetAtFieldFireAnchor(sideIndex, unit)
    local anchor = T74
    if sideIndex == 8 then
        anchor = T84
    end
    if anchor == nil or not ObjectIsAlive(anchor) then
        anchor = nil
        if sideIndex == 7 or sideIndex == 8 then
            anchor = g_GetSideScanAnchor(sideIndex)
        end
    end
    if anchor == nil or not ObjectIsAlive(anchor) then
        anchor = unit
    end
    return anchor
end

function HextechRune:ApplyAtFieldShieldToUnit(unit, sideIndex)
    if unit == nil or not ObjectIsAlive(unit) then
        return
    end
    local anchor = self:GetAtFieldFireAnchor(sideIndex, unit)
    local x, y, z = ObjectGetPosition(unit)
    ObjectCreateAndFireTempWeaponToTarget(anchor, self.AtFieldShieldWeapon,
        { X = x, Y = y, Z = z }, unit)
end

function HextechRune:ApplyAtFieldShields()
    if P == nil or self.BattleUnitAssignments == nil then
        return
    end
    local round = self.CurrentRound or 0
    if self.AtFieldShieldedRound ~= round then
        self.AtFieldShielded = {}
        self.AtFieldShieldedRound = round
    end
    for playerIndex = 1, 8, 1 do
        self:EnsurePlayerRuneState(playerIndex)
        local owned = self.PlayerOwnedRunes[playerIndex]
        for runeIndex = 1, getn(owned), 1 do
            local rune = owned[runeIndex]
            if rune.Effect == "at_field" and rune.UnitType ~= nil then
                self:ApplyAtFieldShieldsForType(playerIndex, rune.UnitType, round)
            end
        end
    end
end

function HextechRune:ApplyAtFieldShieldsForType(playerIndex, unitType, round)
    local filter = self.UnitTypeFilters[unitType]
    local sideIndex = self:GetPlayerSideIndex(playerIndex)
    if filter == nil or sideIndex == nil then
        return
    end
    local units, count = g_SideFindObjects(sideIndex, nil, filter)
    for i = 1, count, 1 do
        local unit = units[i]
        local objectId = ObjectGetId(unit)
        local assignment = self.BattleUnitAssignments[objectId]
        if assignment ~= nil and assignment.PlayerIndex == playerIndex
            and ObjectIsAlive(unit) and self.AtFieldShielded[objectId] ~= round then
            self.AtFieldShielded[objectId] = round
            self:ApplyAtFieldShieldToUnit(unit, sideIndex)
        end
    end
end

-- ============ 协议进度类符文：落墨（银） / 一言九鼎（棱彩）============
-- 落墨  ：+1 协议点，解锁下一层协议；可重复。
-- 一言九鼎：+9 协议点，解锁 5 层协议；不可重复（见 01_rune_pool.lua 的 NonRepeatableRuneIds）。
--
-- 两条都不挂单位、不留持续 BUFF，拿到就当场结算一次。
-- **不做任何累计记账**：协议点多出来在游戏里没有副作用，所以重复拿、继承多份就重复发，
-- 不需要「按持有份数重算总量」那套。唯一必须记的只有协议层数：
-- exUnlockPlayerGenericRankTech 是「开到第几行」的绝对值接口，不知道当前第几行就会把层数调低。
HextechRune.ProtocolPointRunes = {
    protocol_point_ink = { Points = 1, Rows = 1 },
    protocol_point_nine = { Points = 9, Rows = 5 },
}

-- 协议层数只能靠 exUnlockPlayerGenericRankTech(玩家, 开到第几行) 往上推，引擎没有读取接口，
-- 只能自己记。死亡模式在第 3 回合由 DeathMode_GivePowerPoint 一次性开到 10 行，
-- 所以该模式下一开始就记成 10，避免随后被符文「解锁下一层」调到更低的层数。
HextechRune.RankTechRows = HextechRune.RankTechRows or {}
HextechRune.RankTechRowCap = 10

function HextechRune:GetRankTechRows(playerIndex)
    if self.RankTechRows[playerIndex] == nil then
        if g_GameMode == 2 then
            self.RankTechRows[playerIndex] = self.RankTechRowCap
        else
            self.RankTechRows[playerIndex] = 1
        end
    end
    return self.RankTechRows[playerIndex]
end

-- 读协议点：引擎没有 getter，只能穷举比较。
-- 读到 20 点还比不出来就返回 -1，调用方跳过本次加点，宁可不给也不乱给。
function HextechRune:GetPlayerPowerPoints(playerName)
    local previous = SetWorldBuilderThisPlayer(1)
    for i = 0, 20, 1 do
        if EvaluateCondition("PLAYER_HAS_COMPARISON_POWER_POINTS", playerName, "EQ", i) then
            SetWorldBuilderThisPlayer(previous)
            return i
        end
    end
    SetWorldBuilderThisPlayer(previous)
    return -1
end

-- 加协议点：必须先把上限抬够，否则设置值会被夹掉（默认上限只有 7，一言九鼎一次给 9 点就超了）。
-- 上限地板取 10：死亡模式要发到 7 点、协议树本身 9~10 行，压低上限会把那边的点数一起夹掉。
function HextechRune:GrantPlayerPowerPoints(playerName, amount)
    if amount <= 0 then
        return 0
    end
    local current = self:GetPlayerPowerPoints(playerName)
    if current < 0 then
        return 0
    end
    local target = current + amount
    local maxPoints = target
    if maxPoints < 10 then
        maxPoints = 10
    end
    local previous = SetWorldBuilderThisPlayer(1)
    ExecuteAction("PLAYER_SET_MAX_PLAYER_POWER_POINTS", playerName, maxPoints)
    ExecuteAction("PLAYER_SET_PLAYER_POWER_POINTS", playerName, target)
    SetWorldBuilderThisPlayer(previous)
    return amount
end

-- 解锁协议层数：exUnlockPlayerGenericRankTech 的参数是「开到第几行」，取值范围 [2, 10]。
function HextechRune:UnlockRankTechRows(playerIndex, rows)
    if rows <= 0 then
        return 0
    end
    local unlocked = self:GetRankTechRows(playerIndex)
    local target = unlocked + rows
    if target > self.RankTechRowCap then
        target = self.RankTechRowCap
    end
    if target < 2 then
        target = 2
    end
    local previous = SetWorldBuilderThisPlayer(1)
    exUnlockPlayerGenericRankTech("Player_" .. playerIndex, target)
    SetWorldBuilderThisPlayer(previous)
    self.RankTechRows[playerIndex] = target
    return target - unlocked
end

-- 符文赠送的防御塔（白银：安全套 / 大樱井）：与交易市场买到的塔同型号、同属性收尾，
-- 差别只有两点：不扣钱、不登记 g_BuyTowerId（所以不占市场那座塔的唯一名额）。
g_HextechGrantedTowerSpecs = {
    ["JapanPointShieldControlTower"] = { Health = 5500 },
    ["JapanKamikazeCommandTower"] = { Health = 9000 },
}

-- 护盾投射塔：与 BuyJapanPointShieldControlTower 一模一样，
-- 走 g_GetMarketTowerPos（前排塔 X + 向 Y 侧偏 84.5）。
function HextechRune:GetGrantedShieldTowerPos(playerIndex)
    local fallbackX = 2900
    if g_IsAngelSeat(playerIndex) then
        fallbackX = 4150
    end
    local pos = g_GetMarketTowerPos(playerIndex, 84.5, fallbackX, 3187)
    return { X = pos.X, Y = pos.Y, Z = 210 }
end

-- 樱花井：与 BuyJapanKamikazeCommandTower 一模一样，
-- 前排塔沿走廊往后 126.75（恶魔向 -X、天使向 +X）。
function HextechRune:GetGrantedSakuraWellPos(playerIndex)
    local behindDirection = -1
    local pos = { X = 2773.25, Y = 3102.5, Z = 210 }
    if g_IsAngelSeat(playerIndex) then
        behindDirection = 1
        pos = { X = 4276.75, Y = 3102.5, Z = 210 }
    end
    local frontTower = BtnChoiceDialogEventFunc_GetFrontDefenseTower(playerIndex)
    if ObjectIsAlive(frontTower) then
        local towerX, towerY, towerZ = ObjectGetPosition(frontTower)
        pos = { X = towerX + behindDirection * 126.75, Y = towerY, Z = towerZ }
    end
    return pos
end

function HextechRune:GrantDefenseTower(playerIndex, typeName)
    local spec = g_HextechGrantedTowerSpecs[typeName]
    if spec == nil then
        return nil
    end
    local playerOwn = "PlyrCivilian"
    if g_IsAngelSeat(playerIndex) then
        playerOwn = "PlyrCreeps"
    end
    local pos
    if typeName == "JapanPointShieldControlTower" then
        pos = self:GetGrantedShieldTowerPos(playerIndex)
    else
        pos = self:GetGrantedSakuraWellPos(playerIndex)
    end
    local id = exCreateObject({
        ObjectType = FastHash(typeName),
        TeamName = playerOwn .. "/team" .. playerOwn,
        Position = pos,
        Angle = 0,
        Health = spec.Health,
    })
    local tower = GetObjectById(id)
    if typeName == "JapanPointShieldControlTower" then
        ObjectLoadAttributeModifier(tower, 'AttributeModifier_BoxRateOfFireUp', 999999)
        ObjectLoadAttributeModifier(tower, 'AttributeModifier_BoxRangeUp', 999999)
    else
        -- 樱花井射程 +50%；塔不会移动，视野必须同步放大才能真正打到。
        if not g_JapanKamikazeCommandTowerRangeX15Modifier then
            g_JapanKamikazeCommandTowerRangeX15Modifier = exAttributeModifierCreate(
                { RANGE = 1.5, VISION = 1.5 }, 1)
        end
        ObjectLoadAttributeModifier(tower, g_JapanKamikazeCommandTowerRangeX15Modifier)
    end
    BtnChoiceDialogEventFunc_FinishMarketTower(id)
    return id
end

-- 选符当场、以及退出继承，都只调这一个：拿一份就发一份。
function HextechRune:GrantProtocolPointRune(playerIndex, rune)
    if rune == nil then
        return
    end
    local grant = self.ProtocolPointRunes[rune.Effect]
    if grant == nil then
        return
    end
    self:GrantPlayerPowerPoints("Player_" .. playerIndex, grant.Points)
    self:UnlockRankTechRows(playerIndex, grant.Rows)
end
