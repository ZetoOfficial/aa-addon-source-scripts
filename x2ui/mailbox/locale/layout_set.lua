local layoutSet = {
  default = {
    badgeFontSize = FONT_SIZE.MIDDLE
  },
  [MAILRU] = {
    badgeFontSize = FONT_SIZE.SMALL
  }
}
layoutSet[MAILRU] = layoutSet[KAKAONA]
function GetLayoutMailbox()
  return L_HELPER.Get(layoutSet)
end
