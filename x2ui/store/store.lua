storeFrame = nil
function ToggleStore(show, data)
  if show == nil then
    show = not storeFrame:IsVisible()
  end
  local openType = SHOP_OPEN_NORMAL
  local direct = false
  if data ~= nil then
    if data.openType ~= nil then
      openType = data.openType
    end
    if data.direct ~= nil then
      direct = data.direct
    end
  end
  if show and not UIParent:GetPermission(UIC_REQUEST_BATTLEFIELD) and openType == SHOP_OPEN_BATTLEFIELD then
    return
  end
  if show == true and direct ~= true then
    openType = X2Store:CheckRandomShopStoreOpen(openType)
    if openType == nil then
      return
    end
  end
  X2Store:SetStoreOpenType(openType)
  storeFrame:Show(show)
  storeFrame:Init()
  if show == true then
    storeFrame:Raise()
    newbag:Raise()
  end
  return true
end
ADDON:RegisterContentTriggerFunc(UIC_STORE, ToggleStore)
function DirectOpenStore(openType)
  ToggleStore(true, {openType = openType, direct = true})
end
function CreateStoreFrame(id, parent)
  local window = SetViewOfStoreFrame(id, parent)
  local buyFrame = window.tab.window[STORE_MODE.BUY]
  local sellFrame = window.tab.window[STORE_MODE.SELL]
  local rebuyFrame = window.tab.window[STORE_MODE.REBUY]
  local cartList = window.tab.window[STORE_MODE.BUY].cartList
  local rebuyCartList = window.tab.window[STORE_MODE.REBUY].cartList
  local cmdWindow = window.cmdWindow
  local spinner = window.tab.window[STORE_MODE.BUY].spinner
  local searchFrame = window.searchFrame
  local cartBag = {}
  function window:Init()
    STORE_CURRENCY, STORE_COIN_ITEM, STORE_COIN_ICON, STORE_COIN_ICON_KEY = X2Store:GetStoreCurrency()
    if STORE_CURRENCY == CURRENCY_GOLD or STORE_CURRENCY == CURRENCY_GOLD_WITH_AA_POINT then
      window.tab:SetActivateTabCount(3)
    else
      window.tab:SetActivateTabCount(1)
    end
    if X2Store:IsRandomShopStore() then
      window:SetTitle(X2Store:GetRandomShopStoreName() or "")
      window.tab:SetActivateTabCount(1)
      sellFrame:Show(false)
      buyFrame.refreshButton:Show(true)
      spinner:SetEnable(false)
    else
      window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "store"))
      sellFrame:Show(true)
      buyFrame.refreshButton:Show(false)
      rebuyFrame.refreshButton:Show(false)
      spinner:SetEnable(true)
    end
    cmdWindow:Init(STORE_MODE.BUY)
    cartList:Init()
    rebuyCartList:Init()
    searchFrame:Init()
    buyFrame:Init(true)
    buyFrame:PageInit()
    X2Store:SoldItemList()
    spinner:Show(false)
    sellFrame:Init(true)
    window.tab:SelectTab(STORE_MODE.BUY)
    rebuyFrame:Init(false)
    rebuyFrame:PageInit()
    if self:IsVisible() then
      ADDON:ShowContent(UIC_BAG, true)
    end
  end
  function window.tab:OnTabChangedProc(selected)
    local enable = false
    X2Store:ClearCursorOnStoreClose()
    if selected == STORE_MODE.BUY then
      X2Store:SoldItemList()
      enable = true
    elseif selected == STORE_MODE.SELL then
      ADDON:ShowContent(UIC_BAG, true)
    elseif selected == STORE_MODE.REBUY then
      rebuyFrame:Update()
    end
    searchFrame:EnableChagened(enable)
    cmdWindow:Init(selected)
  end
  local OnMouseDown = function(self, arg)
    if arg ~= "LeftButton" then
      return
    end
    X2Store:ClearCursorOnStoreClose()
    return true
  end
  window:SetHandler("OnMouseDown", OnMouseDown)
  function window:OnHide()
    InitLockToBagSlot()
  end
  window:SetHandler("OnHide", window.OnHide)
  function window:SetRandomShopInfo()
    window:SetTitle(X2Store:GetRandomShopStoreName() or "")
    searchFrame:Init()
    buyFrame:Init(true)
    buyFrame:PageInit()
    cartList:Init()
    cmdWindow:UpdateCostDetail()
  end
  function searchFrame.searchButton:OnClick()
    if window:IsVisible() then
      local keyward = searchFrame.editbox.selector:GetText()
      if string.gsub(keyward, "%s", "") == "" then
        AddMessageToSysMsgWindow(GetUIText(AUCTION_TEXT, "first_search_guide"))
        return
      end
      buyFrame:PageInit()
      buyFrame:Update(0, true)
      searchFrame.editbox:HideDropdown()
    end
  end
  searchFrame.searchButton:SetHandler("OnClick", searchFrame.searchButton.OnClick)
  searchFrame.editbox.selector:SetHandler("OnEnterPressed", searchFrame.searchButton.OnClick)
  function searchFrame.leaveSearchButton:OnClick()
    if window:IsVisible() then
      searchFrame.matchWordCheckBox:SetChecked(false, false)
      searchFrame.editbox.selector:SetText("")
      buyFrame:PageInit()
      buyFrame:Update(0, true)
      searchFrame.editbox:HideDropdown()
    end
  end
  searchFrame.leaveSearchButton:SetHandler("OnClick", searchFrame.leaveSearchButton.OnClick)
  return window
end
storeFrame = CreateStoreFrame("storeFrame", "UIParent")
storeFrame:Show(false)
local storeEvent = {
  TARGET_CHANGED = function()
    storeFrame:Show(false)
    X2Store:SetStoreOpenType(0)
  end,
  NPC_INTERACTION_END = function()
    storeFrame:Show(false)
    X2Store:SetStoreOpenType(0)
  end,
  STORE_ADD_SELL_ITEM = function(slotNumber)
    local sellFrame = storeFrame.tab.window[2]
    if sellFrame:HasItem(slotNumber) then
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, locale.store.registedItem)
      return
    end
    if sellFrame:IsSellable(slotNumber) then
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, locale.store.cantSell)
      AddMessageToSysMsgWindow(locale.store.cantSell)
      return
    end
    sellFrame:AppendItem(slotNumber)
  end,
  PLAYER_MONEY = function()
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  PLAYER_AA_POINT = function()
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  PLAYER_HONOR_POINT = function()
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  PLAYER_LIVING_POINT = function()
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  CHANGE_CONTRIBUTION_POINT_TO_STORE = function()
    if not storeFrame:IsVisible() then
      return
    end
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  ADDED_ITEM = function()
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  REMOVED_ITEM = function()
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  BAG_UPDATE = function(bagId, slotId)
    local sellFrame = storeFrame.tab.window[2]
    if bagId == -1 or slotId == -1 then
      return
    end
    for i = 1, #sellFrame.sellList do
      local item = sellFrame.sellList[i]
      if item.slotNumber == slotId then
        sellFrame:DeleteItem(i, item.slotNumber)
        return
      end
    end
  end,
  STORE_SOLD_LIST = function(soldItems)
    local rebuyFrame = storeFrame.tab.window[3]
    if soldItems ~= nil then
      rebuyFrame:PageInit(soldItems)
      rebuyFrame:Update(soldItems, 0)
    end
  end,
  STORE_BUY = function(itemLinkText, stackCount)
    if stackCount > 1 then
      local nameText = string.format("%s%sx|,%d;", locale.store.buymsg, itemLinkText, stackCount)
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, nameText)
    else
      local nameText = string.format("%s%s", locale.store.buymsg, itemLinkText)
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, nameText)
    end
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  STORE_SELL = function(itemLinkText, stackCount)
    if stackCount > 1 then
      local nameText = locale.store.sellmsg_stack(itemLinkText, stackCount)
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, nameText)
    else
      local nameText = string.format("%s%s", locale.store.sellmsg, itemLinkText)
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, nameText)
    end
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  STORE_FULL = function()
    X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, locale.store.noSlot)
  end,
  STORE_TRADE_FAILED = function()
    storeFrame.cmdWindow:UpdateCostDetail()
  end,
  RANDOM_SHOP_INFO = function(isHide, isdailyReset)
    if storeFrame:IsVisible() and X2Store:IsRandomShopStore() then
      if isHide == true then
        storeFrame:Show(false)
        X2Store:SetStoreOpenType(0)
      else
        storeFrame:SetRandomShopInfo()
      end
      if isdailyReset == true then
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(COMMON_TEXT, "random_shop_daily_reset"))
      end
    end
  end,
  RANDOM_SHOP_UPDATE = function()
    if storeFrame:IsVisible() then
      storeFrame.tab.window[1]:RefreshPage()
    end
  end,
  UI_RELOADED = function()
    if X2Store:IsRandomShopStore() and storeFrame:IsVisible() then
      storeFrame:Show(false)
      X2Store:SetStoreOpenType(0)
    end
  end,
  REFRESH_STORE_MERCHANT_GOOD_LIMIT_PURCHASE = function()
    if storeFrame:IsVisible() then
      storeFrame.tab.window[1]:RefreshMerchantGoodLimitPurchase()
    end
  end
}
storeFrame:SetHandler("OnEvent", function(this, event, ...)
  storeEvent[event](...)
end)
RegistUIEvent(storeFrame, storeEvent)
function AddSellItem(curBagSlotNumber)
  local sellFrame = storeFrame.tab.window[2]
  if storeFrame:IsVisible() then
    if STORE_CURRENCY ~= CURRENCY_GOLD and STORE_CURRENCY ~= CURRENCY_GOLD_WITH_AA_POINT then
      if STORE_CURRENCY == CURRENCY_HONOR_POINT then
        AddMessageToSysMsgWindow(locale.store.disableSell)
      elseif STORE_CURRENCY == CURRENCY_LIVING_POINT then
        AddMessageToSysMsgWindow(locale.store.disableSellInLivingStore)
      end
      return true
    end
    if not sellFrame:IsVisible() then
      storeFrame.tab:SelectTab(2)
      storeFrame.cmdWindow:Init(2)
    end
    X2Store:StoreAddSellItemToBagSlot(curBagSlotNumber)
    return true
  end
  return false
end
