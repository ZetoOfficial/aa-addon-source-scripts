function CreateStoreRebuyFrame(window, cmdWindow)
  SetViewOfStoreRebuyFrame(window)
  local rebuyList = window.buyList
  local pageControl = window.pageControl
  local rebuyCartList = window.cartList
  local spinner = window.spinner
  local drainButton = window.drainButton
  local cartListCount = window.cartListCount
  window.cartBag = {}
  function window:Init(show)
    local maxItem = STORE_MAX_DEFAULT_ITEM_COLUMN * STORE_MAX_BUY_ROW
    for i = 1, maxItem do
      local item = rebuyList[i]
      item:Init()
      window.cartBag[i] = {}
    end
  end
  function window:AppendItem(index, itemInfo, itemIndex)
    if itemInfo == nil then
      return
    end
    local item = rebuyList[index]
    item:Show(true)
    itemInfo.cost = itemInfo.refund
    item:Update(itemInfo)
    item:SetTooltip(itemInfo)
    local button, icon = item:GetButton()
    function button:OnClick(arg)
      if icon.info == nil then
        return
      end
      if itemInfo ~= nil then
        rebuyCartList:AppendItem(itemInfo, itemInfo.stack)
      end
    end
    button:SetHandler("OnClick", button.OnClick)
    function icon:OnClickProc(arg)
      button:OnClick(arg)
    end
  end
  function window:PageInit(soldItems)
    if soldItems == nil then
      soldItems = X2Store:GetSoldHistoryItemList()
    end
    local soldItemCount = soldItems == nil and 0 or #soldItems
    local maxItem = STORE_MAX_DEFAULT_ITEM_COLUMN * STORE_MAX_BUY_ROW
    pageControl:SetCurrentPage(1, false)
    pageControl:SetPageByItemCount(soldItemCount, maxItem)
    pageControl:Refresh()
  end
  function window:Update(soldItems, pageIndex)
    if soldItems == nil then
      soldItems = X2Store:GetSoldHistoryItemList()
    end
    if pageIndex == nil then
      pageIndex = pageControl:GetCurrentPageIndex() - 1 or 0
    end
    local maxItem = STORE_MAX_DEFAULT_ITEM_COLUMN * STORE_MAX_BUY_ROW
    for i = 1, maxItem do
      rebuyList[i]:Init()
    end
    if soldItems ~= nil then
      local curItemIndex = (pageIndex or 0) * maxItem
      local itemIndex = 1 + curItemIndex
      for i = 1, maxItem do
        local reBuyItem = soldItems[itemIndex]
        self:AppendItem(i, reBuyItem, itemIndex)
        itemIndex = itemIndex + 1
      end
    end
  end
  function pageControl:OnPageChanged(pageIndex, countPerPage)
    if pageIndex > self.maxPage then
      window:Init(true)
    end
    window:Update(nil, pageIndex - 1)
  end
  local function GetCartEmptySlotNumber()
    for i = 1, #window.cartBag do
      local bag = window.cartBag[i]
      if bag[1] == nil then
        return i
      end
    end
    return "full"
  end
  function CanRebuyItem(itemInfo)
    for i = 1, #window.cartBag do
      local bag = window.cartBag[i]
      if bag[1] ~= nil then
        local curCount = bag[2]
        local bagIndex = bag[1].goodIndex
        local itemIndex = itemInfo.goodIndex
        if bag[1] ~= nil and bagIndex == itemIndex then
          return false
        end
      end
    end
    return true
  end
  function rebuyCartList:Init()
    local maxItem = STORE_MAX_CART_COL * STORE_MAX_CART_ROW
    for i = 1, maxItem do
      local item = rebuyCartList[i]
      item.itemIndex = nil
      item:Init()
      window.cartBag[i] = {}
    end
    cartListCount:SetText(locale.store.cartList(0, STORE_MAX_CART_COL))
    X2Store:ClearBuyBackCartList()
  end
  function rebuyCartList:AppendItem(itemInfo, stackCount)
    if CanRebuyItem(itemInfo) == false then
      return
    end
    local cartIndex = GetCartEmptySlotNumber()
    if cartIndex == "full" then
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, locale.store.cartNoSlot)
      AddMessageToSysMsgWindow(locale.store.cartNoSlot)
      return
    end
    local item = rebuyCartList[cartIndex]
    item:Show(true)
    item:SetInfo(itemInfo)
    item:SetStack(tostring(stackCount))
    function item:OnClick(arg)
      HideTooltip()
      X2Store:ClearCursorOnStoreClose()
      self:Init()
      window.cartBag[cartIndex] = {}
      cmdWindow:UpdateCostDetail()
      cartListCount:SetText(locale.store.cartList(GetCartFullSlotCount(window.cartBag), STORE_MAX_CART_COL))
    end
    item:SetHandler("OnClick", item.OnClick)
    window.cartBag[cartIndex] = {itemInfo, stackCount}
    cartListCount:SetText(locale.store.cartList(GetCartFullSlotCount(window.cartBag), STORE_MAX_CART_COL))
    cmdWindow:UpdateCostDetail()
  end
  function drainButton:OnClick(arg)
    if arg == "LeftButton" then
      X2Store:ClearCursorOnStoreClose()
      if GetCartEmptySlotCount(window.cartBag) == 10 then
        AddMessageToSysMsgWindow(locale.store.emptyCartListMsg)
      end
      rebuyCartList:Init()
      cmdWindow:UpdateCostDetail()
    end
  end
  drainButton:SetHandler("OnClick", drainButton.OnClick)
  function drainButton:OnEnter()
    SetTooltip(locale.store.drain_tip, self)
  end
  drainButton:SetHandler("OnEnter", drainButton.OnEnter)
end
