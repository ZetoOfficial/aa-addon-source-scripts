local layoutSet = {
  default = {factionRelationDiaglogLeftWidthPreset = "middle"},
  [KAKAONA] = {factionRelationDiaglogLeftWidthPreset = "large"}
}
layoutSet[XLGAMES_TH] = layoutSet[KAKAONA]
layoutSet[MAILRU] = layoutSet[KAKAONA]
function GetLayoutSetCommunity()
  return L_HELPER.Get(layoutSet)
end
