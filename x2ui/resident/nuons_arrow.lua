local CreateNuonsArrow = function(id, parent)
  local window = CreateWindow(id, parent)
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600))
  window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "resident_nuons_title"))
  window:AddAnchor("CENTER", parent, 0, 0)
  local explainLabel = W_MODULE:Create("explainLabel", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "resident_nuons_explain")
  })
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "resident_nuons_attack"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local data = window.scrollList:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "NUONS_ARROW_TARGET_NOT_SELECTED"))
        window:Show(false)
        return
      end
      local zoneGroup = data.zoneGroup
      X2Resident:FireNuonsArrow(zoneGroup)
      window:Show(false)
    end
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  buttonSet:UpdateButton("ok", {enable = false})
  local scrollList = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 13,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 187,
        [W_MODULE.ATTRIBUTE.TEXT] = NUONS_ARROW_INFO[NUONS_ARROW_IDX.NAME].text,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem:SetInset(10, 0, 10, 0)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 20)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.name)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 160,
        [W_MODULE.ATTRIBUTE.TEXT] = NUONS_ARROW_INFO[NUONS_ARROW_IDX.STEP].text,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.step)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 170,
        [W_MODULE.ATTRIBUTE.TEXT] = NUONS_ARROW_INFO[NUONS_ARROW_IDX.CHARGE].text,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_RIGHT)
          subItem.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, tostring(data.charge)))
          else
            subItem:SetText("")
          end
        end
      }
    },
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      buttonSet:UpdateButton("ok", {enable = true})
    end
  })
  window.scrollList = scrollList
  window:RegisterStack(scrollList)
  window:RegisterStack(explainLabel)
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  function window:OnFillData(data)
    local cnt = 0
    if data ~= nil then
      cnt = #data
    end
    for i = 1, cnt do
      data[i].name = data[i].name or ""
      data[i].step = data[i].step or ""
    end
    window.scrollList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = data
    })
    window:Show(true)
  end
  return window
end
local nuonsArrow = CreateNuonsArrow("nuonsArrow", "UIParent")
nuonsArrow:Show(false)
local events = {
  NUONS_ARROW_SHOW = function(visible)
    visible = visible or true
    if nuonsArrow:IsVisible() == visible then
      return
    end
    nuonsArrow:Show(visible)
    local zoneGroup = X2Unit:GetCurrentZoneGroup()
    X2Resident:GetResidentZoneList(zoneGroup)
  end,
  NUONS_ARROW_UPDATE = function(data)
    if nuonsArrow:IsVisible() == false then
      return
    end
    nuonsArrow:OnFillData(data)
  end
}
nuonsArrow:SetHandler("OnEvent", function(this, event, ...)
  events[event](...)
end)
RegistUIEvent(nuonsArrow, events)
