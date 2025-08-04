local friendPerPage = X2Friend:GetFriendsPerPage()
local LIST_CURRENT_INDEX = -1
function CreateFriendTabWindow(window)
  SetViewOfFriendTabWindow(window)
  local MAX_COUNT = 10
  local frame = window.frame
  local listCtrl = window.frame.listCtrl
  local showOffMember = window.upperSection.viewOffMember
  local invitePartyButton = window.invitePartyButton
  local refreshButton = window.upperSection.refreshButton
  function invitePartyButton:OnClick(arg)
    if arg == "LeftButton" then
      local datas = frame:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
      for i, v in ipairs(datas) do
        if v[FRIEND_COL.ONLINE] then
          X2Team:InviteToTeam(v[FRIEND_COL.NAME], true)
        end
      end
    end
  end
  invitePartyButton:SetHandler("OnClick", invitePartyButton.OnClick)
  local function RefreshButtonLeftClickFunc()
    window:RequestFriendList()
  end
  ButtonOnClickHandler(refreshButton, RefreshButtonLeftClickFunc)
  window.requestedStartIndex = 0
  window.listRefresh = false
  function window:RequestFriendList(startIndex)
    self:WaitPage(true)
    local pageIndex = self.frame.pageControl:GetCurrentPageIndex()
    startIndex = startIndex or LIST_CURRENT_INDEX
    if startIndex == LIST_CURRENT_INDEX then
      startIndex = (pageIndex - 1) * friendPerPage + 1
    end
    if self.requestedStartIndex == startIndex then
      self.listRefresh = true
    else
      self.listRefresh = false
    end
    friendPerPage = X2Friend:GetFriendsPerPage()
    self.requestedStartIndex = startIndex
    X2Friend:RequestFriendList(showOffMember:GetChecked())
  end
  function frame:OnPageChangedProc(pageIndex)
    window:RequestFriendList(LIST_CURRENT_INDEX)
  end
  function window:FillMemberData(totalCount, memberInfos)
    local onlineMembers, _ = X2Friend:GetFriendCount()
    self.upperSection:UpdateMemberCount(locale.relationship.onlineMember, onlineMembers, MAX_FRIENDS)
    refreshButton.waiting = false
    self:WaitPage(false)
    local datas = {
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.PAGE_PER_DATA_COUNT] = COMMUNITY_MEMBER_PAGE_PER_COUNT,
      [W_MODULE.ATTRIBUTE.DATA] = memberInfos,
      [W_MODULE.ATTRIBUTE.CHECK_DATA] = {}
    }
    for i = 1, #memberInfos do
      table.insert(datas[W_MODULE.ATTRIBUTE.CHECK_DATA], {
        [W_MODULE.ATTRIBUTE.CHECKED] = false,
        [W_MODULE.ATTRIBUTE.ENABLE] = memberInfos[i][FRIEND_COL.ONLINE]
      })
    end
    window.friendList:SetData(datas)
  end
  function showOffMember:CheckBtnCheckChagnedProc(checked)
    window:RequestFriendList(1)
  end
  function window:ShowFreindTab()
    self:RequestFriendList(1)
  end
  local friendEvents = {
    FRIENDLIST_UPDATE = function(updateType, dataField)
      if updateType == "insert" or updateType == "delete" then
        window:RequestFriendList(LIST_CURRENT_INDEX)
      end
    end,
    FRIENDLIST_INFO = function(totalCount, memberInfos)
      window:FillMemberData(totalCount, memberInfos)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    friendEvents[event](...)
  end)
  RegistUIEvent(window, friendEvents)
end
