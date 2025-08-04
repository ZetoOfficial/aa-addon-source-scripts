local reportCrimeWnd
local function CreateReportBadUserWindow(id, targetName)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local frame = CreateWindow(id, "UIParent")
  frame:Show(false)
  frame:SetCloseOnEscape(true)
  frame:AddAnchor("CENTER", "UIParent", 0, 0)
  frame:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450), 544)
  frame:SetTitle(locale.reportBadUser.title)
  frame:EnableHidingIsRemove(true)
  frame:RegisterStack(W_MODULE:Create("desc", frame, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("reset_report_count")
  }))
  local timeAndPlace = frame:RegisterStack(W_MODULE:Create("time_and_place", frame, W_MODULE.TYPES.HEADER_TABLE_B, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle",
    title = GetUIText(COMMON_TEXT, "time_and_place")
  }))
  timeAndPlace:AddRow("time", {
    title = {
      string = GetUIText(TOOLTIP_TEXT, "hour")
    }
  })
  timeAndPlace:AddRow("place", {
    title = {
      string = GetUIText(COMMON_TEXT, "location")
    }
  })
  local editTarget = frame:RegisterStack(W_MODULE:Create("editTarget", frame, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
    action = "report",
    name = targetName,
    namePolicy = NRT_CHARACTER
  }))
  local reportReason = frame:RegisterStack(W_MODULE:Create("reportReason", frame, W_MODULE.TYPES.TITLE_BOX, {
    title = GetUIText(COMMON_TEXT, "report_reason")
  }))
  local comboData = {}
  for i = 1, 5 do
    local item = {
      text = userTrialLocale.TrialType.text[i],
      value = userTrialLocale.TrialType.key[i]
    }
    table.insert(comboData, item)
  end
  local comboBox = W_CTRL.CreateComboBox("comboBox", reportReason)
  comboBox:SetWidth(reportReason:GetContentWidth())
  comboBox:AppendItems(comboData)
  reportReason:AddBody(comboBox)
  local editReason = reportReason:AddModule("editReason", W_MODULE.TYPES.EDITBOX_MULTILINE, nil, {
    width = reportReason:GetContentWidth(),
    [W_MODULE.ATTRIBUTE.MAX_LETTER] = 100,
    [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_450
  })
  local history = frame:RegisterStack(W_MODULE:Create("history", frame, W_MODULE.TYPES.HEADER_TABLE_B, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle",
    title = GetUIText(COMMON_TEXT, "report_records")
  }))
  local curReportCount = X2Trial:GetDailyReportBadUser()
  local maxReportCount = X2Trial:GetDailyReportBadUserMaxCount()
  history:AddRow("count", {
    title = {
      string = GetUIText(COMMON_TEXT, "remain_count")
    },
    value = {
      string = tostring(maxReportCount - curReportCount)
    }
  })
  local historyButton = frame:CreateChildWidget("button", "historyButton", 0, true)
  historyButton:AddAnchor("TOPRIGHT", history, -8, 8)
  historyButton:SetStyle("list")
  local HistoryButtonLeftClickFunc = function(self)
    ShowReportBadUser(true)
  end
  ButtonOnClickHandler(historyButton, HistoryButtonLeftClickFunc)
  local buttonSet = frame:RegisterStack(W_MODULE:Create("buttonSet", frame, W_MODULE.TYPES.BUTTON_SET, {default = true}))
  buttonSet:UpdateButton("ok", {
    enable = curReportCount < maxReportCount,
    clickFunc = function()
      local info = comboBox:GetSelectedInfo()
      if info == nil then
        return
      end
      local msg = editReason:GetText()
      local name = editTarget:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT)
      local selected = info.value
      X2Trial:ReportBadUser(name, msg, selected)
      reportBaduserFrame:ShowList(false)
      frame:Show(false)
    end
  })
  buttonSet:UpdateButton("cancel", {
    clickFunc = function()
      frame:Show(false)
    end
  })
  function frame:FillData(name, locationName)
    if name == nil then
      editTarget:SetText("")
    else
      editTarget:SetText(name)
    end
    timeAndPlace:UpdateRow("place", {
      value = {string = locationName}
    })
    local curTime = X2Time:GetLocalTime()
    local nowDate = X2Time:TimeToDate(curTime)
    local nowDateString = locale.time.GetDateToDateFormat(nowDate, DATE_FORMAT_FILTER1)
    local reportTime = nowDateString
    timeAndPlace:UpdateRow("time", {
      value = {string = reportTime}
    })
    frame:ApplyAutoHeightByStack()
  end
  local function OnHide()
    reportCrimeWnd = nil
  end
  frame:SetHandler("OnHide", OnHide)
  return frame
end
local function ToggleReportBadUserWindow(show, data)
  if show == nil then
    if reportCrimeWnd == nil then
      show = true
    else
      show = not reportCrimeWnd:IsVisible()
    end
  end
  if show and reportCrimeWnd == nil then
    reportCrimeWnd = CreateReportBadUserWindow("reportBadUserWnd", data.targetName)
  end
  if reportCrimeWnd ~= nil then
    if show then
      reportCrimeWnd:FillData(data.targetName, data.locationName)
    end
    reportCrimeWnd:Show(show)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_REPORT_BAD_USER, ToggleReportBadUserWindow)
