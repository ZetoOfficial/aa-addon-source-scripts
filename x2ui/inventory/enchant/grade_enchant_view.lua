function SetViewOfGradeEnchantWindow(tabWindow)
  CreateEnchantTabTitle(tabWindow, GetUIText(COMMON_TEXT, "grade_enchant"))
  local magicSquare = tabWindow:CreateChildWidget("emptywidget", "magic_square", 0, true)
  magicSquare:AddAnchor("TOP", tabWindow, 0, 0)
  magicSquare:SetExtent(470, 300)
  local bg = tabWindow:CreateDrawable(TEXTURE_PATH.GRADE_ENCHANT, "line_triangle", "background")
  bg:AddAnchor("TOPLEFT", magicSquare, "TOPLEFT", 160, 115)
  anchor = FORM_ENCHANT_WINDOW.GUIDE_ICON_ANCHOR
  local guide = W_ICON.CreateGuideIconWidget(tabWindow)
  guide:AddAnchor("TOPRIGHT", tabWindow, anchor[1], anchor[2])
  tabWindow.guide = guide
  local slotTargetItem = CreateTargetSlot(magicSquare, GetCommonText("grade_enchant_item"))
  slotTargetItem:AddAnchor("TOP", magicSquare, 2, 45)
  tabWindow.slotTargetItem = slotTargetItem
  local slotEnchantItem = CreateItemEnchantDefaultSlot("slotEnchantItem", magicSquare, GetCommonText("grade_enchant_magic_scroll"), "purple")
  slotEnchantItem:AddAnchor("BOTTOMLEFT", magicSquare, "BOTTOMLEFT", 103, -47)
  tabWindow.slotEnchantItem = slotEnchantItem
  function slotEnchantItem:ApplyAlpha(value)
    self:SetAlpha(value)
    self.bg:SetColor(1, 1, 1, value)
  end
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
  local successPossibility = tabWindow:CreateChildWidget("textbox", "successPossibility", 0, true)
  successPossibility:AddAnchor("TOP", slotTargetItem, "BOTTOM", 0, 70)
  successPossibility:SetExtent(153, 30)
  successPossibility.style:SetFontSize(FONT_SIZE.LARGE)
  successPossibility.style:SetColorByKey("sea_blue")
  tabWindow.successPossibility = successPossibility
  local CreateGradeSuccessFrame = function(parent, name, titleText, doubleArrow)
    local changeData = {
      titleInfo = {title = titleText},
      showArrow = false
    }
    local changeBox = W_MODULE:Create(name, parent, W_MODULE.TYPES.CHANGE_BOX_A, changeData, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_4,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 305,
      [W_MODULE.ATTRIBUTE.UES_DOUBLE_ARROW] = doubleArrow,
      [W_MODULE.ATTRIBUTE.HIDE_VALUE_TITLE] = true
    })
    changeBox.titleText = titleText
    function changeBox:SetRatioInfo(ratioInfo, afterGrade)
      local before = 0
      local after = 0
      if ratioInfo ~= nil and ratioInfo[afterGrade] ~= nil then
        before = ratioInfo.currentGrade
        after = ratioInfo[afterGrade]
      end
      if ratioInfo ~= nil and after == 0 and before == 0 then
        changeBox:SetData({
          titleInfo = {
            title = self.titleText
          },
          left = {
            UpdateValueFunc = function(leftValueWidget)
              leftValueWidget:SetText("")
              leftValueWidget.style:SetFontSize(FONT_SIZE.MIDDLE)
            end
          },
          right = {
            UpdateValueFunc = function(rightValueWidget)
              rightValueWidget:SetText("")
              rightValueWidget.style:SetFontSize(FONT_SIZE.MIDDLE)
            end
          },
          showArrow = false,
          showDash = true
        })
        return
      end
      local changeData = {
        titleInfo = {
          title = self.titleText
        },
        left = {
          UpdateValueFunc = function(leftValueWidget)
            leftValueWidget:SetText(ratioInfo and X2Item:GradeName(before) or "")
            leftValueWidget.style:SetFontSize(FONT_SIZE.MIDDLE)
          end
        },
        right = {
          UpdateValueFunc = function(rightValueWidget)
            rightValueWidget:SetText(ratioInfo and X2Item:GradeName(after) or "")
            rightValueWidget.style:SetFontSize(FONT_SIZE.MIDDLE)
          end
        },
        showArrow = ratioInfo and true or false
      }
      changeBox:SetData(changeData)
    end
    return changeBox
  end
  local gradeSuccessFrame = CreateGradeSuccessFrame(tabWindow, "gradeSuccessFrame", GetCommonText("when_success"), false)
  gradeSuccessFrame:AddAnchor("TOPLEFT", magicSquare, "BOTTOMLEFT", 0, 0)
  local gradeSuccessGreatFrame = CreateGradeSuccessFrame(tabWindow, "gradeSuccessGreatFrame", GetCommonText("when_great_success"), true)
  gradeSuccessGreatFrame:AddAnchor("TOPLEFT", gradeSuccessFrame, "BOTTOMLEFT", 0, 3)
  local gradeEnchantFailFrame = W_MODULE:Create("gradeEnchantFailFrame", tabWindow, W_MODULE.TYPES.TITLE_BOX, {
    title = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.FAIL_POSSIBILITY.TEXT
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_3,
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      10,
      4,
      10,
      6
    },
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 165
  })
  local listCtrl = gradeEnchantFailFrame:AddModule("listCtrl", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 3,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 35,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 110,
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
        [W_MODULE.ATTRIBUTE.WIDTH] = 35,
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
            local ENUM = {RESULT_O = 1, RESULT_X = 2}
            local keyTable = {"common_o", "common_x"}
            local iconIndex = data.supportIconIdx
            if iconIndex == nil then
              iconIndex = data.result and ENUM.RESULT_O or ENUM.RESULT_X
            end
            local color = iconIndex == ENUM.RESULT_O and "red" or "blue"
            subItem.resultImg:Show(true)
            subItem.resultImg:SetTextureInfo(keyTable[iconIndex], color)
          end
        end
      }
    }
  })
  function gradeEnchantFailFrame:UpdateFailInfo(enchantInfo)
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
            result = enchantInfo["break"],
            supportIconIdx = enchantInfo.break_icon_idx
          },
          {
            name = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.FAIL_POSSIBILITY.DOWNGRADE_TEXT.TEXT,
            result = enchantInfo.downgrade,
            supportIconIdx = enchantInfo.downgrade_icon_idx
          },
          {
            name = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.FAIL_POSSIBILITY.DISABLE_TEXT.TEXT,
            result = enchantInfo.disable,
            supportIconIdx = enchantInfo.disable_icon_idx
          }
        }
      })
    end
  end
  gradeEnchantFailFrame:AddAnchor("TOPRIGHT", magicSquare, "BOTTOMRIGHT", 0, 0)
  local money = W_MODULE:Create("money", tabWindow, W_MODULE.TYPES.VALUE_BOX)
  money:AddAnchor("TOP", magicSquare, "BOTTOM", 0, gradeEnchantFailFrame:GetHeight() + 15)
  tabWindow.money = money
  local warningText = W_MODULE:Create("warningText", tabWindow, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = "",
    type = "warning"
  })
  warningText:AddAnchor("TOP", money, "BOTTOM", 0, 20)
  tabWindow.warningText = warningText
end
