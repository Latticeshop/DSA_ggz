# -*- coding: utf-8 -*-
"""发版前一次性删除「开局测试」相关代码（2026-12）。

删的都是纯测试态代码，正式流程不依赖它们：
  02_event.lua   : 测试开关（EnableOpeningRealTest / OpeningTestRounds / OpeningTestTriggered）
                    + OpeningTestRuneIds / OpeningTestTargetOverrides /
                      BuildOpeningTestFallbackCandidate / ApplyOpeningTestTargetOverride /
                      ShowOpeningTestEvent 整段
                    + 回合开始处的测试派发分支
  19_extra.lua   : 测试专用 FindRuneById / OpeningTestUnitTypes / GetOpeningTestUnitType

每段都先断言边界行内容再删，行号从下往上走，避免位移。可重复执行（删过一次后断言失败即报错）。
"""
import io
import os
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
EVENT = os.path.join(ROOT, "lua", "GAME", "HextechRune", "02_event.lua")
EXTRA = os.path.join(ROOT, "lua", "GAME", "HextechRune", "19_extra.lua")


def read_lines(path):
    with io.open(path, "r", encoding="utf-8", newline="") as f:
        return f.read().split("\n")


def write_lines(path, lines):
    with io.open(path, "w", encoding="utf-8", newline="") as f:
        f.write("\n".join(lines))


def check(lines, lineno, needle, label):
    if lineno < 1 or lineno > len(lines):
        raise SystemExit("行号越界: %s:%d" % (label, lineno))
    if needle not in lines[lineno - 1]:
        raise SystemExit("边界不匹配: %s:%d 期望含 %r，实际 %r"
                         % (label, lineno, needle, lines[lineno - 1]))


def drop(lines, start, end, label):
    """删除 [start, end]（1-based，含端点）。"""
    del lines[start - 1:end]


def main():
    # ---------- 02_event.lua ----------
    ev = read_lines(EVENT)
    # 1) 回合开始处的测试派发分支（最靠下，先删）
    check(ev, 1820, "开发测试：开局前几回合的固定三选一", "02_event")
    check(ev, 1827, "end", "02_event")
    drop(ev, 1820, 1827, "02_event dispatch")
    # 2) 测试事件整段（OpeningTestRuneIds ... ShowOpeningTestEvent 的 end + 其后空行）
    check(ev, 1081, "开发测试：第 1 回合固定", "02_event")
    check(ev, 1185, "end", "02_event")
    check(ev, 1186, "", "02_event")
    drop(ev, 1081, 1186, "02_event test event")
    # 3) 测试开关三行 + 注释 + 其后空行
    check(ev, 21, "开发测试开关：开局前几回合固定显示指定的三张符文", "02_event")
    check(ev, 25, "HextechRune.OpeningTestTriggered", "02_event")
    check(ev, 26, "", "02_event")
    drop(ev, 21, 26, "02_event switch")
    # 4) 「放在开局测试那个 return 之前」这句注释已无意义，改成通用说法
    for i, line in enumerate(ev):
        if "放在开局测试那个 return 之前" in line:
            ev[i] = "    -- 放在正式事件判断之前：每个回合开头都要结算。"
    write_lines(EVENT, ev)

    # ---------- 19_extra.lua ----------
    ex = read_lines(EXTRA)
    check(ex, 597, "开发测试用：按 Id 直接取符文池里的原始模板", "19_extra")
    check(ex, 634, "", "19_extra")
    drop(ex, 597, 634, "19_extra test helpers")
    write_lines(EXTRA, ex)

    print("已删除开局测试代码。")
    print("02_event.lua 现有行数 = %d" % len(read_lines(EVENT)))
    print("19_extra.lua 现有行数 = %d" % len(read_lines(EXTRA)))


if __name__ == "__main__":
    main()
