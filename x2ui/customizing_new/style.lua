CUSTOM_SCROLL_WND = {
  TOP = {
    drawableType = "drawable",
    path = TEXTURE_PATH.DEFAULT_NEW,
    coordsKey = "scroll_top"
  },
  BOTTOM = {
    drawableType = "drawable",
    path = TEXTURE_PATH.DEFAULT_NEW,
    coordsKey = "scroll_bottom"
  },
  THUMB = {
    drawableType = "ninePart",
    path = TEXTURE_PATH.DEFAULT_NEW,
    coordsKey = "scroll_btn"
  }
}
CUSTOM_SLIDER_WND = {
  THUMB = {
    drawableType = "drawable",
    path = TEXTURE_PATH.DEFAULT_NEW,
    coordsKey = "control_btn"
  }
}
CUSTOMIZING_BUTTON_SKIN = {
  RESET = {
    drawableType = "drawable",
    path = TEXTURE_PATH.CUSTOMIZING,
    coordsKey = "reset"
  }
}
CUSTOMIZING_MENU_SKIN = {
  MENU_BUTTON = {
    drawableType = "drawable",
    path = TEXTURE_PATH.CUSTOMIZING,
    coordsKey = "menu_over",
    useSameTexture = true,
    drawableColorKey = {
      normal = "unvisible",
      over = "visible",
      click = "visible",
      disable = "visible"
    },
    fontColorKey = "customizing",
    fontSize = FONT_SIZE.XLARGE,
    fontPath = FONT_PATH.SUB,
    fontInset = {
      left = 65,
      top = -3,
      right = 0,
      bottom = 0
    },
    fontAlign = ALIGN_LEFT
  },
  NOT_BUTTON = {
    drawableType = "drawable",
    path = TEXTURE_PATH.CUSTOMIZING,
    coordsKey = "menu_over",
    useSameTexture = true,
    drawableColorKey = {
      normal = "unvisible",
      over = "unvisible",
      click = "unvisible",
      disable = "unvisible"
    },
    fontColorKey = "light_gray",
    useSameColor = true,
    fontSize = FONT_SIZE.XLARGE,
    fontPath = FONT_PATH.SUB,
    fontInset = {
      left = 65,
      top = -3,
      right = 0,
      bottom = 0
    },
    fontAlign = ALIGN_LEFT
  }
}
