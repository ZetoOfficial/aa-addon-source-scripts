if tooltipLocale == nil then
  tooltipLocale = {}
end
tooltipLocale = {
  forclyUseLeftSection = false,
  skillSynergySection = {startOffsetY = 20},
  GradeString = function(evolveStr, grade)
    return string.format("%s(~%s)", evolveStr, grade)
  end
}
