function CreateWaitFriendTabWindow(window)
  SetViewOfWaitFriendTabWindow(window)
  local PAGE_PER_COUNT = 10
  local PAGE_TYPE = {RECEIVE = 1, REQUEST = 2}
  local pageWnds = {
    window.receiveWnd,
    window.requestWnd
  }
  local inputName = window.inputName
  local addFriendButton = window.addFriendButton
  local receiveInfo, requestInfo
  local function StopWaitPage()
    if window.receiveWnd then
      window.receiveWnd:WaitPage(false)
    end
    if window.requestWnd then
      window.requestWnd:WaitPage(false)
    end
  end
  local function UpdateMemberCntLabel(pageType)
    if pageType ~= PAGE_TYPE.RECEIVE and pageType ~= PAGE_TYPE.REQUEST then
      return
    end
    local curMemerCnt = 0
    if pageType == PAGE_TYPE.RECEIVE then
      curMemerCnt = receiveInfo and #receiveInfo or 0
    else
      curMemerCnt = requestInfo and #requestInfo or 0
    end
    local str = string.format("%s", F_TEXT.SetSlashFormat(curMemerCnt, MAX_WAIT_FRIENDS))
    pageWnds[pageType].memberCntLabel:SetText(str)
  end
  local function UpdatePage(pageIndex, countPerPage, pageType)
    local datas = {}
    local infos
    if pageType == PAGE_TYPE.RECEIVE then
      infos = receiveInfo
    elseif pageType == PAGE_TYPE.REQUEST then
      infos = requestInfo
    end
    if infos ~= nil and pageIndex > 0 then
      local start = (pageIndex - 1) * countPerPage + 1
      local last = pageIndex * countPerPage
      if last > #infos then
        last = #infos
      end
      if last > #infos then
        last = #infos
      end
      for i = start, last do
        table.insert(datas, infos[i])
      end
    end
    pageWnds[pageType].baseModule.friendlistCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
    UpdateMemberCntLabel(pageType)
  end
  local function RearrangePage(pageType)
    if pageType ~= PAGE_TYPE.RECEIVE and pageType ~= PAGE_TYPE.REQUEST then
      return
    end
    local totalCnt = 0
    local pageInfos
    local curPage = pageWnds[pageType].pageCtrl:GetCurrentPageIndex()
    local waitInfos = X2Friend:GetWaitFriendList()
    if pageType == PAGE_TYPE.RECEIVE then
      receiveInfo = waitInfos.receiveList
      pageInfos = receiveInfo
    else
      requestInfo = waitInfos.requestList
      pageInfos = requestInfo
    end
    if pageInfos ~= nil then
      totalCnt = #pageInfos
      local tmpPage = math.floor(totalCnt / PAGE_PER_COUNT)
      if tmpPage > 0 then
        if totalCnt % PAGE_PER_COUNT > 0 then
          tmpPage = tmpPage + 1
        end
        if curPage > tmpPage then
          curPage = tmpPage
        end
      else
        curPage = 1
      end
    else
      curPage = 1
    end
    pageWnds[pageType].pageCtrl:SetPageByItemCount(totalCnt, PAGE_PER_COUNT)
    pageWnds[pageType].pageCtrl:SetCurrentPage(curPage, false)
    UpdatePage(curPage, PAGE_PER_COUNT, pageType)
    StopWaitPage()
  end
  local function ResetList()
    local receiveTotalCnt = 0
    local requestTotalCnt = 0
    local waitInfos = X2Friend:GetWaitFriendList()
    if waitInfos.receiveList ~= nil then
      receiveInfo = waitInfos.receiveList
      receiveTotalCnt = #waitInfos.receiveList
    end
    if waitInfos.requestList ~= nil then
      requestInfo = waitInfos.requestList
      requestTotalCnt = #waitInfos.requestList
    end
    pageWnds[PAGE_TYPE.RECEIVE].pageCtrl:SetPageByItemCount(receiveTotalCnt, PAGE_PER_COUNT)
    pageWnds[PAGE_TYPE.RECEIVE].pageCtrl:SetCurrentPage(1, false)
    UpdatePage(1, PAGE_PER_COUNT, PAGE_TYPE.RECEIVE)
    pageWnds[PAGE_TYPE.REQUEST].pageCtrl:SetPageByItemCount(requestTotalCnt, PAGE_PER_COUNT)
    pageWnds[PAGE_TYPE.REQUEST].pageCtrl:SetCurrentPage(1, false)
    UpdatePage(1, PAGE_PER_COUNT, PAGE_TYPE.REQUEST)
  end
  function window:OnShow()
    inputName:SetText("")
    addFriendButton:Enable(false)
    ResetList()
  end
  window:SetHandler("OnShow", window.OnShow)
  function inputName:OnTextChanged()
    self:CheckNamePolicy(NRT_CHARACTER)
    local name = self:GetText()
    if string.len(name) >= 1 then
      addFriendButton:Enable(true)
    else
      addFriendButton:Enable(false)
    end
  end
  inputName:SetHandler("OnTextChanged", inputName.OnTextChanged)
  function addFriendButton:OnClick()
    local name = inputName:GetText()
    if name == "" then
      X2Chat:DispatchChatMessage(CMF_SYSTEM, "no add friend pc name")
    else
      X2Friend:FriendRequest(name)
      inputName:SetText("")
    end
  end
  addFriendButton:SetHandler("OnClick", addFriendButton.OnClick)
  function window.receiveWnd.pageCtrl:ProcOnPageChanged(pageIndex, countPerPage)
    if pageIndex < 1 or pageIndex > self.maxPage then
      return
    end
    UpdatePage(pageIndex, countPerPage, PAGE_TYPE.RECEIVE)
  end
  function window.requestWnd.pageCtrl:ProcOnPageChanged(pageIndex, countPerPage)
    if pageIndex < 1 or pageIndex > self.maxPage then
      return
    end
    UpdatePage(pageIndex, countPerPage, PAGE_TYPE.REQUEST)
  end
  local waitFriendEvents = {
    WAIT_FRIENDLIST_UPDATE = function(updateType)
      if updateType == "receive" then
        RearrangePage(PAGE_TYPE.RECEIVE)
      elseif updateType == "request" then
        RearrangePage(PAGE_TYPE.REQUEST)
      else
        StopWaitPage()
      end
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    waitFriendEvents[event](...)
  end)
  RegistUIEvent(window, waitFriendEvents)
end
