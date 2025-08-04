function CreateInfoByGradeOrLevel(id, data)
  local window = CreateWindow(id, "UIParent")
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450))
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  window:SetTitle(data.title or "")
  local maxRowCount = 6
  local dataCount = #data.info
  local viewCount = dataCount
  if maxRowCount < dataCount then
    viewCount = maxRowCount
  end
  local showScroll = viewCount == maxRowCount
  local columnWidth = showScroll and 370 or 390
  local contentWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, {
    [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
    [W_MODULE.ATTRIBUTE.DATA] = data.info
  }, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = showScroll,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = viewCount,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = showScroll,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_buff",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_large",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = columnWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local buffIconBtn = CreateIconButton("buffIconBtn", subItem, "buff")
          buffIconBtn:AddAnchor("RIGHT", subItem, -5, 0)
          subItem.buffIconBtn = buffIconBtn
          local inset = 5
          local rightInset = buffIconBtn:GetWidth() + inset
          if data.gradeIcon ~= nil then
            local iconInfo = data.gradeIcon
            local icon = subItem:CreateDrawable(iconInfo.path, iconInfo.defaultKey, "background")
            icon:AddAnchor("LEFT", subItem, 5, 0)
            subItem.icon = icon
            subItem:SetInset(icon:GetWidth() + inset * 2, 0, rightInset, 0)
            subItem.keyGetter = data.gradeIcon.keyGetter
          else
            subItem:SetInset(inset, 0, rightInset, 0)
          end
          subItem.style:SetEllipsis(true)
          subItem.style:SetFontSize(FONT_SIZE.LARGE)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.levelName or "")
            if subItem.keyGetter ~= nil then
              subItem.icon:SetTextureInfo(subItem.keyGetter(data) or "")
            end
            if data.buffInfo ~= nil then
              subItem.buffIconBtn:SetInfo(data.buffInfo)
              subItem.buffIconBtn:Show(true)
            end
          else
            subItem.buffIconBtn:Show(false)
          end
        end
      }
    }
  })
  window:RegisterStack(listCtrl)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("okButton", {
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
