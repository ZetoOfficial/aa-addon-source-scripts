local bagAdepter = {}
function bagAdepter:HandleClick(virtualSlotIdx)
end
function bagAdepter:HandleUse(virtualSlotIdx)
end
function bagAdepter:GetBagItemInfo(realSlotIdx, needInfo)
  if needInfo ~= nil then
    return X2Bag:GetBagItemInfo(1, realSlotIdx, needInfo)
  end
  return X2Bag:GetBagItemInfo(1, realSlotIdx)
end
function bagAdepter:GetBagCooldown(realSlotIdx)
  return X2Bag:GetBagCooldown(realSlotIdx)
end
function bagAdepter:ItemIdentifier(realSlotIdx)
  return X2Bag:ItemIdentifier(realSlotIdx)
end
function bagAdepter:IsLocked(realSlotIdx)
  return X2Bag:IsLocked(realSlotIdx)
end
function bagAdepter:IsConfirmedSlot(virtualSlotIdx)
  return X2Bag:IsConfirmedSlot(virtualSlotIdx)
end
function bagAdepter:IsInvalidSlot(virtualSlotIdx)
  return X2Bag:IsInvalidSlot(virtualSlotIdx)
end
function bagAdepter:SlotByIdx(virtualSlotIdx)
  return X2Bag:SlotByIdx(virtualSlotIdx)
end
function bagAdepter:CreateTab(iconIdx, tabDescText, itemGroupTypes)
  return X2Bag:CreateTab(iconIdx, tabDescText, itemGroupTypes)
end
function bagAdepter:EditTab(tabIdx, iconIdx, tabDescText, itemGroupTypes)
  X2Bag:EditTab(tabIdx, iconIdx, tabDescText, itemGroupTypes)
end
function bagAdepter:SwitchTab(tabIdx)
  X2Bag:SwitchTab(tabIdx)
end
function bagAdepter:RemoveCurrentTab()
  X2Bag:RemoveTab(X2Bag:CurrentTabIdx())
end
function bagAdepter:RemoveTab(tabIdx)
  X2Bag:RemoveTab(tabIdx)
end
function bagAdepter:ManualSort()
  X2Bag:ManualSort()
end
function bagAdepter:Slots()
  return X2Bag:Slots()
end
function bagAdepter:Modified()
  return X2Bag:Modified()
end
function bagAdepter:TabCount()
  return X2Bag:TabCount()
end
function bagAdepter:ItemDurability(realSlotIdx)
  local checkRepairable = false
  return X2Bag:ItemDurability(realSlotIdx, checkRepairable)
end
function bagAdepter:ItemRequireLevel(realSlotIdx)
  return X2Bag:ItemRequireLevel(realSlotIdx)
end
function bagAdepter:Confirm()
  X2Bag:Confirm()
end
function bagAdepter:TabInfo(tabIdx)
  local descText, iconIdx, filterGroups = X2Bag:TabInfo(tabIdx)
  return descText, iconIdx, filterGroups
end
function bagAdepter:TabInfos()
  local descTexts, icons = X2Bag:TabInfos()
  return descTexts, icons
end
function bagAdepter:CurrentTabIdx()
  return X2Bag:CurrentTabIdx()
end
function bagAdepter:ItemStackStr(realSlotIdx)
  local itemType, _ = X2Bag:ItemIdentifier(realSlotIdx)
  if itemType == nil then
    return ""
  end
  if X2Item:IsStackable(itemType) == false then
    return ""
  end
  local count = X2Bag:ItemStack(realSlotIdx)
  if count == nil or count <= 1 then
    return ""
  end
  return tostring(count)
end
function bagAdepter:Capacity()
  return X2Bag:Capacity()
end
function bagAdepter:IsExpandable()
  local count = X2Bag:Capacity()
  local maxcount = X2Bag:ExpansionMaxSlotCount()
  if count == maxcount then
    return false
  end
  return true
end
function bagAdepter:ExpandBtnVisible()
  return true
end
function bagAdepter:Expand()
  X2Bag:Expand()
end
function bagAdepter:SetItemSlot(btn, slot, virtual)
  btn:EstablishVirtualSlot(ISLOT_BAG, slot, virtual)
end
function bagAdepter:CanSaveMoney()
  return true
end
function bagAdepter:CanManualSort()
  return true
end
function bagAdepter:OnHideProc()
  X2Craft:LeaveCraftOrderMode()
end
function bagAdepter:SetSearchKeyword(text)
  X2Bag:SetSearchKeyword(text)
end
function bagAdepter:GetSearchKeyword()
  return X2Bag:GetSearchKeyword()
end
local bagViewAdepter = {}
function bagViewAdepter:GetTitleText()
  return locale.inven.bagTitle
end
function bagViewAdepter:GetExpandButtonText()
  return locale.inven.expandBag
end
function bagViewAdepter:CreateItemAndCapacityCounterLabel(id, parent)
  local widget = W_CTRL.CreateLabel(id, parent)
  widget:SetAutoResize(true)
  widget.style:SetAlign(ALIGN_RIGHT)
  widget.style:SetFontSize(FONT_SIZE.SMALL)
  widget:SetHeight(FONT_SIZE.SMALL)
  local function bagUpdateEvent(...)
    local itemCount = X2Bag:CountItems()
    local capacity = X2Bag:Capacity()
    widget:SetText(F_TEXT.SetSlashFormat(itemCount, capacity))
  end
  widget:SetHandler("OnEvent", function(this, event, ...)
    bagUpdateEvent(...)
  end)
  widget:RegisterEvent("BAG_UPDATE")
  widget:RegisterEvent("BAG_EXPANDED")
  bagUpdateEvent()
  return widget
end
function bagViewAdepter:CreateMoneyLabel(id, parent)
  return W_MODULE:CreateFundInHand(id, parent, {
    [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
    [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false
  })
end
function bagViewAdepter:GetCurrency()
  return X2Bag:GetCurrency()
end
function bagViewAdepter:CreateAAPointLabel(id, parent)
  local module = W_MODULE:CreateFundInHand(id, parent, {
    [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT
  })
  local autoUseAAPoint = CreateCheckButton("autoUseAAPoint", module)
  autoUseAAPoint:AddAnchor("LEFT", module, 15, 1)
  module.title:RemoveAllAnchors()
  module.title:AddAnchor("LEFT", autoUseAAPoint, "RIGHT", 0, 0)
  function autoUseAAPoint:CheckBtnCheckChagnedProc(checked)
    X2Bag:SetAutoUseAAPoint(checked)
  end
  local OnEnter = function(self)
    SetTooltip(locale.tooltip.autoUseAAPoint, self)
  end
  autoUseAAPoint:SetHandler("OnEnter", OnEnter)
  local function autoAAPointUseEvent(use)
    autoUseAAPoint:SetChecked(use, false)
  end
  autoUseAAPoint:SetHandler("OnEvent", function(this, event, use)
    autoAAPointUseEvent(use)
  end)
  autoUseAAPoint:RegisterEvent("CHANGED_AUTO_USE_AAPOINT")
  function module:Procedure()
    autoUseAAPoint:SetChecked(X2Bag:GetAutoUseAAPoint(), false)
  end
  return module
end
function bagViewAdepter:CreateStoreButton(parent)
  return nil
end
function bagViewAdepter:CreateLootGachaButton(parent)
  local lootGachaBtn = parent:CreateChildWidget("button", "lootGachaButton", 0, true)
  lootGachaBtn:SetStyle("loot_gacha")
  local OnEnter = function(self)
    SetVerticalTooltip(GetUIText(WINDOW_TITLE_TEXT, "loot_gacha"), self)
  end
  lootGachaBtn:SetHandler("OnEnter", OnEnter)
  local ClickFunc = function(self)
    ADDON:ToggleContent(UIC_LOOT_GACHA)
  end
  ButtonOnClickHandler(lootGachaBtn, ClickFunc)
  return lootGachaBtn
end
function bagViewAdepter:CreateLockButton(parent)
  local lockButton = parent:CreateChildWidget("button", "lockButton", 0, true)
  lockButton:SetStyle("item_lock_in_bag")
  local OnEnter = function(self)
    SetVerticalTooltip(GetUIText(WINDOW_TITLE_TEXT, "item_lock"), self)
  end
  lockButton:SetHandler("OnEnter", OnEnter)
  local LockButtonLeftClickFunc = function(self)
    if X2Item:CheckSecondPassword() and not X2Security:IsSecondPasswordCreated() then
      AddMessageToSysMsgWindow(GetUIText(ERROR_MSG, "SECOND_PASS_NOT_SETTED_MSG"))
      ToggleSecondPasswordWnd()
      return
    else
      ADDON:ToggleContent(UIC_ITEM_LOCK)
    end
  end
  ButtonOnClickHandler(lockButton, LockButtonLeftClickFunc)
  return lockButton
end
function bagViewAdepter:CreateEnchantButton(parent)
  local enchantBtn = parent:CreateChildWidget("button", "gradeEnchantBtn", 0, false)
  enchantBtn:SetStyle("item_enchant")
  local OnEnter = function(self)
    SetVerticalTooltip(GetUIText(WINDOW_TITLE_TEXT, "enchant"), self)
  end
  enchantBtn:SetHandler("OnEnter", OnEnter)
  local LeftClickFunc = function()
    local data = {openByLeftClicked = true}
    ADDON:ToggleContent(UIC_ENCHANT, data)
  end
  ButtonOnClickHandler(enchantBtn, LeftClickFunc)
  return enchantBtn
end
function bagViewAdepter:CreateRepairButton(parent)
  local repairBtn = parent:CreateChildWidget("button", "repairBtn", 0, false)
  repairBtn:SetStyle("repair")
  function repairBtn:Update()
    local enable = X2Bag:HasRepairAuthorityInBag()
    repairBtn:Enable(enable)
  end
  local OnEnter = function(self)
    if self:IsEnabled() then
      SetVerticalTooltip(GetUIText(REPAIR_TEXT, "ui_title"), self)
    else
      SetVerticalTooltip(GetCommonText("require_repair_authority_in_bag"), self)
    end
  end
  repairBtn:SetHandler("OnEnter", OnEnter)
  local RepairButtonLeftClickFunc = function()
    ToggleRepairWindow()
  end
  ButtonOnClickHandler(repairBtn, RepairButtonLeftClickFunc)
  local repairBtnEvents = {
    BUFF_UPDATE = function(action, target)
      if target == "character" then
        repairBtn:Update()
      end
    end
  }
  repairBtn:SetHandler("OnEvent", function(this, event, ...)
    repairBtnEvents[event](...)
  end)
  RegistUIEvent(repairBtn, repairBtnEvents)
  repairBtn:Update()
  return repairBtn
end
function bagViewAdepter:CreateLookConvertButton(parent)
  local lookConvertBtn = parent:CreateChildWidget("button", "lookConvertBtn", 0, false)
  lookConvertBtn:SetStyle("look_convert")
  local OnEnter = function(self)
    SetVerticalTooltip(GetUIText(WINDOW_TITLE_TEXT, "look_convert"), self)
  end
  lookConvertBtn:SetHandler("OnEnter", OnEnter)
  local RepairButtonLeftClickFunc = function()
    ADDON:ToggleContent(UIC_LOOK_CONVERT)
  end
  ButtonOnClickHandler(lookConvertBtn, RepairButtonLeftClickFunc)
  return lookConvertBtn
end
function bagViewAdepter:CreateTipIcon(parent)
  local guide = W_ICON.CreateGuideIconWidget(parent)
  local str = GetUIText(INVEN_TEXT, "bag_mouse_control_tip")
  if X2Player:GetFeatureSet().marketPrice then
    str = F_TEXT.SetEnterString(str, GetUIText(COMMON_TEXT, "additional_bag_mouse_control_tip"))
  end
  SetGuideTooltipIncludeItemGrade(guide, str)
  return guide
end
local bagInjector = {}
function bagInjector:PreClickSlot(realSlot)
  if not X2Input:IsShiftKeyDown() then
    return false
  end
  if X2Chat:IsActivatedChatInput() then
    local linkText = X2Bag:GetLinkText(realSlot)
    if AddLinkItem(linkText) == true then
      return true
    end
  end
  if auctionWindow and auctionWindow:IsVisible() then
    if not auctionWindow.tab.window[1]:IsVisible() then
      return false
    end
    local tipInfo = X2Bag:GetBagItemInfo(1, realSlot)
    if tipInfo ~= nil then
      auctionWindow.tab.window[1].searchFrame.nameEditbox:LinkText(tipInfo.name)
      return true
    end
  end
  if VisibleCraftFrame() then
    local tipInfo = X2Bag:GetBagItemInfo(1, realSlot)
    if tipInfo ~= nil then
      SetItemLinkCraftFrame(tipInfo.name)
      return true
    end
  end
  return false
end
function bagInjector:PreUseSlot(realSlot)
  if X2Cursor:GetCursorInfo() ~= nil then
    return false
  end
  if X2Input:IsControlKeyDown() then
    local itemType, itemGrade = X2Bag:ItemIdentifier(realSlot)
    if itemType == 0 then
      return true
    end
    if X2Player:GetFeatureSet().marketPrice then
      local tipInfo = bagAdepter:GetBagItemInfo(realSlot)
      if tipInfo.soul_bound == 1 then
        AddMessageToSysMsgWindow(GetUIText(COMMON_TEXT, "disable_market_price_by_store_not_sellable_item"))
        return true
      end
      ShowMarketPriceWindow(itemType, itemGrade)
      return true
    end
    return true
  end
  if AddSellItem(realSlot) then
    return true
  end
  if PutupTradeItem(realSlot) then
    return true
  end
  if AddMailItem(1, realSlot) then
    return true
  end
  if BagItemToEmptyBankSlot(realSlot) then
    return true
  end
  if BagItemToEmptyCofferSlot(realSlot) then
    return true
  end
  if BagItemToEmptyGuildBankSlot(realSlot) then
    return true
  end
  if AttachItemToAuction(realSlot) then
    return true
  end
  if AttachItemToButlerInfo(realSlot) then
    return true
  end
  return false
end
function bagInjector:Update(realSlot)
  local searched, enable = X2Bag:IsSlotSearched(realSlot.realSlotIdx)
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
function bagInjector:Hide()
  X2Bag:Sync()
end
newbag = CreateInventory("bag", "UIParent", bagAdepter, bagViewAdepter, bagInjector)
newbag:Show(false)
newbag:AddAnchor("RIGHT", -30, 0)
newbag:SetCloseOnEscape(true)
newbag:SetSounds("bag")
newbag.spinner = CreateSplitItemWindow("bagWindow.bagSpinner", "UIParent")
newbag.spinner:Show(false)
newbag.spinner:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
function IsActivatedItemSecurityLock()
  return newbag.itemLockWnd ~= nil and newbag.itemLockWnd:IsVisible()
end
function newbag.spinner:SplitProc(value)
  X2Bag:PickupBagItemPartial(1, self.oldSlot, value)
end
local ShowBag = function(show)
  if show == nil then
    show = not newbag:IsVisible()
  end
  newbag:Show(show)
end
ADDON:RegisterContentWidget(UIC_BAG, newbag, ShowBag)
local bagEvents = {
  BAG_UPDATE = function(bagId, slotId)
    if slotId == nil then
      return
    end
    newbag:UpdateAt(slotId)
  end,
  BAG_TAB_SORTED = function()
    newbag:Update()
  end,
  BAG_TAB_SWITCHED = function()
    newbag:Update()
    newbag.tab:Update()
    newbag.tab:SetCurrentTab()
  end,
  BAG_TAB_CREATED = function()
    newbag:Update()
    newbag.tab:Update()
    newbag.tab:SetCurrentTab()
  end,
  BAG_TAB_REMOVED = function()
    newbag.tab:Update()
  end,
  BAG_ITEM_CONFIRMED = function()
    newbag:Update()
  end,
  ENTERED_WORLD = function()
    newbag:Update()
  end,
  LEFT_LOADING = function()
    newbag:Update()
    X2DialogManager:Delete(DLG_TASK_CONVERT_ITEM)
    X2DialogManager:Delete(DLG_TASK_RECHARGE_ITEM)
    X2DialogManager:Delete(DLG_TASK_SKINIZE_ITEM)
  end,
  BAG_REAL_INDEX_SHOW = function(isRealSlotShow)
    bagAdepter.isRealSlotShow = isRealSlotShow
    newbag:Update()
  end,
  INVEN_SLOT_SPLIT = function(invenType, slot)
    if invenType ~= "bag" then
      return
    end
    local maxValue = X2Bag:ItemStack(slot)
    if maxValue <= 0 then
      return
    end
    newbag.spinner:SetMinMaxValues(1, maxValue)
    newbag.spinner.oldSlot = slot
    newbag.spinner:Show(true)
  end,
  BAG_EXPANDED = function()
    newbag:Update()
    newbag:UpdateExtent()
    if X2Bag:Capacity() ~= X2Bag:ExpansionMaxSlotCount() then
      newbag.expandBtn:OnClick()
    else
      newbag.expandBtn:Enable(false)
    end
  end,
  UPDATE_ENCHANT_ITEM_MODE = function()
    newbag:Update()
  end,
  UPDATE_GACHA_LOOT_MODE = function()
    newbag:Update()
  end,
  UPDATE_ITEM_LOOK_CONVERT_MODE = function()
    newbag:Update()
  end,
  EXPEDITION_MANAGEMENT_ROLE_CHANGED = function()
    newbag:Update()
  end,
  UI_PERMISSION_UPDATE = function()
    newbag:UpdatePermission()
  end
}
newbag:SetHandler("OnEvent", function(this, event, ...)
  bagEvents[event](...)
end)
RegistUIEvent(newbag, bagEvents)
function BankItemToEmptyBagSlot(slot)
  if newbag:IsVisible() then
    X2Bank:MoveToEmptyBagSlot(slot)
    return true
  end
  return false
end
function CofferItemToEmptyBagSlot(slot)
  if newbag:IsVisible() then
    X2Coffer:MoveToEmptyBagSlot(slot)
    return true
  end
  return false
end
function GuildBankItemToEmptyBagSlot(slot)
  if newbag:IsVisible() then
    X2GuildBank:MoveToEmptyBagSlot(slot)
    return true
  end
  return false
end
function InitLockToBagSlot()
  for slotNumber = 1, X2Bag:GetBagNumSlots(1) + 1 do
    X2Bag:UnlockSlot(slotNumber)
  end
end
