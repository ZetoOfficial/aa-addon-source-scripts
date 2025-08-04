SOURCE_ITEM_SLOT_MAX = 10
function CreateSmeltWindow(tabWindow)
  SetViewOfSmeltWindow(tabWindow)
  SetTargetItemClickFunc(tabWindow.slotTargetItem)
  SetEnchantItemClickFunc(tabWindow.slotEnchantItem)
  function tabWindow.slotTargetItem:Update()
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    UpdateSlot(self, itemInfo)
    if itemInfo ~= nil then
      tabWindow.spinnerWnd:SetEnable(true)
      local curCount = tabWindow.spinnerWnd:GetCurValue()
      srcItemInfo = X2ItemEnchant:GetSmeltingTargetRequirementsInfo(itemInfo.itemType, curCount)
      resultItemInfo = X2ItemEnchant:GetSmeltingResultsInfo(itemInfo.itemType, curCount)
      if srcItemInfo == nil or resultItemInfo == nil then
        return false
      end
      tabWindow:SourceItemSetInfoUpdate(srcItemInfo, itemInfo.itemType)
      tabWindow:ResultInfoUpdate(resultItemInfo)
      return true
    else
      tabWindow:SourceItemSetInfoUpdate(nil, nil)
      tabWindow:ResultInfoUpdate(nil)
      tabWindow.spinnerWnd:SetEnable(false)
      tabWindow.spinnerWnd:SetValue(1)
      return false
    end
    return true
  end
  function tabWindow.slotEnchantItem:Update()
    local enchantItemInfo = X2ItemEnchant:GetEnchantItemInfo()
    UpdateSlot(self, enchantItemInfo)
    if enchantItemInfo == nil then
      tabWindow:RequirmentsInfoUpdate(nil)
      return false
    end
    local targetItemInfo = X2ItemEnchant:GetTargetItemInfo()
    if targetItemInfo ~= nil then
      local curCount = tabWindow.spinnerWnd:GetCurValue()
      enchantRequirementsInfo = X2ItemEnchant:GetSmeltingEnchantRequirementsInfo(targetItemInfo.itemType, enchantItemInfo.itemType, curCount)
      if enchantRequirementsInfo == nil then
        tabWindow:RequirmentsInfoUpdate(nil)
        return false
      end
      tabWindow:RequirmentsInfoUpdate(enchantRequirementsInfo)
      return true
    else
      return false
    end
    return true
  end
  function tabWindow:SourceItemSetInfoUpdate(srcItemInfo, targetItemType)
    if srcItemInfo ~= nil then
      local targetItemCountInBag = X2Bag:CountBagItemByItemType(targetItemType)
      local _, max = tabWindow.spinnerWnd:GetMinMaxValues()
      if targetItemCountInBag < srcItemInfo.target_item_max_count then
        if targetItemCountInBag ~= max then
          tabWindow.spinnerWnd:SetMinMaxValues(1, targetItemCountInBag)
        end
        if targetItemCountInBag < tabWindow.spinnerWnd:GetCurValue() then
          tabWindow.spinnerWnd:SetValue(targetItemCountInBag)
        end
      elseif srcItemInfo.target_item_max_count ~= max then
        tabWindow.spinnerWnd:SetMinMaxValues(1, srcItemInfo.target_item_max_count)
      end
      local processedIconData = {}
      for i = 1, #srcItemInfo do
        local itemInfo = srcItemInfo[i]
        if itemInfo ~= nil then
          local data = {
            info = itemInfo.item_info,
            stack = {
              itemInfo.count,
              itemInfo.require_count
            }
          }
          table.insert(processedIconData, data)
        end
      end
      local itemGroup = tabWindow.srcItemSetsFrame:GetData()
      itemGroup.iconGroupInfo.iconInfo = processedIconData
      tabWindow.srcItemSetsFrame:SetData(itemGroup)
    else
      for i = 1, SOURCE_ITEM_SLOT_MAX do
        tabWindow.srcItemSetsFrame.Clear()
      end
    end
  end
  function tabWindow:ResultInfoUpdate(resultItemInfo)
    if resultItemInfo ~= nil then
      local resultItemInfos = {}
      table.insert(resultItemInfos, resultItemInfo)
      tabWindow.resultFrame.listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = resultItemInfos
      })
    else
      tabWindow.resultFrame.listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
    end
  end
  function tabWindow:RequirmentsInfoUpdate(enchantRequirementsInfo)
    if enchantRequirementsInfo ~= nil then
      tabWindow.actability:SetActabilityName(tostring(enchantRequirementsInfo.actability_name))
      tabWindow.actability:SetActabilityInfo(true, enchantRequirementsInfo.current_actability, enchantRequirementsInfo.require_actability)
      local moneyData = {
        [W_MODULE.ATTRIBUTE.TYPE] = "cost",
        [W_MODULE.ATTRIBUTE.CURRENCY] = enchantRequirementsInfo.currency,
        [W_MODULE.ATTRIBUTE.VALUE] = enchantRequirementsInfo.require_gold
      }
      tabWindow.money:SetData(moneyData)
      local laborData = {
        [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
        [W_MODULE.ATTRIBUTE.VALUE] = enchantRequirementsInfo.require_labor_power
      }
      tabWindow.laborPower:SetData(laborData)
    else
      tabWindow.actability:SetActabilityName("")
      tabWindow.actability:SetActabilityInfo(false, 0, 0)
      local moneyData = {
        [W_MODULE.ATTRIBUTE.TYPE] = "cost",
        [W_MODULE.ATTRIBUTE.VALUE] = 0
      }
      tabWindow.money:SetData(moneyData)
      local laborData = {
        [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
        [W_MODULE.ATTRIBUTE.VALUE] = 0
      }
      tabWindow.laborPower:SetData(laborData)
    end
  end
  function tabWindow.spinnerWnd:OnSpinnerValueChangeProc(value)
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    if itemInfo == nil then
      return
    end
    X2ItemEnchant:SetSmeltingTargetItemCount(value)
    X2ItemEnchant:UpdateSmeltingEnchantMode(value)
  end
  function tabWindow:SlotAllUpdate(isExcutable, isLock)
    local isSmeltable = isExcutable and X2ItemEnchant:IsSmeltingSmeltable(tabWindow.spinnerWnd:GetCurValue())
    local targetInfoExist = self.slotTargetItem:Update()
    local enchantInfoExist = self.slotEnchantItem:Update()
    if not targetInfoExist then
      X2ItemEnchant:SetSmeltingTargetItemCount(1)
      tabWindow.spinnerWnd:SetMinMaxValues(1, 1)
    end
    self.leftButton:Enable(isSmeltable)
    self.slotTargetItem:Enable(not isLock)
    self.slotEnchantItem:Enable(not isLock)
    self.spinnerWnd:SetEnable(not isLock)
    self.srcItemSetsFrame:Enable(not isLock)
    if isLock then
      self.slotTargetItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
      self.slotEnchantItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
    else
      self.slotTargetItem:SetOverlay(self.slotTargetItem:GetInfo())
      self.slotEnchantItem:SetOverlay(self.slotEnchantItem:GetInfo())
    end
  end
end
