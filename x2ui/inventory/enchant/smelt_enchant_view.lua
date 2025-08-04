function CreateResultProb(id, parent, style)
  local result = parent:CreateChildWidget("emptywidget", id, 0, false)
  local labelWidth = parent:GetWidth() / 3
  result:SetExtent(parent:GetWidth(), parent:GetHeight())
  local slotBg = result:CreateDrawable(TEXTURE_PATH.SMELTING_ENCHANT, "slot", "background")
  slotBg:SetExtent(100, 100)
  slotBg:AddAnchor("CENTER", parent, 0, 0)
  result.slotBg = slotBg
  local item = CreateIconButton("item", result)
  item:SetExtent(50, 50)
  item:AddAnchor("CENTER", slotBg, 0, 0)
  result.item = item
  local statusBar = W_BAR.CreateStatusBar("statusBar", result, style)
  statusBar:AddAnchor("BOTTOM", slotBg, 0, 10)
  statusBar:SetMinMaxValues(0, 10)
  result.statusBar = statusBar
  return result
end
function CreateSmeltingResultFrame(id, parent)
  local resultWindow = parent:CreateChildWidget("emptywidget", id, 0, true)
  resultWindow:SetExtent(parent:GetWidth(), 160)
  local listCtrl = W_MODULE:Create("listCtrl", resultWindow, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 1,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 113,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 150,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("great_success"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local resultGreatSuccess = CreateResultProb("resultGreatSuccess", subItem, "item_smelting_prob_yellow")
          resultGreatSuccess:AddAnchor("TOPLEFT", subItem, 0, 5)
          subItem.result = resultGreatSuccess
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil and data[1] ~= nil then
            local info = data[1]
            subItem.result.item:SetInfo(info.item_info)
            subItem.result.itemType = info.item_info.itemType
            subItem.result.item.mainGrade = info.item_info.grade
            subItem.result.statusBar:SetValue(info.prob)
          else
            subItem.result.item:Init()
            subItem.result.statusBar:SetValue(0)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 150,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("success"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local resultSuccess = CreateResultProb("resultSuccess", subItem, "item_smelting_prob_blue")
          resultSuccess:AddAnchor("TOPLEFT", subItem, 0, 5)
          subItem.result = resultSuccess
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil and data[2] ~= nil then
            local info = data[2]
            subItem.result.item:SetInfo(info.item_info)
            subItem.result.itemType = info.item_info.itemType
            subItem.result.item.mainGrade = info.item_info.grade
            subItem.result.statusBar:SetValue(info.prob)
          else
            subItem.result.item:Init()
            subItem.result.statusBar:SetValue(0)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 150,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("failure"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local resultFail = CreateResultProb("resultFail", subItem, "item_smelting_prob_red")
          resultFail:AddAnchor("TOPLEFT", subItem, 0, 5)
          subItem.result = resultFail
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil and data[3] ~= nil then
            local info = data[3]
            subItem.result.item:SetInfo(info.item_info)
            subItem.result.itemType = info.item_info.itemType
            subItem.result.item.mainGrade = info.item_info.grade
            subItem.result.statusBar:SetValue(info.prob)
          else
            subItem.result.item:Init()
            subItem.result.statusBar:SetValue(0)
          end
        end
      }
    }
  })
  listCtrl:AddAnchor("TOPLEFT", resultWindow, 0, 0)
  listCtrl:AddAnchor("BOTTOMRIGHT", resultWindow, 0, 0)
  resultWindow.listCtrl = listCtrl
  return resultWindow
end
function SetViewOfSmeltWindow(tabWindow)
  CreateEnchantTabTitle(tabWindow, GetUIText(COMMON_TEXT, "smelting"))
  local commonWidth = tabWindow:GetWidth()
  local deco = tabWindow:CreateDrawable(TEXTURE_PATH.SMELTING_ENCHANT, "effect", "background")
  deco:AddAnchor("TOP", tabWindow, 0, 40)
  local slotTargetItem = CreateTargetSlot(tabWindow, GetCommonText("smelting_target_item"), TEXTURE_PATH.COMMON_ENCHANT, "socket_purple")
  slotTargetItem:AddAnchor("RIGHT", deco, "LEFT", 47, 10)
  slotTargetItem.style:SetColorByKey("purple")
  local slotEnchantItem = CreateItemEnchantDefaultSlot("slotEnchantItem", tabWindow, GetCommonText("smelting_enchant_item"), "blue")
  slotEnchantItem:AddAnchor("LEFT", deco, "RIGHT", -47, 10)
  tabWindow.slotEnchantItem = slotEnchantItem
  local bg = tabWindow:CreateDrawable(TEXTURE_PATH.GRADE_ENCHANT, "slot_blue", "background")
  bg:AddAnchor("CENTER", slotEnchantItem, 0, -10)
  slotEnchantItem.bg = bg
  local spinnerWnd = W_ETC.CreateSpinner("spinnerWnd", tabWindow, {widthIncludedMaxButton = false})
  spinnerWnd:AddAnchor("TOP", slotTargetItem, "BOTTOM", 0, 27)
  spinnerWnd:SetEnable(false)
  tabWindow.spinnerWnd = spinnerWnd
  local srcItemSetsFrame = W_MODULE:Create("iconGroup", tabWindow, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, {
    titleInfo = {
      title = GetCommonText("material_item")
    },
    iconGroupInfo = {
      iconInfo = {},
      maxIconCount = SOURCE_ITEM_SLOT_MAX,
      newLineCount = SOURCE_ITEM_SLOT_MAX,
      emptyIconShow = true,
      [W_MODULE.ATTRIBUTE.ICON_SIZE] = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_35),
      [W_MODULE.ATTRIBUTE.ICON_GAP] = 8
    }
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = tabWindow:GetWidth()
  })
  srcItemSetsFrame:AddAnchor("TOP", tabWindow, 0, 195)
  tabWindow.srcItemSetsFrame = srcItemSetsFrame
  local resultFrame = CreateSmeltingResultFrame("resultFrame", tabWindow)
  resultFrame:AddAnchor("TOP", tabWindow, 0, 200 + srcItemSetsFrame:GetHeight() + 3)
  tabWindow.resultFrame = resultFrame
  local actability = W_MODULE:Create("actability", tabWindow, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = tabWindow:GetWidth()
  })
  actability:AddRow("actabilityName", {
    title = {
      string = GetUIText(CRAFT_TEXT, "require_mastery")
    },
    value = {string = ""}
  })
  actability:AddRow("actabilityInfo", {
    title = {string = ""},
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
        frame:SetHeight(rowFrame:GetHeight())
        local lpBarFrame = W_BAR.CreateStatusBar("lpBarFrame", frame, "craft")
        lpBarFrame:SetExtent(valueMaxWidth, FONT_SIZE.MIDDLE + 2)
        lpBarFrame:AddAnchor("LEFT", frame, "RIGHT", 0, 0)
        lpBarFrame:SetMinMaxValues(0, 100)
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
        function frame:SetActabilityStatusBar(cur, req)
          lpBarFrame:SetMinMaxValues(0, req)
          frame.lpBarFrame:SetValue(cur)
          frame.valueStr:SetText(F_TEXT.SetSlashFormat(F_TEXT.SetCommaFormat(cur), F_TEXT.SetCommaFormat(req)))
          frame.valueStr.style:SetColorByKey(cur < req and "red" or "white")
          local remain = frame.lpBarFrame:GetWidth() * (req - cur) / req
          frame.lpBarFrame.shadowDeco:SetWidth(math.min(shadowDefault, remain))
          frame.lpBarFrame.shadowDeco:SetVisible(cur > 0 and cur <= req)
        end
        return frame
      end
    }
  })
  function actability:SetActabilityName(value)
    self:UpdateRow("actabilityName", {
      value = {string = value}
    })
  end
  function actability:SetActabilityInfo(isShow, cur, req)
    actability:UpdateRow("actabilityInfo", {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          valueWidget:SetActabilityStatusBar(cur, req)
          valueWidget:Show(isShow)
        end
      }
    })
  end
  actability:AddAnchor("TOP", resultFrame, "BOTTOM", 0, 10)
  tabWindow.actability = actability
  local money = W_MODULE:Create("money", tabWindow, W_MODULE.TYPES.VALUE_BOX)
  money:AddAnchor("TOP", actability, "BOTTOM", 0, 20)
  tabWindow.money = money
  local laborPower = W_MODULE:Create("laborPower", tabWindow, W_MODULE.TYPES.VALUE_BOX)
  laborPower:AddAnchor("TOP", money, "BOTTOM", 0, 5)
  tabWindow.laborPower = laborPower
  local smeltingTip = W_MODULE:Create("smeltingTip", tabWindow, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("smelting_money_cost_tooltip"),
    type = "warning"
  })
  smeltingTip:AddAnchor("TOP", laborPower, "BOTTOM", 0, 20)
  tabWindow.smeltingTip = smeltingTip
  local info = {
    leftButtonStr = GetCommonText("ok"),
    leftButtonLeftClickFunc = function()
      LockUnvisibleTab()
      count = tabWindow.spinnerWnd:GetCurValue()
      X2ItemEnchant:Execute(count)
    end,
    rightButtonLeftClickFunc = function()
      if X2ItemEnchant:IsWorkingEnchant() then
        X2ItemEnchant:StopEnchanting()
      else
        X2ItemEnchant:LeaveItemEnchantMode()
      end
    end
  }
  CreateWindowDefaultTextButtonSet(tabWindow, info)
  tabWindow.leftButton:Enable(false)
end
