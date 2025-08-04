local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local softYellowHexColor = F_COLOR.GetColor("soft_yellow", true)
FORM_ENCHANT_WINDOW = {
  GUIDE_ICON_ANCHOR = {0, 5},
  UPPER_FRAME_HEIGHT = 55,
  BOTTOM_FRAME_HEIGHT = 325
}
WINDOW_ENCHANT = {
  GRADE_ENCHANT_TAB = {
    SLOT_SUPPORT_ITEM = {
      ANCHOR = {-10, -50},
      EXTENT = {
        ICON_SIZE.SLAVE,
        ICON_SIZE.SLAVE
      },
      TOOLTIP = X2Locale:LocalizeUiText(COMMON_TEXT, "grade_enchant_support_item_tooltip", softYellowHexColor)
    },
    FAIL_POSSIBILITY = {
      ANCHOR = {11, 11},
      EXTENT = {210, 11},
      TEXT = X2Locale:LocalizeUiText(COMMON_TEXT, "when_fail"),
      ICON_ANCHOR = {13, 0},
      DESTROY_TEXT = {
        ANCHOR = {9, 12},
        EXTENT = {160, 17},
        TEXT = X2Locale:LocalizeUiText(COMMON_TEXT, "grade_enchant_destroy_possibility")
      },
      DOWNGRADE_TEXT = {
        ANCHOR = {0, 21},
        EXTENT = {160, 17},
        TEXT = X2Locale:LocalizeUiText(COMMON_TEXT, "grade_enchant_downgrade_possibility")
      },
      DISABLE_TEXT = {
        ANCHOR = {0, 21},
        EXTENT = {160, 17},
        TEXT = X2Locale:LocalizeUiText(COMMON_TEXT, "grade_enchant_disable_possibility")
      }
    },
    BOTTOM_BUTTON_STR = {
      LEFT = X2Locale:LocalizeUiText(MSG_BOX_BTN_TEXT, "inlay"),
      RIGHT = locale.common.cancel
    }
  },
  SOCKET_SUB_TAB_INDEX = {
    INSTALL = 1,
    REMOVE = 2,
    EXTRACT = 3,
    UPGRADE = 4
  },
  SOCKET_ENCHANT_TAB = {
    SOCKET_ITEM = {
      TARGET_TEXT = GetCommonText("socket_enchant_equipment"),
      ENCHANT_TEXT = GetCommonText("socket_enchant_socket_item"),
      TOOLTIP = X2Locale:LocalizeUiText(COMMON_TEXT, "enchant_socket_item_tooltip", softYellowHexColor)
    },
    CONVERT_ITEM = {
      TARGET_TEXT = GetCommonText("socket_convert_equipment"),
      ENCHANT_TEXT = GetCommonText("socket_enchant_convert_item"),
      TOOLTIP = X2Locale:LocalizeUiText(COMMON_TEXT, "enchant_convert_item_tooltip", softYellowHexColor)
    },
    EXTRACT_ITEM = {
      TARGET_TEXT = GetCommonText("socket_extract_equipment"),
      ENCHANT_TEXT = GetCommonText("socket_enchant_extract_item"),
      TOOLTIP = X2Locale:LocalizeUiText(COMMON_TEXT, "enchant_extract_item_tooltip", softYellowHexColor)
    },
    UPGRADE_ITEM = {
      TARGET_TEXT = GetCommonText("socket_extract_equipment"),
      ENCHANT_TEXT = GetCommonText("socket_change_item"),
      TOOLTIP = X2Locale:LocalizeUiText(COMMON_TEXT, "enchant_upgrade_item_tooltip", softYellowHexColor)
    },
    SOCKET_INFO_FRAME = {
      ITEM_ICON_EXTENT = {
        ICON_SIZE.APPELLAITON,
        ICON_SIZE.APPELLAITON
      },
      ITEM_NAME = {
        LINE_SPACE = TEXTBOX_LINE_SPACE.MIDDLE
      }
    },
    CUR_SOCKET_INFO = {
      ANCHOR = {0, 190}
    },
    WARNING_TEXT = {
      TEXT = {
        CONVERT = GetCommonText("socket_enchant_waring_text_unsocket"),
        EXTRACT = GetCommonText("socket_enchant_waring_text_extract"),
        UPGRADE = GetCommonText("socket_enchant_waring_text_upgrade")
      },
      OFFSET = {
        [1] = {
          ANCHOR = {0, 30},
          EXTENT = {470, 36}
        },
        [2] = {
          ANCHOR = {0, 9},
          EXTENT = {470, 88}
        },
        [3] = {
          ANCHOR = {0, 9},
          EXTENT = {470, 88}
        },
        [4] = {
          ANCHOR = {0, 39},
          EXTENT = {470, 50}
        }
      }
    }
  },
  GEM_ENCHANT_TAB = {
    CUR_ENCHAT_INFO = {
      ANCHOR = {0, 200}
    },
    WARNING_TEXT = {
      TEXT = {
        UNEQUIPED = GetCommonText("gem_enchant_waring_text_unequiped"),
        EQUIPED = GetCommonText("gem_enchant_waring_text_equiped")
      }
    }
  },
  AWAKEN_TAB = {
    BOTTOM_BUTTON_STR = {
      LEFT = GetCommonText("awaken"),
      RIGHT = locale.common.cancel
    }
  }
}
