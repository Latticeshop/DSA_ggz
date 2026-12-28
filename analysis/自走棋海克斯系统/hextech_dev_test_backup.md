# 海克斯符文：开局测试事件（开发用，已按发版要求删除）

> **2026-12-28 再次回贴（当前测试态）**：按用户要求把 §1 四处代码重新贴回源码并同步 `ScriptsData.json`。
> 当前三张测试卡改为 **来个好伙计**（`gold_rune_tier_lift`）/ **未来已到**
> （`prismatic_future_arrived`）/ **鸡汤来咯**（`silver_chicken_soup`），
> `OpeningTestRounds = 1`（只第 1 回合发一次）。发版前仍按 §3 清理。

> **2026-12-22 已按用户要求回贴（当前为测试态）**：`02_event.lua` / `19_extra.lua` 四处代码已恢复，
> 并已 `sync_scriptsdata.py` 回填 4v4 的 `ScriptsData.json`。当前四选一测试卡 =
> 准备背包 / 顺手的事 / **超级要塞**（`silver_giga_fortress`）/ **未来已到**（`prismatic_future_arrived`）
> —— 原来的精挑细选、潘多拉魔盒换成了后两张。发版前仍按 §3 清理。

> **此前状态（2026-12 发版态）：源码已全部删净（未回贴）。**
> 删除清单（`02_event.lua` / `19_extra.lua`，用 `analysis/tools/strip_opening_test.py` 一次删完）：
> `EnableOpeningRealTest` / `OpeningTestRounds` / `OpeningTestTriggered`（02_event 顶部开关）、
> `OpeningTestRuneIds` + `OpeningTestTargetOverrides` + `BuildOpeningTestFallbackCandidate` +
> `ApplyOpeningTestTargetOverride` + `ShowOpeningTestEvent`（02_event 整段）、
> `OnRoundBegin` 里的测试派发分支、`19_extra.lua` 的 `FindRuneById` / `OpeningTestUnitTypes` /
> `GetOpeningTestUnitType`。
> 判据（应无任何输出）：
> `grep -rn "OpeningTest\|EnableOpeningRealTest\|ShowOpeningTestEvent\|FindRuneById" lua/`
> 顺带把「空转探针」整段删了（不是关掉）：`lua/LUABOX/MOCROCONTROL/MICROINI_0.lua` 里
> `g_BomberFallbackProbeOn` / `g_BomberFallbackProbeNextFrame` / `g_BomberFallbackStallBySide` /
> `g_BomberFallbackCandidateBySide` 四个全局与 `[BMB]` 打点块全部删除（实测正常，测试遗留，
> 见《地图注释说明文档》A.124.2）。
> 删除后去注释体积：`02_event.lua` 已从 64979 B 降到 6 万出头（不再挤在榜首），
> 目前最紧的是 `04_buff.lua` **64973 B**（余 563）。
> **要再测就照抄 §1 把四处一起贴回**，再跑一次 `sync_scriptsdata.py`。
>
> 上一轮（发版前最后一测）卡组 = **来个好伙计 + 兵临城下 + 钱钱！**（见《地图注释说明文档》A.121）
> `OpeningTestRuneIds = { "gold_rune_tier_lift", "prismatic_city_siege", "gold_free_trade" }`
> —— 一次测试同时覆盖：①来个好伙计（本页随机一张卡升一阶）；②兵临城下（交易市场 5 座氪金塔
> 各一个、埃奎斯两个、不占购买名额、可重复）；③钱钱！（自由贸易协议，测试卡跳过阵营判定）。
> 上一轮的「虚幻武器 / 报纸壳壳」测试卡已下架（代码都在，只是不作为测试卡出现）。
> 那一轮的实际体积（`sync_scriptsdata.py` 自动去注释后，硬上限 65536 B）：
> `02_event.lua` **64979 B**（余 557）、`04_buff.lua` **64973 B**（余 563）、
> `CenterTopBtnFunc.lua` 64480 B、`19_extra.lua` 约 34 KB。
> **别往 `02_event.lua` / `04_buff.lua` 再加东西**（能挪的挪去 `19_extra.lua`）。
>
> 上一版（发版态）记录：**已删除**，最后验证通过的版本是**四选一**，四张候选是
> `silver_prepare_backpack`（准备背包）/ `silver_easy_does_it`（顺手的事）/
> `silver_careful_selection`（精挑细选）/ `prismatic_pandora_box`（潘多拉魔盒），
> 实测正常（潘多拉被选中时槽里只有它自己 → 只换出 1 张棱彩）。
> 源码里四处已全部删净：`EnableOpeningRealTest` / `OpeningTestRounds` / `OpeningTestTriggered`、
> `OpeningTestRuneIds` + `ShowOpeningTestEvent`、`OnRoundBegin` 里的触发分支、
> `19_extra.lua` 的 `FindRuneById`。判据：
> `grep -n "OpeningTest\|EnableOpeningRealTest\|ShowOpeningTestEvent\|FindRuneById" lua/GAME/HextechRune/*.lua`
> 无输出。**要恢复就直接照抄 §1，四处一起贴回。**
>
> **历史恢复记录（更早一次 · 三张）**：按"再测开局符文"的要求把 §1 四处重新贴入源码，候选改成 **3 张**：
> `prismatic_nine_words`（一言九鼎：+9 协议点 / 开 5 层协议）/ `silver_prepare_backpack`（准备背包）/
> `silver_easy_does_it`（顺手的事）。`ShowOpeningTestEvent` 函数体仍是 §1 的四选一版本，只是
> `OpeningTestRuneIds` 少一条 —— 张数由表长决定，界面会按实际张数居中，重随按钮同样安全。
> 贴回后去注释体积：`02_event.lua` **62021 B**（上限 65536 B，余 3515 B）、`19_extra.lua` 约 12 KB；
> `python analysis/tools/sync_scriptsdata.py` 已回填 4v4 的 `ScriptsData.json`。
>
> 相关的规则改动见《地图注释说明文档》**A.89**（潘多拉只换面板可见符文、赌怪/潘多拉整局一次、
> 奖励链预算、四选一测试事件、5 张上限的穷举结论）。

> **历史（2026-12 最新一轮，测试态）：万能瞄准镜 + 超时空突袭（K 键版）+ 最后的轻语**
> `OpeningTestRuneIds = { "prismatic_scope", "prismatic_chrono_raid", "prismatic_last_whisper" }`
> （`02_event.lua`）。`OpeningTestTargetOverrides` 仍留着 `gold_ascension = "AlliedAntiInfantryVehicle"`，
> 但名单里已经没有登神，这条对本次测试完全不生效（下次切回登神测目标时直接改名单即可）。
>
> **这一轮主要看卡面标题排版**：三张卡都是五字标题，改版后应当**字号 14、偏移 +26、文字左边
> X 完全一致**（万能瞄准镜与最后的轻语都是两行标题=名字+兵种，超时空突袭是单行）。
> 验收点：①三张卡标题视觉上一样大、一样居中；②万能瞄准镜第二行显示「载具」；③与旧版对比
> 不再出现「瞄准镜字小 / 超时空突袭偏右」。口径见《地图注释说明文档》A.11.21 的「现状」段。
>
> - **万能瞄准镜**（`prismatic_scope`，棱彩 · Effect `range_prismatic`，`NeedsUnitType = true`）：
>   兵种射程 +50％。测试卡固定兵种 = **载具**（`OpeningTestUnitTypes`，新加的一行）。
>   验收点：①卡面第一行「万能瞄准镜」、第二行「载具」；②拿到后己方载具射程明显变长；
>   ③该符文在 2026-12 之前字号是 10，本轮并到 14 档。
> - **超时空突袭**（`prismatic_chrono_raid`，棱彩 · Effect `grant_chrono_raid`）：符文专属 K 键技能，
>   与第三个按钮完全独立（不读 `g_AlliedSuperWeaponBuilt`、不碰按钮冷却表），3 回合冷却。
>   实现在 `19_extra.lua`，K 键入口在 `ExtraCommand.lua`。
>   验收点：①拿到后屏幕上方出现「按'K'键发动超时空突袭」；②按 K → 消息区出现「使用超时空突袭」、
>   听到超时空音效、本方坦克被空投到中央；③按钮置灰/高亮状态**完全不受影响**（两套冷却独立）；
>   ④放完提示消失，第 3 个回合开始后重新出现；⑤同一帧连点 K 只放一次。见《地图注释说明文档》A.101.1。
> - **最后的轻语**（`prismatic_last_whisper`，棱彩 · Effect `last_whisper`，`NeedsUnitType = true`）：
>   削**敌方该兵种**的护甲值（并进 `ApplyArmorToAssignment` 的换算，不逐单位挂 buff）。
>   测试卡固定兵种 = **载具**：`19_extra.lua` 的 `HextechRune.OpeningTestUnitTypes`，
>   由 `GetOpeningTestUnitType` 取（该兵种被禁时自动退回随机可抽兵种）。
>   验收点：①卡面显示「…敌方载具单位…」；②拿到后打对方载具，伤害明显变高（护甲值下降）；
>   ③其它兵种不受影响。
> - **已注释掉**：大生产（`prismatic_mass_production`）。实测只给苏联基地车钥匙 + 解科技锁，
>   非苏联玩家看不出降价效果，整条先从 `01_rune_pool.lua` 注释掉（`NonRepeatableRuneIds` 同名项一并注释），
>   派发与继承链路保留。恢复时放开池条目那几行即可，见 A.101.2。
>
> **历史（上一轮，测试态）：一言九鼎 + 超时空突袭 + 最后的轻语**
> `OpeningTestRuneIds = { "prismatic_nine_words", "prismatic_chrono_raid", "prismatic_last_whisper" }`
> （一言九鼎 = +9 协议点、解锁 5 层协议，见 `16_cryo_satellite.lua`）。
>
> **历史（上上轮，测试态）：一言九鼎 + 万象天引 + 炽燃利息**
> `OpeningTestRuneIds = { "prismatic_nine_words", "prismatic_myriad_pull", "gold_combustion_interest" }`。
>
> - **万象天引**（`prismatic_myriad_pull`，金 · Effect `grant_magnetic_singularity`）：发苏联
>   「磁力奇点」协议 —— 走 `16_cryo_satellite.lua` 的 `GrantProtocolToPlayer`（地图外钥匙基地 +
>   `PLAYER_LOCK_PLAYER_TECH` 解科技锁 + `PLAYER_GRANT_SPECIAL_POWER`）。**这是符文侧的获取**，
>   只给协议本体，不解锁第三个按钮「信标伊尔」（见《地图注释说明文档》A.99.7）。
>   验收点：①卡面正常；②拿到后地图外出现苏联钥匙基地、磁力奇点技能可放；③**第三个按钮不出现**信标伊尔。
> - **登神**（历史验收点，留档）：目标固定盟军 ACV 后，`RuneTargetFamilies` 把
>   `AlliedAntiInfantryVehicle` 与 `AlliedAntiInfantryVehicle_Ground`（`_Transport`）算同一家族，
>   陆军/海军哪个形态都能登神，层数也按家族合并计数（见《地图注释说明文档》A.95 与本文件 §5）。
> - **炽燃利息**（`gold_combustion_interest`，金 · 不带兵种）：敌方每个战斗单位死亡时，
>   给本方每名持有者各发一份钱、并在死亡位置飘一次字（`17_death_triggers.lua` 的
>   `PayCombustionInterest`，金额取经济倍率的动态值）。验收点：战斗中打死对方单位能看到钱数跳字、
>   自己的资金同步上涨；清场（9 回合起每 7 回合）杀的是 AI 单位，不在此列。
>
> **历史（再上一轮，测试态）：本轮测三张协议授予符文** —— 同一套「地图外钥匙基地 + 授予协议技能」链路：
> `testRuneIds = { "silver_emperors_rage", "silver_balloon_bomb", "gold_frost_zone" }`，
> `testUnitTypeByIndex` 仍留着（三张都不带 `NeedsUnitType`，会被自动清成 nil），
> `testTargetOverrides` 空着（没有随机指向单位的卡），`OpeningTestRounds = 1`。
>
> - **银·天皇之怒**（日本「天皇协议2级」）：`PlayerTech_Japan_EmperorsRage_Rank2` +
>   `SpecialPowerJapanEmperorsResolve_L2`。注意科技名 Rage、技能名 Resolve，不是同一个词。
> - **银·崩崩炸弹**（日本「气球炸弹3级」）：`PlayerTech_Japan_BalloonAttack_Rank3` +
>   `SpecialPowerJapanBalloonAttack_L3`。
> - **金·霜冻地带**（盟军「冷冻卫星2级」）：`PlayerTech_Allied_CryoSatellite_Rank2` +
>   `SpecialPowerCryoSatelliteLvl2`。就是原来注释掉没上线的「冷冻卫星」，降为 2 级后改名上线。

>
> 三张的验收点一致：①地图外多出/复用一把该阵营的钥匙基地（`HextechProtocolYard_<阵营>_<玩家名>`，
> 落在 `3324.27, 8979.87`，53 帧后被 HELD 禁用、造不出兵）；②技能按钮出现且**不是置灰**；
> ③退出继承（落墨 / 继承槽位）后技能仍在。三张都是**阵营互斥**的——非日本座席才有日本那两张，
> 非盟军座席才有霜冻地带；日本/盟军自己拿到时不会给钥匙基地（自己基地就够解锁）。
> 查名字的两张源表：`日冕地图lua例子/日冕协议表.txt`（选项名）与
> `日冕地图lua例子/【rrrl】巨人城废墟-登神_project/lua/ProtocolEnum.lua`（技能名）。
>
> 实现位置与口径见《地图注释说明文档》附录 **A.29**（协议授予链路原设计）、
> **A.81**（本次三张符文 + 「协议符文不必再登记进 04_buff 排除表」的收敛）。
> §3 的四段代码这次都在源码里（`FindRuneById` 在 `01_rune_pool.lua`，其余三段在 `02_event.lua`）。
>
> 以下为历史记录（上一轮）：测「金·登神 / 彩·最后的轻语（载具版）/ 彩·以一当二」，
> `testRuneIds = { "gold_ascension", "prismatic_last_whisper", "prismatic_one_equals_two" }`，
> 对应附录 A.75 / A.78 / A.79 / A.80。再往前是「金·登神 / 彩·全频段阻塞干扰（载具版）/ 彩·潘多拉魔盒」
> （附录 A.74 / A.77）；再往前「银·榴弹凌波 / 银·战斗要塞 / 彩·火箭飞行兵」（A.71 / A.72）；
> `{ "silver_mcv", "prismatic_illusory_weapon", "silver_factory_maintenance" }`（A.51 的 MCV 落点 +
> 工厂维护 K 键）、`{ "prismatic_illusory_weapon", "gold_ascension", "prismatic_ultimate_creature" }`（A.63）。
>
> **2026-11 另有一处实测修复**：箱子被扔进中央战场的惩罚落点曾报 `table index is nil` ——
> Lua 4.0 里 `表[nil]` 会直接抛错，而这条路径是**不带参数**调用落点函数的（`sideName` 为 nil），
> 把「阵营名 → 半场号」写成查表就当场炸；现已改成 `PureDrawOutpostSideIndex(sideName)` 函数式判定。

发版前需要复测某几张符文时，按本文改 §1 的 `testRuneIds` 即可，改完跑 `python analysis/tools/sync_scriptsdata.py` 同步；
彻底清理则按 §3 把四段代码删掉。

## 1. 代码块

**位置：`lua/GAME/HextechRune/02_event.lua`**

- 开关（放在 `HextechRune.RarityFrameImageIds` 之后）：

```lua
-- 开发测试开关：开局前几回合固定显示指定的三张符文（发版前整段删除）。
-- OpeningTestRounds = 1 表示只在第 1 回合发一次同一组三张卡（实测发 2 次会连着弹两轮，只测一次就够了）。
HextechRune.EnableOpeningRealTest = true
HextechRune.OpeningTestRounds = 1
HextechRune.OpeningTestTriggered = {}
```

> ⚠ `OpeningTestRounds` 默认写 **1**：发 2 次等于连着两回合各弹一次三选一，实测会觉得"开局选了两次"。
> 真要连着看两回合，再临时改成 2。

- 事件本体（放在 `ShowFormalEvent` 之后）。**这是最后验证通过的四选一版本，原样贴回即可**：

```lua
-- 开发测试：第 1 回合固定**四选一**，展示 OpeningTestRuneIds 指定的符文。候选直接由符文模板
-- 造出来，绕过筛池/稀有度/阵营/"第一次正式选择不出"这些限制（这就是"测试符文豁免"）。
-- 潘多拉被选中时槽里只有它自己 → 按 A.89.5 只换出 1 张棱彩。
-- 发版前与本函数一并删除（备份见 analysis/自走棋海克斯系统/hextech_dev_test_backup.md）。
HextechRune.OpeningTestRuneIds = {
    "silver_prepare_backpack",   -- 准备背包：下一次选择升一阶
    "silver_easy_does_it",       -- 顺手的事：下一次选择多拿一张
    "silver_careful_selection",  -- 精挑细选：候选摆 4 张
    "prismatic_pandora_box",     -- 潘多拉魔盒：只换自身 → 1 张棱彩
}

function HextechRune:ShowOpeningTestEvent()
    -- 4v4 共 8 个座席（`PanelSeatColumnGroups = { {1,2,8,3}, {4,5,7,6} }`），逐座位摆同一组卡；
    -- 没有建筑的座席自动跳过。旧版 3v3 备份里这里是 `for playerIndex = 1, 6, 1`。
    for playerIndex = 1, 8, 1 do
        local playerName = "Player_" .. playerIndex
        local previous = SetWorldBuilderThisPlayer(1)
        local structures, structureCount = CopyPlayerRegisteredObjectSet(playerName, "STRUCTURES")
        SetWorldBuilderThisPlayer(previous)
        if structureCount > 0 then
            local options = {}
            for i = 1, getn(self.OpeningTestRuneIds), 1 do
                local template = self:FindRuneById(self.OpeningTestRuneIds[i])
                -- 第 4 个参数跳过阵营判定：非对应阵营座席也能拿到这张卡。
                local candidate = nil
                if template ~= nil then
                    candidate = self:CreateRuneCandidateForPlayer(playerIndex, template, nil, true)
                end
                if candidate ~= nil then
                    tinsert(options, candidate)
                end
            end
            if getn(options) > 0 then
                self.PlayerOptionCount[playerIndex] = getn(options)
                self.PlayerOptions[playerIndex] = options
                self:ResetRerollState(playerIndex, options)
                for i = 1, getn(options), 1 do
                    self:CreateOptionBox(playerIndex, i, options[i].Rarity,
                        self.RarityFrameImageIds[options[i].Rarity], options[i])
                    self:CreateRerollButton(playerIndex, i)
                end
                self.PlayerSelectionVisible[playerIndex] = true
                self:HideSelectionHint(playerIndex)
            else
                exAddTextToPublicBoardForPlayer(playerName,
                    Localization.get("hextech.error.not_enough_candidates"), 10)
            end
        end
    end
end
```

> 四张卡的排布不用改任何东西：`GetOptionTotalWidth` 读 `PlayerOptionCount`，按实际张数居中。
> 重随按钮也安全：`PickRerollReplacement` 按**候选自己的 `Rarity`** 回池抽，不依赖
> `PlayerOptionRarity`，所以测试事件不设它也没问题。

> **早期版本（三选一，带兵种/目标指派，供需要指定兵种或目标单位的符文复测时参考）**：
> `testRuneIds` + `testUnitTypeByIndex = { "infantry", "vehicle", "navy" }`（按格子顺序给兵种）
> + `testTargetOverrides`（`符文Id = "单位模板名"`，固定登神/买二送一/究极生物的目标单位）。
> 现在这四张都不带 `NeedsUnitType`，所以这两张表整段省掉了；要测带兵种的符文（元神互锁、
> 以战养战等）就把老版本贴回来。注意「不需要兵种的符文不能塞兵种」：候选会把 `UnitType`
> 一起带上，判重键变成「Id:兵种」，面板也会多出一段兵种名。

- `OnRoundBegin` 里的触发分支（**必须**放在正式事件判断之前）：

```lua
    -- 开发测试：开局前几回合的固定三选一必须先于正式事件判断。
    if g_EnableHextechRune == 1 and self.EnableOpeningRealTest
        and round <= self.OpeningTestRounds
        and not self.OpeningTestTriggered[round] then
        self.OpeningTestTriggered[round] = true
        self:ShowOpeningTestEvent()
        return
    end
```

- `FindRuneById`（放在 `lua/GAME/HextechRune/19_extra.lua` **末尾**，`ShowOpeningTestEvent` 依赖它按 Id 直取模板；早前在 `01_rune_pool.lua`，已随 payload 搬迁挪到 19_extra）：

```lua
-- 开发测试用：按 Id 直接取符文池里的原始模板，绕过筛池（发版前与 02_event.lua 的
-- ShowOpeningTestEvent 一并删除，见 analysis/自走棋海克斯系统/hextech_dev_test_backup.md）。
function HextechRune:FindRuneById(runeId)
    for i = 1, getn(self.RunePool), 1 do
        if self.RunePool[i].Id == runeId then
            return self.RunePool[i]
        end
    end
    return nil
end
```

## 2. 换测试内容只改这里

> **当前名单（2026-11-20 本轮）**：`silver_dragon_breathe`（榴弹凌波）/ `silver_battle_fortress`（战斗要塞）/
> `prismatic_sit_tight`（火箭飞行兵）。要验的：榴弹凌波把卡池里的凌波护卫战车换成凌波火力支援战车；战斗要塞在
> **选牌当帧**把卡池里 4 的倍数辆守护者坦克换成特洛伊突击要塞（余数保留）、之后每凑满 4 辆再合 1 座，
> 合成是**静默**的（2026-11-20 实测后按用户要求删掉了公共板播报），且第二份符文不会再给额外效果（`NonRepeatableRuneIds`）。

- `testRuneIds`：要测的三张符文 Id。测试事件按 Id 直取符文、**不过筛池**，所以互斥/禁模式限制在这里不生效；点选时 `HandleOptionClick` 仍有兜底拦截。
- `testUnitTypeByIndex`：兵种卡的兵种按格子顺序指定；不指定的兵种卡在可用兵种里随机。
- `testTargetOverrides`：固定「指定单位型」符文（登神 / 买二送一 / 究极生物）的目标单位，格式 `符文Id = "单位模板名"`。
- 第 4 个参数 `true`：测试局跳过阵营判定，任何座席都能拿到该符文。

> **历史名单（2026-11 上一轮，已作废）**：
> `{ "silver_mcv", "prismatic_illusory_weapon", "silver_factory_maintenance" }` ——
> 银·MCV / 彩·虚幻武器 / 银·工厂维护（2026-11 按用户要求把 MCV 与虚幻武器换了位置），
> `testUnitTypeByIndex` 与 `testTargetOverrides` 都留空（三张都没有「指定兵种」口径）。
> **要验的七件事**：
> ①**MCV 卡面标题居中** —— 卡面标题就是三个 ASCII 字母 `MCV`，这轮按「默认偏移往左推 1 个字母宽」
> 定档（`GetRuneTitleVisualOffsetX` 的 `grant_foreign_mcv` 分支），应与卡框中心对齐。
> ①**MCV 落点** —— 选 MCV 那张后拿到一台「自己还没有的阵营」的基地车，落在**自家半场那两座前哨站
> 点位**附近（不是出生点），单位头顶挂 15 秒文本框、小地图亮一次；连续拿两张也不会丢到对面半场。
> ②**箱子惩罚的落点**（本次修复的重点）—— 箱子被扔进中央战场时搬去任意一侧点位，控制台不再报
> `PureDrawGetOutpostDropPosition ... table index is nil`。
> ③**拿钱** —— 拿到工厂维护后 K 键提示「按'K'键进行'工厂维护'并获得 X 资金」出现在选卡提示下方
> （index 930+座位号、Y=104，与湮灭炸弹 / 视距打击同一行）；金额随经济倍率取档
> （0.5/1/1.5/2 倍 = 1000/1500/2000/3000）。
> ④**按 K 即锁** —— 按 K 立刻加该金额，四类单位建造栏（步兵 / 载具 / 飞机 / 舰船）全部变灰；
> **建筑不锁**（发电厂等照常可造，已实测确认）；K 键提示消失。
> ⑤**窗口只结算一次 + 90 秒整点解锁** —— 90 秒内连按 K 不再加钱；到点四类单位的生产按钮按各自规则
> 恢复（禁用模式禁掉的兵种、未到解锁回合的摩托 / 磁爆快艇、抽卡模式的生产余额，都不该被这次解锁
> 放开），K 键提示重新弹出来。
> ⑥**互斥** —— 手里已有湮灭炸弹 / 视距打击时，工厂维护不应再出现在三选一里（`ExclusiveRuneIds`
> 三处两两登记）；测试名单是写死的、不过筛池，所以互斥只能在正式回合里验。
> **历史记录（上一轮，已完成）· 银·先进坦克（替换型符文链路）**：
> `{ "prismatic_illusory_weapon", "prismatic_ultimate_creature", "silver_advanced_tank" }` ——
> 回收重锤 `SovietSledgehammerSPG` 直接进磁爆坦克 `SovietAntiVehicleVehicleTech2` 槽位；
> 先拿登神 / 买二送一后拿先进坦克时 `RemapReplacedRuneTargets` 改指目标名；第二份不入池；
> 该效果在 `SkipPerUnitAssignmentEffects` 里不逐单位挂载。
> **历史记录（更早的轮次，均已完成并删除）**：
> **究极生物 / 登神数值后缀**（2026-11 上一轮）：`{ "prismatic_ultimate_creature", "gold_ascension",
> "silver_easy_does_it" }`，验面板详情末尾的 `(…%血量,…%伤害,…%攻速,…%射程)` 与「消息区不再刷播报」；
> 第三格用银·顺手的事对照旧的「（已生效）」后缀。
> **以战养战（同批改造，未进当前名单）**：它的「本回合加成」也不再每回合逐兵种播报
> （`BroadcastWarEfficiency` 已删），改成面板详情末尾的 `(本回合加成：1%血量,1%伤害,…)`。
> 要复测就把某一格换成 `"prismatic_war_efficiency"`（`Effect = "war_efficiency"`、`NeedsUnitType = true`），
> 兵种由 `testUnitTypeByIndex` 对应格子指定（例：`{ "vehicle", "navy" }` 配前两格）；
> 因为数值是「本回合生效值」，选完当回合还没滚存，**要打一回合（有敌方单位死亡）再下一回合开面板**才看得到后缀。
> **历史记录（更早的轮次，均已完成并删除）**：
> **银·MCV**（2026-10-31 末轮）：三格都是 `silver_mcv`，验「没拥有的阵营才会给 / 抽卡抽到的基地车也算已有 /
> 展开成建造场之后仍算已有」；第一版只登记了建造场基础名，③ 没过，改成按
> `前缀 + ConstructionYard + 后缀` 生成后满意。
> **鸡汤来咯**（2026-10-31 十一测）：投毒在敌方随机载具/舰船上生效，`IRRADIATED` 是正确的中毒状态名，
> 预设守护神（`Overlordtank` 等六个）与技能召唤单位已排除出候选；调试日志已删。

## 3. 发版前清理（已执行多次；**本次发版又执行了一遍**）

1. 删掉上面四处代码（开关 `EnableOpeningRealTest` / `OpeningTestRounds` / `OpeningTestTriggered`、
   `OpeningTestRuneIds` + `ShowOpeningTestEvent`、`OnRoundBegin` 分支、`19_extra.lua` 的 `FindRuneById`）。
   ✔ 本次已删净。删除后的去注释体积：`01_rune_pool.lua` **57361 B**、`02_event.lua` **59161 B**、
   `19_extra.lua` **11946 B**（当前值以 `sync_scriptsdata.py` 输出为准）。
2. 删掉两类调试日志：鸡汤来咯的 `HextechRune.IrradiateDebug` / `IrradiateLog`（含 8 处调用）、
   电脑补兵的 `AICOMP.Debug` / `AICOMP.Log`（含 3 处调用与只为日志服务的 `AICOMP.BandNames` /
   `WasPoolFallback` / `PoolFallback`）。✔ 已删
3. 回填 `ScriptsData.json`：在 `DSA_ggz/` 根目录跑 `python analysis/tools/sync_scriptsdata.py`
   （4v4 的 JSON 由 `analysis/tools/lua_payload.py` 的 `DEV_MAP_ID = "44"` 自动定位到
   `DSA_XXX%COR_44/ScriptsData.json`，不需要再传 `--map`）。
4. `grep -n "EnableOpeningRealTest\|ShowOpeningTestEvent\|FindRuneById\|IrradiateLog\|AICOMP.Log" lua/GAME/HextechRune/*.lua lua/LUABOX/AI/*.lua` 确认全部已删净。
5. 复核：`python analysis/audit_lua_json.py`（DRIFT 里不应出现 `02_event.lua` / `01_rune_pool.lua`）、
   `python analysis/check_payload_lua4.py` 同口径的 Lua 4.0 体检通过。

> 恢复前先 grep：常见情况是只干跑过清理、代码其实还在。


## 当前测试集：验证 payload 搬迁后的执行（2026-11）

开局测试事件（HextechRune:ShowOpeningTestEvent）的三张卡临时换成**会真正跑搬迁后代码**的三张：

| testRuneIds | 效果键 | 会执行的搬迁函数 | 现在住哪 |
|---|---|---|---|
| prismatic_five_thunder | ive_thunder | GrantFiveThunder → GrantFiveThunderPowers / SetFiveThunderCountdown / SetFiveThunderAvailability → EnsureFiveThunderMonitor（每帧）→ CheckFiveThunderTriggered | CenterTopBtnFuncExtra（原 04_buff） |
| prismatic_sea_overlord | grant_olympus_carrier | GrantOlympusCarrier（+ 留在 04 的 GetPlayerHomeSpawnPosition / MarkNextSpawnAsKnownPureDrawUnit） | CenterTopBtnFuncExtra（原 04_buff） |
| gold_cloudbreaker | grant_yaoguang | GrantYaoguang（+ RecordPlayerGrantedYaoguang） | CenterTopBtnFuncExtra（原 04_buff） |

发卡这一步本身就走新节点：FindRuneById / GetRuneCandidateUnitTypes / RandomIndex
（点选后 AddOwnedRune / MarkRoundSlot）全部在 lua/GAME/HextechRune/19_extra.lua。

**验收清单**

1. 第 1 回合能弹出三张卡（说明 FindRuneById / CreateRuneCandidateForPlayer 这条链没断）。
2. 三张都点得动、选完**不报错**（AddOwnedRune / OnRuneChosen 走得通）。
3. 五雷轰顶：神州座席应出现技能按钮（首次可用）；非神州座席只要不报错即可（那个协议是神州专属）。
4. 拿到五雷轰顶后的**下一个回合开始**不报错 —— 这条最关键：OnRoundBegin 里的
   OnFiveThunderRoundBegin 已经跨节点，靠空判兜底（A.84.3）。
5. 摇光 / 奥林帕斯航母：家里能刷出赠送单位，且不占生产限造。
6. 想顺带覆盖 BuildFilteredPool / PickThreeRunes 这条正式随机抽卡路径，就让这局继续打到
   正式海克斯回合（开局测试事件只覆盖前几回合的固定三选一）。

注意：gold_cash_reward（cash_reward → GrantCashRewardProtocol）在符文池里是**注释掉的**，
所以这次没法通过测试事件验证；	esla_air_assault 也不在池里。要验这两条只能临时放开池条目。
