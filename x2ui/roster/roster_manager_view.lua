local roster_value = {
  panel_members = 5,
  page_members = 20,
  page_panels = 4,
  page_max = 3,
  tab_members = 50,
  member_max = 100
}
local function CreateMemberPanel(id, parent, topWnd)
  local panelFrame = parent:CreateChildWidget("emptywidget", id, 0, true)
  panelFrame:Show(true)
  panelFrame:SetExtent(277, 148)
  local bg = CreateContentBackground(panelFrame, "TYPE11", "bg_02")
  bg:AddAnchor("TOPLEFT", panelFrame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", panelFrame, 0, 0)
  local numberLabel = panelFrame:CreateChildWidget("label", "numberLabel", 0, true)
  numberLabel:SetExtent(247, 23)
  numberLabel.style:SetAlign(ALIGN_LEFT)
  numberLabel:AddAnchor("TOPLEFT", panelFrame, 15, 5)
  numberLabel.style:SetColorByKey("middle_title")
  numberLabel:SetText("")
  panelFrame.numberLabel = numberLabel
  panelFrame.members = {}
  for i = 1, roster_value.panel_members do
    local checkBtn = CreateCheckButton(string.format("member[%d]", i), panelFrame, {
      textData = {text = "-"}
    })
    panelFrame.members[i] = checkBtn
    panelFrame.members[i]:AddAnchor("TOPLEFT", panelFrame, 15, i * 23 + 5)
    panelFrame.members[i]:Enable(false)
    panelFrame.members[i].member_name = ""
    function checkBtn:CheckBtnCheckChagnedProc(checked)
      topWnd:SelectedMember(panelFrame.members[i].member_name, checked)
    end
  end
  function panelFrame:ResetInfo()
    for i = 1, roster_value.panel_members do
      self.members[i].member_name = ""
      self.members[i]:UpdateText("-")
      self.members[i]:SetChecked(false, false)
      self.members[i]:Enable(false)
    end
  end
  function panelFrame:UpdateInfo(index, name, checked, ctrlLock)
    if index <= 0 or index > #panelFrame.members then
      return
    end
    if name == nil then
      name = "-"
      checked = false
      ctrlLock = false
    end
    panelFrame.members[index].member_name = name
    panelFrame.members[index]:UpdateText(name)
    panelFrame.members[index]:SetChecked(checked, false)
    panelFrame.members[index]:Enable(ctrlLock)
  end
  return panelFrame
end
local function CreateMemberTabWindow(parent)
  local tabWindow = parent:CreateChildWidget("emptywidget", "tabWindow", 0, true)
  tabWindow:Show(true)
  tabWindow:SetExtent(560, 311)
  tabWindow:AddAnchor("TOPLEFT", parent.tab.window[1], 0, 0)
  tabWindow.memberPanel = {}
  for i = 1, roster_value.page_panels do
    tabWindow.memberPanel[i] = CreateMemberPanel(string.format("memberPanel[%d]", i), tabWindow, parent)
    tabWindow.memberPanel[i]:Show(false)
  end
  tabWindow.memberPanel[1]:AddAnchor("TOPLEFT", tabWindow, 0, 10)
  tabWindow.memberPanel[2]:AddAnchor("TOPRIGHT", tabWindow, 0, 10)
  tabWindow.memberPanel[3]:AddAnchor("BOTTOMLEFT", tabWindow, 0, 0)
  tabWindow.memberPanel[4]:AddAnchor("BOTTOMRIGHT", tabWindow, 0, 0)
  parent.tab.window[1].memberTabWnd = tabWindow
  parent.tab.window[1].curPage = 1
  parent.tab.window[1].members = {}
  parent.tab.window[1].prevmembers = {}
  parent.tab.window[2].memberTabWnd = tabWindow
  parent.tab.window[2].curPage = 1
  parent.tab.window[2].members = {}
  parent.tab.window[2].prevmembers = {}
  for i = 1, roster_value.tab_members do
    parent.tab.window[1].members[i] = {
      id = nil,
      name = nil,
      selected = false
    }
    parent.tab.window[2].members[i] = {
      id = nil,
      name = nil,
      selected = false
    }
    parent.tab.window[1].prevmembers[i] = {
      id = nil,
      name = nil,
      selected = false
    }
    parent.tab.window[2].prevmembers[i] = {
      id = nil,
      name = nil,
      selected = false
    }
  end
  function tabWindow:ResetMemberPanel()
    for i = 1, roster_value.page_panels do
      self.memberPanel[i]:ResetInfo()
      self.memberPanel[i]:Show(false)
    end
  end
  function tabWindow:ChangeInfo(tabWnd, ctrlLock)
    if tabWnd == nil then
      return
    end
    local index = 0
    local visible = false
    for i = 1, roster_value.page_panels do
      self.memberPanel[i]:ResetInfo()
      self.memberPanel[i]:Show(false)
      if tabWnd.curPage ~= nil and tabWnd.members ~= nil then
        visible = true
        if tabWnd.curPage == roster_value.page_max and (i == 3 or i == 4) then
          visible = false
        end
        if visible == true then
          self.memberPanel[i]:Show(true)
          self.memberPanel[i].numberLabel:SetText(string.format("%s%d", locale.raid.party, (tabWnd.curPage - 1) * 4 + i))
          for j = 1, roster_value.panel_members do
            index = (tabWnd.curPage - 1) * roster_value.page_members + (i - 1) * roster_value.panel_members + j
            if index <= roster_value.member_max and tabWnd.members[index].name ~= nil then
              self.memberPanel[i]:UpdateInfo(j, tabWnd.members[index].name, tabWnd.members[index].selected, ctrlLock)
            end
          end
        end
      end
    end
  end
  return tabWindow
end
function SetViewOfRosterManagerWindow(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = CreateWindow(id, parent)
  function window:MakeOriginWindowPos()
    if window == nil then
      return
    end
    window:RemoveAllAnchors()
    window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600), 450)
    window:AddAnchor("CENTER", parent, 0, 0)
  end
  window:MakeOriginWindowPos()
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600), 450)
  window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_load_title"))
  window.rosterInfos = nil
  window.loadRosterId = nil
  window.roleType = nil
  local mailSendingPolicy = X2Roster:GetGroupMailSendingPolicyInfo()
  local description = window:CreateChildWidget("textbox", "description", 0, false)
  description:SetAutoResize(true)
  description:SetExtent(560, FONT_SIZE.MIDDLE)
  description.style:SetAlign(ALIGN_CENTER)
  description:AddAnchor("TOPLEFT", window, 20, 50)
  description.style:SetColorByKey("default")
  description:SetText(GetCommonText("roster_load_desc", mailSendingPolicy.minSize, mailSendingPolicy.coolTime, mailSendingPolicy.dailyUseCnt))
  local deleteButton = window:CreateChildWidget("button", "deleteButton", 0, true)
  deleteButton:AddAnchor("TOPRIGHT", description, "BOTTOMRIGHT", 0, 15)
  deleteButton:SetStyle("wastebasket_shape_small")
  local saveButton = window:CreateChildWidget("button", "saveButton", 0, true)
  saveButton:AddAnchor("TOPRIGHT", deleteButton, "TOPLEFT", 0, 0)
  saveButton:SetStyle("save")
  local btnGap = deleteButton:GetWidth() + saveButton:GetWidth()
  local OnRosterDeleteBtnEnter = function(self)
    SetTooltip(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_delete_tooltip"), self)
  end
  deleteButton:SetHandler("OnEnter", OnRosterDeleteBtnEnter)
  local OnRosterSaveBtnEnter = function(self)
    local lpInfo = X2Roster:GetNeedLeadershipPointInfo()
    SetTooltip(GetCommonText("roster_save_tooltip", lpInfo.curLp, lpInfo.periodLp), self)
  end
  saveButton:SetHandler("OnEnter", OnRosterSaveBtnEnter)
  local rosterLabel = window:CreateChildWidget("label", "rosterLabel", 0, true)
  rosterLabel:SetAutoResize(true)
  rosterLabel:SetHeight(FONT_SIZE.LARGE)
  rosterLabel.style:SetAlign(ALIGN_LEFT)
  rosterLabel:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_save_list"))
  rosterLabel:AddAnchor("TOPLEFT", description, "BOTTOMLEFT", 10, 22)
  rosterLabel.style:SetColorByKey("middle_title")
  local rosterCombo = W_CTRL.CreateComboBox("rosterCombo", window)
  rosterCombo:AddAnchor("LEFT", rosterLabel, "RIGHT", 10, 0)
  rosterCombo:SetEllipsis(true)
  rosterCombo:SetWidth(535 - rosterLabel:GetWidth() - btnGap)
  rosterCombo:SetGuideText(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_load_combo_guide"))
  rosterCombo.selectedIndex = nil
  window.rosterCombo = rosterCombo
  window.callFunc = nil
  local tab = W_TAB.CreateTab("tab", window)
  tab:RemoveAllAnchors()
  tab:AddAnchor("TOPLEFT", rosterLabel, "BOTTOMLEFT", -10, 22)
  tab:SetCorner("TOPLEFT")
  local tabTexts = {
    GetCommonText("raid_joint_name", 1),
    GetCommonText("raid_joint_name", 2)
  }
  tab:AddTabs(tabTexts)
  tab:SetExtent(560, 311 + tab.selectedButton[1]:GetHeight())
  window.tab = tab
  window.memberTabWindow = CreateMemberTabWindow(window)
  local membersLabel = window:CreateChildWidget("textbox", "membersLabel", 0, true)
  membersLabel:SetWidth(300)
  membersLabel:SetAutoResize(true)
  membersLabel.style:SetAlign(ALIGN_RIGHT)
  membersLabel.style:SetColorByKey("default")
  membersLabel:AddAnchor("TOPRIGHT", tab, -10, 9)
  membersLabel:SetText(GetCommonText("roster_raid_members", 0, roster_value.member_max))
  local pageControl = W_CTRL.CreatePageControl("pageControl", window)
  pageControl:Show(true)
  pageControl:AddAnchor("TOP", tab, "BOTTOM", 0, 7)
  pageControl:SetPageByItemCount(1, 1)
  window.pageControl = pageControl
  local okBtn = window:CreateChildWidget("button", "okBtn", 0, true)
  okBtn:AddAnchor("TOP", pageControl, "BOTTOM", 0, 25)
  okBtn:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "ok"))
  okBtn:SetStyle("text_default")
  local loadMemberBtn = window:CreateChildWidget("button", "loadMemberBtn", 0, true)
  loadMemberBtn:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_member_load_button"))
  loadMemberBtn:SetStyle("text_default")
  local cancelBtn = window:CreateChildWidget("button", "cancelBtn", 0, true)
  cancelBtn:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "cancel"))
  cancelBtn:SetStyle("text_default")
  local buttonTable = {loadMemberBtn, showRosterMcancelBtnemberBtn}
  AdjustBtnLongestTextWidth(buttonTable)
  loadMemberBtn:AddAnchor("TOP", pageControl, "BOTTOM", -loadMemberBtn:GetWidth() / 2, 25)
  cancelBtn:AddAnchor("TOP", pageControl, "BOTTOM", cancelBtn:GetWidth() / 2, 25)
  local OnLoadMemberBtnEnter = function(self)
    local lpInfo = X2Roster:GetNeedLeadershipPointInfo()
    SetTooltip(GetCommonText("group_mail_need_leadership_point", lpInfo.curLp, lpInfo.periodLp), self)
  end
  loadMemberBtn:SetHandler("OnEnter", OnLoadMemberBtnEnter)
  local _, yOffset = F_LAYOUT.GetExtentWidgets(window.titleBar, loadMemberBtn)
  window:SetHeight(yOffset + 20)
  local function IsCtrlLock()
    if window.roleType ~= ROSTER_ROLE_MAIL then
      return false
    end
    return true
  end
  local checkAuthority = function()
    if X2Team:IsRaidTeam() == true then
      local myIndex = X2Team:GetTeamPlayerIndex()
      local jointOrder = X2Team:GetMyTeamJointOrder()
      if X2Team:IsTeamOwner(jointOrder, myIndex) == true then
        return true
      elseif X2Team:IsTeamOfficer(myIndex) == true then
        return true
      end
    end
    return false
  end
  local function SetButtonState(type)
    deleteButton:Enable(true)
    saveButton:Enable(false)
    okBtn:Enable(false)
    okBtn:Show(false)
    cancelBtn:Enable(false)
    cancelBtn:Show(false)
    loadMemberBtn:Enable(false)
    loadMemberBtn:Show(false)
    if type == ROSTER_ROLE_MANAGE then
      saveButton:Enable(checkAuthority() and X2Roster:IsValidLeadershipPoint())
      okBtn:Enable(true)
      okBtn:Show(true)
    elseif type == ROSTER_ROLE_MAIL then
      cancelBtn:Enable(true)
      cancelBtn:Show(true)
      loadMemberBtn:Enable(X2Roster:IsValidLeadershipPoint())
      loadMemberBtn:Show(true)
    end
  end
  local function ClearLoadInfo()
    window.loadRosterId = nil
    for i = 1, roster_value.tab_members do
      window.tab.window[1].prevmembers[i] = {
        id = nil,
        name = nil,
        selected = false
      }
      window.tab.window[2].prevmembers[i] = {
        id = nil,
        name = nil,
        selected = false
      }
    end
  end
  local function ResetRosterMembersInfo()
    for i = 1, roster_value.tab_members do
      window.tab.window[1].members[i] = {
        id = nil,
        name = nil,
        selected = false
      }
      window.tab.window[2].members[i] = {
        id = nil,
        name = nil,
        selected = false
      }
    end
  end
  local function CopyMemberInfo(src, desc)
    for i = 1, roster_value.tab_members do
      desc[i].id = src[i].id
      desc[i].name = src[i].name
      desc[i].selected = src[i].selected
    end
  end
  local function UpdateRosterMembersInfo(rosterId, loadPrevMember)
    if rosterId == nil then
      return
    end
    local memberInfos = X2Roster:GetRosterMemberList(rosterId)
    if memberInfos == nil then
      return
    end
    if memberInfos.isCached == true and memberInfos.members ~= nil then
      ResetRosterMembersInfo()
      if window.loadRosterId ~= nil and window.loadRosterId == rosterId then
        loadPrevMember = true
      end
      if loadPrevMember == true then
        CopyMemberInfo(window.tab.window[1].prevmembers, window.tab.window[1].members)
        CopyMemberInfo(window.tab.window[2].prevmembers, window.tab.window[2].members)
      else
        for i = 1, #memberInfos.members do
          if memberInfos.members[i].order < 50 then
            window.tab.window[1].members[memberInfos.members[i].order + 1].id = memberInfos.members[i].id
            window.tab.window[1].members[memberInfos.members[i].order + 1].name = memberInfos.members[i].name
            window.tab.window[1].members[memberInfos.members[i].order + 1].selected = true
          else
            window.tab.window[2].members[memberInfos.members[i].order - 50 + 1].id = memberInfos.members[i].id
            window.tab.window[2].members[memberInfos.members[i].order - 50 + 1].name = memberInfos.members[i].name
            window.tab.window[2].members[memberInfos.members[i].order - 50 + 1].selected = true
          end
        end
      end
      membersLabel:SetText(GetCommonText("roster_raid_members", #memberInfos.members, roster_value.member_max))
      pageControl:SetPageByItemCount(roster_value.page_max, 1)
      pageControl:SetCurrentPage(1, false)
      pageControl:Refresh()
    end
  end
  function window:OnHide()
    if self.roleType == ROSTER_ROLE_MANAGE then
      self.tab:SelectTab(1)
    end
  end
  window:SetHandler("OnHide", window.OnHide)
  function window:IsRoleType(type)
    if self.roleType == nil then
      return false
    end
    return self.roleType == type
  end
  function window:SetWindow(type, callFunc)
    self.roleType = type
    self.callFunc = callFunc
    if self.roleType == ROSTER_ROLE_MAIL then
      description:SetText(GetCommonText("roster_load_desc", mailSendingPolicy.minSize, mailSendingPolicy.coolTime, mailSendingPolicy.dailyUseCnt))
    else
      description:SetText(GetCommonText("roster_manage_desc", mailSendingPolicy.minSize))
    end
    self.rosterCombo.selectedIndex = nil
    self.tab.window[1].curPage = 1
    self.tab.window[2].curPage = 1
    self.memberTabWindow:ResetMemberPanel()
    pageControl:SetCurrentPage(1, false)
    membersLabel:SetText(GetCommonText("roster_raid_members", 0, roster_value.member_max))
    SetButtonState(type)
    if self.roleType == nil and self.callFunc == nil then
      ClearLoadInfo()
    end
  end
  function window:ResetUI()
    self.rosterCombo.selectedIndex = nil
    self.tab.window[1].curPage = 1
    self.tab.window[2].curPage = 1
    self.memberTabWindow:ResetMemberPanel()
    pageControl:SetCurrentPage(1, false)
    membersLabel:SetText(GetCommonText("roster_raid_members", 0, roster_value.member_max))
  end
  function window:GetSelectedTitleName()
    if self.rosterInfos == nil then
      return ""
    end
    return self.rosterInfos[self.rosterCombo.selectedIndex].title
  end
  function window:GetSelectedMembers()
    ClearLoadInfo()
    if self.rosterCombo.selectedIndex == nil then
      return nil
    end
    local selectedMembers = {}
    for i = 1, 2 do
      for j = 1, roster_value.tab_members do
        if self.tab.window[i].members[j].selected == true and self.tab.window[i].members[j].id ~= nil then
          table.insert(selectedMembers, self.tab.window[i].members[j].id)
        end
      end
    end
    if #selectedMembers < mailSendingPolicy.minSize then
      return nil
    end
    self.loadRosterId = self.rosterInfos[self.rosterCombo.selectedIndex].id
    CopyMemberInfo(self.tab.window[1].members, self.tab.window[1].prevmembers)
    CopyMemberInfo(self.tab.window[2].members, self.tab.window[2].prevmembers)
    X2Roster:SetSendingRoster(self.loadRosterId)
    return selectedMembers
  end
  function window:UpdateRosterCombo(infos)
    self.rosterInfos = infos
    self.rosterCombo:Enable(true)
    self.rosterCombo:Clear()
    if self.roleType == nil or self.rosterInfos == nil or #self.rosterInfos == 0 then
      self.rosterCombo:SetGuideText(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_load_combo_guide"))
      self.rosterCombo:Enable(false)
      return
    end
    local prevInfo = false
    local newIndex
    local datas = {}
    for i = 1, #self.rosterInfos do
      if self.loadRosterId ~= nil and self.loadRosterId == self.rosterInfos[i].id then
        prevInfo = true
        newIndex = i
      end
      local data = {
        text = string.format("%s %s", locale.time.GetDateToSimpleDateFormat(self.rosterInfos[i].recordDate), self.rosterInfos[i].title),
        value = i
      }
      table.insert(datas, data)
    end
    self.rosterCombo:AppendItems(datas, false)
    self.rosterCombo:SetGuideText(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_load_combo_guide"))
    if self.roleType == ROSTER_ROLE_MAIL then
      if prevInfo == true then
        self.rosterCombo:Select(newIndex, false)
        self.rosterCombo:SelectedProc(newIndex, true)
      else
        ClearLoadInfo()
      end
    end
  end
  function window:UpdateRosterInfo(updateInfo)
    self:UpdateRosterCombo(X2Roster:GetRosterList())
    if updateInfo == nil or updateInfo.type == nil or updateInfo.infos == nil then
      return
    end
    if updateInfo.type == "add" and self.roleType == ROSTER_ROLE_MANAGE then
      for i = 1, #self.rosterInfos do
        if self.rosterInfos[i].id == updateInfo.infos[1].id then
          self.rosterCombo.selectedIndex = i
          self.rosterCombo:Select(i, false)
          return
        end
      end
    end
  end
  function window:UpdateRosterTabWindow(selectedTab, rosterId)
    if self.rosterCombo.selectedIndex == nil or selectedTab == nil or rosterId == nil then
      return
    end
    if selectedTab ~= 1 and selectedTab ~= 2 then
      return
    end
    UpdateRosterMembersInfo(rosterId)
    self.tab.window[selectedTab].memberTabWnd:ChangeInfo(self.tab.window[selectedTab], IsCtrlLock())
  end
  function window:SelectedMember(name, check)
    local selectedTab = self.tab:GetSelectedTab()
    if selectedTab ~= 1 and selectedTab ~= 2 then
      return
    end
    local size = #self.tab.window[selectedTab].members
    for i = 1, size do
      if self.tab.window[selectedTab].members[i].name == name then
        self.tab.window[selectedTab].members[i].selected = check
        return
      end
    end
  end
  function window.rosterCombo:SelectedProc(selIndex, loadPrevMember)
    local info = self:GetSelectedInfo()
    if info == nil then
      return
    end
    if window.rosterInfos == nil or #window.rosterInfos < info.value then
      return
    end
    self.selectedIndex = info.value
    UpdateRosterMembersInfo(window.rosterInfos[info.value].id, loadPrevMember)
    window.tab.window[1].curPage = 1
    window.tab.window[2].curPage = 1
    window.tab:SelectTab(1)
  end
  function window.tab:OnTabChangedProc(selected)
    if selected == nil then
      LuaAssert(string.format("error - wrong index : %d", selected))
      return
    end
    if window.rosterCombo.selectedIndex == nil then
      return
    end
    if selected == 1 or selected == 2 then
      pageControl:SetCurrentPage(self.window[selected].curPage, false)
      pageControl:Refresh()
      self.window[selected].memberTabWnd:ChangeInfo(self.window[selected], IsCtrlLock())
    end
  end
  function window.pageControl:OnPageChanged(pageIndex, countPerPage)
    if window.rosterCombo.selectedIndex == nil then
      return
    end
    local selected = window.tab:GetSelectedTab()
    if selected == 1 or selected == 2 then
      window.tab.window[selected].curPage = pageIndex
      window.tab.window[selected].memberTabWnd:ChangeInfo(window.tab.window[selected], IsCtrlLock())
    end
  end
  return window
end
