local fastQuestChatBubble = X2Player:GetFeatureSet().fastQuestChatBubble
local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local windowWidth = UIParent:GetScreenWidth()
local windowHeight = UIParent:GetScreenHeight()
local directingFadeTime = 0
local NEXT_TALK_TYPE = {
  NONE = 0,
  HAS_NEXT = 1,
  COMPLETE = 2
}
local REWARD_TYPE = {DEFAULT = 1, SELECTIVE = 2}
local RESOLUTION_RATIO = {
  w = windowWidth / 1680,
  h = windowHeight / 1050
}
local DIRECTING_TYPE = {
  NONE = 1,
  START = 2,
  PROGRESS_TALK = 3,
  COMPLETE = 4
}
local DIRECTION_VALUE = {
  BUBBLE_INVAILD_TYPE_FOR_BACKWARD = 0,
  FADE_TIME = 370,
  QUEST_PAGE_VIEW_MAX = 4,
  BASE_REWARD_MAX = 4
}
local DEFAULT_FONT_RATE = F_LAYOUT.CalcDontApplyUIScale(RESOLUTION_RATIO.h * 212) / 212
local UI_SCALE = {
  GetFontSizeFunc = function(value)
    return math.floor(value * DEFAULT_FONT_RATE + 4602678819172646912)
  end,
  GetWidthFunc = function(value)
    return math.floor(F_LAYOUT.CalcDontApplyUIScale(RESOLUTION_RATIO.w * value))
  end,
  GetHeightFunc = function(value)
    return math.floor(F_LAYOUT.CalcDontApplyUIScale(RESOLUTION_RATIO.h * value))
  end
}
local QUEST_BTN_MARK = {
  {
    makeMark = function(button, state)
      if state == "start" then
        button.stateMark:SetTextureInfo("quest_mark00", "green")
      else
        button.stateMark:SetTextureInfo("quest_mark01", "green")
      end
    end
  },
  {
    makeMark = function(button, state)
      button.stateMark:SetTextureInfo("quest_mark_chronicle")
    end
  },
  {
    makeMark = function(button, state)
      if state == "complete" then
        button.stateMark:SetTextureInfo("quest_mark01", "purple")
      elseif state == "letItDone" then
        button.stateMark:SetTextureInfo("quest_mark_half_p")
      else
        button.stateMark:SetTextureInfo("quest_mark00", "purple")
      end
    end
  },
  {
    makeMark = function(button, state)
      if state == "complete" then
        button.stateMark:SetTextureInfo("quest_mark01", "purple")
      elseif state == "letItDone" then
        button.stateMark:SetTextureInfo("quest_mark_half_p")
      else
        button.stateMark:SetTextureInfo("quest_mark00", "purple")
      end
    end
  },
  {
    makeMark = function(button, state)
      button.stateMark:SetTextureInfo("quest_mark_hunt")
    end
  },
  {
    makeMark = function(button, state)
      if state == "complete" then
        button.stateMark:SetTextureInfo("quest_mark_local01")
      elseif state == "letItDone" then
        button.stateMark:SetTextureInfo("quest_mark_half_y")
      else
        button.stateMark:SetTextureInfo("quest_mark_local00")
      end
    end
  },
  {
    makeMark = function(button, state)
      if state == "complete" then
        button.stateMark:SetTextureInfo("quest_mark01", "yellow")
      elseif state == "letItDone" then
        button.stateMark:SetTextureInfo("quest_mark_half_y")
      else
        button.stateMark:SetTextureInfo("quest_mark00", "yellow")
      end
    end
  }
}
local function CreateFadeWnd()
  local w = CreateEmptyWindow("QuestDirectingFadeWindow", "UIParent")
  w:Show(false)
  w:SetExtent(windowWidth, windowHeight)
  local panel = w:CreateColorDrawableByKey("quest_content_directing_fade_out", "overlay")
  panel:AddAnchor("TOPLEFT", w, 0, 0)
  panel:AddAnchor("BOTTOMRIGHT", w, 0, 0)
  w.panel = panel
  local function OnScale()
    w:AddAnchor("TOPLEFT", "UIParent", 0, 0)
    w:AddAnchor("BOTTOMRIGHT", "UIParent", 0, 0)
  end
  w:SetHandler("OnScale", OnScale)
  function w:SetFadeEndFunc(OnFadeInEndFunc, OnFadeOutEndFunc)
    local fadeTime = 0
    self:ReleaseHandler("OnUpdate")
    self:ReleaseHandler("OnVisibleChanged")
    self.fadingNow = true
    function self:OnUpdateFadeIn(dt)
      fadeTime = dt + fadeTime
      if fadeTime > directingFadeTime then
        self:Show(false, directingFadeTime)
        self:ReleaseHandler("OnUpdate")
        self:SetHandler("OnVisibleChanged", self.OnVisibleChanged)
        OnFadeInEndFunc()
      end
    end
    self:SetHandler("OnUpdate", self.OnUpdateFadeIn)
    function self:OnVisibleChanged(visible)
      if visible == false then
        self:ReleaseHandler("OnVisibleChanged")
        OnFadeOutEndFunc()
        self.fadingNow = false
      end
    end
  end
  return w
end
local fadeWnd = CreateFadeWnd()
fadeWnd:SetUILayer("questdirecting")
ADDON:RegisterContentWidget(UIC_QUEST_CINEMA_FADE_WND, fadeWnd)
local GetActionsKeyBinding = function(widget, action, message)
  local keyIndex = {
    d = 1,
    f = 2,
    g = 3
  }
  local function GetBindingText(type)
    local index = keyIndex[type]
    if index == nil then
      index = 0
    end
    return string.upper(X2Hotkey:GetOptionBinding("quest_directing_interaction", 1, false, index) or "")
  end
  local str = ""
  if action == "next" then
    str = string.format("%s(%s)", locale.questContext.next, GetBindingText("f"))
  elseif action == "prev" then
    str = string.format("%s(%s)", locale.questContext.prev, GetBindingText("d"))
  elseif action == "confirm" then
    str = string.format("%s(%s)", locale.questContext.ok, F_TEXT.SetSlashFormat(GetBindingText("f"), GetBindingText("g")))
  elseif action == "talk" then
    str = string.format("%s(%s)", GetUIText(COMMON_TEXT, "talk"), GetBindingText("f"))
  elseif action == "force_skip" then
    str = string.format("%s(%s)", X2Locale:LocalizeUiText(QUEST_TEXT, "skip"), GetBindingText("g"))
  elseif action == "force_ok" then
    str = string.format("%s(%s)", X2Locale:LocalizeUiText(QUEST_TEXT, "force_ok"), GetBindingText("g"))
  elseif action == "force_complete" then
    str = string.format("%s(%s)", X2Locale:LocalizeUiText(QUEST_TEXT, "force_complete"), GetBindingText("g"))
  elseif action == "prevPage" then
    str = string.format("%s(%s)", X2Locale:LocalizeUiText(QUEST_TEXT, "prevPage"), GetBindingText("d"))
  elseif action == "nextPage" then
    str = string.format("%s(%s)", X2Locale:LocalizeUiText(QUEST_TEXT, "nextPage"), GetBindingText("f"))
  elseif action == "etc" then
    str = string.format("%s(%s)", message, F_TEXT.SetSlashFormat(GetBindingText("f"), GetBindingText("g")))
  end
  widget:SetText(str)
end
local function GetButtonControl(widget, arg)
  local IsActiveControl = function(control)
    if control ~= nil and control:IsVisible() == true and control:IsEnabled() == true then
      return true
    end
    return false
  end
  if widget.selectBaseFrame ~= nil and widget.selectBaseFrame:IsVisible() == true then
    if arg == 1 then
      if IsActiveControl(widget.selectBaseFrame.prevPageBtn) then
        return widget.selectBaseFrame.prevPageBtn
      end
    elseif arg == 2 and IsActiveControl(widget.selectBaseFrame.nextPageBtn) then
      return widget.selectBaseFrame.nextPageBtn
    end
    return nil
  end
  if arg == 1 then
    if IsActiveControl(widget.prevButton) then
      return widget.prevButton
    end
  elseif arg == 2 then
    if IsActiveControl(widget.nextButton) then
      return widget.nextButton
    elseif IsActiveControl(widget.confirmButton) then
      return widget.confirmButton
    end
  elseif arg == 3 then
    if IsActiveControl(widget.forceSkipButton) then
      if widget.directingType ~= DIRECTING_TYPE.PROGRESS_TALK then
        return widget.forceSkipButton
      end
    elseif IsActiveControl(widget.confirmButton) then
      return widget.confirmButton
    end
  end
  return nil
end
local CreateScrollBar = function(id, parent)
  local scroll = W_CTRL.CreateScroll(id, parent)
  function scroll:SetScroll(totalLines, currentLine, pagePerMaxLines)
    local visible = pagePerMaxLines < totalLines and true or false
    self:Show(visible)
    if visible then
      local maxValue = totalLines - pagePerMaxLines
      self.vs:SetMinMaxValues(0, maxValue)
      self.vs:SetPageStep(pagePerMaxLines)
      self.vs:SetValue(currentLine, false)
      self.vs:SetValueStep(1)
      self:SetButtonMoveStep(self.vs:GetValueStep())
      self:SetWheelMoveStep(self.vs:GetValueStep())
    else
      self.vs:SetMinMaxValues(0, 0)
      self.vs:SetValueStep(0)
      self.vs:SetPageStep(0)
    end
  end
  return scroll
end
local SetControlVisibleAndEnable = function(control, visible, enable)
  if control ~= nil then
    control:Show(visible)
    control:Enable(enable)
  end
end
local function UpdateRewardState(wnd, questState, qtype)
  if wnd.isExistReward == false then
    return false
  end
  if questState == DIRECTING_TYPE.PROGRESS_TALK then
    return false
  else
    if questState ~= DIRECTING_TYPE.START and X2Quest:GetQuestContextRewardSelectiveItemAllCount(qtype) > 0 then
      wnd.rewardType = REWARD_TYPE.SELECTIVE
    end
    return true
  end
end
local function GetDirectingFadeTime(qtype)
  if X2Quest:IsMainQuest(qtype) == true and GetOptionItemValue(OIT_USEQUESTDIRECTINGCLOSEUPCAMERA) == 1 then
    return DIRECTION_VALUE.FADE_TIME
  end
  return 0
end
local function FillRewards(wnd, questState, qtype)
  wnd.rewardType = REWARD_TYPE.DEFAULT
  wnd:UpdateRewardInfo(qtype, questState)
end
local CreateRewardLabelWidget = function(id, parent, type, isAutoSize)
  local widget = parent:CreateChildWidget(type, id, 0, true)
  if isAutoSize == true then
    widget:SetAutoResize(true)
  end
  widget.style:SetAlign(ALIGN_LEFT)
  return widget
end
local SetLabelWidgetLayOut = function(my, width, fontHeight, tartget, myAnchor, targetAnchor, offsetX, offsetY, isShow)
  my:RemoveAllAnchors()
  if width ~= nil then
    my:SetExtent(width, fontHeight)
  else
    my:SetHeight(fontHeight)
  end
  my.style:SetFontSize(fontHeight)
  if targetAnchor == nil then
    my:AddAnchor(myAnchor, tartget, offsetX, offsetY)
  else
    my:AddAnchor(myAnchor, tartget, targetAnchor, offsetX, offsetY)
  end
  my:Show(isShow)
end
local function CreateQuestCinemaTypeButton(widget, id, keyBindingType, buttonSkin, align)
  local button = widget:CreateChildWidget("button", id, 0, true)
  button:Show(true)
  button:SetSounds("quest_directing_mode")
  button.style:SetAlign(align)
  GetActionsKeyBinding(button, keyBindingType)
  ApplyButtonSkin(button, buttonSkin)
  button:SetAutoResize(true)
  return button
end
local HideSelectQuestButtonAll = function(cinemaWnd)
  if cinemaWnd == nil then
    return
  end
  cinemaWnd.selectQuestType = nil
  if cinemaWnd.selectBaseFrame == nil then
    return
  end
  cinemaWnd.selectBaseFrame:HideFrame()
end
local function CloseQuestDirectingWnd(questDirecting)
  local function OnFadeInEnd()
    X2Quest:LeaveQuestDirectingMode()
    systemLayerParent:SetAlphaAnimation(0, 1, directingFadeTime / 1000 or 1, 0)
    systemLayerParent:SetStartAnimation(true, false)
  end
  if questDirecting == nil then
    return
  end
  if directingFadeTime > 0 then
    fadeWnd:SetFadeEndFunc(OnFadeInEnd, function()
    end)
    fadeWnd:SetAlpha(1)
    fadeWnd:Show(true, directingFadeTime)
  else
    OnFadeInEnd()
  end
  questDirecting.confirmButton:Enable(false)
  questDirecting:Show(false, directingFadeTime)
  questDirecting.currentBubbleTypes = {}
  questDirecting.currentBubbleTypesForBackward = {}
  questDirecting.interactionValue = nil
  questDirecting.selectQuestType = nil
  HideSelectQuestButtonAll(questDirecting)
end
local function EndDirectingMode(questDirecting)
  questDirecting.questType = 0
  questDirecting.doodadId = ""
  questDirecting.who = 0
  questDirecting.directingType = DIRECTING_TYPE.NONE
  questDirecting.showRewardStep = false
  questDirecting.prevButtonState = nil
  CloseQuestDirectingWnd(questDirecting)
end
local InteractionEnd = function(questDirecting)
  local directingMode = X2Quest:IsQuestDirectingMode()
  if directingMode == false and questDirecting:IsVisible() == false then
    return
  end
  CancelQuestDirectingMode()
  X2Interaction:CancelNPCInteraction()
end
local function ReturnQuestSelectStage(questDirecting)
  if questDirecting == nil then
    return
  end
  questDirecting.returnQuestSelect = false
  questDirecting.currentBubbleTypes = {}
  questDirecting.currentBubbleTypesForBackward = {}
  questDirecting.messageWidget:Clear()
  questDirecting.scrollBar:Show(false)
  questDirecting.title:Show(false)
  questDirecting.upperPanel:Show(false)
  questDirecting.messageFrame:Show(false)
  questDirecting.messageAuthor:Show(false)
  questDirecting.messageWidget:Show(false)
  questDirecting.rewardFrame:Show(false)
  questDirecting.selectBaseFrame:Show(true)
  questDirecting.title:SetText("")
  X2Quest:DeclineDirectingQuest()
  if questDirecting.who == 2 and questDirecting.doodadId ~= nil then
    X2Quest:TrySelectQuestContextToDoodad(questDirecting.who, questDirecting.doodadId)
  else
    X2Quest:TrySelectQuestContextToNpc(questDirecting.who, questDirecting.npcId)
  end
  SetControlVisibleAndEnable(questDirecting.nextButton, false, false)
  SetControlVisibleAndEnable(questDirecting.prevButton, false, false)
  SetControlVisibleAndEnable(questDirecting.confirmButton, false, false)
  SetControlVisibleAndEnable(questDirecting.forceSkipButton, false, false)
  if questDirecting.selectBaseFrame ~= nil then
    questDirecting.selectBaseFrame:Show(true)
  end
end
local function ToggleRewardFrameVisible(questDirecting, isShow)
  questDirecting.messageAuthor:Show(not isShow)
  questDirecting.messageWidget:Show(not isShow)
  questDirecting.rewardFrame:Show(isShow)
  questDirecting.rewardFrame:ResetSelectedItem()
  questDirecting.nextButton:Show(not isShow)
  questDirecting.nextButton:Enable(not isShow)
  questDirecting.forceSkipButton:Show(not isShow)
  questDirecting.forceSkipButton:Enable(not isShow)
  if isShow == true then
    questDirecting.prevButtonState = questDirecting.prevButton:IsEnabled()
    questDirecting.prevButton:Enable(true)
  else
    if questDirecting.prevButton:IsEnabled() == true then
      questDirecting.showRewardStep = false
    end
    if questDirecting.prevButtonState ~= nil then
      questDirecting.prevButton:Enable(questDirecting.prevButtonState)
      questDirecting.prevButtonState = nil
    end
  end
  questDirecting.confirmButton:Show(isShow)
  if questDirecting.rewardFrame.rewardType == REWARD_TYPE.SELECTIVE then
    questDirecting.confirmButton:Enable(questDirecting.rewardFrame.rewardSelectItemFrame:GetSelectedItem() ~= 0)
  else
    questDirecting.confirmButton:Enable(isShow)
  end
end
local function GetQuestStatusMessage(qtype, rewardType)
  local letItDone = X2Quest:IsLetItDoneQuestByType(qtype)
  local overDone = X2Quest:IsOverDoneQuestByType(qtype)
  local complete = IsCompleteQuest(qtype)
  if not letItDone and not overDone and not complete then
    return "unknown"
  end
  local message = "unknown"
  if letItDone then
    message = locale.questContext.letItDone
  elseif overDone then
    message = locale.questContext.overDone
  elseif rewardType == REWARD_TYPE.DEFAULT then
    message = locale.questContext.rewardTake
  elseif rewardType == REWARD_TYPE.SELECTIVE then
    message = locale.questContext.rewardSelect
  end
  return message
end
local function StartNextQuest(w, qtype)
  ToggleRewardFrameVisible(w, false)
  w.showRewardStep = false
  w.prevButtonState = nil
  local msg = X2Quest:GetActiveQuestContextConditionMessage()
  w.messageWidget:AddMessage(string.format("%s%s", F_COLOR.GetColor("mustard_yellow", true), msg))
  w.questType = qtype
  w.directingType = DIRECTING_TYPE.START
  w:SetCloseOnEscape(true)
  w.nextButton:Show(false)
  w.prevButton:Show(false)
  w.nextButton:Enable(false)
  w.prevButton:Enable(false)
  w.confirmButton:Show(false)
  w.confirmButton:Enable(false)
  w.forceSkipButton:Show(false)
  w.forceSkipButton:Enable(false)
  GetActionsKeyBinding(w.nextButton, "next")
  GetActionsKeyBinding(w.prevButton, "prev")
  GetActionsKeyBinding(w.confirmButton, "confirm")
  GetActionsKeyBinding(w.forceSkipButton, "force_ok")
  local title = X2Quest:GetQuestContextMainTitle(qtype)
  w.title:SetText(title)
  if X2Quest:IsMainQuest(qtype) then
    w.title.style:SetColorByKey("quest_main")
  else
    w.title.style:SetColorByKey("quest_normal")
  end
  if w.rewardFrame ~= nil then
    FillRewards(w.rewardFrame, w.directingType, qtype)
  end
  X2Quest:TryStartQuestContext(w.who, qtype, 0, w.doodadId, w.npcId)
  w.confirmButton:Enable(true)
end
local function StartSelectDirectingMode(w, who, doodadId, npcId)
  systemLayerParent:SetAlpha(0)
  w.messageWidget:Clear()
  w.scrollBar:Show(false)
  w.title:Show(false)
  w.upperPanel:Show(false)
  w.messageFrame:Show(false)
  w.messageAuthor:Show(false)
  w.messageWidget:Show(false)
  w.rewardFrame:Show(false)
  w.selectBaseFrame:Show(true)
  local function OnFadeInEnd()
    w:Show(true, directingFadeTime)
    w.title:SetText("")
    if who == 2 and doodadId ~= nil then
      X2Quest:TrySelectQuestContextToDoodad(who, doodadId)
    else
      X2Quest:TrySelectQuestContextToNpc(who, npcId)
    end
  end
  local function OnFadeOutEnd()
    w:SetCloseOnEscape(true)
  end
  X2Quest:EnterQuestDirectingMode()
  w.nextButton:Show(false)
  w.prevButton:Show(false)
  w.confirmButton:Show(false)
  w.forceSkipButton:Show(false)
  if directingFadeTime == 0 then
    fadeWnd.panel:SetTextureColor("quest_content_directing_fade_in")
  else
    fadeWnd.panel:SetTextureColor("quest_content_directing_fade_out")
  end
  fadeWnd:SetFadeEndFunc(OnFadeInEnd, OnFadeOutEnd)
  fadeWnd:Show(true, directingFadeTime)
end
local GetQuestTotalCount = function(questList)
  if questList == nil then
    return 0
  end
  local totalCnt = 0
  if questList.completes ~= nil then
    totalCnt = totalCnt + #questList.completes
  end
  if questList.letItDones ~= nil then
    totalCnt = totalCnt + #questList.letItDones
  end
  if questList.gives ~= nil then
    totalCnt = totalCnt + #questList.gives
  end
  return totalCnt
end
local UpdateGradeMark = function(button, qtype)
  local questGrade = X2Quest:GetQuestContextGrade(qtype)
  if button.gradeIcon == nil then
    local gradeIcon = W_ICON.CreateQuestGradeMarker(button)
    button.gradeIcon = gradeIcon
  end
  button.gradeIcon:SetQuestGrade(questGrade)
end
local function UpdateStateMark(button, qtype, order, state)
  if button.stateMark == nil then
    local stateMark = button:CreateDrawable(BUTTON_TEXTURE_PATH.CINEMA, "quest_mark00", "artwork")
    button.stateMark = stateMark
  end
  button.stateMark:SetTextureColor("default")
  button.stateMark:Show(false)
  if order == nil or order < QUEST_MARK_ORDER_MAIN or order > QUEST_MARK_ORDER_NORMAL then
    return
  end
  QUEST_BTN_MARK[order].makeMark(button, state)
  button.stateMark:Show(true)
end
local function SetQuestButtonInfo(button, questInfo, state)
  button.qtype = questInfo.qtype
  if state == "letItDone" then
    button.interactionType = "complete"
  else
    button.interactionType = state
  end
  local title = X2Quest:GetQuestContextMainTitle(questInfo.qtype)
  button.textWidth = button.style:GetTextWidth(title)
  button:SetText(title)
  UpdateStateMark(button, questInfo.qtype, questInfo.order, state)
  UpdateGradeMark(button, questInfo.qtype)
  button:SetLayout()
end
local function CreateQuestButton(wnd, id, qtype, anchorX, anchorY)
  local button = wnd:CreateChildWidget("button", id, 0, true)
  ApplyButtonSkin(button, BUTTON_CONTENTS.CINEMA_QUEST)
  button.style:SetFontSize(UI_SCALE.GetFontSizeFunc(FONT_SIZE.XLARGE))
  button:SetExtent(UI_SCALE.GetWidthFunc(questLocale.questSelectButtonWidth), UI_SCALE.GetHeightFunc(30))
  button:SetSounds("quest_directing_mode")
  button:AddAnchor("TOPLEFT", wnd, "TOPLEFT", anchorX, anchorY)
  button:SetText("")
  button.qtype = qtype
  button.interactionType = nil
  button.stateMark = nil
  button.gradeIcon = nil
  button.textWidth = 0
  function button:SetLayout()
    self.style:SetFontSize(UI_SCALE.GetFontSizeFunc(FONT_SIZE.XLARGE))
    if self.stateMark ~= nil then
      self.stateMark:RemoveAllAnchors()
      self.stateMark:AddAnchor("RIGHT", self, "LEFT", UI_SCALE.GetWidthFunc(3), 0)
    end
    if self.gradeIcon ~= nil then
      self.gradeIcon:RemoveAllAnchors()
      self.gradeIcon:AddAnchor("LEFT", self, "LEFT", self.textWidth + UI_SCALE.GetWidthFunc(7), 0)
    end
  end
  function button:OnClick()
    if self.interactionType == nil or fadeWnd.fadingNow == true then
      return
    end
    SetSelectedQuestInfo(self.qtype, self.interactionType)
    SelectQuestExcute()
  end
  button:SetHandler("OnClick", button.OnClick)
  button:Show(false)
  return button
end
local function CreateQuestListButtons(selectFrame, questList)
  if questList ~= nil and selectFrame ~= nil and (selectFrame.questListButtons == nil or #selectFrame.questListButtons == 0) then
    local totalCnt = GetQuestTotalCount(questList)
    local pageCnt = 0
    for i = 1, totalCnt do
      selectFrame.questListButtons[i] = CreateQuestButton(selectFrame.selectButtonFrame, string.format("questButton[%d]", i), 0, UI_SCALE.GetWidthFunc(30), pageCnt * UI_SCALE.GetHeightFunc(34))
      pageCnt = pageCnt + 1
      if pageCnt >= DIRECTION_VALUE.QUEST_PAGE_VIEW_MAX then
        pageCnt = 0
      end
    end
  end
end
local function GetQuestButtonsUpdatePos(selectFrame, questList)
  if questList == nil then
    return -1
  end
  selectFrame.questTotalCnt = GetQuestTotalCount(questList)
  selectFrame.maxPage = 0
  if 0 < selectFrame.questTotalCnt % DIRECTION_VALUE.QUEST_PAGE_VIEW_MAX then
    selectFrame.maxPage = 1
  end
  selectFrame.maxPage = selectFrame.maxPage + math.floor(selectFrame.questTotalCnt / DIRECTION_VALUE.QUEST_PAGE_VIEW_MAX)
  if selectFrame ~= nil and (selectFrame.questListButtons == nil or #selectFrame.questListButtons == 0) then
    CreateQuestListButtons(selectFrame, questList)
    return #selectFrame.questListButtons
  end
  local buttonCnt = #selectFrame.questListButtons
  local questCnt = GetQuestTotalCount(questList)
  if buttonCnt < questCnt then
    local makeCnt = questCnt - buttonCnt
    for i = 1, makeCnt do
      buttonCnt = buttonCnt + 1
      selectFrame.questListButtons[buttonCnt] = CreateQuestButton(selectFrame, string.format("questButton[%d]", buttonCnt), 0, UI_SCALE.GetWidthFunc(30), 0)
    end
  end
  selectFrame:SetButtonLayout()
  return questCnt
end
local function UpdateQuestButtonsInfo(selectFrame, questInfos, startPos, maxPos, type)
  if questInfos == nil then
    return 0
  end
  if startPos < 1 or maxPos < 1 then
    return 0
  end
  local pos = startPos
  for i = 1, #questInfos do
    if selectFrame.questListButtons[pos] ~= nil then
      selectFrame.questListButtons[pos]:Show(true)
      SetQuestButtonInfo(selectFrame.questListButtons[pos], questInfos[i], type)
      pos = pos + 1
      if maxPos < pos then
        return 0
      end
    end
  end
  return pos
end
local function UpdateMultiSelectQuestList(selectFrame, questList)
  if questList ~= nil and selectFrame ~= nil then
    local startPos = 1
    local maxPos = GetQuestButtonsUpdatePos(selectFrame, questList)
    if maxPos > 0 then
      local buttonTotalCnt = #selectFrame.questListButtons + 1
      if questList.completes ~= nil then
        startPos = UpdateQuestButtonsInfo(selectFrame, questList.completes, startPos, maxPos, "complete")
      end
      if questList.letItDones ~= nil then
        startPos = UpdateQuestButtonsInfo(selectFrame, questList.letItDones, startPos, maxPos, "letItDone")
      end
      if questList.gives ~= nil then
        startPos = UpdateQuestButtonsInfo(selectFrame, questList.gives, startPos, maxPos, "start")
      end
    end
    selectFrame:ResetPageBtnState()
  end
end
local function MultiSelectQuest(w, who, qtype, useDirectingMode, doodadId, npcId, interactionValue)
  if useDirectingMode == false then
    return
  end
  if fadeWnd.fadingNow == true then
    return
  end
  doodadId = doodadId or ""
  w.questType = qtype
  w.doodadId = doodadId
  w.npcId = npcId
  w.who = who
  w.directingType = DIRECTING_TYPE.PROGRESS_TALK
  w.interactionValue = interactionValue
  w:SetCloseOnEscape(false)
  w.nextButton:Enable(false)
  w.prevButton:Enable(false)
  w.confirmButton:Enable(false)
  w.forceSkipButton:Enable(false)
  HideSelectQuestButtonAll(w)
  GetActionsKeyBinding(w.confirmButton, "talk")
  directingFadeTime = DIRECTION_VALUE.FADE_TIME
  StartSelectDirectingMode(w, who, doodadId, npcId)
end
local function CreateQuestSelectFrame(id, parent)
  local frame = CreateEmptyWindow(id, parent)
  local selectTitleLabel = frame:CreateChildWidget("label", "selectTitleLabel", 0, true)
  selectTitleLabel:Show(true)
  selectTitleLabel.style:SetEllipsis(true)
  selectTitleLabel.style:SetAlign(ALIGN_LEFT)
  selectTitleLabel.style:SetColorByKey("quest_task")
  selectTitleLabel:SetText(X2Locale:LocalizeUiText(QUEST_TEXT, "QuestSelectNotice"))
  local pageLabel = frame:CreateChildWidget("label", "pageLabel", 0, true)
  pageLabel:Show(true)
  pageLabel.style:SetEllipsis(true)
  pageLabel.style:SetAlign(ALIGN_RIGHT)
  pageLabel:SetText("")
  local selectButtonFrame = frame:CreateChildWidget("emptywidget", "selectButtonFrame", 0, true)
  selectButtonFrame:Show(true)
  frame.prevPageBtn = CreateQuestCinemaTypeButton(frame, "prevPageBtn", "prevPage", BUTTON_CONTENTS.CINEMA_PREV, ALIGN_BOTTOM)
  frame.nextPageBtn = CreateQuestCinemaTypeButton(frame, "nextPageBtn", "nextPage", BUTTON_CONTENTS.CINEMA_NEXT, ALIGN_BOTTOM)
  frame.questListButtons = {}
  frame.questTotalCnt = 0
  frame.curPage = 0
  frame.maxPage = 0
  local function UpdateButtonList()
    local startPos = frame.curPage * DIRECTION_VALUE.QUEST_PAGE_VIEW_MAX + 1
    local endPos = (frame.curPage + 1) * DIRECTION_VALUE.QUEST_PAGE_VIEW_MAX
    if frame.questTotalCnt >= #frame.questListButtons then
      frame.questTotalCnt = #frame.questListButtons
    end
    for i = 1, #frame.questListButtons do
      if frame.questListButtons[i] ~= nil then
        SetControlVisibleAndEnable(frame.questListButtons[i], false, false)
        if i <= frame.questTotalCnt and i >= startPos and i <= endPos then
          SetControlVisibleAndEnable(frame.questListButtons[i], true, true)
        end
      end
    end
    if frame.curPage <= 0 then
      frame.prevPageBtn:Enable(false)
      frame.nextPageBtn:Enable(true)
    elseif endPos >= frame.questTotalCnt then
      frame.prevPageBtn:Enable(true)
      frame.nextPageBtn:Enable(false)
    else
      frame.prevPageBtn:Enable(true)
      frame.nextPageBtn:Enable(true)
    end
    frame.pageLabel:SetText(F_TEXT.SetSlashFormat(frame.curPage + 1, frame.maxPage))
  end
  local function NextPage()
    if #frame.questListButtons <= frame.curPage * DIRECTION_VALUE.QUEST_PAGE_VIEW_MAX then
      frame.nextPageBtn:Enable(false)
      return
    end
    frame.curPage = frame.curPage + 1
    UpdateButtonList()
  end
  local function PrevPage()
    if frame.curPage == nil or frame.curPage <= 0 then
      frame.prevPageBtn:Enable(false)
      return
    end
    frame.curPage = frame.curPage - 1
    UpdateButtonList()
  end
  function frame.prevPageBtn:OnClick(arg)
    if arg == "LeftButton" and self:IsEnabled() == true then
      PrevPage()
    end
  end
  frame.prevPageBtn:SetHandler("OnClick", frame.prevPageBtn.OnClick)
  function frame.nextPageBtn:OnClick(arg)
    if arg == "LeftButton" and self:IsEnabled() == true then
      NextPage()
    end
  end
  frame.nextPageBtn:SetHandler("OnClick", frame.nextPageBtn.OnClick)
  function frame:SetButtonLayout()
    if self.questListButtons ~= nil and #self.questListButtons > 0 then
      local pageCnt = 0
      for i = 1, #self.questListButtons do
        if self.questListButtons[i] ~= nil then
          self.questListButtons[i]:RemoveAllAnchors()
          self.questListButtons[i]:AddAnchor("TOPLEFT", self.selectButtonFrame, "TOPLEFT", UI_SCALE.GetWidthFunc(30), pageCnt * UI_SCALE.GetHeightFunc(34))
          pageCnt = pageCnt + 1
          if pageCnt >= DIRECTION_VALUE.QUEST_PAGE_VIEW_MAX then
            pageCnt = 0
          end
        end
      end
    end
  end
  function frame:SetLayOut()
    SetLabelWidgetLayOut(self.selectTitleLabel, UI_SCALE.GetWidthFunc(990), UI_SCALE.GetFontSizeFunc(FONT_SIZE.XXLARGE), self, "TOPLEFT", nil, 0, UI_SCALE.GetHeightFunc(21), true)
    SetLabelWidgetLayOut(self.pageLabel, UI_SCALE.GetWidthFunc(42), UI_SCALE.GetFontSizeFunc(FONT_SIZE.XXLARGE), self, "TOPRIGHT", nil, -UI_SCALE.GetWidthFunc(12), UI_SCALE.GetHeightFunc(21), true)
    self.selectButtonFrame:SetExtent(UI_SCALE.GetWidthFunc(990), UI_SCALE.GetHeightFunc(129))
    self.selectButtonFrame:AddAnchor("TOPLEFT", self.selectTitleLabel, "BOTTOMLEFT", 0, UI_SCALE.GetHeightFunc(6))
    self.prevPageBtn:AddAnchor("TOPRIGHT", self, "TOPLEFT", -UI_SCALE.GetWidthFunc(84), UI_SCALE.GetHeightFunc(68))
    self.nextPageBtn:AddAnchor("TOPLEFT", self, "TOPRIGHT", UI_SCALE.GetWidthFunc(84), UI_SCALE.GetHeightFunc(68))
    self:SetButtonLayout()
  end
  function frame:ResetPageBtnState()
    self.curPage = 0
    UpdateButtonList(self)
    SetControlVisibleAndEnable(self.prevPageBtn, false, false)
    SetControlVisibleAndEnable(self.nextPageBtn, false, false)
    if self.questListButtons ~= nil and self.questTotalCnt > DIRECTION_VALUE.QUEST_PAGE_VIEW_MAX then
      self.prevPageBtn:Show(true)
      SetControlVisibleAndEnable(self.nextPageBtn, true, true)
    end
  end
  function frame:HideFrame()
    self.curPage = 0
    SetControlVisibleAndEnable(self.prevPageBtn, false, false)
    SetControlVisibleAndEnable(self.nextPageBtn, false, false)
    self:Show(false)
  end
  return frame
end
local function CreateRewardFrame(id, parent)
  local frame = CreateEmptyWindow(id, parent)
  local baseRewardLabel = CreateRewardLabelWidget("baseRewardLabel", frame, "label", false)
  frame.rewardLabels = {}
  for i = 1, DIRECTION_VALUE.BASE_REWARD_MAX do
    frame.rewardLabels[i] = CreateQuestRewardLabelWidget(string.format("rewardTextBox_%d", i), frame, false, "soft_yellow")
  end
  frame.selectRewardLabel = CreateRewardLabelWidget("selectRewardLabel", frame, "label", false)
  frame.selectNoticeLabel = CreateRewardLabelWidget("selectNoticeLabel", frame, "label", false)
  frame.rewardItemFrame = CreateRewardItemSlotFrame("rewardItemFrame", frame, false)
  frame.rewardSelectItemFrame = CreateSelectiveRewardItemSlotFrame("rewardSelectItemFrame", frame)
  frame.rewardType = REWARD_TYPE.DEFAULT
  frame.isExistReward = false
  local function ResetWidgetInfo()
    for i = 1, DIRECTION_VALUE.BASE_REWARD_MAX do
      frame.rewardLabels[i]:ClearValue()
      frame.rewardLabels[i]:SetExtent(UI_SCALE.GetWidthFunc(253), UI_SCALE.GetFontSizeFunc(FONT_SIZE.LARGE))
    end
    frame.selectRewardLabel:Show(false)
    frame.selectNoticeLabel:Show(false)
    frame.rewardItemFrame:Show(false)
    frame.rewardSelectItemFrame:Show(false)
  end
  function frame:SetLayOut()
    SetLabelWidgetLayOut(self.baseRewardLabel, UI_SCALE.GetWidthFunc(407), UI_SCALE.GetFontSizeFunc(FONT_SIZE.XXLARGE), self, "TOPLEFT", nil, 0, 0, true)
    self.baseRewardLabel:SetText(GetUIText(QUEST_TEXT, "compensation"))
    SetLabelWidgetLayOut(self.rewardLabels[1], UI_SCALE.GetWidthFunc(253), UI_SCALE.GetFontSizeFunc(FONT_SIZE.LARGE), self.baseRewardLabel, "TOPLEFT", "BOTTOMLEFT", 0, UI_SCALE.GetHeightFunc(18), true)
    SetLabelWidgetLayOut(self.rewardLabels[2], UI_SCALE.GetWidthFunc(253), UI_SCALE.GetFontSizeFunc(FONT_SIZE.LARGE), self.baseRewardLabel, "TOPLEFT", "BOTTOMLEFT", UI_SCALE.GetWidthFunc(263), UI_SCALE.GetHeightFunc(18), true)
    SetLabelWidgetLayOut(self.rewardLabels[3], UI_SCALE.GetWidthFunc(253), UI_SCALE.GetFontSizeFunc(FONT_SIZE.LARGE), self.rewardLabels[1], "TOPLEFT", "BOTTOMLEFT", 0, UI_SCALE.GetHeightFunc(18), true)
    SetLabelWidgetLayOut(self.rewardLabels[4], UI_SCALE.GetWidthFunc(253), UI_SCALE.GetFontSizeFunc(FONT_SIZE.LARGE), self.rewardLabels[2], "TOPLEFT", "BOTTOMLEFT", 0, UI_SCALE.GetHeightFunc(18), true)
    self.rewardItemFrame:AddAnchor("TOPLEFT", self.rewardLabels[3], "BOTTOMLEFT", 0, UI_SCALE.GetHeightFunc(25))
    SetLabelWidgetLayOut(self.selectRewardLabel, UI_SCALE.GetWidthFunc(407), UI_SCALE.GetFontSizeFunc(FONT_SIZE.XXLARGE), self, "TOPRIGHT", nil, 0, 0, true)
    SetLabelWidgetLayOut(self.selectNoticeLabel, UI_SCALE.GetWidthFunc(407), UI_SCALE.GetFontSizeFunc(FONT_SIZE.LARGE), self.selectRewardLabel, "TOPRIGHT", "BOTTOMRIGHT", 0, UI_SCALE.GetHeightFunc(18), true)
    self.selectRewardLabel:SetText(GetUIText(QUEST_TEXT, "selective_compensation"))
    self.selectNoticeLabel:SetText(GetUIText(COMMON_TEXT, "select_quest_item"))
    self.rewardSelectItemFrame:AddAnchor("TOPLEFT", self.selectNoticeLabel, "BOTTOMLEFT", 0, UI_SCALE.GetHeightFunc(25))
  end
  function frame:UpdateRewardInfo(qtype, directingType)
    ResetWidgetInfo()
    local baseRewardFrameAnchor = self.baseRewardLabel
    self.isExistReward = false
    defaultRewardInfo = GetValidDefaultRewardInfo(qtype)
    if defaultRewardInfo ~= nil then
      local rewardCnt = DIRECTION_VALUE.BASE_REWARD_MAX
      if DIRECTION_VALUE.BASE_REWARD_MAX > #defaultRewardInfo then
        rewardCnt = #defaultRewardInfo
      end
      if rewardCnt > 0 then
        baseRewardFrameAnchor = self.rewardLabels[1]
        self.isExistReward = true
      end
      if rewardCnt > 2 then
        baseRewardFrameAnchor = self.rewardLabels[3]
      end
      for i = 1, rewardCnt do
        if self.rewardLabels[i] ~= nil then
          self.rewardLabels[i]:Show(true)
          self.rewardLabels[i]:UpdateValue(defaultRewardInfo[i], true)
        end
      end
    end
    if 0 < X2Quest:GetQuestContextRewardItemAllCount(qtype) then
      if baseRewardFrameAnchor ~= nil then
        self.rewardItemFrame:RemoveAllAnchors()
        self.rewardItemFrame:AddAnchor("TOPLEFT", baseRewardFrameAnchor, "BOTTOMLEFT", 0, UI_SCALE.GetHeightFunc(25))
        self.rewardItemFrame:Show(true)
        self.rewardItemFrame:FillItem(qtype)
      end
      self.isExistReward = true
    end
    if 0 < X2Quest:GetQuestContextRewardSelectiveItemAllCount(qtype) then
      self.isExistReward = true
      self.selectRewardLabel:Show(true)
      self.selectNoticeLabel:Show(true)
      if directingType == DIRECTING_TYPE.COMPLETE then
        self.selectNoticeLabel:SetText(GetUIText(COMMON_TEXT, "select_quest_item"))
      else
        self.selectNoticeLabel:SetText(GetUIText(QUEST_TEXT, "selective_item_notice"))
      end
      self.rewardSelectItemFrame:RemoveAllAnchors()
      self.rewardSelectItemFrame:AddAnchor("TOPLEFT", self.selectNoticeLabel, "BOTTOMLEFT", 0, UI_SCALE.GetHeightFunc(25))
      self.rewardSelectItemFrame:Show(true)
      self.rewardSelectItemFrame:FillSelectiveItem(qtype)
    end
  end
  function frame:ResetSelectedItem()
    if self.rewardSelectItemFrame ~= nil then
      self.rewardSelectItemFrame:ResetSelectState()
    end
  end
  function frame:SetRelationButton(button)
    self.rewardSelectItemFrame:SetRelationButton(button)
  end
  ResetWidgetInfo()
  frame:Show(true)
  return frame
end
local function CreateQuestCinemaWnd()
  local w = CreateEmptyWindow("questDirecting", "UIParent")
  w:Show(false)
  w:SetExtent(windowWidth, windowHeight)
  local title = w:CreateChildWidget("label", "title", 0, true)
  title:Show(true)
  title:SetAutoResize(true)
  title.style:SetSnap(true)
  title.style:SetShadow(true)
  w.title = title
  local closeButton = w:CreateChildWidget("button", "closeButton", 0, true)
  closeButton:AddAnchor("TOPRIGHT", w, -5, 5)
  closeButton:SetStyle("quest_cutscene_close")
  w.closeButton = closeButton
  local underPanel = w:CreateColorDrawableByKey("quest_content_directing_under_panel", "background")
  underPanel:AddAnchor("BOTTOMLEFT", w, 0, 0)
  underPanel:AddAnchor("BOTTOMRIGHT", w, 0, 0)
  w.underPanel = underPanel
  local upperPanel = w:CreateDrawable(BUTTON_TEXTURE_PATH.CINEMA, "title_bg", "background")
  upperPanel:AddAnchor("BOTTOM", underPanel, "TOP", 0, -4)
  w.upperPanel = upperPanel
  w.upperPanel.baseWidth = 0
  local gradeMarker = W_ICON.CreateQuestGradeMarker(w)
  local periodMarker = CreatePeriodQuestMarker(w)
  local repeatableMarker = CreateRepeatableQuestMarker(w)
  gradeMarker:Show(false)
  periodMarker:Show(false)
  repeatableMarker:Show(false)
  local messageFrame = w:CreateChildWidget("emptywidget", "messageFrame", 0, true)
  messageFrame:AddAnchor("TOP", underPanel, 0, 0)
  local messageAuthor = w:CreateChildWidget("label", "messageAuthor", 0, true)
  messageAuthor:Show(true)
  messageAuthor.style:SetEllipsis(true)
  messageAuthor.style:SetAlign(ALIGN_LEFT)
  messageAuthor.style:SetColorByKey("zone_peace_blue")
  local messageWidget = w:CreateChildWidget("message", "messageWidget", 0, true)
  messageWidget:Show(true)
  messageWidget:SetLineSpace(questLocale.directing.message.lineSpace)
  messageWidget.style:SetSnap(true)
  messageWidget.style:SetAlign(ALIGN_TOP_LEFT)
  messageWidget:SetInset(0, 3, 0, 0)
  messageWidget:ChangeTextStyle()
  local scrollBar = CreateScrollBar("scrollBar", messageWidget)
  w.scrollBar = scrollBar
  CreateQuestCinemaTypeButton(w, "nextButton", "next", BUTTON_CONTENTS.CINEMA_NEXT, ALIGN_BOTTOM)
  CreateQuestCinemaTypeButton(w, "prevButton", "prev", BUTTON_CONTENTS.CINEMA_PREV, ALIGN_BOTTOM)
  CreateQuestCinemaTypeButton(w, "confirmButton", "confirm", BUTTON_CONTENTS.CINEMA_ACCEPT, ALIGN_BOTTOM)
  CreateQuestCinemaTypeButton(w, "forceSkipButton", "force_skip", BUTTON_CONTENTS.CINEMA_ACCEPT, ALIGN_BOTTOM)
  w.rewardFrame = CreateRewardFrame("rewardFrame", w)
  w.rewardFrame:SetRelationButton(w.confirmButton)
  w.selectBaseFrame = CreateQuestSelectFrame("selectBaseFrame", w)
  w.prevBtnState = false
  w.nextBtnState = false
  w.comfirmBtnState = false
  w.questType = 0
  w.doodadId = ""
  w.who = 0
  w.showRewardStep = false
  w.prevButtonState = nil
  w.directingType = DIRECTING_TYPE.NONE
  w.currentBubbleTypes = {}
  w.currentBubbleTypesForBackward = {}
  w.interactionValue = nil
  w.selectQuestType = nil
  w.returnQuestSelect = false
  local function ReturnChatMsgFrame()
    ToggleRewardFrameVisible(w, false)
    local cnt = X2:FastBackwardQuestChatByForceSkip() - 1
    if cnt > 0 then
      for i = 1, cnt do
        w.currentBubbleTypesForBackward[i] = DIRECTION_VALUE.BUBBLE_INVAILD_TYPE_FOR_BACKWARD
      end
    end
  end
  local function OnUpdate()
    if w.prevButton == nil or w.nextButton == nil or w.confirmButton == nil then
      return
    end
    local needUpdate = false
    if w.prevBtnState ~= w.prevButton:IsEnabled() then
      w.prevBtnState = w.prevButton:IsEnabled()
      needUpdate = true
    end
    if w.nextBtnState ~= w.nextButton:IsEnabled() then
      w.nextBtnState = w.nextButton:IsEnabled()
      needUpdate = true
    end
    if w.comfirmBtnState ~= w.confirmButton:IsEnabled() then
      w.comfirmBtnState = w.confirmButton:IsEnabled()
      needUpdate = true
    end
    if needUpdate then
      X2:NotifyQuestDirectingModeUpdate(w.prevBtnState, w.nextBtnState or w.comfirmBtnState, w.comfirmBtnState)
    end
  end
  w:SetHandler("OnUpdate", OnUpdate)
  local function OnScale()
    w:AddAnchor("TOPLEFT", "UIParent", 0, 0)
    w:AddAnchor("BOTTOMRIGHT", "UIParent", 0, 0)
    w:SetLayOut()
  end
  w:SetHandler("OnScale", OnScale)
  local function CloseDirectingWnd()
    X2Quest:DeclineDirectingQuest()
    CloseQuestDirectingWnd(w)
  end
  w:SetHandler("OnCloseByEsc", CloseDirectingWnd)
  local function OnClick(_, arg)
    if arg == "LeftButton" then
      CloseDirectingWnd()
    end
  end
  w.closeButton:SetHandler("OnClick", OnClick)
  local function OnHideMarkers()
    if gradeMarker ~= nil then
      gradeMarker:Show(false)
    end
    if periodMarker ~= nil then
      periodMarker:Show(false)
    end
    if repeatableMarker ~= nil then
      repeatableMarker:Show(false)
    end
  end
  w.title:SetHandler("OnHide", OnHideMarkers)
  function w:OnClick(arg)
    local playSound = false
    if arg == "LeftButton" then
      if w.selectBaseFrame.prevPageBtn:IsVisible() == true and w.selectBaseFrame.prevPageBtn:IsEnabled() == true then
        w.selectBaseFrame.prevPageBtn:OnClick("LeftButton")
        playSound = true
      elseif w.prevButton:IsVisible() == true and w.prevButton:IsEnabled() == true then
        w.prevButton:OnClick("LeftButton")
        playSound = true
      end
    end
    if arg == "RightButton" then
      if w.nextButton:IsVisible() == true and w.nextButton:IsEnabled() == true then
        w.nextButton:OnClick("LeftButton")
        playSound = true
      elseif w.confirmButton:IsVisible() == true and w.confirmButton:IsEnabled() == true then
        w.confirmButton:OnClick("LeftButton")
        playSound = true
      elseif w.selectBaseFrame.nextPageBtn:IsVisible() == true and w.selectBaseFrame.nextPageBtn:IsEnabled() == true then
        w.selectBaseFrame.nextPageBtn:OnClick("LeftButton")
        playSound = true
      end
    end
    if playSound == true then
      F_SOUND.PlayUISound("event_quest_directing_mode", true)
    end
  end
  w:SetHandler("OnClick", w.OnClick)
  function w.nextButton:OnClick(arg)
    if arg == "LeftButton" and self:IsEnabled() == true then
      if w.showRewardStep == true then
        ToggleRewardFrameVisible(w, true)
        return
      end
      if X2:HasNextQuestChat(w.currentBubbleTypes[#w.currentBubbleTypes]) == false and UpdateRewardState(w.rewardFrame, w.directingType, w.questType) == true then
        w.showRewardStep = true
        ToggleRewardFrameVisible(w, true)
        return
      end
      if #w.currentBubbleTypes > 1 then
        w.currentBubbleTypesForBackward[#w.currentBubbleTypesForBackward + 1] = w.currentBubbleTypes[2]
      else
        w.currentBubbleTypesForBackward[#w.currentBubbleTypesForBackward + 1] = DIRECTION_VALUE.BUBBLE_INVAILD_TYPE_FOR_BACKWARD
      end
      X2:FastForwardQuestChat(w.currentBubbleTypes[#w.currentBubbleTypes])
    end
  end
  w.nextButton:SetHandler("OnClick", w.nextButton.OnClick)
  function w.prevButton:OnClick(arg)
    if arg == "LeftButton" and self:IsEnabled() == true then
      if w.prevButtonState ~= nil then
        ReturnChatMsgFrame()
        return
      end
      if w.returnQuestSelect == true then
        ReturnQuestSelectStage(w)
        return
      end
      local bubbleType = w.currentBubbleTypesForBackward[#w.currentBubbleTypesForBackward]
      w.currentBubbleTypesForBackward[#w.currentBubbleTypesForBackward] = nil
      if bubbleType == DIRECTION_VALUE.BUBBLE_INVAILD_TYPE_FOR_BACKWARD then
        bubbleType = w.currentBubbleTypes[1]
      end
      X2:FastBackwardQuestChat(bubbleType)
    end
  end
  w.prevButton:SetHandler("OnClick", w.prevButton.OnClick)
  function w.confirmButton:OnClick(arg)
    if arg == "LeftButton" then
      if w.directingType == DIRECTING_TYPE.START then
        X2Quest:AcceptDirectingQuest()
      elseif w.directingType == DIRECTING_TYPE.PROGRESS_TALK then
        X2Quest:ProgressTalkDirectingQuest()
      elseif w.directingType == DIRECTING_TYPE.COMPLETE then
        X2Quest:CompleteDirectingQuest(w.rewardFrame.rewardSelectItemFrame:GetSelectedItem())
      else
        LuaAssert("error INVALID QUEST DIRECTING TYPE")
      end
      w.confirmButton:Enable(false)
    end
  end
  w.confirmButton:SetHandler("OnClick", w.confirmButton.OnClick)
  function w.forceSkipButton:OnClick(arg)
    if arg == "LeftButton" and self:IsEnabled() == true then
      if w.directingType == DIRECTING_TYPE.COMPLETE then
        w.showRewardStep = UpdateRewardState(w.rewardFrame, w.directingType, w.questType)
        if w.showRewardStep == true then
          ToggleRewardFrameVisible(w, true)
          w.forceSkipButton:Enable(false)
          return
        end
      end
      w.confirmButton:OnClick("LeftButton")
      w.forceSkipButton:Enable(false)
    end
  end
  w.forceSkipButton:SetHandler("OnClick", w.forceSkipButton.OnClick)
  function w:SetLayOut()
    local dialogFontSize = math.floor(UI_SCALE.GetHeightFunc(212) / 9)
    self.upperPanel.baseWidth = UI_SCALE.GetWidthFunc(285)
    self.upperPanel:SetExtent(self.upperPanel.baseWidth, UI_SCALE.GetHeightFunc(42))
    self.underPanel:SetHeight(UI_SCALE.GetHeightFunc(212))
    self.messageFrame:SetExtent(UI_SCALE.GetWidthFunc(990), UI_SCALE.GetHeightFunc(178))
    self.messageAuthor:SetExtent(UI_SCALE.GetWidthFunc(990), dialogFontSize)
    self.messageAuthor:AddAnchor("TOP", self.messageFrame, 0, UI_SCALE.GetHeightFunc(23))
    self.messageAuthor.style:SetFontSize(dialogFontSize)
    self.messageWidget:SetExtent(UI_SCALE.GetWidthFunc(990), UI_SCALE.GetHeightFunc(142) - dialogFontSize)
    self.messageWidget:AddAnchor("TOP", self.messageAuthor, "BOTTOM", 0, UI_SCALE.GetHeightFunc(13))
    self.messageWidget.style:SetFontSize(dialogFontSize)
    self.scrollBar:AddAnchor("TOPLEFT", messageWidget, "TOPRIGHT", UI_SCALE.GetWidthFunc(16), -(dialogFontSize + UI_SCALE.GetHeightFunc(13)))
    self.scrollBar:AddAnchor("BOTTOMLEFT", messageWidget, "BOTTOMRIGHT", 0, 0)
    self.title:SetHeight(math.floor(UI_SCALE.GetHeightFunc(105) / 4))
    self.title:AddAnchor("CENTER", self.upperPanel, 0, 0)
    self.title.style:SetFont(FONT_PATH.SUB, math.floor(UI_SCALE.GetHeightFunc(105) / 4))
    self.prevButton:AddAnchor("TOPRIGHT", self.messageFrame, "TOPLEFT", -UI_SCALE.GetWidthFunc(68), UI_SCALE.GetHeightFunc(68))
    self.nextButton:AddAnchor("TOPLEFT", self.messageFrame, "TOPRIGHT", UI_SCALE.GetWidthFunc(68), UI_SCALE.GetHeightFunc(68))
    self.confirmButton:AddAnchor("TOPLEFT", self.messageFrame, "TOPRIGHT", UI_SCALE.GetWidthFunc(68), UI_SCALE.GetHeightFunc(68))
    self.forceSkipButton:AddAnchor("TOPLEFT", self.nextButton, "TOPRIGHT", 23, 0)
    self.rewardFrame:SetExtent(UI_SCALE.GetWidthFunc(990), UI_SCALE.GetHeightFunc(155))
    self.rewardFrame:AddAnchor("TOP", self.messageFrame, 0, UI_SCALE.GetHeightFunc(23))
    self.rewardFrame:SetLayOut()
    self.selectBaseFrame:SetExtent(UI_SCALE.GetWidthFunc(990), UI_SCALE.GetHeightFunc(178))
    self.selectBaseFrame:AddAnchor("TOP", self.messageFrame, 0, 0)
    self.selectBaseFrame:SetLayOut()
  end
  w:SetLayOut()
  return w
end
local questDirecting = CreateQuestCinemaWnd()
questDirecting:SetUILayer("questdirecting")
ADDON:RegisterContentWidget(UIC_QUEST_CINEMA_WND, questDirecting)
local scrollBar = questDirecting.scrollBar
function scrollBar:UpdateData()
  questDirecting.messageWidget:SetScrollPos(self.vs:GetValue())
end
local RegisterScrollBarHandler = function(scrollBar)
  local function OnSliderChanged(self, arg)
    scrollBar:UpdateData()
  end
  scrollBar.vs:SetHandler("OnSliderChanged", OnSliderChanged)
  scrollBar.vs:SetHandler("OnMouseUp", OnSliderChanged)
  scrollBar.vs:SetHandler("OnMouseMove", OnSliderChanged)
end
RegisterScrollBarHandler(scrollBar)
function CancelQuestDirectingMode()
  X2Quest:DeclineDirectingQuest()
  CloseQuestDirectingWnd(questDirecting)
end
function SetSelectedQuestInfo(qtype, interactionType)
  questDirecting.selectQuestType = qtype
  questDirecting.interactionValue = interactionType
end
local function StartDirectingMode(who, qtype, doodadId, npcId)
  systemLayerParent:SetAlpha(0)
  questDirecting.messageWidget:Clear()
  local function OnFadeInEnd()
    local w = questDirecting
    local title = X2Quest:GetQuestContextMainTitle(qtype)
    title = X2Util:ApplyUIMacroString(title)
    w.title:SetText(title)
    if X2Quest:IsMainQuest(qtype) then
      w.title.style:SetColorByKey("quest_main")
    else
      w.title.style:SetColorByKey("quest_normal")
    end
    local upperPanelTextWidth = UI_SCALE.GetWidthFunc(125)
    if upperPanelTextWidth < w.title:GetWidth() then
      w.upperPanel:SetWidth(w.upperPanel.baseWidth + (w.title:GetWidth() - upperPanelTextWidth))
    else
      w.upperPanel:SetWidth(w.upperPanel.baseWidth)
    end
    if w.rewardFrame ~= nil then
      FillRewards(w.rewardFrame, w.directingType, qtype)
    end
    FillQuestMarker(w, qtype, w.upperPanel)
    w:Show(true, directingFadeTime)
    w.title:Show(true)
    w.upperPanel:Show(true)
    if w.directingType == DIRECTING_TYPE.START then
      X2Quest:TryStartQuestContext(who, qtype, 0, doodadId, npcId)
    elseif w.directingType == DIRECTING_TYPE.PROGRESS_TALK then
      TryProgressTalkQuest(qtype, npcId, doodadId)
    elseif w.directingType == DIRECTING_TYPE.COMPLETE then
      X2Quest:TryCompleteQuestContext(who, qtype, doodadId, npcId, 0)
    else
      LuaAssert("error INVALID QUEST DIRECTING TYPE")
    end
    if w.directingType == DIRECTING_TYPE.COMPLETE then
      local completeMessage = locale.questContext.complete
      if w.rewardFrame ~= nil and w.rewardFrame.isExistReward == true then
        completeMessage = GetQuestStatusMessage(qtype, w.rewardFrame.rewardType)
        GetActionsKeyBinding(w.forceSkipButton, "force_skip")
      else
        GetActionsKeyBinding(w.forceSkipButton, "force_complete")
      end
      GetActionsKeyBinding(w.confirmButton, "etc", completeMessage)
    else
      GetActionsKeyBinding(w.forceSkipButton, "force_ok")
    end
  end
  local function OnFadeOutEnd()
    local w = questDirecting
    if w.directingType == DIRECTING_TYPE.START or w.directingType == DIRECTING_TYPE.PROGRESS_TALK then
      w:SetCloseOnEscape(true)
      w.forceSkipButton:Enable(true)
      if w.currentBubbleTypes[1] == nil then
        w.nextButton:Enable(true)
      else
        w.prevButton:Enable(not X2:IsFirstQuestChat(w.currentBubbleTypes[1]))
        if X2:HasNextQuestChat(w.currentBubbleTypes[#w.currentBubbleTypes]) then
          w.nextButton:Enable(true)
        else
          w.confirmButton:Enable(true)
        end
      end
    elseif w.directingType == DIRECTING_TYPE.COMPLETE then
      w:SetCloseOnEscape(true)
      local selectCount = X2Quest:GetQuestContextRewardSelectiveItemAllCount(qtype)
      local enable = selectCount == 0 and true or false
      if w.currentBubbleTypes[1] == nil then
        w.confirmButton:Enable(enable)
      else
        w.prevButton:Enable(not X2:IsFirstQuestChat(w.currentBubbleTypes[1]))
        if X2:HasNextQuestChat(w.currentBubbleTypes[#w.currentBubbleTypes]) then
          w.nextButton:Enable(true)
          SetControlVisibleAndEnable(w.forceSkipButton, true, true)
        else
          w.confirmButton:Enable(enable)
          if w.prevButton:IsEnabled() == false and w.showRewardStep == true then
            SetControlVisibleAndEnable(w.forceSkipButton, true, true)
          else
            SetControlVisibleAndEnable(w.forceSkipButton, false, false)
          end
        end
      end
    else
      LuaAssert("error INVALID QUEST DIRECTING TYPE")
    end
    if w.returnQuestSelect then
      w.prevButton:Enable(true)
    end
  end
  X2Quest:EnterQuestDirectingMode()
  questDirecting.nextButton:Show(false)
  questDirecting.prevButton:Show(false)
  questDirecting.confirmButton:Show(false)
  questDirecting.forceSkipButton:Show(false)
  if directingFadeTime == 0 then
    fadeWnd.panel:SetTextureColor("quest_content_directing_fade_in")
  else
    fadeWnd.panel:SetTextureColor("quest_content_directing_fade_out")
  end
  fadeWnd:SetFadeEndFunc(OnFadeInEnd, OnFadeOutEnd)
  fadeWnd:Show(true, directingFadeTime)
end
local function StartQuest(who, qtype, useDirectingMode, doodadId, npcId)
  if useDirectingMode == false then
    return
  end
  if fadeWnd.fadingNow == true then
    return false
  end
  doodadId = doodadId or ""
  local w = questDirecting
  w.questType = qtype
  w.doodadId = doodadId
  w.npcId = npcId
  w.who = who
  w.directingType = DIRECTING_TYPE.START
  ToggleRewardFrameVisible(w, false)
  w.showRewardStep = false
  w.prevButtonState = nil
  w:SetCloseOnEscape(false)
  w.nextButton:Enable(false)
  w.prevButton:Enable(false)
  w.forceSkipButton:Enable(false)
  GetActionsKeyBinding(w.nextButton, "next")
  GetActionsKeyBinding(w.prevButton, "prev")
  GetActionsKeyBinding(w.confirmButton, "confirm")
  GetActionsKeyBinding(w.forceSkipButton, "force_skip")
  directingFadeTime = GetDirectingFadeTime(qtype)
  StartDirectingMode(who, qtype, doodadId, npcId)
end
local function CompleteQuest(who, qtype, useDirectingMode, doodadId, npcId)
  if useDirectingMode == false then
    return
  end
  if fadeWnd.fadingNow == true then
    return false
  end
  doodadId = doodadId or ""
  local w = questDirecting
  w.questType = qtype
  w.doodadId = doodadId
  w.npcId = npcId
  w.who = who
  w.directingType = DIRECTING_TYPE.COMPLETE
  ToggleRewardFrameVisible(w, false)
  w.showRewardStep = false
  w.prevButtonState = nil
  w:SetCloseOnEscape(false)
  w.nextButton:Enable(false)
  w.prevButton:Enable(false)
  w.confirmButton:Enable(false)
  w.forceSkipButton:Enable(false)
  directingFadeTime = GetDirectingFadeTime(qtype)
  StartDirectingMode(who, qtype, doodadId, npcId)
end
local function ProgressTalkQuest(who, qtype, useDirectingMode, doodadId, npcId)
  if useDirectingMode == false then
    return
  end
  if fadeWnd.fadingNow == true then
    return false
  end
  doodadId = doodadId or ""
  local w = questDirecting
  w.questType = qtype
  w.doodadId = doodadId
  w.npcId = npcId
  w.who = who
  w.directingType = DIRECTING_TYPE.PROGRESS_TALK
  ToggleRewardFrameVisible(w, false)
  w.showRewardStep = false
  w.prevButtonState = nil
  w:SetCloseOnEscape(false)
  w.nextButton:Enable(false)
  w.prevButton:Enable(false)
  w.confirmButton:Enable(false)
  w.forceSkipButton:Enable(false)
  GetActionsKeyBinding(w.confirmButton, "talk")
  directingFadeTime = GetDirectingFadeTime(qtype)
  StartDirectingMode(who, qtype, doodadId, npcId)
end
function SelectQuestExcute()
  if questDirecting.interactionValue == nil or questDirecting.selectQuestType == nil then
    return
  end
  if useDirectingMode == false then
    InteractionEnd(questDirecting)
    return
  end
  local who = 0
  if questDirecting.npcId ~= "" then
    who = 1
  elseif questDirecting.doodadId ~= "" then
    who = 2
  else
    AddMessageToSysMsgWindow(locale.questContext.errors[2])
    InteractionEnd(questDirecting)
    return
  end
  questDirecting.title:Show(true)
  questDirecting.upperPanel:Show(true)
  questDirecting.messageFrame:Show(true)
  questDirecting.messageAuthor:Show(true)
  questDirecting.messageWidget:Show(true)
  questDirecting.selectBaseFrame:Show(false)
  if questDirecting.interactionValue == "talk" then
    ProgressTalkQuest(1, questDirecting.selectQuestType, useDirectingMode, questDirecting.doodadId, questDirecting.npcId)
  elseif questDirecting.interactionValue == "complete" then
    CompleteQuest(who, questDirecting.selectQuestType, useDirectingMode, questDirecting.doodadId, questDirecting.npcId)
  elseif questDirecting.interactionValue == "start" then
    StartQuest(who, questDirecting.selectQuestType, true, questDirecting.doodadId, questDirecting.npcId)
  else
    AddMessageToSysMsgWindow(locale.questContext.errors[2])
    InteractionEnd(questDirecting)
    return
  end
  HideSelectQuestButtonAll(questDirecting)
end
local events = {
  START_QUEST_CONTEXT_NPC = function(qtype, useDirectingMode, npcId)
    StartQuest(1, qtype, useDirectingMode, "", npcId)
  end,
  COMPLETE_QUEST_CONTEXT_NPC = function(qtype, useDirectingMode, npcId)
    CompleteQuest(1, qtype, useDirectingMode, "", npcId)
  end,
  PROGRESS_TALK_QUEST_CONTEXT = function(qtype, useDirectingMode, npcId, doodadId)
    ProgressTalkQuest(1, qtype, useDirectingMode, doodadId, npcId)
  end,
  MULTI_QUEST_CONTEXT_SELECT = function(targetNpc, qtype, useDirectingMode, targetId, interactionValue)
    if targetNpc == true then
      MultiSelectQuest(questDirecting, 1, qtype, useDirectingMode, "", targetId, interactionValue)
    else
      MultiSelectQuest(questDirecting, 2, qtype, useDirectingMode, targetId, "", interactionValue)
    end
  end,
  MULTI_QUEST_CONTEXT_SELECT_LIST = function(questList)
    UpdateMultiSelectQuestList(questDirecting.selectBaseFrame, questList)
  end,
  START_QUEST_CONTEXT_DOODAD = function(qtype, useDirectingMode, doodadId)
    StartQuest(2, qtype, useDirectingMode, doodadId, "")
  end,
  COMPLETE_QUEST_CONTEXT_DOODAD = function(qtype, useDirectingMode, doodadId)
    CompleteQuest(2, qtype, useDirectingMode, doodadId, "")
  end,
  CHAT_MSG_QUEST = function(message, author, authorId, self, tailType, showTime, fadeTime, currentBubbleType, qtype, forceFinished)
    local w = questDirecting
    if w:IsVisible() == false then
      return
    end
    if w.questType ~= qtype then
      return
    end
    for i = 1, #w.currentBubbleTypes do
      if w.currentBubbleTypes[i] == currentBubbleType then
        return
      end
    end
    w.currentBubbleTypes = {}
    w.showRewardStep = false
    w.returnQuestSelect = false
    w.prevButtonState = nil
    w.prevButton:Show(true)
    w.prevButton:Enable(not X2:IsFirstQuestChat(currentBubbleType))
    if w.prevButton:IsEnabled() == false and X2Quest:IsQuestMultiSelectState(w.npcId, w.doodadId) == true then
      w.returnQuestSelect = true
      w.prevButton:Enable(true)
    end
    local messageAuthor = w.messageAuthor
    local messageWidget = w.messageWidget
    local playerName = X2Unit:UnitName("player")
    local color = F_COLOR.GetColor("white", true)
    if self then
      author = locale.questContext.mySelf
      color = F_COLOR.GetColor("blue_chat", true)
    end
    if tailType == CBK_THINK then
      message = string.format("(%s)", message)
    elseif tailType == CBK_SYSTEM then
      message = string.format("%s", message)
      author = ""
      color = F_COLOR.GetColor("gray_pink", true)
    end
    messageAuthor:SetText(author)
    messageWidget:Clear()
    messageWidget:AddMessage(string.format("%s%s", color, message))
    local pagePerMaxLines = messageWidget:GetPagePerMaxLines()
    local totalLines = messageWidget:GetMessageLines()
    w.currentBubbleTypes[#w.currentBubbleTypes + 1] = currentBubbleType
    if fastQuestChatBubble then
      while true do
        local nextMessage, nextBubbleType, isAutoFireEnd = X2:GetQuestChatBubbleNextSpeech(w.currentBubbleTypes[#w.currentBubbleTypes], true)
        if nextMessage == nil then
          break
        end
        messageAuthor:SetText(author)
        messageWidget:AddMessage(string.format("%s%s", color, nextMessage))
        totalLines = messageWidget:GetMessageLines()
        if pagePerMaxLines < totalLines then
          X2:AdjustQuestChatBubbleAutoFireEnd(w.currentBubbleTypes[#w.currentBubbleTypes])
          totalLines = messageWidget:RemoveLastMessage()
          break
        end
        w.currentBubbleTypes[#w.currentBubbleTypes + 1] = nextBubbleType
        if isAutoFireEnd then
          break
        end
      end
    end
    if X2:HasNextQuestChat(w.currentBubbleTypes[#w.currentBubbleTypes]) then
      w.nextButton:Show(true)
      w.confirmButton:Show(false)
      w.forceSkipButton:Show(w.directingType ~= DIRECTING_TYPE.PROGRESS_TALK)
      if fadeWnd.fadingNow == false then
        w.nextButton:Enable(true)
        w.confirmButton:Enable(false)
        w.forceSkipButton:Enable(w.directingType ~= DIRECTING_TYPE.PROGRESS_TALK)
      end
    else
      w.showRewardStep = UpdateRewardState(w.rewardFrame, w.directingType, qtype)
      w.nextButton:Show(w.showRewardStep)
      w.nextButton:Enable(w.showRewardStep)
      w.confirmButton:Show(not w.showRewardStep)
      w.confirmButton:Enable(not w.showRewardStep)
      w.forceSkipButton:Show(w.showRewardStep)
      w.forceSkipButton:Enable(w.showRewardStep)
    end
    messageWidget:SetScrollPos(0)
    scrollBar:SetScroll(totalLines, 0, pagePerMaxLines)
  end,
  QUEST_CONTEXT_UPDATED = function(qtype, condition)
    if questDirecting:IsVisible() == false then
      return
    end
    UIParent:DevLog(string.format("[LOG] QUEST_CONTEXT_UPDATED WQType[%s] AQtype[%s], condition[%s]", tostring(questDirecting.questType), tostring(qtype), condition))
    if questDirecting.questType ~= qtype then
      return
    end
    if condition == "started" and questDirecting.directingType == DIRECTING_TYPE.START then
      EndDirectingMode(questDirecting)
    elseif condition == "updated" and questDirecting.directingType == DIRECTING_TYPE.PROGRESS_TALK then
      EndDirectingMode(questDirecting)
    elseif condition == "completed" and questDirecting.directingType == DIRECTING_TYPE.COMPLETE then
      local acceptable, nextQuestType = X2Quest:IsNextQuestAcceptableForDirecting(questDirecting.questType)
      UIParent:DevLog(string.format("[LOG] QUEST_CONTEXT_UPDATED acceptable[%s] NQType[%d]", tostring(acceptable), nextQuestType))
      if acceptable == true then
        StartNextQuest(questDirecting, nextQuestType)
      elseif X2Quest:IsExistCompleteQuestList(questDirecting.npcId, questDirecting.doodadId) == true then
        ReturnQuestSelectStage(questDirecting)
      else
        EndDirectingMode(questDirecting)
      end
    else
      return
    end
  end,
  QUEST_QUICK_CLOSE_EVENT = function(qtype)
    if questDirecting:IsVisible() == false then
      return
    end
    if questDirecting.questType ~= qtype then
      return
    end
    directingFadeTime = 0
    EndDirectingMode(questDirecting)
  end,
  QUEST_ERROR_INFO = function(errNum, qtype)
    if questDirecting:IsVisible() == false then
      return
    end
    if questDirecting.questType ~= qtype then
      return
    end
    EndDirectingMode(questDirecting)
  end,
  LEFT_LOADING = function()
    InteractionEnd(questDirecting)
  end,
  NPC_INTERACTION_END = function()
    InteractionEnd(questDirecting)
  end,
  INTERACTION_END = function()
    InteractionEnd(questDirecting)
  end,
  QUEST_DIRECTING_MODE_END = function()
    if questDirecting:IsVisible() == false then
      return
    end
    CancelQuestDirectingMode()
  end,
  QUEST_DIRECTING_MODE_HOT_KEY = function(arg)
    if fadeWnd.fadingNow == true then
      return
    end
    local hotKey = GetButtonControl(questDirecting, arg)
    if hotKey ~= nil then
      hotKey:OnClick("LeftButton")
      F_SOUND.PlayUISound("event_quest_directing_mode", true)
    end
  end
}
questDirecting:SetHandler("OnEvent", function(this, event, ...)
  events[event](...)
end)
RegistUIEvent(questDirecting, events)
