PRESET_EYE = 1
PRESET_NOSE = 2
PRESET_MOUTH = 3
PRESET_SHAPE = 4
PRESET_TOTAL = 5
PRESET_EAR = 6
CHILD_OFFSET = 15
SELECTION_UI_STYLE = 1
PALLET_UI_STYLE = 2
SLIDER_UI_STYLE = 3
POSITION_UI_STYLE = 4
MODIFIER_UI_STYLE = 5
COLOR_SELECTION_UI_STYLE = 6
PUPIL_RANGE_UI_STYLE = 7
MAIN_MENU_TYPE = 0
RECOMMAND_MENU_TYPE = 1
HEAD_MENU_TYPE = 2
FACE_DETAIL_MENU_TYPE = 3
FACE_MAKEUP_MENU_TYPE = 4
BODY_MENU_TYPE = 5
DRESS_MENU_TYPE = 6
HEAD_CATEGORY_TYPE = 11
HORN_CATEGORY_TYPE = 12
EYE_CATEGORY_TYPE = 13
NOSE_CATEGORY_TYPE = 14
MOUTH_CATEGORY_TYPE = 15
SHAPE_CATEGORY_TYPE = 16
SKIN_CATEGORY_TYPE = 17
EYEBROW_CATEGORY_TYPE = 18
PUPIL_CATEGORY_TYPE = 19
MAKEUP_CATEGORY_TYPE = 20
TATTO_CATEGORY_TYPE = 21
BEARD_CATEGORY_TYPE = 22
BODY_CATEGORY_TYPE = 23
TAIL_CATEGORY_TYPE = 24
HAIR_STYLE_TYPE = 101
HAIR_COLOR_SELECT_TYPE = 102
HAIR_COLOR_PALLET_TYPE = 103
TWOTONE_COLOR_TYPE = 104
TWOTONE_DEPTH_TYPE = 105
BRIDGE_DEPTH_TYPE = 106
HORN_STYLE_TYPE = 107
HORN_COLOR_TYPE = 108
SKIN_COLOR_TYPE = 109
WRINKLE_STYLE_TYPE = 110
WRINKLE_DEPTH_TYPE = 111
EYEBROW_STYLE_TYPE = 112
EYEBROW_COLOR_TYPE = 113
PUPIL_CONDITION_TYPE = 114
PUPIL_STYLE_TYPE = 115
PUPIL_COLOR_TYPE = 116
EYEMAKEUP_STYLE_TYPE = 117
EYEMAKEUP_DEPTH_TYPE = 118
CHEEK_STYLE_TYPE = 119
CHEEK_DEPTH_TYPE = 120
LIPS_COLOR_TYPE = 121
TATTO_STYLE_TYPE = 122
TATTO_DEPTH_TYPE = 123
SCAR_STYLE_TYPE = 124
SCAR_DEPTH_TYPE = 125
SCAR_POSITION_TYPE = 126
SCAR_SIZE_TYPE = 127
SCAR_ROTATE_TYPE = 128
BEARD_STYLE_TYPE = 129
BEARD_COLOR_TYPE = 130
MUSCLE_STYLE_TYPE = 131
MUSCLE_DEPTH_TYPE = 132
FACE_MAKEUP_STYLE_TYPE = 133
FACE_MAKEUP_DEPTH_TYPE = 134
TAIL_STYLE_TYPE = 135
TOTAL_PRESET_TYPE = 201
EYE_PRESET_TYPE = 202
NOSE_PRESET_TYPE = 203
MOUTH_PRESET_TYPE = 204
SHAPE_PRESET_TYPE = 205
BODY_PRESET_TYPE = 206
DRESS_PRESET_TYPE = 207
EYE_MODIFIER_TYPE = 301
NOSE_MODIFIER_TYPE = 302
MOUTH_MODIFIER_TYPE = 303
SHAPE_MODIFIER_TYPE = 304
CUSTOMIZING_MENU_INFO = {
  childs = {
    RECOMMAND_MENU_TYPE,
    HEAD_MENU_TYPE,
    FACE_DETAIL_MENU_TYPE,
    FACE_MAKEUP_MENU_TYPE,
    BODY_MENU_TYPE,
    DRESS_MENU_TYPE
  }
}
local featureSet = X2Player:GetFeatureSet()
CUSTOMIZING_TYPE_INFO = {
  [RECOMMAND_MENU_TYPE] = {
    name = GetUIText(COMMON_TEXT, "recommand"),
    childs = {TOTAL_PRESET_TYPE}
  },
  [HEAD_MENU_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_head"),
    childs = {HEAD_CATEGORY_TYPE, HORN_CATEGORY_TYPE}
  },
  [FACE_DETAIL_MENU_TYPE] = {
    name = GetUIText(COMMON_TEXT, "face_detail"),
    childs = {
      EYE_CATEGORY_TYPE,
      NOSE_CATEGORY_TYPE,
      MOUTH_CATEGORY_TYPE,
      SHAPE_CATEGORY_TYPE
    }
  },
  [FACE_MAKEUP_MENU_TYPE] = {
    name = GetUIText(COMMON_TEXT, "face_adorn"),
    childs = {
      SKIN_CATEGORY_TYPE,
      EYEBROW_CATEGORY_TYPE,
      PUPIL_CATEGORY_TYPE,
      MAKEUP_CATEGORY_TYPE,
      TATTO_CATEGORY_TYPE,
      BEARD_CATEGORY_TYPE
    }
  },
  [BODY_MENU_TYPE] = {
    name = GetUIText(COMMON_TEXT, "body_shape"),
    childs = {BODY_CATEGORY_TYPE, TAIL_CATEGORY_TYPE}
  },
  [DRESS_MENU_TYPE] = {
    name = GetUIText(COMMON_TEXT, "try_on_dress"),
    childs = {DRESS_PRESET_TYPE}
  },
  [HEAD_CATEGORY_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_head"),
    childs = {
      HAIR_STYLE_TYPE,
      HAIR_COLOR_SELECT_TYPE,
      HAIR_COLOR_PALLET_TYPE,
      TWOTONE_COLOR_TYPE
    }
  },
  [HORN_CATEGORY_TYPE] = {
    name = GetUIText(COMMON_TEXT, "horn"),
    childs = {HORN_STYLE_TYPE, HORN_COLOR_TYPE}
  },
  [EYE_CATEGORY_TYPE] = {
    name = GetUIText(COMMON_TEXT, "eye"),
    childs = {EYE_PRESET_TYPE, EYE_MODIFIER_TYPE}
  },
  [NOSE_CATEGORY_TYPE] = {
    name = GetUIText(COMMON_TEXT, "nose"),
    childs = {NOSE_PRESET_TYPE, NOSE_MODIFIER_TYPE}
  },
  [MOUTH_CATEGORY_TYPE] = {
    name = GetUIText(COMMON_TEXT, "mouth"),
    childs = {MOUTH_PRESET_TYPE, MOUTH_MODIFIER_TYPE}
  },
  [SHAPE_CATEGORY_TYPE] = {
    name = GetUIText(COMMON_TEXT, "face_shape"),
    childs = {SHAPE_PRESET_TYPE, SHAPE_MODIFIER_TYPE}
  },
  [SKIN_CATEGORY_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_skin"),
    childs = {WRINKLE_STYLE_TYPE, SKIN_COLOR_TYPE}
  },
  [EYEBROW_CATEGORY_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_eyebrowType"),
    childs = {EYEBROW_STYLE_TYPE, EYEBROW_COLOR_TYPE}
  },
  [PUPIL_CATEGORY_TYPE] = {
    name = GetUIText(COMMON_TEXT, "pupil"),
    childs = {PUPIL_CONDITION_TYPE}
  },
  [MAKEUP_CATEGORY_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_deco"),
    childs = {
      EYEMAKEUP_STYLE_TYPE,
      CHEEK_STYLE_TYPE,
      FACE_MAKEUP_STYLE_TYPE,
      LIPS_COLOR_TYPE
    }
  },
  [TATTO_CATEGORY_TYPE] = {
    name = GetUIText(COMMON_TEXT, "makeup"),
    childs = {TATTO_STYLE_TYPE, SCAR_STYLE_TYPE}
  },
  [BEARD_CATEGORY_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_mustacheType"),
    childs = {BEARD_STYLE_TYPE, BEARD_COLOR_TYPE}
  },
  [BODY_CATEGORY_TYPE] = {
    name = GetUIText(COMMON_TEXT, "body_shape"),
    childs = {MUSCLE_STYLE_TYPE}
  },
  [TAIL_CATEGORY_TYPE] = {
    name = GetUIText(CUSTOMIZING_TEXT, "tail"),
    childs = {TAIL_STYLE_TYPE}
  },
  [HAIR_STYLE_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "customTypehair"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 3}
  },
  [HAIR_COLOR_SELECT_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_hairColor"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {cols = 8, rows = 3}
  },
  [HAIR_COLOR_PALLET_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_hairColor"),
    uiStyle = PALLET_UI_STYLE
  },
  [TWOTONE_COLOR_TYPE] = {
    name = GetUIText(COMMON_TEXT, "part_hair_color"),
    uiStyle = PALLET_UI_STYLE,
    childs = {TWOTONE_DEPTH_TYPE, BRIDGE_DEPTH_TYPE}
  },
  [TWOTONE_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "hair_twotone_dyeing"),
    uiStyle = SLIDER_UI_STYLE
  },
  [BRIDGE_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "hair_bridge_dyeing"),
    uiStyle = SLIDER_UI_STYLE
  },
  [HORN_STYLE_TYPE] = {
    name = GetUIText(COMMON_TEXT, "horn_style"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2}
  },
  [HORN_COLOR_TYPE] = {
    name = GetUIText(COMMON_TEXT, "horn_color"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {cols = 8, list = HORN_COLOR_SELECTION}
  },
  [SKIN_COLOR_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_skinColor"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {cols = 8, rows = 2}
  },
  [WRINKLE_STYLE_TYPE] = {
    name = GetUIText(COMMON_TEXT, "wrinkle_style"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, clear = true},
    childs = {WRINKLE_DEPTH_TYPE}
  },
  [WRINKLE_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "wrinkle_depth"),
    uiStyle = SLIDER_UI_STYLE
  },
  [EYEBROW_STYLE_TYPE] = {
    name = GetUIText(COMMON_TEXT, "eyebrow_style"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, clear = true}
  },
  [EYEBROW_COLOR_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_eyebrowColor"),
    uiStyle = PALLET_UI_STYLE
  },
  [PUPIL_CONDITION_TYPE] = {
    name = GetUIText(COMMON_TEXT, "pupil_menu"),
    uiStyle = PUPIL_RANGE_UI_STYLE,
    uiOption = {
      tabTexts = {
        GetUIText(COMMON_TEXT, "right"),
        GetUIText(COMMON_TEXT, "left")
      },
      bothText = X2Locale:LocalizeUiText(COMMON_TEXT, "apply_both")
    },
    childs = {PUPIL_STYLE_TYPE, PUPIL_COLOR_TYPE}
  },
  [PUPIL_STYLE_TYPE] = {
    name = GetUIText(COMMON_TEXT, "pupil_style"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 3}
  },
  [PUPIL_COLOR_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_pupilColor"),
    uiStyle = PALLET_UI_STYLE
  },
  [EYEMAKEUP_STYLE_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_eyeline"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, clear = true},
    childs = {EYEMAKEUP_DEPTH_TYPE}
  },
  [EYEMAKEUP_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "eyeline_depth"),
    uiStyle = SLIDER_UI_STYLE
  },
  [CHEEK_STYLE_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_cheekType"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, clear = true},
    childs = {CHEEK_DEPTH_TYPE}
  },
  [CHEEK_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "cheek_depth"),
    uiStyle = SLIDER_UI_STYLE
  },
  [LIPS_COLOR_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_lipColor"),
    uiStyle = PALLET_UI_STYLE
  },
  [TATTO_STYLE_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_tattoo"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, clear = true},
    childs = {TATTO_DEPTH_TYPE}
  },
  [TATTO_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "tattoo_depth"),
    uiStyle = SLIDER_UI_STYLE
  },
  [SCAR_STYLE_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_scar"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, clear = true},
    childs = {
      SCAR_DEPTH_TYPE,
      SCAR_POSITION_TYPE,
      SCAR_SIZE_TYPE,
      SCAR_ROTATE_TYPE
    }
  },
  [SCAR_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "scar_depth"),
    uiStyle = SLIDER_UI_STYLE
  },
  [SCAR_POSITION_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "customTypepos"),
    uiStyle = POSITION_UI_STYLE
  },
  [SCAR_SIZE_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "customTypescale"),
    uiStyle = SLIDER_UI_STYLE
  },
  [SCAR_ROTATE_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "customTyperotation"),
    uiStyle = SLIDER_UI_STYLE
  },
  [BEARD_STYLE_TYPE] = {
    name = GetUIText(COMMON_TEXT, "mustache_style"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 3, clear = true}
  },
  [BEARD_COLOR_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "style_mustacheColor"),
    uiStyle = PALLET_UI_STYLE
  },
  [MUSCLE_STYLE_TYPE] = {
    name = GetUIText(COMMON_TEXT, "muscle_style"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, clear = true},
    childs = {MUSCLE_DEPTH_TYPE}
  },
  [MUSCLE_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "muscle_depth"),
    uiStyle = SLIDER_UI_STYLE
  },
  [FACE_MAKEUP_STYLE_TYPE] = {
    name = GetUIText(COMMON_TEXT, "face_makeup"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, clear = true},
    childs = {FACE_MAKEUP_DEPTH_TYPE}
  },
  [FACE_MAKEUP_DEPTH_TYPE] = {
    name = GetUIText(COMMON_TEXT, "face_makeup_depth"),
    uiStyle = SLIDER_UI_STYLE
  },
  [TAIL_STYLE_TYPE] = {
    name = GetUIText(CUSTOMIZING_TEXT, "tail"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2}
  },
  [TOTAL_PRESET_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "preset_face"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {cols = 5, rows = 3}
  },
  [EYE_PRESET_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "preset_eye"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2}
  },
  [NOSE_PRESET_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "preset_nose"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2}
  },
  [MOUTH_PRESET_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "preset_mouth"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2, check = true}
  },
  [SHAPE_PRESET_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "preset_shape"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2}
  },
  [DRESS_PRESET_TYPE] = {
    name = GetUIText(CHARACTER_CREATE_TEXT, "preset_dress"),
    uiStyle = SELECTION_UI_STYLE,
    uiOption = {rows = 2}
  },
  [EYE_MODIFIER_TYPE] = {
    name = GetUIText(COMMON_TEXT, "set_detail"),
    uiStyle = MODIFIER_UI_STYLE
  },
  [NOSE_MODIFIER_TYPE] = {
    name = GetUIText(COMMON_TEXT, "set_detail"),
    uiStyle = MODIFIER_UI_STYLE
  },
  [MOUTH_MODIFIER_TYPE] = {
    name = GetUIText(COMMON_TEXT, "set_detail"),
    uiStyle = MODIFIER_UI_STYLE
  },
  [SHAPE_MODIFIER_TYPE] = {
    name = GetUIText(COMMON_TEXT, "set_detail"),
    uiStyle = MODIFIER_UI_STYLE
  }
}
RACIAL_CUSTOMIZING_INFO = {
  [HORN_CATEGORY_TYPE] = function(race, gender)
    if race == RACE_WARBORN then
      return true
    end
    return false
  end,
  [BEARD_CATEGORY_TYPE] = function(race, gender)
    if gender == GENDER_FEMALE then
      return false
    end
    if race == RACE_FERRE or race == RACE_ELF or race == RACE_WARBORN then
      return false
    end
    return true
  end,
  [CHEEK_STYLE_TYPE] = function(race, gender)
    if gender == GENDER_MALE then
      return false
    end
    return race ~= RACE_FERRE
  end,
  [FACE_MAKEUP_STYLE_TYPE] = function(race, gender)
    if gender == GENDER_FEMALE then
      return false
    end
    return race == RACE_WARBORN or race == RACE_ELF
  end,
  [CHEEK_DEPTH_TYPE] = function(race, gender)
    if gender == GENDER_MALE then
      return race == RACE_ELF
    else
      return race ~= RACE_FERRE
    end
  end,
  [BODY_MENU_TYPE] = function(race, gender)
    return race == RACE_DWARF or race == RACE_WARBORN or race == RACE_FERRE and featureSet.tailCustomizing
  end,
  [BODY_CATEGORY_TYPE] = function(race, gender)
    return race == RACE_DWARF or race == RACE_WARBORN
  end,
  [TAIL_CATEGORY_TYPE] = function(race, gender)
    return race == RACE_FERRE and featureSet.tailCustomizing
  end
}
RELATION_CUSTOMZIZING_FUNC = {
  [HAIR_STYLE_TYPE] = function()
    local selectWnd = GetCustomizingContent(HAIR_COLOR_SELECT_TYPE)
    local palletWnd = GetCustomizingContent(HAIR_COLOR_PALLET_TYPE)
    local twotoneWnd = GetCustomizingContent(TWOTONE_COLOR_TYPE)
    local hairStyleFunc = CUSTOMIZING_FUNCTIONAL_INFO[HAIR_STYLE_TYPE]
    if hairStyleFunc ~= nil and hairStyleFunc.getFunc ~= nil and hairStyleFunc.getInfoFunc ~= nil then
      local twotoneWnd = GetCustomizingContent(TWOTONE_COLOR_TYPE)
      local idx = hairStyleFunc.getFunc()
      local info = hairStyleFunc:getInfoFunc(idx)
      if info ~= nil and info.twoTone then
        selectWnd:Show(false)
        palletWnd:SetEnable(true)
        palletWnd:Show(true)
        palletWnd:RefreshUI()
        twotoneWnd:Show(true)
        twotoneWnd:RefreshUI()
      else
        twotoneWnd:Show(false)
        if info.usePallet then
          selectWnd:Show(false)
          palletWnd:SetEnable(true)
          palletWnd:Show(true)
          palletWnd:RefreshUI()
        else
          palletWnd:SetEnable(false)
          local colorFunc = CUSTOMIZING_FUNCTIONAL_INFO[HAIR_COLOR_SELECT_TYPE]
          if colorFunc ~= nil and colorFunc.getCountFunc ~= nil then
            local cnt = colorFunc.getCountFunc()
            if cnt == 0 then
              selectWnd:Show(false)
              palletWnd:Show(true)
            else
              selectWnd:Show(true)
              selectWnd:Update()
              selectWnd:RefreshUI()
              palletWnd:Show(false)
            end
          end
        end
      end
    end
  end,
  [HORN_STYLE_TYPE] = function()
    local selectWnd = GetCustomizingContent(HORN_COLOR_TYPE)
    selectWnd:Update()
    selectWnd:RefreshUI()
  end,
  [EYEBROW_STYLE_TYPE] = function()
    local func = CUSTOMIZING_FUNCTIONAL_INFO[EYEBROW_STYLE_TYPE]
    if func ~= nil and func.getFunc ~= nil then
      local idx = func:getFunc()
      local colorWnd = GetCustomizingContent(EYEBROW_COLOR_TYPE)
      colorWnd:SetEnable(idx ~= nil)
    end
  end,
  [EYE_PRESET_TYPE] = function()
    local modifierWnd = GetCustomizingContent(EYE_MODIFIER_TYPE)
    modifierWnd:UpdateModifier()
  end,
  [NOSE_PRESET_TYPE] = function()
    local modifierWnd = GetCustomizingContent(NOSE_MODIFIER_TYPE)
    modifierWnd:UpdateModifier()
  end,
  [MOUTH_PRESET_TYPE] = function()
    local modifierWnd = GetCustomizingContent(MOUTH_MODIFIER_TYPE)
    modifierWnd:UpdateModifier()
  end,
  [SHAPE_PRESET_TYPE] = function()
    local modifierWnd = GetCustomizingContent(SHAPE_MODIFIER_TYPE)
    modifierWnd:UpdateModifier()
  end
}
