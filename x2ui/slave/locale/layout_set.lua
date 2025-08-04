local layoutSet = {
  default = {
    WND_WIDTH = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_300),
    WIDTH_RATIO = {TITLE = 4602318531202457272, VALUE = 4602858963157741732}
  },
  [KAKAONA] = {
    WND_WIDTH = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450)
  },
  [GAMEON] = {
    WND_WIDTH = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450),
    WIDTH_RATIO = {TITLE = 4600336947366414254, VALUE = 4603849755075763241}
  }
}
layoutSet[MAILRU] = layoutSet[KAKAONA]
layoutSet[XLGAMES_TH] = layoutSet[KAKAONA]
function GetLayoutSetSlave()
  return L_HELPER.Get(layoutSet)
end
