MAIL_WITHRECEIVER = true
MAIL_DOODADID = 0
function AddMailItem(bagId, slotNumber)
  if IsVisibleMailWriteWindow() == false then
    return false
  end
  if GetWriteMailWindow():IsGroupMail() == true then
    local error_msg = X2Locale:LocalizeUiText(ERROR_MSG, "MAIL_FAIL_GROUP_MAIL_ATTACH_ITEM")
    AddMessageToSysMsgWindow(error_msg)
    X2Chat:DispatchChatMessage(CMF_ETC_GROUP, error_msg)
    return true
  end
  local emptyIndex = X2Mail:GetMailEmptyItemIndex()
  if emptyIndex ~= nil then
    if X2Mail:PlaceMailItemFromBag(emptyIndex, bagId, slotNumber) then
      F_SOUND.PlayUISound("event_trade_item_putup", true)
    end
  else
    local error_msg = X2Locale:LocalizeUiText(ERROR_MSG, "MAIL_NO_MORE_ATTACHMENT")
    AddMessageToSysMsgWindow(error_msg)
    X2Chat:DispatchChatMessage(CMF_ETC_GROUP, error_msg)
  end
  return true
end
function CreateWriteMailWindow(id, parent)
  local window = SetViewOfWriteMailWindow(id, parent)
  local moneyEditsWindow = window.moneyEditsWindow
  local sendButton = window.buttonSet:GetButton("sendButton")
  local updateTimer = 0
  local groupMail = false
  local groupMailMembers = {}
  local showRosterMemberBtn = window.buttonSet:GetButton("showRosterMemberBtn")
  local function SetMoneyEditLimit(isGroupMail, range)
    if isGroupMail == nil then
      isGroupMail = false
    end
    local mailLimitStr = X2Mail:GetAttachmentMoneyLimit(isGroupMail)
    if isGroupMail == true and range ~= nil then
      mailLimitStr = F_CALC.MulNum(mailLimitStr, range)
    end
    local moneyStr
    if X2Mail:GetCurrencyForAttachment() == CURRENCY_AA_POINT then
      moneyStr = X2Util:GetMyAAPointString()
    else
      moneyStr = X2Util:GetMyMoneyString()
    end
    if mailLimitStr ~= nil and X2Util:StrNumericComp(mailLimitStr, moneyStr) == -1 then
      moneyEditsWindow:SetCurrencyAmountLimit(mailLimitStr)
    else
      moneyEditsWindow:SetCurrencyAmountLimit(moneyStr)
    end
  end
  function window:FillReplyInfos(info)
    self:FillUpper(info.sender, info.title)
  end
  local function GroupMailItemAttachLock(lock)
    window:ClearItems()
    window:EnableItems(not lock)
  end
  local function UpdateMailCost(procUpdate)
    local moneyAttached = false
    local _, _, _, moneyAmount = window:GetInfo()
    if moneyAmount ~= "0" then
      moneyAttached = true
    end
    local exchangeFee = X2Util:CalcCurrencyExchangeFee(moneyAmount)
    if groupMail == true and procUpdate ~= true then
      local unitMoney = X2Util:DivideNumberString(moneyAmount, tostring(#groupMailMembers))
      moneyEditsWindow:SetAmountStr(X2Util:MultiplyNumberString(unitMoney, tostring(#groupMailMembers)))
      exchangeFee = X2Util:MultiplyNumberString(X2Util:CalcGroupMailExchangeFee(unitMoney), tostring(#groupMailMembers))
    end
    window:UpdateExchangeFee(exchangeFee)
    local expressCostStr = F_MONEY:GetCostStringByCurrency(X2Mail:GetCurrencyForFee(), X2Mail:GetExpressMailCost(moneyAttached))
    local normalCostStr = F_MONEY:GetCostStringByCurrency(X2Mail:GetCurrencyForFee(), X2Mail:GetNormalMailCost(moneyAttached))
    local expressText = string.format("%s %s", locale.mail.expressMail, expressCostStr)
    local normalText = string.format("%s %s", locale.mail.normalMail, normalCostStr)
    if groupMail == true then
      expressText = string.format("%sx %d", expressText, #groupMailMembers)
      normalText = string.format("%sx %d", normalText, #groupMailMembers)
    end
    local datas = window.radioGroup:GetData()
    local selectedIndex = window.radioGroup:GetIndexByValue(window.radioGroup:GetCheckedData() or MAIL_EXPRESS)
    datas[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {
      {
        text = expressText,
        tooltip = locale.mail.expressDelivery(MakeMoneyText(tostring(X2Mail:GetExpressMailAttachmentCost()))),
        value = MAIL_EXPRESS
      },
      {
        text = normalText,
        tooltip = locale.mail.generalDelivery(MakeMoneyText(tostring(X2Mail:GetNormalMailAttachmentCost()))),
        value = MAIL_NORMAL
      }
    }
    datas[W_MODULE.ATTRIBUTE.SELECT_INDEX] = selectedIndex
    window.radioGroup:SetData(datas)
    if groupMail == true and procUpdate then
      updateTimer = 0
      if window:HasHandler("OnUpdate") == false then
        window:SetHandler("OnUpdate", window.OnUpdate)
      end
      if sendButton:IsEnabled() then
        sendButton:Enable(false)
      end
    end
  end
  function window:Clear()
    self:ClearUpper()
    GroupMailItemAttachLock(false)
    groupMail = false
    groupMailMembers = {}
    UpdateMailCost()
    SetMoneyEditLimit()
  end
  window.buttonSet:UpdateButton("sendButton", {
    clickFunc = function()
      local mailInfo = {}
      mailInfo.receiver, mailInfo.title, mailInfo.text, mailInfo.money = window:GetInfo()
      if MAIL_DOODADID ~= nil then
        mailInfo.doodadId = string.format("%d", MAIL_DOODADID)
      else
        mailInfo.doodadId = 0
      end
      mailInfo.type = window.radioGroup:GetCheckedData()
      if MAIL_WITHRECEIVER == true then
        mailInfo.withReceiver = string.format("%d", 1)
      else
        mailInfo.withReceiver = string.format("%d", 0)
      end
      if groupMail == true then
        mailInfo.groupMail = true
        mailInfo.receivers = groupMailMembers
        GroupMailItemAttachLock(false)
      end
      X2Mail:SendMail(mailInfo)
      F_SOUND.PlayUISound("event_mail_send", true)
      window:Clear()
      ADDON:ShowContent(UIC_ROSTER_MANAGER_WND, false)
    end
  })
  function window:LoadRosterMember(registInfo)
    if registInfo ~= nil then
      if registInfo.groupMailMembers == nil then
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "MAIL_FAIL_GROUP_MAIL_SIZE"))
      else
        groupMail = true
        groupMailMembers = registInfo.groupMailMembers
        self:FillUpper(registInfo.titleName, nil, true)
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(COMMON_TEXT, "group_mail_load_members_notice"))
        self:UpdateExchangeFee(X2Util:GetGroupMailExchangeFee())
        SetMoneyEditLimit(groupMail, #groupMailMembers)
      end
      UpdateMailCost()
      GroupMailItemAttachLock(groupMail)
    end
  end
  function showRosterMemberBtn:OnClick(arg)
    if arg == "LeftButton" then
      ADDON:ShowContent(UIC_ROSTER_MANAGER_WND, true, {
        type = ROSTER_ROLE_MAIL,
        callFunc = function(infos)
          window:LoadRosterMember(infos)
        end
      })
    end
  end
  showRosterMemberBtn:SetHandler("OnClick", showRosterMemberBtn.OnClick)
  function window:OnUpdate(dt)
    if groupMail == true then
      updateTimer = updateTimer + dt
    else
      updateTimer = 10000
    end
    if updateTimer > 1000 then
      UpdateMailCost()
      self:ReleaseHandler("OnUpdate")
      window.buttonSet:UpdateButton("sendButton", {enable = true})
      updateTimer = 0
    end
  end
  function window:ShowProc()
    self:Clear()
    sendButton:Enable(true)
    GetReadMailWindow():Show(false)
    ADDON:ShowContent(UIC_BAG, true)
    X2Mail:SetWriting(true)
  end
  function window:OnHide()
    self:ClearUpper()
    InitLockToBagSlot()
    X2Mail:SetWriting(false)
    updateTimer = 0
    self:ReleaseHandler("OnUpdate", window.OnUpdate)
    ADDON:ShowContent(UIC_ROSTER_MANAGER_WND, false)
  end
  window:SetHandler("OnHide", window.OnHide)
  function moneyEditsWindow:MoneyEditProc()
    UpdateMailCost(true)
  end
  function window:IsGroupMail()
    return groupMail
  end
  local mailItemEvents = {
    MAIL_WRITE_ITEM_UPDATE = function(index)
      if window:IsVisible() == false then
        return
      end
      if index < 1 or index > MAIL_ATTACHMENT_MAX_COUNT then
        LuaAssert(string.format("MAIL_WRITE_ITEM_UPDATE - invalid index : %d", index))
        return
      end
      window:UpdateItem(index)
      UpdateMailCost()
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    mailItemEvents[event](...)
  end)
  window:RegisterEvent("MAIL_WRITE_ITEM_UPDATE")
  return window
end
