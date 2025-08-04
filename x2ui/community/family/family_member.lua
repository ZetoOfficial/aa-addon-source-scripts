function ShowFamilyMemberTab(TabWnd)
  SetViewOfFamilyMember(TabWnd)
  local frame = TabWnd.frame
  local listCtrl = TabWnd.frame.listCtrl
  local refreshButton = TabWnd.upperSection.refreshButton
  local showOffMember = TabWnd.upperSection.viewOffMember
  function TabWnd:Refresh()
    local onlineMembers, totalMembers = X2Family:GetMemberCount()
    local memberList = X2Family:GetMemberList(showOffMember:GetChecked())
    frame:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = memberList,
      [W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] = maxIncMemberCount,
      [W_MODULE.ATTRIBUTE.PAGE_PER_DATA_COUNT] = FAMILY_MEMBER_PER_COUNT
    })
    TabWnd.upperSection:UpdateMemberCount(GetCommonText("family_online_member_count"), onlineMembers, totalMembers)
    local bOwner = X2Family:IsOwner()
    TabWnd.inputName:SetEnableModule(bOwner)
    TabWnd.bottomButtons:UpdateButton("extendButton", {enable = bOwner})
    if X2Family:IsLimitFamily() == true then
      TabWnd.bottomButtons:UpdateButton("extendButton", {enable = false})
    end
    if X2Family:IsMaxFamily() == true then
      TabWnd.bottomButtons:UpdateButton("joinButton", {enable = false})
      TabWnd.inputName:SetEnableModule(false)
    end
  end
  local function RefreshButtonLeftClickFunc()
    TabWnd:Refresh()
  end
  ButtonOnClickHandler(refreshButton, RefreshButtonLeftClickFunc)
  function showOffMember:CheckBtnCheckChagnedProc(checked)
    TabWnd:Refresh()
  end
  function TabWnd:OnShow()
    TabWnd.inputName:SetDataPartially(W_MODULE.ATTRIBUTE.TEXT, "")
    self:Refresh()
  end
  TabWnd:SetHandler("OnShow", TabWnd.OnShow)
end
