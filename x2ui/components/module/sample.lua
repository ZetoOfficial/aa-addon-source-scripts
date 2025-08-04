local samples = {
  TEXTBOX = {
    appellation = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "butler_level_info")
    }
  },
  ICON_VERTICAL = {
    bless_uthstin = {
      itemInfo = X2Item:GetItemInfoByType(42288),
      stack = {5, 1}
    }
  },
  VALUE_BOX = {
    ability_change = {
      type = "cost",
      colorKey = "red",
      value = 10000
    },
    learn_skill = {
      type = "skill_point",
      value = 50
    },
    hero_dominion_service_point = {
      type = "remain_service_point",
      value = 50
    }
  },
  VALUE_BOX_DIALOG = {
    ability_change = {
      type = "cost",
      currency = F_MONEY.currency.abilityChange,
      value = 500
    },
    learn_skill = {
      type = "skill_point",
      value = 50
    },
    hero_dominion_service_point = {
      type = "remain_service_point",
      value = 50
    }
  },
  HEADER_TABLE_A = {
    faction_relations_small = {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
    },
    faction_relations_middle = {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
    },
    faction_relations_large = {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
    }
  },
  ADDITIONAL_TEXTBOX = {
    changeitemlook = {
      type = "warning",
      text = GetCommonText("look_converting_warning")
    }
  },
  CHANGE_BOX_A = {
    bless_uthstin = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "add_slot_count")
      },
      left = {
        UpdateValueFunc = function(leftValueWidget)
          leftValueWidget:SetText(GetUIText(COMMON_TEXT, "amount", tostring(5)))
        end
      },
      right = {
        UpdateValueFunc = function(rightValueWidget)
          rightValueWidget:SetText(GetUIText(COMMON_TEXT, "amount", tostring(6)))
        end
      }
    }
  },
  SCROLL_TITLE_BOX = {
    expedition_management_infomation = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "expedition_levelup_info_title")
      },
      text = GetUIText(COMMON_TEXT, "expedition_levelup_info")
    }
  },
  ICON_VERTICAL_TITLE_BOX = {
    best_rating_reward = {
      itemIconInfo = {
        itemInfo = X2Item:GetItemInfoByType(37509),
        stack = 5,
        enable = true
      },
      titleInfo = {
        title = GetCommonText("best_rating_reward")
      }
    }
  },
  DOUBLE_TITLE_BOX = {
    rebuild_housing = {
      left = {
        type = "item",
        infos = {
          {
            itemInfo = X2Item:GetItemInfoByType(13753),
            stack = 1
          }
        }
      },
      right = {
        type = "item",
        infos = {
          {
            itemInfo = X2Item:GetItemInfoByType(23489),
            stack = 1
          }
        }
      }
    }
  },
  CHECKBOX = {
    ShowPremiumServiceBuy = {
      text = GetUIText(PREMIUM_TEXT, "premium_warring_check"),
      mustCheck = true
    },
    DialogAskUseAAPoint = {
      text = GetUIText(TOOLTIP_TEXT, "auto_use_aa_point")
    }
  },
  HEADER_TABLE_B = {
    maintain_window_small = {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small",
      title = GetUIText(HOUSING_TEXT, "title")
    },
    maintain_window_middle = {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle",
      title = GetUIText(HOUSING_TEXT, "title")
    },
    maintain_window_large = {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large",
      title = GetUIText(HOUSING_TEXT, "title")
    }
  },
  HEADER_TABLE_C = {
    NpcInteractionSpecialtyTrade = {
      title = GetUIText(COMMON_TEXT, "sell_backpack_price_info")
    }
  },
  BUTTON_SET = {
    default = {default = true},
    maintain_window = {
      text = GetUIText(HOUSING_TEXT, "furniture_lock")
    },
    maintain_window2 = {},
    default_with_layer = {default = true}
  },
  TITLE_BOX = {
    ban_vote = {
      title = GetCommonText("ban_target")
    }
  },
  ICON_GROUP_TITLE_BOX = {
    socket_extract = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "not_extractable_socket")
      },
      iconGroupInfo = {
        iconInfo = {
          {
            info = X2Item:GetItemInfoByType(47582),
            stack = 1
          },
          {
            info = X2Item:GetItemInfoByType(47583),
            stack = {1, 5}
          }
        }
      }
    },
    make_order = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "material_item")
      },
      iconGroupInfo = {
        iconInfo = {
          {
            info = X2Item:GetItemInfoByType(34773),
            stack = {5, 5}
          },
          {
            info = X2Item:GetItemInfoByType(34774),
            stack = {10, 5}
          },
          {
            info = X2Item:GetItemInfoByType(34775),
            stack = {1, 5}
          }
        },
        needWidthResfresh = true,
        maxIconCount = X2Craft:GetCraftingMaterialLimitCount() * 2,
        emptyIconShow = true
      }
    }
  },
  EDITBOX_TITLE_BOX = {
    CreateNameChatTab = {action = "create", namePolicy = NRT_CHAT_TAB},
    DelegateExpedition = {action = "delegate", namePolicy = NRT_CHARACTER}
  },
  SLIDER = {
    dominion_hero = {
      curValue = 20,
      minValue = 10,
      maxValue = 50
    }
  },
  SLIDER_TITLE_BOX = {
    dominion_hero = {
      title = GetCommonText("hero_dominion_tax_rate"),
      curValue = 20,
      minValue = 10,
      maxValue = 50
    }
  },
  EDITBOX_MULTILINE = {
    letter_50_width_350 = {},
    letter_50_width_350_init = {
      [W_MODULE.ATTRIBUTE.MAX_LETTER] = 50,
      [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_350
    },
    letter_100_width_450 = {},
    letter_100_width_450_init = {
      [W_MODULE.ATTRIBUTE.MAX_LETTER] = 100,
      [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_450
    },
    letter_200_width_350_bg_offset = {},
    letter_200_width_350_bg_offset_init = {
      [W_MODULE.ATTRIBUTE.SHOW_BG] = true,
      [W_MODULE.ATTRIBUTE.USE_WINDOW_MARGIN] = true,
      [W_MODULE.ATTRIBUTE.MAX_LETTER] = 200,
      [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_350
    }
  },
  EDITBOX_MULTILINE_TITLE_BOX = {
    raid_recruit = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "guide_explanation")
      }
    },
    raid_recruit_init = {
      [W_MODULE.ATTRIBUTE.MAX_LETTER] = 50,
      [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_450
    }
  }
}
local sampleSetups = {
  HEADER_TABLE_A = {
    faction_relations_small = function(modules)
      modules:AddRow("target", {
        title = {
          string = GetCommonText("faction_dialog_title_target")
        },
        value = {
          string = GetUIText(CHARACTER_SUBTITLE_TEXT, "faction")
        }
      })
      modules:AddRow("time", {
        title = {
          string = GetCommonText("faction_dialog_title_time")
        },
        value = {
          string = GetCommonText("faction_dialog_content_time")
        }
      })
    end
  },
  HEADER_TABLE_B = {
    maintain_window_small = function(modules)
      modules:AddRow("owner", {
        title = {
          string = GetUIText(TOOLTIP_TEXT, "owner")
        }
      })
      modules:AddRow("addtionalValue", {
        title = {
          string = GetCommonText("housing_name")
        }
      })
    end
  },
  HEADER_TABLE_C = {
    NpcInteractionSpecialtyTrade = function(modules)
      modules:AddRow("ratio", {
        title = {
          string = locale.store_specialty.prices
        }
      })
      modules:AddRow("addtionalValue", {
        title = {
          string = GetCommonText("additional_calc_list"),
          [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = string.format([[
%s
- %s]], GetCommonText("additional_calc_list"), GetCommonText("additional_calc_none"))
        }
      })
      modules:AddRow("lineRow", {
        [W_MODULE.ATTRIBUTE.LINE_ROW] = true
      })
      modules:AddRow("total", {
        title = {
          string = GetUIText(COMMON_TEXT, "sell_backpack_price_total")
        }
      })
    end
  },
  BUTTON_SET = {
    maintain_window = function(modules)
      modules:AddButton("furnitureRecover", {
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        text = GetCommonText("furniture_recover_info"),
        enable = true
      })
    end,
    maintain_window2 = function(modules)
      modules:AddButton("changeName", {
        text = GetUIText(COMMON_TEXT, "change_name_common"),
        enable = true
      })
      modules:AddButton("rebuilding", {
        text = GetCommonText("rebuild_housing"),
        enable = true
      })
      modules:AddButton("demolish", {
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        skin = "housing_remove",
        enable = true
      })
      modules:AddButton("sale", {
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        skin = "housing_sale",
        enable = true
      })
      modules:AddButton("packageDemolish", {
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        skin = "housing_demolish",
        enable = true
      })
      modules:AddButton("rotate", {
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        skin = "housing_rotation",
        enable = true
      })
      modules:AddButton("ucc", {
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        skin = "housing_ucc",
        enable = true
      })
    end,
    default_with_layer = function(modules)
      modules:AddButton("furnitureRecover", {
        skin = "write",
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        [W_MODULE.ATTRIBUTE.LAYER] = 1,
        clickFunc = function()
          modules:ToggleLayer(0)
        end
      })
      modules:UpdateButton("ok", {
        clickFunc = function()
          modules:ToggleLayer(1)
        end
      })
      modules:UpdateButton("cancel", {
        clickFunc = function()
          modules:ToggleLayer(1)
        end
      })
    end
  },
  TITLE_BOX = {
    ban_vote = function(modules)
      local topSecName = modules:CreateChildWidget("label", "top", 0, true)
      topSecName:SetHeight(FONT_SIZE.MIDDLE)
      topSecName.style:SetFontSize(FONT_SIZE.MIDDLE)
      topSecName.style:SetColorByKey("blue")
      topSecName:SetText("anonymous")
      modules:AddBody(topSecName)
    end
  }
}
sampleSetups.HEADER_TABLE_A.faction_relations_middle = sampleSetups.HEADER_TABLE_A.faction_relations_small
sampleSetups.HEADER_TABLE_A.faction_relations_large = sampleSetups.HEADER_TABLE_A.faction_relations_small
sampleSetups.HEADER_TABLE_B.maintain_window_middle = sampleSetups.HEADER_TABLE_B.maintain_window_small
sampleSetups.HEADER_TABLE_B.maintain_window_large = sampleSetups.HEADER_TABLE_B.maintain_window_small
function W_MODULE:GetSamples(moduleType)
  return samples[moduleType]
end
function W_MODULE:GetSampleSetups(moduleType)
  return sampleSetups[moduleType]
end
