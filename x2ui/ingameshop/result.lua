function CreateResultFrame(id, parent)
  local frame = SetViewOfResultFrame(id, parent)
  local curOpenType
  local MakeReceiveWayStr = function(receiveWay)
    if receiveWay == ICS_GRW_CHARGED_MAIL then
      return GetUIText(WINDOW_TITLE_TEXT, "commercial_mail")
    elseif receiveWay == ICS_GRW_EXPRESSS_MAIL then
      return GetUIText(WINDOW_TITLE_TEXT, "mail")
    elseif receiveWay == ICS_GRW_INVENTORY then
      return GetUIText(INFOBAR_MENU_TEXT, "bag")
    end
    return ""
  end
  local function MakeResultMessage(openType, reason, receiveWay)
    if openType == BUY_RESULT_OPEN_TYPE_CART then
      if reason == CFR_FULL then
        return locale.inGameShop.putToCartFullError
      elseif reason == CFR_NORMAL then
        return locale.inGameShop.putToCartNormalError
      end
    elseif reason == BFR_NONE then
      if openType == BUY_RESULT_OPEN_TYPE_PRESENT then
        return locale.inGameShop.noticePresentGood
      else
        return locale.inGameShop.noticeBuyGood(MakeReceiveWayStr(receiveWay))
      end
    elseif reason == BFR_CASH then
      return locale.inGameShop.cashError
    elseif reason == BFR_AA_POINT then
      if X2Player:GetExchangeRatio() > 0 then
        return GetUIText(ERROR_MSG, "INGAME_SHOP_NOT_ENOUGH_AA_POINT")
      end
      return GetUIText(ERROR_MSG, "NOT_ENOUGH_AA_POINT")
    elseif reason == BFR_FRIEND_NAME then
      return locale.inGameShop.friendNameError
    elseif reason == BFR_SOLD_OUT then
      return locale.inGameShop.soldOutError
    elseif reason == BFR_EXPIRED_DATE then
      return locale.inGameShop.expiredDateError2
    elseif reason == BFR_COUNT_PER_ACCOUNT then
      return locale.inGameShop.countPerAccoutError
    elseif reason == BFR_NORMAL or reason == BFR_BILL then
      return locale.inGameShop.normalError
    elseif reason == BFR_SAME_ACCOUNT then
      return locale.inGameShop.sameAccountError
    elseif reason == BFR_LIMITED_TOTAL_PRICE then
      return locale.inGameShop.limitedTotalPriceError
    elseif reason == BFR_BM_MILEAGE then
      return locale.inGameShop.bmMileageError
    elseif reason == BFR_GOLD then
      return locale.inGameShop.goldError
    elseif reason == BFR_INVALID_ACCOUNT then
      return locale.inGameShop.invalidAccountError
    elseif reason == BFR_DELETED_CHARACTER then
      return locale.inGameShop.deletedCharacterError
    elseif reason == BFR_TRANSFER_CHARACTER then
      return locale.inGameShop.transferCharacterError
    elseif reason == BFR_CANNOT_USE_AACOIN_FOR_GIFT then
      return locale.inGameShop.useAACoinForGiftError
    else
      return ""
    end
  end
  function frame:ShowBuyResultInfo()
    local buyResultInfo = X2InGameShop:GetBuyResult()
    local present = buyResultInfo.present
    local reason = buyResultInfo.reason
    local receiveWay = buyResultInfo.receiveWay
    if reason == BFR_SECOND_PASSWORD then
      return false
    end
    local title = ""
    if present then
      curOpenType = BUY_RESULT_OPEN_TYPE_PRESENT
      title = GetUIText(INGAMESHOP_TEXT, "resultPresent")
    else
      curOpenType = BUY_RESULT_OPEN_TYPE_BUY
      title = GetUIText(INGAMESHOP_TEXT, "resultBuy")
    end
    local message = MakeResultMessage(curOpenType, reason, receiveWay)
    if reason == BFR_CASH or reason == BFR_AA_POINT or reason == BFR_FRIEND_NAME or reason == BFR_BM_MILEAGE or reason == BFR_GOLD then
      local useCancelButton = false
      if reason == BFR_CASH then
        useCancelButton = true
      elseif reason == BFR_AA_POINT then
        useCancelButton = X2Player:GetExchangeRatio() > 0
      end
      self:ShowResultWithoutDetail(title, message, curOpenType, reason, useCancelButton)
      return true
    end
    self.window:SetTitle(title)
    self.window.message:SetData({
      [W_MODULE.ATTRIBUTE.TEXT] = message
    })
    local infos = buyResultInfo.infos
    self.window.resultList:Update(infos, present, reason)
    self.window.moneyListCtrl:Fill(buyResultInfo)
    self.window:ApplyAutoHeightByStack()
    self:Show(true)
    self:Raise()
    return true
  end
  function frame:ShowCartResultInfo(reason)
    curOpenType = BUY_RESULT_OPEN_TYPE_CART
    self:ShowResultWithoutDetail(locale.inGameShop.resultPutToCart, MakeResultMessage(curOpenType, reason, ICS_GRW_INVALID), curOpenType, reason, reason == CFR_FULL)
  end
  function frame.window:OnClose()
    frame:Show(false)
  end
  function frame:ShowProc()
    self.window:Show(true)
    if parent.waiting ~= nil and parent.waiting:IsVisible() == true then
      parent.waiting:Raise()
    end
  end
  local function OnHide(self)
    curOpenType = nil
    self.window:Show(false)
  end
  frame:SetHandler("OnHide", OnHide)
  return frame
end
