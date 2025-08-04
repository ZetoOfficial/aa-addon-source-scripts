if optionLocale == nil then
  optionLocale = {}
end
function optionLocale:CreatTitleWidget(parent)
  local label = W_CTRL.CreateLabel("titleLabel", parent)
  return label
end
function optionLocale:CreateCheckButton(parent, controlArgTable, leftInset)
  local initData = {
    textData = {
      fixedWidth = parent:GetWidth() - leftInset * 2,
      text = controlArgTable.str,
      color = controlArgTable.color
    }
  }
  local checkButton = CreateCheckButton("checkBox", parent, initData)
  return checkButton
end
function optionLocale:SetTitleExtent(controlType, titleWidget, width, leftInset)
  titleWidget:SetExtent(170, 13)
end
optionLocale.useForceAttackKey = true
optionLocale.useIgnoreChatFilter = true
optionLocale.useWebWiki = true
ENUM_SCREEN_MODE = {
  WINDOW = 0,
  FULL_SCREEN = 1,
  FULL_SCREEN_WINDOW = 2
}
optionLocale.screenMode = {
  controlStr = {
    layout = {},
    data = {
      {
        text = GetUIText(OPTION_TEXT, "option_full_screen_mode"),
        value = ENUM_SCREEN_MODE.FULL_SCREEN
      },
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
