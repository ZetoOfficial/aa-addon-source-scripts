function CreateAttrListWindow(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450), 500)
  window:SetTitle(GetUIText(COMMON_TEXT, "enabled_item_evolving_attrs"))
  window:EnableHidingIsRemove(true)
  local commonWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local title = W_MODULE:Create("title", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("item_evolving_result_attrs")
  })
  window:RegisterStack(title)
  local titleBox = W_MODULE:Create("titleBox", window, W_MODULE.TYPES.TITLE_BOX, {title = ""}, {
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      15,
      5,
      10,
      10
    }
  })
  local contentWidth = titleBox:GetContentWidth()
  local textboxTitle = W_MODULE:Create("textboxTitle", titleBox, W_MODULE.TYPES.TEXTBOX)
  textboxTitle:SetExtent(contentWidth, FONT_SIZE.LARGE)
  textboxTitle:AddAnchor("TOP", titleBox, 0, 10)
  textboxTitle.style:SetFontSize(FONT_SIZE.LARGE)
  local columnWidth = contentWidth - 25
  local secondColumnWidth = columnWidth * 4598715651500560876
  local scrollListCtrl = titleBox:AddModule("listCtrl", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 7,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_small",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = columnWidth - secondColumnWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetEllipsis(true)
          subItem.style:SetColorByKey("default")
          subItem:SetInset(10, 0, 0, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data then
            subItem:Show(true)
            local bgColorKey = string.format("evolving_%d", data.group or 0)
            if data.groupType == EVOLVING_GROUP_TYPE.GROUP_INFO then
              subItem:SetText(data.name)
              row:ChangeColorRowBackground(bgColorKey)
              row:ShowRowBackground(true)
            elseif data.groupType == EVOLVING_GROUP_TYPE.GROUP_NOT_HAS then
              subItem.style:SetColorByKey("default")
              subItem:SetText(locale.attribute(data.name))
              row:ChangeColorRowBackground(bgColorKey)
              row:ShowRowBackground(true)
            elseif data.groupType == EVOLVING_GROUP_TYPE.GROUP_HAS then
              subItem.style:SetColorByKey("evolving_gray")
              subItem:SetText(locale.attribute(data.name))
              row:ShowRowBackground(false)
            else
              subItem:Show(false)
              row:ShowRowBackground(false)
            end
          else
            subItem:Show(false)
            row:ShowRowBackground(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = secondColumnWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_RIGHT)
          subItem.style:SetEllipsis(true)
          subItem.style:SetColorByKey("default")
          subItem:SetInset(0, 0, 10, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local str = ""
            if data.groupType ~= EVOLVING_GROUP_TYPE.GROUP_INFO then
              str = string.format("%s~%s", GetModifierCalcValue(data.name, data.min), GetModifierCalcValue(data.name, data.max))
            end
            subItem:SetText(str)
            local color = "green"
            if data.groupType == EVOLVING_GROUP_TYPE.GROUP_HAS then
              color = "evolving_gray"
            end
            subItem.style:SetColorByKey(color)
          else
            subItem:Show(false)
          end
        end
      }
    }
  }, false)
  window:RegisterStack(titleBox)
  local tip = W_MODULE:Create("tip", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("attr_change_tip")
  })
  window:RegisterStack(tip)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  function window:UpdateAttrList(isEvolvingMode, selAttrIndex)
    scrollListCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = nil
    })
    local gradeStr = GetTargetItemGradeStr(isEvolvingMode)
    if gradeStr == nil then
      return
    end
    textboxTitle:SetData({
      [W_MODULE.ATTRIBUTE.TEXT] = gradeStr
    })
    local info, targetGroupSetType = X2ItemEnchant:GetEvolvingRndAttrsInfo(selAttrIndex)
    if info == nil then
      return
    end
    local datas = {}
    for groupNum, groupSet in pairs(info) do
      local textColorKey = string.format("evolving_%d", groupSet.name)
      local data = {
        name = string.format("%s%s %s%s", F_COLOR.GetColor(textColorKey, true), GetUIText(COMMON_TEXT, "item_rnd_attr_group_title", tostring(groupSet.name)), F_COLOR.GetColor("default_gray", true), GetUIText(COMMON_TEXT, "item_rnd_attr_group_rand", tostring(groupSet.max), tostring(groupSet.min))),
        groupType = EVOLVING_GROUP_TYPE.GROUP_INFO,
        group = groupSet.name,
        min = groupSet.min,
        min = groupSet.max
      }
      table.insert(datas, data)
      for notHasNum, notHas in pairs(groupSet.notHasMod) do
        local data = {
          name = notHas.name,
          group = groupSet.name,
          groupType = EVOLVING_GROUP_TYPE.GROUP_NOT_HAS,
          min = math.abs(notHas.min),
          max = math.abs(notHas.max)
        }
        table.insert(datas, data)
      end
      for hasNum, has in pairs(groupSet.hasMod) do
        local data = {
          name = has.name,
          group = groupSet.name,
          groupType = EVOLVING_GROUP_TYPE.GROUP_HAS,
          min = math.abs(has.min),
          max = math.abs(has.max)
        }
        table.insert(datas, data)
      end
    end
    scrollListCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
  end
  return window
end
