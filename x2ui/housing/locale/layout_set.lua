local layoutSet = {
  default = {
    commonMaterialInfoLeftPresetWidth = "small",
    rebuildWndWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680),
    maintainWndLeftPresetWidth = "small",
    buyHouseWndLeftPresetWidth = "middle"
  },
  [KAKAONA] = {
    commonMaterialInfoLeftPresetWidth = "middle",
    rebuildWndWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900),
    maintainWndLeftPresetWidth = "middle",
    buyHouseWndLeftPresetWidth = "large"
  },
  [MAILRU] = {
    commonMaterialInfoLeftPresetWidth = "middle",
    rebuildWndWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900),
    maintainWndLeftPresetWidth = "middle"
  },
  [XLGAMES_TH] = {
    rebuildWndWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900),
    maintainWndLeftPresetWidth = "middle"
  }
}
function GetLayoutSetMaterial()
  return L_HELPER.Get(layoutSet)
end
