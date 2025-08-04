CONFIRM_TYPE_BUY = 1
CONFIRM_TYPE_GO_CART = 2
CONFIRM_TYPE_PRESENT = 3
local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
function CreateConfirmFrame(id, parent)
  local frame = SetViewOfConfirmFrame(id, parent)
  local selectedgoodsInfo, confirmType
  local locked = false
  local function OnHide()
    selectedgoodsInfo = nil
    confirmType = nil
  end
  frame:SetHandler("OnHide", OnHide)
  function frame:SetItemInfo()
    if selectedgoodsInfo == nil then
      return
    end
    local goodsInfo = selectedgoodsInfo.details[selectedgoodsInfo.selectedDetailIndex]
    if goodsInfo == nil then
      return
    end
    local itemInfo = X2Item:GetItemInfoByType(goodsInfo.itemType)
    if itemInfo == nil then
      return
    end
    frame.itemInfoTitleBox.topSection:SetGoodsInfo(itemInfo, selectedgoodsInfo.name, goodsInfo.count)
    frame.itemInfoTitleBox.topSection:SetPriceInfo(goodsInfo.price, goodsInfo.priceType, goodsInfo.payItemType, goodsInfo.disPrice)
    frame.itemInfoTitleBox.topSection:SetSaleInfo(selectedgoodsInfo.limited)
    frame.itemInfoTitleBox.topSection:SetBuyCounfInfo(selectedgoodsInfo.limitType, selectedgoodsInfo.remainBuyCount, selectedgoodsInfo.buyCount)
    frame.itemInfoTitleBox:SetBonusInfo(goodsInfo.bonusItemInfo, goodsInfo.bonusAAPoint)
  end
  local function SetCountInfo()
    local detailInfos = selectedgoodsInfo.details
    if detailInfos == nil then
      frame.goodsCount:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
      return
    end
    local checkedIndex = selectedgoodsInfo.selectedDetailIndex
    local count = math.min(#detailInfos, GOOD_DETAIL_MAX_COUNT)
    local datas = {}
    for i = 1, #detailInfos do
      local detailInfo = detailInfos[i]
      local priceText = ""
      if detailInfo.disPrice ~= nil then
        priceText = SettingGoodPriceText(detailInfo.disPrice, detailInfo.priceType, nil, detailInfo.payItemType)
      else
        priceText = SettingGoodPriceText(detailInfo.price, detailInfo.priceType, nil, detailInfo.payItemType)
      end
      local drawableInfo = GetIngameshopEventTypeKey(detailInfo.eventType or "none")
      local item = {
        [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {
          text = locale.common.GetAmount(detailInfo.count),
          value = i
        },
        priceText = priceText
      }
      if drawableInfo ~= nil then
        item[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA].icon = {
          path = drawableInfo.path,
          key = drawableInfo.key,
          anchor = "right",
          visible = true
        }
      end
      table.insert(datas, item)
    end
    frame.goodsCount:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas,
      [W_MODULE.ATTRIBUTE.SELECT_INDEX] = checkIndex
    })
  end
  local function GetRefundMessage()
    if not baselibLocale.visibleRefundInfo then
      return ""
    end
    if confirmType == CONFIRM_TYPE_GO_CART then
      return ""
    end
    if not baselibLocale.visibleAddedRefundInfo then
      if confirmType ~= CONFIRM_TYPE_PRESENT then
        return ""
      end
      return GetUIText(INGAMESHOP_TEXT, "presentIsNotRefund")
    end
    local existAACashGoods = false
    if selectedgoodsInfo.package == nil then
      local detailInfos = selectedgoodsInfo.details
      for i = 1, #detailInfos do
        local detailInfo = detailInfos[i]
        if detailInfo.priceType == PRICE_TYPE_AA_CASH then
          existAACashGoods = true
        end
      end
    else
      local selectedInfo = selectedgoodsInfo.details[selectedgoodsInfo.selectedDetailIndex]
      if selectedInfo.priceType == PRICE_TYPE_AA_CASH then
        existAACashGoods = true
      end
    end
    if not existAACashGoods then
      return ""
    end
    if confirmType == CONFIRM_TYPE_PRESENT then
      return GetUIText(INGAMESHOP_TEXT, "presentIsNotRefund")
    else
      return GetUIText(COMMON_TEXT, "ingameshop_aacash_goods_refund_rule")
    end
  end
  local function SetFriendInfo()
    local isPresent = confirmType == CONFIRM_TYPE_PRESENT
    frame.friendSection:Fill(isPresent)
  end
  function frame:UpdateButtons()
    local cmdUi = selectedgoodsInfo.cmdUi
    if selectedgoodsInfo.limited ~= nil and selectedgoodsInfo.limited.stopSaleReason ~= STOP_SALE_NONE then
      cmdUi = nil
    end
    local enable = false
    if locked == true then
      enable = false
    elseif confirmType == CONFIRM_TYPE_BUY then
      enable = true
    elseif confirmType == CONFIRM_TYPE_GO_CART then
      if cmdUi == CU_ALL or cmdUi == CU_BUY_CART then
        enable = true
      end
    elseif confirmType == CONFIRM_TYPE_PRESENT and (cmdUi == CU_ALL or cmdUi == CU_BUY_PRESENT) then
      enable = true
    end
    frame.buttonSet:UpdateButton("ok", {enable = enable})
  end
  frame.buttonSet:UpdateButton("ok", {
    clickFunc = function()
      if confirmType == CONFIRM_TYPE_BUY then
        X2InGameShop:RequestBuy(BM_SELECTED, "")
      elseif confirmType == CONFIRM_TYPE_GO_CART then
        local result = X2InGameShop:PutSelectedGoodsInCart()
        if result ~= CFR_NONE then
          inGameShopFrame.resultFrame:ShowCartResultInfo(result)
        end
        frame:Show(false)
      elseif confirmType == CONFIRM_TYPE_PRESENT then
        if frame.editbox:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT) ~= "" then
          X2InGameShop:RequestBuy(BM_SELECTED, frame.editbox:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT))
        else
          systemAlertWindow:AddMessage(locale.inGameShop.needFriendName)
          return
        end
      end
    end
  })
  function frame:SetLayout(confirmTypeArg, selectedgoodsInfoArg)
    if confirmTypeArg == nil then
      confirmTypeArg = confirmType
    end
    if confirmTypeArg == nil then
      self:Show(false)
      return
    end
    confirmType = confirmTypeArg
    selectedgoodsInfo = selectedgoodsInfoArg
    self:SetItemInfo()
    SetCountInfo()
    SetFriendInfo()
    frame.refundMessage:SetData({
      [W_MODULE.ATTRIBUTE.TEXT] = GetRefundMessage(),
      type = "warning"
    })
    local titleStr = ""
    if confirmType == CONFIRM_TYPE_BUY then
      titleStr = locale.common.buy
    elseif confirmType == CONFIRM_TYPE_GO_CART then
      titleStr = locale.inGameShop.putToCart
    elseif confirmType == CONFIRM_TYPE_PRESENT then
      titleStr = locale.common.present
    end
    self:SetTitle(titleStr)
    self:ApplyOkButtonEnablement()
    self:ApplyAutoHeightByStack()
    self:Show(true)
  end
  function frame:Lock(lock)
    locked = lock
    if self:IsVisible() then
      self:UpdateButtons()
    end
  end
  function frame:UpdateSelectedDetailIndex(index)
    if selectedgoodsInfo == nil then
      return
    end
    selectedgoodsInfo.selectedDetailIndex = index
  end
  return frame
end
