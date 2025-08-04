if X2Util:GetGameProvider() == KAKAONA then
  premiumServiceLocale.warringMsg = false
  function premiumServiceLocale.GetDateToPremiumServiceFormat(df)
    local output = F_TEXT.SetColonFormat(X2Locale:LocalizeUiText(COMMON_TEXT, "period_ended"), string.format("%s:%s %s-%s-%s", tostring(df.hour), tostring(df.minute), tostring(df.day), tostring(df.month), tostring(df.year)))
    return output
  end
end
