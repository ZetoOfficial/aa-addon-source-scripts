if X2Util:GetGameProvider() == GAMEON then
  tooltipLocale = {
    forclyUseLeftSection = true,
    skillSynergySection = {startOffsetY = 28},
    GradeString = function(evolveStr, grade)
      return string.format("%s(~%s)", evolveStr, grade)
    end
  }
  FORM_WIDGET_TOOPTIP = {SOCKET_ANCHOR_OFFSET = 3}
end
