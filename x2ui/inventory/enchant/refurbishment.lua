function CreateRefurbishmentWindow(tabWindow)
  SetViewOfRefurbishmentWindow(tabWindow)
  local info = {
    leftButtonLeftClickFunc = function()
      X2ItemEnchant:Execute()
    end,
    rightButtonLeftClickFunc = function()
      if X2ItemEnchant:IsWorkingEnchant() then
        X2ItemEnchant:StopEnchanting()
      else
        X2ItemEnchant:LeaveItemEnchantMode()
      end
    end
  }
  CreateWindowDefaultTextButtonSet(tabWindow, info)
  local OnEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "enchant_scale_guide"), self)
  end
  tabWindow.guide:SetHandler("OnEnter", OnEnter)
  function tabWindow.slotTargetItem:Update()
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    UpdateSlot(self, itemInfo, true)
    local moneyData = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = itemInfo and itemInfo.enchant_currency or CURRENCY_GOLD,
      [W_MODULE.ATTRIBUTE.VALUE] = itemInfo and itemInfo.enchant_cost or 0
    }
    tabWindow.money:SetData(moneyData)
    local laborData = {
      [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
      [W_MODULE.ATTRIBUTE.VALUE] = itemInfo and X2ItemEnchant:GetEnchantConsumeLp() or 0
    }
    tabWindow.labor:SetData(laborData)
  end
  function tabWindow.slotEnchantItem:Update()
    local itemInfo = X2ItemEnchant:GetEnchantItemInfo()
    UpdateSlot(self, itemInfo, true)
    if itemInfo ~= nil then
      self:SetStack(itemInfo.total)
    end
  end
  function tabWindow.slotSupportItem:Update()
    local itemInfo = X2ItemEnchant:GetSupportItemInfo()
    UpdateSlot(self, itemInfo, true)
    if itemInfo ~= nil then
      self:SetStack(itemInfo.total)
      self.procOnEnter = nil
    else
      function self:procOnEnter()
        if self.tooltip == nil then
          return
        end
        SetTooltip(self.tooltip, self)
      end
    end
  end
  SetTargetItemClickFunc(tabWindow.slotTargetItem)
  SetEnchantItemClickFunc(tabWindow.slotEnchantItem)
  local SlotEnchantItemLeftClickFunc = function(self)
    if X2Cursor:GetCursorPickedBagItemIndex() ~= 0 then
      X2ItemEnchant:SetSupportItemSlotFromPick()
    end
  end
  local SlotEnchantItemRightClickFunc = function(self)
    X2ItemEnchant:ClearSupportItemSlot()
  end
  ButtonOnClickHandler(tabWindow.slotSupportItem, SlotEnchantItemLeftClickFunc, SlotEnchantItemRightClickFunc)
  local function SetModifiers(enchantInfo)
    if enchantInfo == nil or enchantInfo.modifiers == nil then
      tabWindow.modifierFrame:SetModifier("modifier1", "", "")
      tabWindow.modifierFrame:SetModifier("modifier2", "", "")
    else
      local modifiers = enchantInfo.modifiers
      local modifierCount = #modifiers
      if modifierCount > 2 then
        modifierCount = 2
      end
      for i = 1, modifierCount do
        local before = GetModifierCalcValue(modifiers[i].modifier, modifiers[i].curValue)
        local afterMin = GetModifierCalcValue(modifiers[i].modifier, modifiers[i].minValue)
        local afterMax = GetModifierCalcValue(modifiers[i].modifier, modifiers[i].maxValue)
        local after = afterMin
        if afterMin ~= afterMax then
          after = string.format("%s ~ %s", afterMin, afterMax)
        end
        tabWindow.modifierFrame:SetModifier(string.format("modifier%d", i), GetUIText(TOOLTIP_TEXT, modifiers[i].title), string.format("%s  %s\226\150\182  %s", before, F_COLOR.GetColor("sea_blue", true), after))
      end
    end
  end
  local function UpdateEnchantInfo()
    local enchantInfo = X2ItemEnchant:GetRatioInfos()
    if enchantInfo ~= nil then
      tabWindow.ratioFrame.ratioValue:SetText(string.format("%.1f%%", enchantInfo.success_ratio / 100))
      tabWindow.ratioFrame:Show(true)
    else
      tabWindow.ratioFrame:Show(false)
    end
    tabWindow.successFrame:SetEnchantInfo(enchantInfo, "afterScale")
    tabWindow.successGreatFrame:SetEnchantInfo(enchantInfo, "greatAfterScale")
    tabWindow.failFrame:UpdateFailInfo(enchantInfo)
    SetModifiers(enchantInfo)
    if enchantInfo ~= nil and enchantInfo.realRatio ~= nil then
      local str = string.format("Great Success - %.2f%%", enchantInfo.realRatio.grateSuccess / 100)
      str = string.format([[
%s
Success - %.2f%%]], str, enchantInfo.realRatio.success / 100)
      str = string.format([[
%s
Break - %.2f%%]], str, enchantInfo.realRatio["break"] / 100)
      str = string.format([[
%s
Disable - %.2f%%]], str, enchantInfo.realRatio.disable / 100)
      str = string.format([[
%s
Down - %.2f%%]], str, enchantInfo.realRatio.down / 100)
      str = string.format([[
%s
Fail - %.2f%%]], str, enchantInfo.realRatio.fail / 100)
      tabWindow.realRatioGmOnly:SetExtent(120, 100)
      tabWindow.realRatioGmOnly:SetText(str)
    end
  end
  function tabWindow:SlotAllUpdate(isExcutable, isLock)
    self.slotTargetItem:Update()
    self.slotEnchantItem:Update()
    self.slotSupportItem:Update()
    if isExcutable then
      self.slotSupportItem:ApplyAlpha(1)
    else
      self.slotSupportItem:ApplyAlpha(4602678819172646912)
    end
    self.slotTargetItem:Enable(not isLock)
    self.slotEnchantItem:Enable(not isLock)
    self.slotSupportItem:Enable(not isLock)
    tabWindow.leftButton:Enable(isExcutable)
    tabWindow.warningText:Show(isExcutable)
    tabWindow.warningText:SetText(GetCommonText("enchant_scale_warning"))
    UpdateEnchantInfo()
  end
end
