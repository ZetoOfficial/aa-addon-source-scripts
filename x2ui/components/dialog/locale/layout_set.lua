local dialogLayoutPreset = {
  default = {
    leftWidthPresetExpeditionSummon = "small",
    leftWidthPresetTeamsummon = "small",
    leftWidthPresetMobilizationOrder = "middle",
    leftWidthPresetInstantGameInvitation = "middle",
    leftWidthPresetInstantGameInvitationWaiting = "middle",
    raidAppliciantAccept = "middle",
    actabilityExpandWidth = false,
    indunEntranceUseExpand = false,
    priestRecoverExpUseExpand = false,
    rerollEvolvingUseExpand = true,
    expeiditonSummonUseExpand = false,
    raidJoin = "middle"
  },
  [PLAYWITH] = {rerollEvolvingUseExpand = false},
  [KAKAONA] = {
    leftWidthPresetExpeditionSummon = "middle",
    leftWidthPresetTeamsummon = "middle",
    leftWidthPresetMobilizationOrder = "large",
    leftWidthPresetInstantGameInvitation = "large",
    leftWidthPresetInstantGameInvitationWaiting = "large",
    raidAppliciantAccept = "large",
    actabilityExpandWidth = true,
    indunEntranceUseExpand = true,
    priestRecoverExpUseExpand = true,
    expeiditonSummonUseExpand = true,
    raidJoin = "large"
  },
  [GAMEON] = {rerollEvolvingUseExpand = false},
  [MAILRU] = {
    leftWidthPresetExpeditionSummon = "middle",
    leftWidthPresetTeamsummon = "middle",
    raidAppliciantAccept = "large",
    actabilityExpandWidth = true,
    indunEntranceUseExpand = true,
    priestRecoverExpUseExpand = true,
    expeiditonSummonUseExpand = true,
    raidJoin = "large"
  },
  [XLGAMES_TH] = {
    leftWidthPresetExpeditionSummon = "middle",
    leftWidthPresetTeamsummon = "middle",
    leftWidthPresetMobilizationOrder = "large",
    leftWidthPresetInstantGameInvitation = "large",
    raidAppliciantAccept = "large",
    actabilityExpandWidth = true,
    indunEntranceUseExpand = true,
    priestRecoverExpUseExpand = true,
    expeiditonSummonUseExpand = true,
    raidJoin = "large"
  }
}
function GetLayoutSetDialogTask()
  return L_HELPER.Get(dialogLayoutPreset)
end
