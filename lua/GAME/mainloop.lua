function mainloop()
    SchedulerModule.__runner_function()
    if g_BuildingNoCollisionsTick ~= nil then
        g_BuildingNoCollisionsTick()
    end
    -- 卖船区（SHIPMONEY/GETSHIP__7、__8）的结算循环：首帧停掉那两个地编节点、注册周期扫描。
    if g_SellShipTick ~= nil then
        g_SellShipTick()
    end
    -- 后排→前线的自动搬运：内部自己按 lvc 翻页与帧号判定，这里是每帧的廉价入口
    if g_RearPushTick ~= nil then
        g_RearPushTick()
    end
    -- 侦查扫描协议：第 3 回合解禁按钮 + 每次释放给该玩家兵表 +1 维护者轰炸机
    if g_SatelliteSweepTick ~= nil then
        g_SatelliteSweepTick()
    end
    -- T4 升星：每 15 帧扫一次四阵营 T4 科技建筑是否已建成
    if g_T4StarScanTick ~= nil then
        g_T4StarScanTick()
    end
    -- 第 3 回合起海克斯面板按钮无条件可用（含观战席），便于查看面板。
    if g_EnsureHextechPanelButtonFromRound3 ~= nil then
        g_EnsureHextechPanelButtonFromRound3()
    end
    -- 协议点无法从引擎移除，但观战者必须周期性失去全部协议/特殊技能。
    if g_TickSpectatorSpecialPowers ~= nil then
        g_TickSpectatorSpecialPowers()
    end
    -- 未来已到：基础科技变化后把「基础 + 持有份数」追到真实建造许可
    if HextechRune ~= nil and HextechRune.TickFutureTechSync ~= nil then
        HextechRune:TickFutureTechSync()
    end
end
