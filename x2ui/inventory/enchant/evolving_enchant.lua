function CreateEvolvingEnchantWindow(tabWindow)
  local MAX_MATERIAL = 2
  local TAB_INDEX = {
    EVOLVING = 1,
    EVOLVING_REROLL = 2,
    ELEMENT = 3
  }
  SetViewOfEvolvingEnchantWindow(tabWindow)
  tabWindow.selAttrIndex = 1
  local info = {
    leftButtonStr = GetUIText(COMMON_TEXT, "evolving"),
    leftButtonLeftClickFunc = function()
      LockUnvisibleTab()
      X2ItemEnchant:Execute(tabWindow.selAttrIndex, false, tabWindow.attrListSelectWindow and tabWindow.attrListSelectWindow:GetSelectedData() or 0)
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
  tabWindow.attrListWindow = nil
  local listCtrl = tabWindow.listCtrl
  local attrInfoStr = tabWindow.attrInfoStr
  local listButton = tabWindow.listButton
  local GetSubMenuChangedInfo = function(index)
    if index == nil or index ~= 1 and index ~= 2 and index ~= 3 then
      return
    end
    local info = {}
    if index == 1 then
      info.targetText = GetUIText(COMMON_TEXT, "growth_item")
      info.targetAnchor = {43, 43}
      info.materialAnchor = {0, 3}
      info.materialColor = "evolving"
      info.leftButtonStr = GetCommonText("ok")
    elseif index == 2 then
      info.targetText = GetUIText(COMMON_TEXT, "socket_enchant_equipment")
      info.targetAnchor = {47, 10}
      info.materialAnchor = {0, 5}
      info.materialColor = "purple"
      info.leftButtonStr = GetUIText(COMMON_TEXT, "replacement")
    elseif index == 3 then
      info.targetText = GetUIText(COMMON_TEXT, "growth_item")
      info.targetAnchor = {0, 43}
      info.materialAnchor = nil
      info.materialColor = nil
      info.leftButtonStr = GetCommonText("ok")
    end
    return info
  end
  function tabWindow.tabSubMenu:OnClickProc(index)
    local info = GetSubMenuChangedInfo(index)
    local isEvlovingMode = index == TAB_INDEX.EVOLVING
    local isEvolvingRerollMode = index == TAB_INDEX.EVOLVING_REROLL
    local isItemelementMode = index == TAB_INDEX.ELEMENT
    tabWindow.slotTargetItem:RemoveAllAnchors()
    tabWindow.slotTargetItem.label:SetText(info.targetText)
    tabWindow.materialSlotLabel:RemoveAllAnchors()
    if info.materialColor ~= nil then
      tabWindow.materialSlotLabel.style:SetColorByKey(info.materialColor)
    end
    tabWindow.materialSlots:Show(isEvlovingMode)
    tabWindow.slotEnchantItem:Show(isEvolvingRerollMode)
    tabWindow.slotEnchantItem.bg:SetVisible(isEvolvingRerollMode)
    tabWindow.reRollDeco:SetVisible(isEvolvingRerollMode)
    tabWindow.money:Show(isEvlovingMode or isItemelementMode)
    tabWindow.materialSlotLabel:Show(isEvlovingMode or isEvolvingRerollMode)
    tabWindow.changeCountLabel:Show(isEvlovingMode or isEvolvingRerollMode)
    tabWindow.changeCount:Show(isEvlovingMode or isEvolvingRerollMode)
    tabWindow.changeCountGuide:Show(isEvlovingMode or isEvolvingRerollMode)
    tabWindow.effectLabel:Show(isEvlovingMode or isEvolvingRerollMode)
    tabWindow.listButton:Show(isEvlovingMode or isEvolvingRerollMode)
    tabWindow.listCtrl:Show(isEvlovingMode or isEvolvingRerollMode)
    tabWindow.elementLabel:Show(isItemelementMode)
    tabWindow.expHeaderTable:Show(isItemelementMode)
    tabWindow.levelHeaderTable:Show(isItemelementMode)
    tabWindow.elementType:Show(isItemelementMode)
    tabWindow.leftButton:SetText(info.leftButtonStr)
    tabWindow.rightButton:SetText(locale.common.cancel)
    if index == TAB_INDEX.EVOLVING then
      X2ItemEnchant:SwitchItemEnchantEvolvingMode()
      tabWindow.slotTargetItem:AddAnchor("TOPLEFT", tabWindow.tabSubMenu, "BOTTOMLEFT", info.targetAnchor[1], info.targetAnchor[2])
      tabWindow.materialSlotLabel:AddAnchor("TOP", tabWindow.materialBg, "BOTTOM", info.materialAnchor[1], info.materialAnchor[2])
    elseif index == TAB_INDEX.EVOLVING_REROLL then
      X2ItemEnchant:SwitchItemEnchantEvolvingReRollMode()
      tabWindow.slotTargetItem:AddAnchor("RIGHT", tabWindow.reRollDeco, "LEFT", info.targetAnchor[1], info.targetAnchor[2])
      tabWindow.materialSlotLabel:AddAnchor("TOP", tabWindow.slotEnchantItem, "BOTTOM", info.materialAnchor[1], info.materialAnchor[2])
    elseif index == TAB_INDEX.ELEMENT then
      X2ItemEnchant:SwitchItemEnchantElementMode()
      tabWindow.slotTargetItem:AddAnchor("TOP", tabWindow.tabSubMenu, "BOTTOM", info.targetAnchor[1], info.targetAnchor[2])
    end
    ReanchorDefaultTextButtonSet({
      tabWindow.leftButton,
      tabWindow.rightButton
    }, tabWindow, -MARGIN.WINDOW_SIDE)
    tabWindow.index = index
  end
  local function OnEnter(self)
    if tabWindow.index == TAB_INDEX.EVOLVING then
      SetTooltip(GetUIText(COMMON_TEXT, "evolving_guide"), self)
    elseif tabWindow.index == TAB_INDEX.EVOLVING_REROLL then
      SetTooltip(GetUIText(COMMON_TEXT, "reroll_evolving_guide"), self)
    elseif tabWindow.index == TAB_INDEX.ELEMENT then
      SetTooltip(GetUIText(COMMON_TEXT, "item_element_guide"), self)
    end
  end
  tabWindow.guide:SetHandler("OnEnter", OnEnter)
  function tabWindow:UpdateAttrList()
    if tabWindow.attrListWindow == nil then
      return
    end
    if not tabWindow.attrListWindow:IsVisible() then
      return
    end
    local isEvolvingMode = tabWindow.index == TAB_INDEX.EVOLVING and true or false
    tabWindow.attrListWindow:UpdateAttrList(isEvolvingMode, tabWindow.selAttrIndex)
  end
  function tabWindow:UpdateAttrListSelect()
    if tabWindow.attrListSelectWindow == nil then
      return
    end
    if not tabWindow.attrListSelectWindow:IsVisible() then
      return
    end
    local isEvolvingMode = tabWindow.index == TAB_INDEX.EVOLVING and true or false
    tabWindow.attrListSelectWindow:UpdateAttrList(isEvolvingMode, tabWindow.selAttrIndex)
  end
  local function ListButtonLeftClickFunc(button, show)
    if show == nil then
      if tabWindow.attrListWindow == nil then
        show = true
      else
        show = not tabWindow.attrListWindow:IsVisible()
      end
    end
    if show then
      if tabWindow.attrListWindow == nil then
        tabWindow.attrListWindow = CreateAttrListWindow("tabWindow.attrListWindow", "UIParent")
      end
      local function OnHide()
        tabWindow.attrListWindow = nil
      end
      tabWindow.attrListWindow:SetHandler("OnHide", OnHide)
      AttachEnchantWindow(tabWindow.attrListWindow, "TOPLEFT", "TOPRIGHT", 0, 0)
      local isEvolvingMode = tabWindow.index == TAB_INDEX.EVOLVING and true or false
      tabWindow.attrListWindow:UpdateAttrList(isEvolvingMode, tabWindow.selAttrIndex)
    end
    if tabWindow.attrListWindow ~= nil then
      tabWindow.attrListWindow:Show(show)
    end
  end
  ButtonOnClickHandler(listButton, ListButtonLeftClickFunc)
  local targetReqExp = 0
  local targetCurExp = 0
  local targetPercent = 0
  local targetGrade = -1
  local function UpdateTargetItemName(itemName)
    if targetGrade == nil or itemName == nil then
      tabWindow.name:Show(false)
      return
    end
    local gradeStr = GetTargetItemGradeStr(false)
    if gradeStr == nil then
      return
    end
    local str = string.format("%s %s", gradeStr, itemName)
    tabWindow.name:Show(true)
    tabWindow.name:SetText(str)
  end
  function tabWindow.slotTargetItem:Update()
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    UpdateSlot(self, itemInfo, true)
    tabWindow.targetCurExpGuage:SetValue(0)
    if itemInfo ~= nil then
      local evolvingInfo = itemInfo.evolvingInfo
      targetReqExp = evolvingInfo.minSectionExp
      targetCurExp = evolvingInfo.minExp
      targetGrade = itemInfo.itemGrade
      targetPercent = evolvingInfo.percent
      UpdateTargetItemName(itemInfo.name)
      tabWindow.targetCurExpGuage:SetMinMaxValues(0, evolvingInfo.minSectionExp)
      tabWindow.targetCurExpGuage:SetValue(evolvingInfo.minExp)
      local color = X2Item:GradeColor(itemInfo.itemGrade)
      color = F_COLOR.Hex2Dec(color)
      tabWindow.targetCurExpGuage:SetBarColor(color)
      return true
    else
      local alpha = 0
      if tabWindow.index == 1 then
        alpha = 4602678819172646912
      elseif tabWindow.index == 2 then
        alpha = 1
      end
      UpdateTargetItemName()
      targetReqExp = 0
      targetCurExp = 0
      targetGrade = -1
      return false
    end
  end
  SetTargetItemClickFunc(tabWindow.slotTargetItem)
  function tabWindow.materialSlots:Update()
    local existItem = false
    for i = 1, #tabWindow.materialSlots do
      local materialSlot = tabWindow.materialSlots[i]
      local itemInfo = X2ItemEnchant:GetMaterialItemInfo(materialSlot.index - 1)
      UpdateSlot(materialSlot, itemInfo, true)
      existItem = existItem or itemInfo ~= nil
    end
    return existItem
  end
  function tabWindow.materialSlots:Enable(flag)
    local alpha = 4602678819172646912
    if flag then
      alpha = 1
    end
    tabWindow.materialBg:SetColor(1, 1, 1, alpha)
    for i = 1, #tabWindow.materialSlots do
      local materialSlot = tabWindow.materialSlots[i]
      materialSlot:Enable(flag)
      materialSlot:ApplyAlpha(alpha)
    end
  end
  function tabWindow.materialSlots:Show(flag)
    tabWindow.autoMaterial:Show(flag)
    tabWindow.materialBg:Show(flag)
    for i = 1, #tabWindow.materialSlots do
      local materialSlot = tabWindow.materialSlots[i]
      materialSlot:Show(flag)
    end
  end
  function tabWindow.materialSlots:SetOverlay(isLock)
    for i = 1, #tabWindow.materialSlots do
      local materialSlot = tabWindow.materialSlots[i]
      if isLock then
        materialSlot:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
      else
        materialSlot:SetOverlay(materialSlot:GetInfo())
      end
    end
  end
  function tabWindow.materialSlots:Clear()
    X2ItemEnchant:ClearMaterialItemSlot(-1)
  end
  local OnMaterialSlotLeftClick = function(self)
    if X2Cursor:GetCursorPickedBagItemIndex() ~= 0 then
      X2ItemEnchant:SetMaterialItemSlotFromPick(self.index - 1)
    end
  end
  local OnMaterialSlotRightClick = function(self)
    X2ItemEnchant:ClearMaterialItemSlot(self.index - 1)
  end
  for i = 1, #tabWindow.materialSlots do
    local materialSlot = tabWindow.materialSlots[i]
    ButtonOnClickHandler(materialSlot, OnMaterialSlotLeftClick, OnMaterialSlotRightClick)
  end
  function tabWindow.slotEnchantItem:Update()
    local itemInfo = X2ItemEnchant:GetEnchantItemInfo()
    UpdateSlot(self, itemInfo, true)
    if itemInfo ~= nil then
      tabWindow.slotTargetItem:Update()
      return true
    else
      return false
    end
  end
  local OnEnchantSlotLeftClick = function(self)
    if X2Cursor:GetCursorPickedBagItemIndex() ~= 0 then
      X2ItemEnchant:SetEnchantItemSlotFromPick()
    end
  end
  local OnEnchantSlotRightClick = function(self)
    X2ItemEnchant:ClearEnchantItemSlot()
  end
  ButtonOnClickHandler(tabWindow.slotEnchantItem, OnEnchantSlotLeftClick, OnEnchantSlotRightClick)
  function tabWindow:UpdateAttrInfoString()
    local str = ""
    if tabWindow.index == 1 then
      local addiableCount = X2ItemEnchant:GetEvolvingAddibleRndAttrCount()
      if addiableCount > 0 then
        str = F_TEXT.SetEnterString(str, GetUIText(COMMON_TEXT, "expected_add_one_attr", tostring(addiableCount)))
        attrInfoStr:Show(true)
      else
        attrInfoStr:Show(false)
      end
    elseif tabWindow.index == 2 then
      local selectedData, rowData = listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.RADIO_SELECTED_DATA)
      if selectedData == nil or rowData == nil then
        return
      end
      local valueStr = GetModifierCalcValue(rowData.name, rowData.thirdColValue)
      str = baselibLocale:ChangeSequenceOfWord("%s %s", string.format("%s %s", locale.attribute(rowData.name), valueStr), GetUIText(COMMON_TEXT, "replacement"))
    end
    attrInfoStr:SetText(str)
    attrInfoStr:SetHeight(attrInfoStr:GetTextHeight())
  end
  local function UpdateModifierListCtrl(enableLevelup)
    if enableLevelup == nil then
      enableLevelup = false
    end
    attrInfoStr:Show(false)
    listButton:SetStyle("search_mini")
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_VISIBLE] = false,
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true
    })
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    if itemInfo == nil then
      return false
    end
    local evolvingInfo = itemInfo.evolvingInfo
    if evolvingInfo.modifier == nil then
      return false
    end
    local evolvingDiffAttrs = X2ItemEnchant:GetEvolvingDiffAttrs()
    local canGetUnitModifierGroup = false
    local modifierDiffList = {}
    local modifierDatas = {}
    local diffDatas = {}
    if evolvingDiffAttrs ~= nil then
      if evolvingDiffAttrs.canGetUnitModifierGroup ~= nil then
        canGetUnitModifierGroup = evolvingDiffAttrs.canGetUnitModifierGroup
      end
      if evolvingDiffAttrs.modifierDiffList ~= nil then
        modifierDiffList = evolvingDiffAttrs.modifierDiffList
      end
    end
    enableLevelup = enableLevelup and canGetUnitModifierGroup
    modifierDatas = evolvingInfo.modifier
    diffDatas = modifierDiffList
    attrInfoStr:Show(enableLevelup)
    local datas = {}
    for i = 1, #modifierDatas do
      local item = modifierDatas[i]
      local data = {
        name = item.name,
        gsNum = item.gsNum
      }
      if diffDatas ~= nil and #diffDatas > 0 then
        data.secondColValue = item.value
        local diffItem = diffDatas[i]
        if diffItem ~= nil and item.name == diffItem.name then
          data.isDiff = true
          data.thirdColValue = math.abs(diffItem.value)
        end
      else
        data.isDiff = false
        data.thirdColValue = math.abs(item.value)
      end
      data[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {text = "", value = i}
      table.insert(datas, data)
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_VISIBLE] = false,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
    if diffDatas ~= nil and #diffDatas > 0 then
      listButton:SetStyle("search_mini_green")
    end
  end
  local function UpdateReRollModifierListCtrl()
    attrInfoStr:Show(false)
    listButton:SetStyle("search_mini")
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_VISIBLE] = false,
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true
    })
    local itemInfo = X2ItemEnchant:GetTargetItemInfo()
    if itemInfo == nil then
      tabWindow.selAttrIndex = 1
      return
    end
    local evolvingInfo = itemInfo.evolvingInfo
    if evolvingInfo.modifier == nil then
      return
    end
    local modifierDatas = evolvingInfo.modifier
    local diffDatas = {}
    modifierDatas = {}
    for i = 1, #evolvingInfo.modifier do
      table.insert(modifierDatas, evolvingInfo.modifier[i])
    end
    attrInfoStr:Show(true)
    local datas = {}
    for i = 1, #modifierDatas do
      local item = modifierDatas[i]
      local data = {
        name = item.name,
        gsNum = item.gsNum,
        thirdColValue = math.abs(item.value)
      }
      data[W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {text = "", value = i}
      table.insert(datas, data)
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_VISIBLE] = true,
      [W_MODULE.ATTRIBUTE.SELECT_INDEX] = tabWindow.selAttrIndex,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
    if diffDatas ~= nil and #diffDatas > 0 then
      listButton:SetStyle("search_mini_green")
    end
  end
  local function UpdateMaterialGuage(materialExist, isEvolvingMode)
    local costStr = "0"
    local currency = 0
    tabWindow.consumeExpGuage:SetValue(0)
    tabWindow.materialExpGuage:SetValue(0)
    tabWindow.nextMaterialExpGuage:SetValue(0)
    tabWindow.bonusExpGuage:SetValue(0)
    tabWindow.nextBonusExpGuage:SetValue(0)
    tabWindow.overBonusExpGuage:SetValue(0)
    tabWindow.expValue:Show(false)
    tabWindow.warningChangeCount:Show(false)
    tabWindow.changeCount:SetText("")
    tabWindow.overBonusExpGuage.tooltip = nil
    if targetGrade == -1 then
      return costStr, currency
    end
    local GetTooltipStr = function(title, curExp, reqExp, grade, percent)
      local percent = curExp == 0 and 0 or curExp / reqExp * 100
      return string.format("%s %s (%s %d%%)", title, F_TEXT.SetSlashFormat(curExp, reqExp), X2Item:GradeName(grade), percent)
    end
    local tooltip = GetTooltipStr(GetUIText(COMMON_TEXT, "current_exp"), targetCurExp, targetReqExp, targetGrade, targetPercent)
    local expInfo = X2ItemEnchant:GetEvolvingExpInfo()
    if expInfo ~= nil then
      costStr = expInfo.costStr
      currency = expInfo.currency
      tabWindow.materialExpGuage:SetBarColorByKey(string.format("grade_%02d", targetGrade))
      local bonusMin = tabWindow.bonusExpGuage
      local bonusMax = tabWindow.nextBonusExpGuage
      local color
      if expInfo.minGrade > targetGrade then
        tabWindow.materialExpGuage:SetMinMaxValues(0, 1)
        tabWindow.materialExpGuage:SetValue(1)
        if expInfo.minGrade - 1 > targetGrade and expInfo.minGrade >= expInfo.maxEvolvingGrade then
          color = string.format("grade_%02d", expInfo.minGrade - 1)
          tabWindow.nextMaterialExpGuage:SetMinMaxValues(0, 1)
          tabWindow.nextMaterialExpGuage:SetValue(1)
        else
          color = string.format("grade_%02d", expInfo.minGrade)
          tabWindow.nextMaterialExpGuage:SetMinMaxValues(0, expInfo.minSectionExp)
          tabWindow.nextMaterialExpGuage:SetValue(expInfo.minExp)
        end
        tabWindow.nextMaterialExpGuage:SetBarColorByKey(color)
        bonusMin = tabWindow.nextBonusExpGuage
        bonusMax = tabWindow.overBonusExpGuage
      else
        tabWindow.materialExpGuage:SetMinMaxValues(0, expInfo.minSectionExp)
        tabWindow.materialExpGuage:SetValue(expInfo.minExp)
      end
      if expInfo.maxExp ~= expInfo.minExp then
        bonusMin:SetBarTextureCoords(TEXTURE_PATH.COSPLAY_ENCHANT, "grade_bonus_1")
        if expInfo.maxGrade > expInfo.minGrade then
          bonusMin:SetMinMaxValues(0, 1)
          bonusMin:SetValue(1)
          bonusMax:SetBarTextureCoords(TEXTURE_PATH.COSPLAY_ENCHANT, "grade_bonus_2")
          bonusMax:SetMinMaxValues(0, expInfo.maxSectionExp)
          bonusMax:SetValue(expInfo.maxExp)
        else
          bonusMin:SetMinMaxValues(0, expInfo.maxSectionExp)
          bonusMin:SetValue(expInfo.maxExp)
        end
      end
      if materialExist then
        local minExp = expInfo.minExp
        if expInfo.minExp > expInfo.minSectionExp then
          minExp = expInfo.minSectionExp
        end
        tooltip = string.format([[
%s
%s]], tooltip, GetTooltipStr(GetUIText(COMMON_TEXT, "after_evolving_exp"), minExp, expInfo.minSectionExp, expInfo.minGrade))
      end
      tabWindow.warningChangeCount:Show(expInfo.overChance or false)
      local chanceStr = tostring(expInfo.curChance)
      if expInfo.addChance ~= nil and expInfo.maxChance ~= nil then
        if 0 < expInfo.addChance then
          chanceStr = F_TEXT.SetSlashFormat(string.format("%d%s+%d|r", expInfo.curChance, F_COLOR.GetColor("green", true), expInfo.addChance), expInfo.maxChance)
        else
          chanceStr = F_TEXT.SetSlashFormat(expInfo.curChance, expInfo.maxChance)
        end
      end
      tabWindow.changeCount:SetText(chanceStr)
    end
    tabWindow.overBonusExpGuage.tooltip = tooltip
    if not tabWindow.overBonusExpGuage:HasHandler("OnEnter") then
      local OnEnter = function(self)
        if self.tooltip == nil or self.tooltip == "" then
          return
        end
        SetTooltip(self.tooltip, self)
      end
      tabWindow.overBonusExpGuage:SetHandler("OnEnter", OnEnter)
    end
    if not materialExist then
      return costStr, currency
    end
    local materialExp = expInfo.materialExp or 0
    local overExp = expInfo.overExp or 0
    local strMaterialExp = F_TEXT.SetCommaFormat(X2Util:NumberToString(materialExp))
    if overExp > 0 then
      strMaterialExp = X2Locale:LocalizeUiText(COMMON_TEXT, "material_over_exp", strMaterialExp, F_TEXT.SetCommaFormat(X2Util:NumberToString(overExp)))
    end
    tabWindow.expValue:SetWidth(300)
    tabWindow.expValue:SetText(strMaterialExp)
    tabWindow.expValue:Show(true)
    return costStr, currency
  end
  function tabWindow:EvolvingModeSlotAllUpdate(isExcutable, isLock)
    tabWindow.selAttrIndex = 0
    local targetInfoExist = self.slotTargetItem:Update()
    local materialExist = self.materialSlots:Update()
    if not targetInfoExist or not materialExist then
      self.overBonusExpGuage.tooltip = nil
    end
    listButton:Enable(targetInfoExist)
    if not targetInfoExist then
      ListButtonLeftClickFunc(listButton, false)
    end
    if tabWindow.attrListSelectWindow ~= nil then
      tabWindow.attrListSelectWindow:Show(false)
    end
    local canGradeupCount = X2ItemEnchant:GetEvolvingCanGradeupCount()
    costStr, currency = UpdateMaterialGuage(materialExist, true)
    UpdateModifierListCtrl(canGradeupCount > 0)
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = currency,
      [W_MODULE.ATTRIBUTE.VALUE] = costStr
    }
    tabWindow.money:SetData(data)
    self.tip.style:SetColorByKey("gray")
    self.tip:SetText(GetUIText(COMMON_TEXT, "evolving_tip"))
    local addiableCount = X2ItemEnchant:GetEvolvingAddibleRndAttrCount()
    if addiableCount > 0 then
      listButton:SetStyle("search_mini_green")
    end
    self.tip:SetHeight(self.tip:GetTextHeight())
    self.slotTargetItem:Enable(not isLock)
    self.materialSlots:Enable(not isLock and targetInfoExist)
    self.autoMaterial:Enable(not isLock and targetInfoExist)
    self.autoMaterial:SetMode(materialExist)
    self.leftButton:Enable(isExcutable)
    tabWindow:UpdateAttrInfoString()
    tabWindow:UpdateAttrList()
    if isLock then
      self.slotTargetItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
    else
      self.slotTargetItem:SetOverlay(self.slotTargetItem:GetInfo())
    end
    self.materialSlots:SetOverlay(isLock)
  end
  function tabWindow:EvolvingReRollModeSlotAllUpdate(isExcutable, isLock)
    local targetInfoExist = self.slotTargetItem:Update()
    self.slotEnchantItem:Update()
    UpdateMaterialGuage(false, false)
    UpdateReRollModifierListCtrl(true)
    self.tip:RemoveAllAnchors()
    self.tip.style:SetColorByKey("gray")
    self.tip:SetText(GetUIText(COMMON_TEXT, "evolving_re_roll_tip"))
    self.tip:AddAnchor("TOP", self.listCtrl, "BOTTOM", 0, MARGIN.WINDOW_SIDE * 3 + 65)
    self.tip:SetHeight(self.tip:GetTextHeight())
    self.slotTargetItem:Enable(not isLock)
    self.slotEnchantItem:Enable(not isLock)
    self.listCtrl:Enable(not isLock, true)
    local isReRollSelect = X2ItemEnchant:IsEvolvingReRollSelect()
    listButton:Enable(targetInfoExist and not isReRollSelect)
    if not targetInfoExist or isReRollSelect then
      ListButtonLeftClickFunc(listButton, false)
    end
    if isExcutable and isReRollSelect then
      if tabWindow.attrListSelectWindow == nil then
        tabWindow.attrListSelectWindow = CreateAttrListSelectWindow("tabWindow.attrListSelectWindow", "UIParent")
      end
      tabWindow.attrListSelectWindow:Show(true)
      tabWindow:GetParent():GetParent():Raise()
      local function OnHide()
        tabWindow.attrListSelectWindow = nil
      end
      tabWindow.attrListSelectWindow:SetHandler("OnHide", OnHide)
      AttachEnchantWindow(tabWindow.attrListSelectWindow, "LEFT", "RIGHT", 0, 0)
    elseif tabWindow.attrListSelectWindow ~= nil then
      tabWindow.attrListSelectWindow:Show(false)
    end
    self.leftButton:Enable(isExcutable)
    tabWindow:UpdateAttrInfoString()
    if tabWindow.attrListSelectWindow ~= nil then
      tabWindow:UpdateAttrListSelect()
    else
      tabWindow:UpdateAttrList()
    end
    if isLock then
      self.slotTargetItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
      self.slotEnchantItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
    else
      self.slotTargetItem:SetOverlay(self.slotTargetItem:GetInfo())
      self.slotEnchantItem:SetOverlay(self.slotEnchantItem:GetInfo())
    end
  end
  local function UpdateElementExp(key, value, colorKey)
    tabWindow.expHeaderTable:UpdateRow(key, {
      value = {string = value, colorKey = colorKey}
    })
  end
  local function UpdateElementMaxLevel(value)
    tabWindow.levelHeaderTable:UpdateRow("maxLevel", {
      value = {string = value}
    })
  end
  local function UpdateElementChangeLevel(value1, value2)
    tabWindow.levelHeaderTable:UpdateRow("changeLevel", {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          valueWidget.nextElementLevel:SetText(value1)
          valueWidget.curElementLevel:SetText(value2)
          valueWidget.arrow:Show(value1 ~= "")
        end
      }
    })
  end
  local GetLevelStr = function(level)
    return string.format("Lv.%d", level)
  end
  local function UpdateElementGuage(tabWindow, targetInfoExist)
    tabWindow.consumeExpGuage:SetValue(0)
    tabWindow.materialExpGuage:SetValue(0)
    tabWindow.nextMaterialExpGuage:SetValue(0)
    tabWindow.bonusExpGuage:SetValue(0)
    tabWindow.nextBonusExpGuage:SetValue(0)
    tabWindow.overBonusExpGuage:SetValue(0)
    tabWindow.expValue:Show(false)
    tabWindow.warningChangeCount:Show(false)
    tabWindow.changeCount:SetText("")
    tabWindow.overBonusExpGuage.tooltip = nil
    UpdateElementExp("curExp", "")
    UpdateElementExp("comsumeExp", "")
    UpdateElementExp("afterExp", "")
    tabWindow.elementType:SetText("")
    UpdateElementMaxLevel("")
    UpdateElementChangeLevel("", "")
    tabWindow.attrInfoStr:SetText("")
    if targetInfoExist then
      local itemInfo = X2ItemEnchant:GetTargetItemInfo()
      local evolvingInfo = itemInfo.evolvingInfo
      local elementInfo = X2ItemEnchant:GetItemElementExpInfo()
      if elementInfo ~= nil then
        UpdateElementExp("curExp", F_TEXT.SetCommaFormat(elementInfo.curExp))
        UpdateElementExp("comsumeExp", F_TEXT.SetCommaFormat(elementInfo.consumeExp))
        local afterExpColor = "blue"
        if 0 > elementInfo.curExp - elementInfo.consumeExp then
          afterExpColor = "red"
        end
        UpdateElementExp("afterExp", F_TEXT.SetCommaFormat(elementInfo.curExp - elementInfo.consumeExp), afterExpColor)
        tabWindow.elementType:SetText(itemInfo.element)
        UpdateElementMaxLevel(GetLevelStr(elementInfo.maxElementLevel))
        UpdateElementChangeLevel(GetLevelStr(elementInfo.nextElementLevel), GetLevelStr(elementInfo.currentElementLevel))
        tabWindow.consumeExpGuage:SetBarColorByKey("use")
        tabWindow.consumeExpGuage:SetMinMaxValues(0, evolvingInfo.minSectionExp)
        tabWindow.consumeExpGuage:SetValue(evolvingInfo.minExp)
        tabWindow.targetCurExpGuage:SetValue(evolvingInfo.minExp - elementInfo.consumeExp)
      end
    end
  end
  function tabWindow:ItemElementModeSlotAllUpdate(isExcutable, isLock)
    tabWindow.selAttrIndex = 0
    local targetInfoExist = self.slotTargetItem:Update()
    UpdateElementGuage(self, targetInfoExist)
    ListButtonLeftClickFunc(listButton, false)
    if tabWindow.attrListSelectWindow ~= nil then
      tabWindow.attrListSelectWindow:Show(false)
    end
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
      [W_MODULE.ATTRIBUTE.VALUE] = X2ItemEnchant:GetElementComsumeTax()
    }
    tabWindow.money:SetData(data)
    self.tip.style:SetColorByKey("gray")
    self.tip:SetText(GetUIText(COMMON_TEXT, "item_element_tip"))
    self.tip:SetHeight(self.tip:GetTextHeight())
    self.slotTargetItem:Enable(not isLock)
    self.leftButton:Enable(isExcutable)
    if isLock then
      self.slotTargetItem:SetOverlayColor(ICON_BUTTON_OVERLAY_COLOR.BLACK)
    else
      self.slotTargetItem:SetOverlay(self.slotTargetItem:GetInfo())
    end
  end
  function tabWindow:SlotAllUpdate(isExcutable, isLock)
    local targetAnchor = self.laborPower
    if tabWindow.index == 1 then
      tabWindow:EvolvingModeSlotAllUpdate(isExcutable, isLock)
    elseif tabWindow.index == 2 then
      tabWindow:EvolvingReRollModeSlotAllUpdate(isExcutable, isLock)
    elseif tabWindow.index == 3 then
      tabWindow:ItemElementModeSlotAllUpdate(isExcutable, isLock)
    end
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
      [W_MODULE.ATTRIBUTE.VALUE] = X2ItemEnchant:GetEnchantConsumeLp()
    }
    self.laborPower:SetData(data)
    local _, startY = targetAnchor:GetOffset()
    local _, endY = self.leftButton:GetOffset()
    local offsetY = (endY - (startY + targetAnchor:GetHeight())) / 2
    self.tip:RemoveAllAnchors()
    if self.attrInfoStr:IsVisible() then
      self.tip:AddAnchor("TOP", self.attrInfoStr, "BOTTOM", 0, 10)
      offsetY = offsetY - (self.tip:GetHeight() + self.attrInfoStr:GetHeight() + 10) / 2
      self.attrInfoStr:RemoveAllAnchors()
      self.attrInfoStr:AddAnchor("TOP", targetAnchor, "BOTTOM", 0, offsetY)
    else
      offsetY = offsetY - self.tip:GetHeight() / 2
      self.tip:AddAnchor("TOP", targetAnchor, "BOTTOM", 0, offsetY)
    end
  end
end
