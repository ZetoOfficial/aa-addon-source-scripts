if connectLocale == nil then
  connectLocale = {}
end
connectLocale.loginHide = X2World:IsUsingAutoLogin()
connectLocale.gameRatingShow = true
connectLocale.gameHealthNoticeShow = false
connectLocale.showWorldTipLabel = true
connectLocale.serverIconShow = {
  [WT_NEW] = true,
  [WT_COMBAT] = true,
  [WT_LEGACY] = false,
  [WT_INTEGRATION] = true,
  [WT_REMASTER] = false,
  [WT_RECOMMEND] = false,
  [WT_RESTRICT_AGE] = true
}
connectLocale.integrationNoticeWidth = 60
connectLocale.serverColumn = {
  225,
  135,
  135,
  135
}
connectLocale.serverInfoExtent = {w = 672, h = 115}
connectLocale.serverInfoAnchor = {x = 0, y = 30}
