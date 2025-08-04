local FormatRemainTime = function(msec)
  if msec <= 0 then
    return ""
  end
  local timeStr = ""
  local key = ""
  msec = msec >= 0 and msec or 0
  if msec >= 3600000 then
    timeStr = tostring(math.ceil(msec / 3600000))
    key = "hour"
  elseif msec >= 60000 then
    timeStr = tostring(math.ceil(msec / 60000))
    key = "minute"
  elseif msec > 0 then
    timeStr = tostring(math.ceil(msec / 1000))
    key = "second"
  end
  return X2Locale:LocalizeUiText(TIME, key, timeStr)
end
function CreateInfomation(id, wnd)
  SetViewOfExpeditionInfomation(id, wnd)
  local frame = wnd.frame
  local IR = GetInterestList()
  for i = 1, #IR do
    local icon = frame.interestIcon[i]
    local function SettingInterestTooltip(widget)
      local function OnEnter(self)
        SetTooltip(X2Locale:LocalizeUiText(COMMON_TEXT, string.format("expedition_interest_%s", IR[i])), self)
      end
      widget:SetHandler("OnEnter", OnEnter)
    end
    SettingInterestTooltip(icon)
  end
  local expedMgrWnd = wnd:GetParent():GetParent()
  local historyWnd = CreateExpeditionHistoryWindow("historyWnd", expedMgrWnd)
  wnd.historyWnd = historyWnd
  local function SetExpeditionWarState()
    local expdWarState = X2Faction:GetExpeditionWarState()
    if expdWarState == "possible_war" then
      frame.battleCond:Set("possible")
    elseif expdWarState == "war" then
      frame.battleCond:Set("doing")
    else
      frame.battleCond:Set("protecting")
    end
  end
  frame.remainTime = 0
  local function UpdateRemainTime(time)
    frame.battleRemain:SetText(FormatRemainTime(time))
  end
  function frame.battleRemain:OnUpdateTime(dt)
    frame.remainTime = frame.remainTime - dt
    if frame.remainTime <= 0 then
      UpdateRemainTime(0)
      if self:HasHandler("OnUpdate") == true then
        self:ReleaseHandler("OnUpdate")
      end
      SetExpeditionWarState()
    else
      UpdateRemainTime(frame.remainTime)
    end
  end
  local function FillRemainTime()
    frame.remainTime = X2Faction:GetMyExpeditionProtectionTime() * 1000
    local protectButtonShow = false
    if frame.remainTime == 0 then
      UpdateRemainTime(0)
      if frame.battleRemain:HasHandler("OnUpdate") == true then
        frame.battleRemain:ReleaseHandler("OnUpdate")
      end
    else
      if frame.battleRemain:HasHandler("OnUpdate") == false then
        frame.battleRemain:SetHandler("OnUpdate", frame.battleRemain.OnUpdateTime)
      end
      if X2Faction:IsMyRoleExpeditionOwner() == true then
        protectButtonShow = true
      end
    end
    if frame.disableProtectButton:IsVisible() ~= protectButtonShow then
      frame.disableProtectButton:Show(protectButtonShow)
    end
    SetExpeditionWarState()
  end
  local function FillExpeditionRecord()
    local win, lose, draw = X2Faction:GetExpeditionRecord()
    frame.battleLabel:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_war_record", tostring(win), tostring(lose), tostring(draw)))
  end
  local unableLevelup = false
  function wnd:FillInfoData()
    local exped = X2Faction:GetMyExpeditionInfo()
    if exped == nil then
      return
    end
    frame.controlButton:Show(X2Faction:IsMyRoleExpeditionOwner())
    wnd.memoWindow.writeButton:Show(X2Faction:IsMyRoleExpeditionOwner())
    if X2Player:GetFeatureSet().guildBank then
      frame.guildFunctionsButton:Show(true)
    else
      frame.guildFunctionsButton:Show(false)
    end
    frame.guildFunctionsButton:Enable(X2Faction:IsGuildFunctionsUnlocked())
    if exped.interest ~= nil then
      self.frame.interest = exped.interest
      wnd:ShowInterest()
    end
    if exped.memoContent ~= nil then
      wnd.memoWindow.memoContent.editbox:SetText(exped.memoContent)
    else
      wnd.memoWindow.memoContent.editbox:SetText("")
    end
    self.noticeSection:FillNotice(exped.notice)
    self.noticeSection:UpdateEditButton()
    self.infoSection:Fill(exped)
    frame.contributionLabel:SetText(string.format("|w%s", exped.contributionPoint or "0"))
    local contributionStr = ""
    local contributionStrTip = ""
    if exped.maxContributionPoint == 0 then
      contributionStr = GetUIText(COMMON_TEXT, "portal_indun_entrance_unlimited")
    else
      local color = F_COLOR.GetColor("default", true)
      if exped.dailyContributionPoint >= exped.maxContributionPoint then
        color = F_COLOR.GetColor("red", true)
        contributionStrTip = GetUIText(COMMON_TEXT, "no_additional_acquisition_today")
      end
      contributionStr = F_TEXT.SetSlashFormat(string.format("%s%s|r", color, F_TEXT.SetCommaFormat(exped.dailyContributionPoint)), string.format("|w%s", exped.maxContributionPoint or "0"))
    end
    frame.infomationWin:UpdateRow("dailyContribution", {
      value = {
        string = contributionStr,
        [W_MODULE.ATTRIBUTE.TOOLTIP] = contributionStrTip
      }
    })
    local online, total = X2Faction:GetExpeditionMemberCount()
    local levelInfo = X2Faction:GetExpeditionLevelInfo(X2Faction:GetMyExpeditionLevel())
    local memeberStr = levelInfo ~= nil and F_TEXT.SetSlashFormat(tostring(total), levelInfo.memberLimit) or tostring(total)
    frame.infomationWin:UpdateRow("myMembers", {
      value = {string = memeberStr}
    })
    frame.infomationWin:UpdateRow("myBoss", {
      value = {
        string = X2Faction:GetMyExpeditionOwnerName()
      }
    })
    frame.infomationWin:UpdateRow("belongedFaction", {
      value = {
        string = X2Faction:GetFactionName(X2Faction:GetMyTopLevelFactionFromExpedition(), false)
      }
    })
    FillRemainTime()
    FillExpeditionRecord()
    local expeditionBuffs = X2Faction:GetExpeditionBuffs(X2Faction:GetMyExpeditionId())
    local buffIconData = {}
    for i = 1, #expeditionBuffs do
      local buff = expeditionBuffs[i]
      local data = {
        info = buff,
        stack = {
          buff.grade,
          buff.maxGrade
        }
      }
      table.insert(buffIconData, data)
    end
    frame.buffWin:SetData({
      iconGroupInfo = {
        iconType = "textureWithCoords",
        iconInfo = buffIconData,
        newLineCount = 5,
        [W_MODULE.ATTRIBUTE.ICON_SIZE] = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_58),
        [W_MODULE.ATTRIBUTE.ICON_GAP] = 11,
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT
      }
    })
    if X2Faction:GetExpeditionHouseId() == 0 then
      frame.housingWin:Show(false)
      frame.emptyHousingWin:Show(true)
      frame.expeditionPortalButton:Enable(false)
    else
      frame.housingWin:Show(true)
      frame.emptyHousingWin:Show(false)
      frame.expeditionPortalButton:Enable(true)
    end
  end
  function wnd:UpdateTaxInfo()
    local houseInfo = X2Faction:GetExpeditionHouseInfo()
    frame.housingWin:UpdateRow("name", {
      value = {
        string = houseInfo.name
      }
    })
    frame.housingWin.locationLabel:SetText(houseInfo.zoneName)
    frame.housingWin.mapButton:ReleaseHandler("OnClick")
    local function MapButtonClick()
      worldmap:ToggleMapWithLocation(houseInfo.zoneId, houseInfo.x, houseInfo.y, houseInfo.z)
    end
    frame.housingWin.mapButton:SetHandler("OnClick", MapButtonClick)
    local str = GetHouseTaxString(wnd.taxInfo)
    if str ~= nil then
      frame.housingWin:UpdateRow("paymentTax", {
        value = {string = str}
      })
    end
    local paidStr = GetHousePaidString(wnd.taxInfo)
    if paidStr ~= nil then
      frame.housingWin:UpdateRow("checkPayment", {
        value = {string = paidStr}
      })
    end
    local dueDateName, dueDate = GetHouseDueString(wnd.taxInfo)
    if dueDateName ~= nil then
      frame.housingWin:UpdateRow("dueDate", {
        title = {string = dueDateName},
        value = {string = dueDate}
      })
    end
  end
  function wnd:SetViewOffInfomationHandler()
    local frame = self.frame
    function frame.memoButton:OnClick()
      wnd.memoWindow:Show(not wnd.memoWindow:IsVisible())
    end
    frame.memoButton:SetHandler("OnClick", frame.memoButton.OnClick)
    local gfbutton = frame.guildFunctionsButton
    function gfbutton:OnClick()
      wnd.guildFunctionsWindow:Show(not wnd.guildFunctionsWindow:IsVisible())
    end
    gfbutton:SetHandler("OnClick", gfbutton.OnClick)
    function gfbutton:OnEnter()
      if gfbutton:IsEnabled() == false then
        SetTooltip(GetUIText(COMMON_TEXT, "expedition_func_locked"), gfbutton)
      end
    end
    gfbutton:SetHandler("OnEnter", gfbutton.OnEnter)
    function gfbutton:OnLeave()
      if gfbutton:IsEnabled() == false then
        HideTooltip()
      end
    end
    gfbutton:SetHandler("OnLeave", gfbutton.OnLeave)
    local function EffectInfoButtonOnClick()
      wnd.buffWindow:Show(not wnd.buffWindow:IsVisible())
    end
    frame.expeditionBuffButton:SetHandler("OnClick", EffectInfoButtonOnClick)
    local ShopButtonOnClick = function()
      DirectOpenStore(SHOP_OPEN_CONTRIBUTION)
    end
    frame.shopButton:SetHandler("OnClick", ShopButtonOnClick)
    function frame.controlButton:OnClick()
      local interestWindow = wnd.interestWindow
      if interestWindow:IsVisible() then
        interestWindow:Show(false)
      else
        interestWindow:Show(true)
        if frame.interest ~= nil then
          interestWindow:SetInterest(frame.interest)
        end
      end
    end
    frame.controlButton:SetHandler("OnClick", frame.controlButton.OnClick)
    local function PortalListButtonOnClick()
      wnd.portalWindow.expeditionOwner = X2Faction:IsMyRoleExpeditionOwner()
      wnd.portalWindow.interactionDoodad = false
      wnd.portalWindow:Show(not wnd.portalWindow:IsVisible())
    end
    frame.expeditionPortalButton:SetHandler("OnClick", PortalListButtonOnClick)
    local function OnEnterExpeditionPortal()
      if X2Faction:GetExpeditionHouseId() == 0 then
        SetTooltip(X2Locale:LocalizeUiText(TOOLTIP_TEXT, "expedition_portal_no_house_tooptip"), frame.expeditionPortalButton)
      else
        local displayTime = X2Faction:GetDisplayPortalTime()
        if displayTime > 0 then
          local str = string.format("%s %s", GetUIText(TOOLTIP_TEXT, "left_time"), MakeTimeString(displayTime))
          SetTooltip(X2Locale:LocalizeUiText(TOOLTIP_TEXT, "expedition_portal_activate_tooptip", str), frame.expeditionPortalButton)
        else
          SetTooltip(X2Locale:LocalizeUiText(TOOLTIP_TEXT, "expedition_portal_deactivate_tooptip"), frame.expeditionPortalButton)
        end
      end
    end
    frame.expeditionPortalButton:SetHandler("OnEnter", OnEnterExpeditionPortal)
    local IR = GetInterestList()
    function self:SetInterest(value)
      X2Faction:SetMyExpeditionInterest(value)
    end
    function self:ShowInterest()
      local lastIcon
      for i = 1, #IR do
        local icon = frame.interestIcon[i]
        icon:Show(false)
        icon:RemoveAllAnchors()
        if frame.interest[i] == 1 then
          icon:Show(true)
          if lastIcon == nil then
            icon:AddAnchor("LEFT", frame.interestWidget, 0, 0)
          else
            icon:AddAnchor("LEFT", lastIcon, "RIGHT", 0, 0)
          end
          lastIcon = icon
        end
      end
    end
    function frame.disableProtectButton:OnClick()
      ShowCancelProtectionDialog()
    end
    frame.disableProtectButton:SetHandler("OnClick", frame.disableProtectButton.OnClick)
    function frame.historyButton:OnClick()
      historyWnd:Show(not historyWnd:IsVisible())
    end
    frame.historyButton:SetHandler("OnClick", frame.historyButton.OnClick)
  end
  wnd:SetViewOffInfomationHandler()
  local function OnExpeditionWarSetProtectDate()
    FillRemainTime()
  end
  UIParent:SetEventHandler("EXPEDITION_WAR_SET_PROTECT_DATE", OnExpeditionWarSetProtectDate)
end
