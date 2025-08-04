function SetViewOfAwakenWindow(tabWindow)
  CreateEnchantTabTitle(tabWindow, GetUIText(COMMON_TEXT, "awaken"))
  local deco = tabWindow:CreateDrawable(TEXTURE_PATH.AWAKEN_ENCHANT, "effect", "background")
  deco:AddAnchor("TOP", tabWindow, 0, 40)
  local slotTargetItem = CreateTargetSlot(tabWindow, GetCommonText("socket_enchant_equipment"))
  slotTargetItem:AddAnchor("RIGHT", deco, "LEFT", 47, 10)
  tabWindow.slotTargetItem = slotTargetItem
  local slotEnchantItem = CreateItemEnchantDefaultSlot("slotEnchantItem", tabWindow, GetCommonText("awaken_scroll"), "blue_green")
  slotEnchantItem:AddAnchor("LEFT", deco, "RIGHT", -47, 10)
  tabWindow.slotEnchantItem = slotEnchantItem
  local scrollCountLabel = slotEnchantItem:CreateChildWidget("label", "scrollCountLabel", 0, true)
  scrollCountLabel:SetAutoResize(true)
  scrollCountLabel:SetHeight(FONT_SIZE.LARGE)
  scrollCountLabel:SetText(F_TEXT.SetSlashFormat(0, 0))
  scrollCountLabel:AddAnchor("TOP", slotEnchantItem.slotLabel, "BOTTOM", 0, 5)
  scrollCountLabel.style:SetFontSize(FONT_SIZE.LARGE)
  scrollCountLabel.style:SetColorByKey("blue_green")
  slotEnchantItem.scrollCountLabel = scrollCountLabel
  local bg = tabWindow:CreateDrawable(TEXTURE_PATH.AWAKEN_ENCHANT, "socket_blue_green", "background")
  bg:AddAnchor("CENTER", slotEnchantItem, -9, -5)
  slotEnchantItem.bg = bg
  local CreateAwakenItemList = function(tabWindow)
    local awakenListFrame = W_MODULE:Create("awakenListFrame", tabWindow, W_MODULE.TYPES.TITLE_BOX, {
      title = GetCommonText("item_change_mapping_select_label")
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_2,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 470,
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        MARGIN.WINDOW_SIDE,
        0,
        MARGIN.WINDOW_SIDE,
        0
      }
    })
    awakenListFrame:AddAnchor("TOP", tabWindow, 0, 172)
    tabWindow.awakenListFrame = awakenListFrame
    local awakenList = awakenListFrame:CreateChildWidget("emptywidget", "awakenList", 0, false)
    awakenList:SetExtent(470, 90)
    tabWindow.awakenList = awakenList
    tabWindow.awakenItemSlots = {}
    for i = 1, 7 do
      local itemSlot = CreateIconButton(string.format("slot[%d]", i), tabWindow)
      itemSlot:AddAnchor("TOP", awakenList, 0, 10)
      itemSlot:Show(false)
      tabWindow.awakenItemSlots[i] = itemSlot
    end
    local radioData = {}
    for i = 1, #tabWindow.awakenItemSlots do
      local item = {text = "", value = i}
      table.insert(radioData, item)
    end
    local radioButtons = CreateRadioGroup("radioButton", awakenList, "horizen")
    radioButtons:SetGapWidth(42)
    radioButtons:SetData(radioData)
    local offSetX = tabWindow.awakenItemSlots[1]:GetWidth() / 2 - radioButtons.items[1]:GetWidth() / 2 + 2
    radioButtons:AddAnchor("TOPLEFT", tabWindow.awakenItemSlots[1], "BOTTOMLEFT", offSetX, 5)
    radioButtons:Show(false)
    tabWindow.radioButtons = radioButtons
    awakenListFrame:AddBody(awakenList)
  end
  local CreateSuccessInfo = function(tabWindow)
    local successHeaderTable = W_MODULE:Create("successHeaderTable", tabWindow, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large",
      valueAnchor = "RIGHT"
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 295
    })
    successHeaderTable:AddRow("successRate", {
      title = {
        string = GetCommonText("success_rate")
      },
      value = {string = ""}
    })
    successHeaderTable:AddRow("bonusRate", {
      title = {
        string = GetCommonText("bonus_rate")
      },
      value = {string = ""}
    })
    successHeaderTable:AddAnchor("TOPLEFT", tabWindow.awakenListFrame, "BOTTOMLEFT", 0, 0)
    tabWindow.successHeaderTable = successHeaderTable
    local disableResultFrame = W_MODULE:Create("disableResultFrame", tabWindow, W_MODULE.TYPES.TITLE_BOX, {
      title = GetCommonText("enchant_disable_possibility")
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_3,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 175,
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        MARGIN.WINDOW_SIDE,
        2,
        MARGIN.WINDOW_SIDE,
        7
      }
    })
    disableResultFrame:AddAnchor("TOPLEFT", successHeaderTable, "TOPRIGHT", 0, 0)
    local disableWidget = disableResultFrame:CreateChildWidget("emptywidget", "disableWidget", 0, false)
    local disableResult = disableResultFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_o", "background")
    disableResult:AddAnchor("CENTER", disableWidget, "CENTER", 0, 0)
    tabWindow.disableResult = disableResult
    disableWidget:SetExtent(175, disableResult:GetHeight())
    disableResultFrame:AddBody(disableWidget)
    function disableResult:SetDisableResult(flag)
      local key = "common_x"
      local colorKey = "blue"
      if flag then
        key = "common_o"
        colorKey = "red"
      end
      disableResult:SetTextureInfo(key, colorKey)
    end
  end
  local CreateDetailInfo = function(tabWindow)
    local detailInfo = W_MODULE:Create("detailInfo", tabWindow, W_MODULE.TYPES.HEADER_TABLE_B, {
      title = GetCommonText("changes")
    }, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large",
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 470,
      [W_MODULE.ATTRIBUTE.CONTENT_HEIGHT] = 100,
      [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true
    })
    detailInfo:AddAnchor("TOPLEFT", tabWindow.successHeaderTable, "BOTTOMLEFT", 0, 0)
    detailInfo:AddRow("score", {
      title = {
        string = GetCommonText("gear_score")
      },
      value = {
        string = "990 \226\150\182 999",
        colorKey = "blue"
      }
    })
    detailInfo:AddRow("grade", {
      title = {
        string = GetCommonText("grade_info")
      },
      value = {
        string = "\236\157\188\235\176\152 \226\150\182 \234\179\160\234\184\137",
        colorKey = "blue"
      }
    })
    detailInfo:AddRow("scaled", {
      title = {
        string = GetCommonText("item_scale")
      },
      value = {string = "-", colorKey = "blue"}
    })
    detailInfo:AddRow("attr", {
      title = {
        string = GetCommonText("evolving_effect")
      },
      value = {
        string = GetCommonText("awaken_attribute_info_nonselective"),
        colorKey = "default"
      }
    })
    tabWindow.detailInfo = detailInfo
  end
  local CreteCostInfo = function(tabWindow)
    local valueBox = W_MODULE:Create("valueBox", tabWindow, W_MODULE.TYPES.VALUE_BOX, {
      [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
      [W_MODULE.ATTRIBUTE.VALUE] = 0
    })
    valueBox:AddAnchor("TOP", tabWindow.detailInfo, "BOTTOM", 0, 10)
    tabWindow.valueBox = valueBox
  end
  local CreteWarningInfo = function(tabWindow)
    local warningText = tabWindow:CreateChildWidget("label", "warningText", 0, true)
    warningText:SetAutoResize(true)
    warningText:SetHeight(FONT_SIZE.MIDDLE)
    warningText:SetText(GetCommonText("awaken_result_warning"))
    warningText:AddAnchor("TOP", tabWindow.valueBox, "BOTTOM", 0, 5)
    warningText.style:SetAlign(ALIGN_LEFT)
    warningText.style:SetColorByKey("red")
    warningText:Show(false)
    tabWindow.warningText = warningText
    local warningInfo = W_MODULE:Create("warningInfo", tabWindow, W_MODULE.TYPES.TEXTBOX)
    warningInfo:AddAnchor("TOP", warningText, "BOTTOM", 0, 5)
    tabWindow.warningInfo = warningInfo
  end
  CreateAwakenItemList(tabWindow)
  CreateSuccessInfo(tabWindow)
  CreateDetailInfo(tabWindow)
  CreteCostInfo(tabWindow)
  CreteWarningInfo(tabWindow)
end
