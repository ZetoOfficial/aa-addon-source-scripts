function CreateAwakenWindow(tabWindow)
  SetViewOfAwakenWindow(tabWindow)
  SetTargetItemClickFunc(tabWindow.slotTargetItem)
  SetEnchantItemClickFunc(tabWindow.slotEnchantItem)
  local buttonInfo = {
    leftButtonLeftClickFunc = function()
      LockUnvisibleTab()
      local index = tabWindow.radioButtons:GetChecked()
      if index == nil or index == 0 then
        X2ItemEnchant:Execute(0)
      else
        local itemInfo = tabWindow.awakenItemSlots[index]:GetInfo()
        X2ItemEnchant:Execute(itemInfo.itemChangeMappingType)
      end
    end,
    rightButtonLeftClickFunc = function()
      if X2ItemEnchant:IsWorkingEnchant() then
        X2ItemEnchant:StopEnchanting()
      else
        X2ItemEnchant:LeaveItemEnchantMode()
      end
    end
  }
  CreateWindowDefaultTextButtonSet(tabWindow, buttonInfo)
  local lastCandidateIndex
  function tabWindow.slotTargetItem:Update()
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    UpdateSlot(self, itemInfo)
    if itemInfo == nil then
      lastCandidateIndex = nil
      return false
    end
    return true
  end
  function tabWindow.slotEnchantItem:Update()
    local enchantItemInfo = X2ItemEnchant:GetEnchantItemInfo()
    UpdateSlot(self, enchantItemInfo)
    if enchantItemInfo == nil then
      self.scrollCountLabel:Show(false)
      lastCandidateIndex = nil
      return false
    end
    self:SetStack(enchantItemInfo.total)
    self.scrollCountLabel:SetText(string.format("(%s)", F_TEXT.SetSlashFormat(enchantItemInfo.total, enchantItemInfo.awakenConsumeCount)))
    self.scrollCountLabel:Show(true)
    return true
  end
  local function AwakenListUpdate(resultInfo, isLock)
    local awakenCount = 0
    if resultInfo then
      awakenCount = #resultInfo.awakenList
    end
    local awakenSlotCount = #tabWindow.awakenItemSlots
    for i = 1, #tabWindow.awakenItemSlots do
      local itemSlot = tabWindow.awakenItemSlots[i]
      if i <= awakenCount then
        local awakenItem = resultInfo.awakenList[i]
        UpdateSlot(itemSlot, awakenItem)
        local offsetX = -awakenCount / 2 + (i - 4602678819172646912)
        offsetX = offsetX * (itemSlot:GetWidth() + 20)
        itemSlot:RemoveAllAnchors()
        itemSlot:AddAnchor("TOP", tabWindow.awakenList, offsetX, 10)
        itemSlot:Show(true)
      else
        itemSlot:Show(false)
      end
    end
    if awakenCount == 0 then
      tabWindow.radioButtons:Show(false)
      return
    end
    for i = 1, #tabWindow.radioButtons:GetData() do
      if i <= awakenCount then
        tabWindow.radioButtons:ShowIndex(i, true)
      else
        tabWindow.radioButtons:ShowIndex(i, false)
      end
    end
    tabWindow.radioButtons:Show(true)
    tabWindow.radioButtons:Enable(resultInfo.selectable)
    if resultInfo.selectable and not isLock and (lastCandidateIndex == nil or lastCandidateIndex < 1 or awakenCount < lastCandidateIndex) then
      tabWindow.radioButtons:Check(1, true)
    end
  end
  local function UpdateSuccessRate(key, value)
    tabWindow.successHeaderTable:UpdateRow(key, {
      value = {string = value}
    })
  end
  local function AwakenSuccessInfoUpdate(resultInfo)
    if resultInfo == nil then
      UpdateSuccessRate("successRate", "")
      UpdateSuccessRate("bonusRate", "")
      tabWindow.disableResult:Show(false)
      return
    end
    local successRate = resultInfo.successRate
    local bonusRate = resultInfo.bonusRate or 0
    local disableRate = resultInfo.disableRate
    tabWindow.disableResult:Show(true)
    tabWindow.disableResult:SetDisableResult(disableRate)
    UpdateSuccessRate("successRate", string.format("%d %%", successRate / 100))
    UpdateSuccessRate("bonusRate", string.format("+%d%%", bonusRate / 100))
  end
  local function AwakenDetailInfoUpdate(key, value)
    tabWindow.detailInfo:UpdateRow(key, {
      value = {string = value}
    })
  end
  local function AwakenDetailInfoShow(key, show, includeInvisible)
    tabWindow.detailInfo:ShowRow(key, show, includeInvisible)
  end
  local function AwakenDetailInfoInitAll()
    AwakenDetailInfoUpdate("score", "")
    AwakenDetailInfoUpdate("grade", "")
    AwakenDetailInfoUpdate("scaled", "")
    AwakenDetailInfoUpdate("attr", "")
  end
  local function AwakenDetailInfoHideAll()
    AwakenDetailInfoShow("score", false, true)
    AwakenDetailInfoShow("grade", false, true)
    AwakenDetailInfoShow("scaled", false, true)
    AwakenDetailInfoShow("attr", false, true)
  end
  local function AwakenInitDetailInfoUpdate(resultInfo)
    AwakenDetailInfoInitAll()
    AwakenDetailInfoHideAll()
    if resultInfo == nil then
      return
    end
    local selectable = resultInfo.selectable
    AwakenDetailInfoShow("score", selectable, true)
    AwakenDetailInfoShow("grade", selectable, true)
    if selectable == false then
      AwakenDetailInfoUpdate("attr", GetCommonText("awaken_attribute_info_nonselective"))
      AwakenDetailInfoShow("attr", true, true)
    end
    local scaleInfo = resultInfo.scaleInfo
    if scaleInfo ~= nil then
      if scaleInfo.cur == "none" then
        scaleInfo.cur = "+0"
      end
      if scaleInfo.min == "none" then
        scaleInfo.min = "+0"
      end
      if scaleInfo.max == "none" then
        scaleInfo.max = "+0"
      end
      local strScale
      if scaleInfo.min ~= scaleInfo.max then
        strScale = string.format("%s \226\150\182 %s ~ %s", scaleInfo.cur, scaleInfo.max, scaleInfo.min)
      else
        strScale = string.format("%s \226\150\182 %s", scaleInfo.cur, scaleInfo.min)
      end
      AwakenDetailInfoUpdate("scaled", strScale)
      AwakenDetailInfoShow("scaled", true, true)
    else
      AwakenDetailInfoUpdate("scaled", GetCommonText("no_infomation"))
      AwakenDetailInfoShow("scaled", true, true)
    end
    local index = tabWindow.radioButtons:GetChecked()
    if index >= 1 then
      tabWindow.radioButtons:Check(index, true)
    else
      tabWindow.radioButtons:Check(1, true)
    end
  end
  function tabWindow.radioButtons:OnRadioChanged(index, data)
    local GetItemGrade = function(gradeName, color)
      local resultText = ""
      resultText = string.format("%s%s", F_COLOR.SetHexFormatToGradeColor(color), gradeName)
      return resultText
    end
    local targetItem = X2ItemEnchant:GetTargetItemInfo()
    local awakenItem = tabWindow.awakenItemSlots[index]:GetInfo()
    if targetItem == nil or awakenItem == nil then
      return
    end
    lastCandidateIndex = index
    if targetItem.gearScore ~= nil and awakenItem.gearScore ~= nil then
      AwakenDetailInfoUpdate("score", string.format("%d \226\150\182 %d", targetItem.gearScore.total, awakenItem.gearScore.total))
    else
      AwakenDetailInfoUpdate("score", string.format(GetCommonText("no_infomation")))
    end
    local curGrade = GetItemGrade(targetItem.grade, targetItem.gradeColor)
    local newGrade = GetItemGrade(awakenItem.grade, awakenItem.gradeColor)
    AwakenDetailInfoUpdate("grade", string.format("%s|r \226\150\182 %s", curGrade, newGrade))
    local inheritAttrResults = awakenItem.inheritAttrResults
    if inheritAttrResults == nil then
      AwakenDetailInfoShow("attr", false)
      return
    end
    local attrString = ""
    for i = 1, #inheritAttrResults do
      local inheritAttr = inheritAttrResults[i]
      local attributeType = inheritAttr.unitAttribute
      local attributeStr = locale.attribute(attributeType)
      local valueCur = inheritAttr.unitModifierCur
      local valueCurStr = GetModifierCalcValue(attributeType, valueCur)
      local valueStr
      if inheritAttr.inheritState == IAAIS_INHERIT then
        local valueMin = inheritAttr.unitModifierMin
        local valueMax = inheritAttr.unitModifierMax
        local valueMinStr = GetModifierCalcValue(attributeType, valueMin)
        local valueMaxStr = GetModifierCalcValue(attributeType, valueMax)
        local modifierStr
        if valueMin == valueMax then
          modifierStr = valueMinStr
        else
          modifierStr = string.format(GetCommonText("awaken_attribute_info_value"), valueMinStr, valueMaxStr)
        end
        valueStr = string.format("%s\n", X2Locale:LocalizeUiText(COMMON_TEXT, "awaken_attribute_info", attributeStr, valueCurStr, modifierStr))
      elseif inheritAttr.inheritState == IAAIS_RANDOM then
        valueStr = string.format("%s\n", X2Locale:LocalizeUiText(COMMON_TEXT, "awaken_attribute_info", attributeStr, valueCurStr, GetCommonText("awaken_attribute_info_random")))
      else
        valueStr = string.format("%s\n", X2Locale:LocalizeUiText(COMMON_TEXT, "awaken_attribute_info", attributeStr, valueCurStr, GetCommonText("awaken_attribute_info_delete")))
      end
      attrString = string.format("%s%s", attrString, valueStr)
    end
    AwakenDetailInfoUpdate("attr", attrString)
    AwakenDetailInfoShow("attr", true)
  end
  tabWindow.radioButtons:SetHandler("OnRadioChanged", tabWindow.radioButtons.OnRadioChanged)
  local function AwakenWarningUpdate(resultInfo, isShow)
    tabWindow.warningInfo:Show(isShow)
    if isShow then
      local warningText = ""
      local selectable = false
      if resultInfo ~= nil then
        selectable = resultInfo.selectable
      end
      if selectable == true then
        warningText = GetCommonText("awaken_warning")
      else
        warningText = string.format([[
%s
%s]], GetCommonText("awaken_result_warning"), GetCommonText("awaken_warning"))
      end
      tabWindow.warningInfo:SetData({
        [W_MODULE.ATTRIBUTE.TEXT] = warningText,
        type = "warning"
      })
    end
  end
  local function AwakenCostUpdate()
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
      [W_MODULE.ATTRIBUTE.VALUE] = X2ItemEnchant:GetEnchantConsumeLp()
    }
    tabWindow.valueBox:SetData(data)
  end
  function tabWindow:SlotAllUpdate(isExcutable, isLock)
    local targetInfoExist = self.slotTargetItem:Update()
    local enchantInfoExist = self.slotEnchantItem:Update()
    local resultInfo = X2ItemEnchant:GetAwakenResultInfo()
    AwakenListUpdate(resultInfo, isLock)
    AwakenSuccessInfoUpdate(resultInfo)
    AwakenInitDetailInfoUpdate(resultInfo)
    AwakenCostUpdate()
    AwakenWarningUpdate(resultInfo, enchantInfoExist)
    tabWindow.leftButton:Enable(isExcutable)
    self.slotTargetItem:Enable(not isLock)
    self.slotEnchantItem:Enable(not isLock)
    if isLock then
      self.slotTargetItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
      self.slotEnchantItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
    else
      self.slotTargetItem:SetOverlay(self.slotTargetItem:GetInfo())
      self.slotEnchantItem:SetOverlay(self.slotEnchantItem:GetInfo())
    end
  end
end
