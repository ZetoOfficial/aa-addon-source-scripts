local cofferInven, manikinInvenId
local cofferAdepter = {}
function cofferAdepter:HandleClick(virtualSlotIdx)
end
function cofferAdepter:HandleUse(virtualSlotIdx)
  X2Coffer:HandleUse(virtualSlotIdx)
end
function cofferAdepter:GetBagItemInfo(realSlotIdx, needInfo)
  if needInfo ~= nil then
    return X2Coffer:GetBagItemInfo(realSlotIdx, needInfo)
  end
  return X2Coffer:GetBagItemInfo(realSlotIdx)
end
function cofferAdepter:GetBagCooldown(realSlotIdx)
  return X2Bag:GetBagCooldown(realSlotIdx)
end
function cofferAdepter:ItemIdentifier(realSlotIdx)
  return X2Coffer:ItemIdentifier(realSlotIdx)
end
function cofferAdepter:IsLocked(realSlotIdx)
  return X2Coffer:IsLocked(realSlotIdx)
end
function cofferAdepter:IsConfirmedSlot(virtualSlotIdx)
  return X2Coffer:IsConfirmedSlot(virtualSlotIdx)
end
function cofferAdepter:IsInvalidSlot(virtualSlotIdx)
  return X2Coffer:IsInvalidSlot(virtualSlotIdx)
end
function cofferAdepter:SlotByIdx(virtualSlotIdx)
  return X2Coffer:SlotByIdx(virtualSlotIdx)
end
function cofferAdepter:CreateTab(iconIdx, tabDescText, itemGroupTypes)
  return X2Coffer:CreateTab(iconIdx, tabDescText, itemGroupTypes)
end
function cofferAdepter:EditTab(tabIdx, iconIdx, tabDescText, itemGroupTypes)
  return X2Coffer:EditTab(tabIdx, iconIdx, tabDescText, itemGroupTypes)
end
function cofferAdepter:SwitchTab(tabIdx)
  X2Coffer:SwitchTab(tabIdx)
end
function cofferAdepter:RemoveCurrentTab()
  X2Coffer:RemoveTab(X2Coffer:CurrentTabIdx())
end
function cofferAdepter:RemoveTab(tabIdx)
  X2Coffer:RemoveTab(tabIdx)
end
function cofferAdepter:Slots()
  return X2Coffer:Slots()
end
function cofferAdepter:Modified()
  return X2Coffer:Modified()
end
function cofferAdepter:TabAddible()
  return X2Coffer:TabAddible()
end
function cofferAdepter:TabCount()
  return X2Coffer:TabCount()
end
function cofferAdepter:ItemDurability(realSlotIdx)
  local checkRepairable = false
  return X2Coffer:ItemDurability(realSlotIdx, checkRepairable)
end
function cofferAdepter:ItemRequireLevel(realSlotIdx)
  return X2Coffer:ItemRequireLevel(realSlotIdx)
end
function cofferAdepter:Confirm()
end
function cofferAdepter:OnHideProc()
  X2Coffer:CofferWindowClosed()
end
function cofferAdepter:TabInfo(tabIdx)
  local descText, iconIdx, filterGroups = X2Coffer:TabInfo(tabIdx)
  return descText, iconIdx, filterGroups
end
function cofferAdepter:TabInfos()
  local descTexts, icons = X2Coffer:TabInfos()
  return descTexts, icons
end
function cofferAdepter:CurrentTabIdx()
  return X2Coffer:CurrentTabIdx()
end
function cofferAdepter:ItemStackStr(realSlotIdx)
  local itemType, _ = X2Coffer:ItemIdentifier(realSlotIdx)
  if itemType == nil then
    return ""
  end
  if X2Item:IsStackable(itemType) == false then
    return ""
  end
  local count = X2Coffer:ItemStack(realSlotIdx)
  if count == nil or count <= 1 then
    return ""
  end
  return tostring(count)
end
function cofferAdepter:Capacity()
  return X2Coffer:Capacity()
end
function cofferAdepter:IsExpandable()
  return false
end
function cofferAdepter:ExpandBtnVisible()
  return false
end
function cofferAdepter:SetItemSlot(btn, slot, virtual)
  btn:EstablishVirtualSlot(ISLOT_COFFER, slot, virtual)
end
function cofferAdepter:CanSaveMoney()
  return false
end
function cofferAdepter:ManualSort()
  X2Coffer:ManualSort()
end
function cofferAdepter:CanManualSort()
  return true
end
function cofferAdepter:SetSearchKeyword(text)
  X2Coffer:SetSearchKeyword(text)
end
function cofferAdepter:GetSearchKeyword()
  return X2Coffer:GetSearchKeyword()
end
local cofferViewAdepter = {}
function cofferViewAdepter:GetTitleText()
  local text
  if X2Coffer:IsPrivateCoffer() then
    text = X2Coffer:GetHouseCofferName()
  else
    text = GetUIText(WINDOW_TITLE_TEXT, "coffer")
  end
  return text
end
function cofferViewAdepter:GetExpandButtonText()
  return locale.inven.expandCoffer
end
function cofferViewAdepter:CreateItemAndCapacityCounterLabel(id, parent)
  local widget = W_CTRL.CreateLabel(id, parent)
  widget:SetAutoResize(true)
  widget.style:SetAlign(ALIGN_RIGHT)
  widget.style:SetFontSize(FONT_SIZE.SMALL)
  widget:SetHeight(FONT_SIZE.SMALL)
  function parent:CofferUpdateEvent(...)
    local itemCount = X2Coffer:CountItems()
    local capacity = X2Coffer:Capacity()
    widget:SetText(F_TEXT.SetSlashFormat(itemCount, capacity))
  end
  widget:SetHandler("OnEvent", function(this, event, ...)
    parent:CofferUpdateEvent(...)
  end)
  widget:RegisterEvent("COFFER_UPDATE")
  parent:CofferUpdateEvent()
  return widget
end
function cofferViewAdepter:CreateMoneyLabel(id, parent)
  return CreateEmptyWindow(id, parent)
end
function cofferViewAdepter:GetCurrency()
  return CURRENCY_GOLD
end
function cofferViewAdepter:CreateAAPointLabel(id, parent)
  return CreateEmptyWindow(id, parent)
end
function cofferViewAdepter:CreateStoreButton(parent)
  return nil
end
function cofferViewAdepter:CreateLootGachaButton(parent)
  return nil
end
function cofferViewAdepter:CreateLockButton(parent)
  return nil
end
function cofferViewAdepter:CreateTipIcon(parent)
  return nil
end
function cofferViewAdepter:CreateEnchantButton(parent)
  return nil
end
function cofferViewAdepter:CreateRepairButton(parent)
  return nil
end
function cofferViewAdepter:CreateLookConvertButton(parent)
  return nil
end
local cofferInjector = {}
function cofferInjector:PreClickSlot(realSlot)
  if X2Input:IsShiftKeyDown() and X2Chat:IsActivatedChatInput() then
    local linkText = X2Coffer:GetLinkText(realSlot)
    if AddLinkItem(linkText) == true then
      return true
    end
  end
  return false
end
function cofferInjector:PreUseSlot(realSlot)
  if CofferItemToEmptyBagSlot(realSlot) then
    return true
  end
  return false
end
function cofferInjector:Update(realSlot)
  local searched, enable = X2Coffer:IsSlotSearched(realSlot.realSlotIdx)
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
function cofferInjector:Show()
  ADDON:ShowContent(UIC_BAG, true)
end
function cofferInjector:Hide()
  X2Coffer:Sync()
end
local bagEvents = {
  COFFER_UPDATE = function(bagId, slotId)
    if slotId == nil then
      return
    end
    cofferInven:UpdateAt(slotId)
  end,
  COFFER_TAB_SORTED = function()
    cofferInven:Update()
  end,
  COFFER_TAB_SWITCHED = function()
    cofferInven:Update()
    cofferInven.tab:Update()
    cofferInven.tab:SetCurrentTab()
  end,
  COFFER_TAB_CREATED = function()
    cofferInven:Update()
    cofferInven.tab:Update()
    cofferInven.tab:SetCurrentTab()
  end,
  COFFER_TAB_REMOVED = function()
    cofferInven.tab:Update()
  end,
  COFFER_REAL_INDEX_SHOW = function(isRealSlotShow)
    cofferAdepter.isRealSlotShow = isRealSlotShow
    if cofferInven:IsVisible() then
      cofferInven:Update()
    end
  end,
  ENTERED_WORLD = function()
    cofferInven:Update()
  end,
  INVEN_SLOT_SPLIT = function(invenType, slot)
    if invenType ~= "coffer" then
      return
    end
    local maxValue = X2Coffer:ItemStack(slot)
    if maxValue <= 0 then
      return
    end
    cofferInven.spinner:SetMinMaxValues(1, maxValue)
    cofferInven.spinner.oldSlot = slot
    cofferInven.spinner:Show(true)
  end,
  COFFER_INTERACTION_END = function()
    if not cofferInven:IsVisible() then
      return
    end
    ToggleCofferInventory(false)
  end,
  ACCOUNT_RESTRICT_NOTICE = function()
    if not cofferInven:IsVisible() then
      return
    end
    ToggleCofferInventory(false)
  end,
  LEFT_LOADING = function()
    if not cofferInven:IsVisible() then
      return
    end
    ToggleCofferInventory(false)
  end
}
function ToggleManikinInventory(isShow)
  if isShow == nil then
    isShow = manikinInvenId == nil and true or false
  end
  if manikinInvenId == nil ~= isShow then
    return
  end
  if manikinInvenId ~= nil and not isShow then
    X2DialogManager:OnOK(manikinInvenId)
    manikinInvenId = nil
    return
  end
  local function DialogHandler(wnd)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "manikin_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "manikin_content")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local data = {
      itemIconInfo = {
        itemInfo = X2Coffer:GetBagItemInfo(1),
        stack = 0
      },
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "manikin_item")
      }
    }
    wnd:RegisterStack(W_MODULE:Create("itemIconBox", wnd, W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX, data, {
      [W_MODULE.ATTRIBUTE.ICON_BUTTON_TYPE] = W_MODULE.ICON_BUTTON_TYPE.INVENTORY
    }))
    wnd.itemBtn = wnd.itemIconBox.iconButton
    if wnd.itemBtn then
      SetUpInvenCoolDownActionButton(wnd.itemBtn, cofferAdepter, cofferInjector)
      wnd.itemBtn:SetVirtualSlotIdx(1)
    end
    function wnd:OnHide()
      manikinInvenId = nil
      cofferAdepter.OnHideProc()
    end
    wnd:SetHandler("OnHide", wnd.OnHide)
    local manekinEvents = {
      COFFER_UPDATE = function()
        if wnd.itemBtn then
          wnd.itemBtn:Update()
          data.itemIconInfo.itemInfo = X2Coffer:GetBagItemInfo(1)
          wnd.itemBtn:SetData(data)
        end
      end,
      COFFER_INTERACTION_END = function()
        if manikinInvenId ~= nil then
          X2DialogManager:OnOK(manikinInvenId)
          manikinInvenId = nil
        end
      end,
      LEFT_LOADING = function()
        if manikinInvenId ~= nil then
          X2DialogManager:OnOK(manikinInvenId)
          manikinInvenId = nil
        end
      end
    }
    wnd:SetHandler("OnEvent", function(this, event, ...)
      manekinEvents[event](...)
    end)
    RegistUIEvent(wnd, manekinEvents)
    if wnd.itemBtn then
      wnd.itemBtn:Update()
    end
    wnd:SetWindowModal(false)
    wnd:RemoveAllAnchors()
    wnd:AddAnchor("LEFT", "UIParent", 140, 0)
  end
  manikinInvenId = X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId(), {buttonType = DBT_OK})
  X2DialogManager:SetCode(manikinInvenId, "coffer")
  cofferInjector:Show()
end
function ToggleCofferInventory(isShow)
  if X2Coffer:IsManikin() then
    ToggleManikinInventory(isShow)
    return
  end
  if isShow == nil then
    show = cofferInven == nil and true or not cofferInven:IsVisible()
  end
  if isShow == true and cofferInven == nil then
    cofferInven = CreateInventory("cofferInven", "UIParent", cofferAdepter, cofferViewAdepter, cofferInjector, "coffer")
    cofferInven:AddAnchor("CENTER", "UIParent", 0, 0)
    cofferInven:SetSounds("coffer")
    cofferInven:SetCloseOnEscape(true, true)
    cofferInven.spinner = CreateSplitItemWindow("spinner", cofferInven)
    cofferInven.spinner:Show(false)
    cofferInven.spinner:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
    function cofferInven.spinner:SplitProc(value)
      X2Coffer:PickupCofferItemPartial(self.oldSlot, value)
    end
    cofferInven:SetHandler("OnEvent", function(this, event, ...)
      bagEvents[event](...)
    end)
    RegistUIEvent(cofferInven, bagEvents)
  end
  if cofferInven ~= nil then
    cofferInven:UpdateExtent()
    cofferInven:CofferUpdateEvent()
    cofferInven.tab:Update()
    cofferInven.tab:SelectTab(1)
    cofferInven:Show(isShow)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_COFFER, ToggleCofferInventory)
local RetryPendedSubbagOpen = function()
  X2Coffer:RetryPendedOpen()
end
UIParent:SetEventHandler("COFFER_INTERACTION_END", RetryPendedSubbagOpen)
function BagItemToEmptyCofferSlot(slot)
  if cofferInven ~= nil and cofferInven:IsVisible() then
    X2Bag:MoveToEmptyCofferSlot(slot)
    return true
  end
  if manikinInvenId ~= nil then
    X2Bag:MoveToEmptyCofferSlot(slot)
    return true
  end
  return false
end
