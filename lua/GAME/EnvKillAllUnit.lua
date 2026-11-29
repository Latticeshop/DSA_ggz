-- 本节点早于 GAME/BasicVar 加载，过滤器必须首次使用时再建。
g_EnvKillUnitFilter = nil

-- 清场波次：第 9 回合起每 7 回合一次（9、16、23、30、37…），前一回合（8、15、22…）预告。
g_EnvKillFirstRound = 9
g_EnvKillInterval = 7

function g_GetEnvKillUnitFilter()
    if g_EnvKillUnitFilter == nil then
        g_EnvKillUnitFilter = CreateObjectFilter({
            Rule="ANY",
            Relationship="SAME_PLAYER",
            ExcludeThing=g_CollectTargetNames({"Transport", "Nightingale", "AIAnchorMCV"}),
            Include="SELECTABLE",
            Exclude="STRUCTURE",
        })
    end
    return g_EnvKillUnitFilter
end

-- 夜莺也需要被干掉
g_KillableNightingaleFilter = nil

function g_GetKillableNightingaleFilter()
    if g_KillableNightingaleFilter == nil then
        g_KillableNightingaleFilter = CreateObjectFilter({
            Relationship="SAME_PLAYER",
            IncludeThing=g_TargetGroupNames.Nightingale,
            StatusBitFlagsExclude="STEALTHED",
        })
    end
    return g_KillableNightingaleFilter
end

-- 该回合是清场回合 / 预告回合（9、15、21… / 8、14、20…）。
-- Lua 4 没有 % 运算符，取模用 floor 自己算。
function g_EnvKillModulo(value, divisor)
    return value - floor(value / divisor) * divisor
end

function g_IsEnvKillRound(level)
    return level ~= nil and level >= g_EnvKillFirstRound
        and g_EnvKillModulo(level - g_EnvKillFirstRound, g_EnvKillInterval) == 0
end

function g_IsEnvKillWarnRound(level)
    return level ~= nil and level >= g_EnvKillFirstRound - 1
        and g_EnvKillModulo(level - g_EnvKillFirstRound + 1, g_EnvKillInterval) == 0
end

-- 全图清场：以两侧陆地一塔为参照（Relationship 按参照物判定），把两侧 AI 阵营名下
function g_KillAllUnitsOnField()
    exAddTextToPublicBoard(Localization.get("env_kill_all_unit.execute"), 10)
    local anchors = { T74, T84 }
    for a = 1, 2, 1 do
        local units, count = ObjectFindObjects(anchors[a], nil, g_GetEnvKillUnitFilter())
        for i = 1, count, 1 do
            ExecuteAction("NAMED_KILL", units[i])
        end
    end
    local nightingales, nightingaleCount =
        ObjectFindObjects(T74, nil, g_GetKillableNightingaleFilter())
    for i = 1, nightingaleCount, 1 do
        ExecuteAction("NAMED_KILL", nightingales[i])
    end
    nightingales, nightingaleCount =
        ObjectFindObjects(T84, nil, g_GetKillableNightingaleFilter())
    for i = 1, nightingaleCount, 1 do
        ExecuteAction("NAMED_KILL", nightingales[i])
    end
end

RoundLuaManager.CallOnEveryRoundBegin(function(list)
    local level = exCounterGetByName("lvc")
    if g_IsEnvKillWarnRound(level) then
        exAddTextToPublicBoard(Localization.get("env_kill_all_unit.warning_next_round"), 15)
    elseif g_IsEnvKillRound(level) then
        g_KillAllUnitsOnField()
    end
end, {  })
