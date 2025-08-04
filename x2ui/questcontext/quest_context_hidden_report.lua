local CreateHiddenQuestReport = function(id, parent)
  local baseFrame = CreateWindow(id, parent)
  baseFrame:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_300), 430)
  baseFrame.titleBar:HideCloseButton()
  local widget = CreateQuestJournal("journal", baseFrame, "hidden")
  widget:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_300), 310)
  widget:SetContentsWidth()
  widget.title:EnablePick(false)
  widget.title:SetAnchor(baseFrame, 10, 14)
  widget.title.markerOffy = -10
  widget:AddAnchor("TOPLEFT", baseFrame, 0, 50)
  baseFrame.journal = widget
  local yOffset = -MARGIN.WINDOW_SIDE
  local close = widget:CreateChildWidget("button", "close", 0, true)
  close:Show(false)
  close:AddAnchor("BOTTOM", baseFrame, 0, yOffset)
  close:SetText(GetUIText(COMMON_TEXT, "close"))
  close:SetStyle("text_default")
  local CloseLeftClickFunc = function()
    HideHiddenQuestReport()
  end
  ButtonOnClickHandler(widget.close, CloseLeftClickFunc)
  local buttonSet = W_MODULE:Create("buttonSet", baseFrame, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddAnchor("BOTTOM", baseFrame, 0, yOffset)
  buttonSet:AddButton("reward", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.questContext.rewardTake,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local selectIdx = widget:GetSelectiveItemIndex()
      if selectIdx == nil then
        selectIdx = 0
      end
      local questType = widget:GetCurQuestType()
      if questType == nil then
        return
      end
      local selectiveRewardCount = X2Quest:GetQuestContextRewardSelectiveItemAllCount(questType)
      if selectiveRewardCount > 0 and (selectIdx < 1 or selectIdx == nil) then
        local message = locale.questContext.errors[10]
        if message == nil then
          message = locale.questContext.invalid_reward
        end
        AddMessageToSysMsgWindow(message)
        return
      end
      X2Quest:TryCompleteQuestContext(0, questType, "", "", selectIdx)
    end
  })
  buttonSet:AddButton("giveUp", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "give_up"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local questType = widget:GetCurQuestType()
      local idx = IndexFromQuestType(questType)
      X2Quest:QuestContextDrop(idx)
      RemoveQuestListCheckBoxState(questType)
      widget:SetCurQuestType(nil)
      HideHiddenQuestReport()
    end
  })
  function widget:JournalProc(useAppellationRoute)
    local questType = widget:GetCurQuestType()
    if questType == nil then
      return
    end
    local yOffset = -MARGIN.WINDOW_SIDE
    if useAppellationRoute == true then
      buttonSet:Show(false)
      close:Show(true)
      return
    else
      close:Show(false)
      buttonSet:Show(true)
    end
    local selectiveRewardCount = X2Quest:GetQuestContextRewardSelectiveItemAllCount(questType)
    if selectiveRewardCount ~= nil and selectiveRewardCount > 0 then
      buttonSet:UpdateButton("reward", {
        [W_MODULE.ATTRIBUTE.TEXT] = locale.questContext.rewardSelect
      })
    else
      buttonSet:UpdateButton("reward", {
        [W_MODULE.ATTRIBUTE.TEXT] = locale.questContext.rewardTake
      })
    end
  end
  function widget:GetRelateButton()
    return widget.button
  end
  return baseFrame
end
local hiddenQuestReport = CreateHiddenQuestReport("hiddenQuestReport", "UIParent")
local hiddenQuestReportEvent = {
  QUEST_HIDDEN_READY = function(qtype)
    ShowHiddenQuestReport(qtype)
  end,
  QUEST_HIDDEN_COMPLETE = function(qtype)
    if qtype == hiddenQuestReport.journal:GetCurQuestType() then
      hiddenQuestReport.journal:SetCurQuestType(nil)
    end
    HideHiddenQuestReport()
  end,
  QUEST_ERROR_INFO = function(errNum, questType)
    if errNum == 1 then
      return
    end
    if hiddenQuestReport.journal:GetCurQuestType() == questType then
      HideHiddenQuestReport()
      AddMessageToSysMsgWindow(locale.questContext.errors[errNum])
    end
  end,
  UI_PERMISSION_UPDATE = function()
    local questType = hiddenQuestReport.journal:GetCurQuestType()
    if questType ~= nil then
      if X2Quest:IsHiddenQuest(questType) ~= true then
        hiddenQuestReport.journal:SetCurQuestType(nil)
        HideHiddenQuestReport()
      else
        ShowHiddenQuestReport(questType)
      end
    end
  end
}
hiddenQuestReport:SetHandler("OnEvent", function(this, event, ...)
  hiddenQuestReportEvent[event](...)
end)
hiddenQuestReport:RegisterEvent("QUEST_HIDDEN_READY")
hiddenQuestReport:RegisterEvent("QUEST_HIDDEN_COMPLETE")
hiddenQuestReport:RegisterEvent("QUEST_ERROR_INFO")
hiddenQuestReport:RegisterEvent("UI_PERMISSION_UPDATE")
function ShowHiddenQuestReport(questType, useAppellationRoute)
  if UIParent:GetPermission(UIC_HIDDEN_QUEST) == false then
    HideHiddenQuestReport()
    return
  end
  if X2Quest:IsHiddenQuest(questType) ~= true and useAppellationRoute ~= true then
    HideHiddenQuestReport()
    return
  end
  if hiddenQuestReport:IsVisible() then
    hiddenQuestReport:Show(false)
  end
  hiddenQuestReport.journal:FillJournal("hidden", questType, useAppellationRoute)
  MoveWindowTo(hiddenQuestReport, GetNotifierWnd())
  hiddenQuestReport:Show(true)
  hiddenQuestReport:Raise()
end
function HideHiddenQuestReport()
  hiddenQuestReport:Show(false)
end
