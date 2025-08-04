local buyTradegoodWndId
local function ShowTradegoodRecipe(itemType)
  local DialogHandler = function(dialog)
    dialog:UseExpandWidth()
    dialog:SetWindowModal(true)
    dialog:SetTitle(GetCommonText("tradegood_produce_info"))
    dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("tradegood_produce_info_content")
    }))
    local listCtrl = dialog:RegisterStack(W_MODULE:Create("listCtrl", dialog, W_MODULE.TYPES.LISTCTRL, nil, {
      [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
      [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
      [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
      [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_small",
      [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_small",
      [W_MODULE.ATTRIBUTE.ROW_COUNT] = 3,
      [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
      [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 270,
          [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("specialty_factions"),
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            local widget = CreateIconButton("icon", subItem)
            widget:SetExtent(ICON_SIZE.AUCTION, ICON_SIZE.AUCTION)
            widget:AddAnchor("LEFT", subItem, 9, 0)
            subItem.icon = widget
            subItem:SetInset(widget:GetWidth() + 15, 0, 0, 0)
            subItem:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
            subItem.style:SetAlign(ALIGN_LEFT)
            subItem.style:SetEllipsis(true)
            subItem.style:SetColorByKey("default")
            subItem.name = name
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data then
              subItem.icon:Show(true)
              subItem.icon:SetIconDirectly({
                icon = data.icon,
                gradeIcon = NORMAL_GRADE_ICON_PATH
              })
              function subItem.icon:procOnEnter()
                if data.tooltip ~= "" then
                  SetTooltip(data.tooltip, self)
                end
              end
              subItem:SetText(tostring(data.name))
            else
              subItem.icon:Show(false)
              subItem:SetText("")
            end
          end
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 120,
          [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("need_count"),
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data then
              subItem:SetText(GetCommonText("amount", tostring(data.count)))
            else
              subItem:SetText("")
            end
          end
        }
      }
    }))
    local events = {
      SPECIALTY_CONTENT_RECIPE_INFO = function(list)
        local listData = {}
        local dataIndex = 1
        for i = 1, #list do
          for j = 1, #list[i].child do
            listData[dataIndex] = list[i].child[j]
            dataIndex = dataIndex + 1
          end
        end
        listCtrl:SetData({
          [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
          [W_MODULE.ATTRIBUTE.DATA] = listData
        })
        dialog:ApplyAutoHeightByStack()
      end
    }
    dialog:SetHandler("OnEvent", function(this, event, ...)
      events[event](...)
    end)
    RegistUIEvent(dialog, events)
  end
  X2DialogManager:RequestDialog(DialogHandler, buyTradegoodWndId, {buttonType = DBT_OK})
  X2Store:GetBackPackGoodRecipes(itemType)
end
local function ToggleBuyTradegoodInfo(show)
  if show == nil then
    show = buyTradegoodWndId == nil and true or false
  end
  if buyTradegoodWndId == nil ~= show then
    return
  end
  if buyTradegoodWndId ~= nil and not show then
    X2DialogManager:OnCancel(buyTradegoodWndId)
    buyTradegoodWndId = nil
    return
  end
  local function DialogHandler(dialog)
    dialog:UseExpandWidth()
    dialog:SetTitle(GetCommonText("tradegood_buy_title"))
    local itemModuleInfo = W_MODULE:Create("itemInfo", dialog, W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX, {
      titleInfo = {
        title = GetCommonText("tradegood_to_buy")
      },
      itemIconInfo = {}
    })
    dialog:RegisterStack(itemModuleInfo)
    local itemModuleButton = dialog:CreateChildWidget("button", "itemModuleButton", 0, true)
    itemModuleButton:AddAnchor("TOPRIGHT", itemModuleInfo, -10, 7)
    itemModuleButton:SetStyle("list")
    function itemModuleButton:OnClick()
      ShowTradegoodRecipe(dialog.itemType)
    end
    itemModuleButton:SetHandler("OnClick", itemModuleButton.OnClick)
    function itemModuleButton:OnEnter()
      SetTooltip(GetCommonText("tradegood_produce_info_tip"), itemModuleButton)
    end
    itemModuleButton:SetHandler("OnEnter", itemModuleButton.OnEnter)
    local priceInfo = W_MODULE:Create("priceInfo", dialog, W_MODULE.TYPES.HEADER_TABLE_C, {
      title = GetCommonText("price_info")
    })
    dialog:RegisterStack(priceInfo)
    local costBox = dialog:RegisterStack(W_MODULE:Create("costBox", dialog, W_MODULE.TYPES.VALUE_BOX, {
      [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
      [W_MODULE.ATTRIBUTE.VALUE] = 0
    }))
    function dialog:Init(itemType, refund)
      local guideStr = GetCommonText("supply_ratio_range")
      local data = X2Store:GetSpecialtyBuyRatioRangeTooltip()
      for i = 1, #data do
        local value = ""
        if tonumber(data[i].min) == tonumber(data[i].max) then
          value = string.format("%d%%", math.floor(tonumber(data[i].min) / 10))
        else
          value = string.format("%d~%d%%", math.floor(tonumber(data[i].min) / 10), math.floor(tonumber(data[i].max) / 10))
        end
        guideStr = F_TEXT.SetEnterString(guideStr, F_TEXT.SetColonFormat(data[i].name, value))
      end
      if itemType == nil then
        return
      end
      dialog.itemType = itemType
      local itemInfo = X2Item:GetItemInfoByType(itemType)
      local skillInfo = X2Store:GetBackPackBuySkillSpent(itemInfo.backpackType)
      local basePrice = 0
      local finalPrice = 0
      local supplyText = ""
      local supplyIconPath = ""
      local calcTotal = 100
      local eventTotal = 100
      local confirmContent = X2Store:GetSpecialtyBuyConfirmContent(itemType)
      if confirmContent ~= nil then
        if confirmContent.basePrice ~= nil then
          basePrice = confirmContent.basePrice
          finalPrice = confirmContent.finalPrice
        end
        if confirmContent.supply ~= nil then
          supplyText = string.format("%s(%d%%)", confirmContent.supply.label, confirmContent.supply.priceIndex / 10)
          supplyIconPath = confirmContent.supply.iconPath
          if string.sub(confirmContent.supply.iconPath, 1, 6) == "\\Game\\" then
            supplyIconPath = string.sub(confirmContent.supply.iconPath, 7, -1)
          end
          supplyIconPath = F_TEXT.Replace(supplyIconPath, "\\", "/")
        end
        guideStr = F_TEXT.SetEnterString(guideStr, "")
        if confirmContent.events ~= nil then
          for i = 1, #confirmContent.events do
            eventTotal = eventTotal * confirmContent.events[i] / 1000
          end
          calcTotal = eventTotal * confirmContent.supply.priceIndex / 1000
          guideStr = F_TEXT.SetEnterString(guideStr, string.format([[
%s
- %s]], GetCommonText("additional_calc_list"), GetCommonText("event")))
        else
          eventTotal = 0
          calcTotal = confirmContent.supply.priceIndex / 10
          guideStr = F_TEXT.SetEnterString(guideStr, string.format([[
%s
- %s]], GetCommonText("additional_calc_list"), GetCommonText("additional_calc_none")))
        end
      end
      itemModuleInfo:SetData({
        titleInfo = {
          title = GetCommonText("tradegood_to_buy")
        },
        itemIconInfo = {
          itemInfo = X2Item:GetItemInfoByType(itemType),
          stack = 1
        }
      })
      priceInfo:AddOrUpdateRow("defaultPrice", {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("default_price")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, basePrice)
        }
      })
      priceInfo:AddOrUpdateRow("supplyApply", {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("supply_apply")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
            local supplyPrice = rowFrame:CreateChildWidget("label", valueWidgetName, 0, true)
            supplyPrice:SetExtent(160, FONT_SIZE.MIDDLE)
            supplyPrice.style:SetAlign(ALIGN_RIGHT)
            supplyPrice.style:SetFontSize(FONT_SIZE.MIDDLE)
            supplyPrice.style:SetColorByKey("default")
            supplyPrice:SetText(supplyText)
            local supplyIcon = rowFrame:CreateDrawable(supplyIconPath, confirmContent.supply.iconCoord, "overlay")
            supplyIcon:AddAnchor("RIGHT", supplyPrice, -supplyPrice.style:GetTextWidth(supplyText) - 5, 0)
            supplyIcon:Show(true)
            supplyPrice.icon = supplyIcon
            return supplyPrice
          end,
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(supplyPrice)
            supplyPrice:SetText(supplyText)
            supplyPrice.icon:SetTextureInfo(confirmContent.supply.iconCoord)
          end
        }
      })
      if not priceInfo:IsRow("lineRow") then
        priceInfo:AddRow("lineRow", {
          [W_MODULE.ATTRIBUTE.LINE_ROW] = true
        })
      end
      priceInfo:AddOrUpdateRow("applyTotal", {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("apply_total")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, finalPrice)
        }
      })
      costBox:SetData({
        [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
        [W_MODULE.ATTRIBUTE.VALUE] = tostring(skillInfo.consumeLp)
      })
      dialog:ApplyAutoHeightByStack()
    end
    function dialog:OkProc()
      X2Store:BuyBackPackGoods(dialog.itemType)
    end
    local events = {
      BUY_SPECIALTY_CONTENT_INFO = function(list)
        if dialog:IsVisible() == false then
          return
        end
        dialog:Init(list[1].item.itemType, list[1].refund)
      end,
      INTERACTION_END = function()
        if buyTradegoodWndId ~= nil then
          X2DialogManager:OnCancel(buyTradegoodWndId)
        end
      end
    }
    dialog:SetHandler("OnEvent", function(this, event, ...)
      events[event](...)
    end)
    RegistUIEvent(dialog, events)
  end
  buyTradegoodWndId = X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
  X2Store:ListBackPackGoods(0, "")
end
ADDON:RegisterContentTriggerFunc(UIC_SPECIALTY_BUY, ToggleBuyTradegoodInfo)
