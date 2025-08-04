STORE_MODE = {
  BUY = 1,
  SELL = 2,
  REBUY = 3
}
local maxStoreItemCount = X2Store:GetSellItemsMaxCount()
STORE_MAX_DEFAULT_ITEM_COLUMN = 2
STORE_MAX_BUY_ROW = 5
STORE_MAX_SELL_ROW = maxStoreItemCount / STORE_MAX_DEFAULT_ITEM_COLUMN
STORE_MAX_BACK_ROW = 7
STORE_MAX_CART_ROW = 1
STORE_MAX_CART_COL = 10
STORE_CURRENCY = CURRENCY_GOLD
STORE_COIN_ITEM = 0
STORE_COIN_ICON = ""
STORE_COIN_ICON_KEY = ""
function GetCartFullSlotCount(slots)
  local count = 0
  for i = 1, #slots do
    local bag = slots[i]
    if bag[1] ~= nil then
      count = count + 1
    end
  end
  return count
end
function GetCartEmptySlotCount(slots)
  local count = 0
  for i = 1, #slots do
    local bag = slots[i]
    if bag[1] == nil then
      count = count + 1
    end
  end
  return count
end
function GetSellEmptySlotNumber(slots)
  for i = 1, #slots do
    local slotNumber = slots[i].slotNumber
    if slotNumber == nil then
      return i
    end
  end
  return "full"
end
local SetViewOfStoreItemWindow = function(id, parent)
  local window = CreateEmptyButton(id, parent)
  window:SetExtent(279, 80)
  local bg = CreateContentBackground(window, "TYPE2", "brown")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  local sideInset = 15
  local itemIconButton = CreateIconButton("button", window)
  itemIconButton:AddAnchor("TOPLEFT", window, sideInset, 11)
  itemIconButton:RegisterForClicks("RightButton")
  itemIconButton:UseExpeditionLevel()
  window.itemIconButton = itemIconButton
  local badge = W_ICON.CreateTextBadge("badge", window, {
    info = {
      daliy = {
        text = GetUIText(COMMON_TEXT, "store_purchase_daliy"),
        colorKey = "green"
      },
      weekly = {
        text = GetUIText(COMMON_TEXT, "store_purchase_weekly"),
        colorKey = "orange"
      },
      monthly = {
        text = GetUIText(COMMON_TEXT, "store_purchase_monthly"),
        colorKey = "blue"
      }
    },
    fontSize = FONT_SIZE.SMALL,
    minWidth = 43,
    align = ALIGN_LEFT
  })
  badge:AddAnchor("TOPLEFT", itemIconButton, "BOTTOMLEFT", 0, 2)
  window.badge = badge
  local width = window:GetWidth() - itemIconButton:GetWidth() - 10 - sideInset * 2
  local itemName = window:CreateChildWidget("label", "itemName", 0, true)
  itemName:SetExtent(width, FONT_SIZE.MIDDLE)
  itemName.style:SetAlign(ALIGN_LEFT)
  itemName.style:SetColorByKey("middle_title")
  itemName.style:SetEllipsis(true)
  itemName:AddAnchor("TOPLEFT", itemIconButton, "TOPRIGHT", 10, 0)
  local purchaseLimitText = window:CreateChildWidget("label", "purchaseLimitText", 0, true)
  purchaseLimitText:SetExtent(width, FONT_SIZE.MIDDLE)
  purchaseLimitText.style:SetAlign(ALIGN_LEFT)
  purchaseLimitText.style:SetColorByKey("blue")
  purchaseLimitText.style:SetEllipsis(true)
  purchaseLimitText:AddAnchor("TOPLEFT", itemName, "BOTTOMLEFT", 0, 8)
  F_TEXT.ApplyAutoEllipsisTooltipText(purchaseLimitText)
  local moneyWindow = W_MODULE:Create("moneyWindow", window, W_MODULE.TYPES.VALUE_BOX, nil, {
    [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false,
    [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
    [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false,
    [W_MODULE.ATTRIBUTE.USE_ITEM_POINT] = true
  })
  moneyWindow:SetWidth(width)
  moneyWindow:AddAnchor("TOPRIGHT", purchaseLimitText, "BOTTOMRIGHT", 0, 5)
  local alertReason = F_TEXTURE.CreateAlertReasonSection("alertReason", window, window)
  window.alertReason = alertReason
  return window
end
local function CreateStoreItemWindow(id, parent, itemInfo)
  local info = {}
  info.name = ""
  info.money = 0
  info.path = nil
  if itemInfo ~= nil then
    info = itemInfo
  end
  local window = SetViewOfStoreItemWindow(id, parent)
  function window:GetButton()
    return self, self.itemIconButton
  end
  function window.itemIconButton:Update(info)
    window:Update(info)
  end
  function window:SetTooltip(setTooltip)
    self.itemIconButton:SetTooltip(setTooltip)
  end
  function window:Init()
    self.itemName:SetText("")
    self.moneyWindow:Show(false)
    self.itemIconButton:Init()
    self.alertReason:SetReason(false)
    self.purchaseLimitText:SetText("")
    self.badge:Show(false)
  end
  function window:Update(itemInfo)
    if itemInfo ~= nil then
      self.itemName:SetText(itemInfo.name or "")
      local cost = itemInfo.cost
      local currency = itemInfo.currency
      local money = itemInfo.money
      if currency == CURRENCY_ITEM_POINT then
        if cost == nil or cost == 0 then
          self:Init()
          return
        else
          self.moneyWindow:SetData({
            [W_MODULE.ATTRIBUTE.TYPE] = "item_point",
            [W_MODULE.ATTRIBUTE.ITEM_POINT_INFO] = {
              [W_MODULE.ATTRIBUTE.ITEM_POINT_PATH] = STORE_COIN_ICON,
              [W_MODULE.ATTRIBUTE.ITEM_POINT_KEY] = STORE_COIN_ICON_KEY
            },
            [W_MODULE.ATTRIBUTE.VALUE] = cost
          })
        end
      elseif currency == CURRENCY_HONOR_POINT or currency == CURRENCY_LIVING_POINT or currency == CURRENCY_CONTRIBUTION_POINT then
        local value = itemInfo.cost
        if currency == CURRENCY_HONOR_POINT and itemInfo.honorPrice ~= nil then
          value = itemInfo.honorPrice
        elseif currency == CURRENCY_LIVING_POINT and itemInfo.livingPointPrice ~= nil then
          value = itemInfo.livingPointPrice
        elseif currency == CURRENCY_CONTRIBUTION_POINT and itemInfo.contributionPointPrice ~= nil then
          value = itemInfo.contributionPointPrice
        end
        self.moneyWindow:SetData({
          [W_MODULE.ATTRIBUTE.TYPE] = "cost",
          [W_MODULE.ATTRIBUTE.CURRENCY] = currency,
          [W_MODULE.ATTRIBUTE.VALUE] = value
        })
      else
        self.moneyWindow:SetData({
          [W_MODULE.ATTRIBUTE.TYPE] = "cost",
          [W_MODULE.ATTRIBUTE.CURRENCY] = currency,
          [W_MODULE.ATTRIBUTE.VALUE] = (itemInfo.money or itemInfo.cost) * (itemInfo.stack or 1)
        })
      end
      self.moneyWindow:Show(true)
      self.itemIconButton:SetStack(itemInfo.stack or 0)
      self.itemIconButton:SetInfo(itemInfo)
      if itemInfo.cost == -1 then
        self.itemIconButton:Enable(false)
      else
        self.itemIconButton:Enable(true)
      end
      local randomShopSoldOut = itemInfo.soldout
      local purchaseItemSoldOut = false
      if itemInfo.purchaseType ~= nil and itemInfo.purchaseType ~= MPT_ALLWAYS then
        local limitBadgeKey
        if itemInfo.purchaseType == MPT_DALIY then
          limitBadgeKey = "daliy"
        elseif itemInfo.purchaseType == MPT_WEEKLY then
          limitBadgeKey = "weekly"
        else
          limitBadgeKey = "monthly"
        end
        self.badge:Show(true)
        self.badge:Set(limitBadgeKey)
        local remainBuyCount = itemInfo.purchaseLimit - itemInfo.purchaseBuyCount
        self.purchaseLimitText:SetText(locale.store.reaminBuyCount(itemInfo.purchaseBuyCount, itemInfo.purchaseLimit))
        if remainBuyCount == 0 then
          purchaseItemSoldOut = true
        end
      end
      if randomShopSoldOut == true or purchaseItemSoldOut == true then
        self.alertReason:SetReason(true, X2Locale:LocalizeUiText(COMMON_TEXT, "random_shop_sold_out"))
        self.itemIconButton:Enable(false)
      else
        self.alertReason:SetReason(false)
        self.itemIconButton:Enable(true)
      end
    else
      self:Init()
    end
  end
  return window
end
function SetViewOfStoreItemSetSlot(parent, x, y)
  local item = {}
  local width = 279
  local height = 80
  for i = 1, x * y do
    item[i] = CreateStoreItemWindow(string.format("item[%d]", i), parent)
    item[i]:Show(true)
    item[i]:SetSounds("default_r")
    item[i].itemIconButton:SetSounds("default_r")
  end
  local row = 0
  local col = 0
  for k = 1, x do
    for j = 1, y do
      local index = y * k - y + j
      item[index]:AddAnchor("TOPLEFT", parent, "TOPLEFT", row * width, col * height + 10)
      row = row + 1
      if row > 1 then
        row = 0
        col = col + 1
      end
    end
  end
  return item
end
function SetViewOfStoreItemSlot(parent, x, y, locX, locY, slotInset)
  local item = {}
  for i = 1, x * y do
    item[i] = CreateIconButton(string.format("item[%d]", i), parent)
    item[i]:Show(true)
    item[i]:SetSounds("default_r")
    item[i]:RegisterForClicks("RightButton")
    item[i]:EnableDrag(true)
  end
  local row = 0
  local col = 0
  for k = 1, x do
    for j = 1, y do
      local index = y * k - y + j
      if slotInset == nil then
        slotInset = 50
      end
      item[index]:AddAnchor("TOPLEFT", parent, "TOPLEFT", (k - 1) * slotInset + locX, (j - 1) * 50 + locY)
      row = row + 1
      if row > 1 then
        row = 0
        col = col + 1
      end
    end
  end
  return item
end
function SetViewOfStoreCommonFrame(window, useSpinner)
  local cartWindow = window:CreateChildWidget("emptywidget", "cartWindow", 0, true)
  cartWindow:Show(true)
  cartWindow:SetHeight(45)
  cartWindow:AddAnchor("BOTTOMLEFT", window, 0, -5)
  cartWindow:AddAnchor("BOTTOMRIGHT", window, 0, -5)
  window.cartWindow = cartWindow
  local pageControl = W_CTRL.CreatePageControl("pageControl", window)
  pageControl:Show(true)
  pageControl:AddAnchor("BOTTOM", cartWindow, "TOP", 0, -10)
  window.pageControl = pageControl
  local refreshButton = window:CreateChildWidget("button", "refreshButton", 0, true)
  refreshButton:Show(true)
  refreshButton:AddAnchor("BOTTOMRIGHT", cartWindow, "TOPRIGHT", 0, -18)
  ApplyButtonSkin(refreshButton, BUTTON_BASIC.RESET)
  window.refreshButton = refreshButton
  window.refreshButton.tooltip = nil
  local buyList = SetViewOfStoreItemSetSlot(window, STORE_MAX_DEFAULT_ITEM_COLUMN, STORE_MAX_BUY_ROW)
  window.buyList = buyList
  local cartList = SetViewOfStoreItemSlot(cartWindow, STORE_MAX_CART_COL, STORE_MAX_CART_ROW, 24, 0, 47)
  window.cartList = cartList
  local cartListCount = cartWindow:CreateChildWidget("label", "cartListCount", 0, true)
  cartListCount:SetAutoResize(true)
  cartListCount:SetHeight(FONT_SIZE.MIDDLE)
  cartListCount.style:SetAlign(ALIGN_LEFT)
  cartListCount.style:SetColorByKey("middle_title")
  cartListCount:AddAnchor("BOTTOMLEFT", cartList[1], "TOPLEFT", 0, -5)
  cartListCount:SetText(locale.store.cartList(0, STORE_MAX_CART_COL))
  window.cartListCount = cartListCount
  local drainButton = window:CreateChildWidget("button", "drainButton", 0, true)
  drainButton:Show(true)
  drainButton:AddAnchor("LEFT", cartList[10], "RIGHT", 8, 0)
  ApplyButtonSkin(drainButton, BUTTON_BASIC.REMOVE)
  drainButton:SetSounds("store_drain")
  if useSpinner == true then
    local spinner = CreateSplitItemWindow("buySpinner", window)
    spinner:Show(false)
    spinner:AddAnchor("CENTER", window, 0, 0)
    window.spinner = spinner
  end
end
