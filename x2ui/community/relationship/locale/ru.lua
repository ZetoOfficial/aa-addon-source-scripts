if X2Util:GetGameProvider() == MAILRU then
  function relationshipLocale:GetLevelText()
    return GetUIText(AUCTION_TEXT, "level_range")
  end
end
