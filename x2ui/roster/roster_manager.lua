local rosterManagerWnd
local NoticeMsg = function(updateInfo)
  if updateInfo == nil then
    return
  end
  if updateInfo.type == "add" then
    X2Chat:DispatchChatMessage(CMF_SYSTEM, X2Locale:LocalizeUiText(COMMON_TEXT, "roster_save_notice_msg"))
  elseif updateInfo.type == "delete" then
    X2Chat:DispatchChatMessage(CMF_SYSTEM, X2Locale:LocalizeUiText(COMMON_TEXT, "roster_delete_notice_msg"))
  elseif updateInfo.type == "expired" then
    X2Chat:DispatchChatMessage(CMF_SYSTEM, X2Locale:LocalizeUiText(COMMON_TEXT, "roster_expired_notice_msg"))
  end
  if updateInfo.infos == nil then
    return
  end
  local str
  for i = 1, #updateInfo.infos do
    if updateInfo.type == "add" then
      str = GetCommonText("roster_save_notice_detail_msg", string.format("%s %s", locale.time.GetDateToSimpleDateFormat(updateInfo.infos[i].recordDate), updateInfo.infos[i].title))
    elseif updateInfo.type == "delete" or updateInfo.type == "expired" then
      str = GetCommonText("roster_delete_notice_detail_msg", string.format("%s %s", locale.time.GetDateToSimpleDateFormat(updateInfo.infos[i].recordDate), updateInfo.infos[i].title))
    else
      str = ""
    end
    X2Chat:DispatchChatMessage(CMF_SYSTEM, str)
  end
end
local ShowRosterSaveDlg = function(ownerWnd)
  local DialogHandler = function(dialog)
    dialog:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_save_title"))
    dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("roster_save_desc", X2Roster:GetRosterSaveMemberMinSize())
    }))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {action = "save", namePolicy = NRT_ROSTER_TITLE}))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      if X2Roster:IsRosterFull() then
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "CONTENT_ROSTER_LIST_FULL"))
        return
      end
      if X2Roster:IsRosterSaveCooltime() then
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "CONTENT_ROSTER_SAVE_COOL_TIME"))
        return
      end
      if inputed == nil or inputed == "" then
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "INVALID_NAME"))
        return
      end
      X2Roster:SaveRoster(inputed)
    end)
    dialog:RegisterStack(W_MODULE:Create("textBox", dialog, W_MODULE.TYPES.TEXTBOX, {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "roster_save_warning")
    }))
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
local ShowRosterDeleteDlg = function(ownerWnd)
  local DialogHandler = function(dialog)
    dialog:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_delete_title"))
    dialog:UseExpandWidth()
    local rosters = W_MODULE:Create("rosters", dialog, W_MODULE.TYPES.TITLE_BOX, {
      title = X2Locale:LocalizeUiText(COMMON_TEXT, "roster_save_list")
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 410,
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        10,
        10,
        10,
        10
      }
    })
    dialog:RegisterStack(rosters)
    dialog:RegisterStack(W_MODULE:Create("textBox", dialog, W_MODULE.TYPES.TEXTBOX, {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "roster_delete_warning")
    }))
    local rosterScrollWnd = CreateScrollWindow(rosters, "rosterScrollWnd", 0)
    rosterScrollWnd:SetExtent(410, 110)
    rosterScrollWnd:SetValue(0)
    rosterScrollWnd:ResetScroll(0)
    rosterScrollWnd.rosterList = {}
    if rosterScrollWnd.content ~= nil then
      for i = 1, MAX_CONTENT_ROSTER_SIZE do
        local checkBtn = CreateCheckButton(string.format("checkbox_%d", i), rosterScrollWnd.content, {
          textData = {
            fixedWidth = 343,
            autoWordwrap = false,
            ellipsis = true,
            text = ""
          }
        })
        rosterScrollWnd.rosterList[i] = checkBtn
        rosterScrollWnd.rosterList[i]:AddAnchor("TOPLEFT", rosterScrollWnd.content, 2, (i - 1) * 23)
        rosterScrollWnd.rosterList[i]:Enable(false)
        rosterScrollWnd.rosterList[i]:Show(false)
        rosterScrollWnd.rosterList[i].info = nil
      end
      local infos = X2Roster:GetRosterList()
      if infos ~= nil then
        local size = math.min(#infos, MAX_CONTENT_ROSTER_SIZE)
        for j = 1, size do
          rosterScrollWnd.rosterList[j].info = infos[j]
          rosterScrollWnd.rosterList[j]:UpdateText(string.format("%s %s", locale.time.GetDateToSimpleDateFormat(infos[j].recordDate), infos[j].title))
          rosterScrollWnd.rosterList[j]:Enable(true)
          rosterScrollWnd.rosterList[j]:Show(true)
        end
        rosterScrollWnd:ResetScroll(size * 23 - 5)
      end
    end
    rosters:AddBody(rosterScrollWnd)
    local function GetSelectedRosters()
      if rosterScrollWnd.rosterList == nil or #rosterScrollWnd.rosterList == 0 then
        return nil
      end
      local selected = {}
      for i = 1, #rosterScrollWnd.rosterList do
        if rosterScrollWnd.rosterList[i]:GetChecked() == true then
          table.insert(selected, rosterScrollWnd.rosterList[i].info.id)
        end
      end
      return selected
    end
    local function OkProc()
      local selectedRoster = GetSelectedRosters()
      if selectedRoster == nil or #selectedRoster == 0 or X2Roster:IsRosterEmpty() then
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "CONTENT_ROSTER_NOT_FOUND"))
        return
      end
      X2Roster:DeleteRoster(selectedRoster)
    end
    dialog:RegisterModuleOkProc("default", OkProc)
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
local function CreateRosterManagerWindow(id, parent)
  local wnd = SetViewOfRosterManagerWindow(id, parent)
  local function DeleteButtonClick()
    ShowRosterDeleteDlg(wnd)
  end
  ButtonOnClickHandler(wnd.deleteButton, DeleteButtonClick)
  local function SaveButtonClick()
    if wnd:IsRoleType(ROSTER_ROLE_MANAGE) then
      ShowRosterSaveDlg(wnd)
    end
  end
  ButtonOnClickHandler(wnd.saveButton, SaveButtonClick)
  local function OkBtnClick()
    wnd:Show(false)
  end
  ButtonOnClickHandler(wnd.okBtn, OkBtnClick)
  local function CancelBtnClick()
    wnd:Show(false)
  end
  ButtonOnClickHandler(wnd.cancelBtn, CancelBtnClick)
  local function LoadMemberBtnClick()
    if wnd:IsRoleType(ROSTER_ROLE_MAIL) then
      if wnd.rosterCombo.selectedIndex == nil then
        return
      end
      if wnd.callFunc ~= nil then
        local infos = {
          titleName = wnd:GetSelectedTitleName(),
          groupMailMembers = wnd:GetSelectedMembers()
        }
        wnd.callFunc(infos)
      else
        wnd:SetWindow(nil, nil, nil)
        wnd:Show(false)
      end
    end
  end
  ButtonOnClickHandler(wnd.loadMemberBtn, LoadMemberBtnClick)
  local rosterMemberEvents = {
    UPDATE_CONTENT_ROSTER_WINDOW = function(updateInfo)
      NoticeMsg(updateInfo)
      if wnd:IsVisible() == true then
        wnd:ResetUI()
        wnd:UpdateRosterInfo(updateInfo)
      end
    end,
    UPDATE_ROSTER_MEMBER_INFO = function(rosterId)
      if wnd:IsVisible() == false or rosterId == nil then
        return
      end
      wnd:UpdateRosterTabWindow(wnd.tab:GetSelectedTab(), rosterId)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    rosterMemberEvents[event](...)
  end)
  RegistUIEvent(wnd, rosterMemberEvents)
  return wnd
end
function ShowRosterManagerWindow(show, data)
  if rosterManagerWnd == nil then
    return
  end
  if show == nil then
    show = not rosterManagerWnd:IsVisible()
  end
  if data ~= nil then
    rosterManagerWnd:SetWindow(data.type, data.callFunc)
  else
    rosterManagerWnd:SetWindow(nil, nil)
  end
  rosterManagerWnd:Show(show)
  if show == true then
    rosterManagerWnd:UpdateRosterCombo(X2Roster:GetRosterList())
  end
end
rosterManagerWnd = CreateRosterManagerWindow("rosterManagerWnd", "UIParent")
ADDON:RegisterContentTriggerFunc(UIC_ROSTER_MANAGER_WND, ShowRosterManagerWindow)
