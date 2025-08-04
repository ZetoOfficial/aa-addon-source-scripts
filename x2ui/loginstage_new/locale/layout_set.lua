local layoutSet = {
  default = {maxcharactercount = 4},
  [MAILRU] = {maxcharactercount = 4},
  [KAKAONA] = {maxcharactercount = 4},
  [GAMEON] = {maxcharactercount = 4}
}
layoutSet[XLGAMES_TH] = layoutSet[GAMEON]
layoutSet[TENCENT] = layoutSet[GAMEON]
layoutSet[PLAYWITH] = layoutSet[GAMEON]
function GetLayoutSetMaxCharacterCount()
  return L_HELPER.Get(layoutSet)
end
