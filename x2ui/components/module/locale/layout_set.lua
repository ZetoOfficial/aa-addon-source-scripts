local layoutPreset = {
  default = {headerTableInsetBetweenRowsDefault = 8},
  [GAMEON] = {headerTableInsetBetweenRowsDefault = 4},
  [MAILRU] = {headerTableInsetBetweenRowsDefault = 6}
}
function GetLayoutSetModule()
  return L_HELPER.Get(layoutPreset)
end
