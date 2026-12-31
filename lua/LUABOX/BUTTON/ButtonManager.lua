-- 讲解见 analysis/地图注释说明文档.md 附录 A.35

ButtonManager = {
    _data = {},
    _sharedCooldown = {}, -- 用于存储共享冷却时间
    _customButtonHandlers = {},
}

function onCustomBtnClickEvent(playerName, index)
    local list = ButtonManager._customButtonHandlers
    for i = 1, getn(list), 1 do
        local f = list[i]
        if f(playerName, index) then
            return
        end
    end
end

function ButtonManager.RegisterCustomButtonHandler(self, handler)
    tinsert(self._customButtonHandlers, handler)
end

function ButtonManager.GetButton(self, playerName, buttonIndex)
    local playerData = self._data[playerName]
    if not playerData then
        return nil
    end
    return playerData[buttonIndex]
end

function ButtonManager.SetButton(self, buttonData)
    if not buttonData or not buttonData.PlayerName or not buttonData.ButtonIndex then
        exMessageAppendToMessageArea(Localization.get("button_manager.error.incomplete_data"))
        return
    end

    local playerName = buttonData.PlayerName
    local buttonIndex = buttonData.ButtonIndex
    
    local playerData = self._data[playerName]
    if not playerData then
        playerData = {}
        self._data[playerName] = playerData
    end
    local previousButton = playerData[buttonIndex]
    if previousButton ~= nil and previousButton ~= buttonData then
        -- 假如新设置的按钮和之前的按钮不同，则需要处理之前的按钮
        if previousButton.SharedCooldownId then
            -- 如果之前的按钮有共享冷却时间，则移除它
            self:_removeSharedCooldown(previousButton)
        end
    end
    playerData[buttonIndex] = buttonData
    if buttonData.SharedCooldownId then
        -- 如果当前按钮有共享冷却时间，则添加它
        self:_addSharedCooldown(buttonData)
    end

    exCenterTopBtnShowForPlayer(playerName, buttonIndex, buttonData.IconId, buttonData.Text)
    
    SchedulerModule.delay_call(function(buttonData)
        local isButtonEnabled = 1
        if not buttonData.IsEnabled or buttonData.IsEnabled == 0 then
            isButtonEnabled = 0
        end
        -- 观战者除按钮 5（海克斯面板）外，任何刷新都不能重新点亮按钮。
        if buttonData.PlayerIndex ~= nil and buttonData.ButtonIndex ~= 5
            and g_PlayerSpectator ~= nil
            and g_PlayerSpectator[buttonData.PlayerIndex] == true then
            isButtonEnabled = 0
        end
        exCenterTopBtnSetEnableForPlayer(buttonData.PlayerName, buttonData.ButtonIndex, isButtonEnabled)
        if buttonData.IsHighlighted and buttonData.IsHighlighted ~= 0 then
            exCenterTopBtnToggleHighLightForPlayer(buttonData.PlayerName, buttonData.ButtonIndex, 1)
        end
    end, 2, { buttonData })
end

function ButtonManager.OnClick(self, playerName, buttonIndex)
    local buttonData = self:GetButton(playerName, buttonIndex)
    if not buttonData then
        return
    end
    if buttonData.PlayerIndex ~= nil
        and g_PlayerSpectator ~= nil
        and g_PlayerSpectator[buttonData.PlayerIndex] == true
        and buttonIndex ~= 5 then
        return
    end
    if type(buttonData.OnClick) == "function" then
        buttonData:OnClick()
    else
        exMessageAppendToMessageArea(Localization.get("button_manager.error.no_click_event", playerName, buttonIndex))
    end
end

function ButtonManager.SharedCooldown(self, buttonData)
    local sharedCooldownId = buttonData.SharedCooldownId
    if not sharedCooldownId then
        exMessageAppendToMessageArea(Localization.get("button_manager.error.no_sharedcooldown_id", buttonData.PlayerName or "?", buttonData.Title or Localization.get("button.default.unknown")))
        return
    end
    local list = self._sharedCooldown[sharedCooldownId]
    if not list then
        return
    end
    for i = 1, getn(list) do
        local currentButton = list[i]
        if currentButton ~= buttonData then -- 避免自己触发自己的冷却
            -- 电脑席位 CD 互相独立，不吃公共冷却（见附录 D.7）
            if g_IsAutoChessComputerSeat == nil or not g_IsAutoChessComputerSeat(currentButton.PlayerIndex) then
                if type(currentButton.SharedCooldown) == "function" then
                    currentButton:SharedCooldown()
                else
                    exMessageAppendToMessageArea(Localization.get("button_manager.error.no_sharedcooldown_handler", currentButton.PlayerName or "?", currentButton.Title or Localization.get("button.default.unknown")))
                end
            end
        end
    end
end

function ButtonManager._addSharedCooldown(self, buttonData)
    if not buttonData.SharedCooldownId then
        return
    end
    local previousList = self._sharedCooldown[buttonData.SharedCooldownId]
    if not previousList then
        self._sharedCooldown[buttonData.SharedCooldownId] = { buttonData }
        return
    end
    local newList = {}
    for i = 1, getn(previousList) do
        local currentButton = previousList[i]
        if currentButton ~= buttonData then
            tinsert(newList, currentButton)
        end
    end
    tinsert(newList, buttonData)
    self._sharedCooldown[buttonData.SharedCooldownId] = newList
end

function ButtonManager._removeSharedCooldown(self, buttonData)
    if not buttonData.SharedCooldownId then
        return
    end
    local previousList = self._sharedCooldown[buttonData.SharedCooldownId]
    if not previousList then
        return
    end
    local newList = {}
    for i = 1, getn(previousList) do
        local currentButton = previousList[i]
        if currentButton ~= buttonData then
            tinsert(newList, currentButton)
        end
    end
    self._sharedCooldown[buttonData.SharedCooldownId] = newList
end

function CreateButton(buttonData)
    buttonData.Title = buttonData.Title or Localization.get("button.default.title")
    buttonData.Description = buttonData.Description or Localization.get("button.default.description")
    buttonData.MaxUseCount = buttonData.MaxUseCount or nil -- 最大使用次数，如果为 nil 则表示没有限制
    buttonData.CooldownSeconds = buttonData.CooldownSeconds or 0
    buttonData.CooldownRounds = buttonData.CooldownRounds or 0
    buttonData.Text = Localization.get("button_manager.text.not_initialized", buttonData.Title, buttonData.Description)
    if buttonData.SharedCooldownId then
        if not buttonData.PlayerIndex then
            exMessageAppendToMessageArea(Localization.get("button_manager.error.no_playerindex", buttonData.Title or Localization.get("button.default.unknown")))
            return
        end
        local side = "devil"
        if g_IsAngelSeat(buttonData.PlayerIndex) then
            side = "angel"
        end
        buttonData.SharedCooldownId = format("%s_%s", side, buttonData.SharedCooldownId)
        buttonData.SharedCooldownSeconds = buttonData.SharedCooldownSeconds or 1
    end
    if buttonData.IsLocked then
        buttonData.IsEnabled = false
    end

    buttonData._usedCount = 0
    buttonData._cooldownCount = 0
    -- 冷却回调的代际号：外部强制清掉冷却（终极刷新）时 +1，让已经排队的旧回调失效，
    -- 避免它在下一段冷却期间把按钮提前点亮。
    buttonData._cooldownGeneration = 0
    buttonData._multipleUseOnClick = buttonData.OnClick

    buttonData.FormatText = function(self)
        local title = self.Title
        if self.MaxUseCount ~= nil and self._usedCount >= self.MaxUseCount then
            title = self.Title .. Localization.get("button.suffix.used")
        elseif self._cooldownCount > 0 then
            title = self.Title .. Localization.get("button.suffix.cooldown")
        elseif self.MaxUseCount ~= nil then
            if self.MaxUseCount == 1 then
                title = self.Title .. Localization.get("button.suffix.single_use")
            else
                title = self.Title .. Localization.get("button.suffix.use_count", self.MaxUseCount - self._usedCount)
            end
        end
        self.Text = format("%s\n%s", title, self.Description)
    end
    buttonData.OnClick = function(self)
        if not self.IsEnabled then
            return
        end
        if not self:_multipleUseOnClick() then
            return
        end

        -- 触发同侧其他玩家的共享冷却（电脑席位不参与，见附录 D.7）
        if self.SharedCooldownId then
            if g_IsAutoChessComputerSeat == nil or not g_IsAutoChessComputerSeat(self.PlayerIndex) then
                ButtonManager:SharedCooldown(self)
            end
        end

        self._usedCount = self._usedCount + 1

        -- 电脑模仿释放（只有带 SkillKind 的技能按钮会触发；此处已确认释放成功）
        if self.SkillKind ~= nil and g_OnPlayerSkillCast ~= nil then
            g_OnPlayerSkillCast(self.PlayerIndex, self.ButtonIndex, self.SkillKind)
        end

        local canStillUse = self.MaxUseCount == nil or self._usedCount < self.MaxUseCount
        if not canStillUse then
            self.IsEnabled = false
            self:FormatText()
            ButtonManager:SetButton(self)
            return
        end

        if self.CooldownSeconds > 0 then
            self._cooldownCount = self._cooldownCount + 1
            self.IsEnabled = false
            self:FormatText()
            ButtonManager:SetButton(self)
            local generation = self._cooldownGeneration
            SchedulerModule.delay_call(function(self, generation)
                self:_reActivate(generation)
            end, self.CooldownSeconds * 15, { self, generation })
            return
        end

        if self.CooldownRounds > 0 then
            self._cooldownCount = self._cooldownCount + 1
            self.IsEnabled = false
            self:FormatText()
            ButtonManager:SetButton(self)
            local generation = self._cooldownGeneration
            RoundLuaManager.DelayCallOnRoundBegin(function(self, generation)
                self:_reActivate(generation)
            end, { self, generation }, self.CooldownRounds)
            return
        end

        self.IsEnabled = true
        self:FormatText()
        ButtonManager:SetButton(self)
    end
    buttonData.SharedCooldown = function(self)
        if self.SharedCooldownSeconds ~= nil then
            self._cooldownCount = self._cooldownCount + 1
            self.IsEnabled = false
            self:FormatText()
            ButtonManager:SetButton(self)
            local generation = self._cooldownGeneration
            SchedulerModule.delay_call(function(self, generation)
                self:_reActivate(generation)
            end, self.SharedCooldownSeconds * 15, { self, generation })
            return
        end
    end
    buttonData._reActivate = function(self, generation)
        if ButtonManager:GetButton(self.PlayerName, self.ButtonIndex) ~= self then
            exMessageAppendToMessageArea(Localization.get("button_manager.error.overwritten_cannot_restore", self.PlayerName or "?", self.Title or Localization.get("button.default.unknown")))
            return
        end
        if generation ~= nil and generation ~= self._cooldownGeneration then
            -- 冷却已经被外部清掉（终极刷新补次数），这次回调作废。
            return
        end
        if (self._cooldownCount or 0) > 0 then
            self._cooldownCount = self._cooldownCount - 1
        else
            self._cooldownCount = 0
        end
        if self._cooldownCount > 0 then
            return
        end
        if (self.MaxUseCount ~= nil and self._usedCount >= self.MaxUseCount) or self.IsLocked then
            -- 冷却已走完但按钮仍不可用（次数用尽 / 未解锁）：只刷新标题，保持禁用。
            self:FormatText()
            ButtonManager:SetButton(self)
            return
        end
        if self.ButtonIndex ~= 5 and self.PlayerIndex ~= nil
            and g_PlayerSpectator ~= nil
            and g_PlayerSpectator[self.PlayerIndex] == true then
            self.IsEnabled = false
            self:FormatText()
            ButtonManager:SetButton(self)
            return
        end
        self.IsEnabled = true
        self:FormatText()
        ButtonManager:SetButton(self)
    end

    buttonData:FormatText()
    return buttonData
end

function _ALERT(msg)
    exAddTextToPublicBoard(msg, 10)
end

-- ===== 投降 / 清场 / 观战（按钮 6 的两级弹窗）=====
g_SurrenderMenuDialogIdBase = 220
g_SurrenderSpectateDialogIdBase = 230
g_HextechPanelRound3Ready = g_HextechPanelRound3Ready or false

function g_RestoreSurrenderButton(playerIndex)
    local button = ButtonManager:GetButton("Player_" .. playerIndex, 6)
    if button ~= nil then
        button._usedCount = 0
        button._cooldownCount = 0
        button.IsEnabled = true
        button:FormatText()
        ButtonManager:SetButton(button)
    end
end

function g_SetSurrenderButtonToSpectateMode(playerIndex)
    local button = ButtonManager:GetButton("Player_" .. playerIndex, 6)
    if button ~= nil then
        button.Title = Localization.get("button.spectate.title")
        button.Description = Localization.get("button.spectate.description")
        if button.SharedCooldownId ~= nil then
            ButtonManager:_removeSharedCooldown(button)
            button.SharedCooldownId = nil
            button.SharedCooldownSeconds = nil
        end
        button._usedCount = 0
        button._cooldownCount = 0
        button.IsEnabled = true
        button:FormatText()
        ButtonManager:SetButton(button)
    end
end

function g_GetSurrenderSpectateBeneficiary(playerIndex)
    if g_SeatToSide == nil or g_SideSeatsOf == nil then
        return nil
    end
    local side = g_SeatToSide(playerIndex)
    if side == nil then
        return nil
    end
    local seats = g_SideSeatsOf(side)
    if seats == nil then
        return nil
    end
    local candidates = {}
    for i = 1, 4, 1 do
        local seat = seats[i]
        if seat ~= nil and seat ~= playerIndex
            and P ~= nil and P[seat] ~= nil and ObjectIsAlive(P[seat])
            and (g_PowerSlotVacated == nil or g_PowerSlotVacated[seat] ~= 1)
            and (g_PlayerSpectator == nil or g_PlayerSpectator[seat] ~= true)
            and (g_AutoSurrender == nil or g_AutoSurrender.PlayerNowDied == nil
                or g_AutoSurrender.PlayerNowDied[seat] ~= 1) then
            tinsert(candidates, seat)
        end
    end
    if getn(candidates) == 0 then
        return nil
    end
    local pick = floor(GetRandomNumber() * getn(candidates)) + 1
    if pick > getn(candidates) then
        pick = getn(candidates)
    end
    return candidates[pick]
end

function g_OpenSurrenderSpectateMenu(playerIndex)
    if g_PlayerSpectator ~= nil and g_PlayerSpectator[playerIndex] == true then
        return false
    end
    local playerName = "Player_" .. playerIndex
    if g_SurrenderUsed ~= nil and g_SurrenderUsed[playerIndex] == true then
        -- 投降次数已用完：按钮仍可点，进入“清场 / 观战”菜单。
        g_SetSurrenderButtonToSpectateMode(playerIndex)
        exHideCustomBtnChoiceDialogForPlayer(playerName)
        exHideLongTextDialogForPlayer(playerName)
        exShowLongTextDialogForPlayer(playerName,
            g_SurrenderMenuDialogIdBase + playerIndex,
            Localization.get("clear_vote.menu_text_after_surrender"),
            Localization.get("clear_vote.menu_choice"),
            Localization.get("surrender.choice.spectate"), "")
        return true
    end
    exHideCustomBtnChoiceDialogForPlayer(playerName)
    exHideLongTextDialogForPlayer(playerName)
    exShowLongTextDialogForPlayer(playerName,
        g_SurrenderMenuDialogIdBase + playerIndex,
        Localization.get("clear_vote.menu_text"),
        Localization.get("surrender.choice.surrender"),
        Localization.get("clear_vote.menu_choice"),
        Localization.get("surrender.choice.spectate"))
    return true
end

function g_ShowSurrenderSpectateConfirm(playerIndex)
    local playerName = "Player_" .. playerIndex
    if g_GetSurrenderSpectateBeneficiary(playerIndex) == nil then
        exHideLongTextDialogForPlayer(playerName)
        exHideCustomBtnChoiceDialogForPlayer(playerName)
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("surrender.spectate.no_teammate"), 8)
        g_RestoreSurrenderButton(playerIndex)
        return false
    end
    exHideLongTextDialogForPlayer(playerName)
    exShowLongTextDialogForPlayer(playerName,
        g_SurrenderSpectateDialogIdBase + playerIndex,
        Localization.get("surrender.spectate_text"),
        Localization.get("surrender.choice.spectate"),
        Localization.get("surrender.choice.cancel"), "")
    return true
end

function g_CancelSurrenderSpectateDialog(playerIndex)
    local playerName = "Player_" .. playerIndex
    exHideLongTextDialogForPlayer(playerName)
    exHideCustomBtnChoiceDialogForPlayer(playerName)
    g_RestoreSurrenderButton(playerIndex)
end

function g_EnsureHextechPanelButtonForPlayer(playerIndex)
    if (tonumber(exCounterGetByName("lvc")) or 0) < 3 then
        return
    end
    local playerName = "Player_" .. playerIndex
    local button = ButtonManager:GetButton(playerName, 5)
    if button == nil and CenterTopBtnFunc_CreateHextechPanelButton ~= nil then
        button = CenterTopBtnFunc_CreateHextechPanelButton(playerIndex)
    end
    if button ~= nil then
        button.IsEnabled = true
        button:FormatText()
        ButtonManager:SetButton(button)
    end
end

function g_EnsureHextechPanelButtonFromRound3()
    local round = tonumber(exCounterGetByName("lvc")) or 0
    if round < 3 or g_HextechPanelRound3Ready == true then
        return
    end
    g_HextechPanelRound3Ready = true
    for playerIndex = 1, 8, 1 do
        g_EnsureHextechPanelButtonForPlayer(playerIndex)
    end
end

function g_DisableButtonsForSpectatingPlayer(playerIndex)
    local playerName = "Player_" .. playerIndex
    for buttonIndex = 1, 8, 1 do
        if buttonIndex ~= 5 then
            local button = ButtonManager:GetButton(playerName, buttonIndex)
            if button ~= nil then
                button.IsEnabled = false
                button:FormatText()
                ButtonManager:SetButton(button)
            end
        end
    end
    if BOMBID ~= nil and BOMBID[playerIndex] ~= nil
        and exObjectDeleteBtnAtTop ~= nil then
        exObjectDeleteBtnAtTop(BOMBID[playerIndex])
    end
    g_EnsureHextechPanelButtonForPlayer(playerIndex)
end

function g_SurrenderSpectateConfirm(playerIndex)
    local playerName = "Player_" .. playerIndex
    exHideLongTextDialogForPlayer(playerName)
    exHideCustomBtnChoiceDialogForPlayer(playerName)
    local beneficiaryIndex = g_GetSurrenderSpectateBeneficiary(playerIndex)
    if beneficiaryIndex == nil then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("surrender.spectate.no_teammate"), 8)
        g_RestoreSurrenderButton(playerIndex)
        return false
    end
    if HextechRune ~= nil and HextechRune.SetSelectionPageVisible ~= nil then
        HextechRune:SetSelectionPageVisible(playerIndex, false)
    end
    if g_ForgeClearCards ~= nil then
        g_ForgeClearCards(playerIndex)
    end
    if g_ForgeQueue ~= nil then
        g_ForgeQueue[playerIndex] = nil
    end
    local ok = false
    if TransferPlayerStateForSpectate ~= nil then
        ok = TransferPlayerStateForSpectate(playerIndex, beneficiaryIndex)
    end
    if not ok then
        g_RestoreSurrenderButton(playerIndex)
        return false
    end
    if HextechRune ~= nil and HextechRune.HideSelectionHint ~= nil then
        HextechRune:HideSelectionHint(playerIndex)
    end
    g_DisableButtonsForSpectatingPlayer(playerIndex)
    local sideName = Localization.get("side.devil")
    if g_IsAngelSeat ~= nil and g_IsAngelSeat(playerIndex) then
        sideName = Localization.get("side.angel")
    end
    local spectateMessage = Localization.get(
        "surrender.public.spectate", sideName, playerIndex)
    exAddTextToPublicBoard(spectateMessage, 10)
    exMessageAppendToMessageArea(spectateMessage)
    return true
end

function g_HandleSurrenderSpectateDialogEvent(playerName, btnIndex, dialogId)
    if g_PlayerNameToIndex == nil then
        return false
    end
    local playerIndex = g_PlayerNameToIndex[playerName]
    if playerIndex == nil then
        return false
    end
    if dialogId == g_SurrenderMenuDialogIdBase + playerIndex then
        if g_SurrenderUsed ~= nil and g_SurrenderUsed[playerIndex] == true then
            -- 投降已用：菜单只有“清场 / 观战”两项。
            if btnIndex == 1 then
                exHideLongTextDialogForPlayer(playerName)
                exHideCustomBtnChoiceDialogForPlayer(playerName)
                g_OpenClearFieldVote(playerIndex)
            elseif btnIndex == 2 then
                g_ShowSurrenderSpectateConfirm(playerIndex)
            end
            return true
        end
        if btnIndex == 1 then
            exHideLongTextDialogForPlayer(playerName)
            exHideCustomBtnChoiceDialogForPlayer(playerName)
            if g_SurrenderUsed == nil then
                g_SurrenderUsed = {}
            end
            if RequestSurrender(playerIndex, false) then
                g_SurrenderUsed[playerIndex] = true
                g_SetSurrenderButtonToSpectateMode(playerIndex)
            end
        elseif btnIndex == 2 then
            exHideLongTextDialogForPlayer(playerName)
            exHideCustomBtnChoiceDialogForPlayer(playerName)
            g_OpenClearFieldVote(playerIndex)
        elseif btnIndex == 3 then
            g_ShowSurrenderSpectateConfirm(playerIndex)
        end
        return true
    end
    if dialogId == g_SurrenderSpectateDialogIdBase + playerIndex then
        if btnIndex == 1 then
            g_SurrenderSpectateConfirm(playerIndex)
        elseif btnIndex == 2 then
            g_CancelSurrenderSpectateDialog(playerIndex)
        end
        return true
    end
    return false
end

-- ===== 投票清场：双方真人共同投票，双方都“同意 > 不同意”才立即清场 =====
-- 计分与投降一致：同意 +1、弃权 0、不同意 -1；每回合每侧只能发起一次（最多 2 次/回合）。
g_ClearVoteDialogIdBase = 240
g_ClearFieldVote = g_ClearFieldVote or {
    Active = false,
    Session = 0,
    Votes = {},
    Scores = { [7] = 0, [8] = 0 },
}
g_ClearVoteLastInitRound = g_ClearVoteLastInitRound or {}
g_SurrenderVoteActiveUntil = g_SurrenderVoteActiveUntil or {}
g_SurrenderVoteStartFrame = g_SurrenderVoteStartFrame or {}
g_SurrenderVoteVoted = g_SurrenderVoteVoted or { [7] = {}, [8] = {} }

function g_IsSurrenderVoteActiveOnSide(sideIndex)
    if sideIndex == nil then
        return false
    end
    local activeUntil = g_SurrenderVoteActiveUntil[sideIndex]
    return activeUntil ~= nil and GetFrame() < activeUntil
end

-- RequestSurrender 开头调用：本侧已有投降投票时阻止并个人播报（另一侧投降投票、清场投票互不影响）。
function g_BeginSurrenderVoteGuard(playerIndex, isAutoSurrender)
    local sideIndex = g_SeatToSide(playerIndex)
    if sideIndex == nil or g_IsSurrenderVoteActiveOnSide(sideIndex) then
        if not isAutoSurrender then
            exAddTextToPublicBoardForPlayer("Player_" .. playerIndex,
                Localization.get("surrender.error.active"), 8)
        end
        return false
    end
    g_SurrenderVoteActiveUntil[sideIndex] = GetFrame() + 315
    local startFrame = GetFrame()
    g_SurrenderVoteStartFrame[sideIndex] = startFrame
    g_SurrenderVoteVoted[sideIndex] = {}
    if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
        -- 投降投票结算会关掉本侧长文本弹窗；若此时清场投票还在进行，稍后恢复清场弹窗。
        SchedulerModule.delay_call(g_ReShowClearVoteDialogsAfterSurrenderDelayed,
            322, { sideIndex, startFrame })
    end
    return true
end

-- 投票资格：当前在场的真人，排除电脑、观战、掉线/退出、已淘汰席位。
function g_IsClearVoteEligibleSeat(seat)
    if seat == nil or P == nil or P[seat] == nil or AI == nil then
        return false
    end
    if AI[seat] == 1 then
        return false
    end
    if g_PlayerSpectator ~= nil and g_PlayerSpectator[seat] == true then
        return false
    end
    if g_PowerSlotVacated ~= nil and g_PowerSlotVacated[seat] == 1 then
        return false
    end
    if g_AutoSurrender ~= nil and g_AutoSurrender.PlayerNowDied ~= nil
        and g_AutoSurrender.PlayerNowDied[seat] == 1 then
        return false
    end
    if ObjectIsAlive ~= nil and not ObjectIsAlive(P[seat]) then
        return false
    end
    return true
end

function g_GetClearVoteSideName(side)
    if side == 8 then
        return Localization.get("side.angel")
    end
    return Localization.get("side.devil")
end

function g_ShowClearVoteDialogToSeat(seat)
    local targetPlayerName = "Player_" .. seat
    local perspectiveKey = "clear_vote.vote_side.enemy"
    if g_SeatToSide(seat) == g_ClearFieldVote.InitiatorSide then
        perspectiveKey = "clear_vote.vote_side.self"
    end
    exHideCustomBtnChoiceDialogForPlayer(targetPlayerName)
    exHideLongTextDialogForPlayer(targetPlayerName)
    exShowLongTextDialogForPlayer(targetPlayerName,
        g_ClearVoteDialogIdBase + seat,
        Localization.get("clear_vote.vote_text",
            Localization.get(perspectiveKey)),
        Localization.get("clear_vote.choice.agree"),
        Localization.get("clear_vote.choice.abstain"),
        Localization.get("clear_vote.choice.oppose"))
end

function g_OpenClearFieldVote(playerIndex)
    local playerName = "Player_" .. playerIndex
    if g_ClearFieldVote.Active then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("clear_vote.error.active"), 8)
        return false
    end
    if not g_IsClearVoteEligibleSeat(playerIndex) then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("clear_vote.error.ineligible"), 8)
        return false
    end
    local side = g_SeatToSide(playerIndex)
    local round = tonumber(exCounterGetByName("lvc")) or 0
    if side == nil then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("clear_vote.error.ineligible"), 8)
        return false
    end
    if g_ClearVoteLastInitRound[side] == round then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("clear_vote.error.side_used"), 8)
        return false
    end
    if g_KillAllUnitsOnField == nil then
        exAddTextToPublicBoardForPlayer(playerName,
            Localization.get("clear_vote.error.unavailable"), 8)
        return false
    end
    g_ClearVoteLastInitRound[side] = round
    g_ClearFieldVote.Active = true
    g_ClearFieldVote.InitiatorSide = side
    g_ClearFieldVote.Session = (g_ClearFieldVote.Session or 0) + 1
    g_ClearFieldVote.StartFrame = GetFrame()
    g_ClearFieldVote.Votes = {}
    g_ClearFieldVote.Scores = { [7] = 0, [8] = 0 }
    local session = g_ClearFieldVote.Session
    exAddTextToPublicBoard(Localization.get("clear_vote.public.start",
        g_GetClearVoteSideName(side), playerIndex), 10)
    for seat = 1, 8, 1 do
        if g_IsClearVoteEligibleSeat(seat) then
            g_ShowClearVoteDialogToSeat(seat)
        end
    end
    if SchedulerModule ~= nil and SchedulerModule.delay_call ~= nil then
        -- 15 帧 = 1 秒；20 秒投票窗口（与投降一致）。
        SchedulerModule.delay_call(g_FinishClearFieldVoteDelayed, 300, { session })
    else
        g_FinishClearFieldVote()
    end
    return true
end

function g_HandleClearFieldVoteDialogEvent(playerName, btnIndex, dialogId)
    if not g_ClearFieldVote.Active or dialogId == nil then
        return false
    end
    local seat = dialogId - g_ClearVoteDialogIdBase
    if seat < 1 or seat > 8 then
        return false
    end
    if playerName ~= "Player_" .. seat then
        return false
    end
    if not g_IsClearVoteEligibleSeat(seat) then
        return true
    end
    local delta = 0
    local messageKey = nil
    if btnIndex == 1 then
        delta = 1
        messageKey = "clear_vote.public.agree"
    elseif btnIndex == 2 then
        delta = 0
        messageKey = "clear_vote.public.abstain"
    elseif btnIndex == 3 then
        delta = -1
        messageKey = "clear_vote.public.oppose"
    else
        return true
    end
    local side = g_SeatToSide(seat)
    if side == nil then
        return true
    end
    local old = g_ClearFieldVote.Votes[seat] or 0
    g_ClearFieldVote.Votes[seat] = delta
    g_ClearFieldVote.Scores[side] = g_ClearFieldVote.Scores[side] - old + delta
    exAddTextToPublicBoard(Localization.get(messageKey,
        g_GetClearVoteSideName(side), seat), 30)
    g_TryFinishClearFieldVoteIfAllVoted()
    return true
end

-- 所有有效真人（两侧，排除电脑/观战/掉线/淘汰/空位）都投完后立即结算清场投票。
function g_TryFinishClearFieldVoteIfAllVoted()
    if not g_ClearFieldVote.Active then
        return false
    end
    local eligibleCount = 0
    for seat = 1, 8, 1 do
        if g_IsClearVoteEligibleSeat(seat) then
            eligibleCount = eligibleCount + 1
            if g_ClearFieldVote.Votes[seat] == nil then
                return false
            end
        end
    end
    if eligibleCount < 1 then
        return false
    end
    g_FinishClearFieldVote()
    return true
end

function g_FinishClearFieldVoteDelayed(session)
    if not g_ClearFieldVote.Active or g_ClearFieldVote.Session ~= session then
        return
    end
    g_FinishClearFieldVote()
end

function g_ReShowClearVoteDialogsAfterSurrenderDelayed(sideIndex, startFrame)
    if not g_ClearFieldVote.Active then
        return
    end
    -- 本侧若已接上一场新的投降投票，就不要去覆盖它的弹窗。
    if g_SurrenderVoteStartFrame ~= nil
        and g_SurrenderVoteStartFrame[sideIndex] ~= startFrame
        and g_IsSurrenderVoteActiveOnSide(sideIndex) then
        return
    end
    for seat = 1, 8, 1 do
        if g_SeatToSide(seat) == sideIndex and g_IsClearVoteEligibleSeat(seat) then
            g_ShowClearVoteDialogToSeat(seat)
        end
    end
end

function g_FinishClearFieldVote()
    if not g_ClearFieldVote.Active then
        return
    end
    g_ClearFieldVote.Active = false
    -- 清场弹窗关闭时，若本侧已有更晚发起的投降投票且仍在进行，保留它的弹窗。
    for seat = 1, 8, 1 do
        local side = g_SeatToSide(seat)
        local keepSurrenderDialog = side ~= nil
            and g_IsSurrenderVoteActiveOnSide(side)
            and g_SurrenderVoteStartFrame ~= nil
            and g_SurrenderVoteStartFrame[side] ~= nil
            and g_SurrenderVoteStartFrame[side] > (g_ClearFieldVote.StartFrame or 0)
        if not keepSurrenderDialog then
            exHideLongTextDialogForPlayer("Player_" .. seat)
        end
    end
    -- 按结算时仍在场且有资格的真人重算；中途观战/退出/淘汰者的票作废。
    local scores = { [7] = 0, [8] = 0 }
    local eligible = { [7] = 0, [8] = 0 }
    for seat = 1, 8, 1 do
        if g_IsClearVoteEligibleSeat(seat) then
            local side = g_SeatToSide(seat)
            if side ~= nil then
                eligible[side] = eligible[side] + 1
                scores[side] = scores[side] + (g_ClearFieldVote.Votes[seat] or 0)
            end
        end
    end
    local passed = false
    if eligible[7] > 0 or eligible[8] > 0 then
        passed = true
        for side = 7, 8, 1 do
            -- 没有真人投票的一侧视为空位参与；有真人的一侧要求同意 > 不同意。
            if eligible[side] > 0 and scores[side] <= 0 then
                passed = false
            end
        end
    end
    if passed then
        exAddTextToPublicBoard(Localization.get("clear_vote.public.pass"), 15)
        if g_KillAllUnitsOnField ~= nil then
            g_KillAllUnitsOnField()
        end
    else
        exAddTextToPublicBoard(Localization.get("clear_vote.public.fail"), 15)
    end
    g_ClearFieldVote.Votes = {}
    g_ClearFieldVote.Scores = { [7] = 0, [8] = 0 }
end

-- 投降投票：记录本侧某个有效真人已投票；本侧有效真人全部投完后立即结算。
function g_SurrenderRecordVote(seat, btnIndex)
    local side = g_SeatToSide(seat)
    if side == nil or not g_IsSurrenderVoteActiveOnSide(side) then
        return
    end
    if not g_IsClearVoteEligibleSeat(seat) then
        return
    end
    if g_SurrenderVoteVoted[side] == nil then
        g_SurrenderVoteVoted[side] = {}
    end
    g_SurrenderVoteVoted[side][seat] = true
    local eligibleCount = 0
    for s = 1, 8, 1 do
        if g_SeatToSide(s) == side and g_IsClearVoteEligibleSeat(s) then
            eligibleCount = eligibleCount + 1
            if not g_SurrenderVoteVoted[side][s] then
                return
            end
        end
    end
    if eligibleCount > 0 then
        g_FinishSurrenderVoteEarly(side)
    end
end

function g_FinishSurrenderVoteEarly(sideIndex)
    if not g_IsSurrenderVoteActiveOnSide(sideIndex) then
        return
    end
    g_SurrenderVoteActiveUntil[sideIndex] = 0
    local side = "devil"
    local disableScript = "PlyrCivilian/Dsurrendering"
    local resultScript = "/DOWNSURRENDER"
    local score = devil_surrender or 0
    if sideIndex == 8 then
        side = "angel"
        disableScript = "PlyrCreeps/Asurrendering"
        resultScript = "/UPSURRENDER"
        score = angel_surrender or 0
    end
    -- 停止等待 20 秒定时器的投降结算脚本，避免稍后重复结算/重复播报。
    if exDisableWBScript ~= nil then
        exDisableWBScript(disableScript)
    end
    local sideSeats = g_SideSeatsOf(sideIndex)
    if sideSeats ~= nil then
        for i = 1, 4, 1 do
            exHideLongTextDialogForPlayer("Player_" .. sideSeats[i])
        end
    end
    if score > 0 then
        exAddTextToPublicBoard(Localization.get("surrender.public." .. side .. "_pass"), 10)
        if exEnableWBScript ~= nil then
            exEnableWBScript(resultScript)
        end
    else
        exAddTextToPublicBoard(Localization.get("surrender.public." .. side .. "_fail"), 10)
    end
    g_SurrenderVoteVoted[sideIndex] = {}
end
