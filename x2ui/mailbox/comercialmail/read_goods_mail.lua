function CreateReadGoodsMailWindow(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450), 505)
  window:SetTitle(GetUIText(MAIL_TEXT, "commercial_read_mail_title"))
  window:SetSounds("mail_read")
  local upperSection = CreateUpperSectionOfReadMail(window, true)
  local contentSection = CreateContentSectionOfReadMail(window, true)
  local bottomSection = CreateBottomSectionOfReadMail(window, true)
  window:RegisterStack(bottomSection, 10)
  window:ApplyAutoHeightByStack()
  local mailId
  local isGift = false
  local mailType, priceType
  local isRefund = false
  bottomSection.buttonSet:UpdateButton("receiveButton", {
    clickFunc = function(self)
      if X2GoodsMail:GetCurrentMailAttachedItemCount() == 0 then
        return
      end
      local function DialogHandler(wnd, infoTable)
        wnd:SetTitle(GetUIText(MAIL_TEXT, "goods_receive"))
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "GetReceiveFreeItemMsgContent")
        }
        wnd:RegisterStack(W_MODULE:Create("topText", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        local processedIconData = {}
        for i = 1, X2GoodsMail:GetCurrentMailAttachedItemCount() do
          local itemInfo = X2GoodsMail:GetCurrentMailItem(i)
          if itemInfo ~= nil then
            local data = {
              info = itemInfo,
              stack = GetItemStackCount(itemInfo)
            }
            table.insert(processedIconData, data)
          end
        end
        local iconGroupData = {
          titleInfo = {
            title = GetUIText(PREMIUM_TEXT, "goods")
          },
          iconGroupInfo = {iconInfo = processedIconData}
        }
        wnd:RegisterStack(W_MODULE:Create("iconGroup", wnd, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, iconGroupData))
        local bottomContent
        if mailType == MAIL_CHARGED and not isGift and isRefund and priceType == PRICE_TYPE_AA_CASH then
          bottomContent = GetUIText(MAIL_TEXT, "goods_receive_msg_content")
        end
        if bottomContent ~= nil then
          local bottomeData = {
            type = "warning",
            [W_MODULE.ATTRIBUTE.TEXT] = bottomContent
          }
          wnd:RegisterStack(W_MODULE:Create("bottomText", wnd, W_MODULE.TYPES.TEXTBOX, bottomeData))
        end
        function wnd:OkProc()
          X2GoodsMail:TakeAllCurrentMailItem()
          window:Show(false)
          F_SOUND.PlayUISound("event_trade_item_recv")
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, window:GetId())
    end
  })
  local function FillUpperSection(bodyInfo, parseInfo)
    upperSection:FillCommercialMail(GetMailText(bodyInfo.sender, "sender"), GetMailText(bodyInfo.sender, bodyInfo.title), baselibLocale:GetDefaultDateString(bodyInfo.recvDate.year, bodyInfo.recvDate.month, bodyInfo.recvDate.day), bodyInfo.mail_type, parseInfo.gift)
  end
  local GetCustomRefundMsg = function(isGift, enableRefund, priceType)
    if not isGift and priceType == PRICE_TYPE_AA_CASH then
      return X2Locale:LocalizeUiText(COMMON_TEXT, "commecial_mail_aacash_goods_refund_rule")
    else
      return X2Locale:LocalizeUiText(MAIL_TEXT, "refund_life_time_item")
    end
  end
  local function FillContent(bodyTextInfo, parseInfo, enableRefund)
    local bodyStr = type(bodyTextInfo) ~= "table" and bodyTextInfo or bodyTextInfo.content or ""
    contentSection:FillContent(bodyStr)
    if contentSection.SetRefundInfo ~= nil then
      local str = GetCustomRefundMsg(parseInfo.gift, enableRefund, priceType)
      contentSection:SetRefundInfo(enableRefund, str)
    end
  end
  local function FillAttachItems()
    local count = X2GoodsMail:GetCurrentMailAttachedItemCount()
    if count == 0 then
      bottomSection:FillAttachItems(nil)
      bottomSection.buttonSet:UpdateButton("receiveButton", {enable = false})
      return
    end
    local datas = {}
    for i = 1, count do
      local mailItemInfo = X2GoodsMail:GetCurrentMailItem(i)
      if mailItemInfo ~= nil then
        table.insert(datas, {
          info = mailItemInfo,
          stack = GetItemStackCount(mailItemInfo)
        })
      end
    end
    bottomSection:FillAttachItems(datas)
    bottomSection.buttonSet:UpdateButton("receiveButton", {enable = true})
  end
  local function Clear()
    mailId = nil
    isGift = false
    mailType = nil
    priceType = nil
    isRefund = false
  end
  local GetEnableRefund = function(refund, endTime)
    if not refund then
      return false
    end
    local beginTime = X2Util:GetCurrentFileTimeStr()
    local timeTable = X2Util:DiffTimeTable("Dhm", endTime, beginTime)
    if timeTable.over then
      return false
    end
    return true
  end
  function window:FillReceivedMailInfo()
    local bodyInfo = X2GoodsMail:GetCurrentMailBody()
    if bodyInfo == nil then
      window:Show(false)
      Clear()
      return
    end
    local parseInfo = ParsePipeArgFromBody(bodyInfo)
    if parseInfo == nil then
      window:Show(false)
      Clear()
      return
    end
    local bodyTextInfo = GetMailText(bodyInfo.sender, X2Util:ErasePipeArgsFromText(bodyInfo.text))
    local enableRefund = GetEnableRefund(parseInfo.refund, parseInfo.limit_file_time)
    mailId = bodyInfo.mail_id
    mailType = bodyInfo.mail_type
    isGift = parseInfo.gift
    isRefund = enableRefund
    priceType = bodyTextInfo.priceType
    FillUpperSection(bodyInfo, parseInfo)
    FillContent(bodyTextInfo, parseInfo, enableRefund)
    FillAttachItems()
  end
  local function OnHide()
    Clear()
    X2GoodsMail:ClearCurrentMail()
  end
  window:SetHandler("OnHide", OnHide)
  return window
end
