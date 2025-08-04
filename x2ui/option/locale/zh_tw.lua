if X2Util:GetGameProvider() == PLAYWITH then
  optionLocale.useForceAttackKey = false
  optionLocale.useIgnoreChatFilter = false
  optionLocale.useWebWiki = false
  optionLocale.screenMode = {
    controlStr = {
      layout = {},
      data = {
        {
          text = GetUIText(OPTION_TEXT, "option_window_mode"),
          value = ENUM_SCREEN_MODE.WINDOW
        },
        {
          text = GetUIText(OPTION_TEXT, "option_full_screen_window_mode"),
          value = ENUM_SCREEN_MODE.FULL_SCREEN_WINDOW
        }
      }
    }
  }
end
