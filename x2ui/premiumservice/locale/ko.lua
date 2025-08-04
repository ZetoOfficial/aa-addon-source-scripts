if premiumServiceLocale == nil then
  premiumServiceLocale = {}
end
premiumServiceLocale.warringMsg = true
function premiumServiceLocale.GetDateToPremiumServiceFormat(df)
  local output = F_TEXT.SetColonFormat(X2Locale:LocalizeUiText(COMMON_TEXT, "period_ended"), string.format("%s-%s-%s %s:%s", tostring(df.year), tostring(df.month), tostring(df.day), tostring(df.hour), tostring(df.minute)))
  return output
end
