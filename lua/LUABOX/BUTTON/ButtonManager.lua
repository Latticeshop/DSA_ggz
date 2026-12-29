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

-- ===== 投降 / 观战（按钮 6 的两级弹窗）=====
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
    if g_SurrenderUsed ~= nil and g_SurrenderUsed[playerIndex] == true then
        -- 投降次数已用完：按钮仍可点，但只能进入观战确认。
        g_SetSurrenderButtonToSpectateMode(playerIndex)
        return g_ShowSurrenderSpectateConfirm(playerIndex)
    end
    local playerName = "Player_" .. playerIndex
    exHideCustomBtnChoiceDialogForPlayer(playerName)
    exHideLongTextDialogForPlayer(playerName)
    exShowLongTextDialogForPlayer(playerName,
        g_SurrenderMenuDialogIdBase + playerIndex,
        Localization.get("surrender.menu_text"),
        Localization.get("surrender.choice.surrender"),
        Localization.get("surrender.choice.spectate"), "")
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
        if btnIndex == 1 then
            exHideLongTextDialogForPlayer(playerName)
            exHideCustomBtnChoiceDialogForPlayer(playerName)
            if g_SurrenderUsed == nil then
                g_SurrenderUsed = {}
            end
            g_SurrenderUsed[playerIndex] = true
            g_SetSurrenderButtonToSpectateMode(playerIndex)
            RequestSurrender(playerIndex, false)
        elseif btnIndex == 2 then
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
