function SetViewOfRefurbishmentWindow(tabWindow)
  CreateEnchantTabTitle(tabWindow, GetUIText(COMMON_TEXT, "item_scale"))
  local magicSquare = tabWindow:CreateChildWidget("emptywidget", "magicSquare", 0, true)
  magicSquare:AddAnchor("TOP", tabWindow, 0, 0)
  magicSquare:SetExtent(470, 300)
  local bg = tabWindow:CreateDrawable(TEXTURE_PATH.GRADE_ENCHANT, "line_triangle", "background")
  bg:AddAnchor("TOPLEFT", magicSquare, "TOPLEFT", 160, 115)
  anchor = FORM_ENCHANT_WINDOW.GUIDE_ICON_ANCHOR
  local guide = W_ICON.CreateGuideIconWidget(tabWindow)
  guide:AddAnchor("TOPRIGHT", tabWindow, anchor[1], anchor[2])
  tabWindow.guide = guide
  local slotTargetItem = CreateTargetSlot(magicSquare, GetUIText(COMMON_TEXT, "grade_enchant_item"))
  slotTargetItem:AddAnchor("TOP", magicSquare, 2, 45)
  tabWindow.slotTargetItem = slotTargetItem
  local slotEnchantItem = CreateItemEnchantDefaultSlot("slotEnchantItem", magicSquare, GetCommonText("tetrahedron"), "purple")
  slotEnchantItem:AddAnchor("BOTTOMLEFT", magicSquare, "BOTTOMLEFT", 103, -47)
  tabWindow.slotEnchantItem = slotEnchantItem
  local bg = tabWindow:CreateDrawable(TEXTURE_PATH.GRADE_ENCHANT, "enchant_slot_bg", "background")
  bg:AddAnchor("CENTER", slotEnchantItem, -1, -12)
  slotEnchantItem.bg = bg
  local slotSupportItem = CreateItemEnchantDefaultSlot("slotSupportItem", magicSquare, GetCommonText("grade_enchant_support_item"), "role_none")
  slotSupportItem:AddAnchor("BOTTOMRIGHT", magicSquare, "BOTTOMRIGHT", -103, -47)
  slotSupportItem:RegisterForClicks("RightButton")
  slotSupportItem.tooltip = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.SLOT_SUPPORT_ITEM.TOOLTIP
  tabWindow.slotSupportItem = slotSupportItem
  function slotSupportItem:ApplyAlpha(value)
    self:SetAlpha(value)
    self.bg:SetColor(1, 1, 1, value)
  end
  local bg = tabWindow:CreateDrawable(TEXTURE_PATH.GRADE_ENCHANT, "support_slot_bg", "background")
  bg:AddAnchor("CENTER", slotSupportItem, -1, -11)
  slotSupportItem.bg = bg
  local ratioFrame = tabWindow:CreateChildWidget("emptywidget", "ratioFrame", 0, true)
  ratioFrame:SetExtent(153, 30)
  ratioFrame:AddAnchor("TOP", slotTargetItem, "BOTTOM", 0, 55)
  tabWindow.ratioFrame = ratioFrame
  local ratioBg = ratioFrame:CreateDrawable(TEXTURE_PATH.GRADE_ENCHANT, "success_effect_small", "background")
  ratioBg:SetTextureColor("default")
  ratioBg:AddAnchor("TOPLEFT", ratioFrame)
  ratioBg:AddAnchor("BOTTOMRIGHT", ratioFrame)
  local ratioTitle = ratioFrame:CreateChildWidget("label", "ratioTitle", 0, true)
  ratioTitle:SetExtent(153, FONT_SIZE.LARGE)
  ratioTitle:SetAutoResize(true)
  ratioTitle:SetText(GetCommonText("success_rate"))
  ratioTitle.style:SetFontSize(FONT_SIZE.LARGE)
  ratioTitle.style:SetAlign(ALIGN_CENTER)
  ratioTitle.style:SetColorByKey("blue")
  ratioTitle:AddAnchor("TOP", ratioFrame, 0, 0)
  local ratioValue = ratioFrame:CreateChildWidget("label", "ratioValue", 0, true)
  ratioValue:SetExtent(153, FONT_SIZE.XLARGE)
  ratioValue:SetAutoResize(true)
  ratioValue.style:SetFontSize(FONT_SIZE.XLARGE)
  ratioValue.style:SetAlign(ALIGN_CENTER)
  ratioValue.style:SetColorByKey("blue")
  ratioValue:AddAnchor("TOP", ratioTitle, "BOTTOM", 0, 5)
  ratioFrame.ratioValue = ratioValue
  local realRatioGmOnly = ratioFrame:CreateChildWidget("textbox", "realRatioGmOnly", 0, true)
  realRatioGmOnly:SetExtent(100, 100)
  realRatioGmOnly:SetAutoResize(true)
  realRatioGmOnly.style:SetFontSize(FONT_SIZE.SMALL)
  realRatioGmOnly.style:SetAlign(ALIGN_RIGHT)
  realRatioGmOnly.style:SetColorByKey("blue")
  realRatioGmOnly:AddAnchor("TOPRIGHT", tabWindow, 0, 0)
  tabWindow.realRatioGmOnly = realRatioGmOnly
  local CreateSuccessFrame = function(parent, name, titleText, doubleArrow)
    local changeData = {
      titleInfo = {title = titleText},
      showArrow = false
    }
    local changeBox = W_MODULE:Create(name, parent, W_MODULE.TYPES.CHANGE_BOX_A, changeData, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_4,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 235,
      [W_MODULE.ATTRIBUTE.UES_DOUBLE_ARROW] = doubleArrow,
      [W_MODULE.ATTRIBUTE.HIDE_VALUE_TITLE] = true
    })
    changeBox.titleText = titleText
    function changeBox:SetEnchantInfo(enchantInfo, afterScale)
      local before = ""
      local after = ""
      local showArrow = false
      if enchantInfo ~= nil and enchantInfo[afterScale] ~= nil then
        before = enchantInfo.beforeScale
        after = enchantInfo[afterScale]
        if after ~= nil then
          if before == "none" then
            before = "+0"
          end
          showArrow = true
        end
      end
      local changeData = {
        titleInfo = {
          title = self.titleText
        },
        left = {
          UpdateValueFunc = function(leftValueWidget)
            leftValueWidget:SetText(before)
          end
        },
        right = {
          UpdateValueFunc = function(rightValueWidget)
            rightValueWidget:SetText(after)
          end
        },
        showArrow = showArrow
      }
      changeBox:SetData(changeData)
    end
    return changeBox
  end
  local successFrame = CreateSuccessFrame(tabWindow, "successFrame", GetCommonText("when_success"), false)
  successFrame:AddAnchor("TOPLEFT", magicSquare, "BOTTOMLEFT", 0, 0)
  local successGreatFrame = CreateSuccessFrame(tabWindow, "successGreatFrame", GetCommonText("when_great_success"), true)
  successGreatFrame:AddAnchor("TOPLEFT", successFrame, "BOTTOMLEFT", 0, 3)
  local failFrame = W_MODULE:Create("failFrame", tabWindow, W_MODULE.TYPES.TITLE_BOX, {
    title = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.FAIL_POSSIBILITY.TEXT
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_3,
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      10,
      4,
      10,
      6
    },
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 235
  })
  local listCtrl = failFrame:AddModule("listCtrl", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 3,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 35,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 170,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          subItem:SetInset(10, 0, 0, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data == nil then
            subItem:SetText("")
          else
            subItem:SetText(data.name)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 45,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.resultImg = subItem:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_o", "overlay")
          subItem.resultImg:AddAnchor("CENTER", subItem, 0, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data == nil or data.result == nil then
            subItem.resultImg:Show(false)
          else
            subItem.resultImg:Show(true)
            if data.result == true then
              subItem.resultImg:SetTextureInfo("common_o", "red")
            else
              subItem.resultImg:SetTextureInfo("common_x", "blue")
            end
          end
        end
      }
    }
  })
  function failFrame:UpdateFailInfo(enchantInfo)
    if enchantInfo == nil then
      listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
    else
      listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
        [W_MODULE.ATTRIBUTE.DATA] = {
          {
            name = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.FAIL_POSSIBILITY.DESTROY_TEXT.TEXT,
            result = enchantInfo.break_ratio
          },
          {
            name = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.FAIL_POSSIBILITY.DOWNGRADE_TEXT.TEXT,
            result = enchantInfo.down_ratio
          },
          {
            name = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.FAIL_POSSIBILITY.DISABLE_TEXT.TEXT,
            result = enchantInfo.disable_ratio
          }
        }
      })
    end
  end
  failFrame:AddAnchor("TOPRIGHT", magicSquare, "BOTTOMRIGHT", 0, 0)
  local modifierFrame = W_MODULE:Create("modifierFrame", tabWindow, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 470
  })
  modifierFrame:AddRow("modifier1", {
    title = {string = ""},
    value = {string = ""}
  })
  modifierFrame:AddRow("modifier2", {
    title = {string = ""},
    value = {string = ""}
  })
  function modifierFrame:SetModifier(row, title, value)
    self:UpdateRow(row, {
      title = {string = title},
      value = {string = value}
    })
  end
  modifierFrame:AddAnchor("TOPLEFT", successGreatFrame, "BOTTOMLEFT", 0, 3)
  local money = W_MODULE:Create("money", tabWindow, W_MODULE.TYPES.VALUE_BOX)
  money:AddAnchor("TOP", modifierFrame, "BOTTOM", 0, 10)
  local labor = W_MODULE:Create("labor", tabWindow, W_MODULE.TYPES.VALUE_BOX)
  labor:AddAnchor("TOP", money, "BOTTOM", 0, 5)
  local warningText = W_MODULE:Create("warningText", tabWindow, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = "",
    type = "warning"
  })
  warningText:AddAnchor("TOP", labor, "BOTTOM", 0, 15)
end
