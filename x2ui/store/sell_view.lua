function SetViewOfStoreSellFrame(window)
  local sellList = SetViewOfStoreItemSetSlot(window, STORE_MAX_DEFAULT_ITEM_COLUMN, STORE_MAX_SELL_ROW)
  window.sellList = sellList
  local drainButton = window:CreateChildWidget("button", "drainButton", 0, true)
  drainButton:Show(true)
  drainButton:AddAnchor("TOPRIGHT", sellList[12], "BOTTOMRIGHT", 0, 3)
  ApplyButtonSkin(drainButton, BUTTON_BASIC.REMOVE)
  drainButton:SetSounds("store_drain")
end
