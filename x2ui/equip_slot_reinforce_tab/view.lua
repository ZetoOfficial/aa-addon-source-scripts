function SetViewOfEquipSlotReinforceTabWindow(id, parent)
  local MAX_SET_EFFECT_COUNT = 3
  local MAX_LEVEL_EFFECT_COUNT = 21
  local window = CreateWindow(id, parent, "equip_slot_reinforce_tab")
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430), 720)
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  window:SetTitle(GetUIText(COMMON_TEXT, "equip_slot_reinforce_window_title"))
  local contentWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local tab = W_TAB.CreateTab("tab", window, "uthstin_page_tab")
  tab:RemoveAllAnchors()
  tab:SetExtent(contentWidth, 340)
  tab:AddTabs({
    "1",
    "2",
    "3",
    "4",
    "5",
    "6"
  })
  window:RegisterStack(tab, 10)
  window.tab = tab
  local expandBtn = window:CreateChildWidget("button", "expandBtn", 0, true)
  expandBtn:SetText("+")
  ApplyButtonSkin(expandBtn, BUTTON_BASIC.TAB_UNSELECT)
  expandBtn:SetExtent(27, 25)
  local OnEnterButtonExpand = function(self)
    SetTooltip(GetCommonText("expand_slot_count"), self)
  end
  expandBtn:SetHandler("OnEnter", OnEnterButtonExpand)
  local function OnClickExpandPage()
    ShowEquipSlotReinforceExpandDialog(window:GetId())
  end
  expandBtn:SetHandler("OnClick", OnClickExpandPage)
  local equipSlotReinforcePageCheck = F_TEXTURE.CreateCheckIcon(tab)
  equipSlotReinforcePageCheck:AddAnchor("TOPRIGHT", tab.selectedButton[6], 0, 0)
  tab.equipSlotReinforcePageCheck = equipSlotReinforcePageCheck
  local previewText = window:CreateChildWidget("label", "previewText", 0, true)
  previewText:SetHeight(FONT_SIZE.MIDDLE)
  previewText:SetAutoResize(true)
  previewText:AddAnchor("TOPRIGHT", tab, 0, -10)
  previewText.style:SetColorByKey("blue")
  previewText:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "bless_uthstin_preview"))
  local headerTable = W_MODULE:Create("headerTable", tab, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "extra_large"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = contentWidth
  })
  tab:RegisterStack(0, headerTable)
  headerTable:AddRow("totalReinforceLevel", {
    title = {
      string = GetUIText(COMMON_TEXT, "equip_slot_reinforce_all_level")
    },
    value = {string = ""}
  })
  local effectSetHeaderTable = W_MODULE:Create("effectSetHeaderTable", tab, W_MODULE.TYPES.HEADER_TABLE_C, {
    title = GetUIText(TOOLTIP_TEXT, "set")
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = contentWidth,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4606732058837280358
  })
  tab:RegisterStack(0, effectSetHeaderTable)
  for i = 1, MAX_SET_EFFECT_COUNT do
    effectSetHeaderTable:AddRow(string.format("set_%d", i), {
      title = {string = ""},
      value = {string = ""}
    })
  end
  function tab:UpdateSetEffect(id, text)
    effectSetHeaderTable:UpdateRow(string.format("set_%d", id), {
      title = {string = text}
    })
  end
  local levelEffectHeaderTable = W_MODULE:Create("levelEffectHeaderTable", tab, W_MODULE.TYPES.HEADER_TABLE_B, {
    title = GetUIText(COMMON_TEXT, "special"),
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "extra_large"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = contentWidth,
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.CONTENT_HEIGHT] = 250
  })
  tab:RegisterStack(0, levelEffectHeaderTable)
  for i = 1, MAX_LEVEL_EFFECT_COUNT do
    levelEffectHeaderTable:AddRow(string.format("stat_%d", i), {
      title = {string = ""},
      value = {string = ""}
    })
  end
  function tab:UpdateLevelEffect(id, name, text, show)
    local key = string.format("stat_%d", id)
    levelEffectHeaderTable:UpdateRow(key, {
      title = {string = name},
      value = {string = text}
    })
    levelEffectHeaderTable:ShowRow(key, show, show)
  end
  function tab:Update()
    local pageIndex = self:GetSelectedTab()
    headerTable:UpdateRow("totalReinforceLevel", {
      value = {
        string = F_TEXT.GetEquipReinforceLevelString(X2EquipSlotReinforce:GetTotalReinforceLevel(pageIndex))
      }
    })
    local data
    if X2Player:GetFeatureSet().equipSlotBundleEffect == true then
      data = X2EquipSlotReinforce:GetAppliedAllBundleEffect(pageIndex)
    else
      data = X2EquipSlotReinforce:GetAppliedAllSetEffect(pageIndex)
    end
    for i = 1, MAX_SET_EFFECT_COUNT do
      local text = data[i]
      if text == nil then
        text = ""
      end
      self:UpdateSetEffect(i, text)
    end
    data = X2EquipSlotReinforce:GetAppliedAllLevelEffect(pageIndex)
    for i = 1, MAX_LEVEL_EFFECT_COUNT do
      local info = data[i]
      local title = ""
      local text = ""
      local show = info ~= nil
      if info ~= nil then
        title = tostring(locale.attribute(info.attributeType))
        text = tostring(GetModifierCalcValue(info.attributeType, info.value))
      end
      self:UpdateLevelEffect(i, title, text, show)
    end
  end
  function window:UpdateTab(selectedTabIdx, activateTabIdx)
    equipSlotReinforcePageCheck:RemoveAllAnchors()
    equipSlotReinforcePageCheck:AddAnchor("BOTTOMRIGHT", tab.selectedButton[activateTabIdx], "TOPRIGHT", 0, 13)
    previewText:Show(selectedTabIdx ~= activateTabIdx)
  end
  tab:ApplyAutoHeightByStack()
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("activate", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("bless_uthstin_activation"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    tooltip = GetCommonText("bless_uthstin_button_tooltip_activate")
  })
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  return window
end
