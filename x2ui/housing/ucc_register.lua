local SetViewOfUccRegisterWindow = function(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = CreateWindow(id, parent, "housing_ucc")
  window.parent = parent
  window:EnableHidingIsRemove(true)
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  window:AddAnchor("LEFT", "UIParent", sideMargin, 0)
  window:SetTitle(GetUIText(HOUSING_TEXT, "housing_ucc"))
  local label_description = W_MODULE:Create("label_description", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "housing_ucc_description")
  })
  window:RegisterStack(label_description)
  local housingUccTab = {}
  housingUccTab[HOUSING_UCC_TAB.APPLY_UCC] = GetUIText(HOUSING_TEXT, "housing_ucc_apply")
  housingUccTab[HOUSING_UCC_TAB.REVERT_UCC] = GetUIText(HOUSING_TEXT, "housing_ucc_remove")
  local contentWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local tab = W_TAB.CreateTab("tab", window)
  tab:AddTabs(housingUccTab)
  tab:SetWidth(contentWidth)
  tab:RemoveAllAnchors()
  window.uccApplyWindow = tab.window[HOUSING_UCC_TAB.APPLY_UCC]
  window.uccRevertWindow = tab.window[HOUSING_UCC_TAB.REVERT_UCC]
  local widgetWidth = window.tab:GetWidth()
  local CanRemove = function()
    local infos = X2House:GetHousingUccInfo()
    for i = 1, #infos do
      local info = infos[i]
      if info.canRemove == 1 then
        return true
      end
    end
    return false
  end
  function window:UpdateTab()
    local enable = CanRemove()
    tab:EnableTab(HOUSING_UCC_TAB.REVERT_UCC, enable)
    if not enable then
      tab:SelectTab(HOUSING_UCC_TAB.APPLY_UCC)
    end
  end
  window:UpdateTab()
  local selectPos = W_MODULE:Create("selectPos", tab, W_MODULE.TYPES.TITLE_BOX, {title = ""}, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = widgetWidth
  })
  local selectPosComboBox = W_CTRL.CreateComboBox("selectPosComboBox", selectPos)
  selectPos:AddBody(selectPosComboBox, true)
  tab:RegisterStack(0, selectPos)
  local selectItem = W_MODULE:Create("selectItem", tab, W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(HOUSING_TEXT, "housing_ucc_use_item")
    },
    itemIconInfo = {}
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = widgetWidth
  })
  window.itemSlot = selectItem
  tab:RegisterStack(0, selectItem)
  local ItemButtonLeftClickFunc = function()
    if X2Cursor:GetCursorPickedBagItemIndex() ~= 0 then
      X2House:SetUccItemSlotFromPick()
    end
  end
  local ItemButtonRightClickFunc = function()
    X2House:ClearUccItemSlot()
  end
  ButtonOnClickHandler(selectItem.iconButton, ItemButtonLeftClickFunc, ItemButtonRightClickFunc)
  function selectItem.iconButton:procOnEnter()
    local info = self:GetInfo()
    if info == nil then
      if window.uccApplyWindow:IsVisible() then
        SetTooltip(GetUIText(HOUSING_TEXT, "housing_ucc_emtpy_apply_slot_tooltip"), self)
      elseif window.uccRevertWindow:IsVisible() then
        SetTooltip(GetUIText(HOUSING_TEXT, "housing_ucc_emtpy_remove_slot_tooltip"), self)
      end
    else
      self:SetTooltip(self.info)
    end
  end
  tab:ApplyAutoHeightByStack()
  window:RegisterStack(tab, 10)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  window.buttonSet = buttonSet
  buttonSet:AddButton("btn_preview", {
    tooltip = GetUIText(STORE_TEXT, "preview"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    skin = "button_search",
    enable = false,
    clickFunc = function()
      local info = selectPosComboBox:GetSelectedInfo()
      if info == nil then
        return
      end
      if window.uccApplyWindow:IsVisible() then
        X2House:Preview(info.value, false)
      elseif window.uccRevertWindow:IsVisible() then
        X2House:Preview(info.value, true)
      end
    end
  })
  buttonSet:AddButton("btn_ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "apply"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    enable = false,
    clickFunc = function()
      local function OpenInitDialog(pos)
        local info = selectPosComboBox:GetSelectedInfo()
        if info == nil then
          return
        end
        local function DialogHandler(wnd)
          wnd:SetTitle(GetUIText(HOUSING_TEXT, "housing_ucc"))
          local desc
          if window.uccApplyWindow:IsVisible() then
            desc = GetUIText(HOUSING_TEXT, "housing_ucc_apply_description")
          elseif window.uccRevertWindow:IsVisible() then
            desc = GetUIText(HOUSING_TEXT, "housing_ucc_remove_description")
          end
          wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, {
            [W_MODULE.ATTRIBUTE.TEXT] = desc
          }))
          local item = X2House:GetHousingUccItemInfo()
          local itemData = {
            itemInfo = X2Item:GetItemInfoByType(item.itemType),
            stack = 1
          }
          wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
          local textData = {
            type = "warning",
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "housing_ucc_use_item_description")
          }
          wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
          function wnd:OkProc()
            if window.uccApplyWindow:IsVisible() then
              X2House:UseApplyUccItem(info.value, false)
            elseif window.uccRevertWindow:IsVisible() then
              X2House:UseApplyUccItem(pos, true)
            end
          end
        end
        X2DialogManager:RequestDialog(DialogHandler, window:GetId())
      end
      OpenInitDialog(selectPosComboBox:GetSelectedInfo().value)
    end
  })
  window:RegisterStack(buttonSet)
  local function SetDataApplyWindow()
    selectPos:SetData({
      title = GetUIText(HOUSING_TEXT, "housing_ucc_select_apply")
    })
    local datas = {}
    local infos = X2House:GetHousingUccInfo()
    for i = 1, #infos do
      local info = infos[i]
      local pos = info.position
      local data = {
        text = HOUSING_UCC_POSITION[pos].text,
        value = pos
      }
      table.insert(datas, data)
    end
    selectPosComboBox:AppendItems(datas, true)
    selectPosComboBox:Select(1)
    selectItem:SetData({
      titleInfo = {
        title = GetUIText(HOUSING_TEXT, "housing_ucc_use_item")
      },
      itemIconInfo = {itemInfo = nil, stack = 1}
    })
    buttonSet:UpdateButton("btn_ok", {enable = false})
    buttonSet:UpdateButton("btn_preview", {enable = false})
  end
  local function SetDataRevertWindow()
    selectPos:SetData({
      title = GetUIText(HOUSING_TEXT, "housing_ucc_select_remove")
    })
    local datas = {}
    local infos = X2House:GetHousingUccInfo()
    local selectableValue
    for i = 1, #infos do
      local info = infos[i]
      local pos = info.position
      local data = {
        text = HOUSING_UCC_POSITION[pos].text,
        value = pos,
        enable = info.canRemove == 1 and true or false
      }
      if selectableValue == nil and info.canRemove == 1 then
        selectableValue = pos
      end
      table.insert(datas, data)
    end
    selectPosComboBox:AppendItems(datas, false, true)
    if selectPosComboBox:IsEnabled() then
      selectPosComboBox:SelectByValue(selectableValue)
    end
    selectItem:SetData({
      titleInfo = {
        title = GetUIText(HOUSING_TEXT, "housing_ucc_use_item")
      },
      itemIconInfo = {itemInfo = nil, stack = 1}
    })
    buttonSet:UpdateButton("btn_ok", {enable = false})
    buttonSet:UpdateButton("btn_preview", {enable = false})
  end
  function tab:OnTabChangedProc()
    if window.uccApplyWindow:IsVisible() then
      SetDataApplyWindow()
      X2House:EnterUccApply()
    elseif window.uccRevertWindow:IsVisible() then
      SetDataRevertWindow()
      X2House:EnterUccRemove()
    end
  end
  SetDataApplyWindow()
  window:ApplyAutoHeightByStack()
  return window
end
function SetHousingUccEventFunction(window)
  local Events = {
    HOUSING_UCC_LEAVE = function()
      if not X2House:IsMyHouse() then
        return
      end
      window:ClearSlot()
    end,
    HOUSING_UCC_ITEM_SLOT_SET = function()
      if not X2House:IsMyHouse() then
        return
      end
      window:SetSlot()
    end,
    HOUSING_UCC_ITEM_SLOT_CLEAR = function()
      if not X2House:IsMyHouse() then
        return
      end
      window:ClearSlot()
    end,
    HOUSING_UCC_UPDATED = function()
      if not X2House:IsMyHouse() then
        return
      end
      local infos = X2House:GetHousingUccInfo()
      local revertWnd = window.uccRevertWindow
      window:UpdateTab()
    end,
    HOUSING_UCC_CLOSE = function()
      window:Show(false)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    Events[event](...)
  end)
  RegistUIEvent(window, Events)
  function window:SetSlot()
    local itemInfo = X2House:GetHousingUccItemInfo()
    if itemInfo ~= nil then
      window.itemSlot:SetData({
        titleInfo = {
          title = GetUIText(HOUSING_TEXT, "housing_ucc_use_item")
        },
        itemIconInfo = {itemInfo = itemInfo, stack = 1}
      })
      window.buttonSet:UpdateButton("btn_ok", {enable = true})
      window.buttonSet:UpdateButton("btn_preview", {enable = true})
    else
      window.itemSlot:SetData({
        titleInfo = {
          title = GetUIText(HOUSING_TEXT, "housing_ucc_use_item")
        },
        itemIconInfo = {itemInfo = nil, stack = 1}
      })
      window.buttonSet:UpdateButton("btn_ok", {enable = false})
      window.buttonSet:UpdateButton("btn_preview", {enable = false})
    end
  end
  function window:ClearSlot()
    window.itemSlot:SetData({
      titleInfo = {
        title = GetUIText(HOUSING_TEXT, "housing_ucc_use_item")
      },
      itemIconInfo = {itemInfo = nil, stack = 1}
    })
    window.buttonSet:UpdateButton("btn_ok", {enable = false})
    window.buttonSet:UpdateButton("btn_preview", {enable = false})
  end
end
function CreateUccRegisterWindow(id, parent)
  local window = SetViewOfUccRegisterWindow(id, parent)
  function window:ShowProc()
    ShowHousingMainTainWindow(false)
    SetHousingUccEventFunction(self)
    X2House:EnterUccApply()
    ADDON:ShowContent(UIC_BAG, true)
  end
  function window:HideProc()
    X2House:LeaveUccItem()
  end
  return window
end
