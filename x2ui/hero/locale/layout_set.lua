local layoutSet = {
  default = {questRewardLeftPresetWidth = "middle"},
  [KAKAONA] = {questRewardLeftPresetWidth = "large"}
}
layoutSet[KAKAONA] = layoutSet[MAILRU]
layoutSet[KAKAONA] = layoutSet[XLGAMES_TH]
function GetLayoutSetHero()
  return L_HELPER.Get(layoutSet)
end
