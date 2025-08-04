function CreateGemEnchantWindow(tabWindow)
  SetViewOfGemEnchantWindow(tabWindow)
  local info = {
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
  local greenHexColor = F_COLOR.GetColor("green", true)
  local defaultHexColor = F_COLOR.GetColor("default", true)
  function tabWindow.slotTargetItem:Update()
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    UpdateSlot(self, itemInfo, true)
    if itemInfo ~= nil then
      local str = ""
      local warningText = WINDOW_ENCHANT.GEM_ENCHANT_TAB.WARNING_TEXT.TEXT.UNEQUIPED
      if itemInfo.gemModifireTable ~= nil then
        local maxCount = #itemInfo.gemModifireTable
        for index = 1, #itemInfo.gemModifireTable do
          local modifier = itemInfo.gemModifireTable[index]
          if str ~= "" then
            str = string.format([[
%s
%s]], str, GetAddModifierText(modifier))
          else
            str = GetAddModifierText(modifier)
          end
        end
        warningText = WINDOW_ENCHANT.GEM_ENCHANT_TAB.WARNING_TEXT.TEXT.EQUIPED
      end
      if itemInfo.gemInfo ~= nil and itemInfo.gemInfo ~= 0 then
        local gemItemInfo = X2Item:GetItemInfoByType(itemInfo.gemInfo, 0, IIK_SOCKET_MODIFIER)
        if gemItemInfo.skill_modifier_tooltip ~= nil and gemItemInfo.skill_modifier_tooltip ~= "" then
          if str ~= "" then
            str = string.format([[
%s
%s%s]], str, greenHexColor, gemItemInfo.skill_modifier_tooltip)
          else
            str = string.format("%s%s", greenHexColor, gemItemInfo.skill_modifier_tooltip)
          end
        end
        if gemItemInfo.buff_modifier_tooltip ~= nil and gemItemInfo.buff_modifier_tooltip ~= "" then
          if str ~= "" then
            str = string.format([[
%s
%s%s]], str, greenHexColor, gemItemInfo.buff_modifier_tooltip)
          else
            str = string.format("%s%s", greenHexColor, gemItemInfo.buff_modifier_tooltip)
          end
        end
      end
      if itemInfo.gem_procs ~= nil then
        local maxCount = #itemInfo.gem_procs
        for index = 0, maxCount do
          local gemProc = itemInfo.gem_procs[index]
          if str ~= "" then
            str = string.format([[
%s
%s%s]], str, greenHexColor, FormatDurationTimeInDesc(gemProc.desc))
          else
            str = string.format("%s%s|r", greenHexColor, FormatDurationTimeInDesc(gemProc.desc))
          end
        end
        warningText = WINDOW_ENCHANT.GEM_ENCHANT_TAB.WARNING_TEXT.TEXT.EQUIPED
      end
      local data = {
        [W_MODULE.ATTRIBUTE.TEXT] = str
      }
      tabWindow.curEnchantInfoFrame:SetData(data)
      tabWindow:SetWarningText(warningText)
      return true
    else
      local data = {
        [W_MODULE.ATTRIBUTE.TEXT] = ""
      }
      tabWindow.curEnchantInfoFrame:SetData(data)
      return false
    end
  end
  SetTargetItemClickFunc(tabWindow.slotTargetItem)
  SetEnchantItemClickFunc(tabWindow.slotEnchantItem)
  function tabWindow.slotEnchantItem:Update()
    local itemInfo = X2ItemEnchant:GetEnchantItemInfo()
    UpdateSlot(self, itemInfo)
    if itemInfo ~= nil then
      local exist = false
      local str = ""
      if itemInfo.modifier ~= nil and #itemInfo.modifier ~= 0 then
        for index = 1, #itemInfo.modifier do
          local modifier = itemInfo.modifier[index]
          if str ~= "" then
            str = string.format([[
%s
%s]], str, GetAddModifierText(modifier))
          else
            str = GetAddModifierText(modifier)
          end
        end
        exist = true
      end
      if itemInfo.skill_modifier_tooltip ~= nil and itemInfo.skill_modifier_tooltip ~= "" then
        if str ~= "" then
          str = string.format([[
%s
%s%s]], str, greenHexColor, itemInfo.skill_modifier_tooltip)
        else
          str = string.format("%s%s", greenHexColor, itemInfo.skill_modifier_tooltip)
        end
      end
      if itemInfo.buff_modifier_tooltip ~= nil and itemInfo.buff_modifier_tooltip ~= "" then
        if str ~= "" then
          str = string.format([[
%s
%s%s]], str, greenHexColor, itemInfo.buff_modifier_tooltip)
        else
          str = string.format("%s%s", greenHexColor, itemInfo.buff_modifier_tooltip)
        end
      end
      if itemInfo.procs ~= nil then
        for index = 0, #itemInfo.procs do
          local procs = itemInfo.procs[index]
          if str ~= "" then
            str = string.format([[
%s
%s%s|r]], str, greenHexColor, FormatDurationTimeInDesc(procs.desc))
          else
            str = string.format("%s%s|r", greenHexColor, FormatDurationTimeInDesc(procs.desc))
          end
        end
        exist = true
      end
      local data = {
        [W_MODULE.ATTRIBUTE.TEXT] = str
      }
      tabWindow.enchantInfoFrame:SetData(data)
      self.procOnEnter = nil
      return exist
    else
      local data = {
        [W_MODULE.ATTRIBUTE.TEXT] = ""
      }
      tabWindow.enchantInfoFrame:SetData(data)
      function self:procOnEnter()
        if self.tooltip == nil then
          return
        end
        SetTooltip(self.tooltip, self)
      end
      return false
    end
  end
  function tabWindow:SlotAllUpdate(isExcutable, isLock)
    local targetInfoExist = self.slotTargetItem:Update()
    local enchatInfoExist = self.slotEnchantItem:Update()
    self.leftButton:Enable(isExcutable)
    self.slotTargetItem:Enable(not isLock)
    self.slotEnchantItem:Enable(not isLock)
    self.warningText:Show(targetInfoExist and enchatInfoExist)
    if isLock then
      self.slotTargetItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
      self.slotEnchantItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
    else
      self.slotTargetItem:SetOverlay(self.slotTargetItem:GetInfo())
      self.slotEnchantItem:SetOverlay(self.slotEnchantItem:GetInfo())
    end
  end
end
