EVOLVING_GROUP_TYPE = {
  GROUP_INFO = 1,
  GROUP_NOT_HAS = 2,
  GROUP_HAS = 3
}
function CreateEnchantInfoFrame(id, parent)
  extent = WINDOW_ENCHANT.SOCKET_ENCHANT_TAB.SOCKET_INFO_FRAME.ITEM_ICON_EXTENT
  lineSpace = WINDOW_ENCHANT.SOCKET_ENCHANT_TAB.SOCKET_INFO_FRAME.ITEM_NAME.LINE_SPACE
  local widget = UIParent:CreateWidget("emptywidget", id, parent)
  widget:SetHeight(extent[2])
  local itemIcon = CreateIconButton("itemIcon", widget)
  itemIcon:SetExtent(extent[1], extent[2])
  itemIcon:AddAnchor("LEFT", widget, 0, 0)
  widget.itemIcon = itemIcon
  local itemName = widget:CreateChildWidget("textbox", "itemName", 0, true)
  itemName:SetHeight(FONT_SIZE.MIDDLE)
  itemName:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
  itemName:AddAnchor("LEFT", itemIcon, "RIGHT", 5, 0)
  itemName.style:SetAlign(ALIGN_TOP_LEFT)
  itemName:SetAutoResize(true)
  itemName:SetAutoWordwrap(true)
  local bg = widget:CreateDrawable(TEXTURE_PATH.TAB_LIST, "enchant_info_bg", "artwork")
  bg:SetTextureColor("default")
  bg:AddAnchor("TOPLEFT", widget, -40, 0)
  bg:AddAnchor("BOTTOMRIGHT", widget, 20, 0)
  bg:Show(false)
  widget.bg = bg
  function widget:ShowBg(isShow, color)
    bg:Show(isShow)
    if isShow then
      bg:SetTextureColor(color)
    end
  end
  local function ResetItemWidgetExtent(str)
    itemName:SetWidth(408)
    itemName:SetText(str)
    local width = itemName:GetLongestLineWidth() + 5
    if width <= itemName:GetWidth() then
      itemName:SetWidth(width)
      itemName:SetHeight(itemName:GetTextHeight())
    end
    widget:SetWidth(itemIcon:GetWidth() + itemName:GetWidth() + 7)
  end
  local function OnScaleAnimeEnd(obj)
    if obj.itemName == nil then
      return
    end
    ResetItemWidgetExtent(obj.itemName:GetText())
  end
  function widget:SetInfo(type, modifierStr)
    local itemInfo
    if type ~= nil then
      itemInfo = X2Item:GetItemInfoByType(type)
    end
    self.itemType = type
    self.itemIcon:Show(true)
    self.itemIcon:SetInfo(itemInfo)
    ResetItemWidgetExtent(modifierStr)
  end
  itemName:SetHandler("OnScaleAnimeEnd", OnScaleAnimeEnd)
  return widget
end
function CreateCurEnchantInfoFrame(id, parent)
  local curEnchantInfoFrame = parent:CreateChildWidget("emptywidget", id, 0, false)
  curEnchantInfoFrame:SetExtent(parent:GetWidth(), FORM_ENCHANT_WINDOW.UPPER_FRAME_HEIGHT)
  local bg = CreateContentBackground(curEnchantInfoFrame, "TYPE5", "brown")
  bg:AddAnchor("TOPLEFT", curEnchantInfoFrame, -10, 0)
  bg:AddAnchor("BOTTOMRIGHT", curEnchantInfoFrame, 10, 0)
  curEnchantInfoFrame.bg = bg
  local info = CreateEnchantInfoFrame("info", curEnchantInfoFrame)
  info.itemIcon:SetExtent(ICON_SIZE.APPELLAITON, ICON_SIZE.APPELLAITON)
  info:AddAnchor("CENTER", curEnchantInfoFrame, 0, 0)
  info.itemName.style:SetColorByKey("default")
  curEnchantInfoFrame.info = info
  return curEnchantInfoFrame
end
function CreateEnchantListFrame(id, parent)
  local enchantListFrame = parent:CreateChildWidget("emptywidget", id, 0, false)
  enchantListFrame:SetExtent(parent:GetWidth(), FORM_ENCHANT_WINDOW.BOTTOM_FRAME_HEIGHT)
  local bg = CreateContentBackground(enchantListFrame, "TYPE10", "brown")
  bg:AddAnchor("TOPLEFT", enchantListFrame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", enchantListFrame, 0, 0)
  return enchantListFrame
end
function SetTargetItemClickFunc(targetItemWidget)
  targetItemWidget:RegisterForClicks("RightButton")
  local SlotTargetItemLeftClickFunc = function(self)
    if X2Cursor:GetCursorPickedBagItemIndex() ~= 0 then
      X2ItemEnchant:SetTargetItemSlotFromPick()
    end
  end
  local SlotTargetItemRightClickFunc = function(self)
    X2ItemEnchant:ClearTargetItemSlot()
  end
  ButtonOnClickHandler(targetItemWidget, SlotTargetItemLeftClickFunc, SlotTargetItemRightClickFunc)
end
function SetEnchantItemClickFunc(enchantItemWidget)
  enchantItemWidget:RegisterForClicks("RightButton")
  local SlotEnchantItemLeftClickFunc = function(self)
    if X2Cursor:GetCursorPickedBagItemIndex() ~= 0 then
      X2ItemEnchant:SetEnchantItemSlotFromPick()
    end
  end
  local SlotEnchantItemRightClickFunc = function(self)
    X2ItemEnchant:ClearEnchantItemSlot()
  end
  ButtonOnClickHandler(enchantItemWidget, SlotEnchantItemLeftClickFunc, SlotEnchantItemRightClickFunc)
end
function CreateEnchantSlotLabel(parent, text)
  local label = parent:CreateChildWidget("label", "label", 0, true)
  label:SetAutoResize(true)
  label:SetHeight(FONT_SIZE.LARGE)
  label:SetText(text)
  label:AddAnchor("TOP", parent, "BOTTOM", 0, 5)
  label.style:SetFont(FONT_PATH.SUB, FONT_SIZE.LARGE)
  return label
end
function GetTargetItemGradeStr(forceViewNextGrade)
  local itemInfo = X2ItemEnchant:GetTargetItemInfo()
  if itemInfo == nil then
    return
  end
  if itemInfo.itemGrade == nil then
    return
  end
  local str = ""
  local color = F_COLOR.SetHexFormatToGradeColor(X2Item:GradeColor(itemInfo.itemGrade))
  local gradeStr = X2Item:GradeName(itemInfo.itemGrade)
  local enableGradeupCount = X2ItemEnchant:GetEvolvingEnableGradeupCount()
  if enableGradeupCount == 0 then
    local isMaxEvolvingGrade = gradeStr == itemInfo.maxEvolvingGrade and true or false
    if forceViewNextGrade and isMaxEvolvingGrade == false then
      enableGradeupCount = 1
    end
  end
  if enableGradeupCount > 0 then
    local nextGradeColor = F_COLOR.SetHexFormatToGradeColor(X2Item:GradeColor(itemInfo.itemGrade, enableGradeupCount))
    local naxtGradeStr = X2Item:GradeName(itemInfo.itemGrade, enableGradeupCount)
    str = GetUIText(COMMON_TEXT, "change_value", string.format("%s[%s]", color, gradeStr), string.format("%s[%s]", nextGradeColor, naxtGradeStr))
  else
    str = string.format("%s[%s]", color, gradeStr)
  end
  return str
end
function CreateItemEnchantDefaultSlot(id, parent, text, textColor)
  local slot = CreateIconButton(id, parent)
  slot:SetExtent(ICON_SIZE.SLAVE, ICON_SIZE.SLAVE)
  slot:SetVisibleIconBack(false)
  local label = CreateEnchantSlotLabel(slot, text)
  label.style:SetColorByKey(textColor)
  slot.slotLabel = label
  return slot
end
function CreateTargetSlot(parent, text, path, textureInfo)
  local slotTargetItem = CreateItemEnchantDefaultSlot("slotTargetItem", parent, text, "default")
  local bg
  if path == nil and textureInfo == nil then
    bg = parent:CreateDrawable(TEXTURE_PATH.ENCHANT_TARGET, "socket_item", "background")
  else
    bg = parent:CreateDrawable(path, textureInfo, "background")
  end
  bg:AddAnchor("CENTER", slotTargetItem, -8, -5)
  slotTargetItem.bg = bg
  return slotTargetItem
end
function CreateEnchantTabTitle(parent, text)
  local tabTitleBg = parent:CreateDrawable(TEXTURE_PATH.DEFAULT, "enchant_title_bg", "background")
  tabTitleBg:AddAnchor("TOPLEFT", parent, 0, 0)
  local tabTitle = parent:CreateChildWidget("label", "tabTitle", 0, true)
  tabTitle:AddAnchor("LEFT", tabTitleBg, 20, 0)
  tabTitle:SetText(text)
  tabTitle:SetAutoResize(true)
  tabTitle:SetExtent(100, FONT_SIZE.MIDDLE)
  tabTitle.style:SetAlign(ALIGN_LEFT)
  tabTitle.style:SetColorByKey("default")
end
function CreateSocketUpgradeSlot(parent, index)
  local extent = WINDOW_ENCHANT.SOCKET_ENCHANT_TAB.SOCKET_INFO_FRAME.ITEM_ICON_EXTENT
  local widget = parent
  local itemIcon = CreateIconButton("itemIcon", widget)
  itemIcon:SetExtent(extent[1], extent[2])
  itemIcon:AddAnchor("LEFT", widget, 0, 0)
  widget.itemIcon = itemIcon
  local itemName = widget:CreateChildWidget("textbox", "itemName", 0, true)
  itemName:SetExtent(282, 35)
  itemName:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
  itemName:AddAnchor("LEFT", itemIcon, "RIGHT", 5, 0)
  itemName.style:SetAlign(ALIGN_LEFT)
  itemName:SetAutoResize(true)
  widget.itemName = itemName
  local itemResultIcon = CreateIconButton("itemResultIcon", widget)
  itemResultIcon:SetExtent(extent[1], extent[2])
  itemResultIcon:AddAnchor("RIGHT", widget, -30, 0)
  widget.itemResultIcon = itemResultIcon
  local resultArrow = itemResultIcon:CreateDrawable(TEXTURE_PATH.HUD, "single_arrow", "artwork")
  resultArrow:AddAnchor("RIGHT", itemResultIcon, "LEFT", -9, 0)
  resultArrow:SetTextureColor("default_brown")
  widget.resultArrow = resultArrow
  local resultCheck = widget:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_v", "overlay")
  resultCheck:AddAnchor("LEFT", itemName, "RIGHT", 60, 0)
  resultCheck:SetTextureColor("green")
  widget.resultCheck = resultCheck
  local resultMiss = widget:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_x", "overlay")
  resultMiss:AddAnchor("LEFT", itemName, "RIGHT", 60, 0)
  resultMiss:SetTextureColor("red")
  widget.resultMiss = resultMiss
  return widget
end
