if userTrialLocale == nil then
  userTrialLocale = {}
end
userTrialLocale.botRecords = {
  windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680),
  listCtrlWidth = 435,
  columnWidth = {
    125,
    175,
    135
  }
}
userTrialLocale.TrialType = {
  text = {
    locale.reportBadUser.reportTypeBot,
    locale.reportBadUser.reportTypeAbusing,
    locale.reportBadUser.reportTypeBadCharacterName,
    locale.reportBadUser.reportTypeExpeditionName,
    locale.reportBadUser.reportTypeEtc
  },
  key = {
    1,
    5,
    6,
    7,
    4
  }
}
