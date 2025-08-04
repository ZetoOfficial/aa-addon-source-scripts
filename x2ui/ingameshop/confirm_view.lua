EVENT_INFO_MAX_COUNT = 3
PACKAGET_MAX_COUNT = 10
PACKAGET_EACH_LINE_HEIGHT = 50
GOOD_DETAIL_MAX_COUNT = 4
BUY_CONFIRM_OFFSET = 5
function SetViewOfConfirmFrame(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = CreateWindow(id, parent)
  window:SetCloseOnEscape(true)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_510), 500)
  window:AddAnchor("CENTER", parent, 0, 0)
  window:SetTitle(locale.common.buy)
  local itemInfoTitleBox = W_MODULE:Create("itemInfo", window, W_MODULE.TYPES.TITLE_BOX, {
    title = GetUIText(COMMON_TEXT, "item_info")
  })
  window.itemInfoTitleBox = itemInfoTitleBox
  local contentWidth = itemInfoTitleBox:GetContentWidth()
  local topSection = itemInfoTitleBox:CreateChildWidget("emptywidget", "topSection", 0, true)
  topSection:Show(true)
  topSection:SetExtent(contentWidth, 67)
  CreateIngameShopGoodInfo(topSection, true)
  itemInfoTitleBox:AddBody(topSection)
  itemInfoTitleBox:AddLine()
  local bonusSection = itemInfoTitleBox:CreateChildWidget("emptywidget", "bonusSection", 0, true)
  bonusSection:Show(false)
  bonusSection:SetWidth(contentWidth)
  local title = bonusSection:CreateChildWidget("label", "title", 0, false)
  title:SetText(GetUIText(COMMON_TEXT, "ingameshop_bonus"))
  title:AddAnchor("TOPLEFT", bonusSection, 0, 0)
  title:SetAutoResize(true)
  title:SetHeight(FONT_SIZE.LARGE)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetColorByKey("default")
  local offset = 10
  local bonusItemSlot = CreateIconButton("slot", bonusSection, "constant")
  bonusItemSlot:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", offset, 5)
  local bonusItemName = bonusSection:CreateChildWidget("label", "itemName", 0, false)
  bonusItemName:SetExtent(contentWidth - bonusItemSlot:GetWidth() - offset * 2, FONT_SIZE.LARGE)
  bonusItemName:AddAnchor("LEFT", bonusItemSlot, "RIGHT", offset, 0)
  bonusItemName.style:SetFontSize(FONT_SIZE.LARGE)
  bonusItemName.style:SetAlign(ALIGN_LEFT)
  bonusItemName.style:SetColorByKey("default")
  F_TEXT.ApplyAutoEllipsisTooltipText(bonusItemName)
  itemInfoTitleBox:AddBody(bonusSection)
  local bonusAAPoint = W_MODULE:Create("bonusAAPoint", bonusSection, W_MODULE.TYPES.VALUE_BOX, nil, {
    [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
    [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT
  })
  itemInfoTitleBox:AddBody(bonusSection, true, {
    {
      {
        myAnchor = "TOPLEFT",
        targetAnchor = "BOTTOMLEFT",
        x = 0,
        y = 5
      }
    }
  })
  window:RegisterStack(itemInfoTitleBox)
  function itemInfoTitleBox:SetBonusInfo(bonusItemInfo, bonusAAPointArg)
    local hasBonusItem = bonusItemInfo ~= nil and bonusItemInfo.stack > 0
    if hasBonusItem then
      local itemInfo = X2Item:GetItemInfoByType(bonusItemInfo.itemType)
      bonusItemSlot:SetInfo(itemInfo)
      bonusItemSlot:SetStack(bonusItemInfo.stack)
      bonusItemSlot:Show(true)
      bonusItemName:SetText(itemInfo.name)
      bonusItemName:Show(true)
    else
      bonusItemSlot:Show(false)
      bonusItemName:Show(false)
    end
    local _, priceTypes = GetIngameShopPriceTypes()
    local availableAAPoint = false
    for i, v in ipairs(priceTypes) do
      if v == PRICE_TYPE_AA_POINT then
        availableAAPoint = true
      end
    end
    local hasBonusAAPoint = availableAAPoint and bonusAAPointArg ~= nil and 0 < tonumber(bonusAAPointArg)
    if hasBonusAAPoint then
      bonusAAPoint:SetData({
        [W_MODULE.ATTRIBUTE.TYPE] = "aa_point",
        [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT,
        [W_MODULE.ATTRIBUTE.VALUE] = bonusAAPointArg,
        valueColorKey = "blue"
      })
      bonusAAPoint:Show(true)
    else
      bonusAAPoint:Show(false)
    end
    if not hasBonusItem and not hasBonusAAPoint then
      bonusSection:SetHeight(0)
      itemInfoTitleBox:ActivateBody(2, false)
      itemInfoTitleBox:ActivateBody(3, false)
      itemInfoTitleBox:Refresh(1)
      return
    end
    itemInfoTitleBox:ActivateBody(2, true)
    itemInfoTitleBox:ActivateBody(3, true)
    local anchorTarget = not hasBonusItem and title or bonusItemSlot
    local offset = not hasBonusItem and 5 or 10
    bonusAAPoint:AddAnchor("TOPLEFT", anchorTarget, "BOTTOMLEFT", 0, offset)
    local target = not hasBonusAAPoint and bonusItemSlot or bonusAAPoint
    local _, height = F_LAYOUT.GetExtentWidgets(title, target)
    bonusSection:SetHeight(height)
    itemInfoTitleBox:Refresh()
  end
  local goodsCount = W_MODULE:Create("goodsCount", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 4,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.USE_RADIO_GROUP] = true,
    [W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = function(self, index, dataValue)
      if X2InGameShop:CheckSelectedGoodsDetail(index) then
        window:UpdateSelectedDetailIndex(index)
      end
      window:SetItemInfo()
      window:ApplyAutoHeightByStack()
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 270,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "the_number_of"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          subItem:SetText("")
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 180,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "price"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_RIGHT)
          subItem:SetInset(0, 0, 3, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.priceText)
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  window:RegisterStack(goodsCount)
  CreateFriendSection(window)
  local refundMessage = W_MODULE:Create("refundMessage", window, W_MODULE.TYPES.TEXTBOX)
  window:RegisterStack(refundMessage, 10)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = true,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  window:RegisterOkButton(buttonSet:GetButton("ok"))
  window:ApplyAutoHeightByStack()
  return window
end
