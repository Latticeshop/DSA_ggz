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
    -- 侦查卫星协议奖励：监听原生玩家协议释放，每命中一次给该玩家单位池 +1 维护者轰炸机
    if g_SatelliteSweepTick ~= nil then
        g_SatelliteSweepTick()
    end
end