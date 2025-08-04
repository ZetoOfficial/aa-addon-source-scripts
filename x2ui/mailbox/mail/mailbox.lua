local mailFrame
function GetReadMailWindow()
  return mailFrame.readWindow
end
function GetWriteMailWindow()
  return mailFrame.writeWindow
end
function IsVisibleMailWriteWindow()
  if mailFrame == nil then
    return false
  end
  return mailFrame.writeWindow:IsVisible()
end
local function CreateMailFrame(id, parent)
  local frame = SetViewOfMailFrame(id, parent)
  frame:SetCloseOnEscape(true)
  frame:EnableHidingIsRemove(true)
  frame.isTakeOne = false
  local readWindow = frame.readWindow
  frame.buttonSet:UpdateButton("selectDeleteBtn", {
    clickFunc = function()
      local selectedTab = frame.tab:GetSelectedTab()
      local sendTabSelected = selectedTab == MAIL_TAB_INDEX.SENT
      local mailIds = frame:GetVisibleTab():GetSelectedMailIds()
      if mailIds == nil or #mailIds == 0 then
        return
      end
      for i = 1, #mailIds do
        local mailId = mailIds[i]
        if X2Mail:GetAttachedItemCountById(false, mailId) == 0 then
          X2Mail:DeleteMailById(sendTabSelected, mailId)
          if not sendTabSelected == readWindow.isReceivedMail and mailId == readWindow.mailId then
            frame:ShowReadWindow(false)
          end
        end
      end
      F_SOUND.PlayUISound("event_mail_delete", true)
      frame.buttonSet:UpdateButton("selectDeleteBtn", {enable = false})
    end
  })
  local redHexColor = F_COLOR.GetColor("red", true)
  frame.buttonSet:UpdateButton("allDeleteBtn", {
    clickFunc = function()
      local selectedTab = frame.tab:GetSelectedTab()
      local sendTabSelected = selectedTab == MAIL_TAB_INDEX.SENT
      local curVisibleTab = frame:GetVisibleTab()
      local mailIds, allUnread, allHasItem, hasItem = curVisibleTab:AllMailInfos()
      if mailIds == nil or #mailIds == 0 then
        if sendTabSelected == false then
          if allUnread then
            X2Chat:DispatchChatMessage(CMF_SYSTEM, locale.mail.notExistReadMail)
            AddMessageToSysMsgWindow(locale.mail.notExistReadMail)
            return
          else
            if allHasItem then
              X2Chat:DispatchChatMessage(CMF_SYSTEM, locale.mail.allReadMailIncludeAttach)
              AddMessageToSysMsgWindow(locale.mail.allReadMailIncludeAttach)
              return
            end
            if hasItem then
              X2Chat:DispatchChatMessage(CMF_SYSTEM, locale.mail.alarmAllReadMailDelected)
              AddMessageToNotifyMessage(locale.mail.alarmAllReadMailDelected)
            end
          end
        else
          return
        end
      end
      for i = 1, #mailIds do
        local mailId = mailIds[i]
        if mailId == readWindow.mailId then
          frame:ShowReadWindow(false)
        end
        X2Mail:DeleteMailById(sendTabSelected, mailId)
      end
      F_SOUND.PlayUISound("event_mail_delete", true)
      frame.buttonSet:UpdateButton("allDeleteBtn", {enable = false})
      local allDeleteBtn = frame.buttonSet:GetButton("allDeleteBtn")
      local enableTime = 0
      local function AllDeleteButtonOnUpdate(self, dt)
        enableTime = enableTime + dt
        if enableTime >= 10000 then
          frame.buttonSet:UpdateButton("allDeleteBtn", {
            enable = curVisibleTab:GetMailCount()
          })
          enableTime = 0
          allDeleteBtn:ReleaseHandler("OnUpdate")
          return
        end
      end
      allDeleteBtn:SetHandler("OnUpdate", AllDeleteButtonOnUpdate)
    end
  })
  function frame.tab:OnTabChangedProc(selected)
    local mailListKind = MAIL_LIST_END
    mailListKind = self.window[selected]:FillMailList(mailListKind)
    if mailListKind == MAIL_LIST_END then
      frame.isTakeOne = false
      frame:WaitPage(false)
      frame:EnableContent(selected, true)
    else
      frame:WaitPageCont(true)
      frame:EnableContent(selected, false)
    end
    frame:ShowSelectTakeButton(selected)
    frame.buttonSet:UpdateButton("allDeleteBtn", {
      skin = selected == MAIL_TAB_INDEX.RECEIVED and "mail_read_mail_delete" or "mail_all_mail_delete"
    })
  end
  local function OnHide()
    InitLockToBagSlot()
    frame:ShowWriteWindow(false)
    frame:ShowReadWindow(false)
    mailFrame = nil
  end
  frame:SetHandler("OnHide", OnHide)
  local function IsVisibleMailWindow()
    return frame:IsVisible()
  end
  local events = {
    MAIL_INBOX_UPDATE = function(read, mailListKind)
      local receivedMailListTab = frame:GetReceivedTab()
      if receivedMailListTab:IsVisible() == false then
        local sentMailListTab = frame:GetSentTab()
        if sentMailListTab:IsVisible() and mailListKind == MAIL_LIST_END then
          sentMailListTab:FillMailList()
        end
        return
      end
      mailListKind = receivedMailListTab:FillMailList(mailListKind)
      if mailListKind == MAIL_LIST_END or mailListKind == MAIL_LIST_INVALID or mailListKind == nil then
        frame.isTakeOne = false
        frame:WaitPage(false)
        frame:EnableContent(MAIL_TAB_INDEX.RECEIVED, true)
      else
        if mailListKind == MAIL_LIST_CONTINUE then
          frame:WaitPageCont(true)
        end
        frame:EnableContent(MAIL_TAB_INDEX.RECEIVED, false)
      end
      if X2Mail:IsExistCurrentMailBody() == false then
        return
      end
      local readWnd = GetReadMailWindow()
      if readWnd.isReceivedMail ~= nil and not readWnd.isReceivedMail then
        return
      end
      readWnd:Fill()
      if readWnd:IsVisible() == true then
        F_SOUND.PlayUISound("event_mail_read_changed", true)
      end
      readWnd:Show(true)
    end,
    MAIL_SENTBOX_UPDATE = function(read, mailListKind)
      local sentMailListTab = frame:GetSentTab()
      if sentMailListTab:IsVisible() == false then
        local receivedMailListTab = frame:GetReceivedTab()
        if receivedMailListTab:IsVisible() and mailListKind == MAIL_LIST_END then
          receivedMailListTab:FillMailList()
        end
        return
      end
      mailListKind = sentMailListTab:FillMailList(mailListKind)
      if mailListKind == MAIL_LIST_END or mailListKind == MAIL_LIST_INVALID or mailListKind == nil then
        frame.isTakeOne = false
        frame:WaitPage(false)
        frame:EnableContent(MAIL_TAB_INDEX.SENT, true)
      else
        if mailListKind == MAIL_LIST_CONTINUE then
          frame:WaitPageCont(true)
        end
        frame:EnableContent(MAIL_TAB_INDEX.SENT, false)
      end
      if X2Mail:IsExistCurrentMailBody() == false then
        return
      end
      local readWnd = GetReadMailWindow()
      if readWnd.isReceivedMail ~= nil and readWnd.isReceivedMail then
        return
      end
      readWnd:Fill()
      if readWnd:IsVisible() == true then
        F_SOUND.PlayUISound("event_mail_read_changed", true)
      end
      readWnd:Show(true)
    end,
    MAIL_RETURNED = function()
      if not IsVisibleMailWindow() then
        return
      end
      local tabWnd = frame:GetVisibleTab()
      tabWnd:FillMailList()
    end,
    MAIL_SENT_SUCCESS = function()
      if not IsVisibleMailWindow() then
        return
      end
      local tabWnd = frame:GetVisibleTab()
      tabWnd:FillMailList()
      frame:ShowWriteWindow(false)
    end,
    MAIL_INBOX_ITEM_TAKEN = function(index)
      if not IsVisibleMailWindow() then
        return
      end
      local receivedMailListTab = frame:GetReceivedTab()
      if receivedMailListTab:IsVisible() == false then
        return
      end
      receivedMailListTab:FillMailList()
      local readWnd = GetReadMailWindow()
      if readWnd:IsVisible() == false then
        return
      end
      readWnd:Fill()
      readWnd:UpdateBottomSection()
    end,
    MAIL_INBOX_MONEY_TAKEN = function()
      if not IsVisibleMailWindow() then
        return
      end
      local receivedMailListTab = frame:GetReceivedTab()
      if receivedMailListTab:IsVisible() == false then
        return
      end
      receivedMailListTab:FillMailList()
      local readWnd = GetReadMailWindow()
      if readWnd:IsVisible() == false then
        return
      end
      readWnd:Fill()
      readWnd:UpdateBottomSection()
    end,
    MAIL_INBOX_ATTACHMENT_TAKEN_ALL = function(mailId)
      if not IsVisibleMailWindow() then
        return
      end
      local receivedMailListTab = frame:GetReceivedTab()
      if receivedMailListTab:IsVisible() == false then
        return
      end
      if frame.isTakeOne == true then
        local wnd = GetReadMailWindow()
        frame.isTakeOne = false
        frame:WaitPage(false)
        frame.readWindow:Enable(true)
        frame.readWindow:Fill()
        if X2Mail:GetCurrentMailType() == MAIL_BALANCE_RECEIPT or X2Mail:GetCurrentMailType() == TAX_IN_KIND_RECEIPT then
          F_SOUND.PlayUISound("event_trade_money_recv", true)
        else
          F_SOUND.PlayUISound("event_trade_item_and_money_recv", true)
        end
        return
      end
      local mailIds = frame:GetVisibleTab():GetSelectedMailIds()
      for i = 1, #mailIds - 1 do
        if mailId == mailIds[i] then
          X2Mail:TakeAttachmentSequentially(mailIds[i + 1])
          frame:SetEnableButtons(nil, nil, false)
          break
        end
      end
      if mailId == mailIds[#mailIds] then
        receivedMailListTab:FillMailList()
        frame:WaitPage(false)
      end
    end,
    MAIL_INBOX_TAX_PAID = function()
      if not IsVisibleMailWindow() then
        return
      end
      frame:ShowReadWindow(false)
    end,
    INTERACTION_END = function()
      if not IsVisibleMailWindow() then
        return
      end
      MAIL_DOODADID = nil
      MAIL_WITHRECEIVER = nil
      frame:Show(false)
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(frame, events)
  function frame:Init(doodadId)
    frame:Show(true)
    frame:ShowReadWindow(false)
    frame:ShowWriteWindow(false)
    frame:WaitPage(true)
    frame:EnableContent(MAIL_TAB_INDEX.RECEIVED, false)
    frame:EnableContent(MAIL_TAB_INDEX.SENT, false)
    if doodadId == nil then
      events.MAIL_INBOX_UPDATE()
    end
  end
  return frame
end
local function ToggleMail(show, params)
  if show == nil then
    if mailFrame == nil then
      show = true
    else
      show = not mailFrame:IsVisible()
    end
  end
  local doodadId, receiver
  if params ~= nil then
    doodadId = params.doodadId
    receiver = params.receiver
  end
  if show then
    MAIL_DOODADID = doodadId
    MAIL_WITHRECEIVER = receiver
    if mailFrame == nil then
      mailFrame = CreateMailFrame("mailFrame", "UIParent")
    end
    mailFrame:Init(doodadId)
  else
    MAIL_DOODADID = nil
    MAIL_WITHRECEIVER = nil
    if mailFrame then
      mailFrame:Show(false)
    end
  end
end
ADDON:RegisterContentTriggerFunc(UIC_MAIL, ToggleMail)
X2Mail:SetReading(false)
X2Mail:SetWriting(false)
