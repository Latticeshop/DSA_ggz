FilterPowerCelestial = CreateObjectFilter({
    Rule = "ANY",
    Relationship = "SAME_PLAYER",
    IncludeThing = {
        "CelestialPowerPlant"
    }
})

function addmoneyCelestial  (money)
    -- 锻造器「小电额外收入」（附录 A.108）：神州电厂同样每座 +1/次（本函数不跳 PLAYER_POWER_2）。
    local powerBatch = g_ForgePowerBatch
    for playindex = 1, 8, 1 do
        local playerName = "Player_"..playindex;
        local batch = 0
        if powerBatch ~= nil and powerBatch[playindex] ~= nil then
            batch = powerBatch[playindex]
        end
        if ObjectIsAlive(P[playindex]) and g_PlayerInDebt[playerName] == 0 then
            local TAR, count = ObjectFindObjects(P[playindex], nil, FilterPowerCelestial)
            for i = 1, count, 1 do
                if not EvaluateCondition("UNIT_HAS_MODELCONDITION", TAR[i], "STRUCTURE_UNPACKING") then
                    local gain = money + batch
                    ExecuteAction("PLAYER_GIVE_MONEY", "Player_" .. playindex, gain)

                    local objectId = ObjectGetId(TAR[i])
                    exShowFloatingIntAtObject(objectId, gain)
                end
            end
        end

    end
end

