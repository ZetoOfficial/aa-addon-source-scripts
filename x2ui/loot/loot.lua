local lootWindow
local function CreateLootWindow(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_300), 380)
  window:AddAnchor("CENTER", parent, 300, 0)
  window:SetTitle(GetUIText(LOOT_TEXT, "wnd_title"))
  window:EnableHidingIsRemove(true)
  window:SetSounds("loot")
  local contentWidth = window:GetWidth() - 60
  local listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_3",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_middle",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_large",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_4",
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      local data = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        return
      end
      X2Loot:LootItem(data.key)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = contentWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local iconOffset = 10
          local iconButton = CreateIconButton("iconButton", subItem)
          iconButton:AddAnchor("LEFT", subItem, iconOffset, 0)
          local OnEnter = function(self)
            local info = self:GetInfo()
            if info == nil then
              return
            end
            ShowTooltip(info.tooltip, self, 1, false, 4)
          end
          iconButton:SetHandler("OnEnter", OnEnter)
          function iconButton:OnClickProc(arg)
            if arg ~= "LeftButton" then
              return
            end
            local info = self:GetInfo()
            if info == nil then
              return
            end
            X2Loot:LootItem(info.key)
          end
          local itemName = subItem:CreateChildWidget("textbox", "itemName", 0, true)
          itemName:SetExtent(subItem:GetWidth() - iconButton:GetWidth() - iconOffset, ICON_SIZE.DEFAULT)
          itemName.style:SetAlign(ALIGN_LEFT)
          itemName.style:SetEllipsis(true)
          itemName:AddAnchor("LEFT", iconButton, "RIGHT", iconOffset, 0)
          itemName.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local iconButton = subItem.iconButton
          local itemName = subItem.itemName
          local row = subItem:GetParent()
          if data then
            iconButton:Show(true)
            itemName:Show(true)
            row:ShowRowBackground(true)
            if data.money ~= nil then
              iconButton:SetStack(0)
              itemName:SetText(F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, data.money))
            elseif data.aapoint ~= nil then
              iconButton:SetStack(0)
              itemName:SetText(F_MONEY:GetCostStringByCurrency(CURRENCY_AA_POINT, data.aapoint))
            else
              iconButton:SetStack(data.stackSize)
              itemName:SetText(data.name)
            end
            iconButton:SetInfo(data)
          else
            iconButton:Show(false)
            itemName:Show(false)
            row:ShowRowBackground(false)
          end
        end
      }
    }
  })
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("allLootBtn", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(LOOT_TEXT, "all_loot"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false,
    clickFunc = function()
      for k = 1, X2Loot:GetNumLootItems() do
        X2Loot:LootItem(k)
      end
      window:Show(false)
    end
  })
  window.allLootBtn = buttonSet.allLootBtn
  window:RegisterStack(listCtrl)
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  local OnClickAllLootBtn = function(self, arg)
    if arg == "LeftButton" then
      for k = 1, X2Loot:GetNumLootItems() do
        X2Loot:LootItem(k)
      end
    end
  end
  buttonSet.allLootBtn:SetHandler("OnClick", OnClickAllLootBtn)
  local LOOT_ALL_SHOW_TIME = 2000
  function window:OnUpdateWindow(dt)
    window.showingTime = window.showingTime + dt
    if LOOT_ALL_SHOW_TIME < window.showingTime then
      window:ReleaseHandler("OnUpdate")
      window:Show(false)
    end
  end
  local function OnHide()
    window:ReleaseHandler("OnUpdate")
    X2Loot:CloseLoot()
  end
  window:SetHandler("OnHide", OnHide)
  local function OnDeleted()
    lootWindow = nil
  end
  window:SetDeletedHandler(OnDeleted)
  function window:FillLootList()
    local itemInfos = {}
    local itemCount = X2Loot:GetNumLootItems()
    for k = 1, itemCount do
      local itemInfo = X2Loot:GetLootingBagItemInfo(k)
      itemInfo.tooltip = X2Loot:GetLootingBagItemTooltipText(k)
      itemInfo.key = k
      table.insert(itemInfos, itemInfo)
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = itemInfos
    })
    buttonSet:UpdateButton("allLootBtn", {
      enable = itemCount > 0 and true or false
    })
  end
  return window
end
local function OnLootBagChanged(setTime)
  if lootWindow == nil then
    lootWindow = CreateLootWindow("lootWindow", "UIParent")
    lootWindow.allLootBtn:Show(not setTime)
    if setTime then
      lootWindow.showingTime = 0
      lootWindow:SetHandler("OnUpdate", lootWindow.OnUpdateWindow)
    end
  end
  lootWindow:FillLootList()
  lootWindow:Show(true)
end
UIParent:SetEventHandler("LOOT_BAG_CHANGED", OnLootBagChanged)
local function OnLootBagClose()
  if lootWindow ~= nil then
    if lootWindow:HasHandler("OnUpdate") then
      return
    end
    lootWindow:Show(false)
  end
end
UIParent:SetEventHandler("LOOT_BAG_CLOSE", OnLootBagClose)
