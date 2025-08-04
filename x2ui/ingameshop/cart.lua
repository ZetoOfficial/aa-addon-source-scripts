CRAT_OPEN_TYPE_BUY = 1
CRAT_OPEN_TYPE_PRESENT = 2
local SetViewOfCartFrame = function(id, parent)
  local frame = CreateEmptyWindow(id, parent)
  frame:Show(false)
  frame:SetCloseOnEscape(true)
  frame:AddAnchor("TOPLEFT", parent, 0, 0)
  frame:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  local bg = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, "aa_point_bg", "background")
  bg:SetTextureColor("default")
  bg:AddAnchor("TOPLEFT", frame, 1, 1)
  bg:AddAnchor("BOTTOMRIGHT", frame, -1, -1)
  local window = CreateWindow("cartWindow", frame)
  window:SetTitle(locale.inGameShop.cart)
  window:AddAnchor("CENTER", parent, 0, 0)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_510), 500)
  frame.window = window
  local listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_middle",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_middle",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 237,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "item"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local itemIcon = CreateIconButton("itemIcon", row, "constant")
          itemIcon:AddAnchor("LEFT", subItem, 0, 0)
          subItem.itemIcon = itemIcon
          local inset = 5
          local width = subItem:GetWidth() - itemIcon:GetWidth() - inset * 2
          local name = subItem:CreateChildWidget("label", "name", 0, true)
          name:AddAnchor("LEFT", itemIcon, "RIGHT", inset, 0)
          name:SetExtent(width, FONT_SIZE.MIDDLE)
          name.style:SetColorByKey("default")
          name.style:SetAlign(ALIGN_LEFT)
          name.style:SetEllipsis(true)
          F_TEXT.ApplyAutoEllipsisTooltipText(name)
          itemIcon.name = name
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local itemInfo = X2Item:GetItemInfoByType(data.itemType)
            subItem.itemIcon:SetInfo(itemInfo)
            subItem.itemIcon.name:SetText(data.name or "")
            subItem.itemIcon:SetStack(data.count)
            subItem:Show(true)
            subItem.itemIcon:Show(true)
            subItem.itemIcon:Raise()
          else
            subItem:Show(false)
            subItem.itemIcon:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 110,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "price"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_RIGHT)
          subItem:SetInset(5, 0, 5, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data == nil then
            subItem:Show(false)
            return
          end
          subItem:Show(true)
          local price = 0
          if data.disPrice ~= nil then
            price = data.disPrice
          else
            price = data.price
          end
          subItem:SetText(SettingGoodPriceText(price, data.priceType, nil, data.payItemType))
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 80,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.inGameShop.deleteTitle,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.cartIndex = data.index
            subItem.button:Show(true)
            local visible = window:GetOpenType() == CRAT_OPEN_TYPE_PRESENT and data.cmdUi ~= CU_ALL and data.cmdUi ~= CU_BUY_PRESENT
            subItem.alertReason:SetReason(visible, locale.inGameShop.cantPresent)
          else
            subItem.cartIndex = nil
            subItem.button:Show(false)
          end
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local button = subItem:CreateChildWidget("button", "button", 0, true)
          button:SetText(GetUIText(COMMON_TEXT, "delete"))
          button:AddAnchor("CENTER", subItem, 0, 0)
          button:SetStyle("text_default_small")
          local alertReason = F_TEXTURE.CreateAlertReasonSection("alertReason", row, row)
          subItem.alertReason = alertReason
          local function OnClick(self)
            local cartIndex = subItem.cartIndex
            if cartIndex == nil then
              return
            end
            X2InGameShop:DeleteGoodsInCart(cartIndex)
          end
          subItem.button:SetHandler("OnClick", OnClick)
        end
      }
    }
  })
  window:RegisterStack(listCtrl)
  local moneyListCtrl = CreateIngameShopCostDetail("moneyListCtrl", window, listCtrl:GetWidth())
  window:RegisterStack(moneyListCtrl, 5)
  CreateFriendSection(window)
  if baselibLocale.visibleRefundInfo or baselibLocale.visibleAddedRefundInfo then
    local message = W_MODULE:Create("message", window, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = "",
      type = "warning"
    })
    window:RegisterStack(message, 10)
  end
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER
  })
  window:RegisterStack(buttonSet)
  window:RegisterOkButton(buttonSet:GetButton("ok"))
  return frame
end
function CreateCartFrame(id, parent)
  local frame = SetViewOfCartFrame(id, parent)
  local window = frame.window
  local openType
  function window:GetOpenType()
    return openType
  end
  window.buttonSet:UpdateButton("ok", {
    clickFunc = function()
      if openType == CRAT_OPEN_TYPE_PRESENT then
        X2InGameShop:RequestBuy(BM_CART_ALL, window.editbox:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT))
      else
        X2InGameShop:RequestBuy(BM_CART_ALL, "")
      end
    end
  })
  function window:OnClose()
    frame:Show(false)
  end
  local function OnShow()
    window:Show(true)
    if parent.waiting ~= nil and parent.waiting:IsVisible() == true then
      parent.waiting:Raise()
    end
  end
  frame:SetHandler("OnShow", OnShow)
  local function OnHide()
    openType = nil
    window:Show(false)
  end
  frame:SetHandler("OnHide", OnHide)
  local function GetRefundMessage(existAACashGoods)
    if not existAACashGoods then
      return
    end
    if not baselibLocale.visibleAddedRefundInfo and openType ~= CRAT_OPEN_TYPE_PRESENT then
      return
    end
    local str
    if frame.openType == CRAT_OPEN_TYPE_PRESENT then
      str = GetUIText(INGAMESHOP_TEXT, "presentIsNotRefund")
    else
      str = GetUIText(COMMON_TEXT, "ingameshop_aacash_goods_refund_rule")
    end
    return str
  end
  function frame:ApplyCartInfos(requestOpenType)
    if requestOpenType == nil then
      requestOpenType = openType
    end
    if requestOpenType == nil then
      self:Show(false)
      return
    end
    if requestOpenType == CRAT_OPEN_TYPE_PRESENT and X2Player:IsAccountRestrictState() then
      return
    end
    openType = requestOpenType
    local present = openType == CRAT_OPEN_TYPE_PRESENT and true or false
    local existAACashGoods = false
    local cartInfos = X2InGameShop:GetCartInfos(present)
    local infos = cartInfos.infos
    for i = 1, #infos do
      if infos[i].priceType == PRICE_TYPE_AA_CASH then
        existAACashGoods = true
      end
    end
    window.listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = infos
    })
    function window.listCtrl:Satisfy()
      return #infos ~= 0 and cartInfos.possibleBuy
    end
    window.moneyListCtrl:Fill(cartInfos)
    window.friendSection:Fill(present)
    window.buttonSet:UpdateButton("ok", {
      [W_MODULE.ATTRIBUTE.TEXT] = present and locale.common.present or locale.common.buy
    })
    window:ApplyOkButtonEnablement()
    if window.message ~= nil then
      local refundMessage = GetRefundMessage(existAACashGoods)
      if refundMessage == nil or refundMessage == "" then
        window.message:SetHeight(0)
        window.message:Show(false)
      else
        window.message:SetData({
          [W_MODULE.ATTRIBUTE.TEXT] = refundMessage,
          type = "warning"
        })
        window.message:Show(true)
      end
    end
    window:ApplyAutoHeightByStack()
    self:Show(true)
  end
  return frame
end
