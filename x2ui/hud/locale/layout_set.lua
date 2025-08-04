local layoutSet = {
  default = {
    buildGuideTextWidth = 420,
    battleCloseString = GetUIText(INSTANT_GAME_TEXT, "battle_close")
  },
  [MAILRU] = {
    buildGuideTextWidth = 240,
    battleCloseString = GetUIText(COMMON_TEXT, "expedition_war_result")
  },
  [TENCENT] = {buildGuideTextWidth = 240}
}
layoutSet[GAMEON] = layoutSet[TENCENT]
function GetLayoutSetHud()
  return L_HELPER.Get(layoutSet)
end
