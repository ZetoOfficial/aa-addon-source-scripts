if X2Util:GetGameProvider() == KAKAONA and X2Locale:GetLocale() == "zh_cn" then
  userTrialLocale.TrialType = {
    text = {
      locale.reportBadUser.reportTypeBot,
      locale.reportBadUser.reportTypeMail,
      locale.reportBadUser.reportTypeChat,
      locale.reportBadUser.reportTypeEtc
    },
    key = {
      1,
      2,
      3,
      4
    }
  }
end
