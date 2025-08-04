local makeOrderWnd
local function ToggleMakeOrder(show, data)
  if show == nil then
    show = makeOrderWnd == nil
  end
  local craftType
  if data ~= nil and data.craftType ~= nil and type(data.craftType) == "number" then
    craftType = data.craftType
  end
  if craftType == nil then
    return
  end
  if show then
    if makeOrderWnd == nil then
      makeOrderWnd = ShowMakeOrderFrame("UIParent", craftType)
      makeOrderWnd:Show(true)
    else
      makeOrderWnd:Show(false)
    end
  elseif makeOrderWnd ~= nil then
    makeOrderWnd:Show(false)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_MAKE_CRAFT_ORDER, ToggleMakeOrder)
function ShowMakeOrderFrame(parent, craftType)
  local wnd = CreateWindow("make_craft_order", parent)
  wnd:EnableHidingIsRemove(true)
  wnd:AddAnchor("CENTER", parent, 0, 0)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450))
  wnd:SetSounds("craft")
  wnd:SetWindowModal(true)
  wnd.craftType = craftType
  local baseInfo = X2Craft:GetCraftBaseInfo(craftType)
  local productInfo = X2Craft:GetCraftProductInfo(craftType)
  local materialInfo = X2Craft:GetCraftMaterialInfo(craftType)
  wnd:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "make_craft_order"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("make_craft_order_desc", F_COLOR.GetColor("blue", true))
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local productTitleBox = W_MODULE:Create("productTitleBox", wnd, W_MODULE.TYPES.TITLE_BOX, {
    title = GetUIText(COMMON_TEXT, "craft_order_item")
  })
  local pInfo = productInfo[1]
  local pItemInfo = X2Item:GetItemInfoByType(pInfo.itemType, NORMAL_ITEM_GRADE, IIK_IMPL)
  local pItemGrade = NORMAL_ITEM_GRADE
  local maxCount, gradable = X2Craft:GetCraftOrderableCount(craftType)
  if not pInfo.useGrade then
    for i, v in ipairs(materialInfo) do
      if v.mainGrade then
        pItemGrade = v.item_info.itemGrade
        break
      elseif v.item_info.item_impl == pItemInfo.item_impl and pItemGrade < v.item_info.itemGrade then
        pItemGrade = v.item_info.itemGrade
      end
    end
  else
    pItemGrade = pInfo.productGrade
  end
  pItemInfo = X2Item:GetItemInfoByType(pInfo.itemType, pItemGrade)
  local productIcon = productTitleBox:AddModule("productIcon", W_MODULE.TYPES.ICON_VERTICAL, {
    itemInfo = pItemInfo,
    stack = pInfo.amount
  }, {
    [W_MODULE.ATTRIBUTE.USE_NAME_BG] = false,
    dialog = wnd,
    width = productTitleBox:GetContentWidth()
  })
  local spinner = W_ETC.CreateSpinner("spinner", productTitleBox, {widthIncludedMaxButton = false})
  productTitleBox:AddBody(spinner, false, {
    {
      myAnchor = "TOP",
      targetAnchor = "BOTTOM",
      x = 0,
      y = 10
    }
  })
  wnd:RegisterStack(productTitleBox)
  local processedIconData = {}
  for i = 1, #materialInfo do
    local mInfo = materialInfo[i]
    local data = {
      info = mInfo.item_info,
      stack = {
        mInfo.count,
        mInfo.amount
      }
    }
    table.insert(processedIconData, data)
  end
  local iconGroupData = {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "material_item")
    },
    iconGroupInfo = {
      iconInfo = processedIconData,
      needWidthResfresh = true,
      maxIconCount = X2Craft:GetCraftingMaterialLimitCount(),
      emptyIconShow = true
    }
  }
  local iconGroup = W_MODULE:Create("iconGroup", wnd, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, iconGroupData)
  wnd:RegisterStack(iconGroup)
  local conditionTableData = {
    title = GetUIText(COMMON_TEXT, "crafter_requirement"),
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
  }
  local conditionTable = W_MODULE:Create("conditionTable", wnd, W_MODULE.TYPES.HEADER_TABLE_B, conditionTableData)
  wnd:RegisterStack(conditionTable)
  local reqMastery = "-"
  if baseInfo.required_actability_type ~= nil and 0 < baseInfo.required_actability_point then
    reqMastery = string.format("%s |,%d;", baseInfo.required_actability_name, baseInfo.required_actability_point)
  end
  conditionTable:AddRow("requireMastery", {
    title = {
      string = GetUIText(CRAFT_TEXT, "require_mastery")
    },
    value = {string = reqMastery}
  })
  conditionTable:AddRow("consumeLp", {
    title = {
      string = GetUIText(COMMON_TEXT, "consume_lp")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
        frame:SetHeight(rowFrame:GetHeight())
        local lpBarFrame = W_BAR.CreateStatusBar("lpBarFrame", frame, "craft")
        lpBarFrame:SetExtent(valueMaxWidth, FONT_SIZE.MIDDLE + 2)
        lpBarFrame:AddAnchor("LEFT", frame, "RIGHT", 0, 0)
        lpBarFrame:SetMinMaxValues(0, 5000)
        lpBarFrame.tip = ""
        lpBarFrame:SetBarColorByKey("grade_request")
        local shadowDeco = lpBarFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "gage_shadow", "artwork")
        lpBarFrame.statusBar:AddAnchorChildToBar(shadowDeco, "TOPLEFT", "TOPRIGHT", 0, 0)
        lpBarFrame.shadowDeco = shadowDeco
        shadowDeco:SetVisible(true)
        local shadowDefault = shadowDeco:GetWidth()
        function lpBarFrame:OnEnter()
          SetTooltip(lpBarFrame.tip, self)
        end
        lpBarFrame:SetHandler("OnEnter", lpBarFrame.OnEnter)
        local valueStr = lpBarFrame:CreateChildWidget("textbox", "valueStr", 0, true)
        valueStr:SetExtent(lpBarFrame:GetWidth(), lpBarFrame:GetHeight())
        valueStr:AddAnchor("CENTER", lpBarFrame, 0, 0)
        valueStr.style:SetFontSize(FONT_SIZE.SMALL)
        frame.valueStr = valueStr
        frame.lpBarFrame = lpBarFrame
        function frame:SetLpInfo(lp)
          frame.lpBarFrame:SetValue(lp)
          frame.valueStr:SetText(F_TEXT.SetSlashFormat(F_TEXT.SetCommaFormat(lp), F_TEXT.SetCommaFormat(5000)))
          local remain = frame.lpBarFrame:GetWidth() * (5000 - lp) / 5000
          frame.lpBarFrame.shadowDeco:SetWidth(math.min(shadowDefault, remain))
          frame.lpBarFrame.shadowDeco:SetVisible(lp > 0)
          lpBarFrame.tip = GetCommonText("craft_order_lp_tooltip", string.format("|,%d;", lp), string.format("|,%d;", 5000), F_COLOR.GetColor("orange", true))
        end
        frame:SetLpInfo(baseInfo.consume_lp)
        return frame
      end
    }
  })
  local costValue = F_CALC.MulNum(X2Craft:GetMinCraftOrderFee(craftType), 1)
  local costBoxData = {
    [W_MODULE.ATTRIBUTE.TYPE] = "min_order_fee",
    [W_MODULE.ATTRIBUTE.VALUE] = costValue
  }
  local costBox = W_MODULE:Create("costBox", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, costBoxData)
  wnd:RegisterStack(costBox)
  function spinner:OnSpinnerValueChangeProc(value)
    local costBoxData = {
      [W_MODULE.ATTRIBUTE.TYPE] = "min_order_fee",
      [W_MODULE.ATTRIBUTE.VALUE] = F_CALC.MulNum(X2Craft:GetMinCraftOrderFee(wnd.craftType), tonumber(value))
    }
    costBox:SetData(costBoxData)
    conditionTable:UpdateRow("consumeLp", {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          valueWidget:SetLpInfo(baseInfo.consume_lp * tonumber(value))
        end
      }
    })
  end
  function wnd:OnHide()
    makeOrderWnd = nil
    wnd.craftType = nil
    X2Craft:StopCraftOrderSkill()
  end
  wnd:SetHandler("OnHide", wnd.OnHide)
  local functionButtons = W_MODULE:Create("functionButtons", wnd, W_MODULE.TYPES.BUTTON_SET)
  wnd:RegisterStack(functionButtons)
  functionButtons:AddButton("orderButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = true,
    clickFunc = function()
      X2Craft:MakeCraftOrderSheet(wnd.craftType, spinner:GetCurValue())
    end
  })
  functionButtons:AddButton("cancelButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = true,
    clickFunc = function()
      wnd:Show(false)
    end
  })
  local function UpdateMaxCount()
    spinner:SetMinMaxValues(1, maxCount)
    if gradable and maxCount == 1 then
      spinner:SetMaxButtonTooltip(GetCommonText("gradable_craft_order_tip"))
    end
    functionButtons:UpdateButton("orderButton", {
      enable = maxCount > 0
    })
  end
  UpdateMaxCount()
  local events = {
    CRAFTING_START = function()
      wnd:Show(false)
    end,
    PLAYER_MONEY = function()
      maxCount, gradable = X2Craft:GetCraftOrderableCount(craftType)
      UpdateMaxCount()
    end,
    CRAFT_STARTED = function()
      wnd:Show(false)
    end,
    CRAFT_ENDED = function()
      wnd:Show(false)
    end,
    CLOSE_CRAFT_ORDER = function()
      wnd:Show(false)
    end,
    UPDATE_CRAFT_ORDER_SKILL = function(key, fired)
      if key ~= "make" then
        return
      end
      local enable = not fired
      spinner:SetEnable(enable)
      if enable then
        local curValue = spinner:GetCurValue()
        UpdateMaxCount()
        spinner:SetValue(curValue, true)
      else
        functionButtons:UpdateButton("orderButton", {enable = false})
      end
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  wnd:ApplyAutoHeightByStack()
  return wnd
end
