if X2Util:GetGameProvider() == MAILRU then
  questLocale.notifier = {
    gridWidth = 390,
    titleDefaultWidth = 345,
    objectWidth = 340
  }
  questLocale.directing = {
    message = {
      lineSpace = 2,
      width = function(inputWidth)
        return inputWidth * 4604029899060858061
      end
    }
  }
  questLocale.guideTipHeight = 5
  questLocale.guideTipIcon = {
    coords = {
      5,
      0,
      0,
      -2,
      -1,
      -1
    }
  }
  questLocale.questSelectButtonWidth = 966
  function questLocale:GetLeaderShipPointText()
    return GetUIText(COMMON_TEXT, "accumulated_leadership_point")
  end
  function questLocale:GetActabilityText(actAbilityName, actAbilityStr)
    return string.format("%s %s", actAbilityStr, actAbilityName)
  end
end
