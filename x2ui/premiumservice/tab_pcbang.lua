function CreatePremiumPcbangTab(tabWnd)
  local infos = X2PremiumService:GetPcbangBenefitList()
  if infos == nil or #infos == 0 then
    return
  end
  local contentWidth = tabWnd:GetWidth()
  local benefitLayout = {
    normal = {
      valueColumnWidth = 477,
      nameColumnWidth = 120,
      colInfos = {
        {
          title = locale.premium.benefit
        },
        {
          title = GetUIText(COMMON_TEXT, "content"),
          align = ALIGN_LEFT
        }
      }
    },
    tencent = {
      valueColumnWidth = 65,
      nameColumnWidth = contentWidth - 260,
      colInfos = {
        {
          title = locale.premium.benefit
        },
        {
          title = GetUIText(COMMON_TEXT, "pcbang_type_gold"),
          align = ALIGN_CENTER
        },
        {
          title = GetUIText(COMMON_TEXT, "pcbang_type_silver"),
          align = ALIGN_CENTER
        },
        {
          title = GetUIText(COMMON_TEXT, "pcbang_type_cooper"),
          align = ALIGN_CENTER
        }
      }
    }
  }
  local layoutInfo
  local layoutType = X2PremiumService:GetPcbangBenefitUiStyle()
  if layoutType == 0 then
    layoutInfo = benefitLayout.normal
  else
    layoutInfo = benefitLayout.tencent
  end
  local maxRow = 10
  local columnInfo = {}
  for i = 1, #layoutInfo.colInfos do
    local info = layoutInfo.colInfos[i]
    local newColumnInfo = {
      [W_MODULE.ATTRIBUTE.WIDTH] = i == 1 and layoutInfo.nameColumnWidth or layoutInfo.valueColumnWidth,
      [W_MODULE.ATTRIBUTE.TEXT] = info.title,
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          subItem:SetText(data[i])
        else
          subItem:SetText("")
        end
      end,
      [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
        subItem.style:SetColorByKey("default")
        local align = info.align or ALIGN_CENTER
        subItem.style:SetAlign(align)
        if align == ALIGN_LEFT then
          subItem:SetInset(10, 0, 10, 0)
          subItem.style:SetEllipsis(true)
        end
        local function OnEnter(self)
          local text = self:GetText()
          if subItem:GetWidth() > self.style:GetTextWidth(text) then
            return
          end
          SetTooltip(text, self)
        end
        subItem:SetHandler("OnEnter", OnEnter)
      end
    }
    table.insert(columnInfo, newColumnInfo)
  end
  local datas = {}
  for i = 1, #infos do
    local newData = {}
    local info = infos[i]
    local colCount = math.min(#info, #layoutInfo.colInfos)
    local colCount = 4
    for j = 1, colCount do
      table.insert(newData, info[j])
    end
    table.insert(datas, newData)
  end
  local listCtrl = W_MODULE:Create("listCtrl", tabWnd, W_MODULE.TYPES.LISTCTRL, {
    [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
    [W_MODULE.ATTRIBUTE.DATA] = datas
  }, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = maxRow,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = columnInfo
  })
  listCtrl:AddAnchor("TOPLEFT", tabWnd, 0, MARGIN.WINDOW_SIDE)
  local offset = MARGIN.WINDOW_SIDE / 2
  local desc = tabWnd:CreateChildWidget("textbox", "desc", 0, true)
  desc:SetExtent(contentWidth - offset, FONT_SIZE.MIDDLE)
  desc:SetText(GetUIText(COMMON_TEXT, "checkable_pcbang_coin_item"))
  desc:SetAutoResize(true)
  desc:AddAnchor("TOPLEFT", listCtrl, "BOTTOMLEFT", offset, offset)
  desc.style:SetAlign(ALIGN_LEFT)
  desc.style:SetColorByKey("blue")
  function tabWnd:GetContentHeight()
    local _, y = F_LAYOUT.GetExtentWidgets(listCtrl, desc)
    return y
  end
end
