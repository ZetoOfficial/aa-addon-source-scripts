local CreateContentWindow = function(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350), 580)
  window:AddAnchor("CENTER", parent, 0, 0)
  window:SetTitle(GetUIText(COMMON_TEXT, "selective_item"))
  local contentWidth = window:GetWidth() - 40
  local srcItemText = W_MODULE:Create("srcItemText", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = ""
  })
  window:RegisterStack(srcItemText)
  local contentLabel = W_MODULE:Create("contentLabel", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = ""
  })
  window:RegisterStack(contentLabel, TEXTBOX_LINE_SPACE.MIDDLE)
  local titleBox = W_MODULE:Create("titleBox", window, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("selective_item_list_title")
  }, {
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      10,
      5,
      10,
      10
    }
  })
  local scrollList = titleBox:AddModule("scrollList", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_middle",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_small",
    [W_MODULE.ATTRIBUTE.USE_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC] = function(checked, relatedData)
      X2Bag:SetSelectiveItem(relatedData.idx, checked)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = titleBox:GetWidth() - MARGIN.WINDOW_SIDE * 2,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local xOffset = row:GetCheckboxWidth()
          local itemWnd = CreateIconButton("itemWnd", subItem, "constant")
          itemWnd:AddAnchor("LEFT", subItem, xOffset, 0)
          itemWnd:Show(false)
          subItem.itemWnd = itemWnd
          local itemName = subItem:CreateChildWidget("label", "itemName", 0, true)
          itemName:SetExtent(subItem:GetWidth() - xOffset - itemWnd:GetWidth() - 10, FONT_SIZE.MIDDLE)
          itemName:AddAnchor("LEFT", itemWnd, "RIGHT", 10, 0)
          itemName.style:SetColorByKey("middle_title")
          itemName.style:SetAlign(ALIGN_LEFT)
          itemName.style:SetEllipsis(true)
          itemName:Show(false)
          subItem.itemName = itemName
          function itemWnd:OnClickProc()
            local newChecked = not row:GetChecked()
            row:UpdateCheckbox({
              checkedInfo = {checked = newChecked, trigger = true}
            })
            subItem.checked = newChecked
          end
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data ~= nil then
            subItem.itemWnd:Show(true)
            subItem.itemName:Show(true)
            subItem.itemName:SetText(data.name)
            local itemInfo = X2Item:GetItemInfoByType(data.type, data.grade)
            subItem.itemWnd:SetInfo(itemInfo)
            subItem.itemWnd:SetStack(data.count)
          else
            subItem.itemWnd:Show(false)
            subItem.itemName:Show(false)
          end
        end
      }
    }
  }, false)
  window:RegisterStack(titleBox)
  local stackFrame = window:CreateChildWidget("emptyWidget", "stackFrame", 0, false)
  window:RegisterStack(stackFrame, 10)
  local spinner = W_ETC.CreateSpinner("spinner", window)
  spinner:AddAnchor("RIGHT", stackFrame, 0, 0)
  local height = spinner:GetHeight()
  stackFrame:SetExtent(contentWidth - 15, height)
  local itemCountText = window:CreateChildWidget("textbox", "itemCountText", 0, false)
  itemCountText:SetExtent(stackFrame:GetWidth() - spinner:GetWidth() - 10, height)
  itemCountText:AddAnchor("LEFT", stackFrame, 0, 0)
  itemCountText.style:SetAlign(ALIGN_LEFT)
  itemCountText.style:SetColorByKey("middle_title")
  itemCountText:SetText(GetCommonText("the_number_of"))
  local warningTextLabel = W_MODULE:Create("warningTextLabel", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = "",
    [W_MODULE.ATTRIBUTE.TYPE] = "warning"
  })
  window:RegisterStack(warningTextLabel, 15)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  window:RegisterStack(buttonSet, 20)
  buttonSet:AddButton("okButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false,
    clickFunc = function()
      X2Bag:SetSelectiveTryCount(tonumber(spinner:GetCurValue()))
      X2Bag:HandleSelectiveItems()
      window:Show(false)
    end
  })
  buttonSet:AddButton("cancelButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  local function SelectiveItemList(data)
    buttonSet:UpdateButton("okButton", {enable = false})
    local SetItemName = function(name, grade, gradeColor)
      local resultText = ""
      if grade == nil then
        resultText = name
      else
        resultText = string.format("%s[%s]", F_COLOR.SetHexFormatToGradeColor(gradeColor), name)
      end
      return resultText
    end
    local srcItem = data.srcItem
    srcItemText:SetText(SetItemName(srcItem.name, srcItem.grade, srcItem.gradeColor))
    local selectionCount = data.select
    local contentStr = X2Locale:LocalizeUiText(COMMON_TEXT, "selective_item_desc", tostring(selectionCount))
    if data.is_multi then
      contentStr = string.format([[
%s
%s%s]], contentStr, F_COLOR.GetColor("blue", true), GetCommonText("selective_item_multi_desc"))
    end
    contentLabel:SetText(contentStr)
    warningTextLabel:SetText(GetUIText(COMMON_TEXT, data.popup_text))
    spinner:SetMinMaxValues(1, data.maxTryCount)
    scrollList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = data.itemTables
    })
    window:ApplyAutoHeightByStack()
  end
  function window:ReadyStatusUpdated(status)
    buttonSet:UpdateButton("okButton", {enable = status})
  end
  local lockSlotIndex
  local events = {
    SKILL_SELECTIVE_ITEM = function(list, usingSlotIndex)
      if window:IsVisible() == false then
        window:Show(true)
      end
      SelectiveItemList(list)
      if lockSlotIndex ~= nil then
        X2Bag:UnlockSlot(lockSlotIndex)
      end
      lockSlotIndex = usingSlotIndex
      X2Bag:LockSlot(lockSlotIndex)
    end,
    SKILL_SELECTIVE_ITEM_NOT_AVAILABLE = function()
      AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(COMMON_TEXT, "selective_item_not_available"))
    end,
    SKILL_SELECTIVE_ITEM_READY_STATUS = function(status)
      window:ReadyStatusUpdated(status.ready)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  local function OnHide()
    if lockSlotIndex ~= nil then
      X2Bag:UnlockSlot(lockSlotIndex)
      lockSlotIndex = nil
    end
  end
  window:SetHandler("OnHide", OnHide)
  return window
end
CreateContentWindow("selectiveItemWnd", "UIParent")
