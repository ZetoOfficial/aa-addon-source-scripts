function SetViewOfEvolvingEnchantWindow(tabWindow)
  local function CreateTabSubMenu(id, parent, menuTexts, maxCount)
    local widget = UIParent:CreateWidget("emptywidget", id, parent)
    local bg = CreateContentBackground(widget, "TYPE2", "brown")
    bg:AddAnchor("TOPLEFT", widget, 0, 0)
    bg:AddAnchor("BOTTOMRIGHT", widget, 0, 0)
    CreateEnchantTabTitle(tabWindow, GetUIText(COMMON_TEXT, "evolving"))
    widget.subMenuButtons = {}
    local widthSum = 15
    for i = 1, maxCount do
      local text = ""
      if menuTexts[i] ~= nil then
        text = menuTexts[i]
      end
      local subMenuButton = widget:CreateChildWidget("button", "subMenuButtons", i, true)
      ApplyButtonSkin(subMenuButton, BUTTON_CONTENTS.INGAMESHOP_SUB_MENU_UNSELECTED)
      subMenuButton:SetText(text)
      subMenuButton:SetHeight(20)
      subMenuButton:AddAnchor("LEFT", widget, widthSum, 0)
      subMenuButton.style:SetFontSize(FONT_SIZE.LARGE)
      subMenuButton:SetAutoResize(true)
      widthSum = widthSum + subMenuButton:GetWidth()
      if i ~= maxCount then
        local seperateLabel = subMenuButton:CreateChildWidget("label", "seperateLabel", i, true)
        seperateLabel.style:SetColorByKey("middle_title")
        seperateLabel:AddAnchor("TOPLEFT", subMenuButton, "TOPRIGHT", 5, 0)
        seperateLabel:AddAnchor("BOTTOMLEFT", subMenuButton, "BOTTOMRIGHT", 0, 0)
        seperateLabel:SetText("|")
        seperateLabel.style:SetFontSize(FONT_SIZE.LARGE)
        seperateLabel:SetAutoResize(true)
        widthSum = widthSum + seperateLabel:GetWidth() + 10
      end
      widget.subMenuButtons[i] = subMenuButton
    end
    function widget:Select(index)
      for j = 1, #self.subMenuButtons do
        SetButtonFontColor(self.subMenuButtons[j], BUTTON_CONTENTS.INGAMESHOP_SUB_MENU_UNSELECTED.fontColor)
      end
      SetButtonFontColor(self.subMenuButtons[index], BUTTON_CONTENTS.INGAMESHOP_SUB_MENU_SELECTED.fontColor)
    end
    widget.selIndex = 0
    for i = 1, #widget.subMenuButtons do
      local button = widget.subMenuButtons[i]
      function button:OnClick()
        widget:Select(i)
        widget.selIndex = i
        if widget.OnClickProc ~= nil then
          widget:OnClickProc(i)
        end
      end
      button:SetHandler("OnClick", button.OnClick)
    end
    return widget
  end
  local subMenuTexts = {
    GetCommonText("evolving"),
    GetCommonText("change_evolving_effect"),
    GetCommonText("evolving_tab_item_element")
  }
  local tabSubMenu = CreateTabSubMenu("tabSubMenu", tabWindow, subMenuTexts, #subMenuTexts)
  tabSubMenu:AddAnchor("TOPLEFT", tabWindow, 0, 27)
  tabSubMenu:SetExtent(tabWindow:GetWidth(), 43)
  tabWindow.tabSubMenu = tabSubMenu
  local guide = W_ICON.CreateGuideIconWidget(tabWindow)
  guide:AddAnchor("RIGHT", tabSubMenu, -10, 0)
  tabWindow.guide = guide
  local decoY = 10
  local featureSet = X2Player:GetFeatureSet()
  if not featureSet.itemEvolvingReRoll then
    decoY = decoY - 20
    tabSubMenu:Show(false)
  end
  local reRollDeco = tabWindow:CreateDrawable(TEXTURE_PATH.COMMON_ENCHANT, "effect", "background")
  reRollDeco:AddAnchor("TOP", tabSubMenu, "BOTTOM", 0, 10)
  tabWindow.reRollDeco = reRollDeco
  if not featureSet.itemEvolvingReRoll then
    reRollDeco:SetVisible(false)
  end
  local slotTargetItem = CreateTargetSlot(tabWindow, GetUIText(COMMON_TEXT, "growth_item"))
  function slotTargetItem:ApplyAlpha(value)
    self:SetAlpha(value)
    self.bg:SetColor(1, 1, 1, value)
  end
  local materialBg = tabWindow:CreateDrawable(TEXTURE_PATH.COSPLAY_ENCHANT, "soket_green", "background")
  materialBg:AddAnchor("LEFT", slotTargetItem, "RIGHT", 40, 0)
  tabWindow.materialSlots = {}
  tabWindow.materialBg = materialBg
  local targetAnchor = materialBg
  for i = 1, MAX_ITEM_EVOLVE_MATERIAL_SLOT do
    local materialSlot = CreateIconButton(string.format("materialSlot[%d]", i), tabWindow)
    materialSlot:SetVisibleIconBack(false)
    materialSlot:RegisterForClicks("RightButton")
    materialSlot.index = i
    tabWindow.materialSlots[i] = materialSlot
    if targetAnchor == materialBg then
      materialSlot:AddAnchor("LEFT", targetAnchor, 28, 1)
    else
      materialSlot:AddAnchor("LEFT", targetAnchor, "RIGHT", 6, 0)
    end
    targetAnchor = materialSlot
    function materialSlot:ApplyAlpha(value)
      self:SetAlpha(value)
      materialSlot:SetAlpha(value)
    end
  end
  local slotEnchantItem = CreateIconButton("slotEnchantItem", tabWindow)
  slotEnchantItem:SetExtent(ICON_SIZE.SLAVE, ICON_SIZE.SLAVE)
  slotEnchantItem:SetVisibleIconBack(false)
  slotEnchantItem:RegisterForClicks("RightButton")
  slotEnchantItem:AddAnchor("LEFT", reRollDeco, "RIGHT", -47, 10)
  tabWindow.slotEnchantItem = slotEnchantItem
  local slotEnchantItemBg = tabWindow:CreateDrawable(TEXTURE_PATH.COMMON_ENCHANT, "socket_purple", "background")
  slotEnchantItemBg:AddAnchor("CENTER", slotEnchantItem, -8, -5)
  slotEnchantItem.bg = slotEnchantItemBg
  local materialSlotLabel = CreateEnchantSlotLabel(tabWindow, GetUIText(COMMON_TEXT, "material_item"))
  tabWindow.materialSlotLabel = materialSlotLabel
  local autoMaterial = tabWindow:CreateChildWidget("button", "autoMaterial", 0, true)
  autoMaterial:SetText(GetCommonText("material_auto_set"))
  autoMaterial:SetStyle("text_default_small")
  autoMaterial:AddAnchor("BOTTOM", materialBg, "TOP", 0, 0)
  autoMaterial.materialExist = false
  function autoMaterial:SetMode(materialExist)
    autoMaterial.materialExist = materialExist
    if materialExist then
      autoMaterial:SetText(GetCommonText("material_release"))
    else
      autoMaterial:SetText(GetCommonText("material_auto_set"))
    end
  end
  local function OnClickAutoMaterial(self)
    if self.materialExist then
      tabWindow.materialSlots:Clear()
    else
      X2Cursor:ClearCursor()
      X2ItemEnchant:SetAutoMaterials()
    end
  end
  autoMaterial:SetHandler("OnClick", OnClickAutoMaterial)
  local bg = CreateContentBackground(tabWindow, "TYPE10", "brown")
  bg:SetExtent(tabWindow:GetWidth(), 280)
  bg:AddAnchor("TOP", tabWindow, 0, 200)
  local commonWidth = bg:GetWidth() - MARGIN.WINDOW_SIDE - 10
  local name = tabWindow:CreateChildWidget("textbox", "name", 0, true)
  name:SetExtent(commonWidth, 35)
  name:AddAnchor("TOP", bg, 0, 9)
  name.style:SetFontSize(FONT_SIZE.LARGE)
  local expLabel = tabWindow:CreateChildWidget("label", "expLabel", 0, false)
  expLabel:SetExtent(commonWidth, FONT_SIZE.LARGE)
  expLabel:AddAnchor("TOPLEFT", name, "BOTTOMLEFT", 0, 4)
  expLabel.style:SetFontSize(FONT_SIZE.LARGE)
  expLabel:SetText(GetUIText(COMMON_TEXT, "exp"))
  expLabel.style:SetColorByKey("middle_title")
  expLabel.style:SetAlign(ALIGN_LEFT)
  local bonusExpGuage = W_BAR.CreateStatusBar("bonusExpGuage", tabWindow, "item_evolving_material")
  bonusExpGuage:SetWidth(commonWidth)
  bonusExpGuage:AddAnchor("TOPLEFT", expLabel, "BOTTOMLEFT", 0, 4)
  tabWindow.bonusExpGuage = bonusExpGuage
  local materialExpGuage = W_BAR.CreateStatusBar("materialExpGuage", tabWindow, "item_evolving_target")
  materialExpGuage:SetWidth(commonWidth)
  materialExpGuage:AddAnchor("TOPLEFT", bonusExpGuage, 0, 0)
  tabWindow.materialExpGuage = materialExpGuage
  local consumeExpGuage = W_BAR.CreateStatusBar("consumeExpGuage", tabWindow, "item_evolving_target")
  consumeExpGuage:SetWidth(commonWidth)
  consumeExpGuage:AddAnchor("TOPLEFT", bonusExpGuage, 0, 0)
  tabWindow.consumeExpGuage = consumeExpGuage
  local targetCurExpGuage = W_BAR.CreateStatusBar("targetCurExpGuage", tabWindow, "item_evolving_target")
  targetCurExpGuage:SetWidth(commonWidth)
  targetCurExpGuage:AddAnchor("TOPLEFT", bonusExpGuage, 0, 0)
  tabWindow.targetCurExpGuage = targetCurExpGuage
  local nextBonusExpGuage = W_BAR.CreateStatusBar("nextBonusExpGuage", tabWindow, "item_evolving_target")
  nextBonusExpGuage:SetWidth(commonWidth)
  nextBonusExpGuage:AddAnchor("TOPLEFT", bonusExpGuage, 0, 0)
  tabWindow.nextBonusExpGuage = nextBonusExpGuage
  local nextMaterialExpGuage = W_BAR.CreateStatusBar("nextMaterialExpGuage", tabWindow, "item_evolving_target")
  nextMaterialExpGuage:SetWidth(commonWidth)
  nextMaterialExpGuage:AddAnchor("TOPLEFT", bonusExpGuage, 0, 0)
  tabWindow.nextMaterialExpGuage = nextMaterialExpGuage
  local overBonusExpGuage = W_BAR.CreateStatusBar("overBonusExpGuage", tabWindow, "item_evolving_target")
  overBonusExpGuage:SetWidth(commonWidth)
  overBonusExpGuage:AddAnchor("TOPLEFT", bonusExpGuage, 0, 0)
  tabWindow.overBonusExpGuage = overBonusExpGuage
  local expValue = tabWindow:CreateChildWidget("textbox", "expValue", 0, true)
  expValue:SetExtent(100, FONT_SIZE.MIDDLE)
  expValue:SetAutoResize(true)
  expValue:SetAutoWordwrap(false)
  expValue:AddAnchor("BOTTOMRIGHT", expLabel, 0, 0)
  expValue.style:SetAlign(ALIGN_RIGHT)
  expValue.style:SetColorByKey("blue")
  local changeCountLabel = tabWindow:CreateChildWidget("label", "changeCountLabel", 0, false)
  changeCountLabel:SetExtent(commonWidth, FONT_SIZE.LARGE)
  changeCountLabel.style:SetFontSize(FONT_SIZE.LARGE)
  changeCountLabel.style:SetAlign(ALIGN_LEFT)
  changeCountLabel:SetText(GetUIText(COMMON_TEXT, "reroll_chance"))
  changeCountLabel:SetAutoResize(true)
  changeCountLabel.style:SetColorByKey("middle_title")
  changeCountLabel:AddAnchor("TOPLEFT", materialExpGuage, "BOTTOMLEFT", 0, 18)
  tabWindow.changeCountLabel = changeCountLabel
  local changeCountGuide = W_ICON.CreateGuideIconWidget(changeCountLabel)
  changeCountGuide:AddAnchor("LEFT", changeCountLabel, "RIGHT", 5, 0)
  tabWindow.changeCountGuide = changeCountLabel
  local inset = 10
  local valueWidth = commonWidth - inset * 3
  local expHeaderTable = W_MODULE:Create("expHeaderTable", tabWindow, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = 418,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4602678819172646912,
    valueAnchor = "RIGHT"
  })
  expHeaderTable:AddAnchor("TOP", materialExpGuage, "BOTTOM", 0, 15)
  tabWindow.expHeaderTable = expHeaderTable
  local expRowInfo = {
    {
      key = "curExp",
      body = {
        title = {
          string = GetCommonText("current_exp")
        },
        value = {string = ""}
      }
    },
    {
      key = "comsumeExp",
      body = {
        title = {
          string = GetCommonText("item_element_spend_exp")
        },
        value = {string = ""}
      }
    },
    {
      key = "afterExp",
      body = {
        title = {
          string = GetCommonText("item_element_next_exp")
        },
        value = {string = ""}
      }
    }
  }
  for i = 1, #expRowInfo do
    expHeaderTable:AddRow(expRowInfo[i].key, expRowInfo[i].body)
  end
  local elementLabel = tabWindow:CreateChildWidget("label", "elementLabel", 0, false)
  elementLabel:SetExtent(commonWidth, FONT_SIZE.LARGE)
  elementLabel.style:SetFontSize(FONT_SIZE.LARGE)
  elementLabel.style:SetAlign(ALIGN_LEFT)
  elementLabel:SetText(GetUIText(CHARACTER_TITLE_TEXT, "element"))
  elementLabel.style:SetColorByKey("middle_title")
  elementLabel:AddAnchor("TOPLEFT", expHeaderTable, "BOTTOMLEFT", -10, 18)
  tabWindow.elementLabel = elementLabel
  local elementType = tabWindow:CreateChildWidget("label", "elementType", 0, false)
  elementType:SetExtent(commonWidth, FONT_SIZE.LARGE)
  elementType.style:SetFontSize(FONT_SIZE.LARGE)
  elementType.style:SetAlign(ALIGN_RIGHT)
  elementType:SetAutoResize(true)
  elementType.style:SetColorByKey("blue")
  elementType:AddAnchor("TOPRIGHT", elementLabel, 0, 0)
  tabWindow.elementType = elementType
  local elementline = CreateLine(elementLabel, "TYPE1")
  elementline:AddAnchor("TOPLEFT", elementLabel, "BOTTOMLEFT", -MARGIN.WINDOW_SIDE / 2, 5)
  elementline:AddAnchor("TOPRIGHT", elementLabel, "BOTTOMRIGHT", MARGIN.WINDOW_SIDE / 2, 5)
  local levelHeaderTable = W_MODULE:Create("levelHeaderTable", tabWindow, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = 418,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4602678819172646912,
    valueAnchor = "RIGHT"
  })
  levelHeaderTable:AddAnchor("TOP", elementline, "BOTTOM", 0, 10)
  tabWindow.levelHeaderTable = levelHeaderTable
  local levelRowInfo = {
    {
      key = "maxLevel",
      body = {
        title = {
          string = GetCommonText("max_grade")
        },
        value = {string = ""}
      }
    },
    {
      key = "changeLevel",
      body = {
        title = {
          string = GetCommonText("item_element_next_grade")
        },
        value = {
          [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
            local nextElementLevel = rowFrame:CreateChildWidget("label", "nextElementLevel", 0, false)
            nextElementLevel:SetExtent(13, FONT_SIZE.MIDDLE)
            nextElementLevel.style:SetFontSize(FONT_SIZE.MIDDLE)
            nextElementLevel:SetAutoResize(true)
            nextElementLevel.style:SetColorByKey("default")
            nextElementLevel:AddAnchor("RIGHT", rowFrame, "RIGHT", 0, 0)
            rowFrame.nextElementLevel = nextElementLevel
            local arrow = W_ICON.CreateArrowIcon(rowFrame)
            arrow:AddAnchor("RIGHT", nextElementLevel, "LEFT", -8, 0)
            rowFrame.arrow = arrow
            local curElementLevel = rowFrame:CreateChildWidget("label", "curElementLevel", 0, false)
            curElementLevel:SetExtent(13, FONT_SIZE.MIDDLE)
            curElementLevel.style:SetFontSize(FONT_SIZE.MIDDLE)
            curElementLevel:SetAutoResize(true)
            curElementLevel.style:SetColorByKey("default")
            curElementLevel:AddAnchor("RIGHT", arrow, "LEFT", -5, 0)
            rowFrame.curElementLevel = curElementLevel
            return rowFrame
          end
        }
      }
    }
  }
  for i = 1, #levelRowInfo do
    levelHeaderTable:AddRow(levelRowInfo[i].key, levelRowInfo[i].body)
  end
  local OnChangeCountGuideEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "reroll_chance_guide"), self)
  end
  changeCountGuide:SetHandler("OnEnter", OnChangeCountGuideEnter)
  local changeCount = tabWindow:CreateChildWidget("textbox", "changeCount", 0, true)
  changeCount:SetExtent(commonWidth, FONT_SIZE.MIDDLE)
  changeCount:AddAnchor("TOPRIGHT", materialExpGuage, "BOTTOMRIGHT", 0, 18)
  changeCount.style:SetFontSize(FONT_SIZE.LARGE)
  changeCount.style:SetAlign(ALIGN_RIGHT)
  changeCount:SetAutoResize(true)
  changeCount:SetAutoWordwrap(false)
  changeCount.style:SetColorByKey("default")
  tabWindow.changeCount = changeCount
  local warningChangeCount = tabWindow:CreateChildWidget("emptywidget", "warningChangeCount", 0, true)
  warningChangeCount:AddAnchor("RIGHT", changeCount, "LEFT", -6, 0)
  local warningChangeCountImg = warningChangeCount:CreateDrawable(TEXTURE_PATH.COSPLAY_ENCHANT, "notice", "background")
  warningChangeCountImg:AddAnchor("CENTER", warningChangeCount, 0, 0)
  warningChangeCount:SetExtent(warningChangeCountImg:GetWidth(), warningChangeCountImg:GetHeight())
  tabWindow.warningChangeCount = warningChangeCount
  local OnWarningChangeCountEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "reroll_chance_warning"), self)
  end
  warningChangeCount:SetHandler("OnEnter", OnWarningChangeCountEnter)
  local effectLabel = tabWindow:CreateChildWidget("label", "effectLabel", 0, false)
  effectLabel:SetExtent(commonWidth, FONT_SIZE.LARGE)
  effectLabel.style:SetFontSize(FONT_SIZE.LARGE)
  effectLabel:SetText(GetUIText(COMMON_TEXT, "effect"))
  effectLabel.style:SetColorByKey("middle_title")
  effectLabel:AddAnchor("TOPLEFT", changeCountLabel, "BOTTOMLEFT", 0, 9)
  effectLabel.style:SetAlign(ALIGN_LEFT)
  tabWindow.effectLabel = effectLabel
  local listButton = tabWindow:CreateChildWidget("button", "listButton", 0, true)
  listButton:Enable(false)
  listButton:AddAnchor("BOTTOMRIGHT", effectLabel, 0, 0)
  listButton:SetStyle("search_mini")
  tabWindow.listButton = listButton
  local line = CreateLine(effectLabel, "TYPE1")
  line:AddAnchor("TOPLEFT", effectLabel, "BOTTOMLEFT", -MARGIN.WINDOW_SIDE / 2, 5)
  line:AddAnchor("TOPRIGHT", effectLabel, "BOTTOMRIGHT", MARGIN.WINDOW_SIDE / 2, 5)
  local money = W_MODULE:Create("money", tabWindow, W_MODULE.TYPES.VALUE_BOX)
  money:AddAnchor("TOP", bg, "BOTTOM", 0, 18)
  local laborPower = W_MODULE:Create("laborPower", tabWindow, W_MODULE.TYPES.VALUE_BOX)
  laborPower:AddAnchor("TOP", money, "BOTTOM", 0, 9)
  local attrInfoStr = tabWindow:CreateChildWidget("textbox", "attrInfoStr", 0, true)
  attrInfoStr:SetExtent(commonWidth, FONT_SIZE.MIDDLE)
  attrInfoStr.style:SetFontSize(FONT_SIZE.LARGE)
  attrInfoStr.style:SetColorByKey("blue")
  local ValueLayoutFunc = function(subItem, row, listCtrl)
    subItem.style:SetAlign(ALIGN_RIGHT)
    subItem.style:SetEllipsis(true)
    subItem.style:SetColorByKey("default")
    subItem:SetInset(0, 0, 5, 0)
  end
  local listCtrl
  listCtrl = W_MODULE:Create("listCtrl", tabWindow, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.USE_RADIO_GROUP] = true,
    [W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = function(self, index, dataValue)
      if tabWindow.index == 1 and X2ItemEnchant:GetEvolvingCanGradeupCount() <= 0 then
        return
      end
      tabWindow.selAttrIndex = index
      tabWindow:UpdateAttrInfoString()
      if tabWindow.attrListSelectWindow ~= nil then
        tabWindow:UpdateAttrListSelect()
      else
        tabWindow:UpdateAttrList()
      end
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 310,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetEllipsis(true)
          subItem.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data then
            if data.gsNum == nil or data.gsNum < 1 then
              row:ShowRowBackground(false)
            else
              local bgColorKey = string.format("evolving_%d", data.gsNum or 0)
              row:ChangeColorRowBackground(bgColorKey)
              row:ShowRowBackground(true)
            end
            if tabWindow.index == 1 then
              subItem:SetInset(5, 0, 5, 0)
            else
              subItem:SetInset(20, 0, 5, 0)
            end
            subItem:SetText(locale.attribute(data.name))
            subItem:Show(true)
          else
            subItem:Show(false)
            row:ShowRowBackground(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 65,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = ValueLayoutFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if data.secondColValue ~= nil then
              subItem:SetText(GetModifierCalcValue(data.name, data.secondColValue))
            else
              subItem:SetText("")
            end
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 65,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = ValueLayoutFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local color = "default"
            local valueStr = GetModifierCalcValue(data.name, data.thirdColValue)
            if data.isDiff then
              if data.name == "casting_tolerance" then
                valueStr = string.format("%d%%", data.thirdColValue)
              end
              color = "green"
              valueStr = F_TEXT.SetSignFormat(true, valueStr)
            end
            subItem:SetText(valueStr)
            subItem.style:SetColorByKey(color)
            subItem:Show(true)
          else
            subItem:Show(false)
          end
        end
      }
    }
  })
  listCtrl:AddAnchor("TOPLEFT", effectLabel, "BOTTOMLEFT", 0, 8)
  tabWindow.listCtrl = listCtrl
  attrInfoStr:AddAnchor("TOP", money, "BOTTOM", 0, MARGIN.WINDOW_SIDE * 4603579539098121011)
  local tip = tabWindow:CreateChildWidget("textbox", "tip", 0, true)
  tip:SetExtent(commonWidth, FONT_SIZE.MIDDLE)
  tip.style:SetColorByKey("gray")
end
