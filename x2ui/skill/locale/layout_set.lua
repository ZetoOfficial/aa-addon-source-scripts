local layoutSet = {
  default = {
    actabilityGradeInfoWndWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680),
    actabilityGradeInfoWndColumnWidth = {
      130,
      130,
      125,
      125,
      110
    },
    actabilityGradeInfoWndColumnFontSize = FONT_SIZE.LARGE
  },
  [MAILRU] = {
    actabilityGradeInfoWndWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800),
    actabilityGradeInfoWndColumnWidth = {
      150,
      140,
      160,
      165,
      125
    },
    actabilityGradeInfoWndColumnFontSize = FONT_SIZE.MIDDLE
  },
  [KAKAONA] = {
    actabilityGradeInfoWndWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800),
    actabilityGradeInfoWndColumnWidth = {
      175,
      140,
      150,
      150,
      125
    },
    actabilityGradeInfoWndColumnFontSize = FONT_SIZE.MIDDLE
  }
}
function GetLayoutSetSkill()
  return L_HELPER.Get(layoutSet)
end
layoutSet[XLGAMES_TH] = deepcopy(layoutSet[KAKAONA])
layoutSet[XLGAMES_TH].actabilityGradeInfoWndColumnWidth = {
  165,
  130,
  155,
  155,
  135
}
