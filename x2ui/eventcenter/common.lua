local CreateRewardItemButton = function(id, parent)
  local btn = CreateIconButton(id, parent)
  btn:SetExtent(34, 34)
  local bg = parent:CreateDrawable(TEXTURE_PATH.EVENT_CENTER_ATTENDANCE_REWARD, "box_icon", "background")
  bg:AddAnchor("CENTER", btn, 0, 0)
  bg:Show(false)
  local completeBg = parent:CreateDrawable(TEXTURE_PATH.EVENT_CENTER_ATTENDANCE_REWARD, "complete_effect", "background")
  completeBg:AddAnchor("CENTER", btn, 0, 0)
  completeBg:Show(false)
  local label = btn:CreateChildWidget("label", "label", 0, true)
  label:SetHeight(FONT_SIZE.MIDDLE)
  label.style:SetAlign(ALIGN_LEFT)
  label.style:SetFontSize(FONT_SIZE.MIDDLE)
  label:SetAutoResize(true)
  label.style:SetColorByKey("default")
  label:AddAnchor("BOTTOM", btn, "TOP", 0, 0)
  local completeImg = btn:CreateDrawable(TEXTURE_PATH.EVENT_CENTER_ATTENDANCE_REWARD, "taken", "overlay")
  completeImg:AddAnchor("CENTER", label, 2, 0)
  completeImg:Show(false)
  btn.completeImg = completeImg
  function btn:Check(check)
    label:Show(not check)
    completeImg:Show(check)
    bg:Show(not check)
    completeBg:Show(check)
  end
  function btn:SetHidden(hidden)
    bg:Show(hidden)
    if hidden then
      btn:Init()
    end
  end
  return btn
end
function CreateEventCenterAdditionalRewardWnd(id, parent, count)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:SetExtent(293, 65)
  if count ~= 3 then
    return wnd
  end
  local bg = wnd:CreateDrawable(TEXTURE_PATH.DEFAULT, "square_bg", "background")
  bg:SetExtent(wnd:GetExtent())
  bg:SetTextureColor("default")
  bg:AddAnchor("BOTTOM", wnd, 0, 0)
  local rewardBg = parent:CreateChildWidget("emptywidget", "reward_bg", 0, true)
  rewardBg:SetExtent(228, 47)
  rewardBg:AddAnchor("BOTTOMLEFT", wnd, 32, -9)
  wnd.additionalRewardBtns = {}
  for i = 1, count do
    local additionalRewardBtn = CreateRewardItemButton(string.format("additionalRewardBtns[%d]", i), wnd)
    additionalRewardBtn:SetExtent(34, 34)
    wnd.additionalRewardBtns[i] = additionalRewardBtn
    if i == 1 then
      additionalRewardBtn:AddAnchor("BOTTOMLEFT", rewardBg, 0, 0)
    else
      local arrowIcon = wnd:CreateDrawable(TEXTURE_PATH.STEP_ARROW, "step_arrow_2", "artwork")
      arrowIcon:AddAnchor("LEFT", wnd.additionalRewardBtns[i - 1], "RIGHT", 25, 0)
      arrowIcon:SetTextureColor("default")
      additionalRewardBtn:AddAnchor("LEFT", arrowIcon, "RIGHT", 25, 0)
    end
  end
  function wnd:SetRewardInfos(infos)
    for i = 1, #wnd.additionalRewardBtns do
      wnd.additionalRewardBtns[i]:Show(false)
    end
    for i = 1, #wnd.additionalRewardBtns do
      if i > #infos then
        return
      end
      wnd.additionalRewardBtns[i]:Show(true)
      wnd.additionalRewardBtns[i].count = infos[i].dayCount
      wnd.additionalRewardBtns[i].label:SetText(tostring(infos[i].dayCount))
      wnd.additionalRewardBtns[i]:SetInfo(infos[i])
      wnd.additionalRewardBtns[i]:SetStack(infos[i].itemCount)
      local itemInfo = X2Item:GetItemInfoByType(infos[i].itemType)
      wnd.additionalRewardBtns[i]:SetTooltip(itemInfo)
    end
  end
  function wnd:CheckRewardState(currentCount)
    for i = 1, #wnd.additionalRewardBtns do
      if wnd.additionalRewardBtns[i].count ~= nil then
        if currentCount >= wnd.additionalRewardBtns[i].count then
          wnd.additionalRewardBtns[i]:SetAlpha(1)
          wnd.additionalRewardBtns[i]:Check(true)
        else
          wnd.additionalRewardBtns[i]:SetAlpha(4604480259023595110)
          wnd.additionalRewardBtns[i]:Check(false)
        end
      end
    end
  end
  function wnd:CheckTodayAssignmentRewardState(currentCount, totalCount)
    wnd:CheckRewardState(currentCount)
    for i = 1, #wnd.additionalRewardBtns do
      if wnd.additionalRewardBtns[i].count ~= nil then
        if totalCount < wnd.additionalRewardBtns[i].count then
          wnd.additionalRewardBtns[i]:SetHidden(true)
        else
          wnd.additionalRewardBtns[i]:SetHidden(false)
        end
      end
    end
  end
  return wnd
end
ATTENDANCE_VER_COUNT = 4
ATTENDANCE_HORI_COUNT = 7
function AttendanceActived()
  local allAttended = X2EventCenter:GetAttendedDayCount() >= ATTENDANCE_HORI_COUNT * ATTENDANCE_VER_COUNT
  return not allAttended and X2EventCenter:CheckAttendable()
end
function ArchePassActived()
  local cnt = X2Achievement:GetTodayAssignmentCount(TADT_ARCHE_PASS)
  for index = 1, cnt do
    local info = X2Achievement:GetTodayAssignmentInfo(TADT_ARCHE_PASS, index)
    if info.status == A_TODAY_STATUS.LOCKED and info.satisfy then
      return true
    end
    if info.status == A_TODAY_STATUS.READY then
      return true
    end
  end
  return false
end
function ShowEventInfoNewIcon()
  local stamp = UI:GetCurrentTimeStamp()
  local savedStamp = UI:GetCharacterTodayPlayedTimeStamp()
  return stamp ~= savedStamp and X2EventCenter:GetGameEventInfoCount() > 0
end
local featureSet = X2Player:GetFeatureSet()
function SurveyFormIsValid()
  local event_center_permission = UIParent:GetPermission(UIC_EVENT_CENTER)
  if not event_center_permission then
    return false
  end
  if not featureSet.survey_form then
    return false
  end
  local list = X2SurveyForm:GetSurveyFormList()
  if list == nil or #list == 0 then
    return false
  end
  return true
end
function SurveyFormActived()
  local event_center_permission = UIParent:GetPermission(UIC_EVENT_CENTER)
  if not event_center_permission then
    return false
  end
  if not featureSet.survey_form then
    return false
  end
  local list = X2SurveyForm:GetSurveyFormList()
  if list == nil or #list == 0 then
    return false
  end
  for i = 1, #list do
    local item = list[i]
    if item.progress == ESFP_NONE then
      return true
    end
  end
  return false
end
local CreateRewardWindow = function(parent, id, itemCount)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local rewardTitle = wnd:CreateChildWidget("textbox", "rewardTitle", 0, true)
  rewardTitle:AddAnchor("TOPLEFT", wnd, 0, 0)
  rewardTitle:AddAnchor("TOPRIGHT", wnd, 0, 0)
  rewardTitle.style:SetAlign(ALIGN_LEFT)
  rewardTitle.style:SetFontSize(FONT_SIZE.LARGE)
  rewardTitle:SetAutoResize(true)
  rewardTitle:SetHeight(FONT_SIZE.LARGE)
  rewardTitle.style:SetColorByKey("high_title")
  rewardTitle:SetText(GetCommonText("achievement_reward"))
  local function CreateRewardTextBox(name)
    local textbox = wnd:CreateChildWidget("textbox", name, 0, true)
    textbox:SetAutoResize(true)
    textbox.style:SetAlign(ALIGN_LEFT)
    textbox.style:SetColorByKey("default")
    textbox:Show(false)
    return textbox
  end
  local rewardExp = CreateRewardTextBox("rewardExp")
  local rewardMoney = CreateRewardTextBox("rewardMoney")
  local rewardAAPoint = CreateRewardTextBox("rewardAAPoint")
  local rewardExpeditionExp = CreateRewardTextBox("rewardExpeditionExp")
  local rewardFamilyExp = CreateRewardTextBox("rewardFamilyExp")
  local rewardLaborPower = CreateRewardTextBox("rewardLaborPower")
  local rewardLocalLaborPower = CreateRewardTextBox("rewardLocalLaborPower")
  local rewardHonorPoint = CreateRewardTextBox("rewardHonorPoint")
  local rewardDisHonorPoint = CreateRewardTextBox("rewardDisHonorPoint")
  local rewardLivingPoint = CreateRewardTextBox("rewardLivingPoint")
  local rewardContributionPoint = CreateRewardTextBox("rewardContributionPoint")
  local rewardActability = CreateRewardTextBox("rewardActability")
  local rewardArchePassPoint = CreateRewardTextBox("rewardArchePassPoint")
  wnd.rewardItemBtns = {}
  for i = 1, itemCount do
    local rewardItemBtn = CreateIconButton(string.format("rewardItemBtn[%d]", i), wnd)
    rewardItemBtn:Show(false)
    if i == 1 then
      rewardItemBtn:AddAnchor("TOPLEFT", rewardTitle, "BOTTOMLEFT", 0, 7)
    else
      rewardItemBtn:AddAnchor("TOPLEFT", wnd.rewardItemBtns[i - 1], "BOTTOMLEFT", 0, 7)
    end
    local name = rewardItemBtn:CreateChildWidget("label", "name", 0, true)
    name:SetExtent(200, FONT_SIZE.MIDDLE)
    name.style:SetAlign(ALIGN_LEFT)
    name.style:SetFontSize(FONT_SIZE.MIDDLE)
    name.style:SetEllipsis(true)
    name.style:SetColorByKey("title")
    name:AddAnchor("LEFT", rewardItemBtn, "RIGHT", 5, 0)
    local count = rewardItemBtn:CreateChildWidget("label", "count", 0, true)
    count:SetHeight(FONT_SIZE.MIDDLE)
    count:SetAutoResize(true)
    count.style:SetAlign(ALIGN_LEFT)
    count.style:SetFontSize(FONT_SIZE.MIDDLE)
    count.style:SetEllipsis(true)
    count.style:SetColorByKey("title")
    count:AddAnchor("TOPLEFT", name, "BOTTOMLEFT", 0, 3)
    wnd.rewardItemBtns[i] = rewardItemBtn
  end
  local blueHexColor = F_COLOR.GetColor("blue", true)
  function wnd:FillReward(info)
    local lastTarget = rewardTitle
    local xOffset = 15
    local yOffset = 8
    local function SetLastTarget(widget)
      widget:RemoveAllAnchors()
      widget:AddAnchor("TOPLEFT", lastTarget, "BOTTOMLEFT", xOffset, yOffset)
      widget:AddAnchor("TOPRIGHT", lastTarget, "BOTTOMRIGHT", 0, yOffset)
      xOffset = 0
      yOffset = 8
      lastTarget = widget
    end
    local expValue = info.exp
    if expValue ~= nil and tonumber(expValue) ~= 0 then
      local str = string.format("%s %s|,%s;", GetUIText(COMMON_TEXT, "exp"), blueHexColor, tostring(expValue))
      SetLastTarget(rewardExp)
      rewardExp:SetText(str)
      rewardExp:Show(true)
    else
      rewardExp:SetText("")
      rewardExp:Show(false)
    end
    local money = info.money
    if money ~= nil and money ~= "0" then
      local str = string.format("%s %s%s", locale.questContext.rewardMoney, blueHexColor, F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, money))
      SetLastTarget(rewardMoney)
      rewardMoney:SetText(str)
      rewardMoney:Show(true)
    else
      rewardMoney:SetText("")
      rewardMoney:Show(false)
    end
    local aaPoint = info.aaPoint
    if aaPoint ~= nil and aaPoint ~= "0" then
      local str = string.format("%s %s|p%s;", locale.questContext.rewardAAPoint, F_COLOR.GetColor("deep_orange", true), aaPoint)
      SetLastTarget(rewardAAPoint)
      rewardAAPoint:SetText(str)
      rewardAAPoint:Show(true)
    else
      rewardAAPoint:SetText("")
      rewardAAPoint:Show(false)
    end
    local expeditionExpValue = info.expeditionExpValue
    if expeditionExpValue ~= nil and expeditionExpValue ~= 0 then
      local str = string.format("%s %s %s|,%s;", GetUIText(COMMUNITY_TEXT, "expedition"), GetUIText(COMMON_TEXT, "exp"), blueHexColor, tostring(expeditionExpValue))
      SetLastTarget(rewardExpeditionExp)
      rewardExpeditionExp:SetText(str)
      rewardExpeditionExp:Show(true)
    else
      rewardExpeditionExp:SetText("")
      rewardExpeditionExp:Show(false)
    end
    local familyExpValue = info.familyExpValue
    if familyExpValue ~= nil and familyExpValue ~= 0 then
      local str = string.format("%s %s %s|,%s;", GetUIText(COMMUNITY_TEXT, "family"), GetUIText(COMMON_TEXT, "exp"), blueHexColor, tostring(familyExpValue))
      SetLastTarget(rewardFamilyExp)
      rewardFamilyExp:SetText(str)
      rewardFamilyExp:Show(true)
    else
      rewardFamilyExp:SetText("")
      rewardFamilyExp:Show(false)
    end
    local laborPower = info.laborPower
    if laborPower ~= nil and laborPower ~= 0 then
      local str = string.format("%s %s|,%s;", locale.attribute("labor_power"), blueHexColor, tostring(laborPower))
      SetLastTarget(rewardLaborPower)
      rewardLaborPower:SetText(str)
      rewardLaborPower:Show(true)
    else
      rewardLaborPower:SetText("")
      rewardLaborPower:Show(false)
    end
    local localLaborPower = info.localLaborPower
    if localLaborPower ~= nil and localLaborPower ~= 0 then
      local str = string.format("%s %s|,%s;", GetUIText(COMMON_TEXT, "local_labor_power"), blueHexColor, tostring(localLaborPower))
      SetLastTarget(rewardLocalLaborPower)
      rewardLocalLaborPower:SetText(str)
      rewardLocalLaborPower:Show(true)
    else
      rewardLocalLaborPower:SetText("")
      rewardLocalLaborPower:Show(false)
    end
    local honor = info.honor
    if honor ~= nil and honor ~= 0 then
      local str = string.format("%s %s|h%d;", GetUIText(COMMON_TEXT, "honor_point"), blueHexColor, honor)
      SetLastTarget(rewardHonorPoint)
      rewardHonorPoint:SetText(str)
      rewardHonorPoint:Show(true)
    else
      rewardHonorPoint:SetText("")
      rewardHonorPoint:Show(false)
    end
    local crime = info.crime
    if crime ~= nil and crime ~= 0 then
      local str = string.format("%s %s|d%d;", locale.money.dishonor, blueHexColor, crime)
      SetLastTarget(rewardDisHonorPoint)
      rewardDisHonorPoint:SetText(str)
      rewardDisHonorPoint:Show(true)
    else
      rewardDisHonorPoint:SetText("")
      rewardDisHonorPoint:Show(false)
    end
    local livingPoint = info.living
    if livingPoint ~= nil and livingPoint ~= 0 then
      local str = string.format("%s %s%s", locale.questContext.livingPoint, blueHexColor, F_MONEY:GetCostStringByCurrency(CURRENCY_LIVING_POINT, livingPoint))
      SetLastTarget(rewardLivingPoint)
      rewardLivingPoint:SetText(str)
      rewardLivingPoint:Show(true)
    else
      rewardLivingPoint:SetText("")
      rewardLivingPoint:Show(false)
    end
    local contributionPoint = info.contributionPoint
    if contributionPoint ~= nil and contributionPoint ~= 0 then
      local str = string.format("%s %s|w%d", locale.money.contribution_point, blueHexColor, contributionPoint)
      SetLastTarget(rewardContributionPoint)
      rewardContributionPoint:SetText(str)
      rewardContributionPoint:Show(true)
    else
      rewardContributionPoint:SetText("")
      rewardContributionPoint:Show(false)
    end
    local actabilityInfo = info.actabilityInfo
    if actabilityInfo ~= nil and actabilityInfo.point ~= 0 then
      local str = string.format("%s %s %s%d", actabilityInfo.name, locale.skill.actabilityButtonText, blueHexColor, actabilityInfo.point)
      SetLastTarget(rewardActability)
      rewardActability:SetText(str)
      rewardActability:Show(true)
    else
      rewardActability:SetText("")
      rewardActability:Show(false)
    end
    local archePassPoint = info.archePassPoint
    if archePassPoint ~= nil and archePassPoint ~= 0 then
      local str = string.format("%s %s|,%s;", GetCommonText("arche_pass_point"), blueHexColor, tostring(archePassPoint))
      SetLastTarget(rewardArchePassPoint)
      rewardArchePassPoint:SetText(str)
      rewardArchePassPoint:Show(true)
    else
      rewardArchePassPoint:SetText("")
      rewardArchePassPoint:Show(false)
    end
    for i = 1, #wnd.rewardItemBtns do
      if i <= #info.items then
        if info.items[i].itemType ~= 0 then
          local itemType = info.items[i].itemType
          local itemCount = info.items[i].itemCount
          local rewardItemBtn = wnd.rewardItemBtns[i]
          local itemInfo = X2Item:GetItemInfoByType(itemType)
          rewardItemBtn:SetInfo(itemInfo)
          rewardItemBtn:Show(true)
          rewardItemBtn.name:SetText(itemInfo.name)
          rewardItemBtn.name:Show(true)
          if itemCount ~= nil and itemCount > 1 then
            rewardItemBtn.name:AddAnchor("LEFT", rewardItemBtn, "RIGHT", 5, -5)
            rewardItemBtn.count:Show(true)
            rewardItemBtn.count:SetText(string.format("X %d", itemCount))
          else
            rewardItemBtn.name:AddAnchor("LEFT", rewardItemBtn, "RIGHT", 5, 0)
            rewardItemBtn.count:Show(false)
          end
          if lastTarget == rewardTitle then
            rewardItemBtn:AddAnchor("TOPLEFT", lastTarget, "BOTTOMLEFT", 0, yOffset)
          else
            rewardItemBtn:AddAnchor("TOPLEFT", lastTarget, "BOTTOMLEFT", 0, yOffset)
          end
          lastTarget = rewardItemBtn
        else
          wnd.rewardItemBtns[i]:Show(false)
        end
      else
        wnd.rewardItemBtns[i]:Show(false)
      end
    end
    if lastTarget == rewardTitle then
      wnd:SetHeight(0)
      wnd:Show(false)
    else
      local _, rY = wnd:GetOffset()
      local _, tY = lastTarget:GetOffset()
      local height = tY + lastTarget:GetHeight() - rY
      wnd:SetHeight(height)
      wnd:Show(true)
    end
  end
  return wnd
end
function CreateEventCenterDescWnd(id, parent, layoutData, listWnd)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:SetExtent(eventcenterLocale.width.eventInfo.desc, 485)
  local period = W_ETC.CreatePeriodWidget("period", wnd)
  period:AddAnchor("TOPLEFT", wnd, 0, 20)
  local titleWnd = parent:CreateChildWidget("emptywidget", "titleWnd", 0, true)
  titleWnd:SetExtent(wnd:GetWidth(), 75)
  titleWnd:AddAnchor("TOPLEFT", wnd, 0, 50)
  local icon = wnd:CreateDrawable(TEXTURE_PATH.EVENT_CENTER_INFO_ICON, "icon_event", "background")
  icon:AddAnchor("TOPLEFT", titleWnd, 0, 0)
  local title = titleWnd:CreateChildWidget("label", "title", 0, true)
  title:SetExtent(titleWnd:GetWidth() - icon:GetWidth() - MARGIN.WINDOW_SIDE / 2, FONT_SIZE.MIDDLE)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetFont(FONT_PATH.SUB, FONT_SIZE.XLARGE)
  title.style:SetColorByKey("middle_title")
  title:AddAnchor("LEFT", icon, "RIGHT", 0, 0)
  title.style:SetEllipsis(true)
  wnd.title = title
  local originSetTextFunc = title.SetText
  function title:SetText(text)
    originSetTextFunc(title, text)
    local function OnEnter(self)
      if self.style:GetTextWidth(text) < self:GetWidth() then
        return
      end
      SetTooltip(text, self)
    end
    title:SetHandler("OnEnter", OnEnter)
  end
  local bg = CreateContentBackground(wnd, "TYPE10", "brown")
  bg:AddAnchor("TOPLEFT", titleWnd, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", titleWnd, 0, 0)
  wnd.bg = bg
  local scrollWnd = CreateScrollWindow(wnd, "scrollWnd", 0)
  scrollWnd:AddAnchor("TOPLEFT", icon, "BOTTOMLEFT", 0, 9)
  local body = scrollWnd.content:CreateChildWidget("textbox", "body", 0, true)
  body:AddAnchor("TOPLEFT", scrollWnd.content, 20, 9)
  body:AddAnchor("TOPRIGHT", scrollWnd.content, -20, 0)
  body:SetAutoResize(true)
  body:SetLineSpace(TEXTBOX_LINE_SPACE.LARGE)
  body.style:SetAlign(ALIGN_TOP_LEFT)
  body.style:SetColorByKey("middle_title")
  wnd.body = body
  local rewardWnd = CreateRewardWindow(scrollWnd.content, "rewardWnd", 10)
  rewardWnd:AddAnchor("TOPLEFT", body, "BOTTOMLEFT", 0, 20)
  rewardWnd:AddAnchor("TOPRIGHT", body, "BOTTOMRIGHT", 0, 20)
  wnd.rewardWnd = rewardWnd
  function wnd:UpdateScrollHeight()
    scrollWnd:SetValue(0)
    local offset = 18
    local _, height = F_LAYOUT.GetExtentWidgets(body, rewardWnd)
    scrollWnd:ResetScroll(height + offset)
  end
  local bottomFrame, bottomBtn, bottomText
  if layoutData.bottom then
    local data = layoutData.bottom
    bottomFrame = wnd:CreateChildWidget("emptywidget", "bottomFrame", 0, true)
    bottomFrame:AddAnchor("BOTTOM", wnd, 0, 0)
    bottomFrame:SetWidth(wnd:GetWidth())
    if data.button then
      bottomBtn = bottomFrame:CreateChildWidget("button", "bottomBtn", 0, true)
      bottomBtn:AddAnchor("BOTTOMRIGHT", bottomFrame, 0, 0)
      bottomBtn:SetText(data.button.text)
      bottomBtn:SetStyle("text_default")
      do
        local originWidth = bottomBtn:GetWidth()
        function bottomBtn:OnShow()
          bottomBtn:SetWidth(originWidth)
        end
        bottomBtn:SetHandler("OnShow", bottomBtn.OnShow)
        function bottomBtn:OnHide()
          bottomBtn:SetWidth(0)
        end
        bottomBtn:SetHandler("OnHide", bottomBtn.OnHide)
        if data.button.bottomText then
          local textWidth = bottomFrame:GetWidth() - bottomBtn:GetWidth() - 15
          bottomText = bottomFrame:CreateChildWidget("textbox", "bottomText", 0, true)
          bottomText:SetAutoResize(true)
          bottomText:SetExtent(textWidth, FONT_SIZE.MIDDLE)
          bottomText.style:SetAlign(ALIGN_CENTER)
          bottomText.style:SetFontSize(FONT_SIZE.MIDDLE)
          bottomText.style:SetColorByKey("default")
          bottomText:SetText(data.button.bottomText)
          bottomText:AddAnchor("RIGHT", bottomBtn, "LEFT", -15, 0)
        end
      end
    end
    function bottomFrame:UpdateHeight()
      local h = 0
      if bottomBtn and bottomBtn:IsVisible() then
        local _h = bottomBtn:GetHeight()
        if h < _h then
          h = _h
        end
      end
      if bottomText and bottomText:IsVisible() then
        local _h = bottomText:GetHeight()
        if h < _h then
          h = _h
        end
      end
      bottomFrame:SetHeight(h)
    end
    bottomFrame:UpdateHeight()
  end
  if bottomFrame then
    scrollWnd:AddAnchor("BOTTOMRIGHT", bottomFrame, "TOPRIGHT", 0, -25)
  else
    scrollWnd:AddAnchor("BOTTOMRIGHT", wnd, "BOTTOMRIGHT", 0, -25)
  end
  wnd.bottomBtn = bottomBtn
  wnd:Show(false)
  wnd:AddAnchor("TOPLEFT", listWnd, "TOPRIGHT", MARGIN.WINDOW_SIDE / 2, 0)
  return wnd
end
function CreateEventCenterListWnd(id, parent, data)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local title = wnd:CreateChildWidget("label", "title", 0, true)
  title:SetAutoResize(true)
  title:SetHeight(FONT_SIZE.LARGE)
  title.style:SetFontSize(FONT_SIZE.LARGE)
  title.style:SetColorByKey("middle_title")
  title:AddAnchor("TOPLEFT", wnd, 9, 20)
  title:SetText(data.title)
  if data.filter then
    local filterBtn = W_CTRL.CreateComboBox("filterBtn", wnd)
    filterBtn:AddAnchor("TOPRIGHT", wnd, -9, 14)
    filterBtn:SetEllipsis(true)
    filterBtn:ShowDropdownTooltip(true)
    filterBtn:SetWidth(100)
    local filterData = data.filter
    if filterData.datas then
      filterBtn:AppendItems(filterData.datas)
    end
  end
  local listWnd = W_CTRL.CreateScrollListBox("list", wnd, wnd)
  wnd.listWnd = listWnd
  listWnd:AddAnchor("TOPLEFT", wnd, 0, 49)
  listWnd:AddAnchor("BOTTOMRIGHT", wnd, 0, 0)
  listWnd.content.itemStyle:SetFontSize(FONT_SIZE.LARGE)
  listWnd.content:SetHeight(FONT_SIZE.MIDDLE)
  listWnd.content.itemStyle:SetAlign(ALIGN_LEFT)
  listWnd.content.itemStyleSub:SetFontSize(FONT_SIZE.SMALL)
  listWnd.content:ShowAutoTooltip(true)
  listWnd.content:SetTreeTypeIndent(true, 0, 0)
  listWnd:SetTreeImage()
  local rightInset = 5
  if data.inProgress then
    local progressData = data.inProgress
    local GetRightInset = function(style, datas)
      local longestWidth = 0
      for _, v in pairs(datas) do
        local progressText = v.text
        local textWidth = style:GetTextWidth(progressText)
        if longestWidth < textWidth then
          longestWidth = textWidth
        end
      end
      return longestWidth
    end
    rightInset = GetRightInset(listWnd.content.itemStyleSub, progressData.datas)
    listWnd.content:SetSubTextOffset(rightInset, 0, false)
    listWnd.content:SetSubTextOffset(rightInset, 0, true)
  end
  listWnd.content:SetInset(5, 5, rightInset, 5)
  wnd:SetExtent(eventcenterLocale.width.eventInfo.list, 485)
  wnd:AddAnchor("TOPLEFT", parent, 0, 10)
  return wnd
end
