local layoutSet = {
  default = {
    windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680),
    APage = {
      titleFontSize = FONT_SIZE.XXLARGE,
      descFontSzie = FONT_SIZE.MIDDLE,
      equipmentTitleOffset = 35
    },
    BPage = {
      titleFontSize = FONT_SIZE.XXLARGE,
      descFontSzie = FONT_SIZE.MIDDLE
    },
    DetailPage = {rightSectionWidth = 307, showNoStepWarning = true}
  },
  [KAKAONA] = {
    windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800),
    APage = {
      titleFontSize = FONT_SIZE.XLARGE,
      descFontSzie = FONT_SIZE.SMALL,
      equipmentTitleOffset = 10
    },
    BPage = {
      titleFontSize = FONT_SIZE.XLARGE,
      descFontSzie = FONT_SIZE.SMALL
    },
    DetailPage = {rightSectionWidth = 358, showNoStepWarning = true}
  },
  [GAMEON] = {
    windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800),
    APage = {
      titleFontSize = FONT_SIZE.XLARGE,
      descFontSzie = FONT_SIZE.SMALL,
      equipmentTitleOffset = 10
    },
    BPage = {
      titleFontSize = FONT_SIZE.XLARGE,
      descFontSzie = FONT_SIZE.SMALL
    },
    DetailPage = {rightSectionWidth = 358, showNoStepWarning = true}
  },
  [MAILRU] = {
    windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800),
    APage = {
      titleFontSize = FONT_SIZE.XLARGE,
      descFontSzie = FONT_SIZE.SMALL,
      equipmentTitleOffset = 10
    },
    BPage = {
      titleFontSize = FONT_SIZE.XLARGE,
      descFontSzie = FONT_SIZE.SMALL
    },
    DetailPage = {rightSectionWidth = 358, showNoStepWarning = false}
  },
  [XLGAMES_TH] = {
    windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800),
    APage = {
      titleFontSize = FONT_SIZE.XLARGE,
      descFontSzie = FONT_SIZE.SMALL,
      equipmentTitleOffset = 10
    },
    BPage = {
      titleFontSize = FONT_SIZE.XLARGE,
      descFontSzie = FONT_SIZE.SMALL
    },
    DetailPage = {rightSectionWidth = 358, showNoStepWarning = true}
  }
}
function GetLayoutSetCrafting()
  return L_HELPER.Get(layoutSet)
end
