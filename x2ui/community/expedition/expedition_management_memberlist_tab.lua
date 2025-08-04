local MAX_COUNT = 18
local RP = GetRolePolicyList()
local ML = GetTabViewOrderList()
local MEMBER_LIST_CURRENT_PAGE = -1
local MEMBERS_PER_PAGE = X2Faction:GetExpeditionMembersPerPage()
function CreateMemberList(id, wnd)
  SetViewOfExpeditionMemberList(id, wnd)
  local frame = wnd.frame
  local viewOffMember = wnd.upperSection.viewOffMember
  local refreshBtn = wnd.upperSection.refreshButton
  local inputName = wnd.inputName
  local inviteExped = wnd.inviteExped
  local inviteRaid = wnd.inviteRaid
  local summon = wnd.summon
  local modalWindow = wnd.modalWindow
  local loading_effect = wnd.loading_effect
  function wnd:ActivateExpeditionMemberPopupMenu(item, name, party, online, targetRole)
    if targetRole == nil then
      return
    end
    local expellable = false
    local rolePolicy = GetRolePolicy("my")
    if rolePolicy[RP.EXPEL] == true and targetRole < rolePolicy[RP.ROLE] then
      expellable = true
    end
    ActivateExpeditionMemberPopupMenu(item, name, party, online, expellable)
  end
  function wnd:ActivateExpeditionRolePopupMenu(icon, targetRole, targetName)
    local function GetChangeableRoles(myRole, curRole)
      local rolePolicies = GetRolePolicy("all")
      table.sort(rolePolicies, function(lhs, rhs)
        return lhs[RP.ROLE] > rhs[RP.ROLE] and true or false
      end)
      local checkedIndex = 1
      local roles = {}
      for k = 1, #rolePolicies do
        local rolePolicy = rolePolicies[k]
        if myRole > rolePolicy[RP.ROLE] then
          local role = {}
          role.name = rolePolicy[RP.NAME]
          role.role = rolePolicy[RP.ROLE]
          roles[#roles + 1] = role
          checkedIndex = rolePolicy[RP.ROLE] == curRole and #roles or checkedIndex
        end
      end
      return roles, checkedIndex
    end
    local rolePolicy = GetRolePolicy("my")
    local myName = X2Unit:UnitName("player")
    local myRole = GetRolePolicy("my")[RP.ROLE]
    if targetName == myName or targetRole >= myRole or rolePolicy[RP.PROMOTE] == false then
      return
    end
    local roles, checkedIndex = GetChangeableRoles(myRole, targetRole)
    ActivateExpeditionRolePopupMenu(self, targetName, roles, checkedIndex)
  end
  function viewOffMember:OnCheckChanged()
    wnd:RequestMemberInfo(1)
  end
  viewOffMember:SetHandler("OnCheckChanged", viewOffMember.OnCheckChanged)
  function refreshBtn:OnClick()
    wnd:RequestMemberInfo()
  end
  refreshBtn:SetHandler("OnClick", refreshBtn.OnClick)
  function inputName:OnTextChanged()
    self:CheckNamePolicy(NRT_CHARACTER)
    if string.len(self:GetText()) >= 1 then
      inviteExped:Enable(true)
    else
      inviteExped:Enable(false)
    end
  end
  inputName:SetHandler("OnTextChanged", inputName.OnTextChanged)
  function inviteExped:OnClick()
    local name = inputName:GetText()
    if name == "" then
      X2Chat:DispatchChatMessage(CMF_SYSTEM, "no invite Exped pc name")
    else
      X2Faction:InviteToExpedition(name)
      inputName:SetText("")
    end
  end
  inviteExped:SetHandler("OnClick", inviteExped.OnClick)
  wnd.buttonSet:UpdateButton("inviteRaid", {
    clickFunc = function()
      local rolePolicy = GetRolePolicy("my")
      if rolePolicy[RP.INVITE_RAID] == true then
        local data = frame:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
        for i = 1, #data do
          if data[1][EXPEDITION_MEMBER_COL.ONLINE] then
            X2Team:InviteToTeam(data[i][EXPEDITION_MEMBER_COL.NAME], false)
          end
        end
      else
        X2Chat:DispatchChatMessage(CMF_EXPEDITION, "do not have permission")
      end
    end
  })
  wnd.buttonSet:UpdateButton("summon", {
    clickFunc = function()
      local function DialogHandler(wnd)
        wnd:SetTitle(GetUIText(COMMON_TEXT, "expedition_summon"))
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition_summon_question")
        }
        wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        local textData = {
          titleInfo = {
            title = GetUIText(COMMON_TEXT, "team_summon_caution")
          },
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition_summon_notice")
        }
        wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, textData))
        local itemType, requireItemInfo, need, has = X2Faction:GetExpeditionSummonItem()
        local itemData = {
          itemInfo = requireItemInfo,
          stack = {has, need}
        }
        wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
        local summonLimit = X2Faction:GetExpeditionSummonLimit()
        charName = {}
        local data = frame:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
        for i = 1, #data do
          if data[1][EXPEDITION_MEMBER_COL.ONLINE] then
            table.insert(charName, data[i][EXPEDITION_MEMBER_COL.NAME])
            if summonLimit < #charName then
              break
            end
          end
        end
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "try_member_count", tostring(#charName), tostring(summonLimit))
        }
        wnd:RegisterStack(W_MODULE:Create("summonCount", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        function wnd:OkProc()
          if #charName == 0 then
            self:Show(false)
            return
          end
          X2Faction:RequestExpeditionSummon(#charName, charName)
          ToggleCommunityWindow(false, {uic = UIC_EXPEDITION})
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, wnd:GetId())
    end
  })
  local requestedStartIndex = 0
  local listRefresh = false
  local curSortKind = EMSK_LEVEL
  local curOrderAsc = false
  local updateSortMark = true
  function wnd:RequestMemberInfo(startIndex, sortKind, orderAsc)
    updateSortMark = sortKind == nil
    if sortKind ~= nil then
      curSortKind = sortKind
    end
    if orderAsc ~= nil then
      curOrderAsc = orderAsc
    end
    wnd:WaitPage(true)
    startIndex = startIndex or MEMBER_LIST_CURRENT_PAGE
    if startIndex == MEMBER_LIST_CURRENT_PAGE then
      local pageIndex = frame:GetDataPartially(W_MODULE.ATTRIBUTE.CURRENT_PAGE)
      startIndex = (pageIndex - 1) * MEMBERS_PER_PAGE + 1
    end
    if requestedStartIndex == startIndex then
      listRefresh = true
    else
      listRefresh = false
    end
    requestedStartIndex = startIndex
    local allMember = viewOffMember:GetChecked()
    X2Faction:RequestExpeditionMembers(allMember, startIndex, curSortKind, curOrderAsc)
  end
  function wnd:FillMemberData(totalCount, startIndex, memberInfos)
    local checkDatas = {}
    local checked = frame:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
    for i = 1, #memberInfos do
      local info = memberInfos[i]
      local enable = info[EXPEDITION_MEMBER_COL.NAME] ~= X2Unit:UnitName("player") and info[EXPEDITION_MEMBER_COL.ONLINE]
      local check = false
      if listRefresh then
        for j = 1, #checked do
          if info[EXPEDITION_MEMBER_COL.NAME] == checked[j][EXPEDITION_MEMBER_COL.NAME] then
            check = true
            break
          end
        end
      end
      table.insert(checkDatas, {
        [W_MODULE.ATTRIBUTE.CHECKED] = check,
        [W_MODULE.ATTRIBUTE.ENABLE] = enable
      })
    end
    local curIndex = frame:GetDataPartially(W_MODULE.ATTRIBUTE.TOP_DATA_INDEX)
    local curPage = math.floor((startIndex - 1) / MEMBERS_PER_PAGE) + 1
    frame:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = memberInfos,
      [W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] = totalCount,
      [W_MODULE.ATTRIBUTE.PAGE_PER_DATA_COUNT] = MEMBERS_PER_PAGE,
      [W_MODULE.ATTRIBUTE.CURRENT_PAGE] = curPage,
      [W_MODULE.ATTRIBUTE.CHECK_DATA] = checkDatas
    })
    if updateSortMark then
      frame:SetDataPartially(W_MODULE.ATTRIBUTE.SORT_MARK_INFO, {
        columnIdx = curSortKind + 1,
        ascOrder = curOrderAsc
      })
    end
    if listRefresh then
      frame:SetDataPartially(W_MODULE.ATTRIBUTE.SCROLL_BY_DATA_INDEX, curIndex - 1)
    end
    local online, total = X2Faction:GetExpeditionMemberCount()
    wnd.upperSection:UpdateMemberCount(locale.expedition.onlineMember, online, total)
    wnd:WaitPage(false)
  end
  function wnd:UpdateInviteExpedHandler()
    local enable = GetRolePolicy("my")[RP.INVITE]
    inputName:SetText("")
    inputName:Enable(enable)
  end
  function wnd:WaitPage(isShow)
    modalWindow:Show(isShow)
    loading_effect:SetStartEffect(isShow)
  end
  function wnd:RefreshTab()
    if X2Faction:IsExpedInfoLoaded() == false then
      return
    end
    wnd:UpdateInviteExpedHandler()
    wnd:RequestMemberInfo(1)
  end
  function wnd:OnChangePolicy()
    wnd:UpdateInviteExpedHandler()
  end
  function wnd:OnShow()
    inputName:SetText("")
    inviteExped:Enable(false)
  end
  wnd:SetHandler("OnShow", wnd.OnShow)
end
