local guildBankInven, guildBankInvenSelect
local guildBankAdepter = {}
function guildBankAdepter:HandleClick(virtualSlotIdx)
end
function guildBankAdepter:HandleUse(virtualSlotIdx)
  X2GuildBank:HandleUse(virtualSlotIdx)
end
function guildBankAdepter:GetBagItemInfo(realSlotIdx, needInfo)
  if needInfo ~= nil then
    return X2GuildBank:GetBagItemInfo(realSlotIdx, needInfo)
  end
  return X2GuildBank:GetBagItemInfo(realSlotIdx)
end
function guildBankAdepter:GetBagCooldown(realSlotIdx)
  return X2Bag:GetBagCooldown(realSlotIdx)
end
function guildBankAdepter:ItemIdentifier(realSlotIdx)
  return X2GuildBank:ItemIdentifier(realSlotIdx)
end
function guildBankAdepter:IsLocked(realSlotIdx)
  return X2GuildBank:IsLocked(realSlotIdx)
end
function guildBankAdepter:IsConfirmedSlot(virtualSlotIdx)
  return X2GuildBank:IsConfirmedSlot(virtualSlotIdx)
end
function guildBankAdepter:IsInvalidSlot(virtualSlotIdx)
  return X2GuildBank:IsInvalidSlot(virtualSlotIdx)
end
function guildBankAdepter:SlotByIdx(virtualSlotIdx)
  return X2GuildBank:SlotByIdx(virtualSlotIdx)
end
function guildBankAdepter:CreateTab(iconIdx, tabDescText, itemGroupTypes)
  return X2GuildBank:CreateTab(iconIdx, tabDescText, itemGroupTypes)
end
function guildBankAdepter:EditTab(tabIdx, iconIdx, tabDescText, itemGroupTypes)
  return X2GuildBank:EditTab(tabIdx, iconIdx, tabDescText, itemGroupTypes)
end
function guildBankAdepter:SwitchTab(tabIdx)
  X2GuildBank:SwitchTab(tabIdx)
end
function guildBankAdepter:RemoveCurrentTab()
  X2GuildBank:RemoveTab(X2GuildBank:CurrentTabIdx())
end
function guildBankAdepter:RemoveTab(tabIdx)
  X2GuildBank:RemoveTab(tabIdx)
end
function guildBankAdepter:Slots()
  return X2GuildBank:Slots()
end
function guildBankAdepter:Modified()
  return X2GuildBank:Modified()
end
function guildBankAdepter:TabCount()
  return X2GuildBank:TabCount()
end
function guildBankAdepter:ItemDurability(realSlotIdx)
  local checkRepairable = false
  return X2GuildBank:ItemDurability(realSlotIdx, checkRepairable)
end
function guildBankAdepter:ItemRequireLevel(realSlotIdx)
  return X2GuildBank:ItemRequireLevel(realSlotIdx)
end
function guildBankAdepter:Confirm()
end
function guildBankAdepter:OnHideProc()
  X2GuildBank:GuildBankWindowClosed()
  if guildBankInvenSelect ~= nil then
    GuildBankInventorySelectButtons(true)
  end
end
function guildBankAdepter:TabInfo(tabIdx)
  local descText, iconIdx, filterGroups = X2GuildBank:TabInfo(tabIdx)
  return descText, iconIdx, filterGroups
end
function guildBankAdepter:TabInfos()
  local descTexts, icons = X2GuildBank:TabInfos()
  return descTexts, icons
end
function guildBankAdepter:CurrentTabIdx()
  return X2GuildBank:CurrentTabIdx()
end
function guildBankAdepter:ItemStackStr(realSlotIdx)
  local itemType, _ = X2GuildBank:ItemIdentifier(realSlotIdx)
  if itemType == nil then
    return ""
  end
  if X2Item:IsStackable(itemType) == false then
    return ""
  end
  local count = X2GuildBank:ItemStack(realSlotIdx)
  if count == nil or count <= 1 then
    return ""
  end
  return tostring(count)
end
function guildBankAdepter:Capacity()
  return X2GuildBank:Capacity()
end
function guildBankAdepter:IsExpandable()
  return false
end
function guildBankAdepter:ExpandBtnVisible()
  return false
end
function guildBankAdepter:SetItemSlot(btn, slot, virtual)
  btn:EstablishVirtualSlot(ISLOT_GUILD_BANK, slot, virtual)
end
function guildBankAdepter:CanSaveMoney()
  return true
end
function guildBankAdepter:ManualSort()
  X2GuildBank:ManualSort()
end
function guildBankAdepter:CanManualSort()
  return true
end
function guildBankAdepter:SetSearchKeyword(text)
  X2GuildBank:SetSearchKeyword(text)
end
function guildBankAdepter:GetSearchKeyword()
  return X2GuildBank:GetSearchKeyword()
end
local guildBankViewAdepter = {}
function guildBankViewAdepter:GetTitleText()
  local text
  text = GetUIText(WINDOW_TITLE_TEXT, "guildBankCell", tostring(X2GuildBank:GetCellNumber()))
  return text
end
function guildBankViewAdepter:GetExpandButtonText()
  return locale.inven.expandCoffer
end
function guildBankViewAdepter:CreateItemAndCapacityCounterLabel(id, parent)
  local widget = W_CTRL.CreateLabel(id, parent)
  widget:SetAutoResize(true)
  widget.style:SetAlign(ALIGN_RIGHT)
  widget.style:SetFontSize(FONT_SIZE.SMALL)
  widget:SetHeight(FONT_SIZE.SMALL)
  function parent:guildBankUpdateEvent(...)
    local itemCount = X2GuildBank:CountItems()
    local capacity = X2GuildBank:Capacity()
    widget:SetText(F_TEXT.SetSlashFormat(itemCount, capacity))
  end
  widget:SetHandler("OnEvent", function(this, event, ...)
    parent:guildBankUpdateEvent(...)
  end)
  widget:RegisterEvent("GUILD_BANK_UPDATE")
  parent:guildBankUpdateEvent()
  return widget
end
function guildBankViewAdepter:CreateMoneyLabel(id, parent)
  local module = W_MODULE:Create(id, parent, W_MODULE.TYPES.VALUE_BOX)
  module:SetWidth(235)
  local function moneyEvent(...)
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "fund_in_hand",
      [W_MODULE.ATTRIBUTE.VALUE] = X2GuildBank:GetGuildBankMoneyString()
    }
    module:SetData(data)
  end
  module:SetHandler("OnEvent", function(this, event, ...)
    moneyEvent(event, ...)
  end)
  module:RegisterEvent("GUILD_BANK_MONEY_UPDATE")
  moneyEvent()
  return module
end
function guildBankViewAdepter:GetCurrency()
  return X2GuildBank:GetCurrency()
end
function guildBankViewAdepter:CreateAAPointLabel(id, parent)
  return CreateEmptyWindow(id, parent)
end
function guildBankViewAdepter:CreateStoreButton(parent)
  local storeBtn = parent:CreateChildWidget("button", "storeBtn", 0, false)
  storeBtn:SetStyle("deposit_withdrawal")
  local OnEnter = function(self)
    SetTooltip(locale.inven.paying_drawing, self)
  end
  storeBtn:SetHandler("OnEnter", OnEnter)
  local function StoreBtnLeftClickFunc(self)
    if guildBankInven.storeWnd == nil then
      guildBankInven.storeWnd = CreateStoreGuildBankWnd(guildBankInven)
      guildBankInven.storeWnd:Show(true)
      local function OnHide()
        guildBankInven.storeWnd = nil
      end
      guildBankInven.storeWnd:SetHandler("OnHide", OnHide)
    else
      guildBankInven.storeWnd:Show(not guildBankInven.storeWnd:IsVisible())
    end
  end
  ButtonOnClickHandler(storeBtn, StoreBtnLeftClickFunc)
  return storeBtn
end
function guildBankViewAdepter:CreateLootGachaButton(parent)
  return nil
end
function guildBankViewAdepter:CreateLockButton(parent)
  return nil
end
function guildBankViewAdepter:CreateTipIcon(parent)
  return nil
end
function guildBankViewAdepter:CreateEnchantButton(parent)
  return nil
end
function guildBankViewAdepter:CreateRepairButton(parent)
  return nil
end
function guildBankViewAdepter:CreateLookConvertButton(parent)
  return nil
end
local guildBankInjector = {}
function guildBankInjector:PreClickSlot(realSlot)
  if X2Input:IsShiftKeyDown() and X2Chat:IsActivatedChatInput() then
    local linkText = X2GuildBank:GetLinkText(realSlot)
    if AddLinkItem(linkText) == true then
      return true
    end
  end
  return false
end
function guildBankInjector:PreUseSlot(realSlot)
  if GuildBankItemToEmptyBagSlot(realSlot) then
    return true
  end
  return false
end
function guildBankInjector:Update(realSlot)
  local searched, enable = X2GuildBank:IsSlotSearched(realSlot.realSlotIdx)
  if searched == true and enable == false then
    if realSlot.searchColored ~= true then
      realSlot.searchColored = true
      realSlot:SetDisableColor(true)
    end
  elseif realSlot.searchColored ~= false then
    realSlot.searchColored = false
    realSlot:SetDisableColor(true)
  end
end
function guildBankInjector:Show()
  ADDON:ShowContent(UIC_BAG, true)
end
function guildBankInjector:Hide()
  X2GuildBank:Sync()
end
local bagEvents = {
  GUILD_BANK_UPDATE = function(bagId, slotId)
    if slotId == nil then
      return
    end
    guildBankInven:UpdateAt(slotId)
  end,
  GUILD_BANK_TAB_SORTED = function()
    guildBankInven:Update()
  end,
  GUILD_BANK_TAB_SWITCHED = function()
    guildBankInven:Update()
    guildBankInven.tab:Update()
    guildBankInven.tab:SetCurrentTab()
  end,
  GUILD_BANK_TAB_CREATED = function()
    guildBankInven:Update()
    guildBankInven.tab:Update()
    guildBankInven.tab:SetCurrentTab()
  end,
  GUILD_BANK_TAB_REMOVED = function()
    guildBankInven.tab:Update()
  end,
  GUILD_BANK_INDEX_SHOW = function(isRealSlotShow)
    guildBankAdepter.isRealSlotShow = isRealSlotShow
    if guildBankInven:IsVisible() then
      guildBankInven:Update()
    end
  end,
  ENTERED_WORLD = function()
    guildBankInven:Update()
  end,
  INVEN_SLOT_SPLIT = function(invenType, slot)
    if invenType ~= "guildBank" then
      return
    end
    local maxValue = X2GuildBank:ItemStack(slot)
    if maxValue <= 0 then
      return
    end
    guildBankInven.spinner:SetMinMaxValues(0, maxValue)
    guildBankInven.spinner.oldSlot = slot
    guildBankInven.spinner:Show(true)
  end,
  GUILD_BANK_INTERACTION_END = function()
    if not guildBankInven:IsVisible() then
      return
    end
    guildBankInven:Show(false)
  end,
  TARGET_CHANGED = function()
    if not guildBankInven:IsVisible() then
      return
    end
    guildBankInven:Show(false)
  end,
  INTERACTION_END = function()
    if not guildBankInven:IsVisible() then
      return
    end
    guildBankInven:Show(false)
  end,
  NPC_INTERACTION_END = function()
    if not guildBankInven:IsVisible() then
      return
    end
    guildBankInven:Show(false)
  end
}
function ToggleGuildBankInventory(isShow)
  if isShow == true and guildBankInven == nil then
    guildBankInven = CreateInventory("guildBankInven", "UIParent", guildBankAdepter, guildBankViewAdepter, guildBankInjector, "guildBank")
    guildBankInven:AddAnchor("CENTER", "UIParent", 0, 0)
    guildBankInven:SetSounds("coffer")
    guildBankInven:SetCloseOnEscape(true, true)
    guildBankInven.spinner = CreateSplitItemWindow("spinner", guildBankInven)
    guildBankInven.spinner:Show(false)
    guildBankInven.spinner:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
    function guildBankInven.spinner:SplitProc(value)
      X2GuildBank:PickupGuildBankItemPartial(self.oldSlot, value)
    end
    guildBankInven:SetHandler("OnEvent", function(this, event, ...)
      bagEvents[event](...)
    end)
    RegistUIEvent(guildBankInven, bagEvents)
  end
  if guildBankInven ~= nil then
    guildBankInven:Show(isShow)
  end
  return true
end
local guildBankInventorySelectEvents = {
  ENTERED_WORLD = function()
    if not guildBankInvenSelect:IsVisible() then
      return
    end
    guildBankInvenSelect:Update()
  end,
  TARGET_CHANGED = function()
    if not guildBankInvenSelect:IsVisible() then
      return
    end
    guildBankInvenSelect:Show(false)
  end,
  INTERACTION_END = function()
    if not guildBankInvenSelect:IsVisible() then
      return
    end
    guildBankInvenSelect:Show(false)
  end,
  NPC_INTERACTION_END = function()
    if not guildBankInvenSelect:IsVisible() then
      return
    end
    guildBankInvenSelect:Show(false)
  end,
  GUILD_BANK_INTERACTION_END = function()
    if not guildBankInvenSelect:IsVisible() then
      return
    end
    guildBankInvenSelect:Show(false)
  end,
  LEFT_LOADING = function()
    if not guildBankInvenSelect:IsVisible() then
      return
    end
    guildBankInvenSelect:Show(false)
  end
}
function GuildBankInventorySelectButtons(isEnable)
  if guildBankInvenSelect ~= nil then
    local info = X2Faction:GetGuildFunctionStatus(EGFT_BANK)
    for j = 1, #guildBankInvenSelect.btns do
      guildBankInvenSelect.btns[j]:Enable(isEnable and j <= info.level)
    end
  end
end
function ToggleGuildBankInventorySelect(isShow)
  if isShow == true and guildBankInvenSelect == nil then
    guildBankInvenSelect = CreateWindow("guildBankInvenSelect", "UIParent", "guildBankSelect")
    guildBankInvenSelect:SetExtent(510, 220)
    guildBankInvenSelect:Show(false)
    guildBankInvenSelect:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "guildBank"))
    guildBankInvenSelect:AddAnchor("CENTER", "UIParent", 0, 0)
    guildBankInvenSelect:SetSounds("coffer")
    guildBankInvenSelect:SetCloseOnEscape(true, true)
    do
      local btns = {}
      local labels = {}
      local x = -180
      local y = 50
      for i = 1, 8 do
        local xoffset = 115 * ((i - 1) % 4)
        local yoffset = 80 * math.floor((i - 1) / 4)
        local btntitle = string.format("guildBankInvenSelectTitle%d", i)
        labels[i] = guildBankInvenSelect:CreateChildWidget("label", btntitle, 0, true)
        labels[i]:SetAutoResize(true)
        labels[i]:SetHeight(FONT_SIZE.LARGE)
        labels[i].style:SetFontSize(FONT_SIZE.LARGE)
        labels[i]:AddAnchor("TOP", guildBankInvenSelect, x + xoffset, y + yoffset)
        labels[i].style:SetAlign(ALIGN_CENTER)
        labels[i].style:SetColorByKey("default")
        labels[i]:SetText(GetUIText(COMMON_TEXT, "guildBankCell", tostring(i)))
        local btnname = string.format("guildBankInvenSelectButton%d", i)
        btns[i] = guildBankInvenSelect:CreateChildWidget("button", btnname, 0, false)
        ApplyButtonSkin(btns[i], BUTTON_BASIC.GUILDBANK_CELL_BUTTON)
        btns[i]:AddAnchor("TOP", guildBankInvenSelect, x + xoffset, y + 20 + yoffset)
        btns[i]:Show(true)
        local function GuildBankShowCell(self)
          local cell = 0
          for j = 1, #btns do
            if btns[j] == self then
              cell = j
            end
          end
          X2GuildBank:ShowCell(cell)
          GuildBankInventorySelectButtons(false)
        end
        btns[i]:SetHandler("OnClick", GuildBankShowCell)
      end
      guildBankInvenSelect.btns = btns
      guildBankInvenSelect:SetHandler("OnEvent", function(this, event, ...)
        guildBankInventorySelectEvents[event](...)
      end)
      RegistUIEvent(guildBankInvenSelect, guildBankInventorySelectEvents)
      local function OnHide()
        guildBankInvenSelect:Show(false)
      end
      guildBankInvenSelect:SetHandler("OnHide", OnHide)
    end
  end
  if guildBankInvenSelect ~= nil then
    if isShow then
      GuildBankInventorySelectButtons(true)
    end
    guildBankInvenSelect:Show(isShow)
  end
  return true
end
ADDON:RegisterContentTriggerFunc(UIC_GUILD_BANK, ToggleGuildBankInventorySelect)
local ShowGuildBankInven = function()
  ToggleGuildBankInventory(true)
end
UIParent:SetEventHandler("GUILD_BANK_INVEN_SHOW", ShowGuildBankInven)
function BagItemToEmptyGuildBankSlot(slot)
  if guildBankInven ~= nil and guildBankInven:IsVisible() then
    X2Bag:MoveToEmptyGuildBankSlot(slot)
    return true
  end
  return false
end
