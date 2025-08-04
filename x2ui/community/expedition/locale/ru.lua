if X2Util:GetGameProvider() == MAILRU then
  expeditionLocale.useBarracks = false
  expeditionLocale.texts = {
    accept = GetUIText(NATION_TEXT, "join_approval"),
    reject = GetUIText(NATION_TEXT, "join_rejected"),
    recruitComboBox = {
      GetCommonText("register_day"),
      GetCommonText("number_of_people"),
      GetUIText(AUCTION_TEXT, "level"),
      GetUIText(AUCTION_TEXT, "name")
    }
  }
end
