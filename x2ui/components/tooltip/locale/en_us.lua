if X2Util:GetGameProvider() == KAKAONA then
  tooltipLocale = {
    forclyUseLeftSection = true,
    skillSynergySection = {startOffsetY = 20},
    GradeString = function(evolveStr, grade)
      return string.format([[
%s
(~%s)]], evolveStr, grade)
    end
  }
  FORM_WIDGET_TOOPTIP = {SOCKET_ANCHOR_OFFSET = 2}
end
