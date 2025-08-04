TWOHAND_WEAPON_ANIMATION_NAME = "twohand_ba_combat_idle"
ONEHAND_WEAPON_ANIMATION_NAME = "onehand_ba_combat_idle"
RELAX_ANIMATION_NAME = "fist_ba_relaxed_rand_idle"
local INGAME_SHOP_FRAME_MAIN_MENU_TAB_WIDTH = 770
local INGAME_SHOP_FRAME_GOODS_LIST_WIDTH = 535
local INGAME_SHOP_FRAME_CART_INFO_HEIGHT = 65
CART_PREVIEW_COUNT = 10
local CreateModelView = function(window, titleMargin)
  local modelViewWidth = 370
  local modelViewHeight = 650
  local modelView = CreateModelview("modelView", window)
  modelView:SetExtent(modelViewWidth, modelViewHeight)
  local textureSize = 512
  local viewWidth = modelView:GetWidth() * textureSize / modelView:GetHeight()
  modelView:SetModelViewCoords((textureSize - viewWidth) / 2 + 1, 0, viewWidth - 1, textureSize)
  modelView:SetModelViewExtent(viewWidth, textureSize)
  modelView:SetModelViewBackground(TEXTURE_PATH.INGAME_SHOP, "character_bg")
  modelView:SetDisableColorGrading(true)
  modelView.rotateRight:AddAnchor("LEFT", modelView, 10, 0)
  modelView.rotateLeft:AddAnchor("RIGHT", modelView, -10, 0)
  local beautyshop = modelView:CreateChildWidget("button", "beautyshop", 0, true)
  beautyshop:SetStyle("ingameshop_beautyshop")
  local genderTransfer = modelView:CreateChildWidget("button", "genderTransfer", 0, true)
  genderTransfer:SetStyle("ingameshop_gender_transfer")
  local insetX = 5
  modelView:AddAnchor("BOTTOMRIGHT", window, -20, -20)
  genderTransfer:AddAnchor("TOPRIGHT", modelView, -insetX, 5)
  beautyshop:AddAnchor("RIGHT", genderTransfer, "LEFT", -insetX, 0)
  local reset = window:CreateChildWidget("button", "reset", 0, true)
  reset:AddAnchor("BOTTOMRIGHT", modelView, 0, 0)
  ApplyButtonSkin(reset, BUTTON_BASIC.RESET)
  local modelViewNotice = window:CreateChildWidget("textbox", "modelViewNotice", 0, true)
  modelViewNotice:AddAnchor("CENTER", window.modelView, 0, 0)
  modelViewNotice:SetWidth(200)
  modelViewNotice:SetAutoResize(true)
  modelViewNotice.style:SetColorByKey("default")
  modelViewNotice:SetText(GetCommonText("modelViewNotice"))
  modelViewNotice:Show(false)
end
local CreateCommercialMailboxToggleButton = function(window)
  local mailBtn = window:CreateChildWidget("button", "mailBtn", 0, true)
  mailBtn:AddAnchor("RIGHT", window.titleBar.closeButton, "LEFT", 5, 12)
  ApplyButtonSkin(mailBtn, BUTTON_CONTENTS.INGAMESHOP_COMMERCIAL_MAIL_OLD)
  local unreadMailCounter = mailBtn:CreateChildWidget("label", "unreadMailCounter", 0, true)
  unreadMailCounter:AddAnchor("TOPLEFT", mailBtn, "TOPLEFT", -4, 1)
  unreadMailCounter:SetExtent(FONT_SIZE.SMALL * 2, FONT_SIZE.SMALL)
  unreadMailCounter.style:SetFontSize(FONT_SIZE.SMALL)
  unreadMailCounter.style:SetShadow(true)
  unreadMailCounter:SetText("0")
  local counterBg = unreadMailCounter:CreateDrawable(TEXTURE_PATH.HUD, "map_icon_state01", "background")
  counterBg:SetExtent(22, 22)
  counterBg:AddAnchor("CENTER", unreadMailCounter, "CENTER", 0, 0)
  function mailBtn:OnEnter()
    SetTargetAnchorTooltip(GetUIText(KEY_BINDING_TEXT, "builtin_toggle_commercial_mail"), "TOP", self, "BOTTOM")
  end
  mailBtn:SetHandler("OnEnter", mailBtn.OnEnter)
  function mailBtn:OnClick()
    X2InGameShop:ToggleCommercialMailBox()
  end
  mailBtn:SetHandler("OnClick", mailBtn.OnClick)
  local mailCount = 0
  function OnMailInboxUpdated()
    local count = X2GoodsMail:GetCountUnreadMail()
    if count > mailCount then
      F_SOUND.PlayUISound("event_commercial_mail_alarm")
    end
    mailCount = count
    if count == 0 then
      count = ""
      counterBg:Show(false)
    else
      count = tostring(count)
      counterBg:Show(true)
    end
    unreadMailCounter:SetText(tostring(count))
  end
  unreadMailCounter:SetHandler("OnEvent", function(this, event, ...)
    OnMailInboxUpdated()
  end)
  unreadMailCounter:RegisterEvent("GOODS_MAIL_INBOX_UPDATE")
  OnMailInboxUpdated()
end
local function CreateSearchFrame(window)
  local frame = window:CreateChildWidget("emptywidget", "searchFrame", 0, true)
  frame:AddAnchor("TOPLEFT", window, MARGIN.WINDOW_SIDE, MARGIN.WINDOW_TITLE)
  local leaveSearchButton = frame:CreateChildWidget("button", "leaveSearchButton", 0, true)
  ApplyButtonSkin(leaveSearchButton, BUTTON_STYLE.RESET_BIG)
  leaveSearchButton:AddAnchor("RIGHT", frame, 0, 0)
  frame:SetExtent(INGAME_SHOP_FRAME_MAIN_MENU_TAB_WIDTH, leaveSearchButton:GetHeight())
  local searchButton = frame:CreateChildWidget("button", "searchButton", 0, true)
  searchButton:SetText(GetUIText(COMMON_TEXT, "search"))
  searchButton:SetStyle("text_default")
  searchButton:AddAnchor("RIGHT", leaveSearchButton, "LEFT", -2, 0)
  local editbox = W_CTRL.CreateAutocomplete("editbox", frame)
  editbox:SetAutocomplete("ingameShopGoods", "ingameShopGoods")
  editbox:SetWidth(410)
  editbox:AddAnchor("RIGHT", searchButton, "LEFT", -5, 0)
  editbox:CreateGuideText(locale.auction.guideText, ALIGN_LEFT, EDITBOX_GUIDE_INSET)
  local matchWordCheckBox = CreateCheckButton("matchWordCheckBox", frame, {
    textData = {
      text = locale.auction.matchWord
    }
  })
  matchWordCheckBox:AddAnchor("RIGHT", editbox, "LEFT", -(matchWordCheckBox.textButton:GetWidth() + 15), 0)
  frame.matchWordCheckBox = matchWordCheckBox
end
local CreateSubMenuFrame = function(parent)
  local frame = parent:CreateChildWidget("emptywidget", "subTabFrame", 0, true)
  local list = W_CTRL.CreateList("list", frame)
  list:SetHeight(21)
  list.itemStyle:SetFontSize(FONT_SIZE.LARGE)
  list:SetListItemStateTexture(TEXTURE_PATH.DEFAULT)
  list:SetListItemStateTextureInset(-10, -3, -10, -3)
  list:SetItemDefaultTextureInfo("sub_tab_df", "default")
  list:SetItemOveredTextureInfo("sub_tab_ov", "default")
  list:SetItemSelectedTextureInfo("sub_tab_se", "default")
  list:AddAnchor("TOPLEFT", frame, 0, 0)
  list:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  return frame
end
local function CreateGoodsList(parent)
  local levelLimit = X2Player:GetFeatureSet().levelLimit
  local SetHandlers = function(subItem)
    function subItem:OnScale()
      self.eventTypeIcon:SetExtent(GetEventTypeIconExtent(self.eventTypeIcon:GetExtent()))
    end
    subItem:SetHandler("OnScale", subItem.OnScale)
    function subItem.slot:OnClickProc(arg)
      if subItem.curPage == nil or subItem.curIndex == nil then
        return
      end
      local info = self.info
      if info.isPetOnly == true then
        return
      end
      inGameShopFrame:ShowItem(info.itemType, info.item_impl)
    end
    local function OnEnterBuyButton(self)
      local str = subItem.buyButton:IsEnabled() and GetUIText(COMMON_TEXT, "buy") or GetUIText(ERROR_MSG, "INGAME_SHOP_EXPIRED_SELL_BY_DATE")
      SetTooltip(str, self)
    end
    subItem.buyButton:SetHandler("OnEnter", OnEnterBuyButton)
    function subItem.buyButton:OnClick()
      if subItem.curPage == nil or subItem.curIndex == nil then
        return
      end
      X2InGameShop:SelectGoods(subItem.curPage, subItem.curIndex)
      inGameShopFrame:UpdateSelectedGoods(CONFIRM_TYPE_BUY)
    end
    subItem.buyButton:SetHandler("OnClick", subItem.buyButton.OnClick)
    local OnEnterPresentButton = function(self)
      SetTooltip(locale.common.present, self)
    end
    subItem.presentButton:SetHandler("OnEnter", OnEnterPresentButton)
    function subItem.presentButton:OnClick()
      if subItem.curPage == nil or subItem.curIndex == nil then
        return
      end
      if X2Player:IsAccountRestrictState() then
        return
      end
      X2InGameShop:SelectGoods(subItem.curPage, subItem.curIndex)
      inGameShopFrame:UpdateSelectedGoods(CONFIRM_TYPE_PRESENT)
    end
    subItem.presentButton:SetHandler("OnClick", subItem.presentButton.OnClick)
    local OnEnterPutToCartButton = function(self)
      SetTooltip(locale.inGameShop.cartButtonTooltip, self)
    end
    subItem.putToCartButton:SetHandler("OnEnter", OnEnterPutToCartButton)
    function subItem.putToCartButton:OnClick()
      if subItem.curPage == nil or subItem.curIndex == nil then
        return
      end
      X2InGameShop:SelectGoods(subItem.curPage, subItem.curIndex)
      inGameShopFrame:UpdateSelectedGoods(CONFIRM_TYPE_GO_CART)
    end
    subItem.putToCartButton:SetHandler("OnClick", subItem.putToCartButton.OnClick)
  end
  local function CreateGoodsView(subItem, row, listCtrl)
    subItem.normalBg = MakeGroupBackgroundDrawable(subItem)
    local specialBg = subItem:CreateDrawable(TEXTURE_PATH.INGAME_SHOP, "special_slot", "background")
    specialBg:AddAnchor("TOPLEFT", subItem, 0, 0)
    specialBg:AddAnchor("BOTTOMRIGHT", subItem, 0, 0)
    subItem.specialBg = specialBg
    CreateIngameShopGoodInfo(subItem)
    local insetY = 4
    local buyButton = subItem:CreateChildWidget("button", "buyButton", 0, true)
    buyButton:SetStyle("ingameshop_buy")
    buyButton:AddAnchor("TOPRIGHT", subItem, -15, 8)
    local putToCartButton = subItem:CreateChildWidget("button", "putToCartButton", 0, true)
    putToCartButton:SetStyle("ingameshop_cart")
    putToCartButton:AddAnchor("TOP", buyButton, "BOTTOM", 0, 1)
    local presentButton = subItem:CreateChildWidget("button", "presentButton", 0, true)
    presentButton:SetStyle("ingameshop_present")
    presentButton:AddAnchor("TOP", putToCartButton, "BOTTOM", 0, 1)
    local alertReason = F_TEXTURE.CreateAlertReasonSection("alertReason", subItem, row)
    subItem.alertReason = alertReason
    SetHandlers(subItem)
  end
  local UpdateButtons = function(subItem, cmdUi)
    local buyBtn = false
    local presentBtn = false
    local putToCartBtn = false
    if cmdUi == CU_ALL then
      buyBtn = true
      presentBtn = true
      putToCartBtn = true
    elseif cmdUi == CU_BUY_PRESENT then
      buyBtn = true
      presentBtn = true
    elseif cmdUi == CU_BUY_CART then
      buyBtn = true
      putToCartBtn = true
    elseif cmdUi == CU_BUY then
      buyBtn = true
    end
    subItem.buyButton:Enable(buyBtn)
    subItem.presentButton:Enable(presentBtn)
    subItem.putToCartButton:Enable(putToCartBtn)
  end
  local function SetGoodsInfo(subItem, data)
    if data == nil then
      subItem:Show(false)
      return
    end
    subItem:Show(true)
    local isInLimitTab = false
    local stopSaleReason = STOP_SALE_NONE
    local stopSaleText = ""
    isInLimitTab = data.isLimitTabGoods
    limitedData = data.limited
    if limitedData ~= nil then
      stopSaleReason = limitedData.stopSaleReason
    end
    if data.isBuyable == false then
      local buyType = data.buyType
      local buyValue = data[buyType]
      if buyType == "level" then
        local reqLevel = buyValue
        local key = "getRequiredLevel"
        if buyValue > levelLimit then
          reqLevel = buyValue - levelLimit
          key = "getRequiredHeirLevel"
        end
        stopSaleText = X2Locale:LocalizeUiText(INGAMESHOP_TEXT, key, tostring(reqLevel))
      end
    elseif stopSaleReason == STOP_SALE_BY_COUNT then
      stopSaleText = locale.inGameShop.soldOutError
    elseif stopSaleReason == STOP_SALE_BY_LIMIT_OVER then
      stopSaleText = locale.inGameShop.countPerAccoutError
    end
    subItem.normalBg:SetVisible(not isInLimitTab)
    subItem.specialBg:SetVisible(isInLimitTab)
    subItem:SetGoodsInfo(X2Item:GetItemInfoByType(data.itemType), data.name, data.count, true)
    subItem:SetPriceInfo(data.price, data.priceType, data.payItemType, data.disPrice)
    subItem:SetSaleInfo(limitedData)
    subItem:SetBuyCounfInfo(data.limitType, data.remainBuyCount, data.buyCount)
    local drawableInfo = GetIngameshopEventTypeKey(data.eventType)
    if drawableInfo == nil then
      subItem.eventTypeIcon:SetVisible(false)
    else
      subItem.eventTypeIcon:SetTexture(drawableInfo.path)
      subItem.eventTypeIcon:SetTextureInfo(drawableInfo.key)
      subItem:OnScale()
      subItem.eventTypeIcon:SetVisible(true)
    end
    subItem.curPage = data.curPage
    subItem.curIndex = data.curIndex
    UpdateButtons(subItem, data.cmdUi)
    subItem.alertReason:SetReason(stopSaleText ~= "", stopSaleText)
  end
  local goodsList = W_MODULE:Create("goodsList", parent, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = X2InGameShop:GetGoodsPerPage(),
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 90,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_4",
    [W_MODULE.ATTRIBUTE.PAGE_CHANGED_PROC] = function(pageIndex, countPerPage)
      X2InGameShop:SelectPage(pageIndex)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = INGAME_SHOP_FRAME_GOODS_LIST_WIDTH,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = CreateGoodsView,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = SetGoodsInfo
      }
    }
  })
  function goodsList:Update(curPage, totalCount)
    local data = {}
    if totalCount ~= 0 then
      local countPerPage = X2InGameShop:GetGoodsPerPage()
      for i = 1, countPerPage do
        data[i] = X2InGameShop:GetGoods(curPage, i)
        if data[i] ~= nil then
          data[i].curPage = curPage
          data[i].curIndex = i
        end
      end
    end
    self:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = data,
      [W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] = totalCount,
      [W_MODULE.ATTRIBUTE.CURRENT_PAGE] = curPage
    })
  end
  return goodsList
end
local function CreateCartInfoSection(window, mainMenuTab)
  local cartInfoSection = window:CreateChildWidget("emptywidget", "cartInfoSection", 0, true)
  cartInfoSection:SetWidth(INGAME_SHOP_FRAME_GOODS_LIST_WIDTH)
  cartInfoSection:SetHeight(INGAME_SHOP_FRAME_CART_INFO_HEIGHT)
  local insetX = 8
  local title = cartInfoSection:CreateChildWidget("textbox", "title", 0, true)
  title:AddAnchor("TOPLEFT", cartInfoSection, insetX, 0)
  title:SetExtent(cartInfoSection:GetWidth() - insetX, FONT_SIZE.LARGE)
  title.style:SetFontSize(FONT_SIZE.LARGE)
  title.style:SetColorByKey("middle_title")
  title.style:SetAlign(ALIGN_LEFT)
  local data = {
    maxIconCount = CART_PREVIEW_COUNT,
    newLineCount = CART_PREVIEW_COUNT,
    iconType = "constant",
    [W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] = function(arg, index, info)
      if info == nil then
        return
      end
      if arg == "RightButton" then
        X2InGameShop:DeleteGoodsInCart(info.cartIndex)
      end
    end
  }
  local cartGoods = W_MODULE:Create("cartGoods", cartInfoSection, W_MODULE.TYPES.ICON_GROUP, data)
  cartGoods:SetWidth(cartInfoSection:GetWidth() - 55)
  cartGoods:AddAnchor("BOTTOMLEFT", cartInfoSection, 0, 0)
  cartGoods:RegisterForClick("RightButton")
  cartGoods:RegisterForClick("LeftButton", false)
  cartInfoSection.cartGoods = cartGoods
  local presentCart = cartInfoSection:CreateChildWidget("button", "presentCart", 0, true)
  presentCart:AddAnchor("BOTTOMRIGHT", cartInfoSection, "BOTTOMRIGHT", -insetX, 0)
  presentCart:SetStyle("ingameshop_present")
  local buyCart = cartInfoSection:CreateChildWidget("button", "buyCart", 0, true)
  buyCart:AddAnchor("BOTTOMRIGHT", presentCart, "TOPRIGHT", 0, -1)
  buyCart:SetStyle("ingameshop_buy")
end
local CreateMoneyViewSection = function(parent)
  local moneyView = parent:CreateChildWidget("emptywidget", "moneyView", 0, true)
  local modules = {}
  local offset = 0
  local secondPriceType, priceTypes = GetIngameShopPriceTypes()
  for i, v in ipairs(priceTypes) do
    local module = W_MODULE:CreateFundInHand(string.format("valueBox[%d]", i), moneyView, {
      [W_MODULE.ATTRIBUTE.PRICE_INFO] = {
        [W_MODULE.ATTRIBUTE.PRICE_TYPE] = v
      }
    })
    module:AddAnchor("TOPLEFT", moneyView, 0, offset)
    offset = offset + module:GetHeight() + 5
    table.insert(modules, module)
  end
  local _, height = F_LAYOUT.GetExtentWidgets(modules[1], modules[#modules])
  moneyView:SetExtent(modules[1]:GetWidth(), height)
  function moneyView:Update()
    for i, v in ipairs(modules) do
      v:Update()
    end
  end
  return moneyView
end
function SetViewOfInGameShopFrame(id, parent)
  local window = CreateWindow(id, parent, "ingameshop")
  window:SetCloseOnEscape(true, true)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_1200), 720)
  window:SetSounds("store")
  window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "ingameshop"))
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  CreateCommercialMailboxToggleButton(window)
  CreateSearchFrame(window)
  local mainMenuTab = W_TAB.CreateTab("mainMenuTab", window)
  local tabWindowMargin = 15
  mainMenuTab:RemoveAllAnchors()
  mainMenuTab:AddAnchor("TOPLEFT", window.searchFrame, "BOTTOMLEFT", 0, 2)
  mainMenuTab:SetExtent(INGAME_SHOP_FRAME_MAIN_MENU_TAB_WIDTH - MARGIN.WINDOW_SIDE, 555)
  local tabTexts = {}
  for i = 1, 6 do
    table.insert(tabTexts, "")
  end
  mainMenuTab:AddTabs(tabTexts)
  local offsetY = mainMenuTab.selectedButton[1]:GetHeight() + 8
  local subMenuFrame = CreateSubMenuFrame(mainMenuTab)
  subMenuFrame:AddAnchor("TOPLEFT", mainMenuTab, 0, offsetY)
  subMenuFrame:SetExtent(200, 300)
  window.subMenuFrame = subMenuFrame
  local offsetX = 15
  local sortCombo = W_CTRL.CreateComboBox("sortCombo", window)
  sortCombo:AddAnchor("TOPRIGHT", mainMenuTab, offsetX, offsetY)
  sortCombo:SetWidth(200)
  sortCombo:SetEllipsis(true)
  sortCombo:ShowDropdownTooltip(true)
  offsetY = offsetY + sortCombo:GetHeight() + 5
  local goodsList = CreateGoodsList(mainMenuTab)
  goodsList:AddAnchor("TOPRIGHT", mainMenuTab, offsetX + 3, offsetY)
  window.goodsList = goodsList
  CreateCartInfoSection(window, mainMenuTab)
  window.cartInfoSection:AddAnchor("TOPRIGHT", mainMenuTab, "BOTTOMRIGHT", offsetX, -2)
  local moneyView = CreateMoneyViewSection(window)
  moneyView:AddAnchor("BOTTOMLEFT", window, 20, -78)
  local chargeCash = window:CreateChildWidget("button", "chargeCash", 0, true)
  chargeCash:AddAnchor("BOTTOMLEFT", window, 20, -17)
  chargeCash:SetText(GetUIText(INGAMESHOP_TEXT, "chargeCash"))
  chargeCash:SetStyle("ingameshop_charge_cash")
  CreateModelView(window, titleMargin)
  if X2Debug ~= nil and X2Debug:GetDevMode() then
    do
      local itemTypecheckBox = CreateCheckButton("itemTypecheckBox", window, {
        textData = {
          text = "search item id"
        }
      })
      itemTypecheckBox:AddAnchor("BOTTOMLEFT", window.modelView, "TOPLEFT", 0, -10)
      local showItemEditbox = W_CTRL.CreateAutocomplete("showItemEditbox", window)
      showItemEditbox:SetAutocomplete("itemForDebug", "")
      showItemEditbox:SetWidth(200)
      showItemEditbox:AddAnchor("LEFT", itemTypecheckBox, "RIGHT", itemTypecheckBox.textButton:GetWidth() + 15, 0)
      function itemTypecheckBox:CheckBtnCheckChagnedProc(checked)
        showItemEditbox:SetAutocomplete(checked == true and "itemTypeForDebug" or "itemForDebug", "")
      end
    end
  end
  return window
end
function SetViewOfWaiting(id, parent)
  local waiting = parent:CreateChildWidget("emptywidget", id, 0, true)
  waiting:AddAnchor("TOPLEFT", parent, 0, 0)
  waiting:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  local waiting_bg = waiting:CreateDrawable(TEXTURE_PATH.DEFAULT, "aa_point_bg", "background")
  waiting_bg:SetTextureColor("default")
  waiting_bg:AddAnchor("TOPLEFT", waiting, -1, 1)
  waiting_bg:AddAnchor("BOTTOMRIGHT", waiting, -1, -1)
  local waiting_effect = waiting:CreateEffectDrawableByKey("ui/tutorials/loading.dds", "loading", "overlay")
  waiting_effect:AddAnchor("CENTER", waiting, 0, 0)
  waiting_effect:SetRepeatCount(0)
  waiting_effect:SetEffectPriority(1, "rotate", 4609434218613702656, 4609434218613702656)
  waiting_effect:SetEffectRotate(1, 0, 360)
  waiting.waiting_effect = waiting_effect
  waiting:Show(false)
  return waiting
end
