inGameShopFrame = nil
function CreateFriendSection(parent)
  local friendSection = parent:CreateChildWidget("emptywidget", "friendSection", 0, true)
  local friendBg = CreateContentBackground(friendSection, "TYPE2", "brown")
  friendBg:AddAnchor("TOPLEFT", friendSection, 0, 0)
  friendBg:AddAnchor("BOTTOMRIGHT", friendSection, 0, 0)
  local inset = 10
  local contentWidth = parent:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local innerWidth = (contentWidth - inset * 2 - 5) / 2
  local comboBox = W_CTRL.CreateComboBox("comboBox", friendSection)
  comboBox:SetVisibleItemCount(5)
  comboBox:SetWidth(innerWidth)
  comboBox:AddAnchor("LEFT", friendSection, inset, 0)
  comboBox:SetGuideText(GetUIText(COMMUNITY_TEXT, "tab_first_text"), true)
  local editbox = W_MODULE:Create("editbox", parent, W_MODULE.TYPES.EDITBOX, {action = "input", namePolicy = NRT_CHARACTER}, {
    width = innerWidth,
    dialog = parent,
    [W_MODULE.ATTRIBUTE.SHOW_EDITBOX_RULE] = false
  })
  editbox:AddAnchor("RIGHT", friendSection, -inset, 0)
  function comboBox:SelectedProc()
    local info = self:GetSelectedInfo()
    if info == nil then
      return
    end
    editbox:SetDataPartially(W_MODULE.ATTRIBUTE.TEXT, info.text or "")
  end
  function editbox:Satisfy()
    if not editbox:IsVisible() then
      return true
    end
    return editbox:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT) ~= ""
  end
  local height = comboBox:GetHeight() + inset * 2
  function friendSection:Fill(isPresent)
    if not isPresent then
      self:SetHeight(0)
      self:Show(false)
      editbox:Show(false)
      return
    end
    self:SetHeight(height)
    editbox:SetText("")
    editbox:Show(true)
    self:Show(true)
    local list = X2Friend:GetFriendList(true)
    if list == nil then
      comboBox:Clear()
      return
    end
    local datas = {}
    for i = 1, #list do
      table.insert(datas, {
        text = list[i][1],
        value = i
      })
    end
    comboBox:AppendItems(datas, false)
  end
  friendSection:SetExtent(contentWidth, height)
  parent:RegisterStack(friendSection, 3)
end
function GetLimitedRestrictionText(limitType, remainBuyCount, buyCount)
  local localeFunc
  if limitType == "account" then
    localeFunc = locale.inGameShop.GetBuyPerAccount
  elseif limitType == "character" then
    localeFunc = locale.inGameShop.GetBuyPerCharacter
  elseif limitType == "day" then
    localeFunc = locale.inGameShop.GetBuyPerDay
  else
    return ""
  end
  local text = ""
  if remainBuyCount == -1 then
    text = buyCount
  else
    text = F_TEXT.SetSlashFormat(buyCount - remainBuyCount, buyCount)
  end
  return localeFunc(text)
end
function SettingGoodPriceText(priceText, priceType, color, itemType)
  if tonumber(priceText) == 0 then
    return string.format("%s%s", F_COLOR.GetColor("green", true), GetUIText(COMMON_TEXT, "price_free"))
  end
  return F_MONEY:SettingPriceText(priceText, priceType, color, itemType)
end
function GetIngameShopPriceTypes()
  local priceTypes = {PRICE_TYPE_AA_CASH}
  local secondPriceType = X2InGameShop:GetSecondPriceType()
  table.insert(priceTypes, secondPriceType)
  if secondPriceType == PRICE_TYPE_AA_BONUS_CASH then
    table.insert(priceTypes, PRICE_TYPE_BM_MILEAGE)
    if X2Player:GetFeatureSet().aaPoint then
      table.insert(priceTypes, PRICE_TYPE_AA_POINT)
    end
  end
  return secondPriceType, priceTypes
end
function CreateIngameShopCostDetail(id, parent, width)
  local secondPriceType, priceTypes = GetIngameShopPriceTypes()
  local maxRowCount = math.ceil(#priceTypes / 2) * 2
  local frame = W_MODULE:Create(id, parent, W_MODULE.TYPES.COST_DETAIL, nil, {
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = maxRowCount,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = width
  })
  function frame:GetSecondPriceType()
    return secondPriceType
  end
  function frame:Fill(info)
    local datas = {
      [W_MODULE.ATTRIBUTE.TITLE] = {
        total = GetUIText(COMMON_TEXT, "purchase_cost"),
        after = GetUIText(COMMON_TEXT, "balance_after_purchase")
      }
    }
    datas[W_MODULE.ATTRIBUTE.VALUE] = {}
    for i, v in ipairs(priceTypes) do
      if v == PRICE_TYPE_AA_CASH then
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "aa_cash",
          [W_MODULE.ATTRIBUTE.PRICE_INFO] = {
            [W_MODULE.ATTRIBUTE.PRICE_TYPE] = PRICE_TYPE_AA_CASH
          },
          total = info.totalCash,
          after = info.afterCash
        })
      elseif v == PRICE_TYPE_AA_BONUS_CASH then
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "aa_coin",
          [W_MODULE.ATTRIBUTE.PRICE_INFO] = {
            [W_MODULE.ATTRIBUTE.PRICE_TYPE] = PRICE_TYPE_AA_BONUS_CASH
          },
          total = info.totalAaBonusCash,
          after = info.afterAaBonusCash
        })
      elseif v == PRICE_TYPE_BM_MILEAGE then
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "bm_mileage",
          [W_MODULE.ATTRIBUTE.PRICE_INFO] = {
            [W_MODULE.ATTRIBUTE.PRICE_TYPE] = PRICE_TYPE_BM_MILEAGE
          },
          total = info.totalBmMileage,
          after = info.afterBmMileage
        })
      elseif v == PRICE_TYPE_AA_POINT then
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "aa_point",
          [W_MODULE.ATTRIBUTE.PRICE_INFO] = {
            [W_MODULE.ATTRIBUTE.PRICE_TYPE] = PRICE_TYPE_AA_POINT
          },
          total = info.totalAAPoint,
          after = info.afterAAPoint
        })
      end
    end
    frame:SetData(datas)
  end
  return frame
end
function CreateIngameShopGoodInfo(parent, isConfirm)
  local eventTypeIcon = parent:CreateDrawable(TEXTURE_PATH.INGAME_SHOP_TEXT, "icon_bonus", "overlay")
  parent.eventTypeIcon = eventTypeIcon
  local maxWidth = isConfirm and 255 or 280
  local goodsName = parent:CreateChildWidget("label", "goodsName", 0, true)
  goodsName:SetExtent(maxWidth, FONT_SIZE.LARGE)
  goodsName.style:SetFontSize(FONT_SIZE.LARGE)
  goodsName.style:SetColorByKey("default")
  goodsName.style:SetAlign(ALIGN_LEFT)
  F_TEXT.ApplyAutoEllipsisTooltipText(goodsName)
  local insetY = 4
  local fontSize = FONT_SIZE.MIDDLE
  local noticeIcon = parent:CreateDrawable(TEXTURE_PATH.INGAME_SHOP, "icon_notice", "artwork")
  local remainInfo1 = parent:CreateChildWidget("label", "remainInfo1", 0, true)
  remainInfo1:SetExtent(maxWidth, fontSize)
  remainInfo1.style:SetColorByKey("blue")
  remainInfo1.style:SetAlign(ALIGN_LEFT)
  local remainInfo2 = parent:CreateChildWidget("label", "remainInfo2", 0, true)
  remainInfo2:SetExtent(maxWidth, fontSize)
  remainInfo2.style:SetColorByKey("blue")
  remainInfo2.style:SetAlign(ALIGN_LEFT)
  local buyCount = parent:CreateChildWidget("label", "buyCount", 0, true)
  buyCount:SetExtent(maxWidth, fontSize)
  buyCount.style:SetColorByKey("blue")
  buyCount.style:SetAlign(ALIGN_LEFT)
  local fontSize = FONT_SIZE.LARGE
  local align = isConfirm and ALIGN_RIGHT or ALIGN_CENTER
  local price1 = parent:CreateChildWidget("textbox", "price1", 0, true)
  price1:SetExtent(110, fontSize)
  price1.style:SetFontSize(fontSize)
  price1.style:SetColorByKey("original_light_gray")
  price1.style:SetAlign(align)
  local color = F_COLOR.GetColor("original_light_gray")
  price1:SetLineColor(color[1], color[2], color[3], color[4])
  price1:SetStrikeThrough(true)
  local price2 = parent:CreateChildWidget("textbox", "price2", 0, true)
  price2:SetExtent(110, fontSize)
  price2.style:SetFontSize(fontSize)
  price2.style:SetColorByKey("default")
  price2.style:SetAlign(align)
  local discountLabel = parent:CreateChildWidget("label", "discountLabel", 0, true)
  discountLabel:SetExtent(40, 17)
  discountLabel.style:SetColorByKey("white")
  discountLabel.style:SetAlign(ALIGN_CENTER)
  local labelBg = discountLabel:CreateDrawable(TEXTURE_PATH.INGAME_SHOP, "discount", "background")
  labelBg:SetTextureColor("red")
  labelBg:AddAnchor("TOPLEFT", discountLabel, 0, 0)
  labelBg:AddAnchor("BOTTOMRIGHT", discountLabel, 0, 0)
  local slotOffset = isConfirm and 0 or 15
  local slot = CreateIconButton("slot", parent)
  slot:SetExtent(ICON_SIZE.XLARGE, ICON_SIZE.XLARGE)
  slot:AddAnchor("LEFT", parent, slotOffset, 0)
  parent.slot = slot
  eventTypeIcon:AddAnchor("TOPLEFT", slot, 0, 0)
  goodsName:AddAnchor("TOPLEFT", parent, slot:GetWidth() + slotOffset + 10, isConfirm and 0 or 12)
  noticeIcon:AddAnchor("TOPLEFT", goodsName, "BOTTOMLEFT", 0, insetY + 1)
  remainInfo1:AddAnchor("TOPLEFT", goodsName, "BOTTOMLEFT", 0, insetY)
  remainInfo2:AddAnchor("TOPLEFT", remainInfo1, "BOTTOMLEFT", 0, insetY)
  buyCount:AddAnchor("TOPLEFT", remainInfo2, "BOTTOMLEFT", 0, insetY)
  price1:AddAnchor("TOPLEFT", goodsName, "TOPRIGHT", 5, 5)
  price2:AddAnchor("TOP", price1, "BOTTOM", 0, 5)
  if isConfirm then
    discountLabel:AddAnchor("TOPRIGHT", price2, "BOTTOMRIGHT", 0, 9)
  else
    discountLabel:AddAnchor("TOP", price2, "BOTTOM", 0, 9)
  end
  function parent:SetGoodsInfo(itemInfo, argGoodsName, stack, isConfirm)
    slot:SetInfo(itemInfo)
    slot:SetStack(stack)
    goodsName:SetText(argGoodsName)
    eventTypeIcon:Show(isConfirm == false)
  end
  function parent:SetSaleInfo(limitedData)
    local remainInfoTexts = {"", ""}
    local remainInfo1Inset = 0
    local remainInfo1ColorKey = "blue"
    local noticeIconShow = false
    if limitedData ~= nil then
      local index = 1
      if limitedData.remainDateOfSale ~= nil then
        local text = GetCommonText("remain_time", locale.time.GetRemainDateToDateFormat(limitedData.remainDateOfSale))
        remainInfoTexts[index] = string.format("%s%s", locale.inGameShop.startDate, text)
        index = index + 1
      elseif limitedData.remainDate ~= nil then
        noticeIconShow = true
        local text = GetCommonText("remain_time", locale.time.GetRemainDateToDateFormat(limitedData.remainDate))
        remainInfoTexts[index] = string.format("%s%s", locale.inGameShop.endDate, text)
        remainInfo1Inset = noticeIcon:GetWidth() + 5
        remainInfo1ColorKey = "red"
        index = index + 1
      end
      if 0 <= limitedData.remainCount then
        remainInfoTexts[index] = string.format("%s%s", locale.inGameShop.remain, locale.common.GetAmount(limitedData.remainCount))
        index = index + 1
      end
    end
    remainInfo1:SetText(remainInfoTexts[1])
    remainInfo1:SetInset(remainInfo1Inset, 0, 0, 0)
    remainInfo1.style:SetColorByKey(remainInfo1ColorKey)
    remainInfo2:SetText(remainInfoTexts[2])
    noticeIcon:SetVisible(noticeIconShow)
  end
  function parent:SetBuyCounfInfo(limitType, remainBuyCount, buyCountArg)
    local buyCountText = GetLimitedRestrictionText(limitType, remainBuyCount, buyCountArg)
    buyCount:SetText(buyCountText)
  end
  function parent:SetPriceInfo(price, priceType, payItemType, disPrice)
    local price1Text = ""
    local price2Text = ""
    local discountPercentText = ""
    if disPrice == nil then
      price2Text = SettingGoodPriceText(price, priceType, nil, payItemType)
    else
      price1Text = SettingGoodPriceText(price, priceType, "gray", payItemType)
      price2Text = SettingGoodPriceText(disPrice, priceType, nil, payItemType)
      local discountPercent = math.floor(4602678819172646912 + 100 * (price - disPrice) / price)
      if X2Util:GetGameProvider() == TENCENT then
        discountPercentText = string.format("%d%%", 100 - discountPercent)
      else
        discountPercentText = string.format("%d%%", discountPercent)
      end
    end
    price1:SetText(price1Text)
    price2:SetText(price2Text)
    discountLabel:SetText(discountPercentText)
    discountLabel:Show(discountPercentText ~= "")
  end
end
function MakeGroupBackgroundDrawable(parentWidget)
  local bg = CreateContentBackground(parentWidget, "TYPE2", "brown")
  bg:AddAnchor("TOPLEFT", parentWidget, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", parentWidget, 0, 0)
  return bg
end
function SetUpperLineVisible(widget, visible)
  if widget.line ~= nil then
    widget.line:SetVisible(visible)
    widget.line:SetVisible(visible)
  end
end
local eventImageKey = {
  bonus = {
    path = TEXTURE_PATH.INGAME_SHOP_TEXT,
    key = "icon_bonus"
  },
  event = {
    path = TEXTURE_PATH.EVENT_ICON,
    key = "icon_event"
  },
  new = {
    path = TEXTURE_PATH.INGAME_SHOP_TEXT,
    key = "icon_new"
  },
  hot = {
    path = TEXTURE_PATH.INGAME_SHOP_TEXT,
    key = "icon_hot"
  },
  monthly = {
    path = TEXTURE_PATH.INGAME_SHOP_TEXT,
    key = "icon_monthly"
  },
  archelife = {
    path = TEXTURE_PATH.INGAME_SHOP,
    key = "icon_archelife"
  }
}
function GetIngameshopEventTypeKey(eventType)
  if eventImageKey[eventType] == nil then
    return
  end
  return eventImageKey[eventType]
end
function GetEventTypeIconExtent(width, height)
  return F_LAYOUT.CalcDontApplyUIScale(width), F_LAYOUT.CalcDontApplyUIScale(height)
end
