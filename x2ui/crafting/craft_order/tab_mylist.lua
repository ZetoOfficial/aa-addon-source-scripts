local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local CreateHowToWnd = function(id, parent)
  local window = parent:CreateChildWidget("emptywidget", id, 0, true)
  window:SetExtent(320, 545)
  local howToInfo = W_MODULE:Create("howToInfo", window, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("how_to_post_craft_order")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = window:GetWidth()
  })
  howToInfo:AddAnchor("TOP", window, 0, 0)
  howToInfo:SetHeight(window:GetHeight())
  local key = X2Hotkey:GetBinding("toggle_craft_book", 1)
  if key ~= "" then
    key = GetCommonText("hotkey_to_toggle_craft_order", string.upper(key))
  end
  local widgetInfo = {
    {
      name = "step1Title",
      type = "label",
      fontSize = FONT_SIZE.LARGE,
      fontColor = "middle_title",
      text = GetCommonText("how_to_post_craft_order_title_1"),
      offset = 0,
      widget = nil
    },
    {
      name = "step1Desc",
      type = "textbox",
      fontSize = FONT_SIZE.MIDDLE,
      fontColor = "default",
      text = GetCommonText("how_to_post_craft_order_desc_1", key),
      offset = 5,
      widget = nil
    },
    {
      name = "step2Title",
      type = "label",
      fontSize = FONT_SIZE.LARGE,
      fontColor = "middle_title",
      text = GetCommonText("how_to_post_craft_order_title_2"),
      offset = 40,
      widget = nil
    },
    {
      name = "step2Desc",
      type = "textbox",
      fontSize = FONT_SIZE.MIDDLE,
      fontColor = "default",
      text = GetCommonText("how_to_post_craft_order_desc_2"),
      offset = 5,
      widget = nil
    },
    {
      name = "step3Title",
      type = "label",
      fontSize = FONT_SIZE.LARGE,
      fontColor = "middle_title",
      text = GetCommonText("how_to_post_craft_order_title_2"),
      offset = 40,
      widget = nil
    },
    {
      name = "step3Desc",
      type = "textbox",
      fontSize = FONT_SIZE.MIDDLE,
      fontColor = "default",
      text = GetCommonText("how_to_post_craft_order_desc_3"),
      offset = 5,
      widget = nil
    },
    {
      name = "warning",
      type = "textbox",
      fontSize = FONT_SIZE.MIDDLE,
      fontColor = "red",
      text = GetCommonText("how_to_post_craft_order_warning"),
      offset = 40,
      widget = nil
    }
  }
  local infoTotalHeight = 0
  for i = 1, #widgetInfo do
    local info = widgetInfo[i]
    info.widget = window:CreateChildWidget(info.type, info.name, 0, true)
    info.widget:SetExtent(324, info.fontSize)
    info.widget:SetAutoResize(true)
    info.widget.style:SetFontSize(info.fontSize)
    info.widget.style:SetColorByKey(info.fontColor)
    info.widget:SetText(info.text)
    infoTotalHeight = infoTotalHeight + info.widget:GetHeight() + info.offset
  end
  widgetInfo[1].offset = (500 - infoTotalHeight) / 2
  for i = 1, #widgetInfo do
    local info = widgetInfo[i]
    howToInfo:AddBody(info.widget, false, {
      {
        myAnchor = "TOP",
        targetAnchor = "BOTTOM",
        x = 0,
        y = info.offset
      }
    })
  end
  local closeBtn = howToInfo:CreateChildWidget("button", "closeBtn", 0, true)
  closeBtn:SetStyle("text_default")
  closeBtn:SetText(GetCommonText("how_to_post_craft_order_desc"))
  closeBtn:AddAnchor("BOTTOM", howToInfo, 0, -2)
  function closeBtn:OnClick()
    X2Craft:EnterCraftOrderMode()
  end
  closeBtn:SetHandler("OnClick", closeBtn.OnClick)
  return window
end
local CreateLeftFrame = function(id, parent)
  local window = parent:CreateChildWidget("emptywidget", id, 0, true)
  window:SetExtent(320, 545)
  local itemFrame = W_MODULE:Create("itemFrame", window, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("craft_order_item")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = window:GetWidth()
  })
  itemFrame:AddAnchor("TOP", window, 0, 0)
  local itemIcon = W_MODULE:Create("itemIcon", itemFrame, W_MODULE.TYPES.ICON_VERTICAL, nil, {
    [W_MODULE.ATTRIBUTE.USE_NAME_BG] = false
  })
  itemFrame:AddBody(itemIcon)
  local condFrame = W_MODULE:Create("condFrame", window, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("craft_order_condition")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = window:GetWidth()
  })
  condFrame:AddAnchor("TOP", itemFrame, "BOTTOM", 0, 0)
  local conditionInfo = W_MODULE:Create("conditionInfo", condFrame, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = window:GetWidth() - 40,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4599976659396224614,
    valueAnchor = "RIGHT"
  })
  local rowInfo = {
    {
      key = "actabiltiy",
      body = {
        title = {
          string = GetUIText(COMMON_TEXT, "actability")
        },
        value = {string = "-"}
      }
    },
    {
      key = "count",
      body = {
        title = {
          string = GetCommonText("the_number_of")
        },
        value = {string = "-"}
      }
    },
    {
      key = "duration",
      body = {
        title = {
          string = GetUIText(TOOLTIP_TEXT, "hour")
        },
        value = {string = "-"}
      }
    }
  }
  for i = 1, #rowInfo do
    conditionInfo:AddRow(rowInfo[i].key, rowInfo[i].body)
  end
  condFrame:AddBody(conditionInfo, true)
  local feeFrame = W_MODULE:Create("feeFrame", window, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("craft_order_fee")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = window:GetWidth()
  })
  feeFrame:AddAnchor("TOP", condFrame, "BOTTOM", 0, 0)
  local feeValue, curFeeValue
  local feeInfo = W_MODULE:Create("feeInfo", feeFrame, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = window:GetWidth() - 40,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4600877379321698714,
    valueAnchor = "RIGHT"
  })
  local feeRowInfo = {
    {
      key = "recently",
      body = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("craft_order_fee_recently")
        },
        [W_MODULE.ATTRIBUTE.USE_ONLY_ONE_ITEM] = W_MODULE.ATTRIBUTE.TITLE
      }
    },
    {
      key = "lowest",
      body = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("lowest")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0)
        }
      }
    },
    {
      key = "highest",
      body = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("highest")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0)
        }
      }
    },
    {
      key = "lineRow",
      body = {
        [W_MODULE.ATTRIBUTE.LINE_ROW] = true
      }
    },
    {
      key = "register",
      body = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("craft_order_fee_register")
        },
        [W_MODULE.ATTRIBUTE.USE_ONLY_ONE_ITEM] = W_MODULE.ATTRIBUTE.TITLE
      }
    },
    {
      key = "minimum",
      body = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("craft_order_fee_minimum")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0)
        }
      }
    },
    {
      key = "feeLabel",
      body = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("unit_price")
        },
        [W_MODULE.ATTRIBUTE.USE_ONLY_ONE_ITEM] = W_MODULE.ATTRIBUTE.TITLE
      }
    },
    {
      key = "feeValue",
      body = {
        [W_MODULE.ATTRIBUTE.TITLE] = {string = ""},
        [W_MODULE.ATTRIBUTE.VALUE] = {
          [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
            feeValue = W_MONEY.CreateMoneyEditsWindow("feeValue", rowFrame)
            feeValue:SetWidth(175)
            feeValue:AddAnchor("RIGHT", rowFrame, 0, 0)
            curFeeValue = rowFrame:CreateChildWidget("textbox", "curFeeValue", 0, true)
            curFeeValue:SetWidth(rowFrame:GetWidth())
            curFeeValue:SetAutoResize(true)
            curFeeValue.style:SetColorByKey("default")
            curFeeValue.style:SetAlign(ALIGN_RIGHT)
            curFeeValue:AddAnchor("RIGHT", rowFrame, 0, 0)
            return feeValue
          end
        }
      }
    },
    {
      key = "totalLabel",
      body = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("bundle_price")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0)
        }
      }
    }
  }
  for i = 1, #feeRowInfo do
    feeInfo:AddRow(feeRowInfo[i].key, feeRowInfo[i].body)
  end
  feeFrame:AddBody(feeInfo, true)
  feeFrame:SetHeight(305)
  local postBtn = window:CreateChildWidget("button", "postBtn", 0, true)
  postBtn:SetText(GetUIText(AUCTION_TEXT, "putup_item"))
  postBtn:AddAnchor("BOTTOM", window, 0, -2)
  postBtn:SetStyle("text_default")
  postBtn:Enable(false)
  local function PostBtnFunc()
    X2Craft:PostCraftOrder(feeValue:GetAmountStr())
  end
  ButtonOnClickHandler(postBtn, PostBtnFunc)
  local backBtn = window:CreateChildWidget("button", "backBtn", 0, true)
  backBtn:AddAnchor("BOTTOMLEFT", window, 5, 0)
  backBtn:SetStyle("common_back")
  backBtn:Enable(true)
  local function BackBtnFunc()
    X2Craft:LeaveCraftOrderMode()
    parent:ShowHowToFrame()
  end
  ButtonOnClickHandler(backBtn, BackBtnFunc)
  local function UpdateCondition(key, value)
    conditionInfo:UpdateRow(key, {
      value = {string = value}
    })
  end
  local function UpdateFee(key, value)
    feeInfo:UpdateRow(key, {
      value = {string = value}
    })
  end
  function window:Init()
    window.craftCount = 0
    window.minFee = "0"
    window.maxFee = "0"
    itemIcon:SetData({itemInfo = nil, emptyIconString = ""})
    UpdateCondition("actabiltiy", "-")
    UpdateCondition("count", "-")
    UpdateCondition("duration", "-")
    UpdateFee("lowest", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0))
    UpdateFee("highest", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0))
    UpdateFee("minimum", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0))
    feeValue:SetAmountStr(0)
    feeValue:Enable(false, true)
    feeValue:Show(true)
    curFeeValue:SetText("-")
    curFeeValue:Show(false)
    UpdateCondition("totalLabel", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0))
    postBtn:Enable(false)
  end
  function window:SetInfo(info)
    if info == nil then
      if X2Craft:IsCraftOrderMode() then
        window:Init()
      end
      return
    end
    local craftType = info.craftType
    local count = info.craftCount
    local grade = info.craftGrade
    window.craftCount = count
    local baseInfo = X2Craft:GetCraftBaseInfo(craftType)
    local productInfo = X2Craft:GetCraftProductInfo(craftType)
    local pInfo = productInfo[1]
    if pInfo ~= nil then
      local pItemInfo = X2Item:GetItemInfoByType(pInfo.itemType, grade)
      itemIcon:SetData({
        itemInfo = pItemInfo,
        stack = pInfo.amount
      })
      feeValue:Enable(true, true)
    else
      feeValue:Enable(false, true)
    end
    if baseInfo.required_actability_type ~= nil then
      UpdateCondition("actabiltiy", string.format("%s |,%d;", baseInfo.required_actability_name, baseInfo.required_actability_point))
    else
      UpdateCondition("actabiltiy", "-")
    end
    UpdateCondition("count", tostring(count))
    condFrame:Refresh()
    UpdateFee("lowest", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0))
    UpdateFee("highest", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0))
    if info.fee == nil then
      UpdateCondition("duration", GetCommonText("craft_order_48hour"))
      local limit = feeValue:GetSystemCurrencyAmountLimit()
      feeValue:SetAmountStr(0)
      feeValue:SetCurrencyAmountLimit(X2Util:DivideNumberString(limit, tostring(count)))
      feeValue:Show(true)
      curFeeValue:Show(false)
      UpdateFee("totalLabel", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, 0))
    else
      local leftTimeStr, timeWarning = CheckLeftTime(info.remainTime)
      UpdateCondition("duration", leftTimeStr)
      curFeeValue:SetText(F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, X2Util:DivideNumberString(info.fee, tostring(count))))
      curFeeValue:Show(true)
      feeValue:Show(false)
      UpdateFee("totalLabel", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, info.fee))
    end
    if pInfo ~= nil then
      X2Craft:RequestCraftOrderFee(craftType)
    end
    local minimum = X2Craft:GetMinCraftOrderFee(craftType)
    UpdateFee("minimum", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, minimum))
    postBtn:Enable(false)
  end
  function feeValue.MoneyEditProc()
    UpdateFee("totalLabel", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, F_CALC.MulNum(feeValue:GetAmountStr(), tostring(window.craftCount))))
    postBtn:Enable(X2Util:StrNumericComp(feeValue:GetAmountStr(), tostring(window.defaultFee)) >= 0)
  end
  local SetCraftOrderItemSlot = function()
    if X2Cursor:GetCursorPickedBagItemIndex() ~= 0 then
      X2Craft:SetCraftOrderItemSlotFromPick()
    end
  end
  local function ClearCraftOrderItemSlot()
    if itemIcon.itemIcon:GetInfo() ~= nil then
      X2Craft:ClearCraftOrderItemSlot()
    end
  end
  ButtonOnClickHandler(itemIcon.itemIcon, SetCraftOrderItemSlot, ClearCraftOrderItemSlot)
  local events = {
    UPDATE_CRAFT_ORDER_ITEM_FEE = function(info)
      if info.minFee ~= nil then
        window.minFee = info.minFee
      else
        window.minFee = "0"
      end
      UpdateFee("lowest", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, window.minFee))
      if info.maxFee ~= nil then
        window.maxFee = info.maxFee
      else
        window.maxFee = "0"
      end
      UpdateFee("highest", F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, window.maxFee))
      if feeValue:IsVisible() then
        window.defaultFee = info.defaultFee
        if X2Util:StrNumericComp(window.maxFee, window.defaultFee) > 0 then
          feeValue:SetAmountStr(window.maxFee)
        else
          feeValue:SetAmountStr(info.defaultFee)
        end
      end
    end,
    POST_CRAFT_ORDER = function(result)
      if result then
        window:Init()
        X2Craft:LeaveCraftOrderMode()
      end
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
local CreateRightFrame = function(id, parent)
  local window = parent:CreateChildWidget("emptywidget", id, 0, true)
  window:SetExtent(435, 545)
  local harvestInfo = W_MODULE:Create("harvestInfo", window, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("craft_order_list", "0", "5")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = window:GetWidth(),
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      10,
      0,
      10,
      15
    }
  })
  harvestInfo:AddAnchor("TOP", window, 0, 0)
  harvestInfo:AddAnchor("BOTTOM", window, 0, 0)
  local refreshBtn = window:CreateChildWidget("button", "refreshBtn", 0, true)
  refreshBtn:AddAnchor("TOPRIGHT", window, "TOPRIGHT", 0, 0)
  refreshBtn:Show(true)
  ApplyButtonSkin(refreshBtn, BUTTON_STYLE.RESET_BIG)
  local DataSetFunc = function(subItem, info)
    local emptyLabel = subItem.emptyLabel
    local item = subItem.item
    local itemName = subItem.itemName
    local findBtn = subItem.findBtn
    local cancelBtn = subItem.cancelBtn
    local detailBtn = subItem.detailBtn
    local completeBtn = subItem.completeBtn
    local orderInfo = subItem.orderInfo
    if info and info ~= "" then
      emptyLabel:Show(false)
      findBtn:Show(false)
      cancelBtn:Show(true)
      detailBtn:Show(true)
      completeBtn:Show(true)
      orderInfo:Show(true)
      item:Show(true)
      itemName:Show(true)
      subItem.entryId = info.entryId
      local craftType = info.craftType
      local count = info.craftCount
      local grade = info.craftGrade
      local remainTime = info.remainTime
      local fee = info.fee
      local baseInfo = X2Craft:GetCraftBaseInfo(craftType)
      local productInfo = X2Craft:GetCraftProductInfo(craftType)
      local materialInfo = X2Craft:GetCraftMaterialInfo(craftType)
      local pInfo = productInfo[1]
      local pItemInfo = X2Item:GetItemInfoByType(pInfo.itemType, grade)
      item:SetInfo(pItemInfo)
      item:SetStack(pInfo.amount)
      F_COLOR.ApplyTextColor(itemName, F_COLOR.Hex2Dec(pItemInfo.gradeColor))
      itemName:SetText(pInfo.item_name)
      subItem.itemInfo = pItemInfo
      subItem.productInfo = pInfo
      subItem.itemCount = count
      subItem.info = info
      local leftTimeStr, timeWarning = CheckLeftTime(remainTime)
      local colorKey = "default"
      if timeWarning then
        colorKey = "red"
      end
      orderInfo:UpdateRow("count", {
        value = {
          string = tostring(count)
        }
      })
      orderInfo:UpdateRow("left_time", {
        value = {string = leftTimeStr, colorKey = colorKey}
      })
      orderInfo:UpdateRow("fee", {
        value = {
          string = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, fee)
        }
      })
    else
      subItem.entryId = nil
      emptyLabel:Show(true)
      findBtn:Show(true)
      cancelBtn:Show(false)
      detailBtn:Show(false)
      completeBtn:Show(false)
      orderInfo:Show(false)
      item:Show(false)
      itemName:Show(false)
    end
  end
  local function LayoutSetFunc(subItem, row, listCtrl)
    local offset = 10
    local detailBtn = subItem:CreateChildWidget("button", "detailBtn", 0, true)
    detailBtn:AddAnchor("BOTTOMRIGHT", subItem, "BOTTOMRIGHT", -4, -8)
    detailBtn:SetStyle("button_search")
    local completeBtn = subItem:CreateChildWidget("button", "completeBtn", 0, true)
    completeBtn:AddAnchor("BOTTOMRIGHT", detailBtn, "TOPRIGHT", 0, 0)
    completeBtn:SetStyle("button_complete")
    local cancelBtn = subItem:CreateChildWidget("button", "cancelBtn", 0, true)
    cancelBtn:AddAnchor("BOTTOM", completeBtn, "TOP", 0, -2)
    cancelBtn:SetStyle("reject_x")
    local function CancelBtnFunc()
      local function DialogHandler(wnd, infoTable)
        wnd:SetTitle(GetUIText(COMMON_TEXT, "cancel_craft_order"))
        local itemData = {
          itemInfo = subItem.itemInfo,
          stack = subItem.productInfo.amount
        }
        wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
        local textData = {
          type = "default",
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "craft_order_count_msg", tostring(subItem.itemCount))
        }
        wnd:RegisterStack(W_MODULE:Create("period", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        function wnd:OkProc()
          X2Craft:CancelCraftOrder(subItem.entryId)
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, GetCraftOrderBoard():GetId())
    end
    ButtonOnClickHandler(cancelBtn, CancelBtnFunc)
    local function DetailBtnFunc()
      parent:UpdatePostFrame(subItem.info)
    end
    ButtonOnClickHandler(detailBtn, DetailBtnFunc)
    local function CompleteBtnFunc()
      local function DialogHandler(wnd)
        local info = X2Craft:GetMyCraftOrderInstantEntry(subItem.entryId)
        wnd:SetTitle(GetUIText(COMMON_TEXT, "craft_order_instant"))
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "craft_order_instant_dlg_desc")
        }
        wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        local itemData = {
          itemInfo = info.itemInfo,
          stack = {
            info.couponMyCnt,
            info.couponReqCnt
          }
        }
        wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
        local costData = {
          [W_MODULE.ATTRIBUTE.TYPE] = "craft_order_instant_additional_fee",
          [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
          [W_MODULE.ATTRIBUTE.VALUE] = tostring(info.additionalFee)
        }
        wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, costData))
        local textData = {
          type = "warning",
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "craft_order_instant_dlg_tip")
        }
        wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        function wnd:OkProc()
          X2Craft:ProcessCraftOrderInstant(subItem.entryId)
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, GetCraftOrderBoard():GetId())
    end
    ButtonOnClickHandler(completeBtn, CompleteBtnFunc)
    function cancelBtn:OnEnter()
      SetTooltip(GetCommonText("cancel_craft_order_tooltip"), self)
    end
    cancelBtn:SetHandler("OnEnter", cancelBtn.OnEnter)
    function detailBtn:OnEnter()
      SetTooltip(GetCommonText("show_craft_order"), self)
    end
    detailBtn:SetHandler("OnEnter", detailBtn.OnEnter)
    function completeBtn:OnEnter()
      SetTooltip(GetCommonText("craft_order_instant_btn_tooltip"), self)
    end
    completeBtn:SetHandler("OnEnter", completeBtn.OnEnter)
    local maxWidth = subItem:GetWidth() - offset * 2 - detailBtn:GetWidth()
    local item = CreateIconButton("item", subItem)
    item:AddAnchor("TOPLEFT", subItem, offset, 7)
    subItem.item = item
    local itemName = subItem:CreateChildWidget("textbox", "itemName", 0, true)
    itemName:SetExtent(maxWidth - item:GetWidth(), item:GetHeight())
    itemName:SetAutoResize(false)
    itemName:SetAutoWordwrap(true)
    itemName:AddAnchor("LEFT", item, "RIGHT", 5, 0)
    itemName.style:SetAlign(ALIGN_LEFT)
    itemName.style:SetColorByKey("default")
    local orderInfo = W_MODULE:Create("orderInfo", subItem, W_MODULE.TYPES.HEADER_TABLE_BASE, {
      width = maxWidth - 10,
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4602678819172646912,
      valueAnchor = "RIGHT"
    })
    subItem.orderInfo = orderInfo
    local rowInfo = {
      {
        key = "count",
        body = {
          title = {
            string = GetCommonText("craft_order_count")
          },
          value = {string = "-"}
        }
      },
      {
        key = "left_time",
        body = {
          title = {
            string = GetUIText(TOOLTIP_TEXT, "left_time")
          },
          value = {string = "-"}
        }
      },
      {
        key = "fee",
        body = {
          title = {
            string = GetCommonText("craft_order_fee")
          },
          value = {string = "-"}
        }
      }
    }
    for i = 1, #rowInfo do
      orderInfo:AddRow(rowInfo[i].key, rowInfo[i].body)
    end
    orderInfo:AddAnchor("TOPLEFT", item, "BOTTOMLEFT", 0, 10)
    local findBtn = subItem:CreateChildWidget("button", "findBtn", 0, true)
    findBtn:AddAnchor("RIGHT", subItem, -4, 0)
    findBtn:SetStyle("button_request")
    local emptyLabel = subItem:CreateChildWidget("label", "emptyLabel", 0, true)
    emptyLabel:SetExtent(maxWidth, FONT_SIZE.MIDDLE)
    emptyLabel:AddAnchor("LEFT", subItem, offset, 0)
    emptyLabel.style:SetColorByKey("beige")
    emptyLabel:SetText(GetCommonText("possible_to_post_craft_order"))
    local FindBtnFunc = function()
      X2Craft:EnterCraftOrderMode()
    end
    ButtonOnClickHandler(findBtn, FindBtnFunc)
    function findBtn:OnEnter()
      SetTooltip(GetCommonText("find_craft_order_sheet"), self)
    end
    findBtn:SetHandler("OnEnter", findBtn.OnEnter)
  end
  local scrollList = harvestInfo:AddModule("scrollList", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 4,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 127,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = harvestInfo:GetContentWidth() - 25,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = LayoutSetFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = DataSetFunc
      }
    }
  })
  function window:Refresh()
    local entries = X2Craft:GetMyCraftOrderEntry()
    window.cnt = 0
    local tempValue = {}
    for i = 1, math.max(CRAFT_ORDER_ENTRY_PER_CHARACTER, #entries) do
      if entries[i] ~= nil then
        tempValue[i] = entries[i]
        window.cnt = window.cnt + 1
      else
        tempValue[i] = ""
      end
    end
    scrollList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      data = tempValue
    })
    harvestInfo:SetData({
      title = GetCommonText("craft_order_list", tostring(window.cnt), tostring(CRAFT_ORDER_ENTRY_PER_CHARACTER))
    })
  end
  ButtonOnClickHandler(refreshBtn, window.Refresh)
  local events = {
    INSERT_CRAFT_ORDER = function()
      window:Refresh()
    end,
    DELETE_CRAFT_ORDER = function()
      window:Refresh()
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
function CreateCraftOrderMyListTab(window)
  local howToFrame = CreateHowToWnd("howToFrame", window)
  howToFrame:AddAnchor("TOPLEFT", window, 0, 10)
  local leftFrame = CreateLeftFrame("leftFrame", window)
  leftFrame:AddAnchor("TOPLEFT", window, 0, 10)
  local rightFrame = CreateRightFrame("rightFrame", window)
  rightFrame:AddAnchor("TOPRIGHT", window, 0, 10)
  local guide = W_ICON.CreateGuideIconWidget(window)
  guide:AddAnchor("BOTTOMLEFT", window, 6, 0)
  local guideLabel = window:CreateChildWidget("label", "guideLabel", 0, true)
  guideLabel:Show(true)
  guideLabel:SetHeight(FONT_SIZE.MIDDLE)
  guideLabel:AddAnchor("LEFT", guide, "RIGHT", 3, 0)
  guideLabel.style:SetAlign(ALIGN_LEFT)
  guideLabel:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "craft_order_instant_btn_tooltip"))
  guideLabel.style:SetColorByKey("default")
  function guide:OnEnter()
    SetTooltip(GetCommonText("craft_order_instant_tooltip"), self)
  end
  guide:SetHandler("OnEnter", guide.OnEnter)
  function window:OnHide()
    X2Craft:LeaveCraftOrderMode()
  end
  window:SetHandler("OnHide", window.OnHide)
  function window:OnShow()
    leftFrame:Init()
    rightFrame:Refresh()
    howToFrame:Show(rightFrame.cnt == 0)
    leftFrame:Show(rightFrame.cnt ~= 0)
  end
  window:SetHandler("OnShow", window.OnShow)
  function window:ShowHowToFrame()
    howToFrame:Show(true)
    leftFrame:Show(false)
  end
  function window:UpdatePostFrame(info)
    howToFrame:Show(false)
    leftFrame:Show(true)
    leftFrame:SetInfo(info, btnShow)
  end
  local events = {
    UPDATE_CRAFT_ORDER_ITEM_SLOT = function(info)
      window:UpdatePostFrame(info)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
end
