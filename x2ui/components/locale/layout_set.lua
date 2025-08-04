local layoutSet = {
  default = {
    aaCashColor = "cash_brown",
    periodBadgeFontSize = FONT_SIZE.MIDDLE,
    expeditionExpelText = GetUIText(EXPEDITION_TEXT, "expel"),
    showReportBadUserMenu = true
  },
  [MAILRU] = {
    aaCashColor = "violet",
    periodBadgeFontSize = FONT_SIZE.SMALL,
    expeditionExpelText = GetUIText(EXPEDITION_TEXT, "kick"),
    showReportBadUserMenu = true
  },
  [TENCENT] = {
    aaCashColor = "violet",
    periodBadgeFontSize = FONT_SIZE.MIDDLE,
    expeditionExpelText = GetUIText(EXPEDITION_TEXT, "expel"),
    showReportBadUserMenu = true
  },
  [KAKAONA] = {
    aaCashColor = "cash_brown",
    periodBadgeFontSize = FONT_SIZE.MIDDLE,
    expeditionExpelText = GetUIText(EXPEDITION_TEXT, "expel"),
    showReportBadUserMenu = false
  }
}
layoutSet[XLGAMES_TH] = layoutSet[KAKAONA]
function GetLayoutSetComponents()
  return L_HELPER.Get(layoutSet)
end
