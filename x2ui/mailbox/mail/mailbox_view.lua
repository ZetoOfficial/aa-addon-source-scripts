MAIL_TAB_INDEX = {RECEIVED = 1, SENT = 2}
function SetViewOfMailFrame(id, parent)
  local window = CreateWindow(id, parent, "mail")
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430), 545)
  window:AddAnchor("LEFT", "UIParent", 25, 0)
  window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "mail"))
  window:SetSounds("mail")
  local tabTexts = {
    GetUIText(MAIL_TEXT, "received_mail"),
    GetUIText(MAIL_TEXT, "sent_mail")
  }
  local tab = W_TAB.CreateTab("tab", window)
  tab:AddTabs(tabTexts)
  tab:RemoveAllAnchors()
  tab:SetWidth(window:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  window:RegisterStack(tab)
  local guide = W_ICON.CreateGuideIconWidget(window)
  guide:AddAnchor("TOPRIGHT", tab, 0, 5)
  window.guide = guide
  local OnEnter = function(self)
    SetTooltip(GetUIText(MAIL_TEXT, "mail_guide"), self)
  end
  guide:SetHandler("OnEnter", OnEnter)
  local receidvedTab = tab.window[1]
  local sentTab = tab.window[2]
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET, nil, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = tab:GetWidth()
  })
  buttonSet:AddButton("selectDeleteBtn", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    skin = "mail_selected_delete",
    tooltip = GetUIText(COMMON_TEXT, "delete_selected_mail_tip"),
    enable = false
  })
  buttonSet:AddButton("allDeleteBtn", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    skin = "mail_read_mail_delete",
    enable = false
  })
  local allDeleteBtn = buttonSet:GetButton("allDeleteBtn")
  local function OnEnter(self)
    local selected = tab:GetSelectedTab()
    local tip = selected == MAIL_TAB_INDEX.RECEIVED and GetUIText(MAIL_TEXT, "read_mail_delete_tip") or GetUIText(MAIL_TEXT, "read_all_mail_delete_tip")
    SetTooltip(tip, self)
  end
  allDeleteBtn:SetHandler("OnEnter", OnEnter)
  buttonSet:AddButton("selectTakeBtn", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    skin = "mail_take",
    tooltip = GetUIText(COMMON_TEXT, "mail_take_all_attachments_tip"),
    enable = false,
    clickFunc = function()
      local datas = receidvedTab.listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
      if datas == nil or #datas == 0 then
        return
      end
      buttonSet:UpdateButton("selectTakeBtn", {enable = false})
      window:WaitPage(true)
      window.isTakeOne = false
      X2Mail:TakeAttachmentSequentially(datas[1].mail_id)
    end
  })
  buttonSet:AddButton("writeBtn", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    skin = "write",
    tooltip = GetUIText(MAIL_TEXT, "write_mail"),
    clickFunc = function()
      window:ShowWriteWindow()
    end
  })
  window:RegisterStack(buttonSet)
  function window:SetEnableButtons(enableSelectDelete, enableAllDelete, enableSelectTake, enableWrite)
    if enableSelectDelete ~= nil then
      buttonSet:UpdateButton("selectDeleteBtn", {enable = enableSelectDelete})
    end
    if enableAllDelete ~= nil then
      buttonSet:UpdateButton("allDeleteBtn", {enable = enableAllDelete})
    end
    if enableSelectTake ~= nil then
      buttonSet:UpdateButton("selectTakeBtn", {enable = enableSelectTake})
    end
    if enableWrite ~= nil then
      buttonSet:UpdateButton("writeBtn", {enable = enableWrite})
    end
  end
  function window:ShowSelectTakeButton(tabIndex)
    buttonSet:UpdateButton("selectTakeBtn", {
      visible = tabIndex == MAIL_TAB_INDEX.RECEIVED
    })
  end
  local readWindow = CreateReadMailWindow("readWindow", window)
  readWindow:Show(false)
  readWindow:SetSounds("mail_read")
  readWindow:AddAnchor("TOPLEFT", window, "TOPRIGHT", 0, 0)
  window.readWindow = readWindow
  local writeWindow = CreateWriteMailWindow("writeWindow", window)
  writeWindow:Show(false)
  writeWindow:SetSounds("mail_write")
  writeWindow:AddAnchor("TOPLEFT", window, "TOPRIGHT", 0, 0)
  window.writeWindow = writeWindow
  function window:ShowReadWindow(visible)
    if visible == nil then
      visible = not readWindow:IsVisible()
    end
    readWindow:Show(visible)
  end
  function window:ShowWriteWindow(visible)
    if visible == nil then
      visible = not writeWindow:IsVisible()
    end
    if visible then
      if X2Mail:CanSendMail() then
        writeWindow:Show(true)
      else
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "BLOCKED_FOR_FREE_TRIAL"))
      end
    else
      writeWindow:Show(false)
    end
  end
  local multiple = false
  function window:SetMultipleReceiveRequest(isMultiple)
    multiple = isMultiple
  end
  function window:GetMultipleReceiveRequest()
    return multiple
  end
  CreateReceivedMailList(window, tab, receidvedTab, 1)
  CreateSentMailList(window, tab, sentTab, 2)
  tab:ApplyAutoHeightByStack()
  window:ApplyAutoHeightByStack()
  local deleteButton = window:CreateChildWidget("button", "deleteButton", 0, true)
  deleteButton:Enable(false)
  local allDeleteButton = window:CreateChildWidget("button", "allDeleteButton", 0, true)
  allDeleteButton:Enable(true)
  allDeleteButton.enableTime = 0
  local takeAllAttachmentsButton = window:CreateChildWidget("button", "takeAllAttachmentsButton", 0, true)
  takeAllAttachmentsButton:Enable(false)
  local modalLoadingWindow = CreateLoadingTextureSet(window)
  modalLoadingWindow:AddAnchor("TOPLEFT", tab, -MARGIN.WINDOW_SIDE, tab.selectedButton[1]:GetHeight())
  modalLoadingWindow:AddAnchor("BOTTOMRIGHT", window, MARGIN.WINDOW_SIDE, 0)
  function window:GetVisibleTab()
    return tab.window[tab:GetSelectedTab()]
  end
  function window:GetReceivedTab()
    return tab.window[MAIL_TAB_INDEX.RECEIVED]
  end
  function window:GetSentTab()
    return tab.window[MAIL_TAB_INDEX.SENT]
  end
  function window:EnableContent(index, enable)
    if index == nil then
      X2Util:RaiseLuaCallStack("[EnableContent] index is nil")
      return
    end
    tab.window[index].listCtrl:Enable(enable, false)
    window:SetEnableButtons(nil, self:GetVisibleTab():GetMailCount() > 0, nil, enable)
  end
  return window
end
