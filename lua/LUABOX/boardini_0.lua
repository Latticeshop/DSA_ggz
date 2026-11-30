PLYNAME = {}
PLYNAME[1] = "$p1Name:"
PLYNAME[2] = "$p2Name:"
PLYNAME[3] = "$p3Name:"
PLYNAME[4] = "$p4Name:"
PLYNAME[5] = "$p5Name:"
PLYNAME[6] = "$p6Name:"
PLYNAME[7] = "$p7Name:"
PLYNAME[8] = "$p8Name:"

-- 席位 → 阵营标注（这个图的座位号是 1/2/3/8 = 恶魔 1/2/4/3，4/5/6/7 = 天使 1/2/4/3）
g_BoardRoleKeys = {}
g_BoardRoleKeys[1] = "board.role.devil1"
g_BoardRoleKeys[2] = "board.role.devil2"
g_BoardRoleKeys[3] = "board.role.devil4"
g_BoardRoleKeys[4] = "board.role.angel1"
g_BoardRoleKeys[5] = "board.role.angel2"
g_BoardRoleKeys[6] = "board.role.angel4"
g_BoardRoleKeys[7] = "board.role.angel3"
g_BoardRoleKeys[8] = "board.role.devil3"

-- 只画在场玩家：P[i] 是座位上的玩家对象（UNITCOUNTERINI_0.lua 里 P[i] = GetObjectByScriptName("P"..i)），
-- 空位为 nil。P 还没初始化时先按"全员在场"处理，boardact() 每帧再纠正。
function IsBoardSeatInPlay(seatIndex)
    if P == nil then
        return true
    end
    return P[seatIndex] ~= nil
end

-- ===== 第八名玩家（席位 8 = 恶魔3号）的常显行（讲解见 analysis/地图注释说明文档.md 附录 A.91）=====
g_BoardEighthLineEnable = 1
g_BoardEighthLineIndex = 8108           -- 「恶魔3号:」
g_BoardEighthLineCountIndex = 8109      -- 数量
g_BoardEighthLineNameIndex = 8110       -- 玩家名字
g_BoardEighthLineY = 28
g_BoardEighthLineRoleX = 671          -- 「恶魔3号:」
g_BoardEighthLineCountX = 788         -- 数量
g_BoardEighthLineNameX = 851          -- 玩家名字
g_BoardEighthLineSize = 13
g_BoardEighthLineColor = 16777215             -- 0xFFFFFF（不依赖 HexToInt32 是否已加载）
g_BoardEighthLineUseNickname = 1              -- 让引擎替换 PLYNAME[8] 里的 $p8Name；若屏幕上出现字面量就改 0
g_BoardEighthLineCreated = 0
g_BoardEighthLineShow = 0
g_BoardEighthLineLastRole = nil
g_BoardEighthLineLastCount = nil
g_BoardEighthLineLastName = nil

-- PLYNAME[8] 是 "$p8Name:"，引擎替换名字后会把末位冒号原样打出来；补行的名字段不要冒号。
function g_BoardEighthLineNickname()
    local name = PLYNAME[8]
    if strsub ~= nil and strsub(name, -1) == ":" then
        return strsub(name, 1, -2)
    end
    return name
end

function g_BoardEighthLineRoleText()
    return Localization.get(g_BoardRoleKeys[8]) .. ":"
end

function g_BoardEighthLineCountText()
    local count = 0
    if ANYUNITCOUNT ~= nil then
        count = tonumber(ANYUNITCOUNT[8]) or 0
    end
    return "" .. count
end

function g_BoardEighthLineNameText()
    if g_BoardEighthLineUseNickname ~= 1 then
        return ""
    end
    return g_BoardEighthLineNickname()
end

function g_BoardEighthLineCreateOne(index, x)
    exCreateCustomText({
        Index = index,
        Content = "",
        X = x,
        Y = g_BoardEighthLineY,
        Color = g_BoardEighthLineColor,
        Size = g_BoardEighthLineSize,
        AlignX = "left",
        AlignY = "top",
    })
end

function g_BoardEighthLineInit()
    if g_BoardEighthLineEnable ~= 1 or g_BoardEighthLineCreated == 1 then
        return
    end
    if exCreateCustomText == nil or exCustomTextUpdateText == nil then
        return
    end
    g_BoardEighthLineCreated = 1
    g_BoardEighthLineCreateOne(g_BoardEighthLineIndex, g_BoardEighthLineRoleX)
    g_BoardEighthLineCreateOne(g_BoardEighthLineCountIndex, g_BoardEighthLineCountX)
    g_BoardEighthLineCreateOne(g_BoardEighthLineNameIndex, g_BoardEighthLineNameX)
    if exCustomTextUpdateVisibility ~= nil then
        exCustomTextUpdateVisibility(g_BoardEighthLineIndex, 0)
        exCustomTextUpdateVisibility(g_BoardEighthLineCountIndex, 0)
        exCustomTextUpdateVisibility(g_BoardEighthLineNameIndex, 0)
    end
end

-- 只在内容变化时才下发，避免每帧三次 UI 调用。
function g_BoardEighthLinePush(index, text, lastText)
    if text == lastText then
        return lastText
    end
    exCustomTextUpdateText(index, text)
    return text
end

function g_BoardEighthLineSetVisible(visible)
    if g_BoardEighthLineShow == visible then
        return
    end
    g_BoardEighthLineShow = visible
    if exCustomTextUpdateVisibility == nil then
        return
    end
    exCustomTextUpdateVisibility(g_BoardEighthLineIndex, visible)
    exCustomTextUpdateVisibility(g_BoardEighthLineCountIndex, visible)
    exCustomTextUpdateVisibility(g_BoardEighthLineNameIndex, visible)
end

-- 每帧跟着 boardact() 刷。
function g_BoardEighthLineRefresh()
    if g_BoardEighthLineEnable ~= 1 or g_BoardEighthLineCreated ~= 1 then
        return
    end
    if not IsBoardSeatInPlay(8) then
        g_BoardEighthLineSetVisible(0)
        return
    end
    g_BoardEighthLineSetVisible(1)
    g_BoardEighthLineLastRole = g_BoardEighthLinePush(g_BoardEighthLineIndex,
        g_BoardEighthLineRoleText(), g_BoardEighthLineLastRole)
    g_BoardEighthLineLastCount = g_BoardEighthLinePush(g_BoardEighthLineCountIndex,
        g_BoardEighthLineCountText(), g_BoardEighthLineLastCount)
    g_BoardEighthLineLastName = g_BoardEighthLinePush(g_BoardEighthLineNameIndex,
        g_BoardEighthLineNameText(), g_BoardEighthLineLastName)
end

exScoreBoardSetVisibility(1)
-- 设置标题文字
exScoreBoardSetTitle(Localization.get("board.title.troop_count"))
-- 设置某行某列的文字，row = 玩家号（1~8），col 1=名字 2=部队数量 3=阵营位次
for i = 1 , 8 , 1 do
    if IsBoardSeatInPlay(i) then
        exScoreBoardSetText(PLYNAME[i], i, 1)
    end
end

function boardact ()
    if Localization == nil then
        return
    end
    for i = 1 , 8 , 1 do
        if IsBoardSeatInPlay(i) then
            exScoreBoardSetText("   " .. (tonumber(ANYUNITCOUNT[i]) or 0), i, 2)
            exScoreBoardSetText(Localization.get(g_BoardRoleKeys[i]), i, 3)
        else
            -- 空位整行清空，不留占位行
            exScoreBoardSetText("", i, 1)
            exScoreBoardSetText("", i, 2)
            exScoreBoardSetText("", i, 3)
        end
    end
    -- 标题 = 部队数量 + 单位上限（房主没设上限时显示"无限量"）；部队总数本来就在第 2 列，
    -- 所以这里不再重复显示数量，也不占用计分板的行。
    local cap = 0
    if GetUnitCapLimit ~= nil then
        cap = tonumber(GetUnitCapLimit()) or 0
    end
    local capText = Localization.get("board.unit_cap.unlimited")
    if cap > 0 then
        capText = "" .. cap
    end
    exScoreBoardSetTitle(Localization.get("board.title.troop_count") .. "   " ..
        Localization.get("board.title.unit_cap") .. capText)
    -- 第 8 人补的那条常显文本（原生板没有第 8 行，见上方 g_BoardEighthLine* 与附录 A.91）
    g_BoardEighthLineRefresh()
end

g_BoardEighthLineInit()
