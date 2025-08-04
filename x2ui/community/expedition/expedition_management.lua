local expedMgmt = {}
local VIEW = EXPEDITION_TAB_MENU_IDX
local reservedOpenTabIdx
function GetExpeditionTabWindow(enumVal)
  return expedMgmt.tab.window[GetExpeiditonTabIdx(enumVal)]
end
local function HideAllExpeditionWnd()
  local infoTabWnd = GetExpeditionTabWindow(VIEW.INFORMATION)
  infoTabWnd.interestWindow:Show(false)
  infoTabWnd.buffWindow:Show(false)
  infoTabWnd.buffGuideWindow:Show(false)
  infoTabWnd.historyWnd:Show(false)
  infoTabWnd.memoWindow:Show(false)
  infoTabWnd.guildFunctionsWindow:Show(false)
  GetExpeditionTabWindow(VIEW.RECRUIT).HideWindow()
end
function CreateExpeditionFrame(id, wnd)
  CreateExpdMgmtTab(id, wnd)
  expedMgmt = wnd
  CreateInfomation("infomation", wnd.tab.window[GetExpeiditonTabIdx(VIEW.INFORMATION)])
  CreateInfomationSub(wnd.tab.window[GetExpeiditonTabIdx(VIEW.INFORMATION)])
  if GetExpeiditonTabIdx(VIEW.BARRACK) ~= nil then
    CreateWebBrowser("webbrowser", wnd.tab.window[GetExpeiditonTabIdx(VIEW.BARRACK)])
  end
  CreateExpeditionTodayQuest("todayQuest", wnd.tab.window[GetExpeiditonTabIdx(VIEW.QUEST)])
  CreateMemberList("memberList", wnd.tab.window[GetExpeiditonTabIdx(VIEW.MEMBERS)])
  CreateRolePolicy("rolePolicy", wnd.tab.window[GetExpeiditonTabIdx(VIEW.ROLE_POLICY)])
  CreateRecruit("recruit", wnd.tab.window[GetExpeiditonTabIdx(VIEW.RECRUIT)])
  function expedMgmt:ChangeTab(idx)
    local tab = self.tab
    if idx == GetExpeiditonTabIdx(VIEW.INFORMATION) then
      if X2Faction:GetExpeditionHouseId() ~= 0 then
        X2Faction:RequestExpeditionHouseInfo()
      end
      tab.window[idx]:FillInfoData()
    elseif idx == GetExpeiditonTabIdx(VIEW.BARRACK) then
      if X2:IsWebEnable() and localeView.useWebContent then
        tab.window[idx].webBrowser:Show(true)
        tab.window[idx].webBrowser:RequestExpeditionBBS()
      end
    elseif tab.window[idx].RefreshTab ~= nil then
      tab.window[idx]:RefreshTab()
    end
    if idx == GetExpeiditonTabIdx(VIEW.RECRUIT) then
      tab.window[GetExpeiditonTabIdx(VIEW.RECRUIT)].ShowWindow()
    else
      tab.window[GetExpeiditonTabIdx(VIEW.RECRUIT)].HideWindow()
    end
    HideAllExpeditionWnd()
  end
  function expedMgmt.tab:OnTabChangedProc(selected)
    expedMgmt:ChangeTab(selected)
  end
  function wnd:OnShow()
    local hasExpedition = X2Faction:GetMyExpeditionId() ~= 0
    for i = 1, #expedMgmt.tab.window do
      expedMgmt.tab:EnableTab(i, hasExpedition)
    end
    local idx = GetExpeiditonTabIdx(VIEW.RECRUIT)
    if hasExpedition and X2Faction:IsExpedInfoLoaded() then
      if reservedOpenTabIdx then
        idx = reservedOpenTabIdx
      else
        idx = expedMgmt.tab:GetSelectedTab()
        while not EXPEDITION_TAB_MENU_TABLE[idx].enable do
          idx = idx + 1 > #expedMgmt.tab.window and 1 or idx + 1
        end
      end
    end
    expedMgmt:ChangeTab(idx)
    expedMgmt.tab:SelectTab(idx)
    reservedOpenTabIdx = nil
  end
  wnd:SetHandler("OnShow", wnd.OnShow)
  function wnd:OnHide()
    local tab = self.tab
    if X2:IsWebEnable() and localeView.useWebContent then
      local idx = GetExpeiditonTabIdx(VIEW.BARRACK)
      if idx ~= nil then
        tab.window[idx].webBrowser:Show(false)
      end
    end
    HideAllExpeditionWnd()
  end
  expedMgmt:SetHandler("OnHide", expedMgmt.OnHide)
  function expedMgmt:SetTabHandler()
    local tab = self.tab
    local SetWebBrowserHandler = function(webBrowser1, webBrowser2)
      local SetHandler = function(wb)
        wb:SetHandler("OnEnter", function()
          wb:SetFocus()
        end)
        wb:SetHandler("OnLeave", function()
          wb:ClearFocus()
        end)
        local events = {
          WEB_BROWSER_ESC_EVENT = function(browser)
            if browser == wb then
              ADDON:ShowContent(UIC_COMMUNITY, false)
            end
          end
        }
        wb:SetHandler("OnEvent", function(this, event, ...)
          events[event](...)
        end)
        wb:RegisterEvent("WEB_BROWSER_ESC_EVENT")
      end
      if webBrowser1 ~= nil then
        SetHandler(webBrowser1)
      end
      if webBrowser2 ~= nil then
        SetHandler(webBrowser2)
      end
    end
    if GetExpeiditonTabIdx(VIEW.BARRACK) ~= nil then
      SetWebBrowserHandler(tab.window[GetExpeiditonTabIdx(VIEW.BARRACK)].webBrowser)
    end
  end
  expedMgmt:SetTabHandler()
  local events = {
    EXPEDITION_MANAGEMENT_POLICY_CHANGED = function()
      if X2Faction:GetMyExpeditionId() == 0 then
        return
      end
      local memberListTab = GetExpeditionTabWindow(VIEW.MEMBERS)
      local rolePolicyTab = GetExpeditionTabWindow(VIEW.ROLE_POLICY)
      if memberListTab:IsVisible() then
        memberListTab:OnChangePolicy()
      elseif rolePolicyTab:IsVisible() then
        rolePolicyTab:OnChangePolicy()
      end
    end,
    EXPEDITION_MANAGEMENT_UPDATED = function()
      if X2Faction:GetMyExpeditionId() == 0 then
        return
      end
      if expedMgmt:IsVisible() == false then
        return
      end
      if X2Player:GetFeatureSet().expeditionLevel == true then
        local infoTab = GetExpeditionTabWindow(VIEW.INFORMATION)
        if infoTab:IsVisible() == true then
          infoTab:FillInfoData()
          return
        end
      end
      local memberListTab = GetExpeditionTabWindow(VIEW.MEMBERS)
      if memberListTab:IsVisible() == false then
        return
      end
      memberListTab:RequestMemberInfo()
    end,
    EXPEDITION_MANAGEMENT_MEMBERS_INFO = function(totalCount, startIndex, memberInfos)
      if X2Faction:GetMyExpeditionId() == 0 then
        return
      end
      local memberListTab = GetExpeditionTabWindow(VIEW.MEMBERS)
      memberListTab:FillMemberData(totalCount, startIndex + 1, memberInfos)
    end,
    EXPEDITION_MANAGEMENT_ROLE_CHANGED = function()
      if X2Faction:GetMyExpeditionId() == 0 then
        return
      end
      local memberListTab = expedMgmt.tab.window[VIEW.MEMBERS]
      local rolePolicyTab = expedMgmt.tab.window[VIEW.ROLE_POLICY]
      if memberListTab:IsVisible() then
        memberListTab:OnChangePolicy()
      elseif rolePolicyTab:IsVisible() then
        rolePolicyTab:OnChangePolicy()
      end
      if X2Player:GetFeatureSet().expeditionLevel == true then
        local infoTab = GetExpeditionTabWindow(VIEW.INFORMATION)
        if infoTab then
          infoTab.noticeSection:UpdateEditButton()
        end
      end
    end,
    EXPEDITION_MANAGEMENT_MEMBER_NAME_CHANGED = function()
      if X2Faction:GetMyExpeditionId() == 0 then
        return
      end
      local memberListTab = GetExpeditionTabWindow(VIEW.MEMBERS)
      if memberListTab:IsVisible() then
        memberListTab:RequestMemberInfo()
      end
    end,
    EXPEDITION_BUFF_CHANGE = function(expedition, buff, before, after)
      if X2Faction:GetMyExpeditionId() ~= expedition then
        local recruitTab = GetExpeditionTabWindow(VIEW.RECRUIT)
        if recruitTab == nil or not recruitTab:IsVisible() then
          return
        end
        local buffs = X2Faction:GetExpeditionBuffs(expedition)
        recruitTab.expeditionBuffs[expedition] = buffs
        if recruitTab.buffWindow and recruitTab.buffWindow:IsVisible() and recruitTab.buffWindow.expeditionId == expedition then
          recruitTab.buffWindow:SetData(buffs)
        end
        return
      end
      local infoTab = GetExpeditionTabWindow(VIEW.INFORMATION)
      if infoTab:IsVisible() then
        infoTab:FillInfoData()
      end
      if infoTab.buffWindow:IsVisible() == true then
        infoTab.buffWindow:RefreshLeftList()
      end
      if buff == nil or (not before or before == 0) and (not after or after == 0) then
        return
      end
      local currentGrade = X2Faction:GetExpeditionBuffAndGrade(buff, before)
      local nextGrade = X2Faction:GetExpeditionBuffAndGrade(buff, after)
      if not (currentGrade and nextGrade) or not nextGrade.tooltipText then
        return
      end
      local function DialogHandler(dialog)
        dialog:UseExpandWidth()
        dialog:SetTitle(GetCommonText("expedition_buff_up_title"))
        dialog:SetWindowModal(false)
        local headerTable = W_MODULE:Create("headerTable", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
          [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
        })
        dialog:RegisterStack(headerTable)
        headerTable:AddOrUpdateRow("before", {
          title = {
            string = GetCommonText("expedition_buff_up_before")
          },
          value = {
            string = currentGrade.tooltipText and GetCommonText("expedition_buff_step_template", currentGrade.grade, currentGrade.tooltipText) or "-"
          }
        })
        headerTable:AddOrUpdateRow("after", {
          title = {
            string = GetCommonText("expedition_buff_up_after")
          },
          value = {
            string = GetCommonText("expedition_buff_step_template", nextGrade.grade, nextGrade.tooltipText)
          }
        })
      end
      X2DialogManager:RequestDialog(DialogHandler, infoTab.buffWindow:GetId(), {
        buttonType = DBT_OK,
        name = "expedition_buff_change_dlg"
      })
    end,
    HOUSE_TAX_INFO = function(_, _2, taxString, dueTime, _3, weeksWithoutPay, weeksPrepay, isAlreadyPaid, isHeavyTaxHouse, monopolyTaxRate, _4, taxType, id)
      if X2Faction:GetExpeditionHouseId() == id then
        local infoTab = GetExpeditionTabWindow(VIEW.INFORMATION)
        if infoTab and infoTab:IsVisible() then
          infoTab.taxInfo = {}
          infoTab.taxInfo.taxString = taxString
          infoTab.taxInfo.dueTime = dueTime
          infoTab.taxInfo.weeksWithoutPay = weeksWithoutPay
          infoTab.taxInfo.weeksPrepay = weeksPrepay
          infoTab.taxInfo.isAlreadyPaid = isAlreadyPaid
          infoTab.taxInfo.isHeavyTaxHouse = isHeavyTaxHouse
          infoTab.taxInfo.taxType = taxType
          infoTab:UpdateTaxInfo()
        end
      end
    end,
    EXPEDITION_INFO_CLEAR = function()
      if expedMgmt:IsVisible() then
        expedMgmt:OnShow()
      end
    end
  }
  expedMgmt:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(expedMgmt, events)
  return wnd
end
DominionGuardTowerStateNoticeKey = {
  "siege_alert_guard_tower_1st_attack",
  "siege_alert_guard_tower_below_75",
  "siege_alert_guard_tower_below_50",
  "siege_alert_guard_tower_engravable",
  "siege_alert_engraving_started",
  "siege_alert_engraving_stopped",
  "siege_alert_engraving_succeeded"
}
function ToggleExpeditionAssignmentWithQuest(qType)
  local featureSet = X2Player:GetFeatureSet()
  if not featureSet.expeditionLevel then
    return
  end
  local qInfo = X2Quest:GetTodayQuestInfo(qType)
  if qInfo == nil then
    return
  end
  reservedOpenTabIdx = GetExpeiditonTabIdx(EXPEDITION_TAB_MENU_IDX.QUEST)
  ToggleCommunityWindow(true, {uic = UIC_EXPEDITION})
  expedMgmt:ChangeTab(EXPEDITION_TAB_MENU_IDX.QUEST)
  local questWindow = GetExpeditionTabWindow(EXPEDITION_TAB_MENU_IDX.QUEST)
  questWindow:ToggleWithQuest(qType)
end
