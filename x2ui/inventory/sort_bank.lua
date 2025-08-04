local bankInven
function GetBankInventory()
  return bankInven
end
local bankAdepter = {}
function bankAdepter:HandleClick(virtualSlotIdx)
end
function bankAdepter:HandleUse(virtualSlotIdx)
  X2Bank:HandleUse(virtualSlotIdx)
end
function bankAdepter:GetBagItemInfo(realSlotIdx, needInfo)
  if needInfo ~= nil then
    return X2Bank:GetBagItemInfo(realSlotIdx, needInfo)
  end
  return X2Bank:GetBagItemInfo(realSlotIdx)
end
function bankAdepter:GetBagCooldown(realSlotIdx)
  return X2Bag:GetBagCooldown(realSlotIdx)
end
function bankAdepter:ItemIdentifier(realSlotIdx)
  return X2Bank:ItemIdentifier(realSlotIdx)
end
function bankAdepter:IsLocked(realSlotIdx)
  return X2Bank:IsLocked(realSlotIdx)
end
function bankAdepter:IsConfirmedSlot(virtualSlotIdx)
  return X2Bank:IsConfirmedSlot(virtualSlotIdx)
end
function bankAdepter:IsInvalidSlot(virtualSlotIdx)
  return X2Bank:IsInvalidSlot(virtualSlotIdx)
end
function bankAdepter:SlotByIdx(virtualSlotIdx)
  return X2Bank:SlotByIdx(virtualSlotIdx)
end
function bankAdepter:CreateTab(iconIdx, tabDescText, itemGroupTypes)
  return X2Bank:CreateTab(iconIdx, tabDescText, itemGroupTypes)
end
function bankAdepter:EditTab(tabIdx, iconIdx, tabDescText, itemGroupTypes)
  return X2Bank:EditTab(tabIdx, iconIdx, tabDescText, itemGroupTypes)
end
function bankAdepter:SwitchTab(tabIdx)
  X2Bank:SwitchTab(tabIdx)
end
function bankAdepter:RemoveCurrentTab()
  X2Bank:RemoveTab(X2Bank:CurrentTabIdx())
end
function bankAdepter:RemoveTab(tabIdx)
  X2Bank:RemoveTab(tabIdx)
end
function bankAdepter:ManualSort()
  X2Bank:ManualSort()
end
function bankAdepter:Slots()
  return X2Bank:Slots()
end
function bankAdepter:Modified()
  return X2Bank:Modified()
end
function bankAdepter:TabCount()
  return X2Bank:TabCount()
end
function bankAdepter:ItemDurability(realSlotIdx)
  local checkRepairable = false
  return X2Bank:ItemDurability(realSlotIdx, checkRepairable)
end
function bankAdepter:ItemRequireLevel(realSlotIdx)
  return X2Bank:ItemRequireLevel(realSlotIdx)
end
function bankAdepter:Confirm()
end
function bankAdepter:TabInfo(tabIdx)
  local descText, iconIdx, filterGroups = X2Bank:TabInfo(tabIdx)
  return descText, iconIdx, filterGroups
end
function bankAdepter:TabInfos()
  local descTexts, icons = X2Bank:TabInfos()
  return descTexts, icons
end
function bankAdepter:CurrentTabIdx()
  return X2Bank:CurrentTabIdx()
end
function bankAdepter:ItemStackStr(realSlotIdx)
  local itemType, _ = X2Bank:ItemIdentifier(realSlotIdx)
  if itemType == nil then
    return ""
  end
  if X2Item:IsStackable(itemType) == false then
    return ""
  end
  local count = X2Bank:ItemStack(realSlotIdx)
  if count == nil or count <= 1 then
    return ""
  end
  return tostring(count)
end
function bankAdepter:Capacity()
  return X2Bank:Capacity()
end
function bankAdepter:IsExpandable()
  local count = X2Bank:Capacity()
  local maxcount = X2Bank:ExpansionMaxSlotCount()
  if count == maxcount then
    return false
  end
  return true
end
function bankAdepter:ExpandBtnVisible()
  return true
end
function bankAdepter:Expand()
  X2Bank:Expand()
end
function bankAdepter:SetItemSlot(btn, slot, virtual)
  btn:EstablishVirtualSlot(ISLOT_BANK, slot, virtual)
end
function bankAdepter:CanSaveMoney()
  return true
end
function bankAdepter:CanManualSort()
  return true
end
function bankAdepter:SetSearchKeyword(text)
  X2Bank:SetSearchKeyword(text)
end
function bankAdepter:GetSearchKeyword()
  return X2Bank:GetSearchKeyword()
end
local bankViewAdepter = {}
function bankViewAdepter:GetTitleText()
  return GetUIText(WINDOW_TITLE_TEXT, "bank")
end
function bankViewAdepter:GetExpandButtonText()
  return locale.inven.expandCoffer
end
function bankViewAdepter:CreateItemAndCapacityCounterLabel(id, parent)
  local widget = W_CTRL.CreateLabel(id, parent)
  widget:SetAutoResize(true)
  widget.style:SetAlign(ALIGN_RIGHT)
  widget.style:SetFontSize(FONT_SIZE.SMALL)
  widget:SetHeight(FONT_SIZE.SMALL)
  local function bankUpdateEvent(...)
    local itemCount = X2Bank:CountItems()
    local capacity = X2Bank:Capacity()
    widget:SetText(F_TEXT.SetSlashFormat(itemCount, capacity))
  end
  widget:SetHandler("OnEvent", function(this, event, ...)
    bankUpdateEvent(...)
  end)
  widget:RegisterEvent("BANK_UPDATE")
  widget:RegisterEvent("BANK_EXPANDED")
  bankUpdateEvent()
  return widget
end
function bankViewAdepter:CreateMoneyLabel(id, parent)
  local module = W_MODULE:Create(id, parent, W_MODULE.TYPES.VALUE_BOX)
  module:SetWidth(235)
  local function moneyEvent(...)
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "fund_in_hand",
      [W_MODULE.ATTRIBUTE.VALUE] = X2Util:GetMyBankMoneyString()
    }
    module:SetData(data)
  end
  module:SetHandler("OnEvent", function(this, event, ...)
    moneyEvent(event, ...)
  end)
  module:RegisterEvent("PLAYER_BANK_MONEY")
  moneyEvent()
  return module
end
function bankViewAdepter:GetCurrency()
  return X2Bank:GetCurrency()
end
function bankViewAdepter:CreateAAPointLabel(id, parent)
  local module = W_MODULE:Create(id, parent, W_MODULE.TYPES.VALUE_BOX)
  module:SetWidth(235)
  local function aaPointEvent(...)
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT,
      [W_MODULE.ATTRIBUTE.VALUE] = X2Util:GetMyBankAAPointString()
    }
    module:SetData(data)
  end
  module:SetHandler("OnEvent", function(this, event, ...)
    aaPointEvent(...)
  end)
  module:RegisterEvent("PLAYER_BANK_AA_POINT")
  aaPointEvent()
  return module
end
function bankViewAdepter:CreateStoreButton(parent)
  local storeBtn = parent:CreateChildWidget("button", "storeBtn", 0, false)
  storeBtn:SetStyle("deposit_withdrawal")
  local OnEnter = function(self)
    SetTooltip(locale.inven.paying_drawing, self)
  end
  storeBtn:SetHandler("OnEnter", OnEnter)
  local function StoreBtnLeftClickFunc(self)
    if bankInven.storeWnd == nil then
      bankInven.storeWnd = CreateStoreWnd(bankInven)
      bankInven.storeWnd:Show(true)
      local function OnHide()
        bankInven.storeWnd = nil
      end
      bankInven.storeWnd:SetHandler("OnHide", OnHide)
    else
      bankInven.storeWnd:Show(not bankInven.storeWnd:IsVisible())
    end
  end
  ButtonOnClickHandler(storeBtn, StoreBtnLeftClickFunc)
  return storeBtn
end
function bankViewAdepter:CreateLootGachaButton(parent)
  return nil
end
function bankViewAdepter:CreateLockButton(parent)
  return nil
end
function bankViewAdepter:CreateTipIcon(parent)
  return nil
end
function bankViewAdepter:CreateEnchantButton(parent)
  return nil
end
function bankViewAdepter:CreateRepairButton(parent)
  return nil
end
function bankViewAdepter:CreateLookConvertButton(parent)
  return nil
end
local bankInjector = {}
function bankInjector:PreClickSlot(realSlot)
  if X2Input:IsShiftKeyDown() and X2Chat:IsActivatedChatInput() then
    local linkText = X2Bank:GetLinkText(realSlot)
    if AddLinkItem(linkText) == true then
      return true
    end
  end
  return false
end
function bankInjector:PreUseSlot(realSlot)
  if BankItemToEmptyBagSlot(realSlot) then
    return true
  end
  return false
end
function bankInjector:Update(realSlot)
  local searched, enable = X2Bank:IsSlotSearched(realSlot.realSlotIdx)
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
function bankInjector:Hide()
  X2Bank:Sync()
end
local bagEvents = {
  BANK_UPDATE = function(bagId, slotId)
    if slotId == nil then
      return
    end
    bankInven:UpdateAt(slotId)
  end,
  BANK_TAB_SORTED = function()
    bankInven:Update()
  end,
  BANK_TAB_SWITCHED = function()
    bankInven:Update()
    bankInven.tab:Update()
    bankInven.tab:SetCurrentTab()
  end,
  BANK_TAB_CREATED = function()
    bankInven:Update()
    bankInven.tab:Update()
    bankInven.tab:SetCurrentTab()
  end,
  BANK_TAB_REMOVED = function()
    bankInven.tab:Update()
  end,
  BANK_REAL_INDEX_SHOW = function(isRealSlotShow)
    bankAdepter.isRealSlotShow = isRealSlotShow
    if bankInven:IsVisible() then
      bankInven:Update()
    end
  end,
  ENTERED_WORLD = function()
    bankInven:Update()
  end,
  INVEN_SLOT_SPLIT = function(invenType, slot)
    if invenType ~= "bank" then
      return
    end
    local maxValue = X2Bank:ItemStack(slot)
    if maxValue <= 0 then
      return
    end
    bankInven.spinner:SetMinMaxValues(1, maxValue)
    bankInven.spinner.oldSlot = slot
    bankInven.spinner:Show(true)
  end,
  BANK_EXPANDED = function()
    bankInven:Update()
    bankInven:UpdateExtent()
    if X2Bank:Capacity() ~= X2Bank:ExpansionMaxSlotCount() then
      bankInven.expandBtn:OnClick()
    end
  end,
  TARGET_CHANGED = function()
    if not bankInven:IsVisible() then
      return
    end
    bankInven:Show(false)
  end,
  NPC_INTERACTION_END = function()
    if not bankInven:IsVisible() then
      return
    end
    bankInven:Show(false)
  end
}
function ToggleBankInventory(isShow)
  if isShow == true and bankInven == nil then
    bankInven = CreateInventory("bankInven", "UIParent", bankAdepter, bankViewAdepter, bankInjector, "bank")
    bankInven:AddAnchor("CENTER", "UIParent", 0, 0)
    bankInven:SetSounds("bank")
    bankInven:SetCloseOnEscape(true, true)
    function bankInven:Init()
      self:Update()
      self:Show(true)
    end
    bankInven.spinner = CreateSplitItemWindow("spinner", bankInven)
    bankInven.spinner:Show(false)
    bankInven.spinner:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
    function bankInven.spinner:SplitProc(value)
      X2Bank:PickupBankItemPartial(self.oldSlot, value)
    end
    bankInven:SetHandler("OnEvent", function(this, event, ...)
      bagEvents[event](...)
    end)
    RegistUIEvent(bankInven, bagEvents)
  end
  if bankInven ~= nil then
    if isShow then
      bankInven:Update()
    end
    bankInven:Show(isShow)
  end
  return true
end
ADDON:RegisterContentTriggerFunc(UIC_BANK, ToggleBankInventory)
function BagItemToEmptyBankSlot(slot)
  if bankInven ~= nil and bankInven:IsVisible() then
    X2Bag:MoveToEmptyBankSlot(slot)
    return true
  end
  return false
end
