function CreateAttrListSelectWindow(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450), 500)
  window:SetTitle(GetUIText(COMMON_TEXT, "enabled_item_evolving_attrs"))
  window.titleBar:HideCloseButton()
  window:EnableHidingIsRemove(true)
  local commonWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 4612811918334230528
  local desc = W_MODULE:Create("title", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("item_evolving_select_attrs")
  })
  window:RegisterStack(desc)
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
    [W_MODULE.ATTRIBUTE.USE_RADIO_GROUP] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = columnWidth - secondColumnWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data then
            subItem:Show(true)
            if data.groupType == EVOLVING_GROUP_TYPE.GROUP_NOT_HAS then
              local bgColorKey = string.format("evolving_%d", data.group or 0)
              row:ChangeColorRowBackground(bgColorKey)
              row:ShowRowBackground(true)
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
          subItem.style:SetColorByKey("green")
          subItem:SetInset(0, 0, 10, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local str = ""
            if data.type ~= EVOLVING_GROUP_TYPE.GROUP_INFO then
              str = string.format("%s", GetModifierCalcValue(data.name, data.value))
            end
            subItem:SetText(str)
          else
            subItem:Show(false)
          end
        end
      }
    }
  }, false)
  window:RegisterStack(titleBox)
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
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    if itemInfo == nil then
      return
    end
    local evolvingInfo = itemInfo.evolvingInfo
    if evolvingInfo.modifier == nil then
      return
    end
    local info = X2ItemEnchant:GetEvolvingRndAttrsInfo(selAttrIndex)
    if info == nil then
      return
    end
    local gsNum = evolvingInfo.modifier[selAttrIndex].gsNum
    local listCtrlDatas = {}
    for groupNum, groupSet in pairs(info) do
      for notHasNum, notHas in pairs(groupSet.notHasMod) do
        if gsNum == groupSet.name then
          local ldata = {
            changeToGroupType = notHas.changeToGroupType,
            name = notHas.name,
            group = groupSet.name,
            groupType = EVOLVING_GROUP_TYPE.GROUP_NOT_HAS,
            value = math.abs(notHas.value),
            [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {
              text = locale.attribute(notHas.name),
              value = notHas.changeToGroupType
            }
          }
          table.insert(listCtrlDatas, ldata)
        end
      end
    end
    scrollListCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = listCtrlDatas
    })
  end
  function window:GetSelectedData()
    return scrollListCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.RADIO_SELECTED_DATA)
  end
  return window
end
