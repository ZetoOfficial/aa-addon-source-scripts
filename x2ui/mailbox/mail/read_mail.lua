function CreateReadMailWindow(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = SetViewOfReadMailWindow(id, parent)
  window.isReceivedMail = nil
  function window:SetIsReceivedMail(arg)
    self.isReceivedMail = arg
  end
  local attachReceiveButton = window.bottomSection.attachReceiveButton
  local moneyReceiveButton = window.bottomSection.moneyReceiveButton
  local curSender
  local function SenderGetter(bodyInfo, isReceivedMail)
    curSender = bodyInfo.sender
    if bodyInfo.mail_type == MAIL_BILLING then
      local text = string.format("sender(\"%s\")", bodyInfo.zone_group_name)
      local finalText = GetMailText(bodyInfo.sender, text)
      if finalText == nil then
        UIParent:Warning("[SenderGetter] sender is nil: %d, %s, %s", bodyInfo.mail_type, sender, text)
        finalText = ""
      end
      return finalText
    elseif bodyInfo.mail_type == MAIL_HOUSING_SALE then
      local titleInfo = GetMailText(bodyInfo.sender, bodyInfo.title)
      return titleInfo.sender
    elseif bodyInfo.mail_type == MAIL_BATTLE_FIELD_REWARD then
      local sender = bodyInfo.sender
      local findPos = string.find(bodyInfo.title, "title")
      if findPos ~= nil then
        local titleTemp = bodyInfo.title
        local l = string.find(titleTemp, "%(")
        if l == nil then
          sender = GetMailText(bodyInfo.sender, "sender")
        else
          local optionText = string.format("sender%s", string.sub(titleTemp, l, string.len(titleTemp)))
          sender = GetMailText(bodyInfo.sender, optionText)
        end
      end
      if sender == "" then
        UIParent:Warning("[SenderGetter] sender is nil: %d, %s, %s", bodyInfo.mail_type, sender, text)
        sender = locale.mail.deletedCharacter
      end
      return sender
    elseif bodyInfo.mail_type == MAIL_TAXRATE_CHANGED or bodyInfo.mail_type == MAIL_AUC_OFF_SUCCESS or bodyInfo.mail_type == MAIL_AUC_BID_WIN or bodyInfo.mail_type == MAIL_AUC_OFF_FAIL or bodyInfo.mail_type == MAIL_AUC_OFF_CANCEL or bodyInfo.mail_type == MAIL_AUC_BID_FAIL or bodyInfo.mail_type == MAIL_SYS_SELL_BACKPACK or bodyInfo.mail_type == MAIL_HERO_CANDIDATE_ALARM or bodyInfo.mail_type == MAIL_HERO_ELECTION_ITEM or bodyInfo.mail_type == MAIL_HOUSING_REBUILD or bodyInfo.mail_type == MAIL_TAX_IN_KIND_RECEIPT or bodyInfo.mail_type == MAIL_BALANCE_RECEIPT or bodyInfo.mail_type == MAIL_RESIDENT_BALANCE or bodyInfo.mail_type == MAIL_HERO_DROPOUT_COMEBACK_REQUEST then
      return GetMailText(bodyInfo.sender, "sender")
    else
      local sender = isReceivedMail and bodyInfo.sender or bodyInfo.receiver
      if sender == "" then
        sender = locale.mail.deletedCharacter
      end
      local replacedSender = GetMailText(sender, "sender")
      if replacedSender == "__QUEST__" then
        local questMailSender = X2Mail:GetQuestMailSender(bodyInfo.extra)
        if questMailSender ~= nil then
          replacedSender = questMailSender
        end
      end
      return replacedSender
    end
  end
  local TitleGetter = function(bodyInfo)
    if bodyInfo.mail_type == MAIL_BILLING or bodyInfo.mail_type == MAIL_TAXRATE_CHANGED or bodyInfo.mail_type == MAIL_BALANCE_RECEIPT or bodyInfo.mail_type == MAIL_RESIDENT_BALANCE then
      local text = string.format("title(\"%s\")", bodyInfo.zone_group_name)
      local finalText = GetMailText(bodyInfo.sender, text)
      if finalText == nil then
        UIParent:Warning("title is nil: %d, %s, %s", bodyInfo.mail_type, sender, text)
      end
      return finalText
    elseif bodyInfo.mail_type == MAIL_HOUSING_SALE then
      local titleInfo = GetMailText(bodyInfo.sender, bodyInfo.title)
      return titleInfo.title
    elseif bodyInfo.mail_type == MAIL_TAX_IN_KIND_RECEIPT then
      local text = string.format("title(\"%s\",%s)", bodyInfo.zone_group_name, tostring(bodyInfo.is_nation))
      return GetMailText(bodyInfo.sender, text)
    else
      return GetMailText(bodyInfo.sender, bodyInfo.title)
    end
  end
  local DateGetter = function(bodyInfo, isReceivedMail)
    if isReceivedMail then
      return baselibLocale:GetDefaultDateString(bodyInfo.recvDate.year, bodyInfo.recvDate.month, bodyInfo.recvDate.day)
    else
      return baselibLocale:GetDefaultDateString(bodyInfo.sendDate.year, bodyInfo.sendDate.month, bodyInfo.sendDate.day)
    end
  end
  function window:FillAllAttaches()
    local mailType = X2Mail:GetCurrentMailType()
    self.bottomSection:FillAllAttaches(mailType, self.isReceivedMail)
  end
  function window:Fill()
    local bodyInfo = X2Mail:GetCurrentMailBody()
    if bodyInfo == nil then
      return
    end
    self.mailId = bodyInfo.mail_id
    if self.isReceivedMail then
      self:SetTitle(locale.mail.readMail)
      if X2Friend:IsBlockedUser(bodyInfo.sender) then
        bodyInfo.title = "***"
        bodyInfo.text = "***"
      end
    else
      self:SetTitle(locale.mail.readSentMail)
    end
    self.upperSection:FillMail(SenderGetter(bodyInfo, self.isReceivedMail), TitleGetter(bodyInfo), DateGetter(bodyInfo, self.isReceivedMail), bodyInfo.mail_type, self.isReceivedMail)
    self.contentSection:FillContent(bodyInfo, curSender)
    self:FillAllAttaches()
    self:UpdateBottomButtons()
    self:ApplyAutoHeightByStack()
  end
  function window:UpdateBottomSection()
    self:UpdateCenterButton()
  end
  function AttachReceiveButtonLeftClickFunc()
    if window.mailId == nil or parent.isTakeOne == true then
      return
    end
    parent.isTakeOne = true
    X2Mail:TakeAttachmentSequentially(window.mailId)
    window:Enable(false)
    parent:WaitPage(true)
  end
  ButtonOnClickHandler(attachReceiveButton, AttachReceiveButtonLeftClickFunc)
  local function MoneyReceiveButtonLeftClickFunc()
    if parent.isTakeOne == true then
      return
    end
    X2Mail:TakeCurrentMailMoney()
    F_SOUND.PlayUISound("event_trade_money_recv", true)
  end
  ButtonOnClickHandler(moneyReceiveButton, MoneyReceiveButtonLeftClickFunc)
  function window:ShowProc()
    parent:ShowWriteWindow(false)
    X2Mail:SetReading(true)
  end
  local OnHide = function(self)
    X2Mail:ClearCurrentMail()
    X2DialogManager:DeleteByOwnerWindow(self:GetId())
    X2Mail:SetReading(false)
  end
  window:SetHandler("OnHide", OnHide)
  return window
end
