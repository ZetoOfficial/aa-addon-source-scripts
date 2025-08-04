function CreateActabilityGradeInfoWnd(id, parent)
  local layoutSet = GetLayoutSetSkill()
  local window = CreateWindow(id, parent)
  window:SetExtent(layoutSet.actabilityGradeInfoWndWidth, 545)
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  window:SetTitle(GetUIText(COMMON_TEXT, "grade_info"))
  window:EnableHidingIsRemove(true)
  local GetCountStringByGrade = function(grade)
    local gradeInfo = X2Ability:GetGradeInfo(grade)
    local curGradeCount = X2Ability:GetActabilityCountByGrade(grade, 0)
    if gradeInfo.intensifiedExpertCount == nil then
      return string.format("%d %s(%d)|r", curGradeCount, ACTABILITY_EXPERT.COMMON_COLOR, X2Ability:GetRemainCountToNextGrade(grade - 1, 0, false))
    else
      return string.format("%d", curGradeCount)
    end
  end
  local datas = {}
  for i = ACTABILITY_EXPERT.GRADE.PROBATION, X2Ability:GetMaxGrade() do
    datas[i] = X2Ability:GetGradeInfo(i)
  end
  local tip = W_MODULE:Create("tip", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(ABILITY_CATEGORY_DESCRIPTION_TEXT, "actability_expert_grade_effect_rule")
  })
  window:RegisterStack(tip)
  local GetActabilityRangeFormatData = function(data1, data2)
    return string.format("%s ~ %s", data1, data2)
  end
  local GetPersentFormatData = function(data)
    return string.format("%d%%", data)
  end
  local listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, {
    [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
    [W_MODULE.ATTRIBUTE.DATA] = datas
  }, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_FONT_SIZE] = layoutSet.actabilityGradeInfoWndColumnFontSize,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = X2Ability:GetMaxGrade(),
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = layoutSet.actabilityGradeInfoWndColumnWidth[1],
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "grade_per_count"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local gradeIcon = CreateActabilityGradeIconWidget("gradeIcon", subItem)
          gradeIcon:AddAnchor("LEFT", subItem, 0, 0)
          subItem.gradeIcon = gradeIcon
          local count = subItem:CreateChildWidget("textbox", "count", 0, true)
          count:SetExtent(45, FONT_SIZE.MIDDLE)
          count:AddAnchor("RIGHT", subItem, 0, 0)
          count.style:SetAlign(ALIGN_LEFT)
          count.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.gradeIcon:SetGradeInfo(data.grade, data.name, data.colorString)
            subItem.count:SetText(GetCountStringByGrade(data.grade))
          else
            subItem.gradeIcon:SetGradeInfo()
            subItem.count:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = layoutSet.actabilityGradeInfoWndColumnWidth[2],
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "actability_range_title"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(GetActabilityRangeFormatData(data.prevUpLimit, data.upLimit))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = layoutSet.actabilityGradeInfoWndColumnWidth[3],
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "livelihood_exp_increase"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(GetPersentFormatData(data.expMul))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = layoutSet.actabilityGradeInfoWndColumnWidth[4],
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "use_labor_power_decrease"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(GetPersentFormatData(data.advantage))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = layoutSet.actabilityGradeInfoWndColumnWidth[5],
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "casting_time_decrease"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(GetPersentFormatData(data.castAdvantage))
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  window:RegisterStack(listCtrl)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("okBtn", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  return window
end
