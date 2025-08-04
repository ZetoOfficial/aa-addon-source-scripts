local CreateComercialMailFrame = function(id, parent)
  local frame = SetViewOfComercialMailFrame(id, parent)
  function frame:FillMailList(pageCurrentIndex)
    local mailCount = X2GoodsMail:GetReceivedMailCount()
    frame.countLabel:UpdateCount(X2GoodsMail:GetCountUnreadMail(), mailCount)
    frame.takeAllAttachmentsButton:Enable(mailCount > 0)
    if mailCount == 0 then
      frame:WaitPage(false)
      frame.listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
      return
    end
    local mailListKind = MAIL_LIST_END
    local datas = {}
    if pageCurrentIndex == nil then
      pageCurrentIndex = frame.listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CURRENT_PAGE)
    end
    for i = 1, PAGE_PER_MAIL_MAX_COUNT do
      local mailIndex = GetMailIdx(pageCurrentIndex, PAGE_PER_MAIL_MAX_COUNT, i)
      if mailCount < mailIndex then
        break
      end
      if mailIndex <= 0 then
        break
      end
      local mailInfo = X2GoodsMail:GetReceivedMailTitleInfo(mailIndex)
      local bodyInfo = X2GoodsMail:GetCacheBodyInfo(false, mailIndex)
      if mailInfo == nil or bodyInfo == nil then
        mailListKind = MAIL_LIST_CONTINUE
        local mailLastIndex = GetMailIdx(pageCurrentIndex, PAGE_PER_MAIL_MAX_COUNT, PAGE_PER_MAIL_MAX_COUNT)
        if mailCount < mailLastIndex then
          mailLastIndex = mailCount
        end
        X2Mail:RequestMailList(MLK_COMMERCIAL, mailIndex, mailLastIndex - mailIndex + 1)
        break
      end
      local parseInfo = ParsePipeArgFromBody(bodyInfo)
      table.insert(datas, {
        mail_id = mailInfo.mail_id,
        mail_type = mailInfo.mail_type,
        is_gift = parseInfo.gift,
        title = GetMailText(mailInfo.sender, mailInfo.title),
        is_read = mailInfo.is_read,
        recv_date = bodyInfo.recvDate
      })
    end
    frame.listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas,
      [W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] = mailCount,
      [W_MODULE.ATTRIBUTE.CURRENT_PAGE] = pageCurrentIndex
    })
    if mailListKind == MAIL_LIST_END then
      X2GoodsMail:CompleteMailList()
      frame:WaitPage(false)
    end
    if mailListKind == MAIL_LIST_CONTINUE then
      frame:WaitPageCont(true)
    end
  end
  function frame:ShowProc()
    frame:WaitPage(true)
    frame:FillMailList()
  end
  local function OnHide(self)
    if not frame.readWindow:IsVisible() then
      return
    end
    frame.readWindow:Show(false)
  end
  frame:SetHandler("OnHide", OnHide)
  local takeAllAttachmentsButton = frame.takeAllAttachmentsButton
  local function TakeAllAttchmentsButtonOnClick(self, arg)
    if arg == "RightButton" then
      return
    end
    if frame:IsVisible() == false then
      return
    end
    if X2GoodsMail:GetReceivedMailCount() > 0 then
      local pageCurrentIndex = frame.listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CURRENT_PAGE)
      local mailIndex = GetMailIdx(pageCurrentIndex, PAGE_PER_MAIL_MAX_COUNT, 1)
      local mailInfo = X2GoodsMail:GetReceivedMailTitleInfo(mailIndex)
      X2GoodsMail:TakeAttachmentSequentially(mailInfo.mail_id)
      self:Enable(false)
      frame:WaitPage(true)
    end
  end
  takeAllAttachmentsButton:SetHandler("OnClick", TakeAllAttchmentsButtonOnClick)
  local TakeAllAttachmentsButtonOnEnter = function(self)
    SetTargetAnchorTooltip(X2Locale:LocalizeUiText(COMMON_TEXT, "mail_take_all_attachments_tip"), "BOTTOMLEFT", self, "TOPLEFT", 0, 0)
  end
  takeAllAttachmentsButton:SetHandler("OnEnter", TakeAllAttachmentsButtonOnEnter)
  local TakeAllAttachmentsButtonOnLeave = function(self)
    HideTooltip()
  end
  takeAllAttachmentsButton:SetHandler("OnLeave", TakeAllAttachmentsButtonOnLeave)
  local goodsMailEvents = {
    GOODS_MAIL_INBOX_UPDATE = function(read)
      if not frame:IsVisible() then
        return
      end
      frame:FillMailList()
      if read == false then
        return
      end
      frame.readWindow:FillReceivedMailInfo()
      frame.readWindow:Show(true)
      F_SOUND.PlayUISound("event_mail_read_changed", true)
    end,
    GOODS_MAIL_INBOX_ITEM_TAKEN = function(index)
      if not frame:IsVisible() then
        return
      end
      if not frame.readWindow:IsVisible() then
        return
      end
      frame.readWindow:Show(false)
    end,
    MAIL_INBOX_ATTACHMENT_TAKEN_ALL = function(mailId)
      if frame:IsVisible() == false then
        return
      end
      if X2GoodsMail:GetReceivedMailCount() > 1 then
        local pageCurrentIndex = frame.listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CURRENT_PAGE)
        local mailIndex = GetMailIdx(pageCurrentIndex, PAGE_PER_MAIL_MAX_COUNT, 2)
        local mailInfo = X2GoodsMail:GetReceivedMailTitleInfo(mailIndex)
        X2GoodsMail:TakeAttachmentSequentially(mailInfo.mail_id)
      else
        frame:WaitPage(false)
      end
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    goodsMailEvents[event](...)
  end)
  RegistUIEvent(frame, goodsMailEvents)
  return frame
end
local comercialMailFrame = CreateComercialMailFrame("comercialMailFrame", "UIParent")
function ToggleComercialMailBox(show)
  if show == nil then
    show = not comercialMailFrame:IsVisible()
  end
  comercialMailFrame:Show(show)
end
ADDON:RegisterContentTriggerFunc(UIC_COMMERCIAL_MAIL, ToggleComercialMailBox)
