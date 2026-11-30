"""粗略的 Lua 块平衡检查（本机没有 lua.exe，只能靠它兜底）。

只做两件事：
1. 去掉注释和字符串（含长括号 [[ ]] 与 [=[ ]=]）；
2. 统计块关键字 function/if/for/while/do 与 end 的开合是否配平。

它抓不住所有语法错误，但能抓住"少写一个 end""多写一个 end"这类改脚本时最常见的事故。
用法：python analysis/tools/lua_block_check.py <file.lua> [...]
"""

import re
import sys

OPENERS = {"function", "if", "for", "while", "do", "repeat"}


def strip_comments_and_strings(src):
    out = []
    i = 0
    n = len(src)
    while i < n:
        ch = src[i]
        # 长括号字符串 / 长注释：--[[ ]]  和  [==[ ]==]
        if ch == "-" and src.startswith("--", i):
            m = re.match(r"--\[(=*)\[", src[i:])
            if m:
                close = "]" + m.group(1) + "]"
                j = src.find(close, i + len(m.group(0)))
                i = n if j < 0 else j + len(close)
                continue
            j = src.find("\n", i)
            i = n if j < 0 else j
            continue
        if ch == "[":
            m = re.match(r"\[(=*)\[", src[i:])
            if m:
                close = "]" + m.group(1) + "]"
                j = src.find(close, i + len(m.group(0)))
                out.append('""')
                i = n if j < 0 else j + len(close)
                continue
        if ch in "\"'":
            quote = ch
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == quote:
                    i += 1
                    break
                i += 1
            out.append('""')
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def check(path):
    with open(path, "r", encoding="utf-8") as handle:
        raw = handle.read()
    code = strip_comments_and_strings(raw)
    depth = 0
    pending_do = 0
    line = 1
    problems = []
    for token in re.finditer(r"[A-Za-z_]\w*|\n", code):
        text = token.group(0)
        if text == "\n":
            line += 1
            continue
        if text in ("for", "while"):
            # for/while 的 do 是同一层，等它的 do 来了再算一层
            pending_do += 1
        elif text == "do":
            if pending_do > 0:
                pending_do -= 1
            depth += 1
        elif text in ("function", "if", "repeat"):
            depth += 1
        elif text == "end":
            depth -= 1
            if depth < 0:
                problems.append("第 %d 行附近：end 比块关键字多" % line)
                depth = 0
        elif text == "until":
            depth -= 1
            if depth < 0:
                problems.append("第 %d 行附近：until 比块关键字多" % line)
                depth = 0
    if pending_do != 0:
        problems.append("有 %d 个 for/while 没等到自己的 do" % pending_do)
    if depth != 0:
        problems.append("结尾剩余 %d 个未闭合的块（缺 %d 个 end）" % (depth, depth))
    return problems


def main(argv):
    bad = 0
    for path in argv[1:]:
        problems = check(path)
        if problems:
            bad += 1
            print("[FAIL] %s" % path)
            for item in problems:
                print("       %s" % item)
        else:
            print("[ok]   %s" % path)
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
