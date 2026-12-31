-- 通用备用文案表：Localization.lua 受 64KB payload 上限约束，放不下的通用/按钮文案集中在这里。
-- Localization.get 会依次查 _text_sources -> g_LocalizationExtraText -> g_LocalizationExtraText02。

g_LocalizationExtraText02 = {
    -- === 技能组模式入口 ===
    ["skill_mode.disabled"] = { zh = "本场游戏禁用技能组", en = "Disable skill sets this game" },

    -- === 投票清场 ===
    ["clear_vote.menu_choice"] = { zh = "清场", en = "Clear Field" },
    ["clear_vote.menu_text"] = { zh = "                                                  投降 / 清场 / 观战\n投降：召开一次严肃的会议试图结束游戏\n清场：双方投票都同意后立即清除场上双方单位\n观战：失去全部操作权并继续观战游戏", en = "                                          Surrender / Clear Field / Spectate\nSurrender：hold a serious meeting in an attempt to end the game\nClear Field：if both sides agree in the vote, clear all units from both sides on the field immediately\nSpectate：give up all controls and continue watching the game" },
    ["clear_vote.menu_text_after_surrender"] = { zh = "                                                      清场 / 观战\n清场：双方投票都同意后立即清除场上双方单位\n观战：失去全部操作权并继续观战游戏", en = "                                                 Clear Field / Spectate\nClear Field：if both sides agree in the vote, clear all units from both sides on the field immediately\nSpectate：give up all controls and continue watching the game" },
    -- 主体性文案：发起方看到「己方请求投票清场」，另一方看到「敌方请求投票清场」。
    ["clear_vote.vote_text"] = { zh = "                                                %s请求投票清场\n规则：同意大于不同意则为确认清场，两侧都同意后立即清除场上双方单位\n每回合每侧只能发起一次清场投票", en = "                                  %s requests a vote to clear the field\nRule：the side accepts when agree votes outnumber disagree votes; both sides must agree, then all units from both sides on the field are cleared immediately\nEach side may initiate once per round" },
    ["clear_vote.vote_side.self"] = { zh = "己方", en = "Your side" },
    ["clear_vote.vote_side.enemy"] = { zh = "敌方", en = "The enemy" },
    ["clear_vote.choice.agree"] = { zh = "同意清场", en = "Clear the Field" },
    ["clear_vote.choice.abstain"] = { zh = "弃权", en = "Pass" },
    ["clear_vote.choice.oppose"] = { zh = "不同意清场", en = "Keep Fighting" },
    ["clear_vote.public.start"] = { zh = "%s$p%dName发起了投票清场", en = "%s $p%dName initiated a vote to clear the field" },
    ["clear_vote.public.agree"] = { zh = "%s$p%dName同意清场", en = "%s $p%dName agreed to clear the field" },
    ["clear_vote.public.abstain"] = { zh = "%s$p%dName在投票清场中选择弃权", en = "%s $p%dName abstained in the clear-field vote" },
    ["clear_vote.public.oppose"] = { zh = "%s$p%dName不同意清场", en = "%s $p%dName opposed clearing the field" },
    ["clear_vote.public.pass"] = { zh = "投票清场通过，立即清除场上双方单位", en = "Vote passed：all units from both sides on the field are cleared immediately" },
    ["clear_vote.public.fail"] = { zh = "投票清场未通过，继续战斗", en = "Vote failed：keep fighting" },
    ["clear_vote.error.active"] = { zh = "已有清场投票正在进行，无法重复发起", en = "A clear-field vote is already in progress; cannot initiate another." },
    ["surrender.error.active"] = { zh = "已有投降投票正在进行，无法重复发起", en = "A surrender vote is already in progress; cannot initiate another." },
    ["surrender.public.devil_pass"] = { zh = "恶魔选择投降", en = "Devil chose surrender" },
    ["surrender.public.devil_fail"] = { zh = "恶魔选择战斗", en = "Devil chose to fight" },
    ["surrender.public.angel_pass"] = { zh = "天使选择投降", en = "Angel chose surrender" },
    ["surrender.public.angel_fail"] = { zh = "天使选择战斗", en = "Angel chose to fight" },
    ["clear_vote.error.side_used"] = { zh = "本回合本方已经发起过清场投票", en = "Your side has already initiated a clear-field vote this round." },
    ["clear_vote.error.ineligible"] = { zh = "当前状态无法发起投票清场", en = "You cannot initiate a clear-field vote in your current state." },
    ["clear_vote.error.unavailable"] = { zh = "当前暂时无法清场", en = "Clearing the field is currently unavailable." },

    -- === 按钮 / 顶部技能长说明（从 Localization.lua 迁入，给主表腾 64KB 预算） ===
    ["button.destruction.description"] = { zh = "摧毁战场中央区域（己方与敌方的防御塔之间）的所有敌方单位，无视铁幕效果", en = "Destroy all enemy units in the central battlefield area (between your and the enemy's defensive towers), ignoring Iron Curtain effects" },
    ["button.dragonship.unlocked_description"] = { zh = "召唤龙船于主巨炮位置\n第一次召唤1艘，第二次召唤2艘\n龙船出现得越迟，血量越高，第18回合后血量抵达上限\n冷却时间1回合", en = "Summon Dragon Ships at the main cannon position\nFirst summon：1 ship, second summon：2 ships\nThe later the ship appears, the higher its health. Health caps after round 18\nCooldown：1 round" },
    ["button.air_marshal.description"] = { zh = "请求超级苏霍伊群抵达战场对敌方的空军造成毁灭性的伤害\n【仅对空、不可攻击敌方空军元帅】", en = "Request a super Sukhoi squad to reach the battlefield and deal devastating damage to enemy air units\n[Air only; cannot attack the enemy Air Marshal]" },
    ["button.snowstorm.description"] = { zh = "召唤极地寒流覆盖战场，敌方场上全部单位立刻冻结！\n【不含防御塔与建筑】", en = "An arctic front covers the battlefield：every enemy field unit is frozen at once!\n[Towers and buildings excluded]" },
    ["center_top.copy_our_skill.description"] = { zh = "复制己方最近一次使用的技能（如果最近一次是复制技能，则一直回溯到最近一次非复制的技能），如果没有找到合适的技能，则不释放(冷却30s)", en = "Copy your last used friendly skill (cooldown 30s)" },
    ["center_top.copy_enemy_skill.description"] = { zh = "复制敌方最近一次使用的技能（如果最近一次是复制技能，则一直回溯到最近一次非复制的技能），如果没有找到合适的技能，则不释放(冷却30s)", en = "Copy the last enemy-used skill (cooldown 30s)" },
    ["center_top.nano_repair.description"] = { zh = "在陆地前线生成1个纳米维修立场和大型维修天灯，治愈己方部队和前线海陆防御塔", en = "Deploy repair fields and repair drones to support land fronts, heal both land and sea towers" },
    ["center_top.kill_reward.description"] = { zh = "为所有敌方陆地单位（不包括空军）套上钱套子(持续30秒)，击杀后使用技能者获得金钱(冷却40秒)", en = "Apply cash bounty to all enemy land units (30s); killing grants money (40s cooldown)." },
    ["center_top.temporal_raid.unlocked_description"] = { zh = "打开时空裂缝让主战坦克突袭敌方后排并获得短暂的铁幕\n剩余冷却时间：%d回合", en = "Open a temporal rift to raid the enemy backline with tanks and grant them a brief Iron Curtain\nRounds until ready：%d." },
    ["center_top.il_beacon.unlocked_description"] = { zh = "派出一架携带轰炸信标的伊尔攻击机，对敌方后排进行视距打击\n剩余冷却时间：%d回合", en = "Deploy an Il attack aircraft with a bombing beacon for a standoff strike\nRounds until ready：%d." },
}
