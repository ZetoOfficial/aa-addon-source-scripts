local layoutSet = {
  default = {
    recruitTablePreset = "small",
    textBadgeFontSize = FONT_SIZE.MIDDLE
  },
  [KAKAONA] = {
    recruitTablePreset = "middle",
    textBadgeFontSize = FONT_SIZE.SMALL
  },
  [XLGAMES_TH] = {
    recruitTablePreset = "middle",
    textBadgeFontSize = FONT_SIZE.MIDDLE
  }
}
layoutSet[XLGAMES_TH] = layoutSet[KAKAONA]
layoutSet[MAILRU] = layoutSet[KAKAONA]
function GetLayoutSetExpedition()
  return L_HELPER.Get(layoutSet)
end
