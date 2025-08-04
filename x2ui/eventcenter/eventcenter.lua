local EVENT_CENTER_WINDOW_WIDTH = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900)
local EVENT_CENTER_WINDOW_HEIGHT = 595
local sideMargin, titleMargin, _ = GetWindowMargin()
local bottomMargin = -30
local SURVEY_FORM_TAB_INDEX
local featureSet = X2Player:GetFeatureSet()
local eventCenterTabInfo = {
  {
    validationCheckFunc = function()
      local rewardInfos = X2EventCenter:GetAttendanceRewardInfos()
      return featureSet.account_attendance and #rewardInfos > 0
    end,
    title = GetCommonText("attendance"),
    subWindowConstructor = function(parent)
      CreateAttendanceWnd(parent)
    end
  },
  {
    validationCheckFunc = function()
      return featureSet.event_center_today_assignment
    end,
    title = GetCommonText("today_assignment"),
    subWindowConstructor = function(parent)
      CreateATodayWnd(parent)
    end
  },
  {
    validationCheckFunc = function()
      return featureSet.arche_pass
    end,
    title = GetCommonText("arche_pass"),
    subWindowConstructor = function(parent)
      CreateArchePassWnd(parent)
    end
  },
  {
    validationCheckFunc = function()
      return featureSet.event_center_event_info
    end,
    title = GetCommonText("event_info"),
    subWindowConstructor = function(parent)
      CreateEventInfoWnd(parent)
    end
  },
  {
    validationCheckFunc = function()
      return featureSet.event_center_content_schedule
    end,
    title = GetCommonText("event_center_content_schedule"),
    subWindowConstructor = function(parent)
      CreateScheduleWindow(parent)
    end
  },
  {
    validationCheckFunc = function()
      return featureSet.survey_form
    end,
    title = GetCommonText("survey_form_title"),
    subWindowConstructor = function(parent, tabIndex)
      CreateSurveyFormWnd(parent)
      SURVEY_FORM_TAB_INDEX = tabIndex
    end
  }
}
function CreateEventCenterWnd(id, parent, tabInfo)
  local wnd = CreateWindow(id, parent, "", tabInfo)
  wnd:SetTitle(GetCommonText("event_center"))
  wnd:SetExtent(EVENT_CENTER_WINDOW_WIDTH, EVENT_CENTER_WINDOW_HEIGHT)
  wnd:AddAnchor("CENTER", "UIParent", 0, 0)
  wnd:Show(false)
  wnd:SetSounds("achievement")
  wnd:EnableHidingIsRemove(true)
  local tab = wnd.tab
  local maxWidth = tab:GetTabButtonMaxWidth()
  for i = 1, #wnd.tab.window do
    if wnd.tab.window[i].isAttendanceWnd or wnd.tab.window[i].isTodayAssignmentWnd or wnd.tab.window[i].isEventInfoWnd or wnd.tab.window[i].isArchePassWnd or wnd.tab.window[i].isSurveyFormWnd then
      local icon = wnd.tab:CreateDrawable(TEXTURE_PATH.HUD_TEXT, "everyday_n_small", "overlay")
      icon:AddAnchor("TOPLEFT", tab, (i - 1) * maxWidth, -3)
      icon:SetVisible(false)
      wnd.tab.window[i].alarmIcon = icon
    end
  end
  wnd.tab:EnableTab(SURVEY_FORM_TAB_INDEX, SurveyFormIsValid())
  X2EventCenter:RequestGameEventInfo()
  function tab:OnTabChangedProc(idx)
    if wnd.tab.window[idx].isTodayAssignmentWnd or wnd.tab.window[idx].isArchePassWnd or wnd.tab.window[idx].isSurveyFormWnd then
      wnd.tab.window[idx]:Update()
    elseif wnd.tab.window[idx].isEventInfoWnd then
      if X2EventCenter:GetGameEventInfoCount() > 0 then
        UI:SetCharacterTodayPlayedTimeStamp()
        local icon = wnd.tab.window[idx].alarmIcon
        if icon ~= nil then
          icon:SetVisible(false)
        end
      end
      if UpdateEventCenterToggleButton ~= nil then
        UpdateEventCenterToggleButton()
      end
    end
  end
  function wnd:ToggleTodayAssignment(qType)
    for i = 1, #wnd.tab.window do
      if wnd.tab.window[i].isTodayAssignmentWnd then
        wnd.tab:SelectTab(i)
        wnd.tab.window[i]:ToggleWithQuest(qType)
      end
    end
  end
  function wnd:ToggleArchePass(qType)
    for i = 1, #wnd.tab.window do
      if wnd.tab.window[i].isArchePassWnd then
        wnd.tab:SelectTab(i)
        wnd.tab.window[i]:ToggleWithQuest(qType)
      end
    end
  end
  function wnd:ToggleSurveyForm()
    for i = 1, #wnd.tab.window do
      if wnd.tab.window[i].isSurveyFormWnd then
        wnd.tab:SelectTab(i)
      end
    end
  end
  function wnd:SetAlarmIcons()
    if not self:IsVisible() then
      return
    end
    for i = 1, #wnd.tab.window do
      local icon = wnd.tab.window[i].alarmIcon
      if icon ~= nil then
        if wnd.tab.window[i].isAttendanceWnd then
          icon:SetVisible(AttendanceActived())
          wnd.tab.window[i]:CheckRewardState()
        end
        if wnd.tab.window[i].isTodayAssignmentWnd then
          icon:SetVisible(TodayAssignmentActived())
        end
        if wnd.tab.window[i].isArchePassWnd then
          icon:SetVisible(ArchePassActived())
        end
        if wnd.tab.window[i].isEventInfoWnd then
          if ShowEventInfoNewIcon() then
            icon:SetVisible(true)
          else
            icon:SetVisible(false)
          end
        end
        if wnd.tab.window[i].isSurveyFormWnd then
          icon:SetVisible(SurveyFormActived())
        end
      end
    end
  end
  local eventCenterEvents = {
    SURVEY_FORM_UPDATE = function()
      wnd:SetAlarmIcons()
    end,
    ACCOUNT_ATTENDANCE_LOADED = function()
      wnd:SetAlarmIcons()
    end,
    ACCOUNT_ATTENDANCE_ADDED = function()
      wnd:SetAlarmIcons()
    end,
    QUEST_CONTEXT_UPDATED = function(qType, status)
      if X2Quest:IsTodayQuest(qType) and status == "updated" then
        wnd:SetAlarmIcons()
      end
    end,
    LEVEL_CHANGED = function(_, stringId)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      wnd:SetAlarmIcons()
    end,
    UPDATE_TODAY_ASSIGNMENT = function()
      wnd:SetAlarmIcons()
    end,
    START_TODAY_ASSIGNMENT = function()
      wnd:SetAlarmIcons()
    end,
    GAME_EVENT_INFO_LIST_UPDATED = function()
      wnd:SetAlarmIcons()
    end,
    ADDED_ITEM = function()
      wnd:SetAlarmIcons()
    end,
    REMOVED_ITEM = function()
      wnd:SetAlarmIcons()
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    eventCenterEvents[event](...)
  end)
  RegistUIEvent(wnd, eventCenterEvents)
  return wnd
end
local isFirstToggle = true
local eventCenterWnd
local function TrySelectArchePassTab()
  if not isFirstToggle then
    return
  end
  if not featureSet.arche_pass then
    return
  end
  if eventCenterWnd ~= nil then
    eventCenterWnd:ToggleArchePass()
    isFirstToggle = false
  end
end
function ToggleEventCenter(show)
  if show == nil then
    show = eventCenterWnd == nil and true or not eventCenterWnd:IsVisible()
  end
  if show == true and eventCenterWnd == nil then
    eventCenterWnd = CreateEventCenterWnd("eventCenterWnd", "UIParent", eventCenterTabInfo)
    local function OnHide()
      eventCenterWnd = nil
    end
    eventCenterWnd:SetHandler("OnHide", OnHide)
  end
  if eventCenterWnd ~= nil then
    eventCenterWnd:Show(show)
    if show then
      eventCenterWnd:SetAlarmIcons()
    end
    TrySelectArchePassTab()
  end
end
ADDON:RegisterContentTriggerFunc(UIC_EVENT_CENTER, ToggleEventCenter)
function ToggleAssignmentWithQuest(qType)
  local qInfo = X2Quest:GetTodayQuestInfo(qType)
  if qInfo == nil then
    return
  end
  ToggleEventCenter(true)
  if eventCenterWnd ~= nil then
    eventCenterWnd:ToggleTodayAssignment(qType)
  end
end
function ToggleArchePassWithQuest(qType)
  if not featureSet.arche_pass then
    return
  end
  local qInfo = X2Quest:GetTodayQuestInfo(qType)
  if qInfo == nil then
    return
  end
  ToggleEventCenter(true)
  if eventCenterWnd ~= nil then
    eventCenterWnd:ToggleArchePass(qType)
  end
end
function ToggleSurveyForm()
  if not featureSet.survey_form then
    return
  end
  ToggleEventCenter(true)
  if eventCenterWnd ~= nil then
    eventCenterWnd:ToggleSurveyForm()
  end
end
function CheckPopupEventCenterOnceADay()
  local timeStampKey = "popup_event_center_once_a_day"
  local stamp = UI:GetCurrentTimeStamp()
  local savedStamp = UI:GetAccountUITimeStamp(timeStampKey)
  local permission = UIParent:GetPermission(UIC_EVENT_CENTER)
  if permission and stamp ~= savedStamp and featureSet.account_attendance then
    ToggleEventCenter(true)
    UI:SetAccountUITimeStamp(timeStampKey)
  end
end
function RaiseEventCenter()
  if eventCenterWnd == nil then
    return
  end
  if not eventCenterWnd:IsVisible() then
    return
  end
  eventCenterWnd:Raise()
end
if eventcenterLocale.attendancePopup then
  CheckPopupEventCenterOnceADay()
end
