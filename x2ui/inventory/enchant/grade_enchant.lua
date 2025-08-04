function CreateEnchantGradeWindow(tabWindow)
  SetViewOfGradeEnchantWindow(tabWindow)
  local softYellowHexColor = F_COLOR.GetColor("soft_yellow", true)
  SetGuideTooltipIncludeItemGrade(tabWindow.guide, X2Locale:LocalizeUiText(COMMON_TEXT, "grade_enchant_guide_tooltip", F_COLOR.GetColor("original_dark_orange", true), softYellowHexColor, softYellowHexColor))
  local info = {
    leftButtonStr = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.BOTTOM_BUTTON_STR.LEFT,
    rightButtonStr = WINDOW_ENCHANT.GRADE_ENCHANT_TAB.BOTTOM_BUTTON_STR.RIGHT,
    leftButtonLeftClickFunc = function()
      LockUnvisibleTab()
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
  tabWindow.leftButton:Enable(false)
  function tabWindow.slotTargetItem:Update()
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    UpdateSlot(self, itemInfo, true)
    tabWindow.slotSupportItem:Enable(itemInfo ~= nil)
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = itemInfo and itemInfo.grade_enchant_currency or CURRENCY_GOLD,
      [W_MODULE.ATTRIBUTE.VALUE] = itemInfo and itemInfo.grade_enchant_cost or 0
    }
    tabWindow.money:SetData(data)
    if itemInfo ~= nil then
      if X2Item:IsLimitGrade(itemInfo.itemType, itemInfo.itemGrade) then
        tabWindow.slotEnchantItem:ApplyAlpha(4602678819172646912)
      else
        tabWindow.slotEnchantItem:ApplyAlpha(1)
      end
      tabWindow.slotSupportItem:ApplyAlpha(1)
      return X2Item:IsLimitGrade(itemInfo.itemType, itemInfo.itemGrade)
    else
      tabWindow.slotEnchantItem:ApplyAlpha(1)
      tabWindow.slotSupportItem:ApplyAlpha(4602678819172646912)
      return false
    end
  end
  SetTargetItemClickFunc(tabWindow.slotTargetItem)
  function tabWindow.slotEnchantItem:Update()
    local itemInfo = X2ItemEnchant:GetEnchantItemInfo()
    UpdateSlot(self, itemInfo)
    if itemInfo ~= nil then
      self:SetStack(itemInfo.total)
      tabWindow.slotSupportItem:ApplyAlpha(1)
    else
      tabWindow.slotSupportItem:ApplyAlpha(4602678819172646912)
    end
  end
  SetEnchantItemClickFunc(tabWindow.slotEnchantItem)
  function tabWindow.slotSupportItem:Update()
    local itemInfo = X2ItemEnchant:GetSupportItemInfo()
    UpdateSlot(self, itemInfo)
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
  local SlotEnchantItemLeftClickFunc = function(self)
    if X2Cursor:GetCursorPickedBagItemIndex() ~= 0 then
      X2ItemEnchant:SetSupportItemSlotFromPick()
    end
  end
  local SlotEnchantItemRightClickFunc = function(self)
    X2ItemEnchant:ClearSupportItemSlot()
  end
  ButtonOnClickHandler(tabWindow.slotSupportItem, SlotEnchantItemLeftClickFunc, SlotEnchantItemRightClickFunc)
  function tabWindow:SlotAllUpdate(isExcutable, isLock)
    local targetIsMaxGrade = self.slotTargetItem:Update()
    self.slotEnchantItem:Update()
    self.slotSupportItem:Update()
    local ratioInfo = X2ItemEnchant:GetRatioInfos()
    tabWindow.gradeSuccessFrame:SetRatioInfo(ratioInfo, "successGrade")
    tabWindow.gradeSuccessGreatFrame:SetRatioInfo(ratioInfo, "greatSuccessGrade")
    tabWindow.gradeEnchantFailFrame:UpdateFailInfo(ratioInfo)
    if ratioInfo ~= nil then
      self.successPossibility:SetText(string.format("%s\r\n %.1f%s", GetCommonText("success_rate"), ratioInfo.successRatio, "%"))
      self.warningText:Show(true)
      self.successPossibility:Show(true)
    else
      self.successPossibility:Show(false)
      self.warningText:Show(false)
    end
    if targetIsMaxGrade then
      self.warningText:Show(true)
      tabWindow.warningText:SetText(GetCommonText("grade_enchant_max_grade_warning"))
    else
      tabWindow.warningText:SetText(GetCommonText("grade_enchant_warning"))
    end
    self.leftButton:Enable(isExcutable)
    self.slotTargetItem:Enable(not isLock)
    self.slotEnchantItem:Enable(not isLock)
    self.slotSupportItem:Enable(not isLock)
    if isLock then
      self.slotTargetItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
      self.slotEnchantItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
      self.slotSupportItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
    else
      self.slotTargetItem:SetOverlay(self.slotTargetItem:GetInfo())
      self.slotEnchantItem:SetOverlay(self.slotEnchantItem:GetInfo())
      self.slotSupportItem:SetOverlay(self.slotSupportItem:GetInfo())
    end
  end
end
