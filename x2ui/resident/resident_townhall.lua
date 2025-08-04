residentTownhall = {}
residentTownhall = CreateWindow("residentTownhall", "UIParent")
residentTownhall:AddAnchor("CENTER", "UIParent", 0, 0)
residentTownhall:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800), 470)
residentTownhall:SetTitle(GetUIText(COMMON_TEXT, "resident_townhall_title"))
residentTownhall:ApplyUIScale(false)
function residentTownhall:CreateTab(id, parent)
  local tab = W_TAB.CreateTab("tab", parent)
  tab:AddAnchor("TOPLEFT", parent, MARGIN.WINDOW_SIDE, MARGIN.WINDOW_TITLE)
  tab:AddAnchor("BOTTOMRIGHT", parent, -MARGIN.WINDOW_SIDE, 0)
  tab:SetCorner("TOPLEFT")
  local tabTexts = {}
  for i = 1, #RESIDENT_TAB_VIEW do
    table.insert(tabTexts, RESIDENT_TAB_VIEW[i].text)
  end
  tab:AddTabs(tabTexts)
  parent.tab = tab
end
residentTownhall.currMemberIndex = -1
residentTownhall:CreateTab("residentTownhall", residentTownhall)
CreateResidentMemberList("residentTownhall.memberList", residentTownhall.tab.window[RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.MEMBERS)])
CreateResidentInfomation("residentTownhall.infomation", residentTownhall.tab.window[RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.INFORMATION)])
CreateResidentTrades("residentTownhall.trades", residentTownhall.tab.window[RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.TRADES)])
residentTownhall:SetCloseOnEscape(true)
function ToggleResidentTownhallUI(show)
  for i = 1, #residentTownhall.tab.window do
    local enable = RESIDENT_TAB_VIEW[i].enable or false
    residentTownhall.tab:EnableTab(i, enable)
  end
  if show == nil then
    show = not residentTownhall:IsVisible()
  end
  residentTownhall:Show(show)
  if show == true then
    local idx = residentTownhall.tab:GetSelectedTab()
    while not RESIDENT_TAB_VIEW[idx].enable do
      idx = idx + 1 > #residentTownhall.tab.window and 1 or idx + 1
    end
    residentTownhall:ChangeTab(idx)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_RESIDENT_TOWNHALL, ToggleResidentTownhallUI)
function residentTownhall:ChangeTab(idx)
  local tab = self.tab
  if idx == RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.TRADES) then
    X2Resident:RequestHousingTradeList(X2Unit:GetCurrentZoneGroup(), HOUSING_LIST_FILTER_ALL, "")
  elseif tab.window[idx].RefreshTab ~= nil then
    tab.window[idx].RefreshTab()
  end
  for i = 1, #residentTownhall.tab.window do
    if i ~= idx and tab.window[i].HideWindow ~= nil then
      tab.window[i].HideWindow()
    end
  end
end
function residentTownhall:OnHide()
  local tab = self.tab
  for i = 1, #residentTownhall.tab.window do
    if tab.window[i].HideWindow ~= nil then
      tab.window[i].HideWindow()
    end
  end
end
residentTownhall:SetHandler("OnHide", residentTownhall.OnHide)
function residentTownhall:SetTabHandler()
  local tab = self.tab
  function tab:OnTabChangedProc(selected)
    residentTownhall:ChangeTab(selected)
  end
end
residentTownhall:SetTabHandler()
local events = {
  RESIDENT_TOWNHALL = function(info)
    if residentTownhall:IsVisible() == false then
      return
    end
    local infomationTab = residentTownhall.tab.window[RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.INFORMATION)]
    infomationTab:OnFillData(info)
  end,
  RESIDENT_MEMBER_LIST = function(total, start, refresh, members)
    if residentTownhall:IsVisible() == false then
      return
    end
    local memberListTab = residentTownhall.tab.window[RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.MEMBERS)]
    memberListTab:OnFillData(total, start, refresh, members)
  end,
  INTERACTION_END = function()
    ToggleResidentTownhallUI(false)
  end,
  RESIDENT_HOUSING_TRADE_LIST = function(infos, rownum, filter, searchword, refresh)
    if residentTownhall:IsVisible() == false then
      return
    end
    local tradeListTab = residentTownhall.tab.window[RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.TRADES)]
    tradeListTab:OnFillData(infos, rownum, filter, searchword, refresh)
  end
}
residentTownhall:SetHandler("OnEvent", function(this, event, ...)
  events[event](...)
end)
RegistUIEvent(residentTownhall, events)
