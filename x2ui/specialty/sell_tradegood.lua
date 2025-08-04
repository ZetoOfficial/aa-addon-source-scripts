local sellTradegoodWndId
local function ToggleSellTradegoodInfo(show)
  if show == nil then
    show = sellTradegoodWndId == nil and true or false
  end
  if sellTradegoodWndId == nil ~= show then
    return
  end
  if sellTradegoodWndId ~= nil and not show then
    X2DialogManager:OnCancel(sellTradegoodWndId)
    sellTradegoodWndId = nil
    return
  end
  local function DialogHandler(dialog)
    dialog:UseExpandWidth()
    local coinItemType, backpackType = X2Store:GetBackpackSellType()
    local sellingItemIcon
    if coinItemType ~= 0 then
      sellingItemIcon = W_MODULE:Create("sellingItemIcon", dialog, W_MODULE.TYPES.TITLE_BOX, {
        title = GetUIText(COMMON_TEXT, "change_trade_good")
      })
      dialog:RegisterStack(sellingItemIcon)
    end
    local itemModuleInfo = W_MODULE:Create("itemInfo", dialog, W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX, {
      titleInfo = {
        title = GetCommonText("specialty_to_sell")
      },
      itemIconInfo = {}
    })
    dialog:RegisterStack(itemModuleInfo)
    local sellingItemInfo
    if coinItemType == 0 then
      sellingItemInfo = W_MODULE:Create("sellingItemInfo", dialog, W_MODULE.TYPES.HEADER_TABLE_C, {
        title = GetCommonText("sell_backpack_goods")
      })
      dialog:RegisterStack(sellingItemInfo)
    end
    local sellContentExplain = W_MODULE:Create("sellContentExplain", dialog, W_MODULE.TYPES.SCROLL_TITLE_BOX, {})
    dialog:RegisterStack(sellContentExplain)
    local costBox = dialog:RegisterStack(W_MODULE:Create("costBox", dialog, W_MODULE.TYPES.VALUE_BOX, {
      [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
      [W_MODULE.ATTRIBUTE.VALUE] = 0
    }))
    function dialog:Init(stockItem)
      local backpackType = stockItem.item.backpackType
      local coinItemType = stockItem.refundItemType or 0
      local labor = X2Store:GetBackPackSellLabor(backpackType)
      local explain
      local sellerRatio = X2Store:GetSellerShareRatio()
      if stockItem.sellerRatio ~= nil then
        sellerRatio = stockItem.sellerRatio
      end
      local interest = X2Store:GetSpecialtyInterest(backpackType)
      if backpackType == BPT_TRADEGOODS then
        if coinItemType ~= 0 then
          dialog:SetTitle(GetCommonText("npc_store_goods"))
        else
          dialog:SetTitle(GetCommonText("tradegood_sell_title"))
        end
        explain = X2Locale:LocalizeUiText(COMMON_TEXT, "sell_backpack_content_tradegoods", tostring(interest))
      else
        dialog:SetTitle(GetCommonText("good_sell_title"))
        local interest = X2Store:GetSpecialtyInterest(backpackType)
        explain = X2Locale:LocalizeUiText(COMMON_TEXT, "sell_backpack_content_good", tostring(100 - sellerRatio), tostring(sellerRatio))
      end
      local ratio = 0
      local extraResult = ""
      if X2Player:GetPayLocation() == "pcbang" then
        local pcBangRatio = X2Store:GetPCBangRatio()
        if ratio < pcBangRatio then
          ratio = pcBangRatio
          extraResult = X2Locale:LocalizeUiText(COMMON_TEXT, "sell_backpack_at_pcbang", tostring(pcBangRatio))
        end
      end
      if X2Player:HasAccountBuffUsingSpecialityConfig() then
        local info = X2Store:GetAccountBuffInfoUsingSpecialityConfig()
        if ratio < info.ratio then
          ratio = info.ratio
          extraResult = X2Locale:LocalizeUiText(COMMON_TEXT, "sell_backpack_with_account_buff", info.buffName, tostring(info.ratio))
        end
      end
      if ratio > 0 then
        explain = F_TEXT.SetEnterString(explain, extraResult)
      end
      sellContentExplain:SetData({
        titleInfo = {
          title = GetCommonText("guide_explanation")
        },
        text = explain
      })
      if coinItemType ~= 0 then
        sellingItemIcon:AddModule("itemSlot", W_MODULE.TYPES.ICON_VERTICAL, {
          itemInfo = stockItem.item,
          stack = 1
        }, {
          [W_MODULE.ATTRIBUTE.USE_NAME_BG] = false
        })
        local sellingItemSub = sellingItemIcon:AddModule("itemSub", W_MODULE.TYPES.HEADER_TABLE_BASE)
        sellingItemSub:SetData({
          width = sellingItemIcon:GetContentWidth(),
          [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4603579539098121011,
          insetBetweenColumn = 15,
          valueAnchor = "RIGHT"
        })
        sellingItemSub:AddRow("prices", {
          [W_MODULE.ATTRIBUTE.TITLE] = {
            string = locale.store_specialty.prices
          },
          [W_MODULE.ATTRIBUTE.VALUE] = {
            string = string.format("%d%%", stockItem.ratio)
          }
        })
        if stockItem.freshnessRatio ~= nil then
          sellingItemSub:AddRow("freshness", {
            [W_MODULE.ATTRIBUTE.TITLE] = {
              string = GetCommonText("freshness")
            },
            [W_MODULE.ATTRIBUTE.VALUE] = {
              string = string.format("%d%%", math.floor(stockItem.freshnessRatio / 10))
            }
          })
        end
        sellingItemIcon:Refresh()
        itemModuleInfo:SetData({
          titleInfo = {
            title = GetCommonText("sell_backpack_price_info")
          },
          itemIconInfo = {
            itemInfo = X2Item:GetItemInfoByType(coinItemType),
            stack = stockItem.refundItemCount
          }
        })
      else
        itemModuleInfo:SetData({
          titleInfo = {
            title = GetCommonText("specialty_to_sell")
          },
          itemIconInfo = {
            itemInfo = stockItem.item,
            stack = 1
          }
        })
        sellingItemInfo:SetData({
          title = GetCommonText("sell_backpack_price_info")
        })
        sellingItemInfo:AddRow("stockCount", {
          [W_MODULE.ATTRIBUTE.TITLE] = {
            string = GetCommonText("stock_count")
          },
          [W_MODULE.ATTRIBUTE.VALUE] = {
            string = tostring(stockItem.count)
          }
        })
        sellingItemInfo:AddRow("prices", {
          [W_MODULE.ATTRIBUTE.TITLE] = {
            string = locale.store_specialty.prices
          },
          [W_MODULE.ATTRIBUTE.VALUE] = {
            string = string.format("%d%%", stockItem.ratio)
          }
        })
        if stockItem.freshnessRatio ~= nil then
          sellingItemInfo:AddRow("freshness", {
            [W_MODULE.ATTRIBUTE.TITLE] = {
              string = GetCommonText("freshness")
            },
            [W_MODULE.ATTRIBUTE.VALUE] = {
              string = string.format("%d%%", math.floor(stockItem.freshnessRatio / 10))
            }
          })
        end
        sellingItemInfo:AddRow("lineRow", {
          [W_MODULE.ATTRIBUTE.LINE_ROW] = true
        })
        sellingItemInfo:AddRow("money", {
          [W_MODULE.ATTRIBUTE.TITLE] = {
            string = GetCommonText("amount_of_money")
          },
          [W_MODULE.ATTRIBUTE.VALUE] = {
            string = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, stockItem.refund)
          }
        })
      end
      costBox:SetData({
        [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
        [W_MODULE.ATTRIBUTE.VALUE] = tostring(labor)
      })
      dialog:ApplyAutoHeightByStack()
    end
    function dialog:OkProc()
      X2Store:SellBackPackGoods()
    end
    local events = {
      UPDATE_SPECIALTY_RATIO = function(sellItem)
        if sellItem == nil and sellTradegoodWndId ~= nil then
          X2DialogManager:OnCancel(sellTradegoodWndId)
        end
        dialog:Init(sellItem)
      end,
      INTERACTION_END = function()
        X2DialogManager:OnCancel(sellTradegoodWndId)
      end
    }
    dialog:SetHandler("OnEvent", function(this, event, ...)
      events[event](...)
    end)
    RegistUIEvent(dialog, events)
  end
  sellTradegoodWndId = X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
ADDON:RegisterContentTriggerFunc(UIC_SPECIALTY_SELL, ToggleSellTradegoodInfo)
local CreateTradegoodPriceWindow = function(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680), 500)
  window:SetTitle(GetCommonText("good_stock_title"))
  window:RegisterStack(W_MODULE:Create("textbox", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("specialty_price_info")
  }))
  local midFrame = window:CreateChildWidget("emptywidget", "midFrame", 0, true)
  midFrame:SetExtent(630, 34)
  local midCategory = W_CTRL.CreateComboBox("midCategory", midFrame)
  midCategory:SetWidth(200)
  midCategory:AddAnchor("LEFT", midFrame, 0, 0)
  midCategory:SetVisibleItemCount(8)
  local midRefreshButton = midFrame:CreateChildWidget("button", "midRefreshButton", 0, true)
  ApplyButtonSkin(midRefreshButton, BUTTON_STYLE.RESET_BIG)
  midRefreshButton:AddAnchor("RIGHT", midFrame, 0, 0)
  local midSearchButton = midFrame:CreateChildWidget("button", "midSearchButton", 0, true)
  midSearchButton:SetText(GetCommonText("search"))
  midSearchButton:AddAnchor("RIGHT", midRefreshButton, "LEFT", -2, 0)
  midSearchButton:SetStyle("text_default")
  local midTextbox = W_CTRL.CreateEdit("midTextbox", midFrame)
  midTextbox:SetExtent(midFrame:GetWidth() - midCategory:GetWidth() - midRefreshButton:GetWidth() - midSearchButton:GetWidth() - 12, DEFAULT_SIZE.EDIT_HEIGHT)
  midTextbox:AddAnchor("RIGHT", midSearchButton, "LEFT", -5, 0)
  midTextbox.style:SetColorByKey("default")
  midTextbox.style:SetAlign(ALIGN_LEFT)
  midTextbox:Show(true)
  window:RegisterStack(midFrame, 15)
  local listCtrl = window:RegisterStack(W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_small",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 6,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 270,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("name"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local before_width = 4
          local after_width = 5
          local itemButton = CreateIconButton("itemButton", subItem)
          itemButton:SetExtent(ICON_SIZE.AUCTION, ICON_SIZE.AUCTION)
          itemButton:AddAnchor("LEFT", subItem, before_width, 0)
          itemButton:Raise()
          subItem.itemButton = itemButton
          subItem:SetInset(itemButton:GetWidth() + before_width + 5, 0, after_width, 0)
          subItem:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetEllipsis(true)
          subItem.style:SetColorByKey("default")
          subItem.eventTypeIcon = subItem:CreateDrawable(TEXTURE_PATH.EVENT_ICON, "icon_event", "overlay")
          subItem.eventTypeIcon:AddAnchor("TOPLEFT", itemButton, 0, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.itemButton:Show(true)
            subItem.itemButton:Init()
            subItem.itemButton:SetInfo(data.item)
            subItem:SetText(tostring(data.item.name))
            if tonumber(data.noEventRefund) > 0 then
              subItem.eventTypeIcon:Show(true)
            else
              subItem.eventTypeIcon:Show(false)
            end
          else
            subItem.itemButton:Show(false)
            subItem:SetText("")
            subItem.eventTypeIcon:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 100,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "quantity"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(GetCommonText("amount", tostring(data.count)))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 80,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.store_specialty.prices,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(string.format("%d%%", data.ratio))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 170,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("amount_of_money"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local before_width = 3
          local width, height = subItem:GetExtent()
          local money = subItem:CreateChildWidget("textbox", "money", 0, true)
          money:SetExtent(width - before_width, height / 2)
          money:AddAnchor("RIGHT", subItem, -before_width, 0)
          money.style:SetAlign(ALIGN_RIGHT)
          money.style:SetColorByKey("default")
          subItem.money = money
          local moneyDash = subItem:CreateChildWidget("textbox", "moneyDash", 0, true)
          moneyDash:SetExtent(width - before_width, height / 2)
          moneyDash:AddAnchor("RIGHT", subItem, -before_width, 0)
          moneyDash.style:SetAlign(ALIGN_RIGHT)
          moneyDash:SetStrikeThrough(true)
          local color = F_COLOR.GetColor("default")
          moneyDash:SetLineColor(color[1], color[2], color[3], color[4])
          moneyDash.style:SetColorByKey("default")
          subItem.moneyDash = moneyDash
          subItem.before_width = before_width
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local text = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, tostring(data.refund))
            local textNoEvent = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, tostring(data.noEventRefund))
            subItem.money:Show(true)
            subItem.money:SetText(text)
            subItem.moneyDash:SetText(textNoEvent)
            if tonumber(data.noEventRefund) > 0 then
              subItem.money:RemoveAllAnchors()
              subItem.moneyDash:RemoveAllAnchors()
              subItem.moneyDash:Show(true)
              subItem.money:AddAnchor("RIGHT", subItem, -subItem.before_width, 9)
              subItem.moneyDash:AddAnchor("RIGHT", subItem, -subItem.before_width, -9)
            else
              subItem.money:RemoveAllAnchors()
              subItem.moneyDash:Show(false)
              subItem.money:AddAnchor("RIGHT", subItem, -subItem.before_width, 0)
            end
            if data.tooltip ~= nil then
              local function OnEnter(self)
                if data.tooltip ~= "" then
                  SetTooltip(X2Locale:LocalizeUiText(COMMON_TEXT, "specialty_sell_price_change_tooltip_title", table.concat(data.tooltip, "\n")), self)
                end
              end
              subItem:SetHandler("OnEnter", OnEnter)
            else
              subItem:ReleaseHandler("OnEnter")
            end
          else
            subItem.money:Show(false)
            subItem.moneyDash:Show(false)
          end
        end
      }
    }
  }), 4)
  function midRefreshButton:ResetRefresh(sec)
    if midRefreshButton:HasHandler("OnUpdate") == false then
      midRefreshButton:ReleaseHandler("OnUpdate")
    end
    if midRefreshButton:HasHandler("OnEnter") == false then
      midRefreshButton:ReleaseHandler("OnEnter")
    end
    local function OnEnter(self)
      SetTooltip(midRefreshButton.tooltipStr, self)
    end
    midRefreshButton:SetHandler("OnEnter", OnEnter)
    local function RefreshDelayUpdate(self, dt)
      midRefreshButton.remainTime = midRefreshButton.remainTime - dt
      if midRefreshButton.remainTime < 0 then
        midRefreshButton.remainTime = 0
        midRefreshButton:ReleaseHandler("OnUpdate")
        midRefreshButton:ReleaseHandler("OnEnter")
        midRefreshButton:Enable(true)
        return
      end
      midRefreshButton.tooltipStr = locale.time.GetRemainDateToDateFormat(locale.time.GetDateFormatFromSec(math.floor(midRefreshButton.remainTime / 1000)), DEFAULT_FORMAT_FILTER + FORMAT_FILTER.SECOND)
    end
    midRefreshButton:Enable(false)
    midRefreshButton.remainTime = sec * 1000
    midRefreshButton:SetHandler("OnUpdate", RefreshDelayUpdate)
  end
  function midRefreshButton:OnClick()
    midCategory:Clear()
    midTextbox:SetText("")
    midRefreshButton:ResetRefresh(60)
    X2Store:GetZoneSpecialtyRatio()
  end
  midRefreshButton:SetHandler("OnClick", midRefreshButton.OnClick)
  function midSearchButton:OnClick()
    local tempList = {}
    local tempListIndex = 1
    local needle = midTextbox:GetText()
    for i = 1, #window.currentItemList do
      if window.currentItemList[i] ~= nil and window.currentItemList[i].item ~= nil then
        local start, _ = string.find(window.currentItemList[i].item.name, needle)
        if start ~= nil then
          tempList[tempListIndex] = window.currentItemList[i]
          tempListIndex = tempListIndex + 1
        end
      end
    end
    window:ShowList(tempList)
  end
  midSearchButton:SetHandler("OnClick", midSearchButton.OnClick)
  function midCategory:SelectedProc(selIndex)
    local info = midCategory:GetSelectedInfo()
    if info == nil then
      return
    end
    midTextbox:SetText("")
    window:ShowList(window.itemList[info.value], true)
  end
  function window:UpdateList(rawList)
    if rawList[1] == nil or rawList[1].item == nil then
      table.remove(rawList, 1)
    else
      midRefreshButton:ResetRefresh(rawList[1].delay)
    end
    local itemList = {}
    local categoryList = {}
    local categoryItemIndex = {}
    local categoryListIndex = 2
    itemList[0] = {}
    categoryList[1] = {}
    categoryList[1].value = 0
    categoryList[1].text = GetCommonText("search_all_craft_order")
    for i = 1, #rawList do
      local zone = rawList[i].specialtyZone
      if itemList[zone] == nil then
        itemList[zone] = {}
        categoryItemIndex[zone] = 0
        categoryList[categoryListIndex] = {}
        categoryList[categoryListIndex].value = zone
        categoryList[categoryListIndex].text = X2Dominion:GetZoneGroupName(zone)
        categoryListIndex = categoryListIndex + 1
      end
      categoryItemIndex[zone] = categoryItemIndex[zone] + 1
      itemList[zone][categoryItemIndex[zone]] = rawList[i]
      itemList[0][i] = rawList[i]
    end
    window.itemList = itemList
    window.categoryList = categoryList
    midCategory:AppendItems(window.categoryList)
    window:ShowList(window.itemList[0], true)
  end
  function window:ShowList(list, saveList)
    if saveList ~= nil and saveList == true then
      window.currentItemList = list
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = list
    })
    window:ApplyAutoHeightByStack()
  end
  function window:Init()
    midRefreshButton:OnClick()
  end
  local events = {
    SELL_SPECIALTY_CONTENT_INFO = function(list)
      if window:IsVisible() == false then
        return
      end
      window:UpdateList(list)
    end,
    UPDATE_SPECIALTY_RATIO = function(refund)
      if refund == nil then
        ToggleTradegoodPriceInfomation(false)
      end
    end,
    INTERACTION_END = function()
      ToggleTradegoodPriceInfomation(false)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
local tradegoodPriceWnd = CreateTradegoodPriceWindow("tradegoodPriceWnd", "UIParent")
tradegoodPriceWnd:AddAnchor("CENTER", "UIParent", 0, 0)
function ToggleTradegoodPriceInfomation(show)
  if show == nil then
    show = not tradegoodPriceWnd:IsVisible()
  end
  tradegoodPriceWnd:Show(show)
  if show == true then
    tradegoodPriceWnd:Init()
  end
end
ADDON:RegisterContentTriggerFunc(UIC_TRADE_GOOD_PRICE_INFORMATION, ToggleTradegoodPriceInfomation)
