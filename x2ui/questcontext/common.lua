local MAX_COUNT = {ITEM = 5}
FOLER_ITEM_LIST_HEIGHT = 25
notifierLimit, todayNotifierLimit = X2Quest:GetQuestNotifierLimit()
function FillQuestMarker(parent, questType, targetWidget)
  local SetQuestMakerAnchor = function(my, target, myAnchor, targetAnchor, offsetX, offsetY)
    my:RemoveAllAnchors()
    my:AddAnchor(myAnchor, target, targetAnchor, offsetX, offsetY)
  end
  local showDailyMarker, dayInfo = X2Quest:IsDailyQuest(questType)
  local showWeeklyMarker, dayInfo = X2Quest:IsWeeklyQuest(questType)
  local questGrade = X2Quest:GetQuestContextGrade(questType)
  local repeatable = X2Quest:IsRepeatableQuest(questType)
  local offX = 0
  local offY = -18
  local targetAnchor = "TOPRIGHT"
  local myAnchor = "TOPRIGHT"
  if parent.markerOffy ~= nil then
    offY = offY + parent.markerOffy
  end
  if parent.periodMarker ~= nil then
    parent.periodMarker:SetPeriodQuestMarker(showDailyMarker, showWeeklyMarker, dayInfo)
  end
  if parent.gradeMarker ~= nil then
    parent.gradeMarker:Show(VisibleQuestGrade(questGrade))
  end
  if parent.repeatableMarker ~= nil then
    parent.repeatableMarker:Show(repeatable)
  end
  if repeatable and parent.repeatableMarker ~= nil then
    SetQuestMakerAnchor(parent.repeatableMarker, targetWidget, myAnchor, targetAnchor, offX, offY)
    targetWidget = parent.repeatableMarker
    targetAnchor = "BOTTOMLEFT"
    myAnchor = "BOTTOMRIGHT"
    offX = 8
    offY = 2
  end
  if VisibleQuestGrade(questGrade) and parent.gradeMarker ~= nil then
    SetQuestMakerAnchor(parent.gradeMarker, targetWidget, myAnchor, targetAnchor, offX, offY)
    parent.gradeMarker:SetQuestGrade(questGrade)
    targetWidget = parent.gradeMarker
    targetAnchor = "BOTTOMLEFT"
    myAnchor = "BOTTOMRIGHT"
    offX = 3
    offY = 0
  end
  if (showDailyMarker or showWeeklyMarker) and parent.periodMarker ~= nil then
    SetQuestMakerAnchor(parent.periodMarker, targetWidget, myAnchor, targetAnchor, offX, offY)
  end
end
local GetDefaultRewardInfo = function(questType)
  local info = {
    exp = X2Quest:GetQuestContextRewardExp(questType),
    money = X2Quest:GetQuestContextRewardCopper(questType),
    aaPoint = X2Quest:GetQuestContextRewardAAPoint(questType),
    expeditionExp = X2Quest:RewardExpeditionExp(questType),
    familyExp = X2Quest:RewardFamilyExp(questType),
    laborPower = X2Quest:RewardLaborPower(questType),
    localLaborPower = X2Quest:RewardLocalLaborPower(questType),
    honorPoint = X2Quest:RewardHonorPoint(questType),
    disHonorPoint = X2Quest:RewardCrimePoint(questType),
    livingPoint = X2Quest:RewardLivingPoint(questType),
    contributionPoint = X2Quest:RewardContributionPoint(questType),
    leadershipPoint = X2Quest:RewardLeadershipPoint(questType),
    residentZone = 0,
    residentPoint = 0,
    appellationInfo = X2Quest:GetQuestContextRewardAppellation(questType),
    itemCount = X2Quest:GetQuestContextRewardItemAllCount(questType),
    actability = X2Quest:RewardActability(questType),
    archePassPoint = X2Quest:RewardArchePassPoint(questType)
  }
  info.residentZone, info.residentPoint = X2Quest:RewardResidentPoint(questType)
  if info.exp == "0" then
    info.exp = nil
  end
  if info.money == "" or info.money == "0" then
    info.money = nil
  end
  if info.aaPoint == 0 then
    info.aaPoint = nil
  end
  if info.itemCount == 0 then
    info.itemCount = nil
  end
  local isInfoNil = true
  for k, v in pairs(info) do
    if v ~= nil then
      isInfoNil = false
      break
    end
  end
  if isInfoNil == true then
    return nil
  else
    return info
  end
end
local CheckInvalidValue = function(value)
  if value == nil then
    return true
  elseif type(value) == "string" then
    return value == "" or value == "0"
  elseif value == 0 then
    return true
  end
  return false
end
function GetValidDefaultRewardInfo(questType)
  local infos = GetDefaultRewardInfo(questType)
  if infos == nil then
    return nil
  end
  local rewardInfos = {}
  local addCnt = 1
  if CheckInvalidValue(infos.exp) == false then
    local valueInfo = {
      type = "Exp",
      value = infos.exp
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.money) == false then
    local valueInfo = {
      type = "Money",
      value = infos.money
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.aaPoint) == false then
    local valueInfo = {
      type = "AAPoint",
      value = infos.aaPoint
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.expeditionExp) == false then
    local valueInfo = {
      type = "ExpeditionExp",
      value = infos.expeditionExp
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.familyExp) == false then
    local valueInfo = {
      type = "FamliyExp",
      value = infos.familyExp
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.laborPower) == false then
    local valueInfo = {
      type = "LaborPower",
      value = tostring(infos.laborPower)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.localLaborPower) == false then
    local valueInfo = {
      type = "LocalLaborPower",
      value = tostring(infos.localLaborPower)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.honorPoint) == false then
    local valueInfo = {
      type = "HonorPoint",
      value = tostring(infos.honorPoint)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.disHonorPoint) == false then
    local valueInfo = {
      type = "DisHonorPoint",
      value = tostring(infos.disHonorPoint)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.livingPoint) == false then
    local valueInfo = {
      type = "LivingPoint",
      value = tostring(infos.livingPoint)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.contributionPoint) == false then
    local valueInfo = {
      type = "ContributionPoint",
      value = tostring(infos.contributionPoint)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.leadershipPoint) == false then
    local valueInfo = {
      type = "LeadershipPoint",
      value = tostring(infos.leadershipPoint)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.residentZone) == false then
    local valueInfo = {
      type = "ResidentPoint",
      residentZone = X2Dominion:GetZoneGroupName(infos.residentZone),
      value = tostring(infos.residentPoint)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if infos.appellationInfo ~= nil then
    local valueInfo = {
      type = "Appellation",
      appellationInfo = infos.appellationInfo,
      value = infos.appellationInfo[APPELLATION_INFO.NAME]
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if infos.actability ~= nil and CheckInvalidValue(infos.actability.point) == false then
    local valueInfo = {
      type = "RewardActability",
      name = infos.actability.name,
      value = tostring(infos.actability.point)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  if CheckInvalidValue(infos.archePassPoint) == false then
    local valueInfo = {
      type = "ArchePassPoint",
      value = tostring(infos.archePassPoint)
    }
    rewardInfos[addCnt] = valueInfo
    addCnt = addCnt + 1
  end
  return rewardInfos
end
local blueHexColor = F_COLOR.GetColor("blue", true)
local function GetQuestRewardTextBodyColor(type, cinemaView)
  local bodyColor = blueHexColor
  if type ~= nil and cinemaView ~= nil and cinemaView == true then
    bodyColor = F_COLOR.GetColor("skyblue", true)
  end
  if type == "AAPoint" then
    bodyColor = F_COLOR.GetColor("deep_orange", true)
  end
  return bodyColor
end
local function GetQuestRewardValueString(valueInfo, cinemaView)
  if valueInfo == nil or valueInfo.type == nil or valueInfo.value == nil then
    return GetCommonText("invalid_sextant")
  end
  local fontColor = GetQuestRewardTextBodyColor(valueInfo.type, cinemaView)
  local strSpace = " "
  if cinemaView ~= nil and cinemaView == true then
    strSpace = "  "
  end
  if valueInfo.type == "Exp" then
    return string.format("%s%s%s|,%s;", GetUIText(COMMON_TEXT, "exp"), strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "LaborPower" then
    return string.format("%s%s%s|,%s;", locale.attribute("labor_power"), strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "LocalLaborPower" then
    return string.format("%s%s%s|,%s;", GetUIText(COMMON_TEXT, "local_labor_power"), strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "Money" then
    return string.format("%s%s%s%s", locale.questContext.rewardMoney, strSpace, fontColor, F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, valueInfo.value))
  end
  if valueInfo.type == "AAPoint" then
    return string.format("%s%s%s%s", locale.questContext.rewardAAPoint, strSpace, fontColor, F_MONEY:GetCostStringByCurrency(CURRENCY_AA_POINT, valueInfo.value))
  end
  if valueInfo.type == "ExpeditionExp" then
    return string.format("%s%s%s|,%s;", GetUIText(COMMON_TEXT, "expedition_exp"), strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "FamliyExp" then
    return string.format("%s%s%s|,%s;", GetUIText(COMMON_TEXT, "family_exp"), strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "HonorPoint" then
    return string.format("%s%s%s|h%s;", GetUIText(COMMON_TEXT, "honor_point"), strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "DisHonorPoint" then
    return string.format("%s%s%s|d%s;", locale.money.dishonor, strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "LivingPoint" then
    return string.format("%s%s%s%s", locale.questContext.livingPoint, strSpace, fontColor, F_MONEY:GetCostStringByCurrency(CURRENCY_LIVING_POINT, valueInfo.value))
  end
  if valueInfo.type == "ContributionPoint" then
    return string.format("%s%s%s|w%s", locale.money.contribution_point, strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "LeadershipPoint" then
    return string.format("%s%s%s|sd%s;", questLocale:GetLeaderShipPointText(), strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "ResidentPoint" then
    if valueInfo.residentZone == nil then
      return GetCommonText("invalid_sextant")
    else
      return string.format("%s%s%s%s", GetCommonText("resident_zone_point", valueInfo.residentZone), strSpace, fontColor, valueInfo.value)
    end
  end
  if valueInfo.type == "Appellation" then
    return string.format("%s%s%s%s", locale.appellation.title, strSpace, fontColor, valueInfo.value)
  end
  if valueInfo.type == "RewardActability" then
    if valueInfo.name == nil then
      return GetCommonText("invalid_sextant")
    else
      return string.format("%s%s%s%s", questLocale:GetActabilityText(valueInfo.name, GetUIText(COMMON_TEXT, "actability_in_quest_journal")), strSpace, fontColor, valueInfo.value)
    end
  end
  if valueInfo.type == "ArchePassPoint" then
    return string.format("%s%s%s|,%s;", GetCommonText("arche_pass_point"), strSpace, fontColor, valueInfo.value)
  end
end
local CreateAppellationBuffIcon = function(id, parent)
  local buff = CreateIconButton(id, parent, "buff")
  buff:AddAnchor("LEFT", parent, "RIGHT", 0, 0)
  return buff
end
function CreateQuestRewardLabelWidget(id, parent, isAllClearType, textColorKey)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  if textColorKey ~= nil then
    widget.style:SetColorByKey(textColorKey)
  else
    widget.style:SetColorByKey("default")
  end
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    if self.isAllClear == true then
      self:RemoveAllAnchors()
    end
    if self.buff ~= nil then
      self.buff:Show(false)
    end
  end
  function widget:UpdateValue(valueInfo, cinemaView)
    if valueInfo == nil or CheckInvalidValue(valueInfo.value) == true then
      self:ClearValue()
      return
    end
    local str = GetQuestRewardValueString(valueInfo, cinemaView)
    if str == nil then
      self:ClearValue()
      return
    end
    self:SetText(str)
    if valueInfo.appellationInfo ~= nil then
      local buffInfo = valueInfo.appellationInfo[APPELLATION_INFO.BUFF_INFO]
      if buffInfo ~= nil then
        self:SetExtent(self:GetLongestLineWidth() + 5, self:GetTextHeight())
        if self.buff == nil then
          self.buff = CreateAppellationBuffIcon("buff", self)
        end
        self.buff:Show(true)
        self.buff:SetInfo(buffInfo)
      elseif self.buff ~= nil then
        self.buff:Show(false)
      end
    else
      self:SetHeight(self:GetTextHeight())
      if self.buff ~= nil then
        self.buff:Show(false)
      end
    end
    self:Show(true)
  end
  widget.buff = nil
  widget.isAllClear = true
  if isAllClearType ~= nil then
    widget.isAllClear = isAllClearType
  end
  return widget
end
function ResetEmptyWidgetListScroll(scrollWnd, emptyWidget)
  local _, height = scrollWnd:GetExtent()
  local y = emptyWidget:GetHeight()
  local totalHeight = y - height
  scrollWnd:SetMinMaxValues(0, totalHeight)
end
function CreatePeriodQuestMarker(parent)
  local widget = parent:CreateChildWidget("emptywidget", "periodMarker", 0, true)
  local drawable = widget:CreateDrawable(TEXTURE_PATH.QUEST_NOTIFIER, "daily", "background")
  widget:SetExtent(drawable:GetExtent())
  F_LAYOUT.AttachAnchor(drawable, widget)
  widget.drawable = drawable
  function widget:SetPeriodQuestMarker(isDaily, isWeekly, dayInfo)
    if not isDaily and not isWeekly then
      self:Show(false)
      return
    end
    local coords = {
      "sunday",
      "monday",
      "tuesday",
      "wednesday",
      "thursday",
      "friday",
      "saturday"
    }
    local tip = {
      GetCommonText("sunday"),
      GetCommonText("monday"),
      GetCommonText("tuesday"),
      GetCommonText("wednesday"),
      GetCommonText("thursday"),
      GetCommonText("friday"),
      GetCommonText("saturday")
    }
    local tooltip, iconKey
    if dayInfo == DOW_INVALID then
      if isDaily then
        iconKey = "daily"
        tooltip = GetUIText(QUEST_TEXT, "daily_quest_message")
      elseif isWeekly then
        iconKey = "weekly"
        tooltip = GetUIText(QUEST_TEXT, "weekly_quest_message")
      end
    else
      iconKey = coords[dayInfo]
      tooltip = X2Locale:LocalizeUiText(COMMON_TEXT, "day_quest_tip", tostring(tip[dayInfo]))
    end
    self.drawable:SetTextureInfo(iconKey)
    self:SetExtent(self.drawable:GetWidth(), self.drawable:GetHeight())
    local function OnEnter(self)
      SetTooltip(tooltip, self)
    end
    self:SetHandler("OnEnter", OnEnter)
    self:Show(true)
  end
  return widget
end
function CreateRepeatableQuestMarker(parent)
  local widget = parent:CreateChildWidget("emptywidget", "repeatableMarker", 0, true)
  local drawable = widget:CreateDrawable(TEXTURE_PATH.QUEST_NOTIFIER, "repeat", "background")
  drawable:AddAnchor("CENTER", widget, 0, 0)
  widget.drawable = drawable
  widget:SetExtent(drawable:GetExtent())
  local OnEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "repeatable_quest_tip"), self)
  end
  widget:SetHandler("OnEnter", OnEnter)
  return widget
end
function VisibleQuestGrade(grade)
  if grade == "elite" or grade == "boss_c" or grade == "boss_b" or grade == "boss_a" or grade == "boss_s" then
    return true
  end
  return false
end
local function CreateQuestRewardExpDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(expValue)
    if expValue == "0" or expValue == nil then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|,%s;", GetUIText(COMMON_TEXT, "exp"), blueHexColor, tostring(expValue))
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardLaborPowerDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(laborPower)
    if laborPower == 0 or laborPower == nil then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|,%s;", locale.attribute("labor_power"), blueHexColor, tostring(laborPower))
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardLocalLaborPowerDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(localLaborPower)
    if localLaborPower == 0 or localLaborPower == nil then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|,%s;", GetUIText(COMMON_TEXT, "local_labor_power"), blueHexColor, tostring(localLaborPower))
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardMoneyDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetAlign(ALIGN_LEFT)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(money)
    if money == "" or money == "0" or money == nil then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s%s", locale.questContext.rewardMoney, blueHexColor, F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, money))
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local CreateQuestRewardAAPointDisplay = function(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(aaPoint)
    if aaPoint == nil or aaPoint == 0 then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|p%d;", locale.questContext.rewardAAPoint, F_COLOR.GetColor("deep_orange", true), aaPoint)
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardExpeditionExpDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(expValue)
    if expValue == "0" or expValue == nil then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|,%s;", GetUIText(COMMON_TEXT, "expedition_exp"), blueHexColor, tostring(expValue))
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardFamliyExpDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(expValue)
    if expValue == "0" or expValue == nil then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|,%s;", GetUIText(COMMON_TEXT, "family_exp"), blueHexColor, tostring(expValue))
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardHonorPointDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(honorValue)
    if honorValue == nil or honorValue == 0 then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|h%d;", GetUIText(COMMON_TEXT, "honor_point"), blueHexColor, honorValue)
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardDisHonorPointDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(dishonorPoint)
    if dishonorPoint == nil or dishonorPoint == 0 then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|d%d;", locale.money.dishonor, blueHexColor, dishonorPoint)
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardLivingPointDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(livingPoint)
    if livingPoint == nil or livingPoint == 0 then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s%s", locale.questContext.livingPoint, blueHexColor, F_MONEY:GetCostStringByCurrency(CURRENCY_LIVING_POINT, livingPoint))
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardContributionPointDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(contributionPoint)
    if contributionPoint == nil or contributionPoint == 0 then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|w%d", locale.money.contribution_point, blueHexColor, contributionPoint)
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardLeadershipPointDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(leadershipVale)
    if leadershipVale == nil or leadershipVale == 0 then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|sd%d;", questLocale:GetLeaderShipPointText(), blueHexColor, leadershipVale)
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardResidentPointDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(residentZone, residentPoint)
    if residentZone == nil or residentZone == 0 then
      self:ClearValue()
      return
    end
    local zoneName = X2Dominion:GetZoneGroupName(residentZone)
    local str = string.format("%s %s%d", GetCommonText("resident_zone_point", zoneName), blueHexColor, residentPoint)
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestAppellationDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  local buff = CreateIconButton("buff", widget, "buff")
  buff:AddAnchor("LEFT", widget, "RIGHT", 0, 0)
  widget.buff = buff
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
    self.buff:Show(false)
  end
  function widget:UpdateValue(appellationInfo)
    if appellationInfo == nil then
      self:ClearValue()
      return
    end
    if appellationInfo[APPELLATION_INFO.NAME] ~= nil then
      local str = string.format("%s %s%s", locale.appellation.title, blueHexColor, appellationInfo[APPELLATION_INFO.NAME])
      self:SetText(str)
    end
    self:SetWidth(275)
    self:SetExtent(self:GetLongestLineWidth() + 5, self:GetTextHeight())
    self:Show(true)
    local buffInfo = appellationInfo[APPELLATION_INFO.BUFF_INFO]
    if buffInfo == nil then
      self.buff:Show(false)
      return
    end
    self.buff:Show(true)
    self.buff:SetInfo(buffInfo)
  end
  return widget
end
local function CreateQuestRewardActabilityDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(actability)
    if actability == nil or actability.point == 0 then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s%d", questLocale:GetActabilityText(actability.name, GetUIText(COMMON_TEXT, "actability_in_quest_journal")), blueHexColor, actability.point)
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local function CreateQuestRewardArchePassPointDisplay(id, parent)
  local widget = UIParent:CreateWidget("textbox", id, parent)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  function widget:ClearValue()
    self:Show(false)
    self:SetText("")
    self:RemoveAllAnchors()
  end
  function widget:UpdateValue(archePassPoint)
    if archePassPoint == 0 or archePassPoint == nil then
      self:ClearValue()
      return
    end
    local str = string.format("%s %s|,%s;", GetCommonText("arche_pass_point"), blueHexColor, tostring(archePassPoint))
    self:SetText(str)
    self:SetHeight(self:GetTextHeight())
    self:Show(true)
  end
  return widget
end
local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local CreateQuestJournalTitle = function(wnd)
  local title = wnd:CreateChildWidget("label", "title", 0, true)
  title:SetHeight(FONT_SIZE.LARGE)
  title.style:SetEllipsis(true)
  title.style:SetFont(FONT_PATH.SUB, FONT_SIZE.LARGE)
  title.style:SetColorByKey("high_title")
  title.markerOffy = 0
  local gradeMarker = W_ICON.CreateQuestGradeMarker(title)
  local periodMarker = CreatePeriodQuestMarker(title)
  local repeatableMarker = CreateRepeatableQuestMarker(title)
  repeatableMarker:Show(false)
  function title:SetAnchor(targetAnchor, offx, offy)
    if targetAnchor == nil then
      self:Show(false)
      return
    end
    if offx == nil then
      offx = 10
    end
    if offy == nil then
      offy = 10
    end
    self:RemoveAllAnchors()
    self:AddAnchor("TOPLEFT", targetAnchor, offx, offy)
    self:AddAnchor("TOPRIGHT", targetAnchor, -offx, offy)
    self.markerOffy = -10
    F_TEXT.ApplyAutoEllipsisTooltipText(title)
  end
  return title
end
function SetViewOfQuestJournal(id, parent, journalType)
  local frame = UIParent:CreateWidget("emptywidget", id, parent)
  frame.title = CreateQuestJournalTitle(frame)
  local scrollWnd = CreateScrollWindow(frame, "scrollWnd", 0)
  scrollWnd:AddAnchor("TOPLEFT", frame, 20, 0)
  scrollWnd:AddAnchor("BOTTOMRIGHT", frame, -10, 0)
  frame.scrollWnd = scrollWnd
  local width = scrollWnd:GetWidth() - scrollWnd.scroll.vs:GetWidth() - sideMargin / 2
  local width_2 = scrollWnd:GetWidth() - scrollWnd.scroll.vs:GetWidth() - sideMargin
  local summary = scrollWnd.content:CreateChildWidget("textbox", "summary", 0, true)
  summary:Show(false)
  summary:SetExtent(width, FONT_SIZE.MIDDLE)
  summary.style:SetSnap(true)
  summary.style:SetAlign(ALIGN_TOP_LEFT)
  summary.style:SetColorByKey("middle_title")
  local function GetRelateButton()
    if frame.GetRelateButton == nil then
      return
    end
    return frame.GetRelateButton()
  end
  local function GetAffectedButton()
    if frame.GetAffectedButton == nil then
      return
    end
    return frame.GetAffectedButton()
  end
  if journalType == "questList" then
    local function CreateObjectiveFrame(id, parent)
      local objFrame = UIParent:CreateWidget("emptywidget", id, parent)
      local SettingObjective = function(widget)
        widget.style:SetSnap(true)
        widget.style:SetAlign(ALIGN_LEFT)
        widget.style:SetColorByKey("default")
      end
      local objDesc = objFrame:CreateChildWidget("textbox", "objDesc", 0, true)
      objDesc:AddAnchor("TOPLEFT", objFrame, 0, 0)
      SettingObjective(objDesc)
      for i = 1, MAX_QUEST_OBJECTIVE do
        local objective = objFrame:CreateChildWidget("textbox", "objective", i, true)
        SettingObjective(objective)
        if i ~= 1 then
          objective:AddAnchor("TOPLEFT", objFrame.objective[i - 1], "BOTTOMLEFT", 0, sideMargin / 4)
        end
      end
      function objFrame:SetFrameWidth(width)
        self:SetWidth(width)
        local width_2 = width - sideMargin / 2
        self.objDesc:SetWidth(width)
        for i = 1, MAX_QUEST_OBJECTIVE do
          self.objective[i]:SetWidth(width_2)
        end
      end
      function objFrame:FillObjective(questType)
        local idx = IndexFromQuestType(questType)
        local objSize = X2Quest:GetQuestJournalObjectiveCount(idx)
        local bMainQuest = X2Quest:IsMainQuest(questType) or X2Quest:IsSagaQuest(questType)
        local bStatus = X2Quest:GetActiveQuestListStatusByType(questType)
        local bNotStartedMsg = false
        if bMainQuest == true and bStatus == 0 then
          bNotStartedMsg = true
        end
        if objSize == 0 then
          if bNotStartedMsg == false then
            self:Show(false)
            return
          else
            objSize = 1
          end
        end
        local height = 0
        local function SetObjDesc(str)
          if str == "" or str == nil then
            objDesc:Show(false)
            return
          end
          objDesc:SetText(str)
          objDesc:SetHeight(objDesc:GetTextHeight())
          objDesc:Show(true)
          height = height + objDesc:GetTextHeight()
        end
        self.objDesc:Show(false)
        for i = 1, MAX_QUEST_OBJECTIVE do
          self.objective[i]:Show(false)
        end
        local descStr = ""
        if X2Quest:IsSelectiveQuest(questType) and not IsCompleteQuest(questType) then
          descStr = string.format("- %s", locale.questContext.selectiveObj)
        elseif X2Quest:NowIsAggroComponent(questType) then
          descStr = string.format("- %s", locale.questContext.aggroObj)
        elseif X2Quest:IsScoreQuest(questType) and not IsCompleteQuest(questType) then
          local scoreObjStr = X2Quest:GetScoreQuestObjective(questType)
          if scoreObjStr ~= nil then
            local cnt = X2Quest:GetScoreQuestCurrentScore(questType)
            local maxCnt = X2Quest:GetScoreQuestDoneScore(questType)
            descStr = string.format([[
- %s
- %s %s]], scoreObjStr, locale.questContext.scoreCount, F_TEXT.SetSlashFormat(cnt, maxCnt))
          end
        elseif X2Quest:IsGroupQuest(questType) and not IsCompleteQuest(questType) then
          descStr = string.format("- %s", locale.questContext.groupObj)
        end
        if bNotStartedMsg == false then
          SetObjDesc(descStr)
        end
        local objTexts = {}
        for j = 1, objSize do
          if bNotStartedMsg == true then
            local strbase = X2Locale:LocalizeUiText(QUEST_TEXT, "tabText_start_notify")
            local acceptname = X2Quest:GetQuestAcceptName(questType)
            local zonename = X2Quest:GetQuestAcceptZoneName(questType)
            if acceptname ~= nil and zonename ~= nil then
              objTexts[j] = string.format(strbase, zonename, acceptname)
              break
            end
          end
          local obj = X2Quest:GetActiveQuestObjectiveText(questType, j)
          if obj == false then
            break
          end
          objTexts[j] = obj
        end
        for k = 1, #objTexts do
          local objective = self.objective[k]
          local str = objTexts[k]
          if X2Quest:IsGroupQuest(questType) and not IsCompleteQuest(questType) then
            str = string.format("[%s] %s", str, locale.questContext.questComplete)
          end
          objective:SetText(str)
          objective:Show(true)
          objective:SetHeight(objective:GetTextHeight())
          height = height + objective:GetTextHeight()
          if k ~= #objTexts then
            height = height + sideMargin / 4
          end
          if k == 1 then
            if objDesc:IsVisible() then
              objective:AddAnchor("TOPLEFT", objDesc, "BOTTOMLEFT", sideMargin / 2, sideMargin / 3)
              height = height + sideMargin / 3
            else
              objective:AddAnchor("TOPLEFT", self, sideMargin / 2, 0)
            end
          end
        end
        if height == 0 then
          self:Show(false)
          return
        end
        self:Show(true)
        self:SetHeight(height)
      end
      return objFrame
    end
    local objFrame = CreateObjectiveFrame("objFrame", scrollWnd.content)
    scrollWnd.content.objFrame = objFrame
    local status = scrollWnd.content:CreateChildWidget("textbox", "status", 0, true)
    status:Show(false)
    status:SetHeight(FONT_SIZE.MIDDLE)
    status.style:SetAlign(ALIGN_TOP_LEFT)
    status.style:SetSnap(true)
    status.style:SetColorByKey("blue")
    local function CreateQuestBubbleFrame(id, parent)
      local frame = UIParent:CreateWidget("gametooltip", id, parent)
      frame:SetAutoWordwrap(true)
      frame.style:SetSnap(true)
      frame.style:SetColorByKey("default")
      local bg = CreateContentBackground(frame, "TYPE11", "bg_02")
      bg:AddAnchor("TOPLEFT", frame, -10, -10)
      bg:AddAnchor("BOTTOMRIGHT", frame, 10, 10)
      local middleTitleHexColor = F_COLOR.GetColor("middle_title", true)
      function frame:FillQuestBubble(questType)
        local acceptBubbles = X2Quest:AcceptBubbleText(questType)
        local progressBubbles = X2Quest:ProgressBubbleText(questType)
        local readyBubbles = X2Quest:ReadyBubbleText(questType)
        if acceptBubbles == nil or #acceptBubbles == 0 then
          self:ClearLines()
          self:Show(false)
          return
        end
        self:ClearLines()
        local DecoSystemChatBubble = function(str)
          return string.format(localeView.questContextList.systemChatBubbleDecoFormat, str)
        end
        local RemovedGestureText = function(str)
          return string.gsub(str, "/(%w+) ", "")
        end
        local height = 0
        for i = 1, #acceptBubbles do
          local speech = acceptBubbles[i]
          if speech.kind == CBK_SYSTEM then
            speech.text = DecoSystemChatBubble(speech.text)
          elseif acceptBubbles[i - 1] == nil or acceptBubbles[i - 1].who ~= speech.who then
            local str = string.format("%s%s", middleTitleHexColor, speech.who)
            local index = self:AddLine(str, FONT_PATH.DEFAULT, FONT_SIZE.LARGE, "left", ALIGN_LEFT, 0)
            if i ~= 1 then
              self:AttachUpperSpaceLine(index, sideMargin / 3)
            end
            self:AttachLowerSpaceLine(index, 3)
          end
          local index = self:AddLine(RemovedGestureText(speech.text), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, sideMargin / 2)
          self:AttachLowerSpaceLine(index, sideMargin / 3)
        end
        local bMainQuest = X2Quest:IsMainQuest(questType)
        local bCompleted = X2Quest:IsCompleted(questType)
        if bMainQuest == true and bCompleted == true then
          if progressBubbles ~= nil and #progressBubbles ~= 0 then
            for i = 1, #progressBubbles do
              local speech = progressBubbles[i]
              if speech.kind == CBK_SYSTEM then
                speech.text = DecoSystemChatBubble(speech.text)
              elseif progressBubbles[i - 1] == nil or progressBubbles[i - 1].who ~= speech.who then
                local str = string.format("%s%s", middleTitleHexColor, speech.who)
                local index = self:AddLine(str, FONT_PATH.DEFAULT, FONT_SIZE.LARGE, "left", ALIGN_LEFT, 0)
                if i ~= 1 then
                  self:AttachUpperSpaceLine(index, sideMargin / 3)
                end
                self:AttachLowerSpaceLine(index, 3)
              end
              local index = self:AddLine(RemovedGestureText(speech.text), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, sideMargin / 2)
              self:AttachLowerSpaceLine(index, sideMargin / 3)
            end
          end
          if readyBubbles ~= nil and #readyBubbles ~= 0 then
            for i = 1, #readyBubbles do
              local speech = readyBubbles[i]
              if speech.kind == CBK_SYSTEM then
                speech.text = DecoSystemChatBubble(speech.text)
              elseif readyBubbles[i - 1] == nil or readyBubbles[i - 1].who ~= speech.who then
                local str = string.format("%s%s", middleTitleHexColor, speech.who)
                local index = self:AddLine(str, FONT_PATH.DEFAULT, FONT_SIZE.LARGE, "left", ALIGN_LEFT, 0)
                if i ~= 1 then
                  self:AttachUpperSpaceLine(index, sideMargin / 3)
                end
                self:AttachLowerSpaceLine(index, 3)
              end
              local index = self:AddLine(RemovedGestureText(speech.text), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, sideMargin / 2)
              self:AttachLowerSpaceLine(index, sideMargin / 3)
            end
          end
        end
        frame:Show(true)
      end
      return frame
    end
    local questBubbleFrame = CreateQuestBubbleFrame("questBubbleFrame", scrollWnd.content)
    scrollWnd.content.questBubbleFrame = questBubbleFrame
  end
  local function CreateDefaultRewardFrame(id, parent)
    local frame = UIParent:CreateWidget("emptywidget", id, parent)
    local title = frame:CreateChildWidget("label", "title", 0, true)
    title:Show(false)
    title:SetHeight(FONT_SIZE.LARGE)
    title:SetAutoResize(true)
    title:SetText(locale.questContext.compensation)
    title.style:SetFontSize(FONT_SIZE.LARGE)
    title:AddAnchor("TOPLEFT", frame, 0, 0)
    title.style:SetColorByKey("middle_title")
    local rewardExp = CreateQuestRewardExpDisplay("rewardExp", frame)
    rewardExp:Show(false)
    frame.rewardExp = rewardExp
    local rewardMoney = CreateQuestRewardMoneyDisplay("rewardMoney", frame)
    rewardMoney:Show(false)
    frame.rewardMoney = rewardMoney
    local rewardAAPoint = CreateQuestRewardAAPointDisplay("rewardAAPoint", frame)
    rewardAAPoint:Show(false)
    frame.rewardAAPoint = rewardAAPoint
    local rewardExpeditionExp = CreateQuestRewardExpeditionExpDisplay("rewardExpeditionExp", frame)
    rewardExpeditionExp:Show(false)
    frame.rewardExpeditionExp = rewardExpeditionExp
    local rewardFamilyExp = CreateQuestRewardFamliyExpDisplay("rewardFamilyExp", frame)
    rewardFamilyExp:Show(false)
    frame.rewardFamilyExp = rewardFamilyExp
    local rewardLaborPower = CreateQuestRewardLaborPowerDisplay("rewardLaborPower", frame)
    rewardLaborPower:Show(false)
    frame.rewardLaborPower = rewardLaborPower
    local rewardLocalLaborPower = CreateQuestRewardLocalLaborPowerDisplay("rewardLocalLaborPower", frame)
    rewardLocalLaborPower:Show(false)
    frame.rewardLocalLaborPower = rewardLocalLaborPower
    local rewardHonorPoint = CreateQuestRewardHonorPointDisplay("rewardHonorPoint", frame)
    rewardHonorPoint:Show(false)
    frame.rewardHonorPoint = rewardHonorPoint
    local rewardDisHonorPoint = CreateQuestRewardDisHonorPointDisplay("rewardDisHonorPoint", frame)
    rewardDisHonorPoint:Show(false)
    frame.rewardDisHonorPoint = rewardDisHonorPoint
    local rewardLivingPoint = CreateQuestRewardLivingPointDisplay("rewardLivingPoint", frame)
    rewardLivingPoint:Show(false)
    frame.rewardLivingPoint = rewardLivingPoint
    local rewardContributionPoint = CreateQuestRewardContributionPointDisplay("rewardContributionPoint", frame)
    rewardContributionPoint:Show(false)
    frame.rewardContributionPoint = rewardContributionPoint
    local rewardLeadershipPoint = CreateQuestRewardLeadershipPointDisplay("rewardLeadershipPoint", frame)
    rewardLeadershipPoint:Show(false)
    frame.rewardLeadershipPoint = rewardLeadershipPoint
    local rewardResidentPoint = CreateQuestRewardResidentPointDisplay("rewardResidentPoint", frame)
    rewardResidentPoint:Show(false)
    frame.rewardResidentPoint = rewardResidentPoint
    local rewardAppellation = CreateQuestAppellationDisplay("rewardAppellation", frame)
    rewardAppellation:Show(false)
    frame.rewardAppellation = rewardAppellation
    local rewardActability = CreateQuestRewardActabilityDisplay("rewardActability", frame)
    rewardActability:Show(false)
    frame.rewardActability = rewardActability
    local rewardArchePassPoint = CreateQuestRewardArchePassPointDisplay("rewardArchePassPoint", frame)
    rewardArchePassPoint:Show(false)
    frame.rewardArchePassPoint = rewardArchePassPoint
    local rewardItemFrame = frame:CreateChildWidget("emptywidget", "rewardItemFrame", 0, true)
    rewardItemFrame:Show(false)
    rewardItemFrame.itemName = {}
    local inset = ICON_SIZE.DEFAULT + 5
    for i = 1, MAX_COUNT.ITEM do
      W_ETC.CreateRewardItem("itemName", rewardItemFrame, i, journalType == "hidden")
      rewardItemFrame.itemName[i]:AddAnchor("TOPLEFT", rewardItemFrame, 0, (i - 1) * inset)
    end
    function frame:SetFrameWidth(width)
      self:SetWidth(width)
      local width_2 = width - sideMargin / 2
      self.rewardExp:SetWidth(width_2)
      self.rewardMoney:SetWidth(width_2)
      self.rewardAAPoint:SetWidth(width_2)
      self.rewardExpeditionExp:SetWidth(width_2)
      self.rewardFamilyExp:SetWidth(width_2)
      self.rewardLaborPower:SetWidth(width_2)
      self.rewardLocalLaborPower:SetWidth(width_2)
      self.rewardHonorPoint:SetWidth(width_2)
      self.rewardDisHonorPoint:SetWidth(width_2)
      self.rewardLivingPoint:SetWidth(width_2)
      self.rewardContributionPoint:SetWidth(width_2)
      self.rewardLeadershipPoint:SetWidth(width_2)
      self.rewardResidentPoint:SetWidth(width_2)
      self.rewardItemFrame:SetWidth(width_2)
      self.rewardActability:SetWidth(width_2)
      self.rewardArchePassPoint:SetWidth(width_2)
    end
    function frame:FillItem(questType)
      local count = X2Quest:GetQuestContextRewardItemAllCount(questType)
      if count == nil or count == 0 then
        self.rewardItemFrame:Show(false)
      end
      for i = 1, MAX_COUNT.ITEM do
        self.rewardItemFrame.itemName[i]:Show(false)
        self.rewardItemFrame.itemName[i].itemIcon:Init()
      end
      for i = 1, count do
        local info = X2Quest:GetQuestContextItemTooltip(questType, i)
        if info ~= nil then
          local itemCount = X2Quest:GetQuestContextRewardItemCount(questType, i)
          self.rewardItemFrame.itemName[i]:Show(true)
          self.rewardItemFrame.itemName[i]:SetInfo(info, itemCount)
        end
      end
      self.rewardItemFrame:Show(true)
      local height = count * self.rewardItemFrame.itemName[1]:GetHeight() + (count - 1) * 5
      self.rewardItemFrame:SetHeight(height)
    end
    local function RewardLabelFormatAnchor(widget, target)
      if target == nil then
        widget:ClearValue()
        return target
      end
      if not widget:IsVisible() then
        return target
      end
      local xOffset = 0
      if target == frame.title then
        xOffset = sideMargin / 2
      end
      widget:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", xOffset, sideMargin / 2)
      frame:SetHeight(frame:GetHeight() + sideMargin / 2 + widget:GetHeight())
    end
    local function CheckTarget(target)
      local CheckVisible = function(widget)
        return widget:IsVisible()
      end
      if CheckVisible(frame.rewardExp) then
        return frame.rewardExp
      end
      return frame.defaultRewardTitle
    end
    function frame:FillDefaultRewards(questType)
      local rewardInfos = GetDefaultRewardInfo(questType)
      if rewardInfos == nil then
        self:Show(false)
        return
      end
      local yInset = sideMargin / 2
      self:Show(true)
      self.title:Show(true)
      self.title:SetText(locale.questContext.compensation)
      self:SetHeight(self.title:GetHeight() + yInset)
      local target = self.title
      local function GetOffsetX()
        if target == self.title then
          return sideMargin / 2
        end
        return 0
      end
      self.rewardExp:UpdateValue(rewardInfos.exp)
      if self.rewardExp:IsVisible() then
        self.rewardExp:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardExp
        self:SetHeight(self:GetHeight() + yInset + self.rewardExp:GetHeight())
      end
      self.rewardMoney:UpdateValue(rewardInfos.money)
      if self.rewardMoney:IsVisible() then
        self.rewardMoney:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardMoney
        self:SetHeight(self:GetHeight() + yInset + self.rewardMoney:GetHeight())
      end
      self.rewardAAPoint:UpdateValue(rewardInfos.aaPoint)
      if self.rewardAAPoint:IsVisible() then
        self.rewardAAPoint:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardAAPoint
        self:SetHeight(self:GetHeight() + yInset + self.rewardAAPoint:GetHeight())
      end
      self.rewardExpeditionExp:UpdateValue(rewardInfos.expeditionExp)
      if self.rewardExpeditionExp:IsVisible() then
        self.rewardExpeditionExp:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardExpeditionExp
        self:SetHeight(self:GetHeight() + yInset + self.rewardExpeditionExp:GetHeight())
      end
      self.rewardFamilyExp:UpdateValue(rewardInfos.familyExp)
      if self.rewardFamilyExp:IsVisible() then
        self.rewardFamilyExp:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardFamilyExp
        self:SetHeight(self:GetHeight() + yInset + self.rewardFamilyExp:GetHeight())
      end
      self.rewardLaborPower:UpdateValue(rewardInfos.laborPower)
      if self.rewardLaborPower:IsVisible() then
        self.rewardLaborPower:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardLaborPower
        self:SetHeight(self:GetHeight() + yInset + self.rewardLaborPower:GetHeight())
      end
      self.rewardLocalLaborPower:UpdateValue(rewardInfos.localLaborPower)
      if self.rewardLocalLaborPower:IsVisible() then
        self.rewardLocalLaborPower:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardLocalLaborPower
        self:SetHeight(self:GetHeight() + yInset + self.rewardLocalLaborPower:GetHeight())
      end
      self.rewardHonorPoint:UpdateValue(rewardInfos.honorPoint)
      if self.rewardHonorPoint:IsVisible() then
        self.rewardHonorPoint:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardHonorPoint
        self:SetHeight(self:GetHeight() + yInset + self.rewardHonorPoint:GetHeight())
      end
      self.rewardDisHonorPoint:UpdateValue(rewardInfos.disHonorPoint)
      if self.rewardDisHonorPoint:IsVisible() then
        self.rewardDisHonorPoint:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardDisHonorPoint
        self:SetHeight(self:GetHeight() + yInset + self.rewardDisHonorPoint:GetHeight())
      end
      self.rewardLivingPoint:UpdateValue(rewardInfos.livingPoint)
      if self.rewardLivingPoint:IsVisible() then
        self.rewardLivingPoint:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardLivingPoint
        self:SetHeight(self:GetHeight() + yInset + self.rewardLivingPoint:GetHeight())
      end
      self.rewardContributionPoint:UpdateValue(rewardInfos.contributionPoint)
      if self.rewardContributionPoint:IsVisible() then
        self.rewardContributionPoint:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardContributionPoint
        self:SetHeight(self:GetHeight() + yInset + self.rewardContributionPoint:GetHeight())
      end
      self.rewardLeadershipPoint:UpdateValue(rewardInfos.leadershipPoint)
      if self.rewardLeadershipPoint:IsVisible() then
        self.rewardLeadershipPoint:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardLeadershipPoint
        self:SetHeight(self:GetHeight() + yInset + self.rewardLeadershipPoint:GetHeight())
      end
      self.rewardResidentPoint:UpdateValue(rewardInfos.residentZone, rewardInfos.residentPoint)
      if self.rewardResidentPoint:IsVisible() then
        self.rewardResidentPoint:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardResidentPoint
        self:SetHeight(self:GetHeight() + yInset + self.rewardResidentPoint:GetHeight())
      end
      self.rewardAppellation:UpdateValue(rewardInfos.appellationInfo)
      if self.rewardAppellation:IsVisible() then
        self.rewardAppellation:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardAppellation
        self:SetHeight(self:GetHeight() + yInset + self.rewardAppellation:GetHeight())
      end
      self.rewardActability:UpdateValue(rewardInfos.actability)
      if self.rewardActability:IsVisible() then
        self.rewardActability:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardActability
        self:SetHeight(self:GetHeight() + yInset + self.rewardActability:GetHeight())
      end
      self.rewardArchePassPoint:UpdateValue(rewardInfos.archePassPoint)
      if self.rewardArchePassPoint:IsVisible() then
        self.rewardArchePassPoint:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", GetOffsetX(), yInset)
        target = self.rewardArchePassPoint
        self:SetHeight(self:GetHeight() + yInset + self.rewardArchePassPoint:GetHeight())
      end
      self:FillItem(questType)
      if self.rewardItemFrame:IsVisible() then
        self.rewardItemFrame:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", 0, yInset)
        self:SetHeight(self:GetHeight() + self.rewardItemFrame:GetHeight())
      end
    end
    return frame
  end
  local defaultRewardFrame = CreateDefaultRewardFrame("defaultRewardFrame", scrollWnd.content)
  scrollWnd.content.defaultRewardFrame = defaultRewardFrame
  local function CreateSelectiveRewardFrame(id, parent)
    local frame = UIParent:CreateWidget("emptywidget", id, parent)
    local title = frame:CreateChildWidget("label", "title", 0, true)
    title:SetHeight(FONT_SIZE.LARGE)
    title:SetText(locale.questContext.selectiveCompensation)
    title.style:SetFontSize(FONT_SIZE.LARGE)
    title:SetAutoResize(true)
    title:AddAnchor("TOPLEFT", frame, 0, 0)
    title.style:SetColorByKey("middle_title")
    local selectionDesc = frame:CreateChildWidget("label", "selectionDesc", 0, true)
    selectionDesc:Show(false)
    selectionDesc:SetAutoResize(true)
    selectionDesc:SetHeight(FONT_SIZE.MIDDLE)
    selectionDesc:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, 5)
    selectionDesc:SetText(GetCommonText("select_quest_item"))
    selectionDesc.style:SetColorByKey("blue")
    local function CreateSelectiveRewardItem(parent, index)
      local itemName = parent:CreateChildWidget("button", "itemName", index, true)
      if journalType == "hidden" then
        ApplyButtonSkin(itemName, BUTTON_CONTENTS.HIDDEN_QUEST_REWARD_ITEM)
      else
        ApplyButtonSkin(itemName, BUTTON_CONTENTS.REWARD_ITEM)
      end
      local itemIcon = CreateIconButton("itemIcon", itemName, "constant")
      itemIcon:Show(true)
      itemIcon:AddAnchor("LEFT", itemName, 0, 0)
      itemName.itemIcon = itemIcon
    end
    local function SetRelateButton(enable)
      local button = GetRelateButton()
      if button == nil then
        return
      end
      button:Enable(enable)
      local affectedButton = GetAffectedButton()
      if affectedButton == nil then
        return
      end
      affectedButton:Enable(enable)
    end
    local titleInset = title:GetHeight() + sideMargin / 2
    local inset = ICON_SIZE.DEFAULT + 5
    local target = title
    for k = 1, MAX_COUNT.ITEM do
      CreateSelectiveRewardItem(frame, k)
      local button = frame.itemName[k]
      if target == title then
        button:AddAnchor("TOPLEFT", title, 10, (k - 1) * inset + titleInset)
      else
        button:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", 0, 2)
      end
      target = button
      local function ItemNameLeftClickFunc(self)
        frame:Init()
        if journalType == "questList" then
          return
        end
        SetBGPushed(self, true, GetButtonDefaultFontColor())
        frame.selectiveItemIndex = k
        SetRelateButton(true)
      end
      ButtonOnClickHandler(button, ItemNameLeftClickFunc)
    end
    function frame:Init()
      self.selectiveItemIndex = 0
      for i = 1, MAX_COUNT.ITEM do
        SetBGPushed(self.itemName[i], false, GetButtonDefaultFontColor())
      end
    end
    function frame:SetFrameWidth(width)
      self:SetWidth(width)
    end
    function frame:FillSelectiveItem(questType)
      local count = X2Quest:GetQuestContextRewardSelectiveItemAllCount(questType)
      if count == nil or count == 0 then
        self:Show(false)
        return
      end
      local additionalHeight = 0
      local show = X2Quest:IsReadyForCompleteQuest(questType)
      self.selectionDesc:Show(show)
      if self.selectionDesc:IsVisible() then
        self.itemName[1]:RemoveAllAnchors()
        self.itemName[1]:AddAnchor("TOPLEFT", self.selectionDesc, "BOTTOMLEFT", 10, 10)
        additionalHeight = additionalHeight + self.selectionDesc:GetHeight()
      else
        self.itemName[1]:RemoveAllAnchors()
        self.itemName[1]:AddAnchor("TOPLEFT", self.title, "BOTTOMLEFT", 10, 10)
      end
      SetRelateButton(false)
      for i = 1, MAX_COUNT.ITEM do
        self.itemName[i]:Show(false)
        self.itemName[i].itemIcon:Init()
      end
      for i = 1, count do
        local info = X2Quest:GetQuestContextSelectiveItemTooltip(questType, i)
        if info ~= nil then
          local itemCount = X2Quest:GetQuestContextRewardSelectiveItemCount(questType, i)
          self.itemName[i]:Show(true)
          self.itemName[i]:SetText(info.name)
          self.itemName[i].itemIcon:SetInfo(info)
          self.itemName[i].itemIcon:SetStack(itemCount)
        end
      end
      self:Show(true)
      self:SetHeight(count * inset + titleInset + additionalHeight)
    end
    return frame
  end
  local selectiveRewardFrame = CreateSelectiveRewardFrame("selectiveRewardFrame", scrollWnd.content)
  scrollWnd.content.selectiveRewardFrame = selectiveRewardFrame
  function frame:EnableSelectveItems(enable)
    for i = 1, MAX_COUNT.ITEM do
      self.scrollWnd.content.selectiveRewardFrame.itemName[i]:Enable(enable)
    end
  end
  function frame:ExistSlectiveReward()
    return scrollWnd.content.selectiveRewardFrame:IsVisible()
  end
  function frame:ExistRewards()
    return scrollWnd.content.defaultRewardFrame:IsVisible() or self:ExistSlectiveReward()
  end
  function frame:GetSelectionDescWidget()
    return frame.scrollWnd.content.selectiveRewardFrame.selectionDesc
  end
  return frame
end
local CreateDefaultQuestButton = function(journal, parentId, offY)
  if journal == nil or parentId == nil then
    return
  end
  local mapViewBtn = journal:CreateChildWidget("button", "mapViewBtn", 0, true)
  mapViewBtn:AddAnchor("TOPRIGHT", journal, "BOTTOM", 0, offY)
  mapViewBtn:SetText(locale.questContext.openMap)
  mapViewBtn:SetStyle("text_default")
  mapViewBtn:Show(false)
  local questDropBtn = journal:CreateChildWidget("button", "questDropBtn", 0, true)
  questDropBtn:AddAnchor("TOPLEFT", journal, "BOTTOM", 0, offY)
  questDropBtn:SetText(GetUIText(COMMON_TEXT, "give_up"))
  questDropBtn:SetStyle("text_default")
  questDropBtn:Show(false)
  local replayButton = journal:CreateChildWidget("button", "replayButton", 0, true)
  replayButton:SetText(locale.questContext.replay)
  replayButton:AddAnchor("TOP", journal, "BOTTOM", 0, offY)
  replayButton:SetStyle("text_default")
  replayButton:Show(false)
  local buttonTable = {mapViewBtn, questDropBtn}
  AdjustBtnLongestTextWidth(buttonTable)
  local function MapViewBtnLeftClickFunc()
    local questType = journal:GetCurQuestType()
    if questType == nil then
      return
    end
    ToggleMapWithQuest(questType)
  end
  ButtonOnClickHandler(mapViewBtn, MapViewBtnLeftClickFunc)
  local function QuestDropBtnLeftClickFunc()
    local questType = journal:GetCurQuestType()
    if questType == nil then
      return
    end
    local idx = IndexFromQuestType(questType)
    local function DialogHandler(wnd)
      wnd:SetTitle(locale.questContext.abandonQuest)
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(QUEST_TEXT, "descAbandonQuest", X2Quest:GetQuestJournalTitle(idx))
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      function wnd:OkProc()
        X2Quest:QuestContextDrop(idx)
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, parentId)
  end
  ButtonOnClickHandler(questDropBtn, QuestDropBtnLeftClickFunc)
  local function ReplayBtnLeftClickFunc()
    X2Player:PlayCinemaByQuestType(journal:GetCurQuestType())
  end
  ButtonOnClickHandler(replayButton, ReplayBtnLeftClickFunc)
end
function CreateQuestJournal(id, parent, journalType)
  local frame = SetViewOfQuestJournal(id, parent, journalType)
  local FillSummary = function(widget, text)
    if text == nil or text == "" then
      widget:Show(false)
      return
    end
    widget:Show(true)
    widget:SetText(text)
    widget:SetHeight(widget:GetTextHeight())
  end
  function frame:MakeDefaultJournalButton(parentId, offY)
    CreateDefaultQuestButton(self, parentId, offY)
  end
  function frame:SetContentsWidth()
    local noneDingbatWidth = self.scrollWnd.content:GetWidth()
    local dingbatWidth = self.scrollWnd.content:GetWidth() - sideMargin / 2
    if self.scrollWnd.content.summary ~= nil then
      self.scrollWnd.content.summary:SetWidth(noneDingbatWidth)
    end
    self.scrollWnd.content.defaultRewardFrame:SetFrameWidth(noneDingbatWidth)
    self.scrollWnd.content.selectiveRewardFrame:SetFrameWidth(noneDingbatWidth)
    if self.scrollWnd.content.objFrame ~= nil then
      self.scrollWnd.content.objFrame:SetFrameWidth(noneDingbatWidth)
    end
    if self.scrollWnd.content.status ~= nil then
      self.scrollWnd.content.status:SetWidth(noneDingbatWidth)
    end
    if self.scrollWnd.content.questBubbleFrame ~= nil then
      self.scrollWnd.content.questBubbleFrame:SetWidth(noneDingbatWidth - sideMargin)
    end
  end
  function frame:GetCurQuestType()
    return self.questType
  end
  function frame:SetCurQuestType(questType)
    self.questType = questType
  end
  function frame:GetSelectiveItemIndex()
    return self.scrollWnd.content.selectiveRewardFrame.selectiveItemIndex
  end
  function frame:Init()
    self.scrollWnd:ResetScroll(0)
    self.title:SetText("")
    self.title.gradeMarker:Show(false)
    self.title.periodMarker:Show(false)
    self.title.repeatableMarker:Show(false)
    if self.scrollWnd.content.summary ~= nil then
      self.scrollWnd.content.summary:Show(false)
    end
    if self.scrollWnd.content.objFrame ~= nil then
      self.scrollWnd.content.objFrame:Show(false)
    end
    if self.scrollWnd.content.status ~= nil then
      self.scrollWnd.content.status:Show(false)
    end
    self.scrollWnd.content.defaultRewardFrame:Show(false)
    self.scrollWnd.content.selectiveRewardFrame:Show(false)
    self.scrollWnd.content.selectiveRewardFrame:Init()
    if self.scrollWnd.content.questBubbleFrame ~= nil then
      self.scrollWnd.content.questBubbleFrame:Show(false)
    end
  end
  local function FillStatus(journalType, questType)
    local status = frame.scrollWnd.content.status
    if status == nil then
      return
    end
    if journalType ~= "questList" then
      return
    end
    status:SetText("")
    status:Show(false)
    local GetQuestStatusMessage = function(questType)
      local letItDone = X2Quest:IsLetItDoneQuestByType(questType)
      local overDone = X2Quest:IsOverDoneQuestByType(questType)
      local complete = IsCompleteQuest(questType)
      if not letItDone and not overDone and not complete then
        return
      end
      if letItDone then
        return locale.questContext.letItDoneMessage
      elseif overDone then
        return locale.questContext.overDoneMessage
      else
        return locale.questContext.completeMessage
      end
    end
    local msg = GetQuestStatusMessage(questType)
    if msg == nil or msg == "" then
      return
    end
    status:SetText(msg)
    status:SetHeight(status:GetTextHeight())
    status:Show(true)
  end
  function frame:FillSummaryInfo(infoType, questType, useAppellationRoute)
    if questType == nil then
      self:Init()
      self.scrollWnd:ResetScroll(0)
      return
    end
    self:Init()
    self.questType = questType
    local questName = ""
    local summaryInfo = ""
    local target = self.scrollWnd.content
    local yOffset = 0
    if infoType == "chronicle" then
      local info = X2Quest:GetChronicleInfoByMainKey(questType)
      if info ~= nil then
        questName = info.title
        if info.status == nil then
          summaryInfo = X2Locale:LocalizeUiText(QUEST_TEXT, "tabText_not_started")
        else
          summaryInfo = info.title
        end
      end
    end
    if questName ~= nil and questName ~= "" then
      self.title:SetText(questName)
    end
    if self.scrollWnd.content.summary ~= nil and summaryInfo ~= nil and summaryInfo ~= "" then
      self.scrollWnd.content.summary:AddAnchor("TOPLEFT", self.scrollWnd.content, 0, yOffset)
      FillSummary(self.scrollWnd.content.summary, summaryInfo)
      self.scrollWnd.content.summary:Show(true)
      yOffset = yOffset + self.scrollWnd.content.summary:GetTextHeight()
    end
    if self.JournalProc ~= nil then
      self:JournalProc(useAppellationRoute)
    end
    self.scrollWnd:ResetScroll(yOffset)
  end
  function frame:FillJournal(journalType, questType, useAppellationRoute)
    if questType == nil then
      self:Init()
      self.scrollWnd:ResetScroll(0)
      return
    end
    self:Init()
    local questName = ""
    local summaryInfo = ""
    if journalType == "hidden" then
      questName = locale.questContext.hiddenQuest
      if useAppellationRoute == true then
        questName = GetUIText(QUEST_TEXT, "quest")
      end
      summaryInfo = X2Quest:GetQuestContextReadySummary(questType)
    elseif journalType == "questList" then
      local idx = IndexFromQuestType(questType)
      questName = X2Quest:GetQuestJournalTitle(idx)
      local objSize = X2Quest:GetQuestJournalObjectiveCount(idx)
      for k = 1, objSize do
        local obj = X2Quest:GetQuestJournalObjectiveText(idx, k)
        if obj ~= nil and obj.summary ~= nil then
          local msg = X2Util:ApplyUIMacroString(obj.summary)
          if summaryInfo == "" then
            summaryInfo = msg
          end
        end
      end
    end
    self.questType = questType
    if questName ~= nil and questName ~= "" then
      self.title:SetText(questName)
      if X2Quest:IsSagaQuest(questType) == false and X2Quest:GetActiveQuestListStatusByType(questType) == 0 and journalType == "questList" then
        self.title:SetText("???")
      end
    end
    FillQuestMarker(self.title, questType, self.title)
    local target = self.scrollWnd.content
    local yOffset = 0
    local function GetAnchorY(offset)
      if offset == 0 then
        return 0
      else
        return sideMargin
      end
    end
    local bMainQuest = X2Quest:IsMainQuest(questType)
    local bCompleted = X2Quest:IsCompleted(questType)
    local bStatus = X2Quest:GetActiveQuestListStatusByType(questType)
    if X2Quest:IsSagaQuest(questType) == true then
      bMainQuest = true
      if bCompleted == true then
        bStatus = QCS_COMPLETED
      end
    end
    if self.scrollWnd.content.summary ~= nil and summaryInfo ~= nil and summaryInfo ~= "" then
      self.scrollWnd.content.summary:AddAnchor("TOPLEFT", target, 0, yOffset)
      yOffset = yOffset + GetAnchorY(yOffset)
      if bMainQuest then
        if bCompleted == true and useAppellationRoute == false then
          self.scrollWnd.content.summary:Show(false)
        elseif bStatus == 0 then
          FillSummary(self.scrollWnd.content.summary, X2Locale:LocalizeUiText(QUEST_TEXT, "tabText_not_started"))
          self.scrollWnd.content.summary:Show(true)
          yOffset = yOffset + self.scrollWnd.content.summary:GetTextHeight()
        else
          FillSummary(self.scrollWnd.content.summary, summaryInfo)
          self.scrollWnd.content.summary:Show(true)
          yOffset = yOffset + self.scrollWnd.content.summary:GetTextHeight()
        end
      else
        FillSummary(self.scrollWnd.content.summary, summaryInfo)
        self.scrollWnd.content.summary:Show(true)
        yOffset = yOffset + self.scrollWnd.content.summary:GetTextHeight()
      end
    elseif bMainQuest then
      self.scrollWnd.content.summary:AddAnchor("TOPLEFT", target, 0, yOffset)
      if bCompleted == true then
        self.scrollWnd.content.summary:Show(false)
      elseif bStatus == 0 and self.scrollWnd.content.summary ~= nil then
        FillSummary(self.scrollWnd.content.summary, X2Locale:LocalizeUiText(QUEST_TEXT, "tabText_not_started"))
        self.scrollWnd.content.summary:Show(true)
        yOffset = yOffset + self.scrollWnd.content.summary:GetTextHeight()
      end
    end
    if self.scrollWnd.content.objFrame ~= nil then
      self.scrollWnd.content.objFrame:FillObjective(questType)
      if bMainQuest == true and bCompleted == true then
        self.scrollWnd.content.objFrame:Show(false)
      end
      if self.scrollWnd.content.objFrame:IsVisible() then
        yOffset = yOffset + GetAnchorY(yOffset)
        if yOffset ~= 0 then
          yOffset = yOffset - sideMargin / 2
        end
        self.scrollWnd.content.objFrame:AddAnchor("TOPLEFT", target, 0, yOffset)
        yOffset = yOffset + self.scrollWnd.content.objFrame:GetHeight()
      end
    end
    FillStatus(journalType, questType)
    if bMainQuest == true and bCompleted == true and useAppellationRoute == false then
      if self.scrollWnd.content.status ~= nil then
        self.scrollWnd.content.status:Show(false)
      end
      self.scrollWnd.content.defaultRewardFrame:Show(false)
      self.scrollWnd.content.selectiveRewardFrame:Show(false)
    end
    if self.scrollWnd.content.status ~= nil and self.scrollWnd.content.status:IsVisible() then
      yOffset = yOffset + GetAnchorY(yOffset)
      self.scrollWnd.content.status:AddAnchor("TOPLEFT", target, 0, yOffset)
      yOffset = yOffset + self.scrollWnd.content.status:GetHeight()
    end
    self.scrollWnd.content.defaultRewardFrame:FillDefaultRewards(questType)
    if self.scrollWnd.content.defaultRewardFrame:IsVisible() then
      yOffset = yOffset + GetAnchorY(yOffset)
      self.scrollWnd.content.defaultRewardFrame:AddAnchor("TOPLEFT", target, 0, yOffset)
      yOffset = yOffset + self.scrollWnd.content.defaultRewardFrame:GetHeight()
    end
    self.scrollWnd.content.selectiveRewardFrame:FillSelectiveItem(questType)
    if self.scrollWnd.content.selectiveRewardFrame:IsVisible() then
      yOffset = yOffset + GetAnchorY(yOffset)
      self.scrollWnd.content.selectiveRewardFrame:AddAnchor("TOPLEFT", target, 0, yOffset)
      yOffset = yOffset + self.scrollWnd.content.selectiveRewardFrame:GetHeight()
    end
    if self.scrollWnd.content.questBubbleFrame ~= nil then
      self.scrollWnd.content.questBubbleFrame:FillQuestBubble(questType)
      if bMainQuest == true and bStatus == 0 then
        self.scrollWnd.content.questBubbleFrame:Show(false)
      end
      if self.scrollWnd.content.questBubbleFrame:IsVisible() then
        yOffset = yOffset + GetAnchorY(yOffset) + sideMargin / 4612811918334230528
        if bMainQuest == true and bCompleted == true then
          yOffset = yOffset + 10
        end
        self.scrollWnd.content.questBubbleFrame:AddAnchor("TOPLEFT", target, sideMargin / 2, yOffset)
        yOffset = yOffset + self.scrollWnd.content.questBubbleFrame:GetHeight() + sideMargin / 2
      end
    end
    if self.JournalProc ~= nil then
      self:JournalProc(useAppellationRoute)
    end
    self.scrollWnd:ResetScroll(yOffset)
  end
  return frame
end
function CreateNormalJournalFrame(id, parent)
  local bodyBg = CreateContentBackground(parent, "TYPE11", "bg_02")
  bodyBg:AddAnchor("TOPLEFT", parent, 0, 0)
  bodyBg:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  local titleBg = CreateContentBackground(parent, "TYPE11", "bg_02")
  titleBg:AddAnchor("TOPLEFT", parent, 0, 0)
  titleBg:AddAnchor("TOPRIGHT", parent, 0, 0)
  titleBg:SetHeight(35)
  local journal = CreateQuestJournal("journal", parent, "questList")
  journal.title:SetAnchor(titleBg)
  journal.title.markerOffy = -10
  return journal
end
function CreateRewardItemSlotFrame(id, parent, isSelective)
  local data = {
    maxIconCount = MAX_COUNT.ITEM,
    iconSize = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_44),
    emptyIconShow = false,
    [W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON] = {use = isSelective},
    autoResizeByIconInfo = true
  }
  local frame = W_MODULE:Create(id, parent, W_MODULE.TYPES.ICON_GROUP, data)
  if isSelective then
    frame:SetDataPartially(W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC, function(arg, index, info)
      if arg ~= "LeftButton" then
        return
      end
      if frame.isReadyForComplete == nil or frame.isReadyForComplete == false then
        return
      end
      frame.selectiveItemIndex = index
      frame:UpdateRelationButtonState(true)
    end)
  end
  function frame:FillItem(questType)
    local count = X2Quest:GetQuestContextRewardItemAllCount(questType)
    if count == nil or count == 0 then
      self:Show(false)
    else
      local data = frame:GetData()
      frame:Clear()
      local iconInfo = {}
      for i = 1, count do
        local info = X2Quest:GetQuestContextItemTooltip(questType, i)
        if info ~= nil and i <= MAX_COUNT.ITEM then
          local itemCount = X2Quest:GetQuestContextRewardItemCount(questType, i)
          local processed = {info = info, stack = itemCount}
          table.insert(iconInfo, processed)
        end
      end
      data.iconInfo = iconInfo
      frame:SetData(data)
      self:Show(true)
    end
  end
  return frame
end
function CreateSelectiveRewardItemSlotFrame(id, parent)
  local frame = CreateRewardItemSlotFrame(id, parent, true)
  function frame:Init()
    self.selectiveItemIndex = 0
    self.isReadyForComplete = false
  end
  function frame:SetRelationButton(button)
    frame.relationButton = button
  end
  function frame:UpdateRelationButtonState(isEnable)
    if frame.relationButton ~= nil then
      frame.relationButton:Enable(isEnable)
    end
  end
  function frame:ResetSelectState()
    self.selectiveItemIndex = 0
    self:ClearPartially(W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON)
  end
  function frame:GetSelectedItem()
    return self.selectiveItemIndex
  end
  function frame:FillSelectiveItem(questType)
    local count = X2Quest:GetQuestContextRewardSelectiveItemAllCount(questType)
    if count == nil or count == 0 then
      self:Show(false)
      return
    end
    self:ResetSelectState()
    self.isReadyForComplete = X2Quest:IsReadyForCompleteQuest(questType)
    local data = frame:GetData()
    frame:Clear()
    local iconInfo = {}
    for i = 1, count do
      local info = X2Quest:GetQuestContextSelectiveItemTooltip(questType, i)
      if info ~= nil and i <= MAX_COUNT.ITEM then
        local itemCount = X2Quest:GetQuestContextRewardSelectiveItemCount(questType, i)
        local processed = {info = info, stack = itemCount}
        table.insert(iconInfo, processed)
      end
    end
    data.iconInfo = iconInfo
    frame:SetData(data)
  end
  frame.selectiveItemIndex = 0
  frame.isReadyForComplete = false
  frame.relationButton = nil
  return frame
end
function CreateQuestCountGuide(id, parent)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, false)
  frame:Show(false)
  CreateTooltipDrawable(frame)
  local title = frame:CreateChildWidget("label", "title", 0, true)
  title:SetAutoResize(true)
  title:AddAnchor("TOPLEFT", frame, sideMargin, sideMargin)
  title:SetHeight(FONT_SIZE.MIDDLE)
  title.style:SetColorByKey("soft_brown")
  local body = frame:CreateChildWidget("textbox", "body", 0, true)
  body:SetWidth(1000)
  body:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, questLocale.guideTipHeight)
  body:SetLineSpace(TEXTBOX_LINE_SPACE.QUESTGUIDE)
  body.style:SetAlign(ALIGN_LEFT)
  body.style:SetColorByKey("soft_brown")
  function frame:SetTooltip(titleStr, bodyStr)
    self.title:SetText(titleStr)
    self.body:SetWidth(1000)
    self.body:SetText(bodyStr)
    self.body:SetExtent(self.body:GetLongestLineWidth() + 5, body:GetTextHeight())
    local width = self.body:GetLongestLineWidth() + 3
    if width < self.title:GetWidth() then
      width = self.title:GetWidth()
    end
    width = width + sideMargin * 2
    local height = title:GetHeight() + body:GetTextHeight() + 8 + sideMargin * 2
    self:SetExtent(width, height)
  end
  return frame
end
