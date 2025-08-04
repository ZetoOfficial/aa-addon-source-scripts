local alert = {
  heroElection = nil,
  towerDefAlarm = nil,
  expeditionWar = nil,
  raidRecruit = nil,
  siege = nil,
  battleField = nil,
  zonePermission = nil,
  surveyFormAlarm = nil
}
local alertManager = GetIndicators().alertManager
alertManager.alertWidgets = alert
local function CheckAlertAnchor()
  local offsetX = -7
  local offsetY = 0
  if alert.heroElection ~= nil then
    alert.heroElection:RemoveAllAnchors()
    alert.heroElection:AddAnchor("TOPRIGHT", alertManager, offsetX, offsetY)
    offsetX = offsetX - (alert.heroElection:GetWidth() + 1)
  end
  if alert.towerDefAlarm ~= nil then
    alert.towerDefAlarm:RemoveAllAnchors()
    alert.towerDefAlarm:AddAnchor("TOPRIGHT", alertManager, offsetX, offsetY)
    offsetX = offsetX - (alert.towerDefAlarm:GetWidth() + 1)
  end
  if alert.expeditionWar ~= nil then
    alert.expeditionWar:RemoveAllAnchors()
    alert.expeditionWar:AddAnchor("TOPRIGHT", alertManager, offsetX, offsetY)
    offsetX = offsetX - (alert.expeditionWar:GetWidth() + 1)
  end
  if alert.raidRecruit ~= nil then
    alert.raidRecruit:RemoveAllAnchors()
    alert.raidRecruit:AddAnchor("TOPRIGHT", alertManager, offsetX, offsetY)
    offsetX = offsetX - (alert.raidRecruit:GetWidth() + 1)
  end
  if alert.siege ~= nil then
    alert.siege:RemoveAllAnchors()
    alert.siege:AddAnchor("TOPRIGHT", alertManager, offsetX, offsetY)
    offsetX = offsetX - (alert.siege:GetWidth() + 1)
  end
  if alert.battleField ~= nil then
    alert.battleField:RemoveAllAnchors()
    alert.battleField:AddAnchor("TOPRIGHT", alertManager, offsetX, offsetY)
    offsetX = offsetX - (alert.battleField:GetWidth() + 1)
  end
  if alert.zonePermission ~= nil then
    alert.zonePermission:RemoveAllAnchors()
    alert.zonePermission:AddAnchor("TOPRIGHT", alertManager, offsetX, offsetY)
    offsetX = offsetX - (alert.zonePermission:GetWidth() + 1)
  end
  if alert.surveyFormAlarm ~= nil then
    alert.surveyFormAlarm:RemoveAllAnchors()
    alert.surveyFormAlarm:AddAnchor("TOPRIGHT", alertManager, offsetX, offsetY)
    offsetX = offsetX - (alert.surveyFormAlarm:GetWidth() + 1)
  end
  alertManager:AdjustHeight()
  RunIndicatorStackRule()
end
local function CreateBattleFieldEntranceAlarm(id, parent)
  local widget = UIParent:CreateWidget("button", id, parent)
  widget:EnableHidingIsRemove(true)
  widget:SetStyle("hud_instance")
  local function OnEnterWidget()
    SetTargetAnchorTooltip(GetUIText(COMMON_TEXT, "waiting"), "TOPRIGHT", widget, "BOTTOMLEFT", 5, -15)
  end
  widget:SetHandler("OnEnter", OnEnterWidget)
  local WidgetLeftClickFunc = function()
    X2BattleField:ToggleBattleField()
  end
  ButtonOnClickHandler(widget, WidgetLeftClickFunc)
  local function OnHide()
    alert.battleField = nil
    CheckAlertAnchor()
  end
  widget:SetHandler("OnHide", OnHide)
  local events = {
    ENTERED_INSTANT_GAME_ZONE = function()
      widget:Show(false)
      if alert.raidRecruit ~= nil and X2BattleField:IsInInstantGame() then
        ShowRaidRecruitAlarm(false)
      end
    end
  }
  widget:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(widget, events)
  return widget
end
function ShowBattleFieldEntranceAlarm(isShow)
  if isShow and alert.battleField == nil then
    alert.battleField = CreateBattleFieldEntranceAlarm("battleField", alertManager)
  end
  if alert.battleField ~= nil then
    alert.battleField:Show(isShow)
    if isShow then
      CheckAlertAnchor()
    else
      alert.battleField = nil
    end
  end
end
local function CreateRaidRecruitAlarm(id, parent)
  local widget = UIParent:CreateWidget("button", id, parent)
  widget:EnableHidingIsRemove(true)
  widget:SetStyle("raid_recruit_alarm")
  widget.str = ""
  local WidgetLeftClickFunc = function()
    ToggleRaidRecruit(not RaidRecruit:IsVisible())
  end
  ButtonOnClickHandler(widget, WidgetLeftClickFunc)
  function widget:OnDeleted()
    alert.raidRecruit = nil
    CheckAlertAnchor()
  end
  widget:SetDeletedHandler(widget.OnDeleted)
  local function OnEnterWidget()
    SetTargetAnchorTooltip(widget.str, "TOPRIGHT", widget, "BOTTOMLEFT", 5, -15)
  end
  widget:SetHandler("OnEnter", OnEnterWidget)
  local softYellowHexColor = F_COLOR.GetColor("soft_yellow", true)
  local softBrownHexColor = F_COLOR.GetColor("soft_brown", true)
  local events = {
    RAID_RECRUIT_HUD = function(infos)
      local isAppend = false
      for i = 1, #infos do
        local info = infos[i]
        local strTime = locale.time.GetDateToDateFormat(info, FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE):match("^%s*(.-)%s*$")
        local strRecruitTitle = string.format("%s%s%s", softYellowHexColor, GetCommonText("raid_recruit_tooltip"), softBrownHexColor)
        local strApplicantTitle = string.format("%s%s%s", softYellowHexColor, GetCommonText("raid_applicant_tooltip"), softBrownHexColor)
        if info.isRecruiter == true then
          widget.str = string.format([[
%s
- [%s] %s %s]], strRecruitTitle, info.subTypeName, strTime, GetCommonText("raid_recruit_start_tooltip"))
          if #infos == 1 then
            widget.str = string.format([[
%s

%s
- %s]], widget.str, strApplicantTitle, GetUIText(TOOLTIP_TEXT, "nobody"))
          end
        elseif i == 1 then
          widget.str = string.format([[
%s
- %s]], strRecruitTitle, GetUIText(TOOLTIP_TEXT, "nobody"))
          widget.str = string.format([[
%s

%s
- [%s] %s]], widget.str, strApplicantTitle, info.subTypeName, strTime)
          isAppend = true
        elseif isAppend == false then
          widget.str = string.format([[
%s

%s
- [%s] %s]], widget.str, strApplicantTitle, info.subTypeName, strTime)
          isAppend = true
        else
          widget.str = string.format([[
%s
- [%s] %s]], widget.str, info.subTypeName, strTime)
        end
      end
    end
  }
  widget:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(widget, events)
  return widget
end
function ShowRaidRecruitAlarm(isShow)
  if isShow then
    if alert.raidRecruit == nil then
      alert.raidRecruit = CreateRaidRecruitAlarm("raidRecruit", alertManager)
    end
    alert.raidRecruit:Show(true)
    CheckAlertAnchor()
  elseif alert.raidRecruit ~= nil then
    alert.raidRecruit:Show(false)
  end
end
local function CreateSiegeAlarm(id, parent)
  local widget = UIParent:CreateWidget("button", id, parent)
  widget:EnableHidingIsRemove(true)
  widget:SetStyle("ready_to_siege_alarm")
  local label = widget:CreateChildWidget("textbox", "periodLabel", 0, true)
  label:SetWidth(500)
  label:SetAutoResize(true)
  label:AddAnchor("TOP", widget, "BOTTOM", 0, 0)
  label.style:SetShadow(true)
  label:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
  label.style:SetColorByKey("white")
  widget.label = label
  widget.str = ""
  local WidgetLeftClickFunc = function()
    ShowSiegeScheduleTab()
  end
  ButtonOnClickHandler(widget, WidgetLeftClickFunc)
  local function OnHide()
    alert.siege = nil
    CheckAlertAnchor()
  end
  widget:SetHandler("OnHide", OnHide)
  local function OnEnterWidget()
    if widget.tooltip ~= nil then
      SetTargetAnchorTooltip(widget.tooltip, "TOPRIGHT", widget, "BOTTOMLEFT", 5, -15)
    end
  end
  widget:SetHandler("OnEnter", OnEnterWidget)
  local GetString = function(period, zoneGroupType)
    if period == "siege_period_ready_to_siege" then
      local timeStr = ""
      local time = X2Dominion:GetCurPeriodRemainDate(zoneGroupType)
      if time ~= nil then
        timeStr = locale.time.GetRemainDateToDateFormat(time)
      end
      return string.format("%s", timeStr)
    elseif period == "siege_period_siege" then
      return ""
    end
  end
  local function SetText(text)
    widget.label:SetWidth(500)
    widget.label:SetText(text)
    widget.label:SetWidth(widget.label:GetLongestLineWidth() + 5)
  end
  local curPeriod, curZoneGroupType
  function widget:ChangeSiegeAlarmInfo(period, zoneGroupType)
    if period == "siege_period_ready_to_siege" then
      widget:SetStyle("ready_to_siege_alarm")
    elseif period == "siege_period_siege" then
      widget:SetStyle("siege_war_alarm")
    end
    widget.tooltip = F_TEXT.SetSlashFormat(X2Dominion:GetZoneGroupName(zoneGroupType), X2Dominion:GetSiegeCurDeffenseExpeditionName(zoneGroupType))
    SetText(GetString(period, zoneGroupType))
    curPeriod = period
    curZoneGroupType = zoneGroupType
  end
  local events = {
    DOMINION_SIEGE_UPDATE_TIMER = function(secondHalf)
      if curPeriod == "siege_period_siege" then
        return
      end
      SetText(GetString(curPeriod, curZoneGroupType))
    end
  }
  widget:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(widget, events)
  return widget
end
function ShowSiegeAlarm(isShow, period, zoneGroupType)
  if isShow then
    if alert.siege == nil then
      alert.siege = CreateSiegeAlarm("siegeAlert", alertManager)
    end
    alert.siege:ChangeSiegeAlarmInfo(period, zoneGroupType)
    alert.siege:Show(true)
    CheckAlertAnchor()
  elseif alert.siege ~= nil then
    alert.siege:Show(false)
  end
end
local function CreateZonePermissionAlert(id, parent)
  local widget = UIParent:CreateWidget("button", id, parent)
  widget:EnableHidingIsRemove(true)
  widget:SetStyle("zone_permission_wait")
  widget.peopleCount = widget:CreateChildWidget("label", "peopleCount", 0, true)
  local peopleCount = widget.peopleCount
  peopleCount:SetAutoResize(true)
  peopleCount:SetHeight(FONT_SIZE.SMALL)
  peopleCount:SetText(GetUIText(SERVER_TEXT, "paramCountOfPersons", "0"))
  peopleCount:AddAnchor("BOTTOM", widget, 0, 12)
  peopleCount.style:SetShadow(true)
  peopleCount.style:SetColorByKey("white")
  local WidgetLeftClickFunc = function()
    X2Player:OpenZonePermissionWaitWindow()
  end
  ButtonOnClickHandler(widget, WidgetLeftClickFunc)
  local function OnHide()
    alert.zonePermission = nil
    CheckAlertAnchor()
  end
  widget:SetHandler("OnHide", OnHide)
  local function OnEnterWidget()
    local condition = X2Player:GetZonePermissionCondition()
    str = string.format("%s%s|r %s", F_COLOR.GetColor("skyblue"), condition.waitName, GetUIText(COMMON_TEXT, "zp_waiting"))
    SetTargetAnchorTooltip(str, "TOPRIGHT", widget, "BOTTOMRIGHT", 0, 12)
  end
  widget:SetHandler("OnEnter", OnEnterWidget)
  local delay = 500
  local function OnUpdate(self, dt)
    delay = delay + dt
    if delay > 500 then
      local condition = X2Player:GetZonePermissionCondition()
      if condition.permission == 0 then
        alert.zonePermission:Show(false)
      end
      delay = 0
    end
  end
  widget:SetHandler("OnUpdate", OnUpdate)
  return widget
end
local function ShowZonePermissionAlert()
  if alert.zonePermission == nil then
    alert.zonePermission = CreateZonePermissionAlert("zonePermission", alertManager)
  end
  if alert.zonePermission ~= nil then
    alert.zonePermission:Show(true)
    CheckAlertAnchor()
  end
end
local function UpdateZonePermission()
  local condition = X2Player:GetZonePermissionCondition()
  if (condition.permission == 1 or condition.permission == 4) and condition.inZone == false then
    ShowZonePermissionAlert()
    if condition.permission == 1 then
      alert.zonePermission.peopleCount:SetText(GetUIText(SERVER_TEXT, "paramCountOfPersons", tostring(condition.waitNum)))
    else
      alert.zonePermission.peopleCount:SetText(GetCommonText("reserve"))
    end
  elseif alert.zonePermission ~= nil then
    alert.zonePermission:Show(false)
  end
end
UIParent:SetEventHandler("UPDATE_ZONE_PERMISSION", UpdateZonePermission)
UIParent:SetEventHandler("LEFT_LOADING", UpdateZonePermission)
local heroElectionAlertTooltip
local function CreateHeroElectionAlert(id, parent)
  local frame = UIParent:CreateWidget("emptywidget", id, parent)
  frame:Show(false)
  frame:EnableHidingIsRemove(true)
  local texture = frame:CreateDrawable(TEXTURE_PATH.HUD_VOTE, "btn_vote_df", "background")
  texture:AddAnchor("CENTER", frame, 0, 0)
  frame:SetExtent(texture:GetExtent())
  function frame:FillTooltip()
    local condition = X2Hero:GetVoterCondition()
    if condition == nil then
      self:ReleaseHandler("OnEnter")
      return
    end
    local factionId = X2Hero:GetClientFactionID()
    if X2Hero:IsVoter() then
      local function OnEnter(self)
        local str = string.format([[
%s
%s]], GetUIText(COMMON_TEXT, "choiced_hero_election"), GetUIText(COMMON_TEXT, "hero_election_alert_common_tooltip", tostring(condition.level), tostring(condition.leadership_point)))
        SetTooltip(str, self)
      end
      self:SetHandler("OnEnter", OnEnter)
    else
      local function OnEnter(self)
        local info = X2Player:GetGamePoints()
        local point = info.periodLeadershipPointStr
        if point == nil then
          return
        end
        local str = ""
        if X2Hero:IsAlreadyVoted() then
          str = string.format([[
%s%s|r
%s]], softYellowHexColor, GetUIText(COMMON_TEXT, "hero_already_vote_noti"), GetUIText(COMMON_TEXT, "hero_election_alert_common_tooltip", tostring(condition.level), tostring(condition.leadership_point)))
        else
          str = string.format([[
%s
%s]], GetUIText(COMMON_TEXT, "not_choiced_hero_election", tostring(X2Unit:UnitLevel("player")), tostring(point)), GetUIText(COMMON_TEXT, "hero_election_alert_common_tooltip", tostring(condition.level), tostring(condition.leadership_point)))
        end
        SetTooltip(str, self)
      end
      self:SetHandler("OnEnter", OnEnter)
    end
  end
  local function OnHide()
    alert.heroElection = nil
    CheckAlertAnchor()
  end
  frame:SetHandler("OnHide", OnHide)
  local events = {
    HERO_ELECTION_VOTED = function()
      frame:FillTooltip()
    end,
    UPDATE_HERO_ELECTION_CONDITION = function()
      frame:FillTooltip()
    end,
    END_HERO_ELECTION_PERIOD = function()
      frame:Show(false)
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(frame, events)
  return frame
end
local function ShowHeroElectionAlert()
  local hasPermission = UIParent:GetPermission(UIC_HERO_ELECTION)
  if alert.heroElection == nil and hasPermission then
    alert.heroElection = CreateHeroElectionAlert("heroElection", alertManager)
    alert.heroElection:FillTooltip()
  end
  if alert.heroElection ~= nil then
    alert.heroElection:Show(true)
    CheckAlertAnchor()
  end
end
UIParent:SetEventHandler("START_HERO_ELECTION_PERIOD", ShowHeroElectionAlert)
local function UpdatePermission()
  ShowSurveyFormAlarmAlert(SurveyFormActived())
  if not UIParent:GetPermission(UIC_HERO_ELECTION) or not X2Hero:IsElectionPeriod() then
    if alert.heroElection ~= nil then
      alert.heroElection:Show(false)
    end
    return
  end
  ShowHeroElectionAlert()
end
UIParent:SetEventHandler("UI_PERMISSION_UPDATE", UpdatePermission)
local FormatRemainTime = function(msec)
  local timeStr = ""
  local key = ""
  msec = msec >= 0 and msec or 0
  if msec >= 3600000 then
    timeStr = tostring(math.ceil(msec / 3600000))
    key = "hour"
  elseif msec >= 60000 then
    timeStr = tostring(math.ceil(msec / 60000))
    key = "minute"
  elseif msec >= 0 then
    timeStr = tostring(math.ceil(msec / 1000))
    key = "second"
  end
  return X2Locale:LocalizeUiText(TIME, key, timeStr)
end
local function CreateExpeditionWarAlarm(id, parent)
  local widget = UIParent:CreateWidget("button", id, parent)
  local light2 = widget:CreateEffectDrawableByKey(TEXTURE_PATH.HUD_EXPEDITION_WAR_ALARM, "light", "background")
  light2:AddAnchor("CENTER", widget, 0, 0)
  light2:SetEffectPriority(1, "alpha", 4602678819172646912, 4602678819172646912)
  light2:SetEffectInitialColor(1, 1, 1, 1, 4600877379321698714)
  light2:SetEffectFinalColor(1, 1, 1, 1, 4602949035150289142)
  light2:SetEffectRotate(1, 15, 0)
  light2:SetEffectScale(1, 4607632778762754458, 4606912202822375178, 4607632778762754458, 4607632778762754458)
  light2:SetEffectPriority(2, "alpha", 4602678819172646912, 4602678819172646912)
  light2:SetEffectInitialColor(2, 1, 1, 1, 4602949035150289142)
  light2:SetEffectFinalColor(2, 1, 1, 1, 4600877379321698714)
  light2:SetEffectRotate(2, 0, -15)
  light2:SetEffectScale(2, 4607632778762754458, 4607632778762754458, 4607632778762754458, 4607632778762754458)
  light2:SetEffectPriority(3, "alpha", 4600877379321698714, 4600877379321698714)
  light2:SetEffectInitialColor(3, 1, 1, 1, 4600877379321698714)
  light2:SetEffectFinalColor(3, 1, 1, 1, 4600877379321698714)
  light2:SetEffectRotate(3, -15, 15)
  light2:SetEffectScale(3, 4607632778762754458, 4607632778762754458, 4607632778762754458, 4607632778762754458)
  light2:SetEffectPriority(4, "alpha", 4600877379321698714, 4600877379321698714)
  light2:SetEffectInitialColor(4, 1, 1, 1, 4600877379321698714)
  light2:SetEffectFinalColor(4, 1, 1, 1, 4602949035150289142)
  light2:SetEffectRotate(4, 15, 0)
  light2:SetEffectScale(4, 4607632778762754458, 4606912202822375178, 4607632778762754458, 4607632778762754458)
  light2:SetEffectPriority(5, "alpha", 4599075939470750515, 4599075939470750515)
  light2:SetEffectInitialColor(5, 1, 1, 1, 4602949035150289142)
  light2:SetEffectFinalColor(5, 1, 1, 1, 0)
  light2:SetEffectRotate(5, 0, 0)
  light2:SetEffectScale(5, 4606912202822375178, 4606912202822375178, 4607632778762754458, 4607632778762754458)
  light2:SetRepeatCount(1)
  local light1 = widget:CreateEffectDrawableByKey(TEXTURE_PATH.HUD_EXPEDITION_WAR_ALARM, "light", "background")
  light1:AddAnchor("CENTER", widget, 0, 0)
  light1:SetEffectPriority(1, "alpha", 4602678819172646912, 4602678819172646912)
  light1:SetEffectInitialColor(1, 1, 1, 1, 4599075939470750515)
  light1:SetEffectFinalColor(1, 1, 1, 1, 4593851763903000740)
  light1:SetEffectRotate(1, 15, 0)
  light1:SetEffectScale(1, 1, 1, 1, 4605741266919258849)
  light1:SetEffectPriority(2, "alpha", 4602678819172646912, 4602678819172646912)
  light1:SetEffectInitialColor(2, 1, 1, 1, 4593851763903000740)
  light1:SetEffectFinalColor(2, 1, 1, 1, 4599075939470750515)
  light1:SetEffectRotate(2, 0, 15)
  light1:SetEffectScale(2, 1, 4605741266919258849, 1, 1)
  light1:SetEffectPriority(3, "alpha", 4600877379321698714, 4600877379321698714)
  light1:SetEffectInitialColor(3, 1, 1, 1, 4599075939470750515)
  light1:SetEffectFinalColor(3, 1, 1, 1, 4599075939470750515)
  light1:SetEffectRotate(3, 15, -15)
  light1:SetEffectScale(3, 1, 1, 1, 1)
  light1:SetEffectPriority(4, "alpha", 4600877379321698714, 4600877379321698714)
  light1:SetEffectInitialColor(4, 1, 1, 1, 4599075939470750515)
  light1:SetEffectFinalColor(4, 1, 1, 1, 4593851763903000740)
  light1:SetEffectRotate(4, -15, 0)
  light1:SetEffectScale(4, 1, 1, 4605741266919258849, 1)
  light1:SetEffectPriority(5, "alpha", 4599075939470750515, 4599075939470750515)
  light1:SetEffectInitialColor(5, 1, 1, 1, 4593851763903000740)
  light1:SetEffectFinalColor(5, 1, 1, 1, 0)
  light1:SetEffectRotate(5, 0, 0)
  light1:SetEffectScale(5, 4605741266919258849, 1, 4605741266919258849, 1)
  light1:SetRepeatCount(1)
  local whiteDrawable = widget:CreateEffectDrawableByKey(TEXTURE_PATH.HUD_EXPEDITION_WAR_ALARM, "white", "overlay")
  whiteDrawable:AddAnchor("CENTER", widget, 0, 0)
  whiteDrawable:SetEffectPriority(1, "alpha", 4599075939470750515, 4599075939470750515)
  whiteDrawable:SetEffectInitialColor(1, 1, 1, 1, 0)
  whiteDrawable:SetEffectFinalColor(1, 1, 1, 1, 1)
  whiteDrawable:SetEffectPriority(2, "alpha", 4600877379321698714, 4600877379321698714)
  whiteDrawable:SetEffectInitialColor(2, 1, 1, 1, 1)
  whiteDrawable:SetEffectFinalColor(2, 1, 1, 1, 0)
  whiteDrawable:SetRepeatCount(1)
  light2:SetVisible(false)
  light1:SetVisible(false)
  whiteDrawable:SetVisible(false)
  widget:EnableHidingIsRemove(true)
  widget:SetStyle("expedition_war_alarm")
  local remainTime = widget:CreateChildWidget("label", "remainTime", 0, false)
  remainTime:SetAutoResize(true)
  remainTime:SetHeight(FONT_SIZE.SMALL)
  remainTime:AddAnchor("BOTTOM", widget, 2, 12)
  remainTime:SetText("")
  remainTime.style:SetShadow(true)
  remainTime.style:SetColorByKey("start_item")
  widget:SetAlphaAnimation(0, 1, 4599075939470750515, 4599075939470750515)
  widget.remainTime = 0
  local WidgetLeftClickFunc = function()
    X2Faction:RequestExpeditionWarKillScore()
  end
  ButtonOnClickHandler(widget, WidgetLeftClickFunc)
  local function OnHide()
    alert.expeditionWar = nil
    CheckAlertAnchor()
  end
  widget:SetHandler("OnHide", OnHide)
  local function OnEnterWidget()
    str = GetCommonText("in_expedition_war")
    SetTargetAnchorTooltip(str, "TOPRIGHT", widget, "BOTTOMLEFT", 5, -15)
  end
  widget:SetHandler("OnEnter", OnEnterWidget)
  function widget:StartEffect(isShow)
    if isShow then
      light2:SetVisible(true)
      light1:SetVisible(true)
      whiteDrawable:SetVisible(true)
      light2:SetStartEffect(true)
      light1:SetStartEffect(true)
      whiteDrawable:SetStartEffect(true)
      widget:SetStartAnimation(true, false)
    end
  end
  function widget:OnUpdateTime(dt)
    widget.remainTime = widget.remainTime - dt
    if widget.remainTime <= 0 then
      widget:SetRemainTime(0)
    end
    remainTime:SetText(FormatRemainTime(widget.remainTime))
  end
  local hudLayoutSet = GetLayoutSetHud()
  function widget:SetRemainTime(rt)
    widget.remainTime = rt
    if widget.remainTime == 0 then
      if widget:HasHandler("OnUpdate") == true then
        widget:ReleaseHandler("OnUpdate")
      end
      remainTime:SetText(hudLayoutSet.battleCloseString)
      widget:SetWaitTime(180000)
      return
    else
      if widget:HasHandler("OnUpdate") == true then
        widget:ReleaseHandler("OnUpdate")
      end
      widget:SetHandler("OnUpdate", widget.OnUpdateTime)
    end
    remainTime:SetText(FormatRemainTime(widget.remainTime))
  end
  function widget:OnUpdateWaitTime(dt)
    widget.waitTime = widget.waitTime - dt
    if widget.waitTime <= 0 then
      widget:SetWaitTime(0)
    end
  end
  function widget:SetWaitTime(rt)
    widget.waitTime = rt
    if widget.waitTime == 0 then
      if widget:HasHandler("OnUpdate") == true then
        widget:ReleaseHandler("OnUpdate")
      end
      CheckAlertAnchor()
      widget:Show(false)
    else
      if widget:HasHandler("OnUpdate") == true then
        widget:ReleaseHandler("OnUpdate")
      end
      widget:SetHandler("OnUpdate", widget.OnUpdateWaitTime)
    end
  end
  return widget
end
local function ShowExpeditionWarAlarm(isShow)
  if isShow and alert.expeditionWar == nil then
    alert.expeditionWar = CreateExpeditionWarAlarm("expeditionWar", alertManager)
  end
  if alert.expeditionWar ~= nil then
    alert.expeditionWar:Show(isShow)
  end
  if alert.expeditionWar ~= nil and isShow then
    alert.expeditionWar:StartEffect(isShow)
  end
  CheckAlertAnchor()
end
local function SetRemainTimeExpeditionWarAlarm(remainTime)
  if alert.expeditionWar == nil then
    return
  end
  if remainTime <= 0 then
    return
  end
  alert.expeditionWar:SetRemainTime(remainTime)
end
local function ExpeditionWarStateEvents(related, state)
  if related == false then
    return
  end
  if state == "start" or state == "ongoing" then
    ShowExpeditionWarAlarm(true)
    SetRemainTimeExpeditionWarAlarm(X2Faction:GetRemainTimeExpeditionWar() * 1000)
  else
    alert.expeditionWar:SetRemainTime(0)
  end
end
local function ExpeditionWarKillScoreEvent()
  SetRemainTimeExpeditionWarAlarm(X2Faction:GetRemainTimeExpeditionWar() * 1000)
end
UIParent:SetEventHandler("EXPEDITION_WAR_STATE", ExpeditionWarStateEvents)
UIParent:SetEventHandler("EXPEDITION_WAR_KILL_SCORE", ExpeditionWarKillScoreEvent)
local function CreateTowerDefAlert(id, parent, hudIconInfo)
  if hudIconInfo.hudIconPath == nil or string.len(hudIconInfo.hudIconPath) <= 0 then
    return nil
  elseif hudIconInfo.hudIconKey == nil or 0 >= string.len(hudIconInfo.hudIconKey) then
    return nil
  end
  local frame = UIParent:CreateWidget("emptywidget", id, parent)
  frame:Show(false)
  frame:EnableHidingIsRemove(true)
  local icon = frame:CreateDrawable(hudIconInfo.hudIconPath, hudIconInfo.hudIconKey, "background")
  frame:SetExtent(icon:GetWidth(), icon:GetHeight())
  icon:AddAnchor("CENTER", frame, 0, 0)
  frame.icon = icon
  local tooltip = frame:CreateChildWidget("label", "tooltip", 0, true)
  tooltip:AddAnchor("TOPLEFT", icon, "TOPLEFT", 0, 0)
  tooltip:AddAnchor("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 0, 0)
  tooltip.str = ""
  if hudIconInfo.hudIconTooltip ~= nil and 0 < string.len(hudIconInfo.hudIconTooltip) then
    tooltip.str = hudIconInfo.hudIconTooltip
    local OnEnter = function(self)
      SetTooltip(self.str, self)
    end
    tooltip:SetHandler("OnEnter", OnEnter)
  end
  frame.tooltip = tooltip
  local function OnHide()
    alert.towerDefAlarm = nil
    CheckAlertAnchor()
  end
  frame:SetHandler("OnHide", OnHide)
  frame.zoneGroupType = hudIconInfo.zoneGroupType
  function frame:UpdateInfo(info)
    if info == nil then
      return
    end
    if frame.zoneGroupType == info.zoneGroupType then
      return
    end
    frame.zoneGroupType = info.zoneGroupType
    if info.hudIconTooltip ~= nil and string.len(info.hudIconTooltip) > 0 then
      tooltip.str = info.hudIconTooltip
    end
    if info.hudIconPath == nil or 0 >= string.len(info.hudIconPath) then
      return
    elseif info.hudIconKey == nil or 0 >= string.len(info.hudIconKey) then
      return
    end
    frame.icon:SetTexture(info.hudIconPath)
    frame.icon:SetTextureInfo(info.hudIconKey)
    frame:SetExtent(frame.icon:GetWidth(), frame.icon:GetHeight())
  end
  return frame
end
function ShowTowerDefAlarmAlert(isShow, hudIconInfo)
  if alert.towerDefAlarm == nil and hudIconInfo ~= nil then
    alert.towerDefAlarm = CreateTowerDefAlert("towerDefAlarm", alertManager, hudIconInfo)
  end
  if alert.towerDefAlarm ~= nil then
    alert.towerDefAlarm:UpdateInfo(hudIconInfo)
    alert.towerDefAlarm:Show(isShow)
  end
  CheckAlertAnchor()
end
local function CreateSurveyFormAlert(id, parent)
  local widget = UIParent:CreateWidget("button", id, parent)
  widget:EnableHidingIsRemove(true)
  widget:SetStyle("survey_form_alarm")
  local tooltip = GetCommonText("survey_form_alarm_tooltip")
  local function OnEnterWidget()
    SetTargetAnchorTooltip(tooltip, "TOPRIGHT", widget, "BOTTOMLEFT", 5, -15)
  end
  widget:SetHandler("OnEnter", OnEnterWidget)
  local WidgetLeftClickFunc = function()
    ToggleSurveyForm()
  end
  ButtonOnClickHandler(widget, WidgetLeftClickFunc)
  local function OnHide()
    alert.surveyFormAlarm = nil
    CheckAlertAnchor()
  end
  widget:SetHandler("OnHide", OnHide)
  return widget
end
function ShowSurveyFormAlarmAlert(isShow)
  local featureSet = X2Player:GetFeatureSet()
  if not featureSet.surveyForm then
    return
  end
  if alert.surveyFormAlarm == nil and isShow == true then
    alert.surveyFormAlarm = CreateSurveyFormAlert("surveyFormAlarm", alertManager)
  end
  if alert.surveyFormAlarm ~= nil then
    alert.surveyFormAlarm:Show(isShow)
  end
  CheckAlertAnchor()
end
local function LeftLoading()
  if not X2BattleField:IsInInstantGame() and X2BattleField:IsApplyInstance() then
    ShowBattleFieldEntranceAlarm(true)
  end
  if X2Hero:IsElectionPeriod() then
    ShowHeroElectionAlert()
  end
  UpdateZonePermission()
  X2Team:GetRaidRecruitHud()
  ShowSurveyFormAlarmAlert(SurveyFormActived())
end
UIParent:SetEventHandler("ENTERED_WORLD", LeftLoading)
UIParent:SetEventHandler("LEFT_LOADING", LeftLoading)
