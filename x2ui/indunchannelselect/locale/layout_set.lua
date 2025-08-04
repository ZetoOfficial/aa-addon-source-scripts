local layoutSet = {
  default = {
    badgeFontSize = FONT_SIZE.MIDDLE
  },
  [MAILRU] = {
    badgeFontSize = FONT_SIZE.SMALL
  }
}
layoutSet[MAILRU] = layoutSet[KAKAONA]
function GetLayoutIndunChannelSelect()
  return L_HELPER.Get(layoutSet)
end
