local blueColor = F_COLOR.GetColor("blue")
local GUIDE_ICON_INSET = 10
local LEFT_INSET_INDEX = 1
local TOP_INSET_INDEX = 2
local RIGHT_INSET_INDEX = 3
local BOTTOM_INSET_INDEX = 4
local function CreateWModuleTitleBox(id, window, initData)
  local titleFontSize = FONT_SIZE.LARGE
  local bodyInset = {
    MARGIN.WINDOW_SIDE,
    10,
    MARGIN.WINDOW_SIDE,
    15
  }
  local width = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local contentWidth
  local titleWidth = width - MARGIN.WINDOW_SIDE * 2
  local moduleFrame = window:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetExtent(width, 30)
  local bodyBg = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new", "background")
  bodyBg:SetTextureColor("default")
  bodyBg:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
  bodyBg:AddAnchor("BOTTOMRIGHT", moduleFrame, 0, 0)
  local titleBg = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new_half", "background")
  titleBg:SetTextureColor("default")
  titleBg:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
  local title = moduleFrame:CreateChildWidget("label", "title", 0, false)
  title.style:SetFontSize(titleFontSize)
  title:SetHeight(titleFontSize)
  title.style:SetColorByKey("title")
  title.style:SetEllipsis(true)
  local textByType = {
    caution = GetUIText(COMMON_TEXT, "caution")
  }
  local layoutPresetInfo = {
    [W_MODULE.LAYOUT_PRESET_TYPE.DEFAULT] = {
      bodyBgKey = "type02_new",
      bodyBgColor = "default",
      titleBgKey = "type02_new_half",
      titleBgColor = "default",
      titleInset = {
        MARGIN.WINDOW_SIDE,
        10,
        MARGIN.WINDOW_SIDE,
        7
      }
    },
    [W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1] = {
      bodyBgKey = "common_bg",
      bodyBgColor = "bg_02",
      titleBgKey = "common_bg",
      titleBgColor = "alpha40",
      titleInset = {
        MARGIN.WINDOW_SIDE,
        7,
        MARGIN.WINDOW_SIDE,
        9
      }
    },
    [W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_2] = {
      bodyBgKey = "type02_new",
      bodyBgColor = "peacock",
      titleBgKey = "type02_new_half",
      titleBgColor = "peacock",
      titleInset = {
        MARGIN.WINDOW_SIDE,
        10,
        MARGIN.WINDOW_SIDE,
        7
      }
    },
    [W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_3] = {
      bodyBgKey = "type02_new",
      bodyBgColor = "red",
      titleBgKey = "type02_new_half",
      titleBgColor = "red",
      titleInset = {
        MARGIN.WINDOW_SIDE,
        10,
        MARGIN.WINDOW_SIDE,
        7
      }
    },
    [W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_4] = {
      bodyBgKey = "type02_new",
      bodyBgColor = "blue_3",
      titleBgKey = "type02_new_half",
      titleBgColor = "blue_3",
      titleInset = {
        MARGIN.WINDOW_SIDE,
        10,
        MARGIN.WINDOW_SIDE,
        7
      }
    }
  }
  local titleInset = layoutPresetInfo.default.titleInset
  local function Init(initData)
    local presetInfo = layoutPresetInfo[W_MODULE.LAYOUT_PRESET_TYPE.DEFAULT]
    local attributePresetKey = W_MODULE.ATTRIBUTE.LAYOUT_PRESET
    if initData ~= nil and initData[attributePresetKey] ~= nil and layoutPresetInfo[initData[attributePresetKey]] ~= nil then
      presetInfo = layoutPresetInfo[initData[attributePresetKey]]
    end
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.ALIGN] ~= nil then
      title.style:SetAlign(initData[W_MODULE.ATTRIBUTE.ALIGN])
    end
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] ~= nil then
      width = initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH]
    end
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.FIXED_HEIGHT] ~= nil then
      moduleFrame.fixedHeight = initData[W_MODULE.ATTRIBUTE.FIXED_HEIGHT]
      moduleFrame:SetHeight(moduleFrame.fixedHeight)
    end
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.BODY_INSET] ~= nil then
      bodyInset = initData[W_MODULE.ATTRIBUTE.BODY_INSET]
    end
    contentWidth = width - bodyInset[LEFT_INSET_INDEX] - bodyInset[RIGHT_INSET_INDEX]
    bodyBg:SetTextureInfo(presetInfo.bodyBgKey, presetInfo.bodyBgColor)
    titleBg:SetTextureInfo(presetInfo.titleBgKey, presetInfo.titleBgColor)
    titleBg:SetExtent(width, title:GetHeight() + titleInset[TOP_INSET_INDEX] + titleInset[BOTTOM_INSET_INDEX])
    titleInset = presetInfo.titleInset
    title:AddAnchor("TOPLEFT", titleBg, titleInset[LEFT_INSET_INDEX], titleInset[TOP_INSET_INDEX])
    moduleFrame:SetWidth(width)
  end
  Init(initData)
  local guideIcon
  local function SetGuideIcon(data)
    local IsInvalidData = function(data)
      return data == nil or type(data) ~= "string" or data == ""
    end
    local invalidData = IsInvalidData(data)
    if invalidData and guideIcon == nil then
      return
    end
    if guideIcon == nil then
      guideIcon = W_ICON.CreateGuideIconWidget(moduleFrame)
      guideIcon:AddAnchor("TOPRIGHT", moduleFrame, -GUIDE_ICON_INSET, 7)
      local function OnEnter(self)
        if not IsInvalidData(self.tooltip) then
          SetTooltip(self.tooltip, self)
        end
      end
      guideIcon:SetHandler("OnEnter", OnEnter)
    end
    guideIcon:Show(not invalidData)
    guideIcon.tooltip = data
  end
  local partiallyUpdater = {
    [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = SetGuideIcon
  }
  function moduleFrame:SetDataPartially(key, value)
    if partiallyUpdater[key] == nil then
      return
    end
    partiallyUpdater[key](value)
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    local moduleHeight = titleInset[TOP_INSET_INDEX] + titleFontSize + titleInset[BOTTOM_INSET_INDEX] + bodyInset[TOP_INSET_INDEX] + bodyInset[BOTTOM_INSET_INDEX]
    if data.type ~= nil and textByType[data.type] ~= nil then
      title:SetText(textByType[data.type])
    else
      title:SetText(data.title)
    end
    local useGuide = data[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= nil and data[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= ""
    moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP, data[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP])
    if useGuide then
      titleWidth = width - titleInset[LEFT_INSET_INDEX] - guideIcon:GetWidth() - GUIDE_ICON_INSET * 2
    else
      titleWidth = width - titleInset[LEFT_INSET_INDEX] - titleInset[RIGHT_INSET_INDEX]
    end
    self:SetHeight(moduleFrame.fixedHeight == nil and moduleHeight or moduleFrame.fixedHeight)
    title:SetWidth(titleWidth)
    self:Refresh()
  end
  function moduleFrame:GetContentWidth()
    return contentWidth
  end
  function moduleFrame:GetBodyInset()
    return bodyInset
  end
  moduleFrame.bodies = {}
  local function AnchorBody(body, autoResize, anchorInfo)
    if autoResize ~= false then
      body:SetWidth(contentWidth)
    end
    if anchorInfo ~= nil then
      local target = #moduleFrame.bodies == 1 and title or moduleFrame.bodies[#moduleFrame.bodies - 1]
      for i, v in ipairs(anchorInfo) do
        body:AddAnchor(v.myAnchor, target, v.targetAnchor, v.x, v.y)
      end
    elseif #moduleFrame.bodies == 1 then
      body:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", bodyInset[LEFT_INSET_INDEX] - titleInset[LEFT_INSET_INDEX], titleInset[BOTTOM_INSET_INDEX] + bodyInset[TOP_INSET_INDEX])
    else
      body:AddAnchor("TOP", moduleFrame.bodies[#moduleFrame.bodies - 1], "BOTTOM", 0, MARGIN.WINDOW_SIDE / 2)
    end
    moduleFrame:Refresh()
  end
  function moduleFrame:AddBody(widget, autoResize, anchorInfo)
    moduleFrame.bodies[#moduleFrame.bodies + 1] = widget
    AnchorBody(widget, autoResize, anchorInfo)
  end
  function moduleFrame:ActivateBody(index, on)
    if index > #moduleFrame.bodies then
      return
    end
    if on then
      moduleFrame.bodies[index]:Show(true)
    else
      moduleFrame.bodies[index]:Show(false)
    end
  end
  function moduleFrame:AddModule(id, type, data, initData, autoResize, anchorInfo)
    local module = W_MODULE:Create(id, moduleFrame, type, data, initData)
    if module == nil then
      UIParent:DevLog(string.format("failed add module: %s", id))
      return
    end
    moduleFrame.bodies[#moduleFrame.bodies + 1] = module
    AnchorBody(module, autoResize, anchorInfo)
    return module
  end
  function moduleFrame:AddLine(anchorInfo)
    local lineFrame = moduleFrame:CreateChildWidget("emptywidget", string.format("lineFrame%d", #moduleFrame.bodies), 0, false)
    lineFrame:SetWidth(self:GetContentWidth())
    local line = CreateLine(lineFrame, "TYPE1")
    line:AddAnchor("TOPLEFT", lineFrame, 0, 0)
    line:SetWidth(lineFrame:GetWidth())
    lineFrame:SetHeight(line:GetHeight())
    moduleFrame.bodies[#moduleFrame.bodies + 1] = lineFrame
    AnchorBody(lineFrame, false, anchorInfo)
  end
  function moduleFrame:Refresh(targetIndex)
    if #moduleFrame.bodies == 0 then
      return
    end
    local target = moduleFrame.bodies[#moduleFrame.bodies]
    if targetIndex ~= nil then
      target = moduleFrame.bodies[targetIndex]
    end
    local _, yOffset = F_LAYOUT.GetExtentWidgets(title, target)
    if yOffset == nil then
      return
    end
    local moduleHeight = yOffset + titleInset[TOP_INSET_INDEX] + bodyInset[BOTTOM_INSET_INDEX]
    self:SetHeight(moduleFrame.fixedHeight == nil and moduleHeight or moduleFrame.fixedHeight)
  end
  return moduleFrame
end
local function CreateWModuleScrollTitleBox(id, dialog, initData)
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetExtent(dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2, 30)
  if initData == nil then
    initData = {}
  end
  if initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] == nil then
    initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] = moduleFrame:GetWidth()
  else
    moduleFrame:SetWidth(initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH])
  end
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  local scrollFrame = CreateScrollWindow(titleBox, "scrollFrame", 0)
  scrollFrame:SetExtent(titleBox:GetWidth() - 22, initData[W_MODULE.ATTRIBUTE.CONTENT_HEIGHT] == nil and 92 or initData[W_MODULE.ATTRIBUTE.CONTENT_HEIGHT])
  scrollFrame:Show(false)
  local bodyWidget
  if initData[W_MODULE.ATTRIBUTE.BODY_WIDGET] ~= nil then
    bodyWidget = initData[W_MODULE.ATTRIBUTE.BODY_WIDGET]
  else
    bodyWidget = scrollFrame.content:CreateChildWidget("textbox", "bodyWidget", 0, false)
    bodyWidget:SetAutoResize(true)
    bodyWidget:SetExtent(scrollFrame.content:GetWidth(), FONT_SIZE.MIDDLE)
    bodyWidget.style:SetAlign(ALIGN_LEFT)
    bodyWidget.style:SetColorByKey("default")
  end
  bodyWidget:AddAnchor("TOPLEFT", scrollFrame.content, 0, 0)
  local function SetText(data)
    if data == nil then
      return
    end
    bodyWidget:SetText(data)
  end
  local partiallyUpdater = {
    [W_MODULE.ATTRIBUTE.TEXT] = SetText
  }
  function moduleFrame:SetDataPartially(key, value)
    if partiallyUpdater[key] == nil then
      return
    end
    partiallyUpdater[key](value)
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    titleBox:SetData(data.titleInfo)
    if initData[W_MODULE.ATTRIBUTE.BODY_WIDGET] == nil then
      self:SetDataPartially(W_MODULE.ATTRIBUTE.TEXT, data[W_MODULE.ATTRIBUTE.TEXT] or "")
    end
    if not scrollFrame:IsVisible() then
      scrollFrame:Show(true)
    end
    scrollFrame:ResetScroll(bodyWidget:GetHeight())
    local anchorInfo = {
      {
        myAnchor = "TOPLEFT",
        targetAnchor = "BOTTOMLEFT",
        x = -6,
        y = 17
      }
    }
    titleBox:AddBody(scrollFrame, false, anchorInfo)
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  return moduleFrame
end
local function CreateWModuleValueBox(id, window, initData)
  local width = 290
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.WIDTH] ~= nil then
    width = initData[W_MODULE.ATTRIBUTE.WIDTH]
  end
  local moduleFrame = window:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetExtent(width, 24)
  local value = moduleFrame:CreateChildWidget("textbox", "value", 0, false)
  value:SetAutoWordwrap(false)
  value:SetAutoResize(true)
  value:SetHeight(FONT_SIZE.MIDDLE)
  value.style:SetColorByKey("default")
  local titles = {
    cost = GetUIText(STABLER_TEXT, "cost"),
    labor_power = GetUIText(ATTRIBUTE_TEXT, "labor_power"),
    skill_point = GetUIText(LEARNING_TEXT, "point"),
    recovery_skill_point = GetUIText(COMMON_TEXT, "recovery_skill_point"),
    exp = GetUIText(COMMON_TEXT, "exp"),
    guildexp = GetUIText(COMMON_TEXT, "guildexp"),
    fund_in_hand = GetUIText(REPAIR_TEXT, "myMoney"),
    exchange_fee = GetUIText(COMMON_TEXT, "currency_exchange_fee"),
    min_order_fee = GetUIText(COMMON_TEXT, "min_order_fee"),
    craft_order_instant_additional_fee = GetUIText(COMMON_TEXT, "craft_order_instant_additional_fee"),
    living_point = GetUIText(COMMON_TEXT, "living_point"),
    honor_point = GetUIText(COMMON_TEXT, "honor_point"),
    stat_point = GetUIText(COMMON_TEXT, "butler_apply_point"),
    remain_service_point = GetUIText(COMMON_TEXT, "hero_dominion_service_point_remain"),
    housing_trade_tax = GetUIText(COMMON_TEXT, "housing_trade_tax_rate"),
    aa_cash = GetUIText(INGAMESHOP_TEXT, "myCash"),
    bm_mileage = GetUIText(ATTRIBUTE_TEXT, "bmmileage"),
    aa_point = GetUIText(INGAMESHOP_TEXT, "myAAPoint"),
    aa_coin = GetUIText(INGAMESHOP_TEXT, "myAACoin"),
    sell_price = GetUIText(COMMON_TEXT, "sell_price"),
    contribution = GetUIText(MONEY_TEXT, "contribution_point"),
    item_point = ""
  }
  local printIcon = {
    cost = true,
    labor_power = false,
    skill_point = false,
    recovery_skill_point = false,
    exp = false,
    guildexp = false,
    fund_in_hand = true,
    exchange_fee = true,
    min_order_fee = true,
    craft_order_instant_additional_fee = true,
    living_point = true,
    honor_point = true,
    stat_point = false,
    remain_service_point = false,
    housing_trade_tax = true,
    aa_cash = true,
    bm_mileage = true,
    aa_point = true,
    aa_coin = true,
    sell_price = true,
    contribution = true,
    item_point = true
  }
  local GetEnough = function(type, currency, value)
    if type == "cost" or type == "aa_cash" or type == "exchange_fee" or type == "min_order_fee" or type == "housing_trade_tax" or type == "craft_order_instant_additional_fee" then
      return X2Util:HasEnoughCurrency(currency, tostring(value))
    end
    if type == "labor_power" then
      return tonumber(value) <= X2Player:GetTotalLaborPower()
    end
    return true
  end
  local function JustPrintNumber(type)
    if type == nil then
      return false
    end
    return not printIcon[type]
  end
  local enable = true
  function moduleFrame:Satisfy()
    return enable
  end
  local keepingData, guideIcon, title
  local useEnough = true
  local bg
  local enoughFunc = GetEnough
  local itemPointIcon
  local function Init()
    local showTitle = true
    local alignment = ALIGN_RIGHT
    local showBg = true
    local useItemPoint = false
    if initData ~= nil then
      local useGuide = initData[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= nil and initData[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= ""
      if useGuide then
        if guideIcon == nil then
          guideIcon = W_ICON.CreateGuideIconWidget(moduleFrame)
          local OnEnter = function(self)
            if self.tooltip ~= nil and self.tooltip ~= "" then
              SetTooltip(self.tooltip, self)
            end
          end
          guideIcon:SetHandler("OnEnter", OnEnter)
        end
        guideIcon:RemoveAllAnchors()
        guideIcon.tooltip = initData[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP]
      end
      showTitle = initData[W_MODULE.ATTRIBUTE.SHOW_TITLE] == nil and true or initData[W_MODULE.ATTRIBUTE.SHOW_TITLE]
      alignment = initData[W_MODULE.ATTRIBUTE.ALIGN] == nil and ALIGN_RIGHT or initData[W_MODULE.ATTRIBUTE.ALIGN]
      showBg = initData[W_MODULE.ATTRIBUTE.SHOW_BG] == nil and true or initData[W_MODULE.ATTRIBUTE.SHOW_BG]
      useEnough = initData[W_MODULE.ATTRIBUTE.USE_ENOUGH] == nil and true or initData[W_MODULE.ATTRIBUTE.USE_ENOUGH]
      if initData[W_MODULE.ATTRIBUTE.ENOUGH_FUNC] ~= nil then
        enoughFunc = initData[W_MODULE.ATTRIBUTE.ENOUGH_FUNC]
      end
      if initData[W_MODULE.ATTRIBUTE.USE_ITEM_POINT] == nil then
      end
      useItemPoint = initData[W_MODULE.ATTRIBUTE.USE_ITEM_POINT]
    end
    local inset = showBg and 20 or 0
    value.style:SetAlign(alignment)
    if useItemPoint then
      itemPointIcon = moduleFrame:CreateDrawable(TEXTURE_PATH.MONEY_WINDOW, "money_gold", "background")
      itemPointIcon:AddAnchor("RIGHT", moduleFrame, -inset, 0)
      if guideIcon ~= nil then
        guideIcon:Show(false)
      end
    end
    if showTitle then
      title = moduleFrame:CreateChildWidget("label", "title", 0, true)
      title:SetAutoResize(true)
      title:SetHeight(FONT_SIZE.MIDDLE)
      title:AddAnchor("LEFT", moduleFrame, inset, 0)
      title.style:SetColorByKey("default")
      if guideIcon ~= nil then
        guideIcon:AddAnchor("RIGHT", moduleFrame, -inset, 0)
        value:AddAnchor("RIGHT", guideIcon, "LEFT", -GUIDE_ICON_INSET, 0)
      elseif alignment == ALIGN_LEFT then
        value:AddAnchor("LEFT", title, "RIGHT", 5, 0)
      elseif alignment == ALIGN_RIGHT then
        value:AddAnchor("RIGHT", moduleFrame, -inset, 0)
      end
    elseif alignment == ALIGN_LEFT then
      value:AddAnchor("LEFT", moduleFrame, inset, 0)
      if guideIcon ~= nil then
        guideIcon:AddAnchor("LEFT", value, "RIGHT", inset, 0)
      end
    elseif alignment == ALIGN_RIGHT then
      if guideIcon ~= nil then
        guideIcon:AddAnchor("RIGHT", moduleFrame, inset, 0)
        value:AddAnchor("RIGHT", guideIcon, "LEFT", -GUIDE_ICON_INSET, 0)
      elseif itemPointIcon ~= nil then
        value:AddAnchor("RIGHT", itemPointIcon, "LEFT", -2, 0)
      else
        value:AddAnchor("RIGHT", moduleFrame, -inset, 0)
      end
    else
      UIParent:DevLog("[WINDOW MODULE] value box module check please. data W_MODULE.ATTRIBUTE.ALIGN")
    end
    if showBg then
      bg = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg", "background")
      bg:SetTextureColor("alpha40")
      bg:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
      bg:AddAnchor("BOTTOMRIGHT", moduleFrame, 0, 0)
    end
  end
  Init()
  local enough = true
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    local colorKey = data.colorKey
    if colorKey == nil then
      colorKey = "default"
    end
    local valueColorKey = data.valueColorKey ~= nil and data.valueColorKey or colorKey
    local currency = data[W_MODULE.ATTRIBUTE.CURRENCY] or CURRENCY_GOLD
    local dataType = data[W_MODULE.ATTRIBUTE.TYPE]
    local convertedValue = tostring(data[W_MODULE.ATTRIBUTE.VALUE])
    if title ~= nil then
      local titleStr = ""
      if dataType == "cost" and currency == CURRENCY_AA_POINT then
        titleStr = GetUIText(INGAMESHOP_TEXT, "myAAPoint")
      else
        titleStr = titles[dataType]
      end
      local additionalText = data[W_MODULE.ATTRIBUTE.TEXT]
      if additionalText ~= nil and additionalText ~= "" then
        titleStr = string.format("%s %s", titleStr, additionalText)
      end
      title.style:SetColorByKey(colorKey)
      title:SetText(titleStr)
    end
    local valueStr = ""
    if JustPrintNumber(dataType) then
      valueStr = F_TEXT.SetCommaFormat(convertedValue)
    else
      local priceInfo = data[W_MODULE.ATTRIBUTE.PRICE_INFO]
      if priceInfo ~= nil then
        valueStr = F_MONEY:SettingPriceText(convertedValue, priceInfo[W_MODULE.ATTRIBUTE.PRICE_TYPE], nil, priceInfo[W_MODULE.ATTRIBUTE.ITEM_TYPE])
      else
        valueStr = F_MONEY:GetCostStringByCurrency(currency, convertedValue)
      end
      local itemPointInfo = data[W_MODULE.ATTRIBUTE.ITEM_POINT_INFO]
      if itemPointInfo ~= nil then
        valueStr = convertedValue
        if itemPointIcon ~= nil then
          itemPointIcon:SetTexture(itemPointInfo[W_MODULE.ATTRIBUTE.ITEM_POINT_PATH])
          itemPointIcon:SetTextureInfo(itemPointInfo[W_MODULE.ATTRIBUTE.ITEM_POINT_KEY])
          itemPointIcon:Show(true)
        end
      elseif itemPointIcon ~= nil then
        itemPointIcon:SetWidth(0)
        itemPointIcon:Show(false)
      end
    end
    if useEnough then
      enough = enoughFunc(dataType, currency, convertedValue)
      if bg ~= nil then
        local key = enough and "alpha40" or "gray_30"
        bg:SetTextureColor(key)
      end
      colorKey = enough and colorKey or "red"
    end
    if title ~= nil then
      title.style:SetColorByKey(colorKey)
    end
    value.style:SetColorByKey(valueColorKey)
    value:SetText(valueStr)
    keepingData = data
  end
  function moduleFrame:Satisfy()
    return enough
  end
  function moduleFrame:GetData()
    return keepingData
  end
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(24)
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  return moduleFrame
end
local function CreateWModuleValueBoxDialog(id, dialog, initData)
  if initData == nil then
    initData = {}
  end
  initData[W_MODULE.ATTRIBUTE.WIDTH] = 310
  local frame = CreateWModuleValueBox(id, dialog, initData)
  return frame
end
local layoutSet = GetLayoutSetModule()
local function CreateWModuleHeaderTableBase(id, window, initData)
  local moduleFrame = window:CreateChildWidget("window", id, 0, false)
  local anchorTarget = moduleFrame
  local scrollWindow
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.HAS_SCROLL] then
    scrollWindow = CreateScrollWindow(moduleFrame, "scrollFrame", 0)
    scrollWindow:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
    scrollWindow:AddAnchor("BOTTOMRIGHT", moduleFrame, 0, 0)
    anchorTarget = scrollWindow.content
  end
  local layoutValue = {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = nil,
    [W_MODULE.ATTRIBUTE.RIGHT_WIDTH_RATIO] = nil,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = nil,
    [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = layoutSet.headerTableInsetBetweenRowsDefault,
    insetBetweenColumn = 5,
    valueAnchor = "LEFT"
  }
  local leftWidthPreset = {
    small = 4598175219545276416,
    middle = 4599075939470750515,
    large = 4600877379321698714,
    extra_large = 4602678819172646912
  }
  local dataSetUp = false
  local rowInset = layoutValue[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS]
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    if data[W_MODULE.ATTRIBUTE.WIDTH] == nil then
      return
    end
    if data[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] == nil and data[W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] == nil then
      return
    end
    dataSetUp = true
    self:SetWidth(data[W_MODULE.ATTRIBUTE.WIDTH])
    layoutValue[W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = data[W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO]
    layoutValue[W_MODULE.ATTRIBUTE.RIGHT_WIDTH_RATIO] = data[W_MODULE.ATTRIBUTE.RIGHT_WIDTH_RATIO]
    if data[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] ~= nil then
      layoutValue[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = data[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET]
    end
    if data[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] ~= nil then
      layoutValue[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = data[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS]
      rowInset = layoutValue[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS]
    end
    if data.insetBetweenColumn ~= nil then
      layoutValue.insetBetweenColumn = data.insetBetweenColumn
    end
    if data.valueAnchor ~= nil then
      layoutValue.valueAnchor = data.valueAnchor
    end
  end
  function moduleFrame:GetLeftWidthPreset()
    if layoutValue[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] == nil then
      return 0
    end
    return leftWidthPreset[layoutValue[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET]]
  end
  local guideIconWidth = UIParent:GetTextureData(TEXTURE_PATH.HUD, "questionmark").coords[3]
  local rows = {}
  local lastVisibieWidgetIndex = 0
  local function UpdateHeight()
    local _, yOffset = F_LAYOUT.GetExtentWidgets(rows[1].widget, rows[lastVisibieWidgetIndex].widget)
    if scrollWindow ~= nil and initData[W_MODULE.ATTRIBUTE.CONTENT_HEIGHT] ~= nil then
      scrollWindow:ResetScroll(yOffset)
      moduleFrame:SetHeight(initData[W_MODULE.ATTRIBUTE.CONTENT_HEIGHT])
    else
      moduleFrame:SetHeight(yOffset)
    end
  end
  function moduleFrame:IsRow(key)
    for i, v in ipairs(rows) do
      if v.key == key then
        return true
      end
    end
    return false
  end
  function moduleFrame:AddOrUpdateRow(key, data)
    if self:IsRow(key) then
      self:UpdateRow(key, data)
    else
      self:AddRow(key, data)
    end
  end
  function moduleFrame:AddRow(key, data)
    if not dataSetUp then
      return
    end
    if data == nil then
      return
    end
    for i, v in ipairs(rows) do
      if v.key == key then
        UIParent:DevLog("[WINDOW MODULE] you can't add, because already exist row with a name")
        return
      end
    end
    local frameWidth = anchorTarget:GetWidth()
    local rowFrame = anchorTarget:CreateChildWidget("emptywidget", key, 0, false)
    rowFrame:SetWidth(frameWidth)
    rowFrame.lineRow = false
    if data[W_MODULE.ATTRIBUTE.LINE_ROW] then
      local line = CreateLine(rowFrame, "TYPE1")
      line:SetWidth(frameWidth)
      line:AddAnchor("TOPLEFT", rowFrame, 0, 0)
      rowFrame:SetHeight(line:GetHeight())
      rowFrame.lineRow = true
    else
      local onlyOneItemType = data[W_MODULE.ATTRIBUTE.USE_ONLY_ONE_ITEM]
      local useTitle = onlyOneItemType == nil and true or onlyOneItemType == W_MODULE.ATTRIBUTE.TITLE
      local useValue = onlyOneItemType == nil and true or onlyOneItemType == W_MODULE.ATTRIBUTE.VALUE
      local width
      local presetInset = 0
      if layoutValue[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] ~= nil then
        width = frameWidth * leftWidthPreset[layoutValue[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET]]
        presetInset = 15
      else
        width = frameWidth * layoutValue[W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO]
      end
      local leftMaxWidth = width
      local title
      if useTitle then
        local titleWidth
        local useGuide = data[W_MODULE.ATTRIBUTE.TITLE][W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= nil and data[W_MODULE.ATTRIBUTE.TITLE][W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= ""
        if useGuide then
          width = width - guideIconWidth - GUIDE_ICON_INSET
        end
        if onlyOneItemType == W_MODULE.ATTRIBUTE.TITLE then
          titleWidth = rowFrame:GetWidth()
        end
        local funcKey = W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC
        if data.title[funcKey] ~= nil and type(data.title[funcKey]) == "function" then
          local valueMaxwidth = titleWidth ~= nil and titleWidth or frameWidth - leftMaxWidth - layoutValue.insetBetweenColumn
          title = data.title[funcKey](valueWidgetName, valueMaxwidth, rowFrame)
          if title == nil then
            return
          end
        else
          local titleStr = ""
          if data[W_MODULE.ATTRIBUTE.TITLE].string ~= nil then
            titleStr = data[W_MODULE.ATTRIBUTE.TITLE].string
          end
          local textWidth = self.titleStyle:GetTextWidth(titleStr)
          if titleWidth == nil and textWidth > width - presetInset then
            titleWidth = width - presetInset
          end
          if titleWidth ~= nil then
            title = rowFrame:CreateChildWidget("textbox", "title", 0, true)
            title:SetWidth(titleWidth)
            title:SetAutoResize(true)
          else
            title = rowFrame:CreateChildWidget("label", "title", 0, true)
            title:SetHeight(FONT_SIZE.MIDDLE)
            title:SetAutoResize(true)
          end
          if data.title.colorKey ~= nil then
            title.style:SetColorByKey(data.title.colorKey)
          else
            title.style:SetColorByKey("default")
          end
          local fontSize = data.title[W_MODULE.ATTRIBUTE.FONT_SIZE]
          if fontSize == nil then
            fontSize = FONT_SIZE.MIDDLE
          end
          title.style:SetFontSize(fontSize)
          local align = data.title[W_MODULE.ATTRIBUTE.ALIGN]
          if align == nil then
            align = ALIGN_LEFT
          end
          title.style:SetAlign(align)
          title:SetText(titleStr)
        end
        local anchorPoint = data.title[W_MODULE.ATTRIBUTE.ANCHOR_POINT]
        if anchorPoint == nil then
          anchorPoint = "LEFT"
        end
        title:AddAnchor(anchorPoint, rowFrame, 0, 0)
        if useGuide then
          local guideIcon = W_ICON.CreateGuideIconWidget(title)
          guideIcon:AddAnchor("LEFT", title, "RIGHT", 5, 0)
          guideIcon.tooltip = data.title[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP]
          title.guideIcon = guideIcon
          local OnEnter = function(self)
            if self.tooltip ~= nil and self.tooltip ~= "" then
              SetTooltip(self.tooltip, self)
            end
          end
          guideIcon:SetHandler("OnEnter", OnEnter)
        end
      end
      local valueWidgetName = "value"
      local value
      local hasValueData = data.value ~= nil
      if useValue then
        local funcKey = W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC
        if hasValueData and data.value[funcKey] ~= nil and type(data.value[funcKey]) == "function" then
          local valueMaxwidth = frameWidth - leftMaxWidth - layoutValue.insetBetweenColumn
          value = data.value[funcKey](valueWidgetName, valueMaxwidth, rowFrame)
          if value == nil then
            return
          end
          rowFrame.value = value
          rowFrame.userDefineRow = true
          local updateFuncKey = W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC
          if data.value[updateFuncKey] ~= nil and type(data.value[updateFuncKey]) == "function" then
            data.value[updateFuncKey](value)
          end
        else
          if value == nil then
            local width
            if onlyOneItemType == W_MODULE.ATTRIBUTE.VALUE then
              width = rowFrame:GetWidth()
            else
              if layoutValue[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] ~= nil then
                width = frameWidth - leftMaxWidth
              elseif layoutValue[W_MODULE.ATTRIBUTE.RIGHT_WIDTH_RATIO] ~= nil then
                width = frameWidth * layoutValue[W_MODULE.ATTRIBUTE.RIGHT_WIDTH_RATIO]
              else
                width = frameWidth - leftMaxWidth
              end
              width = width - layoutValue.insetBetweenColumn
            end
            value = rowFrame:CreateChildWidget("textbox", valueWidgetName, 0, true)
            value:SetWidth(width)
            value:SetAutoResize(true)
            value.style:SetColorByKey("default")
          end
          if hasValueData then
            if data.value.colorKey ~= nil then
              value.style:SetColorByKey(data.value.colorKey)
            end
            if data.value.string ~= nil then
              value:SetText(tostring(data.value.string))
            end
          end
          if layoutValue.valueAnchor == "RIGHT" then
            value.style:SetAlign(ALIGN_RIGHT)
          else
            value.style:SetAlign(ALIGN_LEFT)
          end
        end
        if layoutValue.valueAnchor == "RIGHT" then
          value:AddAnchor("RIGHT", rowFrame, 0, 0)
        else
          value:AddAnchor("LEFT", rowFrame, leftMaxWidth + layoutValue.insetBetweenColumn, 0)
        end
      end
      local titleHeight = title ~= nil and title:GetHeight() or 0
      local valueHeight = value ~= nil and value:GetHeight() or 0
      rowFrame:SetHeight(titleHeight > valueHeight and titleHeight or valueHeight)
    end
    rows[#rows + 1] = {key = key, widget = rowFrame}
    if #rows == 1 then
      rowFrame:AddAnchor("TOPLEFT", anchorTarget, 0, 0)
    else
      if data[W_MODULE.ATTRIBUTE.SPECIAL_INSET_BETWEEN_ROW] ~= nil then
        rowInset = data[W_MODULE.ATTRIBUTE.SPECIAL_INSET_BETWEEN_ROW]
      end
      rowFrame:AddAnchor("TOPLEFT", rows[#rows - 1].widget, "BOTTOMLEFT", 0, rowInset)
    end
    lastVisibieWidgetIndex = #rows
    UpdateHeight()
  end
  function moduleFrame:UpdateRow(key, data)
    local target
    for i, v in ipairs(rows) do
      if v.key == key then
        target = v.widget
        break
      end
    end
    if target == nil then
      UIParent:DevLog("[WINDOW MODULE] header table not found widget by key:" .. tostring(key))
      return
    end
    if target.lineRow then
      UIParent:DevLog("[WINDOW MODULE] header table line module can't update")
      return
    end
    if target.value ~= nil and data.value ~= nil then
      local updateFuncKey = W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC
      if data.value[updateFuncKey] ~= nil and type(data.value[updateFuncKey]) == "function" then
        data.value[updateFuncKey](target.value)
      else
        if data.value.colorKey ~= nil then
          target.value.style:SetColorByKey(data.value.colorKey)
        end
        if data.value.string ~= nil then
          target.value:SetText(data.value.string)
        end
        do
          local tooltipKey = W_MODULE.ATTRIBUTE.TOOLTIP
          if data.value[tooltipKey] ~= nil then
            local function OnEnter(self)
              local tip = data.value[tooltipKey]
              if tip == nil or tip == "" then
                return
              end
              SetTooltip(tip, self)
            end
            if not target.value:HasHandler("OnEnter") then
              target.value:SetHandler("OnEnter", OnEnter)
            end
          end
        end
      end
    end
    if target.title ~= nil and data.title ~= nil then
      local useGuide = data.title[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= nil and data.title[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= ""
      if useGuide and target.title.guideIcon ~= nil then
        if not target.title.guideIcon:IsVisible() then
          target.title.guideIcon:Show(true)
        end
        target.title.guideIcon.tooltip = data.title[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP]
      elseif not useGuide and target.title.guideIcon and target.title.guideIcon:IsVisible() then
        target.title.guideIcon:Show(false)
      end
      if data.title.string ~= nil then
        target.title:SetText(data.title.string)
      end
      if data.title.colorKey ~= nil then
        target.title.style:SetColorByKey(data.title.colorKey)
      end
    end
    local titleHeight = target.title ~= nil and target.title:GetHeight() or 0
    local valueHeight = target.value ~= nil and target.value:GetHeight() or 0
    target:SetHeight(titleHeight > valueHeight and titleHeight or valueHeight)
    UpdateHeight()
  end
  function moduleFrame:ShowRow(key, show, includeInvisible)
    local target
    local prevTarget = anchorTarget
    local prevTargetIndex = #rows
    local targetIndex, nextTarget
    for i, v in ipairs(rows) do
      if v.key == key then
        target = v.widget
        targetIndex = i
      elseif targetIndex == nil and (includeInvisible == true or includeInvisible ~= true and v.widget:IsVisible()) then
        prevTarget = v.widget
        prevTargetIndex = i
      end
      if targetIndex ~= nil and i > targetIndex and (includeInvisible == true or includeInvisible ~= true and v.widget:IsVisible()) then
        nextTarget = v.widget
        break
      end
    end
    if target == nil then
      UIParent:DevLog(string.format("[WINDOW MODULE] header table not found widget by key, key: %s", key))
      return
    end
    if target:IsVisible() == show then
      return
    end
    if show then
      target:Show(true)
      local titleHeight = target.title ~= nil and target.title:GetHeight() or 0
      local valueHeight = target.value ~= nil and target.value:GetHeight() or 0
      target:SetHeight(titleHeight > valueHeight and titleHeight or valueHeight)
      if nextTarget ~= nil then
        nextTarget:RemoveAllAnchors()
        nextTarget:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", 0, rowInset)
      else
        lastVisibieWidgetIndex = targetIndex
      end
    else
      target:Show(false)
      target:SetHeight(0)
      if nextTarget ~= nil then
        nextTarget:RemoveAllAnchors()
        if prevTarget == anchorTarget then
          nextTarget:AddAnchor("TOPLEFT", prevTarget, 0, 0)
        else
          nextTarget:AddAnchor("TOPLEFT", prevTarget, "BOTTOMLEFT", 0, rowInset)
        end
      else
        lastVisibieWidgetIndex = prevTargetIndex
      end
    end
    UpdateHeight()
  end
  function moduleFrame:ShowRowAll()
    for i, v in ipairs(rows) do
      local target = v.widget
      if target:IsVisible() ~= true then
        target:Show(true)
        local titleHeight = target.title ~= nil and target.title:GetHeight() or 0
        local valueHeight = target.value ~= nil and target.value:GetHeight() or 0
        target:SetHeight(titleHeight > valueHeight and titleHeight or valueHeight)
        local nextRow = rows[i + 1]
        if nextRow ~= nil then
          local nextTarget = nextRow.widget
          nextTarget:RemoveAllAnchors()
          nextTarget:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", 0, rowInset)
        end
      end
    end
    lastVisibieWidgetIndex = #rows
    UpdateHeight()
  end
  function moduleFrame:ClearValue()
    for i, v in ipairs(rows) do
      local target = v.widget
      if target == nil then
        UIParent:DevLog("[WINDOW MODULE] header table not found that in clearing")
        return
      end
      if not target.lineRow and not target.userDefineRow then
        target.value:SetText("")
      end
    end
  end
  return moduleFrame
end
local function CreateWModuleHeaderTableA(id, window, initData)
  if initData == nil then
    initData = {
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
    }
  end
  local width = initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH]
  local moduleFrame = window:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(width)
  local inset = {
    left = 15,
    top = 15,
    right = 20,
    bottom = 15
  }
  local calcWidth = width - inset.left - inset.right
  local layoutPresetInfo = {
    [W_MODULE.LAYOUT_PRESET_TYPE.DEFAULT] = {bgKey = "type02_new", bgColor = "default"},
    [W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1] = {bgKey = "type02_new", bgColor = "blue_3"}
  }
  local presetInfo = layoutPresetInfo[W_MODULE.LAYOUT_PRESET_TYPE.DEFAULT]
  local attributePresetKey = W_MODULE.ATTRIBUTE.LAYOUT_PRESET
  if initData ~= nil and initData[attributePresetKey] ~= nil and layoutPresetInfo[initData[attributePresetKey]] ~= nil then
    presetInfo = layoutPresetInfo[initData[attributePresetKey]]
  end
  local bg = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, presetInfo.bgKey, "background")
  bg:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", moduleFrame, 0, 0)
  bg:SetTextureColor(presetInfo.bgColor)
  local leftBg = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, presetInfo.bgKey, "background")
  leftBg:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
  leftBg:AddAnchor("BOTTOMLEFT", moduleFrame, 0, 0)
  leftBg:SetTextureColor(presetInfo.bgColor)
  moduleFrame.leftBg = leftBg
  local data = {
    width = calcWidth,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
  }
  local headerTable = CreateWModuleHeaderTableBase("headerTableBase", moduleFrame)
  headerTable:AddAnchor("TOPLEFT", moduleFrame, inset.left, inset.top)
  function moduleFrame:SetData(newData)
    if newData[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] ~= nil then
      data[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = newData[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET]
    end
    if newData[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] ~= nil then
      data[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = newData[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS]
    end
    if newData.valueAnchor ~= nil then
      data.valueAnchor = newData.valueAnchor
    end
    headerTable:SetData(data)
    if self.leftBg ~= nil then
      self.leftBg:SetWidth(width * headerTable:GetLeftWidthPreset())
    end
  end
  local insetSum = inset.bottom + inset.top
  function moduleFrame:AddOrUpdateRow(key, data)
    headerTable:AddOrUpdateRow(key, data)
    moduleFrame:SetHeight(headerTable:GetHeight() + insetSum)
  end
  function moduleFrame:AddRow(key, data)
    headerTable:AddRow(key, data)
    moduleFrame:SetHeight(headerTable:GetHeight() + insetSum)
  end
  function moduleFrame:UpdateRow(key, data)
    headerTable:UpdateRow(key, data)
    moduleFrame:SetHeight(headerTable:GetHeight() + insetSum)
  end
  function moduleFrame:ShowRow(key, show, includeInvisible)
    headerTable:ShowRow(key, show, includeInvisible)
    moduleFrame:SetHeight(headerTable:GetHeight() + insetSum)
  end
  function moduleFrame:ShowRowAll()
    headerTable:ShowRowAll()
    moduleFrame:SetHeight(headerTable:GetHeight() + insetSum)
  end
  return moduleFrame
end
function CreateWModuleHeaderTableB(id, window, initData)
  local moduleFrame = window:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(window:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  if initData == nil then
    initData = {
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = moduleFrame:GetWidth(),
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        15,
        13,
        MARGIN.WINDOW_SIDE,
        15
      }
    }
  end
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  moduleFrame:SetWidth(titleBox:GetWidth())
  local contentWidth = titleBox:GetContentWidth()
  local hasScroll = initData ~= nil and initData[W_MODULE.ATTRIBUTE.HAS_SCROLL] and true or false
  local insetBetweenColumn = hasScroll and 15 or 5
  local calcWidth = (contentWidth - insetBetweenColumn) / 2
  local headerTableData = {
    width = contentWidth,
    insetBetweenColumn = insetBetweenColumn,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
  }
  local headerTable = CreateWModuleHeaderTableBase("headerTableBase", titleBox, initData)
  titleBox:AddBody(headerTable)
  local bodyInset = titleBox:GetBodyInset()
  local bg = headerTable:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new_half_crop", "background")
  bg:AddAnchor("TOPLEFT", headerTable, -bodyInset[LEFT_INSET_INDEX], -bodyInset[TOP_INSET_INDEX])
  if initData[W_MODULE.ATTRIBUTE.FIXED_HEIGHT] ~= nil then
    bg:AddAnchor("BOTTOMLEFT", titleBox, -bodyInset[LEFT_INSET_INDEX], -1)
  else
    bg:AddAnchor("BOTTOMLEFT", headerTable, -bodyInset[LEFT_INSET_INDEX], bodyInset[BOTTOM_INSET_INDEX] - 3)
  end
  bg:SetTextureColor("default")
  function moduleFrame:SetData(data)
    titleBox:SetData(data)
    if data[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] ~= nil then
      headerTableData[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = data[W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET]
    end
    if data[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] ~= nil then
      headerTableData[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = data[W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS]
    end
    if data.valueAnchor ~= nil then
      headerTableData.valueAnchor = data.valueAnchor
    end
    headerTable:SetData(headerTableData)
    bg:SetWidth(titleBox:GetWidth() * headerTable:GetLeftWidthPreset())
  end
  function moduleFrame:AddOrUpdateRow(key, data)
    headerTable:AddOrUpdateRow(key, data)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:AddRow(key, data)
    headerTable:AddRow(key, data)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:UpdateRow(key, data)
    headerTable:UpdateRow(key, data)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:ShowRow(key, show, includeInvisible)
    headerTable:ShowRow(key, show, includeInvisible)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(titleBox:GetHeight())
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  return moduleFrame
end
local function CreateWModuleHeaderTableC(id, window, initData)
  local moduleFrame = window:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(window:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  if initData == nil then
    initData = {
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = moduleFrame:GetWidth(),
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        17,
        10,
        17,
        15
      }
    }
  end
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  moduleFrame:SetWidth(initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH])
  local contentWidth = titleBox:GetContentWidth()
  local headerTableInitData = {
    width = contentWidth,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4602678819172646912,
    insetBetweenColumn = 8,
    valueAnchor = "RIGHT"
  }
  local headerTable = CreateWModuleHeaderTableBase("headerTableBase", titleBox)
  headerTable:SetData(headerTableInitData)
  titleBox:AddBody(headerTable)
  local function SetGuideIcon(data)
    titleBox:SetDataPartially(W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP, data)
  end
  local partiallyUpdater = {
    [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = SetGuideIcon
  }
  function moduleFrame:SetDataPartially(key, value)
    if partiallyUpdater[key] == nil then
      return
    end
    partiallyUpdater[key](value)
  end
  function moduleFrame:SetData(data)
    titleBox:SetData(data)
  end
  function moduleFrame:IsRow(key)
    return headerTable:IsRow(key)
  end
  function moduleFrame:AddOrUpdateRow(key, data)
    headerTable:AddOrUpdateRow(key, data)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:AddRow(key, data)
    headerTable:AddRow(key, data)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:UpdateRow(key, data)
    headerTable:UpdateRow(key, data)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:OnVisibleChanged(visible)
    headerTable:Show(visible)
    titleBox:Show(visible)
  end
  moduleFrame:SetHandler("OnVisibleChanged", moduleFrame.OnVisibleChanged)
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(titleBox:GetHeight())
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  return moduleFrame
end
local GetAmountString = function(amount)
  return string.format("X %d", tostring(amount))
end
local GetSkillName = function(abilityNameKey, name)
  return F_TEXT.SetColonFormat(locale.common.abilityNameWithStr(abilityNameKey), name)
end
local GetBuffName = function(name)
  return F_TEXT.SetColonFormat(GetUIText(TOOLTIP_TEXT, "buff"), name)
end
local function CreateWModuleIconVertical(id, dialog, initData)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(width)
  local nameLabel = moduleFrame:CreateChildWidget("label", "nameLabel", 0, false)
  nameLabel:SetHeight(FONT_SIZE.LARGE)
  nameLabel.style:SetFontSize(FONT_SIZE.LARGE)
  local nameOffset = 10
  local buttonType = W_MODULE.ICON_BUTTON_TYPE.DEFAULT
  local iconButton, bg, itemAmountLabel
  local useNameBg = true
  local useDeco = false
  local height = 0
  local function Init(initData)
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.ICON_BUTTON_TYPE] ~= nil then
      buttonType = initData[W_MODULE.ATTRIBUTE.ICON_BUTTON_TYPE]
    end
    if buttonType == W_MODULE.ICON_BUTTON_TYPE.SKILL then
      iconButton = CreateActionSlot(moduleFrame, "iconButton", ISLOT_ABILITY_VIEW, 1)
    else
      iconButton = CreateIconButton(id, moduleFrame, buttonType)
      if buttonType == W_MODULE.ICON_BUTTON_TYPE.DEFAULT then
        itemAmountLabel = moduleFrame:CreateChildWidget("label", "itemAmountLabel", 0, false)
        itemAmountLabel.style:SetFontSize(FONT_SIZE.LARGE)
        itemAmountLabel:SetHeight(FONT_SIZE.LARGE)
        itemAmountLabel:SetAutoResize(true)
      end
      if initData ~= nil then
        if initData[W_MODULE.ATTRIBUTE.REGISTER_CLICK] ~= nil and type(initData[W_MODULE.ATTRIBUTE.REGISTER_CLICK]) == "table" then
          for i, v in ipairs(initData[W_MODULE.ATTRIBUTE.REGISTER_CLICK]) do
            iconButton:RegisterForClicks(v.mouseButton, v.clikable or true)
          end
        end
        if initData[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] ~= nil and type(initData[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC]) == "function" then
          function iconButton:OnClickProc(arg)
            local func = initData[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC]
            if func ~= nil then
              func(arg, self:GetInfo())
            end
          end
        end
      end
    end
    if initData ~= nil then
      if initData[W_MODULE.ATTRIBUTE.USE_NAME_BG] ~= nil then
        useNameBg = initData[W_MODULE.ATTRIBUTE.USE_NAME_BG]
      end
      if initData[W_MODULE.ATTRIBUTE.USE_ICON_DECO] ~= nil then
        useDeco = initData[W_MODULE.ATTRIBUTE.USE_ICON_DECO]
      end
      if initData[W_MODULE.ATTRIBUTE.ICON_SIZE] ~= nil then
        iconButton:SetExtent(initData[W_MODULE.ATTRIBUTE.ICON_SIZE], initData[W_MODULE.ATTRIBUTE.ICON_SIZE])
      end
      if initData[W_MODULE.ATTRIBUTE.ICON_ON_ENTER_PROC] ~= nil then
        function iconButton:procOnEnter()
          initData[W_MODULE.ATTRIBUTE.ICON_ON_ENTER_PROC](self, self:GetInfo())
        end
      end
    end
    local iconOffset = 0
    if useDeco then
      local deco = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "deco_enchant", "background")
      deco:AddAnchor("CENTER", iconButton, 0, -5)
      nameOffset = 25
      iconOffset = 18
    end
    local offset = 0
    if useNameBg then
      bg = CreateContentBackground(iconButton, "TYPE11", "brown", "background")
      bg:AddAnchor("TOP", iconButton, "BOTTOM", 0, nameOffset)
      bg:SetHeight(nameLabel:GetHeight() + 20)
      offset = nameOffset
    end
    iconButton:AddAnchor("TOP", moduleFrame, 0, iconOffset)
    moduleFrame.iconButton = iconButton
    if itemAmountLabel ~= nil and itemAmountLabel:IsVisible() then
      if bg ~= nil then
        nameLabel:AddAnchor("CENTER", bg, -(itemAmountLabel:GetWidth() / 2), 0)
      else
        nameLabel:AddAnchor("TOP", iconButton, "BOTTOM", -(itemAmountLabel:GetWidth() / 2), nameOffset)
      end
    elseif bg ~= nil then
      nameLabel:AddAnchor("CENTER", bg, 0, 0)
    else
      nameLabel:AddAnchor("TOP", iconButton, "BOTTOM", 0, nameOffset)
    end
    _, height = F_LAYOUT.GetExtentWidgets(iconButton, nameLabel)
    height = height + offset + iconOffset
    moduleFrame:SetHeight(height)
  end
  Init(initData)
  if itemAmountLabel ~= nil then
    itemAmountLabel:AddAnchor("LEFT", nameLabel, "RIGHT", 0, 0)
  end
  local enable = true
  function moduleFrame:Satisfy()
    return enable
  end
  local bgWidthMargin = 60
  local savedData
  function moduleFrame:SetData(data)
    if data == nil then
      enable = true
      return
    end
    if buttonType == W_MODULE.ICON_BUTTON_TYPE.SKILL then
      iconButton:EstablishSkill(data.skillType)
      local skillInfo = X2Skill:Info(data.skillType)
      if skillInfo ~= nil then
        nameStr = GetSkillName(skillInfo.abilityName, skillInfo.name)
      end
      nameLabel.style:SetColorByKey("default")
    elseif buttonType == W_MODULE.ICON_BUTTON_TYPE.BUFF then
      local buffInfo = X2Ability:GetBuffTooltip(data.buffType, BIK_DESCRIPTION)
      if buffInfo ~= nil then
        nameStr = GetBuffName(buffInfo.name)
        iconButton:SetInfo(buffInfo)
      end
      nameLabel.style:SetColorByKey("default")
    else
      local itemInfo = data.itemInfo
      iconButton:SetInfo(itemInfo)
      local amount = 0
      if type(data.stack) == "table" then
        local has = data.stack[1]
        local need = data.stack[2]
        iconButton:SetStack(has, need)
        enable = has >= need
        amount = need
      else
        iconButton:SetStack(data.stack)
        amount = data.stack
      end
      if data.enable ~= nil then
        enable = data.enable
      end
      local nameWidth = 0
      if itemInfo ~= nil and itemInfo.type ~= 0 then
        local gradeColor = F_COLOR.Hex2Dec(itemInfo.gradeColor)
        if amount > 1 then
          if itemAmountLabel ~= nil then
            itemAmountLabel:Show(true)
            itemAmountLabel:SetText(GetAmountString(amount))
            F_COLOR.ApplyTextColor(itemAmountLabel, gradeColor)
          end
          nameStr = string.format("%s ", itemInfo.name)
          nameWidth = nameWidth + itemAmountLabel:GetWidth()
        else
          nameStr = itemInfo.name
          if itemAmountLabel ~= nil then
            itemAmountLabel:Show(false)
            itemAmountLabel:SetText("")
          end
        end
        F_COLOR.ApplyTextColor(nameLabel, gradeColor)
      else
        iconButton:Init()
        if data.emptyIconString == nil then
          nameStr = GetUIText(COMMON_TEXT, "no_infomation")
        else
          nameStr = data.emptyIconString
        end
        if data.directIconInfo ~= nil then
          iconButton:SetIconDirectly(data.directIconInfo)
        end
        F_COLOR.ApplyTextColor(nameLabel, F_COLOR.Hex2Dec(X2Item:GradeColor(0)))
        if itemAmountLabel ~= nil then
          itemAmountLabel:Show(false)
          itemAmountLabel:SetText("")
        end
      end
    end
    if itemAmountLabel ~= nil and itemAmountLabel:IsVisible() then
      if bg ~= nil then
        nameLabel:AddAnchor("CENTER", bg, -(itemAmountLabel:GetWidth() / 2), 0)
      else
        nameLabel:AddAnchor("TOP", iconButton, "BOTTOM", -(itemAmountLabel:GetWidth() / 2), nameOffset)
      end
    elseif bg ~= nil then
      nameLabel:AddAnchor("CENTER", bg, 0, 0)
    else
      nameLabel:AddAnchor("TOP", iconButton, "BOTTOM", 0, nameOffset)
    end
    nameWidth = nameLabel.style:GetTextWidth(nameStr)
    local nameMaxWidth = width
    if useNameBg then
      nameMaxWidth = nameMaxWidth - bgWidthMargin
    end
    if nameMaxWidth < nameWidth then
      nameLabel:SetAutoResize(false)
      nameLabel.style:SetEllipsis(true)
      local calcWidth = nameMaxWidth
      if itemAmountLabel ~= nil and itemAmountLabel:IsVisible() then
        calcWidth = calcWidth - itemAmountLabel:GetWidth()
      end
      nameLabel:SetWidth(calcWidth)
    else
      nameLabel:SetAutoResize(true)
      nameLabel.style:SetEllipsis(false)
    end
    nameLabel:SetText(nameStr)
    if useNameBg then
      local width = nameLabel:GetWidth() + bgWidthMargin
      if itemAmountLabel ~= nil and itemAmountLabel:IsVisible() then
        width = width + itemAmountLabel:GetWidth()
      end
      bg:SetWidth(width)
    end
    savedData = data
  end
  function moduleFrame:GetData()
    return savedData
  end
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(height)
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  return moduleFrame
end
local function CreateWModuleIconVerticaltTitleBox(id, dialog, initData)
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  if initData == nil then
    initData = {}
  end
  if initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] == nil then
    initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] = moduleFrame:GetWidth()
  end
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  local iconInitData = initData
  iconInitData[W_MODULE.ATTRIBUTE.USE_NAME_BG] = false
  iconInitData[W_MODULE.ATTRIBUTE.ICON_BUTTON_TYPE] = initData and initData[W_MODULE.ATTRIBUTE.ICON_BUTTON_TYPE] or W_MODULE.ICON_BUTTON_TYPE.DEFAULT
  local itemIconFrame = CreateWModuleIconVertical("iconFrame", titleBox, iconInitData)
  titleBox:AddBody(itemIconFrame, false)
  moduleFrame.iconButton = itemIconFrame.iconButton
  function moduleFrame:Satisfy()
    return itemIconFrame:Satisfy()
  end
  function moduleFrame:SetData(data)
    if data == nil or data.titleInfo == nil or data.itemIconInfo == nil then
      UIParent:Warning(string.format("[W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX] check data, please."))
      return
    end
    itemIconFrame:SetData(data.itemIconInfo)
    titleBox:SetData(data.titleInfo)
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(titleBox:GetHeight())
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  function moduleFrame:GetData()
    return itemIconFrame:GetData()
  end
  return moduleFrame
end
local function CreateWModuleTextbox(id, dialog, initData)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.WIDTH] ~= nil then
    width = initData[W_MODULE.ATTRIBUTE.WIDTH]
  end
  local moduleFrame = dialog:CreateChildWidget("textbox", id, 0, true)
  moduleFrame:SetExtent(width, FONT_SIZE.MIDDLE)
  moduleFrame:SetAutoResize(true)
  moduleFrame.style:SetColorByKey("default")
  moduleFrame:SetLineColor(blueColor[1], blueColor[2], blueColor[3], blueColor[4])
  local colors = {
    default = "default",
    warning = "red",
    period = "default_gray",
    underline = "blue"
  }
  local function SetText(data)
    if data == nil then
      return
    end
    moduleFrame:SetText(data)
  end
  local partiallyUpdater = {
    [W_MODULE.ATTRIBUTE.TEXT] = SetText
  }
  function moduleFrame:SetDataPartially(key, value)
    if partiallyUpdater[key] == nil then
      return
    end
    partiallyUpdater[key](value)
  end
  local height = moduleFrame:GetHeight()
  local savedData
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    local type = data.type
    if type == nil then
      type = "default"
    end
    local color = colors[type]
    if color == nil then
      UIParent:Warning(string.format("[W_MODULE.TYPES.ADDTIONA_TEXTBOX] type is nil"))
      return
    end
    if data.colorKey ~= nil then
      color = data.colorKey
    end
    if data.type == "underline" then
      self:SetUnderLine(true)
      self:SetAutoWordwrap(false)
    else
      self:SetUnderLine(false)
      self:SetAutoWordwrap(true)
    end
    local align = ALIGN_CENTER
    if data[W_MODULE.ATTRIBUTE.ALIGN] ~= nil then
      align = data[W_MODULE.ATTRIBUTE.ALIGN]
    end
    if data.clickFunc ~= nil then
      if self:HasHandler("OnClick") then
        self:ReleaseHandler("OnClick")
      end
      local function OnClick()
        data.clickFunc()
      end
      self:SetHandler("OnClick", OnClick)
    end
    self.style:SetAlign(align)
    self.style:SetColorByKey(color)
    self:SetDataPartially(W_MODULE.ATTRIBUTE.TEXT, data[W_MODULE.ATTRIBUTE.TEXT] or "")
    height = moduleFrame:GetHeight()
    savedData = data
  end
  function moduleFrame:GetData()
    return savedData
  end
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(height)
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  return moduleFrame
end
local function CreateWModuleChangeBoxA(id, dialog, initData)
  if initData == nil then
    initData = {}
  end
  if initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] == nil then
    initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  end
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH])
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  local bodyFrame = titleBox:CreateChildWidget("emptywidget", "bodyFrame", 0, true)
  bodyFrame:SetExtent(titleBox:GetContentWidth(), 30)
  local arrow = W_ICON.CreateArrowIcon(bodyFrame, nil, initData[W_MODULE.ATTRIBUTE.UES_DOUBLE_ARROW])
  arrow:AddAnchor("CENTER", bodyFrame, 0, 0)
  bodyFrame.arrow = arrow
  local arrowInset = 20
  local valueWidth = (bodyFrame:GetWidth() - arrow:GetWidth() - arrowInset * 2) / 2
  local fontSize = FONT_SIZE.LARGE
  local dash = bodyFrame:CreateChildWidget("label", "dash", 0, false)
  dash:SetExtent(arrow:GetWidth(), fontSize)
  dash:AddAnchor("CENTER", bodyFrame, 0, 0)
  dash.style:SetFontSize(fontSize)
  dash:SetText("-")
  dash.style:SetColorByKey("default")
  dash:Show(false)
  local leftTitle = bodyFrame:CreateChildWidget("label", "leftTitle", 0, false)
  leftTitle:SetExtent(valueWidth, fontSize)
  leftTitle:AddAnchor("TOPLEFT", bodyFrame, 0, 0)
  leftTitle.style:SetFontSize(fontSize)
  leftTitle:SetText(GetUIText(COMMON_TEXT, "before_change"))
  leftTitle.style:SetColorByKey("default")
  local rightTitle = bodyFrame:CreateChildWidget("label", "rightTitle", 0, true)
  rightTitle:SetExtent(valueWidth, fontSize)
  rightTitle:AddAnchor("TOPRIGHT", bodyFrame, 0, 0)
  rightTitle.style:SetFontSize(fontSize)
  rightTitle:SetText(GetUIText(COMMON_TEXT, "after_change"))
  rightTitle.style:SetColorByKey("default")
  local rightValue, leftValue
  local function Init(initData)
    local createFunc = initData[W_MODULE.ATTRIBUTE.CREATE_VALUE_FUNC]
    if createFunc ~= nil then
      if createFunc.left ~= nil and type(createFunc.left) == "function" then
        leftValue = createFunc.left("leftValue", bodyFrame)
      end
      if createFunc.right ~= nil and type(createFunc.right) == "function" then
        rightValue = createFunc.right("rightValue", bodyFrame)
      end
    end
    if leftValue == nil then
      leftValue = bodyFrame:CreateChildWidget("label", "leftValue", 0, false)
      leftValue:SetExtent(valueWidth, fontSize)
      leftValue.style:SetFontSize(fontSize)
      leftValue:SetText(" ")
      leftValue.style:SetColorByKey("default")
    end
    if rightValue == nil then
      rightValue = bodyFrame:CreateChildWidget("label", "rightValue", 0, false)
      rightValue:SetExtent(valueWidth, fontSize)
      rightValue.style:SetFontSize(fontSize)
      rightValue:SetText(" ")
      rightValue.style:SetColorByKey("default")
    end
    if initData[W_MODULE.ATTRIBUTE.HIDE_VALUE_TITLE] == true then
      leftTitle:Show(false)
      rightTitle:Show(false)
      leftValue:AddAnchor("LEFT", bodyFrame, 0, 0)
      rightValue:AddAnchor("RIGHT", bodyFrame, 0, 0)
      bodyFrame:SetHeight(leftValue:GetHeight())
    else
      leftTitle:Show(true)
      rightTitle:Show(true)
      leftValue:AddAnchor("TOP", leftTitle, "BOTTOM", 0, 5)
      rightValue:AddAnchor("TOP", rightTitle, "BOTTOM", 0, 5)
      bodyFrame:SetHeight(leftValue:GetHeight() + leftTitle:GetHeight() + 5)
    end
    titleBox:AddBody(bodyFrame)
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    if leftValue == nil or rightValue == nil then
      UIParent:Warning(string.format("[W_MODULE.TYPES.CHANGE_BOX_A] module must need left, right widget"))
      return
    end
    titleBox:SetData(data.titleInfo)
    if data.showArrow == false then
      arrow:Show(false)
    else
      arrow:Show(true)
    end
    if data.showDash == true then
      dash:Show(true)
    else
      dash:Show(false)
    end
    if data[W_MODULE.ATTRIBUTE.UES_DOUBLE_ARROW] ~= nil then
      bodyFrame:ChangeArrowType(data[W_MODULE.ATTRIBUTE.UES_DOUBLE_ARROW])
    end
    if data.left ~= nil and data.left.UpdateValueFunc ~= nil and type(data.left.UpdateValueFunc) == "function" then
      data.left.UpdateValueFunc(leftValue)
    end
    if data.right ~= nil and data.right.UpdateValueFunc ~= nil and type(data.right.UpdateValueFunc) == "function" then
      data.right.UpdateValueFunc(rightValue)
    end
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  Init(initData)
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(titleBox:GetHeight())
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  return moduleFrame
end
local function CreateWModuleDoubleTitleBox(id, dialog, initData)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  if initData == nil then
    initData = {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1
    }
  end
  local layoutPreset = {
    [W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1] = {
      use_arrow = true,
      [W_MODULE.ATTRIBUTE.TITLE] = {
        left = GetUIText(COMMON_TEXT, "before_change"),
        right = GetUIText(COMMON_TEXT, "after_change")
      }
    },
    [W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_2] = {
      use_arrow = false,
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = {
        left = nil,
        right = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_2
      }
    }
  }
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(width)
  local boxWidth = 0
  local curLayout = layoutPreset[initData[W_MODULE.ATTRIBUTE.LAYOUT_PRESET]]
  local leftData = {}
  local rightData = {}
  local enable = true
  if curLayout.use_arrow then
    local arrow = W_ICON.CreateArrowIcon(moduleFrame)
    arrow:AddAnchor("CENTER", moduleFrame, 0, 0)
    boxWidth = (width - arrow:GetWidth() - MARGIN.WINDOW_SIDE) / 2
  else
    boxWidth = width / 2
  end
  local leftTitleBoxInitData = {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = boxWidth
  }
  local rightTitleBoxInitData = {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = boxWidth
  }
  if curLayout[W_MODULE.ATTRIBUTE.TITLE] ~= nil then
    leftData[W_MODULE.ATTRIBUTE.TITLE] = curLayout[W_MODULE.ATTRIBUTE.TITLE].left
    rightData[W_MODULE.ATTRIBUTE.TITLE] = curLayout[W_MODULE.ATTRIBUTE.TITLE].right
  elseif initData[W_MODULE.ATTRIBUTE.TITLE] then
    leftData[W_MODULE.ATTRIBUTE.TITLE] = initData[W_MODULE.ATTRIBUTE.TITLE].left or ""
    rightData[W_MODULE.ATTRIBUTE.TITLE] = initData[W_MODULE.ATTRIBUTE.TITLE].right or ""
  end
  if curLayout[W_MODULE.ATTRIBUTE.LAYOUT_PRESET] ~= nil then
    leftTitleBoxInitData[W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = curLayout[W_MODULE.ATTRIBUTE.LAYOUT_PRESET].left
    rightTitleBoxInitData[W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = curLayout[W_MODULE.ATTRIBUTE.LAYOUT_PRESET].right
  end
  local leftTitleBox = CreateWModuleTitleBox("leftTitleBox", moduleFrame, leftTitleBoxInitData)
  leftTitleBox:SetData(leftData)
  leftTitleBox:AddAnchor("LEFT", moduleFrame, 0, 0)
  local rightTitleBox = CreateWModuleTitleBox("rightTitleBox", moduleFrame, rightTitleBoxInitData)
  rightTitleBox:SetData(rightData)
  rightTitleBox:AddAnchor("RIGHT", moduleFrame, 0, 0)
  moduleFrame:SetHeight(leftTitleBox:GetHeight())
  local maxCount = 2
  local nameOffset = 7
  local function SetItemWidgetInfo(iconButton, nameLabel, info, maxWidth)
    local amount = 0
    local itemInfo = info.itemInfo
    iconButton:SetInfo(itemInfo)
    if type(info.stack) == "table" then
      local has = info.stack[1]
      local need = info.stack[2]
      iconButton:SetStack(has, need)
      enable = has >= need
    else
      iconButton:SetStack(info.stack == nil and 0 or info.stack)
      amount = info.stack
    end
    local gradeColor = itemInfo and itemInfo.gradeColor and F_COLOR.Hex2Dec(itemInfo.gradeColor) or nil
    local nameStr = ""
    local nameWidth = 0
    if gradeColor then
      F_COLOR.ApplyTextColor(nameLabel, gradeColor)
    end
    if amount == nil or amount == 0 then
      nameStr = itemInfo and itemInfo.name or ""
      iconButton.itemAmountLabel:Show(false)
    else
      nameStr = string.format("%s ", itemInfo.name)
      if amount > 1 then
        F_COLOR.ApplyTextColor(iconButton.itemAmountLabel, gradeColor)
        iconButton.itemAmountLabel:Show(true)
        iconButton.itemAmountLabel:SetText(GetAmountString(amount))
        nameWidth = nameWidth + iconButton.itemAmountLabel:GetWidth()
      end
    end
    nameWidth = nameWidth + nameLabel.style:GetTextWidth(nameStr)
    if maxWidth < nameWidth then
      nameLabel:SetAutoResize(false)
      nameLabel.style:SetEllipsis(true)
      local calcWidth = maxWidth
      if iconButton.itemAmountLabel:IsVisible() then
        calcWidth = calcWidth - iconButton.itemAmountLabel:GetWidth()
      end
      nameLabel:SetWidth(calcWidth)
    else
      nameLabel:SetAutoResize(true)
      nameLabel.style:SetEllipsis(false)
    end
    nameLabel:SetText(nameStr)
  end
  local function SetWidgetInfo(iconButton, nameLabel, info, maxWidth)
    iconButton:SetInfo(info)
    local nameStr = GetBuffName(info.name)
    if maxWidth < nameLabel.style:GetTextWidth(nameStr) then
      nameLabel:SetAutoResize(false)
      nameLabel.style:SetEllipsis(true)
      nameLabel:SetWidth(maxWidth)
    else
      nameLabel:SetAutoResize(true)
      nameLabel.style:SetEllipsis(false)
    end
    nameLabel:SetText(nameStr)
    nameLabel.style:SetColorByKey("default")
    nameLabel:AddAnchor("TOP", frame, 0, iconButton:GetHeight() + nameOffset + 3)
  end
  local function CreateIconSet(parent, dataType, infos)
    if #infos > maxCount or #infos < 0 then
      return
    end
    local frame = parent:CreateChildWidget("emptywidget", "itemIconFrame", 0, false)
    local offset = 5
    frame.iconWidgets = {}
    frame.nameWidgets = {}
    local maxWidth = parent:GetContentWidth()
    for i = 1, #infos do
      local info = infos[i]
      local iconButton = CreateIconButton(string.format("itemIcon[%d]", i), frame, dataType ~= "item" and dataType or nil)
      frame.iconWidgets[i] = iconButton
      frame.iconWidgets[i].dataType = dataType
      local nameLabel = frame:CreateChildWidget("label", string.format("nameLabel[%d]", i), 0, false)
      nameLabel:SetHeight(FONT_SIZE.MIDDLE)
      nameLabel.style:SetColorByKey("default")
      frame.nameWidgets[i] = nameLabel
      if #infos == 1 then
        iconButton:AddAnchor("TOP", frame, 0, 3)
      elseif i == 1 then
        iconButton:AddAnchor("TOP", frame, -(iconButton:GetWidth() / 2 + offset), 0)
      else
        iconButton:AddAnchor("LEFT", frame.iconWidgets[i - 1], "RIGHT", offset, 0)
      end
      if dataType == "item" then
        local itemAmountLabel = frame:CreateChildWidget("label", string.format("itemAmountLabel[%d]", i), 0, false)
        itemAmountLabel:SetAutoResize(true)
        itemAmountLabel:SetHeight(FONT_SIZE.MIDDLE)
        itemAmountLabel:AddAnchor("LEFT", nameLabel, "RIGHT", 0, 0)
        iconButton.itemAmountLabel = itemAmountLabel
        SetItemWidgetInfo(iconButton, nameLabel, info, maxWidth)
        if i == 1 then
          local x = 0
          if itemAmountLabel:IsVisible() then
            x = itemAmountLabel:GetWidth() / 2
          end
          nameLabel:AddAnchor("TOP", frame, -x, iconButton:GetHeight() + nameOffset + 3)
        else
          nameLabel:AddAnchor("TOP", frame.nameWidgets[i - 1], "BOTTOM", 0, 5)
        end
      else
        SetWidgetInfo(iconButton, nameLabel, info, maxWidth)
      end
      if info[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] ~= nil and type(info[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC]) == "function" then
        function iconButton:OnClickProc(arg)
          info[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC](arg)
        end
      end
    end
    if #frame.nameWidgets ~= 0 then
      local _, height = F_LAYOUT.GetExtentWidgets(frame.iconWidgets[#frame.iconWidgets], frame.nameWidgets[#frame.nameWidgets])
      frame:SetHeight(height)
    else
      frame:SetExtent(frame.iconWidgets[#frame.iconWidgets]:GetExtent())
    end
    return frame
  end
  local function CreateSkillIconSet(parent, infos)
    local frame = parent:CreateChildWidget("emptywidget", "frame", 0, true)
    local iconButton = CreateActionSlot(frame, "iconButton", ISLOT_ABILITY_VIEW, 1)
    iconButton:EstablishSkill(infos.skillType)
    iconButton:AddAnchor("TOP", frame, 0, 0)
    iconButton.onlyView = true
    local nameLabel = frame:CreateChildWidget("label", "nameLabel", 0, false)
    nameLabel:SetHeight(FONT_SIZE.MIDDLE)
    nameLabel.style:SetColorByKey("default")
    local skillInfo = X2Skill:Info(infos.skillType)
    if skillInfo == nil then
      return
    end
    local maxWidth = parent:GetContentWidth()
    local nameStr = GetSkillName(skillInfo.abilityName, skillInfo.name)
    if maxWidth < nameLabel.style:GetTextWidth(nameStr) then
      nameLabel:SetAutoResize(false)
      nameLabel.style:SetEllipsis(true)
      nameLabel:SetWidth(maxWidth)
    else
      nameLabel:SetAutoResize(true)
      nameLabel.style:SetEllipsis(false)
    end
    nameLabel:SetText(nameStr)
    nameLabel:AddAnchor("TOP", frame, 0, iconButton:GetHeight() + nameOffset)
    local _, height = F_LAYOUT.GetExtentWidgets(iconButton, nameLabel)
    frame:SetExtent(maxWidth, height)
    return frame
  end
  local function MakeIconSet(parent, dataType, infos)
    if dataType ~= "skill" then
      return CreateIconSet(parent, dataType, infos)
    else
      return CreateSkillIconSet(parent, infos)
    end
  end
  local AddIconSetByType = function(parent, dataType, iconSet)
    if dataType == "item" then
      parent:AddBody(iconSet)
    else
      local anchorInfo = {
        {
          myAnchor = "TOP",
          targetAnchor = "BOTTOM",
          x = 0,
          y = 20
        }
      }
      parent:AddBody(iconSet, false, anchorInfo)
    end
  end
  function moduleFrame:Satisfy()
    return enable
  end
  local moduleHeight = 0
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    if data.left == nil or data.right == nil then
      return
    end
    if type(data.left.infos) ~= "table" or type(data.right.infos) ~= "table" then
      UIParent:Warning(string.format("[W_MODULE.TYPES.DOUBLE_TITLE_BOX] use table follow the rules."))
      return
    end
    if #data.left.infos > maxCount or #data.right.infos > maxCount then
      UIParent:Warning(string.format("[W_MODULE.TYPES.DOUBLE_TITLE_BOX] we service just up to two icon"))
      return
    end
    local leftIconSet = MakeIconSet(leftTitleBox, data.left.type, data.left.infos)
    local rightIconSet = MakeIconSet(rightTitleBox, data.right.type, data.right.infos)
    if leftIconSet == nil or rightIconSet == nil then
      UIParent:Warning(string.format("[W_MODULE.TYPES.DOUBLE_TITLE_BOX] failed to create icon set, check datas."))
      return
    end
    local leftTitleInfo = data.left.titleInfo
    if leftTitleInfo ~= nil then
      leftTitleInfo[W_MODULE.ATTRIBUTE.FIXED_WIDTH] = boxWidth
    end
    local rightTitleInfo = data.right.titleInfo
    if rightTitleInfo ~= nil then
      rightTitleInfo[W_MODULE.ATTRIBUTE.FIXED_WIDTH] = boxWidth
    end
    leftTitleBox:SetData(leftTitleInfo)
    rightTitleBox:SetData(rightTitleInfo)
    AddIconSetByType(leftTitleBox, data.left.type, leftIconSet)
    AddIconSetByType(rightTitleBox, data.right.type, rightIconSet)
    local leftHeight = leftTitleBox:GetHeight()
    local rightHeight = rightTitleBox:GetHeight()
    if leftHeight > rightHeight then
      rightTitleBox:SetHeight(leftHeight)
      moduleHeight = leftHeight
    else
      leftTitleBox:SetHeight(rightHeight)
      moduleHeight = rightHeight
    end
    moduleFrame:SetHeight(moduleHeight)
  end
  function moduleFrame:UpdateOneData(data, title)
    local index = data.index ~= nil and data.index or 1
    local maxWidth = title:GetContentWidth()
    for i = 1, #data.infos do
      if title.bodies[index].iconWidgets[i].dataType == data.type then
        if data.type == "item" then
          SetItemWidgetInfo(title.bodies[index].iconWidgets[i], title.bodies[index].nameWidgets[i], data.infos[i], maxWidth)
        else
          SetWidgetInfo(title.bodies[index].iconWidgets[i], title.bodies[index].nameWidgets[i], data.infos[i], maxWidth)
        end
      end
    end
  end
  function moduleFrame:UpdateData(data)
    moduleFrame:UpdateOneData(data.right, rightTitleBox)
    moduleFrame:UpdateOneData(data.left, leftTitleBox)
  end
  function moduleFrame:RegisterForClick(arg)
    for i, v in ipairs(rightTitleBox.bodies) do
      for i2, v2 in ipairs(v.iconWidgets) do
        v2:RegisterForClicks(arg)
      end
    end
    for i, v in ipairs(leftTitleBox.bodies) do
      for i2, v2 in ipairs(v.iconWidgets) do
        v2:RegisterForClicks(arg)
      end
    end
  end
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(moduleHeight)
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  return moduleFrame
end
local function CreateWModuleCheckboxBase(id, dialog, moduleFrame)
  local checkButton = CreateCheckButton("checkButton", moduleFrame, {
    textData = {text = ""}
  })
  local enable = true
  function moduleFrame:Satisfy()
    return enable
  end
  function moduleFrame:SetChecked(state, trigger)
    return checkButton:SetChecked(state, trigger or true)
  end
  local guideIcon
  function checkButton:SetData(data)
    if data == nil then
      return
    end
    checkButton:UpdateText(data[W_MODULE.ATTRIBUTE.TEXT])
    if data[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] ~= nil then
      if guideIcon == nil then
        guideIcon = W_ICON.CreateGuideIconWidget(checkButton)
        guideIcon:AddAnchor("LEFT", checkButton.textButton, "RIGHT", GUIDE_ICON_INSET, 0)
        local OnEnter = function(self)
          if self.tooltip ~= nil and self.tooltip ~= "" then
            SetTooltip(self.tooltip, self)
          end
        end
        guideIcon:SetHandler("OnEnter", OnEnter)
      end
      guideIcon.tooltip = data[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP]
    end
    checkButton:RemoveAllAnchors()
    if data[W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] == W_MODULE.ANCHOR_ALIGN_TYPE.LEFT then
      checkButton:AddAnchor("LEFT", moduleFrame, 0, 0)
    else
      local offset = -checkButton.textButton:GetWidth() / 2
      if guideIcon ~= nil then
        offset = offset + (-GUIDE_ICON_INSET + -guideIcon:GetWidth()) / 2
      end
      checkButton:AddAnchor("CENTER", moduleFrame, offset, 0)
    end
    if data.mustCheck == true then
      enable = false
      function checkButton:CheckBtnCheckChagnedProc(checked)
        enable = checked
        dialog:ApplyOkButtonEnablement()
      end
    end
    if data.checkChangedProc ~= nil and type(data.checkChangedProc) == "function" then
      if data.mustCheck == true then
        UIParent:DevLog("[CreateWModuleCheckboxBase] checkChangedProc is overrided, check please.")
      end
      checkButton.CheckBtnCheckChagnedProc = data.checkChangedProc
    end
    if data.stamp ~= nil then
      local function OkProc()
        local checked = checkButton:GetChecked()
        if checked then
          UI:SetUIStamp(data.stamp.key, data.stamp.subKey)
        end
      end
      dialog:RegisterModuleOkProc(id, OkProc)
    end
  end
  return checkButton
end
local function CreateWModuleCheckbox(id, dialog)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetExtent(width, FONT_SIZE.MIDDLE)
  local checkButton = CreateWModuleCheckboxBase(id, dialog, moduleFrame)
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    checkButton:SetData(data)
  end
  function moduleFrame:SetEnableModule(enable)
    return checkButton:SetEnableCheckButton(enable)
  end
  function moduleFrame:GetData()
    return checkButton:GetChecked()
  end
  return moduleFrame
end
local ApplyTooltip = function(widget, data)
  if data == nil then
    return
  end
  if type(data) == "string" and data ~= "" then
    widget:ReleaseHandler("OnEnter")
    local OnEnter = function(self)
      if self.tooltip ~= nil and self.tooltip ~= "" then
        SetTooltip(self.tooltip, self)
      end
    end
    widget:SetHandler("OnEnter", OnEnter)
    widget.tooltip = data
  end
  if type(data) == "function" then
    widget:ReleaseHandler("OnEnter")
    widget:SetHandler("OnEnter", data)
  end
end
local function CreateWModuleButtonSet(id, dialog, initData)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] ~= nil then
    width = initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH]
  end
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetExtent(width, FONT_SIZE.MIDDLE)
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    if data.default == true then
      moduleFrame:AddButton("ok", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
        enable = true
      })
      moduleFrame:AddButton("cancel", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
        enable = true
      })
    end
  end
  local buttons = {}
  local firstButton = {}
  local prevButtons = {}
  local datas = {}
  local height = FONT_SIZE.MIDDLE
  local buttonGroup = {}
  function moduleFrame:AddButton(key, data)
    if data == nil then
      return
    end
    if data.text == nil and data.skin == nil then
      UIParent:DevLog(string.format("[CreateWModuleButtonSet] text or skin must be exist key: %s", key))
      return
    end
    if buttons[key] ~= nil then
      UIParent:DevLog(string.format("[CreateWModuleButtonSet] you can't add, because already exist row with a key: %s", key))
      return
    end
    local button
    local buttonSetType = data[W_MODULE.ATTRIBUTE.BUTTON_SET_TYPE]
    if data[W_MODULE.ATTRIBUTE.LAYER] == nil then
      data[W_MODULE.ATTRIBUTE.LAYER] = 0
    end
    local layer = data[W_MODULE.ATTRIBUTE.LAYER]
    if prevButtons[layer] == nil then
      prevButtons[layer] = {}
    end
    if data[W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] == nil then
      data[W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT
    end
    local align = data[W_MODULE.ATTRIBUTE.ANCHOR_ALIGN]
    if buttonSetType == W_MODULE.BUTTON_SET_TYPE.CHECKBOX then
      button = CreateWModuleCheckboxBase(key, dialog, moduleFrame)
      button:SetData(data)
    else
      button = moduleFrame:CreateChildWidget("button", key, 0, true)
      if data[W_MODULE.ATTRIBUTE.TEXT] ~= nil then
        button:SetText(data[W_MODULE.ATTRIBUTE.TEXT])
        if buttonGroup[align] == nil then
          buttonGroup[align] = {}
        end
        if buttonGroup[align][layer] == nil then
          buttonGroup[align][layer] = {}
        end
        table.insert(buttonGroup[align][layer], button)
        AdjustBtnLongestTextWidth(buttonGroup[align][layer])
      end
      if data.skin ~= nil then
        if type(data.skin) ~= "table" then
          button:SetStyle(data.skin)
        else
          ApplyButtonSkin(button, data.skin)
        end
      else
        button:SetStyle("text_default")
      end
      if data.clickFunc ~= nil and type(data.clickFunc) == "function" then
        ButtonOnClickHandler(button, data.clickFunc)
      end
      local anchorTarget = prevButtons[layer][align]
      if data.targetButtonKey ~= nil then
        local newTarget = buttons[data.targetButtonKey]
        if newTarget ~= nil then
          anchorTarget = newTarget
        end
      end
      if align == W_MODULE.ANCHOR_ALIGN_TYPE.LEFT then
        if anchorTarget == nil then
          button:AddAnchor("LEFT", self, 0, 0)
        else
          button:AddAnchor("LEFT", anchorTarget, "RIGHT", 1, 0)
        end
      elseif align == W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT then
        if anchorTarget == nil then
          button:AddAnchor("RIGHT", self, 0, 0)
        else
          button:AddAnchor("RIGHT", anchorTarget, "LEFT", -1, 0)
        end
      elseif align == W_MODULE.ANCHOR_ALIGN_TYPE.CENTER then
        if anchorTarget == nil then
          button:AddAnchor("CENTER", self, 0, 0)
        else
          button:AddAnchor("LEFT", anchorTarget, "RIGHT", 1, 0)
          local width, _ = F_LAYOUT.GetExtentWidgets(firstButton[layer], button)
          firstButton[layer]:RemoveAllAnchors()
          firstButton[layer]:AddAnchor("CENTER", self, (-width + firstButton[layer]:GetWidth()) / 2, 0)
        end
        if firstButton[layer] == nil then
          firstButton[layer] = button
        end
      end
    end
    ApplyTooltip(button, data.tooltip)
    if data.enable ~= nil then
      button:Enable(data.enable)
    end
    if data.visible ~= nil then
      button:Show(data.visible)
    end
    if height < button:GetHeight() then
      height = button:GetHeight()
      self:SetHeight(height)
    end
    prevButtons[layer][align] = button
    datas[key] = data
    button.layer = layer
    if layer ~= 0 then
      button:Show(false)
    end
    buttons[key] = button
    for k, group in pairs(buttonGroup) do
      local autoResizeGroup = {}
      for i, v in ipairs(group) do
        if v:GetText() ~= "" then
          table.insert(autoResizeGroup, v)
        end
      end
      if #autoResizeGroup > 2 then
        AdjustBtnLongestTextWidth(autoResizeGroup)
      end
    end
  end
  function moduleFrame:UpdateButton(key, data)
    if data == nil then
      return
    end
    local target = buttons[key]
    if target == nil then
      UIParent:DevLog(string.format("[CreateWModuleButtonSet] not found widget by key: %s", key))
      return
    end
    local curData = datas[key]
    data[W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = curData[W_MODULE.ATTRIBUTE.ANCHOR_ALIGN]
    data[W_MODULE.ATTRIBUTE.LAYER] = curData[W_MODULE.ATTRIBUTE.LAYER]
    local buttonSetType = data[W_MODULE.ATTRIBUTE.BUTTON_SET_TYPE]
    if buttonSetType == W_MODULE.BUTTON_SET_TYPE.CHECKBOX then
      target:SetData(data)
    else
      if data[W_MODULE.ATTRIBUTE.TEXT] ~= nil then
        target:SetText(data[W_MODULE.ATTRIBUTE.TEXT])
        AdjustBtnLongestTextWidth(buttonGroup[curData[W_MODULE.ATTRIBUTE.ANCHOR_ALIGN]][curData[W_MODULE.ATTRIBUTE.LAYER]])
      end
      if data.clickFunc ~= nil and type(data.clickFunc) == "function" then
        target:ReleaseHandler("OnClick")
        ButtonOnClickHandler(target, data.clickFunc)
      end
    end
    ApplyTooltip(target, data.tooltip)
    if data.enable ~= nil then
      target:Enable(data.enable)
    end
    if data.visible ~= nil then
      target:Show(data.visible)
    end
    if data.skin ~= nil then
      if type(data.skin) ~= "table" then
        target:SetStyle(data.skin)
      else
        ChangeButtonSkin(target, data.skin)
      end
    end
    datas[key] = data
  end
  function moduleFrame:GetButton(key)
    return buttons[key]
  end
  function moduleFrame:GetData(key)
    if key == nil then
      return
    end
    if datas[key] == nil then
      return
    end
    local buttonSetType = datas[key][W_MODULE.ATTRIBUTE.BUTTON_SET_TYPE]
    if buttonSetType == W_MODULE.BUTTON_SET_TYPE.CHECKBOX then
      local target = buttons[key]
      if target ~= nil then
        datas[key][W_MODULE.ATTRIBUTE.CHECKED] = target:GetChecked()
      end
    end
    return datas[key]
  end
  function moduleFrame:ShowLayer(layer, visible)
    for k, b in pairs(buttons) do
      if b.layer == layer then
        b:Show(visible)
      end
    end
  end
  function moduleFrame:ToggleLayer(layer)
    for k, b in pairs(buttons) do
      if b.layer == layer then
        b:Show(true)
      else
        b:Show(false)
      end
    end
  end
  function moduleFrame:Activate(on)
    if on then
      moduleFrame:SetHeight(height)
      moduleFrame:Show(true)
    else
      moduleFrame:Show(false)
      moduleFrame:SetHeight(0)
    end
  end
  return moduleFrame
end
local CreateWModuleIconGroup = function(id, dialog, initData)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] ~= nil then
    width = initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH]
  end
  local defaultIconSize = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_42)
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetExtent(width, defaultIconSize)
  local anchorTarget = moduleFrame
  local scrollWindow
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.HAS_SCROLL] then
    scrollWindow = CreateScrollWindow(moduleFrame, "scrollFrame", 0)
    scrollWindow:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
    scrollWindow:AddAnchor("BOTTOMRIGHT", moduleFrame, 0, 0)
    local height = initData[W_MODULE.ATTRIBUTE.CONTENT_HEIGHT] or defaultIconSize
    moduleFrame:SetHeight(height)
    anchorTarget = scrollWindow.content
  end
  local icons = {}
  local highlightedImgSetted = false
  local function Clear(emptyIconShow, iconInfoCount, maxIconCount)
    for i, v in ipairs(icons) do
      if iconInfoCount < i and i <= maxIconCount then
        v:Init()
        if maxIconCount < i then
          v:Show(false)
        else
          v:Show(emptyIconShow)
        end
      end
    end
  end
  local savedData
  local insetBetweenIcon = F_PREFIX_SIZE:GetDefaultIconGap()
  local originHilightedType
  local function SetUseHighlightedIcon(data)
    savedData[W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON] = data
    if data == nil or data.use ~= true then
      return
    end
    if highlightedImgSetted then
      return
    end
    for i = 1, #icons do
      originHilightedType = data.type or "blue"
      icons[i]:CreateHighlightedImg(originHilightedType)
    end
    highlightedImgSetted = true
  end
  local settedSpecialHighlighted = {}
  local function ClearHighlighedIcon(exceptSpecialSetted)
    if not highlightedImgSetted then
      return
    end
    if exceptSpecialSetted then
      for i = 1, #icons do
        if settedSpecialHighlighted[i] ~= true then
          icons[i]:ShowHighlightedImg(false)
        end
      end
    else
      for i = 1, #icons do
        icons[i]:ShowHighlightedImg(false)
      end
    end
  end
  local function SetSelectHighlightedIcon(data, index)
    savedData[W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON_SELECTED_IDX] = data
    local highlightInfo = savedData[W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON]
    local target = icons[data]
    if data ~= nil and target ~= nil and highlightInfo ~= nil then
      target:OnClickProc("LeftButton")
    end
  end
  local function SetIconInfo(data, index)
    if index == nil then
      return
    end
    local enable = true
    if data ~= nil then
      enable = data
    end
    local target = icons[index]
    if target == nil then
      return
    end
    target:SetInfo(data)
    savedData.iconInfo.info = data
  end
  local function SetIconClickFunc(data)
    if data == nil or type(data) ~= "function" then
      savedData[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] = nil
    else
      savedData[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] = data
    end
  end
  local function SetEnable(data, index)
    if index == nil then
      return
    end
    local enable = true
    if data ~= nil then
      enable = data
    end
    local target = icons[index]
    if target == nil then
      return
    end
    target:Enable(enable)
    if enable then
      target:OverlayInvisible()
    else
      target:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
    end
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    if data.iconInfo == nil and data.maxIconCount == nil then
      return
    end
    savedData = data
    if data.needWidthResfresh then
      moduleFrame:SetWidth(dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2)
    end
    if data.emptyIconShow == nil then
      data.emptyIconShow = true
    end
    local iconInfoCount = data.iconInfo == nil and 0 or #data.iconInfo
    local maxIconCount = data.maxIconCount
    if data.maxIconCount == nil then
      maxIconCount = iconInfoCount
    end
    Clear(data.emptyIconShow, iconInfoCount, maxIconCount)
    if data.newLineCount == nil then
      data.newLineCount = 6
    end
    local iconSize = defaultIconSize
    if data[W_MODULE.ATTRIBUTE.ICON_SIZE] ~= nil then
      iconSize = data[W_MODULE.ATTRIBUTE.ICON_SIZE]
    end
    if data[W_MODULE.ATTRIBUTE.ICON_GAP] ~= nil then
      insetBetweenIcon = data[W_MODULE.ATTRIBUTE.ICON_GAP]
    end
    moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC, data[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC])
    local newLineCount = data.newLineCount
    local maxLineCount = math.ceil(maxIconCount / newLineCount)
    local maxIconCountPerLine = maxIconCount > newLineCount and newLineCount or maxIconCount
    local createdIconCount = #icons
    local currentLineCount = createdIconCount == 0 and 0 or math.ceil(createdIconCount / newLineCount)
    if data.autoResizeByIconInfo == nil then
    end
    local autoResizeByIconInfo = data.autoResizeByIconInfo
    if maxIconCount > createdIconCount then
      for i = createdIconCount + 1, maxIconCount do
        local icon = CreateIconButton(string.format("icon[%d]", i), anchorTarget, data.iconType)
        if data.iconType == "textureWithCoords" then
          local count = anchorTarget:CreateChildWidget("textbox", "count", i, false)
          count:AddAnchor("TOP", icon, "BOTTOM", 0, 3)
          count:SetAutoResize(true)
          count:SetWidth(iconSize)
          count.style:SetColorByKey("default")
          icon.count = count
        end
        if i % newLineCount == 1 then
          if not autoResizeByIconInfo then
            if i == 1 then
              if data[W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] == W_MODULE.ANCHOR_ALIGN_TYPE.LEFT then
                icon:AddAnchor("TOPLEFT", anchorTarget, 0, 0)
              else
                local x = (maxIconCountPerLine - 1) * iconSize / 2 + (maxIconCountPerLine - 1) * insetBetweenIcon / 2
                icon:AddAnchor("TOP", anchorTarget, -x, 0)
              end
            elseif data.iconType ~= "textureWithCoords" then
              icon:AddAnchor("TOPLEFT", icons[i - newLineCount], "BOTTOMLEFT", 0, 5)
            else
              icon:AddAnchor("TOPLEFT", icons[i - newLineCount], "BOTTOMLEFT", 0, 32)
            end
          else
            icon:AddAnchor("LEFT", anchorTarget, 0, 0)
          end
          currentLineCount = currentLineCount + 1
        else
          icon:AddAnchor("LEFT", icons[i - 1], "RIGHT", insetBetweenIcon, 0)
        end
        icon:Init()
        icon:Show(data.emptyIconShow)
        icon:SetExtent(iconSize, iconSize)
        icons[i] = icon
      end
    end
    moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON, data[W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON])
    if data.handlerFunc then
      for _, hv in ipairs(data.handlerFunc) do
        if type(hv.handler) ~= "string" then
          UIParent:Warning("[Lua Error] W_MODULE.TYPES.ICON_GROUP handlerFunc data.name not string")
          return
        end
        if type(hv.func) ~= "function" then
          UIParent:Warning("[Lua Error] W_MODULE.TYPES.ICON_GROUP handlerFunc data.func not function")
          return
        end
        for i, v in ipairs(icons) do
          v:SetHandler(hv.handler, hv.func)
        end
      end
    end
    if iconInfoCount ~= 0 then
      for i, v in ipairs(data.iconInfo) do
        local iconWidget = icons[i]
        iconWidget:Show(true)
        local info = v.info
        moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.ENABLE, v[W_MODULE.ATTRIBUTE.ENABLE], i)
        iconWidget:SetInfo(info)
        if info ~= nil then
          local highlightImgInfo = info.highlightImgInfo
          if highlightImgInfo ~= nil then
            iconWidget:ChangeIconHighlight(highlightImgInfo.type)
            iconWidget:ShowHighlightedImg(highlightImgInfo.show)
            settedSpecialHighlighted[i] = true
          end
        end
        if type(v.stack) == "table" then
          local has = v.stack[1]
          local need = v.stack[2]
          if iconWidget.count ~= nil then
            iconWidget.count:SetText(F_TEXT.SetSlashFormat(tostring(has), tostring(need)))
            iconWidget:SetDisableColorWrap(has ~= 0)
          else
            iconWidget:SetStack(has, need)
          end
        elseif iconWidget.count ~= nil then
          iconWidget.count:SetText(v.stack)
          iconWidget:SetDisableColorWrap(v.stack ~= 0)
        else
          iconWidget:SetStack(v.stack)
        end
        local func = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.DRAG_RECEIVE)
        if func ~= nil then
          local function OnDragReceive(self)
            func(i)
          end
          iconWidget:SetHandler("OnDragReceive", OnDragReceive)
        end
        local highlightInfo = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON)
        function iconWidget:OnClickProc(arg)
          local iconInfo
          if savedData.iconInfo ~= nil then
            iconInfo = savedData.iconInfo[i]
          end
          local func = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC)
          if func ~= nil then
            func(arg, i, iconInfo and iconInfo.info or nil)
          end
          if highlightInfo ~= nil and highlightedImgSetted ~= false then
            ClearHighlighedIcon(true)
            local checker = highlightInfo[W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON_CHECKER]
            if checker ~= nil and (type(checker) ~= "function" or checker(iconInfo) ~= true) then
              return
            end
            iconWidget:ChangeIconHighlight(originHilightedType)
            iconWidget:ShowHighlightedImg(true)
          end
        end
        local updateIconInfoFunc = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.UPDATE_ICON_DATA_FUNC)
        if updateIconInfoFunc ~= nil and type(updateIconInfoFunc) == "function" then
          function iconWidget:procOnEnter(arg)
            local iconInfo
            if savedData.iconInfo ~= nil then
              iconInfo = savedData.iconInfo[i]
            end
            local newInfo = updateIconInfoFunc(iconInfo.info)
            moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.UPDATE_ICON_DATA_FUNC, newInfo, i)
          end
        end
        moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON_SELECTED_IDX, v[W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON_SELECTED_IDX])
      end
      if autoResizeByIconInfo then
        moduleFrame:SetWidth(iconInfoCount * iconSize + (iconInfoCount - 1 * insetBetweenIcon))
      end
    end
    local height = currentLineCount * iconSize + (currentLineCount - 1) * insetBetweenIcon
    if scrollWindow ~= nil then
      scrollWindow:ResetScroll(height)
    else
      moduleFrame:SetHeight(height)
    end
  end
  local partiallyUpdater = {
    [W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON] = SetUseHighlightedIcon,
    [W_MODULE.ATTRIBUTE.UPDATE_ICON_DATA_FUNC] = SetIconInfo,
    [W_MODULE.ATTRIBUTE.ENABLE] = SetEnable,
    [W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] = SetIconClickFunc,
    [W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON_SELECTED_IDX] = SetSelectHighlightedIcon
  }
  function moduleFrame:SetDataPartially(key, value, index)
    if partiallyUpdater[key] == nil then
      return
    end
    partiallyUpdater[key](value, index)
  end
  local partiallyCleaner = {
    [W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON] = ClearHighlighedIcon
  }
  function moduleFrame:ClearPartially(key, value)
    if partiallyCleaner[key] == nil then
      return
    end
    partiallyCleaner[key](value)
  end
  function moduleFrame:GetData()
    return savedData
  end
  function moduleFrame:GetDataPartially(key)
    if savedData == nil then
      return
    end
    return savedData[key]
  end
  function moduleFrame:Clear()
    savedData.iconInfo = nil
    settedSpecialHighlighted = {}
    self:ClearPartially(W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON)
    self:SetData(savedData)
  end
  function moduleFrame:RegisterForClick(arg)
    for i, v in ipairs(icons) do
      v:RegisterForClicks(arg)
    end
  end
  return moduleFrame
end
local function CreateWModuleIconGroupTitleBox(id, dialog, initData)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] ~= nil then
    width = initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH]
  end
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetExtent(width, 30)
  if initData == nil then
    initData = {}
  end
  if initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] == nil then
    initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] = width
  end
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  local iconGroup = CreateWModuleIconGroup("iconGroup", titleBox, initData)
  titleBox:AddBody(iconGroup)
  local savedData
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    titleBox:SetData(data.titleInfo)
    if data.iconGroupInfo ~= nil then
      iconGroup:SetData(data.iconGroupInfo)
    end
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
    savedData = data
  end
  function moduleFrame:SetDataPartially(key, value, index)
    iconGroup:SetDataPartially(key, value, index)
  end
  function moduleFrame:ClearPartially(key)
    iconGroup:ClearPartially(key)
  end
  function moduleFrame:GetData()
    return savedData
  end
  function moduleFrame:Clear()
    iconGroup:Clear()
  end
  return moduleFrame
end
local CreateWModuleEditbox = function(id, parent, initData)
  local width = parent:GetWidth()
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.WIDTH] ~= nil then
    width = initData[W_MODULE.ATTRIBUTE.WIDTH]
  end
  local moduleFrame = parent:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(width)
  local rule
  local showRule = initData == nil and true or initData[W_MODULE.ATTRIBUTE.SHOW_EDITBOX_RULE]
  if showRule ~= false then
    rule = moduleFrame:CreateChildWidget("textbox", "rule", 0, false)
    rule:AddAnchor("TOP", moduleFrame, 0, 0)
    rule:SetWidth(width)
    rule:SetAutoResize(true)
    rule.style:SetColorByKey("default")
  end
  local editbox = W_CTRL.CreateEdit("editbox", moduleFrame)
  editbox:SetWidth(width)
  editbox:SetGuideText(GetUIText(COMMON_TEXT, "input_name_guide"))
  editbox:SetGuideTextInset(EDITBOX_GUIDE_INSET)
  editbox.guideTextStyle:SetColorByKey("guide_text_in_editbox")
  editbox.guideTextStyle:SetAlign(ALIGN_LEFT)
  if initData ~= nil then
    if initData[W_MODULE.ATTRIBUTE.EDIT_DIGIT_ONLY] ~= nil then
      editbox:SetDigit(initData[W_MODULE.ATTRIBUTE.EDIT_DIGIT_ONLY])
    end
    if initData[W_MODULE.ATTRIBUTE.MAX_LETTER] ~= nil then
      editbox:SetMaxTextLength(initData[W_MODULE.ATTRIBUTE.MAX_LETTER])
    end
  end
  if rule ~= nil then
    editbox:AddAnchor("TOP", rule, "BOTTOM", 0, MARGIN.WINDOW_SIDE / 2)
  else
    editbox:AddAnchor("CENTER", moduleFrame, 0, 0)
  end
  function moduleFrame:SetFocusOnEditbox()
    editbox:SetFocus()
  end
  function moduleFrame:SetEnableModule(enable)
    self:Enable(enable, true)
  end
  local needAmendName = {
    [NRT_CHARACTER] = true,
    [NRT_SUMMONS] = true,
    [NRT_FACTION] = false,
    [NRT_FAMILY_TITLE] = false,
    [NRT_CHAT_TAB] = false,
    [NRT_PORTAL] = false,
    [NRT_FAMILY] = false,
    [NRT_CUSTOM] = false,
    [NRT_FACTION_ROLE] = false,
    [NRT_ROSTER_TITLE] = false,
    [NRT_MAX] = false
  }
  local namePolicy = NRT_MAX
  local originName = ""
  local currentAction
  local textChangedProc = initData[W_MODULE.ATTRIBUTE.EDIT_TEXT_CHANGED_PROC]
  local minLetter = initData[W_MODULE.ATTRIBUTE.MIN_LETTER] or 1
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    local policy = data.namePolicy
    local action = data.action
    local name = data.name
    if action == "change" and name == nil then
      UIParent:DevLog(string.format("[WINDOW MODULE] edit titlebox need to name, check please. key: %s", key))
    end
    local policyInfo = policy ~= nil and X2Util:GetNamePolicyInfo(policy) or nil
    if policyInfo ~= nil then
      namePolicy = data.namePolicy
    else
      editbox:SetGuideText(GetUIText(COMMON_TEXT, "please_input"))
    end
    currentAction = action
    originName = name
    if policyInfo ~= nil then
      editbox:SetMaxTextLength(policyInfo.max)
    end
    if name ~= nil then
      editbox:SetText(name)
    end
    if rule ~= nil and policyInfo ~= nil then
      rule:SetText(F_TEXT.GetLimitInfoText(policyInfo))
      local _, yOffset = F_LAYOUT.GetExtentWidgets(rule, editbox)
      moduleFrame:SetHeight(yOffset)
    else
      moduleFrame:SetHeight(editbox:GetHeight())
    end
  end
  local enable = false
  local dialog = initData ~= nil and initData.dialog or nil
  local function OnTextChanged(self)
    if policyInfo and needAmendName[namePolicy] then
      editbox:CheckNamePolicy(namePolicy)
    end
    if textChangedProc ~= nil then
      textChangedProc(editbox:GetText())
    end
    local text = self:GetText()
    if currentAction == "change" and text == originName then
      enable = false
      if dialog ~= nil then
        dialog:ApplyOkButtonEnablement()
      end
      return
    end
    if policyInfo ~= nil then
      enable = X2Util:IsValidName(text, namePolicy)
    else
      enable = string.len(text) >= minLetter
    end
    if dialog ~= nil then
      dialog:ApplyOkButtonEnablement()
    end
  end
  editbox:SetHandler("OnTextChanged", OnTextChanged)
  local function OnEnterPressed()
    if dialog ~= nil and dialog.ExecuteOk ~= nil then
      dialog:ExecuteOk()
    end
  end
  editbox:SetHandler("OnEnterPressed", OnEnterPressed)
  local function SetText(value)
    editbox:SetText(value)
  end
  local partiallyUpdater = {
    [W_MODULE.ATTRIBUTE.TEXT] = SetText
  }
  function moduleFrame:SetDataPartially(key, value)
    if partiallyUpdater[key] == nil then
      return
    end
    partiallyUpdater[key](value)
  end
  local partiallyGetter = {
    [W_MODULE.ATTRIBUTE.TEXT] = function()
      return editbox:GetText()
    end
  }
  function moduleFrame:GetDataPartially(key)
    if partiallyGetter[key] == nil then
      return
    end
    return partiallyGetter[key]()
  end
  function moduleFrame:GetModuleOkProcData()
    return moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT)
  end
  function moduleFrame:Satisfy()
    return enable
  end
  return moduleFrame
end
local function CreateWModuleEditboxTitleBox(id, dialog)
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  local initData = {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = moduleFrame:GetWidth()
  }
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  local editboxFrame = CreateWModuleEditbox("editboxFrame", titleBox, {
    dialog = (initData == nil or initData.isDialog ~= false) and dialog or nil,
    [W_MODULE.ATTRIBUTE.WIDTH] = titleBox:GetContentWidth()
  })
  editboxFrame:SetFocusOnEditbox()
  titleBox:AddBody(editboxFrame)
  moduleFrame:SetHeight(titleBox:GetHeight())
  local titleByActions = {
    create = GetUIText(COMMON_TEXT, "name_to_create"),
    change = GetUIText(COMMON_TEXT, "name_to_change"),
    delegate = GetUIText(COMMON_TEXT, "name_to_delegate"),
    delete = GetUIText(COMMON_TEXT, "name_to_delete"),
    save = GetUIText(COMMON_TEXT, "name_to_save"),
    report = GetUIText(COMMON_TEXT, "report_target")
  }
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    titleBox:SetData({
      title = titleByActions[data.action] or ""
    })
    editboxFrame:SetData(data)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:GetDataPartially(key)
    return editboxFrame:GetDataPartially(key)
  end
  function moduleFrame:SetDataPartially(key, value)
    return editboxFrame:SetDataPartially(key, value)
  end
  function moduleFrame:GetModuleOkProcData()
    return editboxFrame:GetModuleOkProcData()
  end
  function moduleFrame:Satisfy()
    return editboxFrame:Satisfy()
  end
  return moduleFrame
end
local CreateWModuleSlider = function(id, dialog)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  local sliderbar = CreateSlider("sliderbar", moduleFrame)
  sliderbar.controlType = "sliderbar"
  sliderbar:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
  local sliderLabel = W_CTRL.CreateLabel("sliderLabel", sliderbar)
  sliderLabel:SetExtent(30, 20)
  sliderLabel:AddAnchor("LEFT", sliderbar, "RIGHT", 5, 0)
  sliderLabel.style:SetColorByKey("blue")
  sliderLabel.style:SetFontSize(FONT_SIZE.LARGE)
  sliderbar.sliderLabel = sliderLabel
  local pointLabel1 = W_CTRL.CreateLabel("pointLabel1", sliderbar)
  pointLabel1:SetHeight(15)
  pointLabel1:SetAutoResize(true)
  pointLabel1.style:SetFontSize(FONT_SIZE.SMALL)
  sliderbar.pointLabel1 = pointLabel1
  pointLabel1:AddAnchor("TOPLEFT", sliderbar, "BOTTOMLEFT", 0, 3)
  local pointLabel2 = W_CTRL.CreateLabel("pointLabel2", sliderbar)
  pointLabel2:SetHeight(15)
  pointLabel2:SetAutoResize(true)
  pointLabel2.style:SetFontSize(FONT_SIZE.SMALL)
  sliderbar.pointLabel2 = pointLabel2
  pointLabel2:AddAnchor("TOPRIGHT", sliderbar, "BOTTOMRIGHT", 0, 3)
  sliderbar:SetExtent(width - 35, 26)
  moduleFrame:SetExtent(width, 44)
  function sliderbar:OnSliderChanged(arg)
    sliderLabel:SetText(tostring(math.floor(self:GetValue() or 0)))
  end
  sliderbar:SetHandler("OnSliderChanged", sliderbar.OnSliderChanged)
  local enable = true
  function moduleFrame:Satisfy()
    return enable
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    if data.curValue == nil or data.minValue == nil or data.maxValue == nil then
      return
    end
    if data.enable ~= nil then
      enable = data.enable
    end
    sliderbar:SetMinMaxValues(tonumber(data.minValue), tonumber(data.maxValue))
    sliderbar:SetMinThumbLength(12)
    sliderbar:SetInitialValue(tonumber(data.curValue))
    sliderbar.sliderLabel:SetText(tostring(data.curValue))
    sliderbar.pointLabel1:SetText(tostring(data.minValue))
    sliderbar.pointLabel2:SetText(tostring(data.maxValue))
  end
  function moduleFrame:GetModuleOkProcData()
    return math.floor(sliderbar:GetValue() or 0)
  end
  return moduleFrame
end
local function CreateWModuleSliderTitleBox(id, dialog)
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  local initData = {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = moduleFrame:GetWidth()
  }
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  local sliderbar = CreateWModuleSlider("slider", titleBox)
  titleBox:AddBody(sliderbar)
  function moduleFrame:Satisfy()
    return sliderbar:Satisfy()
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    if data.title == nil or data.curValue == nil or data.minValue == nil or data.maxValue == nil then
      return
    end
    titleBox:SetData({
      title = data.title
    })
    sliderbar:SetData({
      curValue = data.curValue,
      minValue = data.minValue,
      maxValue = data.maxValue
    })
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:GetModuleOkProcData()
    return sliderbar:GetModuleOkProcData()
  end
  return moduleFrame
end
local CreateWModuleCharacterNameLabel = function(id, dialog)
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  local name = CreateCacheCharacterNameLabel("name", moduleFrame, true)
  name:AddAnchor("CENTER", moduleFrame, 0, 0)
  name.style:SetColorByKey("blue")
  moduleFrame:SetExtent(dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2, name:GetHeight())
  function moduleFrame:SetData(data)
    if data == nil then
      name:ClearValue()
      return
    end
    name:SetValue(data.nameCacheQueryId, data.name)
  end
  return moduleFrame
end
local CreateWModuleRadioGroup = function(id, dialog, initData)
  if initData == nil then
    return
  end
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  local radioGroupType = initData[W_MODULE.ATTRIBUTE.RADIO_GROUP_TYPE] or "vertical"
  local radioGroup = CreateRadioGroup(id, moduleFrame, radioGroupType)
  radioGroup:SetWidth(initData[W_MODULE.ATTRIBUTE.WIDTH] or dialog:GetWidth())
  radioGroup:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
  local savedData = {}
  local function CheckSelectIndex(data)
    if data ~= nil then
      radioGroup:Check(data)
      savedData[W_MODULE.ATTRIBUTE.SELECT_INDEX] = data
      return
    end
    local settable = 1
    local prevData = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.SELECT_INDEX)
    if prevData ~= nil then
      settable = prevData
    end
    radioGroup:Check(settable)
    savedData[W_MODULE.ATTRIBUTE.SELECT_INDEX] = settable
  end
  local function SetDataInRadioGroup(data)
    if data == nil then
      return
    end
    if type(data) ~= "table" then
      return
    end
    savedData[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = data
    radioGroup:SetData(data)
    moduleFrame:SetExtent(radioGroup:GetExtent())
  end
  local function SetRadioGroupEnable(data)
    if data == nil then
      return
    end
    radioGroup:Enable(data, true)
  end
  local function SetHandlerOnRadioChanged(data)
    if data == nil then
      return
    end
    if type(data) ~= "function" then
      return
    end
    radioGroup:SetHandler("OnRadioChanged", data)
    savedData[W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = data
  end
  local function RadioEnableIndex(data)
    if data == nil or type(data) ~= "table" then
      return
    end
    if data.index == nil or data.enable == nil then
      return
    end
    radioGroup:EnableIndex(data.index, data.enable)
  end
  local function RadioShowIndex(data)
    if data == nil or type(data) ~= "table" then
      return
    end
    if data.index == nil or data.show == nil then
      return
    end
    radioGroup:ShowIndex(data.index, data.show)
  end
  local partiallyUpdater = {
    [W_MODULE.ATTRIBUTE.SELECT_INDEX] = CheckSelectIndex,
    [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = SetDataInRadioGroup,
    [W_MODULE.ATTRIBUTE.RADIO_GROUP_ENABLE] = SetRadioGroupEnable,
    [W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = SetHandlerOnRadioChanged,
    [W_MODULE.ATTRIBUTE.RADIO_ENABLE_INDEX] = RadioEnableIndex,
    [W_MODULE.ATTRIBUTE.RADIO_SHOW_INDEX] = RadioShowIndex
  }
  function moduleFrame:SetDataPartially(key, value)
    if partiallyUpdater[key] == nil then
      return
    end
    partiallyUpdater[key](value)
  end
  function moduleFrame:GetDataPartially(key)
    if savedData == nil then
      return
    end
    return savedData[key]
  end
  function moduleFrame:GetCheckedData()
    return radioGroup:GetCheckedData()
  end
  function moduleFrame:GetData()
    return savedData
  end
  function moduleFrame:GetIndexByValue(value)
    return radioGroup:GetIndexByValue(value)
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    if data[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] ~= nil then
      moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA, data[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA])
    end
    if data[W_MODULE.ATTRIBUTE.SELECT_INDEX] ~= nil then
      moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.SELECT_INDEX, data[W_MODULE.ATTRIBUTE.SELECT_INDEX])
    end
    moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC, data[W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC])
    moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_ENABLE_INDEX, data[W_MODULE.ATTRIBUTE.RADIO_ENABLE_INDEX])
    moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_SHOW_INDEX, data[W_MODULE.ATTRIBUTE.RADIO_SHOW_INDEX])
  end
  moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA, initData[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA])
  moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_ENABLE, initData[W_MODULE.ATTRIBUTE.RADIO_GROUP_ENABLE])
  moduleFrame:SetDataPartially(W_MODULE.ATTRIBUTE.SELECT_INDEX, initData[W_MODULE.ATTRIBUTE.SELECT_INDEX] or 1)
  moduleFrame:SetExtent(radioGroup:GetExtent())
  return moduleFrame
end
local function CreateWModuleRadioGroupTitlebox(id, dialog, initData)
  if initData == nil then
    return
  end
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  if initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] == nil then
    initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] = moduleFrame:GetWidth()
  end
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  initData[W_MODULE.ATTRIBUTE.WIDTH] = titleBox:GetContentWidth()
  local rgModule = CreateWModuleRadioGroup(string.format("%s.rgModule", id), titleBox, initData)
  titleBox:AddBody(rgModule)
  moduleFrame:SetHeight(titleBox:GetHeight())
  function moduleFrame:GetCheckedData()
    return rgModule:GetCheckedData()
  end
  function moduleFrame:GetIndexByValue(value)
    return rgModule:GetIndexByValue(value)
  end
  function moduleFrame:SetDataPartially(key, value)
    rgModule:SetDataPartially(key, value)
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    titleBox:SetData(data.titleInfo)
    rgModule:SetData(data)
  end
  function moduleFrame:Refresh()
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  return moduleFrame
end
local CreateWModuleRemainTime = function(id, dialog, initData)
  local width = dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2 - 30
  local moduleFrame = W_BAR.CreateStatusBar(id, dialog, "moduleRemainTime")
  moduleFrame:SetWidth(width)
  local timeStr = moduleFrame:CreateChildWidget("label", "timeStr", 0, true)
  timeStr:SetAutoResize(true)
  timeStr:SetHeight(FONT_SIZE.MIDDLE)
  timeStr:AddAnchor("CENTER", moduleFrame, 0, 0)
  local function Set(limit)
    limit = math.ceil(limit / 1000) * 1000
    moduleFrame:SetValue(limit)
    timeStr:SetText(FormatTime(limit, false))
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    local limit = data[W_MODULE.ATTRIBUTE.LIMIT] == nil and data[W_MODULE.ATTRIBUTE.TIME] or data[W_MODULE.ATTRIBUTE.LIMIT]
    local cur = data[W_MODULE.ATTRIBUTE.TIME]
    self:SetMinMaxValues(0, limit)
    Set(cur)
    local elapsed = 0
    function moduleFrame:OnUpdate(dt)
      cur = cur - dt
      if cur < 0 then
        Set(0)
        if dialog.OnTimeOut ~= nil then
          dialog:OnTimeOut()
        end
        self:Stop()
        return
      end
      elapsed = elapsed + dt
      if elapsed < 1000 then
        return
      end
      Set(cur)
      elapsed = 0
    end
    self:Start()
  end
  function moduleFrame:Start()
    self:SetHandler("OnUpdate", self.OnUpdate)
  end
  function moduleFrame:Stop()
    self:ReleaseHandler("OnUpdate")
  end
  return moduleFrame
end
local CreateWModuleEditboxMultiline = function(id, dialog, initData)
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  local width = dialog:GetWidth()
  local moduleWidth = width
  local bg
  if initData[W_MODULE.ATTRIBUTE.SHOW_BG] then
    bg = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new", "background")
    bg:SetTextureColor("default")
    bg:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
    bg:AddAnchor("BOTTOMRIGHT", moduleFrame, 0, 0)
    width = width - 20
  end
  if initData[W_MODULE.ATTRIBUTE.USE_WINDOW_MARGIN] then
    width = width - MARGIN.WINDOW_SIDE * 2
    moduleWidth = moduleWidth - MARGIN.WINDOW_SIDE * 2
  end
  local editbox = W_CTRL.CreateMultiLineEdit("editboxMultiline", moduleFrame)
  editbox:AddAnchor("TOP", moduleFrame, 0, bg and 10 or 0)
  editbox:SetGuideText(GetUIText(COMMON_TEXT, "introduce_guide_text"))
  local numberOfLetter = moduleFrame:CreateChildWidget("label", "numberOfLetter", 0, true)
  numberOfLetter:SetAutoResize(true)
  numberOfLetter:SetHeight(FONT_SIZE.MIDDLE)
  numberOfLetter.style:SetColorByKey("default")
  numberOfLetter:AddAnchor("TOPRIGHT", editbox, "BOTTOMRIGHT", 0, 5)
  local heightPreset = {
    [0] = {
      [WINDOW_WIDTH_350] = DEFAULT_SIZE.EDIT_HEIGHT,
      [WINDOW_WIDTH_450] = DEFAULT_SIZE.EDIT_HEIGHT
    },
    [24] = {
      [WINDOW_WIDTH_350] = DEFAULT_SIZE.EDIT_HEIGHT,
      [WINDOW_WIDTH_450] = DEFAULT_SIZE.EDIT_HEIGHT
    },
    [50] = {
      [WINDOW_WIDTH_350] = 65,
      [WINDOW_WIDTH_450] = 60
    },
    [100] = {
      [WINDOW_WIDTH_350] = 105,
      [WINDOW_WIDTH_450] = 90
    },
    [200] = {
      [WINDOW_WIDTH_350] = 174,
      [WINDOW_WIDTH_450] = 135
    }
  }
  local maxLetter = 0
  local function Init()
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.WIDTH] ~= nil then
      width = initData[W_MODULE.ATTRIBUTE.WIDTH]
    end
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.MAX_LETTER] ~= nil and initData[W_MODULE.ATTRIBUTE.MAX_LETTER] > 0 then
      maxLetter = initData[W_MODULE.ATTRIBUTE.MAX_LETTER]
    end
    local windowWidthPreset = WINDOW_WIDTH_350
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] ~= nil then
      windowWidthPreset = initData[W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET]
    end
    local height = heightPreset[maxLetter][windowWidthPreset]
    if height == nil then
      height = 0
    end
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.ON_KEY_DOWN_PROC] ~= nil then
      local function OnKeyDown()
        local procFunc = initData[W_MODULE.ATTRIBUTE.ON_KEY_DOWN_PROC]
        if procFunc ~= nil then
          procFunc()
        end
      end
      editbox:SetHandler("OnKeyDown", OnKeyDown)
    end
    numberOfLetter:SetText(F_TEXT.SetSlashFormat(0, maxLetter))
    editbox:SetExtent(width, height)
    editbox:SetMaxTextLength(maxLetter)
    local _, yOffset = F_LAYOUT.GetExtentWidgets(editbox, numberOfLetter)
    if bg then
      yOffset = yOffset + 20
    end
    moduleFrame:SetExtent(moduleWidth, yOffset)
  end
  Init()
  function moduleFrame:GetText()
    return editbox:GetText()
  end
  local partiallyGetter = {
    [W_MODULE.ATTRIBUTE.TEXT] = function()
      return editbox:GetText()
    end
  }
  function moduleFrame:GetDataPartially(key)
    if partiallyGetter[key] == nil then
      return
    end
    return partiallyGetter[key]()
  end
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    local text = data[W_MODULE.ATTRIBUTE.TEXT]
    if text ~= nil then
      editbox:SetText(text)
    end
  end
  function moduleFrame:SetReadOnly(on)
    editbox:SetReadOnly(on)
    editbox:Enable(not on)
    editbox.bg:Show(not on)
    numberOfLetter:Show(not on)
  end
  local function OnTextChanged(self)
    numberOfLetter:SetText(F_TEXT.SetSlashFormat(self:GetTextLength(), maxLetter))
  end
  editbox:SetHandler("OnTextChanged", OnTextChanged)
  return moduleFrame
end
local function CreateWModuleEditboxMultilineTitleBox(id, dialog, initData)
  if initData == nil then
    return
  end
  local moduleFrame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(dialog:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  if initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] == nil then
    initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] = moduleFrame:GetWidth()
  end
  local titleBox = CreateWModuleTitleBox(string.format("%s.titleBox", id), moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  if initData[W_MODULE.ATTRIBUTE.WIDTH] == nil then
    initData[W_MODULE.ATTRIBUTE.WIDTH] = titleBox:GetContentWidth()
  end
  local editboxMultiline = CreateWModuleEditboxMultiline("editboxMultiline", titleBox, initData)
  titleBox:AddBody(editboxMultiline)
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    titleBox:SetData(data.titleInfo)
    editboxMultiline:SetData(data)
    titleBox:Refresh()
    moduleFrame:SetHeight(titleBox:GetHeight())
  end
  function moduleFrame:GetDataPartially(key)
    return editboxMultiline:GetDataPartially(key)
  end
  return moduleFrame
end
LISTCTRL_DATA_FORMAT = {
  KEY = 1,
  CHECK_DATA = 2,
  DATA = 3
}
local CreateWModuleListCtrl = function(id, dialog, initData)
  local frame = dialog:CreateChildWidget("emptywidget", id, 0, true)
  local listCtrl = frame:CreateChildWidgetByType(UOT_LIST_CTRL, "listCtrl", 0, true)
  local pageCtrl, scrollCtrl, radioGroup, allCheckbox
  local datas = {}
  local selectedDataInfo = {index = 0, key = nil}
  local topDataIndex = 1
  local useCheckBox = false
  local OnSliderChangedProc
  function frame:GetRowCount()
    if listCtrl.items == nil then
      return 0
    end
    return #listCtrl.items
  end
  local function GetRowCount()
    return frame:GetRowCount()
  end
  local function GetColumnCount()
    if listCtrl.column == nil then
      return 0
    end
    return #listCtrl.column
  end
  function frame:GetColumn(index)
    if #listCtrl.column == 0 then
      return
    end
    return listCtrl.column[index]
  end
  function frame:GetRow(index)
    if #listCtrl.items == 0 then
      return
    end
    return listCtrl.items[index]
  end
  local function GetRow(index)
    return frame:GetRow(index)
  end
  local function GetSubItem(rowIndex, columnIndex)
    local row = frame:GetRow(rowIndex)
    if row == nil then
      return
    end
    return row.subItems[columnIndex]
  end
  local function GetSubItemCount()
    local row = GetRow(1)
    if row == nil then
      return
    end
    return #row.subItems
  end
  local function GetData(dataIndex)
    if dataIndex == nil or dataIndex == 0 then
      return
    end
    return datas[dataIndex]
  end
  local function GetDataCount()
    return #datas
  end
  local function GetDataByKey(key)
    for i, v in ipairs(datas) do
      if v[LISTCTRL_DATA_FORMAT.KEY] == key then
        return v
      end
    end
  end
  local function GetIndexByViewIndex(viewIndex)
    if viewIndex == nil or viewIndex == 0 then
      return
    end
    return topDataIndex + viewIndex - 1
  end
  local function GetColumnData(dataIndex)
    local data = GetData(dataIndex)
    if data == nil then
      return
    end
    return data[LISTCTRL_DATA_FORMAT.DATA]
  end
  local sortMark
  local useDefaultSortWhenSetData = true
  local defaultSortColumnIndex
  local function CreateSortMark()
    if sortMark ~= nil then
      return
    end
    sortMark = listCtrl:CreateDrawable(TEXTURE_PATH.TAB_LIST, "list_sort_mark_asc", "overlay")
  end
  local function UpdateSorkMark(target, asc)
    if sortMark == nil then
      return
    end
    local key = asc and "list_sort_mark_asc" or "list_sort_mark_des"
    sortMark:SetTextureInfo(key)
    sortMark:RemoveAllAnchors()
    sortMark:AddAnchor("TOP", target, 0, -5)
    sortMark:SetVisible(true)
  end
  local function ClearSortMark()
    if sortMark ~= nil then
      sortMark:SetVisible(false)
    end
  end
  local function RefreshScroll()
    if scrollCtrl == nil then
      return
    end
    local dataCount = GetDataCount()
    if pageCtrl ~= nil then
      local pagePerCount = pageCtrl:GetCountPerPage()
      if dataCount > pagePerCount then
        dataCount = pagePerCount
      end
    end
    frame:SetMinMaxValues(0, dataCount - GetRowCount())
    if initData[W_MODULE.ATTRIBUTE.SHOW_SCROLL] == false then
      scrollCtrl:Show(dataCount > GetRowCount())
    end
  end
  local function Refresh()
    RefreshScroll()
    local rowCount = GetRowCount()
    local colCount = GetColumnCount()
    if rowCount == 0 or colCount == 0 then
      return
    end
    local radioChecked = false
    for i = 1, rowCount do
      local index = GetIndexByViewIndex(i)
      local data = GetData(index)
      local row = GetRow(i)
      local hasData = data ~= nil
      if row.underline ~= nil then
        row.underline:SetVisible(hasData)
      end
      if row.checkbox ~= nil then
        local checked = false
        local enable = true
        if hasData then
          checked = data[LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.CHECKED]
          enable = data[LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.ENABLE]
        end
        row:UpdateCheckbox({
          visible = hasData,
          enable = enable,
          checkedInfo = {checked = checked, trigger = false}
        })
      end
      local partData = GetColumnData(index)
      if radioGroup ~= nil then
        if hasData then
          radioGroup:UpdateValueByIndex(i, partData[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA])
          radioGroup:UpdateIcon(i, partData[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA].icon)
          radioGroup:ShowIndex(i, true)
          if not radioChecked and partData[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA].checked then
            radioChecked = true
          end
        else
          radioGroup:ShowIndex(i, false)
          radioGroup:UpdateIcon(i, nil)
        end
      end
      for j = 1, colCount do
        local subItem = GetSubItem(i, j)
        local column = frame:GetColumn(j)
        local dataSetFunc = column.dataSetFunc
        if hasData then
          if dataSetFunc ~= nil then
            dataSetFunc(subItem, partData)
          else
            subItem:SetText(partData ~= nil and tostring(partData) or "")
          end
        elseif dataSetFunc ~= nil then
          dataSetFunc(subItem, nil)
        else
          subItem:SetText("")
        end
      end
    end
    if allCheckbox ~= nil then
      local total = GetDataCount()
      local notCheckedCount = 0
      local enableCount = 0
      for i = 1, total do
        local data = GetData(i)
        if data[LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.ENABLE] then
          enableCount = enableCount + 1
          if not data[LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.CHECKED] then
            notCheckedCount = notCheckedCount + 1
          end
        end
      end
      allCheckbox:SetChecked(total > 0 and notCheckedCount == 0, false)
      allCheckbox:Enable(enableCount >= 1)
    end
    if radioGroup ~= nil and not radioChecked then
      radioGroup:ReleaseCheck()
    end
    if datas == nil or #datas == 0 then
      ClearSortMark()
    end
  end
  local topDataIndexOffset = 1
  local function GetViewIndexBySelectedIndex(selectedDataIndex)
    local rowCount = GetRowCount()
    local newSelectedIndex = 0
    if scrollCtrl == nil then
      if selectedDataIndex <= rowCount then
        newSelectedIndex = selectedDataIndex
      end
    elseif scrollCtrl ~= nil then
      if selectedDataIndex >= topDataIndex and selectedDataIndex < topDataIndex + rowCount then
        newSelectedIndex = selectedDataIndex - topDataIndex + topDataIndexOffset
      elseif selectedDataIndex < topDataIndex then
        topDataIndex = selectedDataIndex
        frame:SetValue(topDataIndex)
        newSelectedIndex = 1
        Refresh()
      else
        topDataIndex = selectedDataIndex - rowCount + topDataIndexOffset
        frame:SetValue(topDataIndex - topDataIndexOffset)
        newSelectedIndex = rowCount
        Refresh()
      end
    end
    return newSelectedIndex
  end
  local selectedIndex = 0
  local function DeleteAllDatas()
    datas = {}
    selectedIndex = 0
    listCtrl:DeleteAllDatas()
    listCtrl:ClearSelection()
    if allCheckbox ~= nil then
      allCheckbox:SetChecked(false, false)
      allCheckbox:Enable(false)
    end
    for i = 1, GetRowCount() do
      local row = GetRow(i)
      if row ~= nil and row.underline ~= nil then
        row.underline:SetVisible(false)
      end
      if row.checkbox ~= nil then
        row.checkbox:SetChecked(false, false)
        row.checkbox:Enable(true)
      end
    end
    Refresh()
  end
  local function CreateRowCheckbox(row, index)
    local checkbox = CreateCheckButton("checkbox", row)
    checkbox:AddAnchor("LEFT", row, 5, 0)
    row.checkbox = checkbox
    function checkbox:CheckBtnCheckChagnedProc(checked)
      local curIndex = GetIndexByViewIndex(index)
      local curData = datas[curIndex]
      if curData == nil then
        return
      end
      curData[LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.CHECKED] = checked
      local procFunc = initData[W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC]
      if procFunc ~= nil and type(procFunc) == "function" then
        procFunc(checked, curData[LISTCTRL_DATA_FORMAT.DATA])
      end
      if allCheckbox ~= nil then
        if pageCtrl ~= nil then
          local currentPage = pageCtrl:GetCurrentPageIndex()
          local rowCount = GetRowCount()
          local endIndex = topDataIndex + rowCount - 1
          if endIndex > #datas then
            endIndex = #datas
          end
          for i = topDataIndex, endIndex do
            local checkData = datas[i][LISTCTRL_DATA_FORMAT.CHECK_DATA]
            if checkData[W_MODULE.ATTRIBUTE.ENABLE] and not checkData[W_MODULE.ATTRIBUTE.CHECKED] then
              allCheckbox:SetChecked(false, false)
              return
            end
          end
        else
          for i, v in ipairs(datas) do
            local checkData = datas[i][LISTCTRL_DATA_FORMAT.CHECK_DATA]
            if checkData[W_MODULE.ATTRIBUTE.ENABLE] and not checkData[W_MODULE.ATTRIBUTE.CHECKED] then
              allCheckbox:SetChecked(false, false)
              return
            end
          end
        end
        allCheckbox:SetChecked(true, false)
      end
    end
    function row:UpdateCheckbox(data)
      local curIndex = GetIndexByViewIndex(index)
      local rowData = GetData(curIndex)
      if rowData == nil then
        checkbox:Show(false)
        return
      end
      if data == nil then
        return
      end
      local enable = data.enable == nil and true or data.enable
      rowData[LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.ENABLE] = enable
      checkbox:Enable(enable)
      checkbox:Show(data.visible == nil and true or data.visible)
      local checkedInfo = data.checkedInfo
      if checkedInfo ~= nil then
        checkbox:SetChecked(checkedInfo.checked, checkedInfo.trigger)
      end
    end
    function row:GetChecked()
      return checkbox:GetChecked()
    end
    function row:GetCheckboxWidth()
      return checkbox:GetWidth() + 10
    end
  end
  local textureKeyStr = "textureKey"
  local textureColorKeyStr = "textureColorKey"
  local texturePahtKeyStr = "path"
  local textureInsetKeyStr = "textureInset"
  local lineTextureInfo = {
    type_1 = {
      [texturePahtKeyStr] = TEXTURE_PATH.DEFAULT,
      [textureKeyStr] = "line_01",
      [textureColorKeyStr] = "default"
    },
    type_2 = {
      [texturePahtKeyStr] = "ui/battlefield/team_hud.dds",
      [textureKeyStr] = "line",
      [textureColorKeyStr] = "alpha_30"
    }
  }
  local function DrawUnderlineForRow(index, row, type, inset)
    if index == 1 then
      return
    end
    local info = lineTextureInfo[type]
    if info == nil then
      return false
    end
    local leftInset = inset or 0
    local line = row:CreateDrawable(info[texturePahtKeyStr], info[textureKeyStr], "artwork")
    line:AddAnchor("TOPLEFT", row, leftInset, -1)
    line:AddAnchor("TOPRIGHT", row, 0, -1)
    line:SetVisible(false)
    if info[textureColorKeyStr] ~= nil then
      line:SetTextureColor(info[textureColorKeyStr])
    end
    return line
  end
  local rowBgInfo = {
    type_1 = {
      [texturePahtKeyStr] = TEXTURE_PATH.TAB_LIST,
      [textureKeyStr] = "enchant_info_bg",
      [textureColorKeyStr] = "listctrl_myinfo"
    },
    type_2 = {
      [texturePahtKeyStr] = TEXTURE_PATH.DEFAULT,
      [textureKeyStr] = "common_bg",
      [textureColorKeyStr] = nil,
      [textureInsetKeyStr] = {-5, 5}
    },
    type_3 = {
      [texturePahtKeyStr] = TEXTURE_PATH.DEFAULT,
      [textureKeyStr] = "type_12",
      [textureColorKeyStr] = "brown_2"
    },
    type_4 = {
      [texturePahtKeyStr] = TEXTURE_PATH.DEFAULT,
      [textureKeyStr] = "type02_new"
    }
  }
  local function DrawRowBackground(row, type)
    local info = rowBgInfo[type]
    if info == nil then
      return false
    end
    local texture = frame:CreateDrawable(info[texturePahtKeyStr], info[textureKeyStr], "background")
    local lInset = 0
    local rInset = 0
    if info[textureInsetKeyStr] ~= nil then
      lInset = info[textureInsetKeyStr][1]
      rInset = info[textureInsetKeyStr][2]
    end
    texture:AddAnchor("TOPLEFT", row, lInset, 0)
    texture:AddAnchor("BOTTOMRIGHT", row, rInset, 0)
    texture:SetVisible(false)
    if info[textureColorKeyStr] ~= nil then
      texture:SetTextureColor(info[textureColorKeyStr])
    end
    function row:ShowRowBackground(show)
      texture:SetVisible(show)
    end
    function row:ChangeColorRowBackground(colorKey)
      texture:SetTextureColor(colorKey)
    end
  end
  local DefaultListItemSetting = function(subItem)
    if subItem.SetInset == nil or subItem.style == nil then
      return
    end
    subItem.style:SetColorByKey("default")
    subItem:SetInset(5, 0, 5, 0)
    if subItem:GetObjectType() == "label" then
      subItem.style:SetEllipsis(true)
      F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
    end
  end
  local function GetRadioGroupDataByDataIndex(dataIndex)
    local data = GetData(dataIndex)
    if data == nil then
      return
    end
    if data[LISTCTRL_DATA_FORMAT.DATA] == nil then
      return
    end
    return data[LISTCTRL_DATA_FORMAT.DATA][W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA]
  end
  local function GetRadioGroupDataByViewIndex(viewIndex)
    local data = GetData(GetIndexByViewIndex(viewIndex))
    if data == nil then
      return
    end
    if data[LISTCTRL_DATA_FORMAT.DATA] == nil then
      return
    end
    return data[LISTCTRL_DATA_FORMAT.DATA][W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA]
  end
  local function GetStartAndEndIndexInCurrentPage()
    local dataCount = GetDataCount()
    local curPage = pageCtrl:GetCurrentPageIndex()
    local rowCount = GetRowCount()
    local startIndex = (curPage - 1) * rowCount + 1
    local endIndex = startIndex + rowCount - 1
    if dataCount < endIndex then
      endIndex = dataCount
    end
    return startIndex, endIndex
  end
  local prevRaidoCheckedIndex
  local function InsertRows(count, useEventWindow, rowHeight)
    listCtrl:InsertRows(count, useEventWindow)
    local rowCount = #listCtrl.items
    local hasRowLine = initData[W_MODULE.ATTRIBUTE.HAS_ROW_LINE]
    local rowLineInset = initData[W_MODULE.ATTRIBUTE.ROW_LINE_INSET]
    local backgroundType = initData[W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE]
    useCheckBox = initData[W_MODULE.ATTRIBUTE.USE_CHECKBOX]
    local useAllCheckbox = initData[W_MODULE.ATTRIBUTE.USE_ALL_CHECKBOX]
    if not useCheckBox or initData[W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] == nil then
      useAllCheckbox = false
    end
    local useRadioGroup = initData[W_MODULE.ATTRIBUTE.USE_RADIO_GROUP]
    local clickFunc = initData[W_MODULE.ATTRIBUTE.ROW_CLICK_FUNC]
    if useCheckBox and useRadioGroup then
      useCheckBox = false
      useRadioGroup = false
      useAllCheckbox = false
    end
    if useRadioGroup then
      radioGroup = CreateRadioGroup("radioGroup", listCtrl, "vertical", true)
      do
        local gap = rowHeight - radioGroup:GetItemHeight()
        radioGroup:AddAnchor("TOPLEFT", listCtrl.items[1], 0, gap / 2)
        radioGroup:SetGapHeight(gap)
        radioGroup:SetWidth(GetSubItem(1, 1):GetWidth())
        radioGroup:SetMaxColumnCount(1)
        local initRadioData = {}
        for i = 1, count do
          local data = {text = "", value = i}
          table.insert(initRadioData, data)
        end
        radioGroup:SetData(initRadioData)
        radioGroup:Check(1, false)
        local proc = initData[W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC]
        local function OnRadioChanged(self, index, dataValue)
          if prevRaidoCheckedIndex ~= nil then
            local prev = GetRadioGroupDataByDataIndex(prevRaidoCheckedIndex)
            if prev ~= nil then
              prev.checked = false
            end
          end
          local realIndex = GetIndexByViewIndex(index)
          local target = GetRadioGroupDataByDataIndex(realIndex)
          if target == nil then
            return
          end
          target.checked = true
          if proc ~= nil and type(proc) == "function" then
            proc(self, realIndex, dataValue)
          end
          prevRaidoCheckedIndex = realIndex
        end
        radioGroup:SetHandler("OnRadioChanged", OnRadioChanged)
      end
    end
    for i = 1, rowCount do
      local row = listCtrl.items[i]
      if useCheckBox then
        CreateRowCheckbox(row, i)
      end
      if backgroundType ~= nil then
        DrawRowBackground(row, backgroundType)
      end
      for j = 1, #listCtrl.column do
        local column = listCtrl.column[j]
        if column.layoutFunc ~= nil then
          column.layoutFunc(row.subItems[j], row, listCtrl, i)
        else
          DefaultListItemSetting(row.subItems[j])
        end
      end
      if hasRowLine then
        local lineType = initData[W_MODULE.ATTRIBUTE.ROW_LINE_TYPE] == nil and "type_1" or initData[W_MODULE.ATTRIBUTE.ROW_LINE_TYPE]
        row.underline = DrawUnderlineForRow(i, row, lineType, rowLineInset)
      end
      if clickFunc ~= nil and type(clickFunc) == "function" then
        local function OnClick(self, arg)
          local data = GetData(GetIndexByViewIndex(i))
          if data ~= nil then
            clickFunc(moduleFrame, self, arg, data[LISTCTRL_DATA_FORMAT.DATA])
          end
        end
        row:SetHandler("OnClick", OnClick)
      end
    end
    if useAllCheckbox then
      allCheckbox = CreateCheckButton("allCheckbox", listCtrl)
      allCheckbox:AddAnchor("LEFT", frame:GetColumn(1), 5, 4)
      listCtrl.allCheckbox = allCheckbox
      function listCtrl:UpdateVisibleCheckbox(checked)
        for i = 1, rowCount do
          local row = listCtrl.items[i]
          if row.checkbox ~= nil and row.checkbox:IsVisible() and row.checkbox:IsEnabled() then
            row.checkbox:SetChecked(checked)
          end
        end
      end
      function allCheckbox:CheckBtnCheckChagnedProc(checked)
        local startIndex = 1
        local endIndex = GetDataCount()
        if pageCtrl ~= nil then
          startIndex, endIndex = GetStartAndEndIndexInCurrentPage()
        end
        for i = startIndex, endIndex do
          local rowData = GetData(i)
          if rowData[LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.ENABLE] then
            rowData[LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.CHECKED] = checked
          end
        end
        listCtrl:UpdateVisibleCheckbox(checked)
      end
    end
  end
  local DrawLineByColumn = function(index, column)
    if index == 1 then
      return
    end
    local line = column:CreateDrawable(TEXTURE_PATH.DEFAULT, "line_column", "overlay")
    line:AddAnchor("LEFT", column, 0, line:GetHeight() / 2 + 5)
    line:SetTextureColor("default")
  end
  local columnHeight = 0
  local columnTotalWidth = 0
  local columnFontSize = FONT_SIZE.MIDDLE
  local function InsertColumn(name, width, type, layoutFunc, dataSetFunc, tooltipString, sortFuncInfo)
    listCtrl:InsertColumn(width, type)
    columnTotalWidth = columnTotalWidth + width
    local index = #listCtrl.column
    local column = listCtrl.column[index]
    column.layoutFunc = layoutFunc
    column.dataSetFunc = dataSetFunc
    column:SetText(name or "")
    column.style:SetShadow(false)
    ApplyButtonSkin(column, BUTTON_BASIC.LISTCTRL_COLUMN)
    column.style:SetFontSize(columnFontSize)
    if columnHeight > 0 then
      DrawLineByColumn(index, column)
    end
    if tooltipString ~= nil then
      local function OnEnter(self)
        SetTooltip(tooltipString, self)
      end
      column:SetHandler("OnEnter", OnEnter)
    end
    if sortFuncInfo ~= nil then
      CreateSortMark()
      column:Enable(true)
      if defaultSortColumnIndex == nil then
        defaultSortColumnIndex = index
      end
      column.sortFuncAsc = sortFuncInfo[W_MODULE.ATTRIBUTE.SORT_FUNC_ASC]
      column.sortFuncDesc = sortFuncInfo[W_MODULE.ATTRIBUTE.SORT_FUNC_DESC]
      column.manualSortFunc = sortFuncInfo[W_MODULE.ATTRIBUTE.MANUAL_SORT_FUNC]
      column.sortFuncState = W_MODULE.ATTRIBUTE.SORT_FUNC_ASC
      function column:Sort(defaultSort)
        local ascSort = true
        if defaultSort ~= true then
          ascSort = column.sortFuncState == W_MODULE.ATTRIBUTE.SORT_FUNC_ASC
        end
        local sortFunc = ascSort and column.sortFuncAsc or column.sortFuncDesc
        if column.manualSortFunc == true then
          sortFunc()
        else
          table.sort(datas, sortFunc)
        end
        UpdateSorkMark(column, ascSort)
      end
      local function OnClick()
        if datas == nil or #datas == 0 then
          return
        end
        column.sortFuncState = column.sortFuncState == W_MODULE.ATTRIBUTE.SORT_FUNC_ASC and W_MODULE.ATTRIBUTE.SORT_FUNC_DESC or W_MODULE.ATTRIBUTE.SORT_FUNC_ASC
        column:Sort()
        if column.manualSortFunc ~= true then
          Refresh()
        end
      end
      column:SetHandler("OnClick", OnClick)
    else
      column:Enable(false)
    end
  end
  local bgInfo = {
    type_1 = {
      [textureKeyStr] = "type02_new",
      [textureColorKeyStr] = "default"
    },
    type_2 = {
      [textureKeyStr] = "common_bg",
      [textureColorKeyStr] = "bg_02"
    },
    type_3 = {
      [textureKeyStr] = "type02_new_half",
      [textureColorKeyStr] = "red"
    }
  }
  local function BgCreater(type, hasPageCtrl)
    local info = bgInfo[type]
    if info == nil then
      return false
    end
    local bg = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, info[textureKeyStr], "background")
    bg:AddAnchor("TOPLEFT", frame, 0, 0)
    bg:AddAnchor("RIGHT", frame, 0, 0)
    if pageCtrl ~= nil then
      bg:AddAnchor("BOTTOM", listCtrl, 0, 0)
    else
      bg:AddAnchor("BOTTOM", frame, 0, 0)
    end
    local colorKey = info[textureColorKeyStr]
    if colorKey ~= nil then
      bg:SetTextureColor(colorKey)
    end
    return true
  end
  local columnBgInfo = {
    type_1 = {
      [textureKeyStr] = "type02_new_half",
      [textureColorKeyStr] = "title_alpha30"
    },
    type_2 = {
      [textureKeyStr] = "common_bg",
      [textureColorKeyStr] = "middle_brown"
    }
  }
  local columnHeights = {small = 31, large = 36}
  local function ColumnBgCreater(type, columnHeight)
    if columnHeight == 0 then
      return
    end
    local info = columnBgInfo[type]
    if info == nil then
      return
    end
    local bg = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, info[textureKeyStr], "background")
    if info[textureColorKeyStr] ~= nil then
      bg:SetTextureColor(info[textureColorKeyStr])
    end
    bg:AddAnchor("TOPLEFT", frame, 0, 0)
    bg:AddAnchor("TOPRIGHT", frame, 0, 0)
    bg:SetHeight(columnHeight)
  end
  local rowHeights = {
    icon_buff = 32,
    icon_small = 35,
    icon_middle = 42,
    icon_large = 52,
    icon_xlarge = 62,
    text_small = 24,
    text_middle = 27,
    text_large = 35,
    text_xlarge = 43,
    text_multiline = 50
  }
  local rowInsets = {
    icon_small = 8,
    icon_middle = 10,
    icon_large = 16
  }
  local function RowHeightGetter(rowHeightType, rowInsetType)
    local height = rowHeights[rowHeightType]
    if height == nil then
      return 0
    end
    if rowInsetType ~= nil and rowInsets[rowInsetType] ~= nil then
      height = height + rowInsets[rowInsetType]
    end
    return height
  end
  local overClickImgSetter = {
    type_1 = function(listCtrl, overImage, selectedImage)
      overImage:SetTexture(TEXTURE_PATH.TAB_LIST)
      overImage:SetTextureInfo("enchant_info_bg", "listctrl_overed_default")
      listCtrl:SetOveredImageOffset(-15, 0, 10, 0)
      selectedImage:SetTexture(TEXTURE_PATH.TAB_LIST)
      selectedImage:SetTextureInfo("enchant_info_bg", "listctrl_selected_default")
      listCtrl:SetSelectedImageOffset(-15, 0, 10, 0)
    end,
    type_2 = function(listCtrl, overImage, selectedImage)
      overImage:SetTexture(TEXTURE_PATH.DEFAULT_NEW)
      overImage:SetTextureInfo("common_ov", "default")
      selectedImage:SetTexture(TEXTURE_PATH.DEFAULT_NEW)
      selectedImage:SetTextureInfo("bg", "common_selected")
    end,
    type_3 = function(listCtrl, overImage, selectedImage)
      overImage:SetTexture(TEXTURE_PATH.BATTLEFIELD_COMMON_LIST_BUTTON)
      overImage:SetTextureInfo("frame_ov")
      listCtrl:SetOveredImageOffset(1, 2, -1, -3)
      selectedImage:SetTexture(TEXTURE_PATH.BATTLEFIELD_COMMON_LIST_BUTTON)
      selectedImage:SetTextureInfo("frame_on")
      listCtrl:SetSelectedImageOffset(-5, -3, 5, 2)
    end,
    type_4 = function(listCtrl, overImage, selectedImage)
      overImage:SetTexture(TEXTURE_PATH.DEFAULT)
      overImage:SetTextureInfo("slot_ov")
      selectedImage:SetTexture(TEXTURE_PATH.DEFAULT)
      selectedImage:SetTextureInfo("slot_ov")
    end
  }
  local function CreateOverSelectedImage(type)
    local setter = overClickImgSetter[type]
    if setter == nil then
      return
    end
    local overedImage = listCtrl:CreateOveredImage()
    local selectedImage = listCtrl:CreateSelectedImage()
    setter(listCtrl, overedImage, selectedImage)
  end
  local function DrawUnderlineForColumn(columHeight)
    local underline = CreateLine(listCtrl, "TYPE1", "overlay")
    underline:AddAnchor("TOPLEFT", listCtrl, 0, columHeight - 1)
    underline:AddAnchor("TOPRIGHT", frame, -5, columHeight - 1)
    underline:SetTextureColor("default")
  end
  local prevTopDataIndex = 0
  local function Init()
    local hasBg = false
    local hasScroll = initData[W_MODULE.ATTRIBUTE.HAS_SCROLL]
    if hasScroll then
      scrollCtrl = W_CTRL.CreateScroll("scroll", frame)
      local function OnSliderChanged(self, value)
        topDataIndex = math.floor(value) + topDataIndexOffset
        Refresh()
        if selectedIndex > 0 then
          if selectedIndex < topDataIndex or selectedIndex > topDataIndex + (GetRowCount() - 1) then
            listCtrl:Select(-1, false)
          else
            listCtrl:Select(selectedIndex - topDataIndex, false)
          end
        end
        if OnSliderChangedProc ~= nil then
          OnSliderChangedProc(topDataIndex)
        end
        prevTopDataIndex = topDataIndex
        HideTooltip()
      end
      scrollCtrl.vs:SetHandler("OnSliderChanged", OnSliderChanged)
    end
    local useDoubleClick = initData[W_MODULE.ATTRIBUTE.USE_DOUBLE_CLICK] or false
    if useDoubleClick then
      listCtrl:SetUseDoubleClick(true)
    end
    local selChangedProc = initData[W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC]
    if selChangedProc ~= nil and type(selChangedProc) == "function" then
      local function OnSelChanged(self, index, doubleClick)
        if index < 1 then
          return
        end
        selectedIndex = GetIndexByViewIndex(index)
        selChangedProc(selectedIndex, doubleClick, frame)
      end
      listCtrl:SetHandler("OnSelChanged", OnSelChanged)
    end
    local heightOffset = 0
    if initData[W_MODULE.ATTRIBUTE.HAS_PAGE] then
      pageCtrl = W_CTRL.CreatePageControl("pageControl", frame)
      pageCtrl:AddAnchor("BOTTOM", frame, 0, 0)
      do
        local pageChangedProc = initData[W_MODULE.ATTRIBUTE.PAGE_CHANGED_PROC]
        function pageCtrl:ProcOnPageChanged(pageIndex, countPerPage)
          local pagePerCount = self:GetCountPerPage()
          topDataIndex = (pageIndex - 1) * pagePerCount + 1
          local rowCount = GetRowCount()
          if useCheckBox then
            local prevPageIndex = self:GetPrevPageIndex()
            local startIndex = (prevPageIndex - 1) * rowCount + 1
            local endIndex = startIndex + rowCount - 1
            if endIndex > #datas then
              endIndex = #datas
            end
            for i = startIndex, endIndex do
              datas[i][LISTCTRL_DATA_FORMAT.CHECK_DATA][W_MODULE.ATTRIBUTE.CHECKED] = false
            end
            if listCtrl.UpdateVisibleCheckbox ~= nil then
              listCtrl:UpdateVisibleCheckbox(false)
            end
          end
          Refresh()
          if pageChangedProc ~= nil and type(pageChangedProc) == "function" then
            pageChangedProc(pageIndex, countPerPage)
          end
        end
      end
    end
    if initData[W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] ~= nil then
      hasBg = BgCreater(initData[W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE])
    end
    if pageCtrl ~= nil then
      local offset = hasBg and 0 or 5
      heightOffset = pageCtrl:GetHeight() + offset
    end
    if initData[W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] ~= nil then
      columnHeight = columnHeights[initData[W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE]] or 0
    end
    if initData[W_MODULE.ATTRIBUTE.USE_DEFAULT_SORT_WHEN_SET_DATA] ~= nil then
      useDefaultSortWhenSetData = initData[W_MODULE.ATTRIBUTE.USE_DEFAULT_SORT_WHEN_SET_DATA]
    end
    listCtrl:SetHeaderColumnHeight(columnHeight)
    local hasColumnBg = false
    if columnHeight > 0 then
      if initData[W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] ~= nil then
        ColumnBgCreater(initData[W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE], columnHeight)
        hasColumnBg = true
      end
      DrawUnderlineForColumn(columnHeight)
    end
    if initData[W_MODULE.ATTRIBUTE.COLUMN_FONT_SIZE] ~= nil then
      columnFontSize = initData[W_MODULE.ATTRIBUTE.COLUMN_FONT_SIZE]
    end
    if initData[W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] ~= nil then
      CreateOverSelectedImage(initData[W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE])
    end
    local rightOffset = 0
    if scrollCtrl ~= nil then
      local xOffset = hasBg and 10 or 0
      local firstOffset = columnHeight == 0 and (hasBg and 10 or 0) or 10
      local secondOffset = xOffset
      if pageCtrl ~= nil then
        secondOffset = secondOffset + heightOffset + 10
      end
      scrollCtrl:AddAnchor("TOPRIGHT", frame, -xOffset, columnHeight + firstOffset)
      scrollCtrl:AddAnchor("BOTTOMRIGHT", frame, 0, -secondOffset)
      rightOffset = scrollCtrl:GetWidth() + 5
      columnTotalWidth = columnTotalWidth + rightOffset
    end
    local bottomOffset = hasBg and 10 or 0
    if hasBg then
      local firstOffset = hasColumnBg and 0 or 10
      local secondOffset = 10
      if pageCtrl ~= nil then
        secondOffset = secondOffset + heightOffset
      end
      listCtrl:AddAnchor("TOPLEFT", frame, 10, firstOffset)
      listCtrl:AddAnchor("BOTTOMRIGHT", frame, -(10 + rightOffset), -secondOffset)
      columnTotalWidth = columnTotalWidth + 20
    else
      listCtrl:AddAnchor("TOPLEFT", frame, 0, 0)
      listCtrl:AddAnchor("BOTTOMRIGHT", frame, -rightOffset, -heightOffset)
    end
    if initData[W_MODULE.ATTRIBUTE.COLUMN_INFO] ~= nil and type(initData[W_MODULE.ATTRIBUTE.COLUMN_INFO]) == "table" then
      for i, v in ipairs(initData[W_MODULE.ATTRIBUTE.COLUMN_INFO]) do
        InsertColumn(v[W_MODULE.ATTRIBUTE.TEXT], v[W_MODULE.ATTRIBUTE.WIDTH], v[W_MODULE.ATTRIBUTE.LCCIT], v[W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC], v[W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC], v[W_MODULE.ATTRIBUTE.COLUMN_TOOLTIP], v[W_MODULE.ATTRIBUTE.SORT_FUNC_INFO])
      end
    end
    local rowHeight = 0
    if initData[W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] ~= nil then
      if type(initData[W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE]) == "number" then
        rowHeight = initData[W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE]
      else
        rowHeight = RowHeightGetter(initData[W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE], initData[W_MODULE.ATTRIBUTE.ROW_INSET_TYPE])
      end
    end
    local rowCount = initData[W_MODULE.ATTRIBUTE.ROW_COUNT]
    frame:SetExtent(columnTotalWidth, rowCount * rowHeight + columnHeight + heightOffset + bottomOffset)
    InsertRows(rowCount, initData[W_MODULE.ATTRIBUTE.ROW_USE_EVENT_WINDOW] or false, rowHeight)
  end
  Init()
  function frame:EnableColumn(index, enable)
    local column = self:GetColumn(index)
    if column == nil then
      return
    end
    column:Enable(enable)
  end
  function frame:GetSelectedIdx()
    return listCtrl:GetSelectedIdx()
  end
  function frame:GetDataKey(dataIndex)
    if dataIndex == nil or dataIndex == 0 then
      return
    end
    return datas[dataIndex][LISTCTRL_DATA_FORMAT.KEY]
  end
  function frame:GetViewIndex(dataIndex)
    return dataIndex
  end
  function frame:GetDataKeyByViewIndex(index)
    if index == nil then
      return
    end
    return datas[index]
  end
  local partiallyGetter = {
    [W_MODULE.ATTRIBUTE.DATA] = function(option)
      for i, v in ipairs(datas) do
        if v[LISTCTRL_DATA_FORMAT.KEY] == option then
          return v[LISTCTRL_DATA_FORMAT.DATA]
        end
      end
    end,
    [W_MODULE.ATTRIBUTE.CHECKED_DATA_COUNT] = function(option)
      local startIndex = 1
      local endIndex = GetDataCount()
      if option ~= nil and option.only_current_page and pageCtrl ~= nil then
        startIndex, endIndex = GetStartAndEndIndexInCurrentPage()
      end
      local count = 0
      for i = startIndex, endIndex do
        local v = datas[i]
        local checkData = v[LISTCTRL_DATA_FORMAT.CHECK_DATA]
        if checkData[W_MODULE.ATTRIBUTE.CHECKED] then
          count = count + 1
        end
      end
      return count
    end,
    [W_MODULE.ATTRIBUTE.CHECKED_DATA] = function(option)
      local startIndex = 1
      local endIndex = GetDataCount()
      if option ~= nil and option.only_current_page and pageCtrl ~= nil then
        startIndex, endIndex = GetStartAndEndIndexInCurrentPage()
      end
      local out = {}
      for i = startIndex, endIndex do
        local v = datas[i]
        local checkData = v[LISTCTRL_DATA_FORMAT.CHECK_DATA]
        if checkData[W_MODULE.ATTRIBUTE.CHECKED] then
          table.insert(out, v[LISTCTRL_DATA_FORMAT.DATA])
        end
      end
      return out
    end,
    [W_MODULE.ATTRIBUTE.SELECTED_DATA] = function()
      if selectedIndex == 0 then
        return
      end
      return GetData(selectedIndex)[LISTCTRL_DATA_FORMAT.DATA]
    end,
    [W_MODULE.ATTRIBUTE.CURRENT_PAGE] = function()
      if pageCtrl == nil then
        return
      end
      return pageCtrl:GetCurrentPageIndex()
    end,
    [W_MODULE.ATTRIBUTE.TOP_DATA_INDEX] = function()
      return topDataIndex
    end,
    [W_MODULE.ATTRIBUTE.RADIO_SELECTED_DATA] = function()
      if radioGroup == nil then
        return
      end
      local radioSelectData = radioGroup:GetCheckedData()
      if radioSelectData ~= nil then
        local selectedIndex = radioGroup:GetIndexByValue(radioSelectData)
        local rowData
        if selectedIndex ~= nil then
          local rowIndex = topDataIndex + selectedIndex - 1
          if rowIndex <= #datas and datas[rowIndex] ~= nil then
            rowData = datas[rowIndex][LISTCTRL_DATA_FORMAT.DATA]
          end
        end
        return radioSelectData, rowData
      elseif prevRaidoCheckedIndex ~= nil then
        local prev = GetRadioGroupDataByDataIndex(prevRaidoCheckedIndex)
        if prev ~= nil then
          return prev.value, GetData(prevRaidoCheckedIndex)
        end
      end
    end,
    [W_MODULE.ATTRIBUTE.ALL_DATA] = function()
      return datas
    end
  }
  function frame:GetDataPartially(key, option)
    if partiallyGetter[key] == nil then
      return
    end
    return partiallyGetter[key](option)
  end
  local partiallyUpdater = {
    [W_MODULE.ATTRIBUTE.DATA] = function(value)
      local found = false
      for i, v in ipairs(datas) do
        if v[LISTCTRL_DATA_FORMAT.KEY] == value.key then
          v[LISTCTRL_DATA_FORMAT.DATA] = value.data
          found = true
          break
        end
      end
      if found then
        Refresh()
      end
    end,
    [W_MODULE.ATTRIBUTE.SELECT_BY_INDEX] = function(value)
      listCtrl:Select(value.index, value.trigger or true)
    end,
    [W_MODULE.ATTRIBUTE.SELECT_BY_DATA] = function(value)
      local compareFunc = value.compareFunc
      if compareFunc == nil or type(compareFunc) ~= "function" then
        return
      end
      local viewIndex
      for i, v in ipairs(datas) do
        if compareFunc(v[LISTCTRL_DATA_FORMAT.DATA]) then
          viewIndex = GetViewIndexBySelectedIndex(i)
          break
        end
      end
      if viewIndex == nil then
        return
      end
      listCtrl:Select(viewIndex - 1, value.trigger or true)
    end,
    [W_MODULE.ATTRIBUTE.SELECTED_DATA] = function(value)
      local checkFunc = value.checkFunc
      if checkFunc == nil or type(checkFunc) ~= "function" then
        return
      end
      for i, v in ipairs(datas) do
        if checkFunc(v[LISTCTRL_DATA_FORMAT.DATA]) then
          if selectedIndex ~= i then
            listCtrl:Select(GetViewIndexBySelectedIndex(i) - 1, value.trigger or true)
          end
          return
        end
      end
    end,
    [W_MODULE.ATTRIBUTE.CLEAR_SECTION] = function()
      listCtrl:ClearSelection()
    end,
    [W_MODULE.ATTRIBUTE.VIEW_REFRESH] = function(page)
      Refresh()
    end,
    [W_MODULE.ATTRIBUTE.SCROLL_BY_DATA_INDEX] = function(dataIndex)
      frame:SetValue(dataIndex, true)
    end,
    [W_MODULE.ATTRIBUTE.SORT_MARK_INFO] = function(value)
      UpdateSorkMark(listCtrl.column[value.columnIdx], value.ascOrder)
    end
  }
  function frame:SetDataPartially(key, value)
    if partiallyUpdater[key] == nil then
      return
    end
    partiallyUpdater[key](value)
  end
  local function InsertData(key, data)
    local newData
    for i = 1, #datas do
      if datas[i][LISTCTRL_DATA_FORMAT.KEY] == key then
        newData = datas[i]
        break
      end
    end
    if newData == nil then
      newData = {}
      newData[LISTCTRL_DATA_FORMAT.KEY] = key
      table.insert(datas, newData)
    end
    if #datas <= GetRowCount() then
      listCtrl:InsertData(#datas, 1, "")
    end
    newData[LISTCTRL_DATA_FORMAT.DATA] = data
    newData[LISTCTRL_DATA_FORMAT.CHECK_DATA] = {
      [W_MODULE.ATTRIBUTE.CHECKED] = false,
      [W_MODULE.ATTRIBUTE.ENABLE] = true
    }
  end
  function frame:SetData(newData)
    if newData == nil or newData[W_MODULE.ATTRIBUTE.DATA] == nil then
      DeleteAllDatas()
      return
    end
    if newData[W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] then
      DeleteAllDatas()
    end
    local prevDataCount = GetDataCount()
    local newDataCount = 0
    for k, v in pairs(newData[W_MODULE.ATTRIBUTE.DATA]) do
      InsertData(k, v)
      newDataCount = newDataCount + 1
    end
    if useCheckBox and newData[W_MODULE.ATTRIBUTE.CHECK_DATA] ~= nil then
      for k, v in ipairs(newData[W_MODULE.ATTRIBUTE.CHECK_DATA]) do
        local data = GetDataByKey(k)
        if data ~= nil then
          data[LISTCTRL_DATA_FORMAT.CHECK_DATA] = v
        end
      end
    end
    local rowCount = GetRowCount()
    if prevDataCount > newDataCount then
      local endIndex = rowCount
      if prevDataCount < rowCount then
        endIndex = prevDataCount
      end
      local startIndex = newDataCount + 1
      if rowCount >= startIndex then
        for i = startIndex, endIndex do
          listCtrl:DeleteData(datas[i][LISTCTRL_DATA_FORMAT.KEY])
        end
      end
      for i = startIndex, prevDataCount do
        table.remove(datas, i)
      end
    end
    if scrollCtrl ~= nil and pageCtrl ~= nil then
      topDataIndex = 1
      frame:SetValue(0)
      pageCtrl:SetCurrentPage(newData[W_MODULE.ATTRIBUTE.CURRENT_PAGE] or 1, false)
      pageCtrl:SetPageByItemCount(newData[W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] or #datas, newData[W_MODULE.ATTRIBUTE.PAGE_PER_DATA_COUNT] or rowCount)
    elseif scrollCtrl ~= nil then
      if newData[W_MODULE.ATTRIBUTE.NO_REFRESH] ~= true then
        topDataIndex = 1
        frame:SetValue(0)
      end
    elseif pageCtrl ~= nil then
      topDataIndex = 1
      pageCtrl:SetCurrentPage(newData[W_MODULE.ATTRIBUTE.CURRENT_PAGE] or 1, false)
      pageCtrl:SetPageByItemCount(newData[W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] or #datas, newData[W_MODULE.ATTRIBUTE.PAGE_PER_DATA_COUNT] or rowCount)
    end
    if defaultSortColumnIndex ~= nil and useDefaultSortWhenSetData then
      listCtrl.column[defaultSortColumnIndex]:Sort(true)
    end
    if allCheckbox ~= nil then
      allCheckbox:Enable(true)
    end
    if radioGroup ~= nil then
      radioGroup:Show(newData[W_MODULE.ATTRIBUTE.RADIO_GROUP_VISIBLE] == nil and true or newData[W_MODULE.ATTRIBUTE.RADIO_GROUP_VISIBLE])
      local checkIndex = newData[W_MODULE.ATTRIBUTE.SELECT_INDEX] or 1
      radioGroup:Check(checkIndex, true)
      local target = GetRadioGroupDataByDataIndex(checkIndex)
      if target ~= nil then
        target.checked = true
      end
    end
    if newData[W_MODULE.ATTRIBUTE.NO_REFRESH] ~= true then
      Refresh()
    end
  end
  return frame
end
local CreateWModuleCostDetail = function(id, parent, initData)
  local width = parent:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local moduleFrame = parent:CreateChildWidget("emptywidget", id, 0, true)
  local bg = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new", "background")
  bg:SetTextureColor("default")
  bg:AddAnchor("TOPLEFT", moduleFrame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", moduleFrame, 0, 0)
  local line = moduleFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "line_01", "background")
  line:SetTextureColor("beige_50")
  line:AddAnchor("CENTER", moduleFrame, 0, 0)
  local rows = {}
  local rowCount = 2
  local sectionRowCount = 0
  local function Init()
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH] ~= nil then
      width = initData[W_MODULE.ATTRIBUTE.FIXED_WIDTH]
    end
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.ROW_COUNT] ~= nil then
      rowCount = initData[W_MODULE.ATTRIBUTE.ROW_COUNT]
      sectionRowCount = math.ceil(rowCount / 2)
    end
    local titleWidthRatio = 4599075939470750515
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.TITLE_WIDTH_RATIO] ~= nil then
      titleWidthRatio = initData[W_MODULE.ATTRIBUTE.TITLE_WIDTH_RATIO]
    end
    local useItemPoint = false
    if initData ~= nil and initData[W_MODULE.ATTRIBUTE.USE_ITEM_POINT] ~= nil then
      useItemPoint = initData[W_MODULE.ATTRIBUTE.USE_ITEM_POINT]
    end
    local inset = 10
    local function CreateRow(index)
      local valueBoxInset = 2
      local rowWidth = width - MARGIN.WINDOW_SIDE
      local rowHeight = 20
      local row = moduleFrame:CreateChildWidget("emptywidget", "row", index, false)
      row:SetExtent(rowWidth, rowHeight)
      row:Show(true)
      local title = row:CreateChildWidget("label", "title", 0, false)
      title:SetExtent(rowWidth * titleWidthRatio, rowHeight)
      title:AddAnchor("LEFT", row, 0, 0)
      title.style:SetAlign(ALIGN_LEFT)
      title.style:SetColorByKey("default")
      local valueRatio = (1 - titleWidthRatio) / 2
      local value1 = W_MODULE:Create("value1", row, W_MODULE.TYPES.VALUE_BOX, nil, {
        [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false,
        [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
        [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false,
        [W_MODULE.ATTRIBUTE.USE_ITEM_POINT] = useItemPoint
      })
      value1:SetExtent(rowWidth * valueRatio - valueBoxInset, rowHeight)
      value1:AddAnchor("LEFT", title, "RIGHT", 0, 0)
      local value2 = W_MODULE:Create("value2", row, W_MODULE.TYPES.VALUE_BOX, nil, {
        [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false,
        [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
        [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false,
        [W_MODULE.ATTRIBUTE.USE_ITEM_POINT] = useItemPoint
      })
      value2:SetExtent(rowWidth * valueRatio - valueBoxInset, rowHeight)
      value2:AddAnchor("LEFT", value1, "RIGHT", 0, 0)
      if index == 1 then
        row:AddAnchor("TOP", moduleFrame, 0, inset)
      else
        local offset = index == sectionRowCount + 1 and inset or 0
        row:AddAnchor("TOP", rows[index - 1], "BOTTOM", 0, offset)
      end
      function row:Fill(data)
        title:SetText(data.title or "")
        if #data.info == 1 then
          value1:Show(false)
          value2:SetData(data.info[1])
          value2:Show(true)
        else
          value1:SetData(data.info[1])
          value1:Show(true)
          value2:SetData(data.info[2])
          value2:Show(true)
        end
      end
      table.insert(rows, row)
    end
    for i = 1, rowCount do
      CreateRow(i)
    end
    local _, rowHeight = F_LAYOUT.GetExtentWidgets(rows[1], rows[rowCount])
    moduleFrame:SetExtent(width, rowHeight + inset * 2)
    line:SetWidth(width - MARGIN.WINDOW_SIDE)
  end
  Init()
  local maxColumn = 2
  function moduleFrame:SetData(datas)
    if datas == nil then
      return
    end
    if datas[W_MODULE.ATTRIBUTE.VALUE] == nil then
      return
    end
    local processed = {}
    for i = 1, sectionRowCount do
      local totals = {
        title = i == 1 and datas[W_MODULE.ATTRIBUTE.TITLE].total or "",
        info = {}
      }
      local afters = {
        title = i == 1 and datas[W_MODULE.ATTRIBUTE.TITLE].after or "",
        info = {}
      }
      for j = 1, maxColumn do
        local index = i % 2 ~= 0 and i - 1 or i
        local priceInfo = datas[W_MODULE.ATTRIBUTE.VALUE][index + j]
        if priceInfo ~= nil then
          table.insert(totals.info, {
            [W_MODULE.ATTRIBUTE.TYPE] = priceInfo[W_MODULE.ATTRIBUTE.TYPE],
            [W_MODULE.ATTRIBUTE.VALUE] = priceInfo.total,
            [W_MODULE.ATTRIBUTE.PRICE_INFO] = priceInfo[W_MODULE.ATTRIBUTE.PRICE_INFO],
            [W_MODULE.ATTRIBUTE.CURRENCY] = priceInfo[W_MODULE.ATTRIBUTE.CURRENCY],
            [W_MODULE.ATTRIBUTE.ITEM_POINT_INFO] = priceInfo[W_MODULE.ATTRIBUTE.ITEM_POINT_INFO]
          })
          table.insert(afters.info, {
            [W_MODULE.ATTRIBUTE.TYPE] = priceInfo[W_MODULE.ATTRIBUTE.TYPE],
            [W_MODULE.ATTRIBUTE.VALUE] = priceInfo.after,
            [W_MODULE.ATTRIBUTE.PRICE_INFO] = priceInfo[W_MODULE.ATTRIBUTE.PRICE_INFO],
            [W_MODULE.ATTRIBUTE.CURRENCY] = priceInfo[W_MODULE.ATTRIBUTE.CURRENCY],
            [W_MODULE.ATTRIBUTE.ITEM_POINT_INFO] = priceInfo[W_MODULE.ATTRIBUTE.ITEM_POINT_INFO]
          })
        end
      end
      processed[i] = totals
      processed[i + sectionRowCount] = afters
    end
    for i = 1, #rows do
      local info = processed[i]
      if info ~= nil then
        rows[i]:Fill(info)
      end
    end
  end
  return moduleFrame
end
local CreateWModuleCurrencyEditbox = function(id, parent, initData)
  local moduleFrame = parent:CreateChildWidget("emptywidget", id, 0, true)
  local currencyType = CURRENCY_GOLD
  if initData ~= nil and initData[W_MODULE.ATTRIBUTE.CURRENCY] ~= nil then
    currencyType = initData[W_MODULE.ATTRIBUTE.CURRENCY]
  end
  local iconKeys = {
    [CURRENCY_GOLD] = {
      gold = "money_gold",
      silver = "money_silver",
      copper = "money_copper"
    },
    [CURRENCY_IBSLT] = {integer = nil, demical = "ibslt"}
  }
  local maxLengths = {
    [CURRENCY_GOLD] = {
      gold = 7,
      silver = 2,
      copper = 2
    },
    [CURRENCY_IBSLT] = {integer = 6, demical = 1}
  }
  local maxValues = {
    [CURRENCY_IBSLT] = {integer = 999999, demical = 9}
  }
  local defaultWidth = {
    [CURRENCY_IBSLT] = {
      integer = 61,
      demical = {
        [1] = 35,
        [4] = 57
      }
    }
  }
  local function CreateMoneyEdit(id, parent, data)
    local currency = data[W_MODULE.ATTRIBUTE.CURRENCY]
    local detailType = data[W_MODULE.ATTRIBUTE.TYPE]
    local digit = data[W_MODULE.ATTRIBUTE.DIGIT]
    local maxLength = maxLengths[currency][detailType]
    if digit ~= nil then
      maxLength = digit
    end
    local width = defaultWidth[currency][detailType]
    if type(width) == "table" then
      width = width[maxLength]
    end
    local moneyEdit = W_CTRL.CreateEdit(id, parent)
    moneyEdit:SetWidth(width)
    moneyEdit:SetDigit(true)
    moneyEdit:SetDigitEmpty(true)
    moneyEdit:SetMaxTextLength(maxLength)
    local string = ""
    for i = 1, maxLength do
      if string ~= "" then
        string = string.format("%s%s", string, "9")
      else
        string = "9"
      end
    end
    moneyEdit:SetDigitMax(tonumber(string))
    moneyEdit.style:SetAlign(ALIGN_RIGHT)
    local key = iconKeys[currency][detailType]
    local inset = 4
    local rightInset = 2
    if key ~= nil then
      local iconOffset = 4
      local icon = moneyEdit:CreateDrawable(TEXTURE_PATH.MONEY_WINDOW, key, "background")
      icon:AddAnchor("RIGHT", moneyEdit, -iconOffset, 0)
      rightInset = icon:GetWidth() + iconOffset
    end
    moneyEdit:SetInset(inset, 0, rightInset + inset, 0)
    return moneyEdit
  end
  local width = 0
  if currencyType == CURRENCY_GOLD then
  elseif currencyType == CURRENCY_IBSLT then
    do
      local demicalKey = "demical"
      local demicalData = {
        [W_MODULE.ATTRIBUTE.CURRENCY] = currencyType,
        [W_MODULE.ATTRIBUTE.TYPE] = demicalKey
      }
      if initData[W_MODULE.ATTRIBUTE.DIGIT] ~= nil then
        demicalData[W_MODULE.ATTRIBUTE.DIGIT] = initData[W_MODULE.ATTRIBUTE.DIGIT][demicalKey]
      end
      local demical = CreateMoneyEdit(demicalKey, moduleFrame, demicalData)
      demical:AddAnchor("RIGHT", moduleFrame, 0, 0)
      demical:SetPossibleFirstZero(true)
      local dotInset = 1
      local dot = moduleFrame:CreateChildWidget("label", "dot", 0, false)
      dot:SetHeight(demical:GetHeight())
      dot:SetAutoResize(true)
      dot:SetText(".")
      dot.style:SetColorByKey("default")
      dot:AddAnchor("RIGHT", demical, "LEFT", -dotInset, 0)
      local integerKey = "integer"
      local integer = CreateMoneyEdit(integerKey, moduleFrame, {
        [W_MODULE.ATTRIBUTE.CURRENCY] = currencyType,
        [W_MODULE.ATTRIBUTE.TYPE] = integerKey
      })
      integer:AddAnchor("RIGHT", dot, "LEFT", -dotInset, 0)
      width, _ = F_LAYOUT.GetExtentWidgets(integer, demical)
      local function Clear()
        demical:ClearString()
        demical:SetText("0")
        integer:ClearString()
        integer:SetText("0")
      end
      function moduleFrame:SetData(datas)
        if datas == nil then
          Clear()
          return
        end
        if tonumber(datas.integer) > maxValues[CURRENCY_IBSLT].integer then
          datas.integer = tostring(maxValues[CURRENCY_IBSLT].integer)
        end
        if tonumber(datas.demical) > maxValues[CURRENCY_IBSLT].demical then
          datas.demical = tostring(maxValues[CURRENCY_IBSLT].demical)
        end
        integer:SetText(datas.integer)
        demical:SetText(datas.demical)
      end
      function moduleFrame:GetData()
        return {
          integer = integer:GetText(),
          demical = demical:GetText()
        }
      end
      local textChangedProc = initData[W_MODULE.ATTRIBUTE.EDIT_TEXT_CHANGED_PROC]
      if textChangedProc ~= nil then
        local function OnTextChanged(self)
          textChangedProc(moduleFrame:GetData())
        end
        integer:SetHandler("OnTextChanged", OnTextChanged)
        demical:SetHandler("OnTextChanged", OnTextChanged)
      end
    end
  end
  moduleFrame:SetExtent(width, DEFAULT_SIZE.EDIT_HEIGHT)
  return moduleFrame
end
local function CreateWModulePaletteTitlebox(id, parent, initData)
  local width = parent:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local moduleFrame = parent:CreateChildWidget("emptywidget", id, 0, true)
  moduleFrame:SetWidth(width)
  local titleBox = CreateWModuleTitleBox("titleBox", moduleFrame, initData)
  titleBox:AddAnchor("TOP", moduleFrame, 0, 0)
  titleBox:SetData({
    [W_MODULE.ATTRIBUTE.TITLE] = GetUIText(COMMON_TEXT, "palette")
  })
  local palette = W_PALETTE.CreatePalette("palette", titleBox)
  titleBox:AddBody(palette)
  local firstColor
  function moduleFrame:SetData(data)
    if data == nil then
      return
    end
    local setColorProc = data.SetColorProc
    if setColorProc ~= nil and type(setColorProc) == "function" then
      palette.SetColorProc = setColorProc
    end
    local color = data.color
    palette:L_Init(color.r, color.g, color.b)
    if firstColor == nil then
      firstColor = color
    end
  end
  function moduleFrame:GetData()
    local r, g, b = palette:L_GetRGBColor()
    local data = {
      color = {
        r = r,
        g = g,
        b = b
      },
      firstColor = firstColor
    }
    return data
  end
  moduleFrame:SetHeight(titleBox:GetHeight())
  return moduleFrame
end
local moduleCreater = {
  [W_MODULE.TYPES.TEXTBOX] = CreateWModuleTextbox,
  [W_MODULE.TYPES.ICON_VERTICAL] = CreateWModuleIconVertical,
  [W_MODULE.TYPES.VALUE_BOX] = CreateWModuleValueBox,
  [W_MODULE.TYPES.HEADER_TABLE_BASE] = CreateWModuleHeaderTableBase,
  [W_MODULE.TYPES.HEADER_TABLE_A] = CreateWModuleHeaderTableA,
  [W_MODULE.TYPES.CHANGE_BOX_A] = CreateWModuleChangeBoxA,
  [W_MODULE.TYPES.SCROLL_TITLE_BOX] = CreateWModuleScrollTitleBox,
  [W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX] = CreateWModuleIconVerticaltTitleBox,
  [W_MODULE.TYPES.DOUBLE_TITLE_BOX] = CreateWModuleDoubleTitleBox,
  [W_MODULE.TYPES.CHECKBOX] = CreateWModuleCheckbox,
  [W_MODULE.TYPES.HEADER_TABLE_B] = CreateWModuleHeaderTableB,
  [W_MODULE.TYPES.HEADER_TABLE_C] = CreateWModuleHeaderTableC,
  [W_MODULE.TYPES.VALUE_BOX_DIALOG] = CreateWModuleValueBoxDialog,
  [W_MODULE.TYPES.TITLE_BOX] = CreateWModuleTitleBox,
  [W_MODULE.TYPES.BUTTON_SET] = CreateWModuleButtonSet,
  [W_MODULE.TYPES.ICON_GROUP] = CreateWModuleIconGroup,
  [W_MODULE.TYPES.ICON_GROUP_TITLE_BOX] = CreateWModuleIconGroupTitleBox,
  [W_MODULE.TYPES.EDITBOX] = CreateWModuleEditbox,
  [W_MODULE.TYPES.EDITBOX_TITLE_BOX] = CreateWModuleEditboxTitleBox,
  [W_MODULE.TYPES.SLIDER] = CreateWModuleSlider,
  [W_MODULE.TYPES.SLIDER_TITLE_BOX] = CreateWModuleSliderTitleBox,
  [W_MODULE.TYPES.CHARACTER_NAME_LABEL] = CreateWModuleCharacterNameLabel,
  [W_MODULE.TYPES.RADIO_GROUP] = CreateWModuleRadioGroup,
  [W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX] = CreateWModuleRadioGroupTitlebox,
  [W_MODULE.TYPES.REMAIN_TIME] = CreateWModuleRemainTime,
  [W_MODULE.TYPES.EDITBOX_MULTILINE] = CreateWModuleEditboxMultiline,
  [W_MODULE.TYPES.EDITBOX_MULTILINE_TITLE_BOX] = CreateWModuleEditboxMultilineTitleBox,
  [W_MODULE.TYPES.LISTCTRL] = CreateWModuleListCtrl,
  [W_MODULE.TYPES.COST_DETAIL] = CreateWModuleCostDetail,
  [W_MODULE.TYPES.CURRENCY_EDITBOX] = CreateWModuleCurrencyEditbox,
  [W_MODULE.TYPES.PALETTE_TITLE_BOX] = CreateWModulePaletteTitlebox
}
local moduelTypeIndex = 1
function W_MODULE:InitForManagement(wnd)
  local keyStr = "key"
  local widgetStr = "widget"
  local modules = {}
  local moduleOkProcs = {}
  local okButton
  local function GetModule(key)
    for i, v in ipairs(modules) do
      if v[keyStr] == key then
        return v[widgetStr]
      end
    end
  end
  function wnd:RegisterModule(key, module)
    table.insert(modules, {
      [keyStr] = key,
      [widgetStr] = module
    })
  end
  function wnd:RegisterOkButton(widget)
    okButton = widget
  end
  function wnd:ApplyOkButtonEnablement()
    local enable = true
    for i, v in ipairs(modules) do
      if enable == false then
        break
      end
      local widget = v[widgetStr]
      if widget ~= nil and widget.Satisfy ~= nil then
        enable = widget:Satisfy()
      end
    end
    if okButton ~= nil then
      okButton:Enable(enable)
    end
  end
  function wnd:RegisterModuleOkProc(key, func)
    if type(func) ~= "function" then
      return
    end
    moduleOkProcs[key] = func
  end
  function wnd:ApplyModuleOkProc()
    for key, func in pairs(moduleOkProcs) do
      local data
      local module = GetModule(key)
      if module ~= nil and module.GetModuleOkProcData ~= nil then
        data = module:GetModuleOkProcData()
      end
      func(data)
    end
  end
end
function W_MODULE:Create(id, parent, moduleType, data, initData)
  if moduleCreater[moduleType] == nil then
    UIParent:Warning(string.format("[W_MODULE:Create] moduleCreater nil, key: %s/type: %d", id, moduleType))
    return
  end
  local module = moduleCreater[moduleType](id, parent, initData)
  module:SetData(data)
  if parent.RegisterModule ~= nil then
    parent:RegisterModule(id, module)
  end
  function module:GetModuleType()
    return moduleType
  end
  return module
end
function W_MODULE:CreateFundInHand(id, parent, initData)
  if initData == nil then
    return
  end
  local currency = initData[W_MODULE.ATTRIBUTE.CURRENCY]
  local priceInfo = initData[W_MODULE.ATTRIBUTE.PRICE_INFO]
  if currency == nil and priceInfo == nil then
    return
  end
  local showTitle = true
  if initData[W_MODULE.ATTRIBUTE.SHOW_TITLE] ~= nil then
    showTitle = initData[W_MODULE.ATTRIBUTE.SHOW_TITLE]
  end
  local module
  if currency ~= nil then
    if currency ~= CURRENCY_GOLD and currency ~= CURRENCY_AA_POINT then
      return
    end
    local width = 235
    if initData[W_MODULE.ATTRIBUTE.WIDTH] ~= nil then
      width = initData[W_MODULE.ATTRIBUTE.WIDTH]
    end
    module = W_MODULE:Create(id, parent, W_MODULE.TYPES.VALUE_BOX, nil, {
      [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false,
      [W_MODULE.ATTRIBUTE.SHOW_TITLE] = showTitle,
      [W_MODULE.ATTRIBUTE.WIDTH] = width
    })
    if currency == CURRENCY_GOLD then
      do
        local function MoneyEvent(...)
          local data = {
            [W_MODULE.ATTRIBUTE.TYPE] = "fund_in_hand",
            [W_MODULE.ATTRIBUTE.VALUE] = X2Util:GetMyMoneyString()
          }
          module:SetData(data)
        end
        module:SetHandler("OnEvent", function(this, event, ...)
          MoneyEvent(...)
        end)
        module:RegisterEvent("PLAYER_MONEY")
        module:RegisterEvent("ENTERED_WORLD")
        module:RegisterEvent("LEFT_LOADING")
        MoneyEvent()
      end
    else
      do
        local function AAPointEvent(...)
          local data = {
            [W_MODULE.ATTRIBUTE.TYPE] = "cost",
            [W_MODULE.ATTRIBUTE.CURRENCY] = currency,
            [W_MODULE.ATTRIBUTE.VALUE] = X2Util:GetMyAAPointString()
          }
          module:SetData(data)
          if module.Procedure ~= nil then
            module.Procedure()
          end
        end
        module:SetHandler("OnEvent", function(this, event, ...)
          AAPointEvent(...)
        end)
        module:RegisterEvent("PLAYER_AA_POINT")
        AAPointEvent()
      end
    end
  elseif priceInfo ~= nil then
    module = W_MODULE:Create(id, parent, W_MODULE.TYPES.VALUE_BOX, nil, {
      [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false
    })
    module:SetWidth(220)
    local priceType = priceInfo[W_MODULE.ATTRIBUTE.PRICE_TYPE]
    if priceType == PRICE_TYPE_BM_MILEAGE then
      function module:Update()
        local data = {
          [W_MODULE.ATTRIBUTE.TYPE] = "bm_mileage",
          [W_MODULE.ATTRIBUTE.PRICE_INFO] = priceInfo,
          [W_MODULE.ATTRIBUTE.VALUE] = X2Player:GetBmPoint()
        }
        module:SetData(data)
      end
      module:SetHandler("OnEvent", function(this, event, ...)
        module.Update(...)
      end)
      module:RegisterEvent("PLAYER_BM_POINT")
    elseif priceType == PRICE_TYPE_AA_POINT then
      function module:Update(...)
        local data = {
          [W_MODULE.ATTRIBUTE.TYPE] = "aa_point",
          [W_MODULE.ATTRIBUTE.PRICE_INFO] = priceInfo,
          [W_MODULE.ATTRIBUTE.VALUE] = X2Util:GetMyAAPointString()
        }
        module:SetData(data)
      end
      module:SetHandler("OnEvent", function(this, event, ...)
        module.Update(...)
      end)
      module:RegisterEvent("PLAYER_AA_POINT")
    elseif priceType == PRICE_TYPE_AA_CASH or priceType == PRICE_TYPE_AA_BONUS_CASH then
      do
        local isAACash = priceType == PRICE_TYPE_AA_CASH
        function module:Update()
          local data = {
            [W_MODULE.ATTRIBUTE.TYPE] = isAACash and "aa_cash" or "aa_coin",
            [W_MODULE.ATTRIBUTE.PRICE_INFO] = priceInfo,
            [W_MODULE.ATTRIBUTE.VALUE] = isAACash and X2Player:GetMyCash() or X2Player:GetAaCoin()
          }
          module:SetData(data)
        end
        local events = {
          UPDATE_INGAME_SHOP = function(arg)
            if arg ~= "money" then
              return
            end
            module:Update()
          end
        }
        module:SetHandler("OnEvent", function(this, event, ...)
          events[event](...)
        end)
        module:RegisterEvent("UPDATE_INGAME_SHOP")
      end
    end
    module:Update()
  end
  return module
end
function W_MODULE:AnchorOffset(moduleType, prevModuleType)
  if prevModuleType == nil then
    return 0
  end
  if W_MODULE.anchorOffset[moduleType] == nil then
    return 0
  end
  local offset = W_MODULE.anchorOffset[moduleType][prevModuleType]
  if offset == nil then
    return W_MODULE.anchorOffset[moduleType][W_MODULE.DEFAULT_OFFSET_KEY]
  end
  return offset
end
