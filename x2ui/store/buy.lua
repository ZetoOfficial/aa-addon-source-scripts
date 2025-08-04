function CreateStoreBuyFrame(window, cmdWindow, searchFrame)
  SetViewOfStoreBuyFrame(window)
  local itemList
  local buyList = window.buyList
  local pageControl = window.pageControl
  local cartList = window.cartList
  local spinner = window.spinner
  local drainButton = window.drainButton
  local cartListCount = window.cartListCount
  window.cartBag = {}
  function drainButton:OnClick(arg)
    if arg == "LeftButton" then
      X2Store:ClearCursorOnStoreClose()
      if GetCartEmptySlotCount(window.cartBag) == 10 then
        AddMessageToSysMsgWindow(locale.store.emptyCartListMsg)
      end
      cartList:Init()
      cmdWindow:UpdateCostDetail()
    end
  end
  drainButton:SetHandler("OnClick", drainButton.OnClick)
  function drainButton:OnEnter()
    SetTooltip(locale.store.drain_tip, self)
  end
  drainButton:SetHandler("OnEnter", drainButton.OnEnter)
  local function GetCartEmptySlotNumber()
    for i = 1, #window.cartBag do
      local bag = window.cartBag[i]
      if bag[1] == nil then
        return i
      end
    end
    return "full"
  end
  local function CheckDuplication(itemInfo)
    if itemInfo.soldout == true then
      return true
    end
    if itemInfo.singless ~= true then
      return false
    end
    for i = 1, #window.cartBag do
      local bag = window.cartBag[i]
      if bag[1] ~= nil and bag[1].goodIndex == itemInfo.goodIndex then
        return true
      end
    end
    return false
  end
  local function UpdateRefreshBtnTooltip()
    if window.refreshButton ~= nil then
      local info = X2Store:GetRandomShopStoreRefreshCount()
      if info == nil then
        window.refreshButton:Enable(false)
        window.refreshButton.tooltip = GetCommonText("random_shop_refresh_tooltip_unused")
      elseif info.freeCnt == info.freeMax and info.chargeCnt == info.chargeMax then
        window.refreshButton:Enable(false)
        window.refreshButton.tooltip = GetCommonText("random_shop_refresh_tooltip_warning")
      else
        window.refreshButton:Enable(true)
        window.refreshButton.tooltip = GetCommonText("random_shop_refresh_tooltip", F_TEXT.SetSlashFormat(info.freeCnt, info.freeMax), F_TEXT.SetSlashFormat(info.chargeCnt, info.chargeMax))
      end
    end
  end
  local function UseSpinner(itemInfo, maxStack)
    if spinner:IsEnabled() ~= true then
      return false
    end
    if itemInfo ~= nil and itemInfo.soldout == true then
      return false
    end
    if itemInfo.purchaseType ~= nil and itemInfo.purchaseType > MPT_ALLWAYS then
      maxStack = itemInfo.purchaseLimit - itemInfo.purchaseBuyCount - GetCartItemCount(itemInfo)
      if maxStack == 0 then
        return false
      end
    end
    spinner:Show(true)
    spinner:SetMinMaxValues(1, maxStack)
    spinner.itemInfo = itemInfo
    return true
  end
  local ChangedCartItemInfo = function(bag, item, count)
    item:SetStack(tostring(count))
    bag[2] = count
  end
  function cartList:Init()
    local maxItem = STORE_MAX_CART_COL * STORE_MAX_CART_ROW
    for i = 1, maxItem do
      local item = cartList[i]
      item.itemIndex = nil
      item:Init()
      window.cartBag[i] = {}
    end
    cartListCount:SetText(locale.store.cartList(0, STORE_MAX_CART_COL))
  end
  function GetCartItemCount(itemInfo)
    local totalCount = 0
    for i = 1, #window.cartBag do
      local bag = window.cartBag[i]
      if bag[1] ~= nil then
        local curCount = bag[2]
        local bagIndex = bag[1].goodIndex
        local itemIndex = itemInfo.goodIndex
        if bag[1] ~= nil and bagIndex == itemIndex then
          totalCount = totalCount + curCount
        end
      end
    end
    return totalCount
  end
  function CanBuyMerchantGoodsLimitPurchase(itemInfo, buyCount)
    if itemInfo.purchaseType == nil or itemInfo.purchaseType == MPT_ALLWAYS then
      return true
    end
    local buyRemainCount = itemInfo.purchaseLimit - itemInfo.purchaseBuyCount
    if buyRemainCount <= 0 then
      AddMessageToSysMsgWindow(locale.store.buyFailedMerchantGoodLimitPurchase(X2Item:Name(itemInfo.itemType), tostring(itemInfo.purchaseLimit), itemInfo.purchaseType))
      return false
    end
    local totalCount = buyCount + GetCartItemCount(itemInfo)
    if buyRemainCount < totalCount then
      AddMessageToSysMsgWindow(locale.store.buyFailedMerchantGoodLimitPurchase(X2Item:Name(itemInfo.itemType), tostring(itemInfo.purchaseLimit), itemInfo.purchaseType))
      return false
    end
    return true
  end
  function cartList:AppendStackItem(itemInfo, selectedCount)
    local maxStack = itemInfo.maxStack
    local cartListCount = STORE_MAX_CART_COL * STORE_MAX_CART_ROW
    selectedCount = tonumber(selectedCount)
    if CanBuyMerchantGoodsLimitPurchase(itemInfo, selectedCount) == false then
      return
    end
    if CheckDuplication(itemInfo) then
      return
    end
    if GetCartEmptySlotCount(window.cartBag) == cartListCount then
      if not cmdWindow:CheckBundlePriceOverLimit(itemInfo, selectedCount, GetCommonText("store_buy_money_limit")) then
        return
      end
      cartList:AppendItem(itemInfo, selectedCount)
      return
    end
    for i = 1, #window.cartBag do
      local bag = window.cartBag[i]
      if bag[1] ~= nil then
        local item = cartList[i]
        local curCount = bag[2]
        local bagIndex = bag[1].goodIndex
        local itemIndex = itemInfo.goodIndex
        if bagIndex == itemIndex and maxStack > curCount then
          local add = 0
          local total = curCount + selectedCount
          if maxStack < total then
            add = total - maxStack
          end
          if add > 0 then
            if not cmdWindow:CheckBundlePriceOverLimit(itemInfo, maxStack, GetCommonText("store_buy_money_limit")) then
              return
            end
            ChangedCartItemInfo(bag, item, maxStack)
            cartList:AppendItem(itemInfo, add)
          else
            if not cmdWindow:CheckBundlePriceOverLimit(itemInfo, total, GetCommonText("store_buy_money_limit")) then
              return
            end
            ChangedCartItemInfo(bag, item, total)
          end
          cmdWindow:UpdateCostDetail()
          return
        end
      end
    end
    cartList:AppendItem(itemInfo, selectedCount)
  end
  function cartList:AppendItem(itemInfo, stackCount)
    if X2Store:IsBlockItemSell(itemInfo.itemType) then
      itemName = X2Item:Name(itemInfo.itemType)
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, locale.store.blockItemSell(itemName))
      AddMessageToSysMsgWindow(locale.store.blockItemSell(itemName))
      return
    end
    if CanBuyMerchantGoodsLimitPurchase(itemInfo, stackCount) == false then
      return
    end
    local cartIndex = GetCartEmptySlotNumber()
    if cartIndex == "full" then
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, locale.store.cartNoSlot)
      AddMessageToSysMsgWindow(locale.store.cartNoSlot)
      return
    end
    if CheckDuplication(itemInfo) then
      return
    end
    if STORE_CURRENCY == CURRENCY_CONTRIBUTION_POINT then
      local reqExpedLevel = X2Item:GetExpeditionLevelRequirement(itemInfo.itemType) or 0
      if reqExpedLevel ~= 0 then
        local myExpedLevel = X2Faction:GetMyExpeditionLevel() or 1
        if reqExpedLevel > myExpedLevel then
          local error_msg = X2Locale:LocalizeUiText(ERROR_MSG, "NOT_ENOUGH_EXPEDITION_LEVEL")
          AddMessageToSysMsgWindow(error_msg)
          return
        end
      end
      if itemInfo.expedition_role ~= nil then
        local myRole = X2Faction:GetExpeditionMyRole()
        local requireRole = tonumber(itemInfo.expedition_role)
        local canManageContribution = X2Faction:CanManageContribution()
        if myRole < requireRole and not canManageContribution then
          local error_msg = X2Locale:LocalizeUiText(ERROR_MSG, "UNABLE_PURCHASE_IN_CONTRIBUTION_POINT_STORE_BY_LOW_ROLE")
          AddMessageToSysMsgWindow(error_msg)
          return
        end
      end
    end
    local item = cartList[cartIndex]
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
  function window:ClearItem(index)
    local itemWindow = buyList[index]
    itemWindow:Init()
  end
  function window:Init(show)
    local maxItem = STORE_MAX_DEFAULT_ITEM_COLUMN * STORE_MAX_BUY_ROW
    for i = 1, maxItem do
      local item = buyList[i]
      item:Init()
      item:Show(show)
    end
    itemList = nil
    X2Store:MakeItemSearchList()
  end
  function window:AppendItem(index, itemInfo, itemIndex)
    local item = buyList[index]
    item:Show(true)
    item:Update(itemInfo)
    item:SetTooltip(itemInfo)
    local button, icon = item:GetButton()
    function button:OnClick(arg)
      if icon.info == nil then
        return
      end
      if itemInfo.soldout == true then
        return
      end
      if itemInfo ~= nil and itemInfo.isStackable then
        if arg == "LeftButton" and X2Input:IsShiftKeyDown() then
          if UseSpinner(itemInfo, itemInfo.maxStack) == false then
            cartList:AppendItem(itemInfo, 1)
          end
        else
          cartList:AppendStackItem(itemInfo, 1)
        end
      else
        cartList:AppendItem(itemInfo, 1)
      end
    end
    button:SetHandler("OnClick", button.OnClick)
    function icon:OnClickProc(arg)
      button:OnClick(arg)
    end
  end
  function window:Update(pageIndex, requestList)
    if itemList == nil or requestList == true then
      local keyward = searchFrame.editbox.selector:GetText()
      local isMatchWorld = searchFrame.matchWordCheckBox:GetChecked()
      itemList = X2Store:GetStoreNpcItemList(false, isMatchWorld, keyward or "")
    end
    local maxItem = STORE_MAX_DEFAULT_ITEM_COLUMN * STORE_MAX_BUY_ROW
    if itemList == nil then
      for i = 1, maxItem do
        self:ClearItem(i)
      end
      return
    end
    local curItemIndex = (pageIndex or 0) * maxItem
    local itemIndex = 1 + curItemIndex
    for i = 1, maxItem do
      local item = itemList[itemIndex]
      self:ClearItem(i)
      self:AppendItem(i, item, itemIndex)
      itemIndex = itemIndex + 1
    end
  end
  function window:PageInit()
    local keyward = searchFrame.editbox.selector:GetText()
    local itemCount = X2Store:GetStoreNpcItemList(true, false, keyward)
    local maxItem = STORE_MAX_DEFAULT_ITEM_COLUMN * STORE_MAX_BUY_ROW
    pageControl:SetCurrentPage(1, false)
    if itemCount == 0 then
      itemCount = 1
    end
    pageControl:SetPageByItemCount(itemCount, maxItem)
    pageControl:Refresh()
    UpdateRefreshBtnTooltip()
  end
  function window:RefreshPage()
    if pageControl then
      self:Update(pageControl:GetCurrentPageIndex(), true)
      pageControl:Refresh()
      cartList:Init()
      cmdWindow:UpdateCostDetail()
      UpdateRefreshBtnTooltip()
    end
  end
  function pageControl:OnPageChanged(pageIndex, countPerPage)
    if pageIndex > self.maxPage then
      window:Init(true)
    end
    window:Update(pageIndex - 1, false)
  end
  function window:RefreshMerchantGoodLimitPurchase()
    if pageControl then
      self:Update(pageControl ~= nil and pageControl:GetCurrentPageIndex() - 1 or 0, true)
    end
  end
  function spinner:SplitProc(value)
    cartList:AppendStackItem(spinner.itemInfo, value)
  end
  local function OnUpdate()
    if X2Store:CanRandomShopStoreRefresh() then
      local info = X2Store:GetRandomShopStoreRefreshCount()
      if info ~= nil and (info.freeCnt < info.freeMax or info.chargeCnt < info.chargeMax) then
        window.refreshButton:Enable(true)
      end
      window:ReleaseHandler("OnUpdate")
    end
  end
  local function OnRefresh()
    if window.refreshButton:IsEnabled() ~= true then
      return
    end
    local refreshInfo = X2Store:GetRandomShopStoreRefreshInfo()
    if refreshInfo == nil then
      AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "RANDOM_SHOP_INFO_TYPE_INVALID"))
      return
    end
    if refreshInfo.refreshCnt >= refreshInfo.refreshMax then
      AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "RANDOM_SHOP_INFO_REFRESH_COUNT_LACK"))
      return
    end
    local function DialogHandler(dialog)
      local strKey = "random_shop_refresh_popup_charge_notice"
      if refreshInfo.isFree then
        strKey = "random_shop_refresh_popup_free_notice"
      end
      dialog:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "random_shop_refresh_popup_title"))
      dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, strKey)
      }))
      if refreshInfo.isFree == false and refreshInfo.currency == CURRENCY_ITEM_POINT and refreshInfo.itemInfo ~= nil then
        local data = {
          itemInfo = refreshInfo.itemInfo,
          stack = {
            refreshInfo.hasInven,
            refreshInfo.needCost
          }
        }
        dialog:RegisterStack(W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, data))
      end
      local refreshType = W_MODULE:Create("refreshType", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
        [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
      })
      dialog:RegisterStack(refreshType)
      strKey = "random_shop_refresh_charge_count"
      if refreshInfo.isFree then
        strKey = "random_shop_refresh_free_count"
      end
      refreshType:AddRow("refresh_count", {
        title = {
          string = X2Locale:LocalizeUiText(COMMON_TEXT, strKey)
        },
        value = {
          string = F_TEXT.SetSlashFormat(refreshInfo.refreshCnt, refreshInfo.refreshMax)
        }
      })
      if refreshInfo.isFree == false then
        if refreshInfo.currency ~= CURRENCY_ITEM_POINT then
          dialog:RegisterStack(W_MODULE:Create("costBox", dialog, W_MODULE.TYPES.VALUE_BOX, {
            [W_MODULE.ATTRIBUTE.TYPE] = "cost",
            [W_MODULE.ATTRIBUTE.CURRENCY] = refreshInfo.currency,
            [W_MODULE.ATTRIBUTE.VALUE] = tostring(refreshInfo.needCost)
          }, {
            [W_MODULE.ATTRIBUTE.USE_ENOUGH] = true,
            [W_MODULE.ATTRIBUTE.ENOUGH_FUNC] = function(dataType, currency, convertedValue)
              return X2Util:HasEnoughCurrency(currency, tostring(convertedValue))
            end
          }))
        end
        dialog:RegisterStack(W_MODULE:Create("textBox", dialog, W_MODULE.TYPES.TEXTBOX, {
          type = "warning",
          [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "random_shop_refresh_popup_warning")
        }))
      end
      function dialog:OkProc()
        if X2Store:RandomShopStoreRefresh() then
          window.refreshButton:Enable(false)
          window:SetHandler("OnUpdate", OnUpdate)
        end
      end
      local events = {
        TARGET_CHANGED = function()
          dialog:OnClose()
        end,
        INTERACTION_END = function()
          dialog:OnClose()
        end,
        UI_RELOADED = function()
          dialog:OnClose()
        end
      }
      dialog:SetHandler("OnEvent", function(this, event, ...)
        events[event](...)
      end)
      RegistUIEvent(dialog, events)
    end
    X2DialogManager:RequestDialog(DialogHandler, window:GetId())
  end
  window.refreshButton:SetHandler("OnClick", OnRefresh)
  local function OnEnter(self)
    SetTooltip(window.refreshButton.tooltip, self)
  end
  window.refreshButton:SetHandler("OnEnter", OnEnter)
end
