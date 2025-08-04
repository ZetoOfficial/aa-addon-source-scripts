if X2Util:GetGameProvider() == KAKAONA and X2Locale:GetLocale() == "zh_cn" then
  questLocale.notifier = {
    gridWidth = 260,
    titleDefaultWidth = 215,
    objectWidth = 215
  }
  questLocale.directing = {
    message = {
      lineSpace = 15,
      width = function(inputWidth)
        return inputWidth * 4602678819172646912
      end
    }
  }
  questLocale.guideTipHeight = 8
  questLocale.guideTipIcon = {
    coords = {
      8,
      3,
      3,
      3,
      3,
      3
    }
  }
end
