if X2Util:GetGameProvider() == PLAYWITH then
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
      7,
      1,
      1,
      1,
      1,
      1
    }
  }
end
