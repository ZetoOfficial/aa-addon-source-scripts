function SetViewOfGemEnchantWindow(tabWindow)
  local coords, inset, extent, anchor, color, text, height, fontPath, fontSize, fontColor, width, tooltip
  local commonWidth = tabWindow:GetWidth()
  CreateEnchantTabTitle(tabWindow, GetUIText(COMMON_TEXT, "gem_enchant"))
  local deco = tabWindow:CreateDrawable(TEXTURE_PATH.GEM_ENCHANT, "effect", "background")
  deco:AddAnchor("TOP", tabWindow, 0, 40)
  local slotTargetItem = CreateTargetSlot(tabWindow, GetUIText(COMMON_TEXT, "gem_enchant_equipment"))
  slotTargetItem:AddAnchor("RIGHT", deco, "LEFT", 47, 10)
  local slotEnchantItem = CreateItemEnchantDefaultSlot("slotEnchantItem", tabWindow, GetCommonText("gem_enchant_item"), "gray_pink")
  slotEnchantItem:AddAnchor("LEFT", deco, "RIGHT", -47, 10)
  slotEnchantItem.tooltip = GetUIText(COMMON_TEXT, "enchant_gem_item_tooltip", F_COLOR.GetColor("soft_yellow", true))
  tabWindow.slotEnchantItem = slotEnchantItem
  local bg = tabWindow:CreateDrawable(TEXTURE_PATH.GEM_ENCHANT, "socket_pink", "background")
  bg:AddAnchor("CENTER", slotEnchantItem, -9, -5)
  slotEnchantItem.bg = bg
  anchor = WINDOW_ENCHANT.GEM_ENCHANT_TAB.CUR_ENCHAT_INFO.ANCHOR
  local contentWidth = tabWindow:GetWidth()
  local enchantInfoFrame = W_MODULE:Create("enchantInfoFrame", tabWindow, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "gem_enchant_effect")
    }
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = contentWidth
  })
  enchantInfoFrame:AddAnchor("TOP", tabWindow, anchor[1], anchor[2])
  tabWindow.enchantInfoFrame = enchantInfoFrame
  local curEnchantInfoFrame = W_MODULE:Create("curEnchantInfoFrame", tabWindow, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "equiped_gem_enchant_effect")
    }
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = contentWidth
  })
  curEnchantInfoFrame:AddAnchor("TOPLEFT", enchantInfoFrame, "BOTTOMLEFT", 0, 3)
  tabWindow.curEnchantInfoFrame = curEnchantInfoFrame
  local warningText = W_MODULE:Create("warningText", tabWindow, W_MODULE.TYPES.TEXTBOX)
  warningText:AddAnchor("BOTTOM", tabWindow, 0, -75)
  function tabWindow:SetWarningText(text)
    warningText:SetData({
      [W_MODULE.ATTRIBUTE.TEXT] = text,
      type = "warning"
    })
  end
end
