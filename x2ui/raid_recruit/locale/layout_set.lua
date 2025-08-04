local layoutSet = {
  default = {
    raidJoiningDialogLeftPresetWidth = "small",
    recruitmentOfRaidDialogLeftPresetWidth = "small",
    textBadgeFontSize = FONT_SIZE.MIDDLE,
    raidManageApplicantColumnFontSize = FONT_SIZE.LARGE
  },
  [MAILRU] = {
    raidJoiningDialogLeftPresetWidth = "middle",
    recruitmentOfRaidDialogLeftPresetWidth = "middle",
    textBadgeFontSize = FONT_SIZE.SMALL
  },
  [KAKAONA] = {
    raidJoiningDialogLeftPresetWidth = "small",
    recruitmentOfRaidDialogLeftPresetWidth = "middle",
    textBadgeFontSize = FONT_SIZE.SMALL,
    raidManageApplicantColumnFontSize = FONT_SIZE.MIDDLE
  }
}
layoutSet[XLGAMES_TH] = layoutSet[KAKAONA]
function GetLayoutSetRaidRecruiment()
  return L_HELPER.Get(layoutSet)
end
