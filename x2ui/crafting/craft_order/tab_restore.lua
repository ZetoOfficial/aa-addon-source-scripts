local INVALID_SHEET_ICON = X2Util:GetConstIconPath("invalid_craft_order_sheet")
local function CreateOrderInfoFrame(id, parent)
  local width = parent:GetWidth()
  local frame = W_MODULE:Create(id, parent, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("craft_order_sheet_info")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = width
  })
  local itemIcon = W_MODULE:Create("itemIcon", frame, W_MODULE.TYPES.ICON_VERTICAL, nil, {
    [W_MODULE.ATTRIBUTE.USE_NAME_BG] = false
  })
  frame:AddBody(itemIcon)
  local headerTable = W_MODULE:Create("headerTable", frame, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = width - MARGIN.WINDOW_SIDE * 2,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4599976659396224614,
    valueAnchor = "RIGHT"
  })
  headerTable:AddRow("lineRow", {
    [W_MODULE.ATTRIBUTE.LINE_ROW] = true
  })
  headerTable:AddRow("actability", {
    title = {
      string = GetUIText(COMMON_TEXT, "actability")
    }
  })
  headerTable:AddRow("count", {
    title = {
      string = GetCommonText("the_number_of")
    }
  })
  frame:AddBody(headerTable, false)
  function frame:Clear()
    headerTable:ClearValue()
    itemIcon:SetData({itemInfo = nil, emptyIconString = ""})
  end
  function frame:SetInfo(info)
    if info == nil then
      return
    end
    local craftType = info.craftType
    local grade = info.craftGrade
    if craftType == nil then
      itemIcon:SetData({
        directIconInfo = {icon = INVALID_SHEET_ICON},
        emptyIconString = GetCommonText("invalid_craft_order_sheet")
      })
    else
      local baseInfo = X2Craft:GetCraftBaseInfo(craftType)
      local productInfo = X2Craft:GetCraftProductInfo(craftType)
      local pInfo = productInfo[1]
      if pInfo ~= nil then
        local pItemInfo = X2Item:GetItemInfoByType(pInfo.itemType, grade)
        itemIcon:SetData({
          itemInfo = pItemInfo,
          stack = pInfo.amount
        })
      else
        itemIcon:SetData({itemInfo = nil})
      end
      if baseInfo.required_actability_type ~= nil then
        headerTable:UpdateRow("actability", {
          value = {
            string = string.format("%s |,%d;", baseInfo.required_actability_name, baseInfo.required_actability_point)
          }
        })
      end
      headerTable:UpdateRow("count", {
        value = {
          string = tostring(info.craftCount)
        }
      })
    end
  end
  return frame
end
local materialLimitCount = X2Craft:GetCraftingMaterialLimitCount()
local function CreateMaterialInfoFrame(id, parent)
  local materialNeedNewLine = materialLimitCount > 6
  local frame = W_MODULE:Create(id, parent, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, {
    titleInfo = {
      title = GetCommonText("material_item")
    },
    iconGroupInfo = {maxIconCount = materialLimitCount, needWidthResfresh = true}
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = parent:GetWidth(),
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1
  })
  function frame:SetInfo(materialItemInfo)
    local data = frame:GetData()
    local info = {}
    for i, v in ipairs(materialItemInfo) do
      local data = {
        info = materialItemInfo[i],
        stack = materialItemInfo[i].stack
      }
      table.insert(info, data)
    end
    data.iconGroupInfo.iconInfo = info
    data.iconGroupInfo.needWidthResfresh = false
    frame:SetData(data)
  end
  return frame
end
local function CreateRestoreFrame(id, parent)
  local width = 320
  local window = parent:CreateChildWidget("emptywidget", id, 0, true)
  window:SetWidth(width)
  local restoreBtn = window:CreateChildWidget("button", "restoreBtn", 0, true)
  restoreBtn:SetText(GetCommonText("ok"))
  restoreBtn:AddAnchor("BOTTOMRIGHT", window, "BOTTOM", 0, -3)
  restoreBtn:SetStyle("text_default")
  restoreBtn:Enable(false)
  local cancelBtn = window:CreateChildWidget("button", "cancelBtn", 0, true)
  cancelBtn:SetText(GetCommonText("cancel"))
  cancelBtn:AddAnchor("BOTTOMLEFT", window, "BOTTOM", 0, -3)
  cancelBtn:SetStyle("text_default")
  cancelBtn:Enable(true)
  local buttonTable = {restoreBtn, cancelBtn}
  AdjustBtnLongestTextWidth(buttonTable)
  local orderInfo = CreateOrderInfoFrame("restoreOrderInfo", window)
  orderInfo:AddAnchor("TOPLEFT", window, 0, 0)
  local arrow = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "down_arrow", "artwork")
  arrow:AddAnchor("TOP", orderInfo, "BOTTOM", 0, 10)
  arrow:SetTextureColor("title")
  local materialInfo = CreateMaterialInfoFrame("materialInfo", window)
  materialInfo:AddAnchor("TOP", arrow, "BOTTOM", 0, 10)
  window.materialInfo = materialInfo
  local height = materialLimitCount > 6 and 120 or 165
  local desc = window:CreateChildWidget("textbox", "desc", 0, true)
  desc:SetExtent(width, height)
  desc.style:SetColorByKey("default")
  desc:SetText(GetUIText(COMMON_TEXT, "restore_craft_order_tip"))
  desc:AddAnchor("TOP", materialInfo, "BOTTOM", 0, 10)
  function window:Init()
    orderInfo:Clear()
    materialInfo:Clear()
    restoreBtn:Enable(false)
    cancelBtn:Enable(false)
    self.info = nil
  end
  function CancelBtnFunc()
    window:Init()
    X2Craft:StopCraftOrderSkill()
  end
  ButtonOnClickHandler(cancelBtn, CancelBtnFunc)
  local function RestoreBtnFunc()
    local function DialogHandler(wnd, infoTable)
      wnd:SetTitle(GetUIText(COMMON_TEXT, "restore_craft_order_sheet"))
      local info = window.info
      if info.craftType == nil then
        wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, {
          directIconInfo = {icon = INVALID_SHEET_ICON},
          emptyIconString = GetCommonText("invalid_craft_order_sheet")
        }))
        local textData = {
          type = "default",
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "craft_order_count_msg", "-")
        }
        wnd:RegisterStack(W_MODULE:Create("period", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      else
        local itemData = {itemInfo = nil}
        local productInfo = X2Craft:GetCraftProductInfo(info.craftType)
        local pInfo = productInfo[1]
        if pInfo ~= nil then
          itemData = {
            itemInfo = X2Item:GetItemInfoByType(pInfo.itemType, info.craftGrade),
            stack = pInfo.amount
          }
        end
        wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
        local textData = {
          type = "default",
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "craft_order_count_msg", tostring(info.craftCount))
        }
        wnd:RegisterStack(W_MODULE:Create("period", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      end
      function wnd:OkProc()
        X2Craft:RestoreCraftOrderSheet()
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, GetCraftOrderBoard():GetId())
  end
  ButtonOnClickHandler(restoreBtn, RestoreBtnFunc)
  function window:SetInfo(info)
    window:Init()
    window.info = info
    if info ~= nil then
      orderInfo:SetInfo(info)
      cancelBtn:Enable(true)
    end
  end
  function window:SetMaterialInfo(infos)
    materialInfo:SetInfo(infos)
    restoreBtn:Enable(true)
  end
  local events = {
    UPDATE_RESTORE_CRAFT_ORDER_ITEM_MATERIAL = function(infos)
      window:SetMaterialInfo(infos)
    end,
    UPDATE_CRAFT_ORDER_SKILL = function(key, fired)
      if key ~= "restore" then
        return
      end
      if fired then
        restoreBtn:Enable(false)
      elseif window.info ~= nil then
        restoreBtn:Enable(true)
      end
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
local function CreateMyListFrame(id, parent)
  local window = parent:CreateChildWidget("emptywidget", id, 0, true)
  window:SetExtent(435, 545)
  local mySheetInfo = W_MODULE:Create("mySheetInfo", window, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("my_craft_order_sheet")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = window:GetWidth(),
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      10,
      0,
      10,
      15
    }
  })
  mySheetInfo:AddAnchor("TOP", window, 0, 0)
  mySheetInfo:AddAnchor("BOTTOM", window, 0, 0)
  local refreshBtn = window:CreateChildWidget("button", "refreshBtn", 0, true)
  refreshBtn:AddAnchor("TOPRIGHT", window, "TOPRIGHT", 0, 0)
  refreshBtn:Show(true)
  ApplyButtonSkin(refreshBtn, BUTTON_STYLE.RESET_BIG)
  local function DataSetFunc(subItem, info)
    local item = subItem.item
    local itemName = subItem.itemName
    local sheetInfo = subItem.sheetInfo
    if info and info ~= "" then
      subItem.slotIndex = info.slotIndex
      item:Init()
      subItem:Show(true)
      local craftType = info.craftType
      local count = info.craftCount
      local grade = info.craftGrade
      if craftType == nil then
        item:SetIconDirectly({icon = INVALID_SHEET_ICON})
        itemName.style:SetColorByKey("default")
        itemName:SetText(GetCommonText("invalid_craft_order_sheet"))
        sheetInfo:UpdateRow("count", {
          value = {string = "-"}
        })
        sheetInfo:UpdateRow("actability", {
          value = {string = "-"}
        })
      else
        local baseInfo = X2Craft:GetCraftBaseInfo(craftType)
        local productInfo = X2Craft:GetCraftProductInfo(craftType)
        local pInfo = productInfo[1]
        if pInfo ~= nil then
          local pItemInfo = X2Item:GetItemInfoByType(pInfo.itemType, grade)
          item:SetInfo(pItemInfo)
          item:SetStack(pInfo.amount)
          F_COLOR.ApplyTextColor(itemName, F_COLOR.Hex2Dec(pItemInfo.gradeColor))
          itemName:SetText(pInfo.item_name)
        else
          itemName:SetText(GetCommonText("no_infomation"))
        end
        local actStr = "-"
        if baseInfo.required_actability_type ~= nil then
          actStr = string.format("%s |,%d;", baseInfo.required_actability_name, baseInfo.required_actability_point)
        end
        sheetInfo:UpdateRow("count", {
          value = {
            string = tostring(count)
          }
        })
        sheetInfo:UpdateRow("actability", {
          value = {string = actStr}
        })
      end
    else
      subItem.slotIndex = nil
      subItem:Show(false)
    end
  end
  local LayoutSetFunc = function(subItem, row, listCtrl)
    local detailBtn = subItem:CreateChildWidget("button", "detailBtn", 0, true)
    detailBtn:AddAnchor("RIGHT", subItem, -4, 0)
    detailBtn:SetStyle("button_search")
    detailBtn:Enable(true)
    local function DetailBtnFunc()
      X2Craft:SetRestoreCraftOrderSlot(subItem.slotIndex)
    end
    ButtonOnClickHandler(detailBtn, DetailBtnFunc)
    function detailBtn:OnEnter()
      SetTooltip(GetCommonText("show_craft_order"), self)
    end
    detailBtn:SetHandler("OnEnter", detailBtn.OnEnter)
    local offset = 10
    local item = CreateIconButton("item", subItem)
    item:AddAnchor("TOPLEFT", subItem, offset, 8)
    subItem.item = item
    local maxWidth = subItem:GetWidth() - offset * 2 - detailBtn:GetWidth()
    local itemName = subItem:CreateChildWidget("textbox", "itemName", 0, true)
    itemName:SetExtent(maxWidth - item:GetWidth(), item:GetHeight())
    itemName:SetAutoResize(false)
    itemName:SetAutoWordwrap(true)
    itemName:AddAnchor("LEFT", item, "RIGHT", 5, 0)
    itemName.style:SetAlign(ALIGN_LEFT)
    itemName.style:SetColorByKey("default")
    local sheetInfo = W_MODULE:Create("sheetInfo", subItem, W_MODULE.TYPES.HEADER_TABLE_BASE, {
      width = maxWidth - 10,
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4602678819172646912,
      valueAnchor = "RIGHT"
    })
    subItem.sheetInfo = sheetInfo
    local rowInfo = {
      {
        key = "count",
        body = {
          title = {
            string = GetCommonText("craft_order_count")
          },
          value = {string = "-"}
        }
      },
      {
        key = "actability",
        body = {
          title = {
            string = GetCommonText("actability")
          },
          value = {string = "-"}
        }
      }
    }
    for i = 1, #rowInfo do
      sheetInfo:AddRow(rowInfo[i].key, rowInfo[i].body)
    end
    sheetInfo:AddAnchor("TOPLEFT", item, "BOTTOMLEFT", 0, 7)
  end
  local scrollList = mySheetInfo:AddModule("scrollList", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 100,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = mySheetInfo:GetContentWidth() - 25,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = LayoutSetFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = DataSetFunc
      }
    }
  })
  function window:Refresh()
    local items = X2Craft:GetMyCraftOrderSheet()
    scrollList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      data = items
    })
  end
  ButtonOnClickHandler(refreshBtn, window.Refresh)
  return window
end
function CreateCraftOrdeRestoreTab(window)
  local restoreFrame = CreateRestoreFrame("restoreFrame", window)
  restoreFrame:AddAnchor("TOPLEFT", window, 0, 10)
  restoreFrame:AddAnchor("BOTTOM", window, 0, -20)
  local myListFrame = CreateMyListFrame("myListFrame", window)
  myListFrame:AddAnchor("TOPLEFT", restoreFrame, "TOPRIGHT", 5, 0)
  myListFrame:AddAnchor("BOTTOMRIGHT", window, 0, -20)
  function window:OnShow()
    X2Craft:SetRestoreCraftOrderSlot(-1)
    myListFrame:Refresh()
    restoreFrame:Init()
  end
  window:SetHandler("OnShow", window.OnShow)
  local events = {
    UPDATE_RESTORE_CRAFT_ORDER_ITEM_SLOT = function(info)
      if window:IsVisible() then
        restoreFrame:SetInfo(info)
        myListFrame:Refresh()
      end
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
end
