local dialogLayoutPreset = GetLayoutSetDialogTask()
local DialogBattleFieldResetVisitCount = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "Battlefield_reset_visit_count_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "battlefield_reset_visit_count_content")
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = {
      infoTable.haveItemCount,
      infoTable.requiredCount
    }
  }
  local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData)
  wnd:RegisterStack(itemIcon)
  local textData = {
    type = "period",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "battlefield_reset_count_info", tostring(infoTable.resetCount), tostring(infoTable.resetLimit))
  }
  local period = W_MODULE:Create("period", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(period)
end
X2DialogManager:SetHandler(DLG_TASK_BATTLE_FIELD_RESET_VISIT_COUNT, DialogBattleFieldResetVisitCount)
local DialogPurchaseCoinHandler = function(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "confirm_purchase_title"))
  local data = {
    left = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "sell_backpack_price")
      },
      type = "item",
      infos = {
        {
          itemInfo = X2Item:GetItemInfoByType(infoTable.coinType),
          stack = infoTable.coinCount
        }
      }
    },
    right = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "purchased_goods")
      },
      type = "item",
      infos = {
        {
          itemInfo = infoTable.itemInfo,
          stack = infoTable.itemCount
        }
      }
    }
  }
  local changeBoxB = W_MODULE:Create("changeBoxB", wnd, W_MODULE.TYPES.DOUBLE_TITLE_BOX, data)
  wnd:RegisterStack(changeBoxB)
  local events = {
    INTERACTION_END = function()
      X2DialogManager:OnCancel(wnd:GetId())
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_PURCHASE_COIN, DialogPurchaseCoinHandler)
local DialogConvertItemHandler = function(wnd, infoTable)
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData)
  wnd:RegisterStack(itemIcon)
  if infoTable.autoReuse then
    local textData = {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "convert_dialog_info_text")
    }
    local warning = W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData)
    wnd:RegisterStack(warning)
  end
  function wnd:GetOkSound()
    return "message_box_convert_item"
  end
end
X2DialogManager:SetHandler(DLG_TASK_CONVERT_ITEM, DialogConvertItemHandler)
local DialogRechargeItemHandler = function(wnd, infoTable)
  wnd:SetSounds("wash")
  local itemRechargeTypes = infoTable.rechargeTypes
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "ask_recharge_item"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "ask_recharge_item")
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData)
  wnd:RegisterStack(itemIcon)
  local UpdateRemainTime = function(info, rechargeType)
    local remainTime, rechargeString
    if rechargeType == IRT_BUFF then
      remainTime = info.rechargeBuff.remainTime
      rechargeString = locale.tooltip.equip_effect
    elseif rechargeType == IRT_SKILL then
      remainTime = info.rechargeSkill.remainTime
      rechargeString = locale.tooltip.use_effect
    elseif rechargeType == IRT_RND_ATTR_UNIT_MODIFIER then
      remainTime = info.evolvingInfo.remainTime
      rechargeString = X2Locale:LocalizeUiText(COMMON_TEXT, "evolving_effect")
    elseif rechargeType == IRT_PROC then
      remainTime = info.rechargeProc.remainTime
      rechargeString = locale.tooltip.proc
    else
      return nil
    end
    if remainTime == nil then
      return nil
    end
    local stringTime = ""
    if locale.time.IsEmptyDateFormat(remainTime) then
      stringTime = F_TEXT.SetColonFormat(string.format("%s%s", F_COLOR.GetColor("default_gray", true), rechargeString), string.format("%s|r", GetUIText(TOOLTIP_TEXT, "expiration")))
    else
      stringTime = locale.time.GetRemainDateToDateFormat(remainTime)
      stringTime = F_TEXT.SetColonFormat(rechargeString, string.format("%s %s", stringTime, locale.housing.left))
    end
    return stringTime
  end
  local info = infoTable.itemInfo
  if info == nil then
    return
  end
  local periodTextboxStr = ""
  for i = 1, #itemRechargeTypes do
    local itemRechargeType = itemRechargeTypes[i]
    local timeString = UpdateRemainTime(info, itemRechargeType)
    if timeString ~= nil then
      periodTextboxStr = F_TEXT.SetEnterString(periodTextboxStr, timeString)
    end
  end
  if periodTextboxStr ~= "" then
    local periodData = {
      type = "period",
      [W_MODULE.ATTRIBUTE.TEXT] = periodTextboxStr
    }
    local period = W_MODULE:Create("period", wnd, W_MODULE.TYPES.TEXTBOX, periodData)
    wnd:RegisterStack(period)
  end
end
X2DialogManager:SetHandler(DLG_TASK_RECHARGE_ITEM, DialogRechargeItemHandler)
local DialogSecurityLockItem = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "item_lock"))
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData)
  wnd:RegisterStack(itemIcon)
  if infoTable.amount > 0 then
    local costData = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.VALUE] = infoTable.amount
    }
    local cost = W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, costData)
    wnd:RegisterStack(cost)
  end
  local delayMin = X2Item:GetSecurityUnlockDelayTime()
  if delayMin == 0 then
    local textData = {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "lock_item_not_delay_time")
    }
    local warning = W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData)
    wnd:RegisterStack(warning)
  else
    local textData = {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "lock_item", tostring(delayMin / 60))
    }
    local warning = W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData)
    wnd:RegisterStack(warning)
  end
end
X2DialogManager:SetHandler(DLG_TASK_SECURITY_LOCK_ITEM, DialogSecurityLockItem)
local DialogSoulBindItemHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "ask_equip_soul_bind_item"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "ask_equip_soul_bind_item")
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData)
  wnd:RegisterStack(itemIcon)
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "item_bind_alert")
  }
  local warning = W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(warning)
end
X2DialogManager:SetHandler(DLG_TASK_SOUL_BIND_ITEM, DialogSoulBindItemHandler)
local DialogConvertFishHandler = function(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "ask_convert_fish"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "ask_convert_fish")
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local changeData = {
    left = {
      type = "item",
      infos = {
        {
          itemInfo = infoTable.originItemInfo,
          stack = 1
        }
      }
    },
    right = {
      type = "item",
      infos = {
        {
          itemInfo = infoTable.convertItemInfo,
          stack = 1
        }
      }
    }
  }
  local changeBox = W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.DOUBLE_TITLE_BOX, changeData)
  wnd:RegisterStack(changeBox)
  local events = {
    INTERACTION_END = function()
      X2DialogManager:OnCancel(wnd:GetId())
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_CONVERT_FISH, DialogConvertFishHandler)
local DialogAskUseAAPoint = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MONEY_TEXT, "aa_point"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MONEY_TEXT, "ask_use_aa_point")
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local checkData = {
    text = GetUIText(TOOLTIP_TEXT, "auto_use_aa_point")
  }
  local autoUseAAPoint = W_MODULE:Create("autoUseAAPoint", wnd, W_MODULE.TYPES.CHECKBOX, checkData)
  wnd:RegisterStack(autoUseAAPoint)
  function wnd:OkProc()
    local checked = autoUseAAPoint:GetData()
    if checked then
      X2Bag:SetAutoUseAAPoint(checked)
    end
  end
end
X2DialogManager:SetHandler(DLG_TASK_ASK_USE_AA_POINT, DialogAskUseAAPoint)
local DialogGenderTransferHandler = function(wnd, infoTable)
  wnd:SetSounds("dialog_gender_transfer")
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "genderTransfer_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "gender_transfer_dialog_content")
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local playerGender = X2Unit:UnitGender("player")
  local prevGender, prevGenderColor, nextGender, nextGenderColor
  if playerGender == "male" then
    prevGender = GetUIText(COMMON_TEXT, "male_with_special_character")
    prevGenderColor = "gender_male"
    nextGender = GetUIText(COMMON_TEXT, "female_with_special_character")
    nextGenderColor = "gender_female"
  else
    prevGender = GetUIText(COMMON_TEXT, "female_with_special_character")
    prevGenderColor = "gender_female"
    nextGender = GetUIText(COMMON_TEXT, "male_with_special_character")
    nextGenderColor = "gender_male"
  end
  local changeData = {
    titleInfo = {
      title = GetUIText(MSG_BOX_TITLE_TEXT, "genderTransfer_title")
    },
    left = {
      UpdateValueFunc = function(leftValueWidget)
        leftValueWidget:SetText(prevGender)
        leftValueWidget.style:SetColorByKey(prevGenderColor)
      end
    },
    right = {
      UpdateValueFunc = function(rightValueWidget)
        rightValueWidget:SetText(nextGender)
        rightValueWidget.style:SetColorByKey(nextGenderColor)
      end
    }
  }
  local changeBox = W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.CHANGE_BOX_A, changeData)
  wnd:RegisterStack(changeBox)
  if infoTable.itemType ~= nil then
    local itemData = {
      itemInfo = infoTable.itemInfo,
      stack = {
        infoTable.has,
        infoTable.needs
      }
    }
    local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData)
    wnd:RegisterStack(itemIcon)
  end
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "genderTransfer_desc")
  }
  local warning = W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(warning)
  local events = {
    NPC_INTERACTION_END = function()
      X2DialogManager:OnCancel(wnd:GetId())
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_CONFIRM_GENDER_TRANSEFR, DialogGenderTransferHandler)
local DialogRevertLookItemHandler = function(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "revert_item_look_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "revert_item_look_body")
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local scroll = {
    itemInfo = X2Item:GetItemInfoByType(infoTable.scrollType),
    stack = 1
  }
  local scroll = W_MODULE:Create("scroll", wnd, W_MODULE.TYPES.ICON_VERTICAL, scroll)
  wnd:RegisterStack(scroll)
  local changeData = {
    left = {
      type = "item",
      infos = {
        {
          itemInfo = infoTable.itemInfo,
          stack = 1
        }
      }
    },
    right = {
      type = "item",
      infos = {
        {
          itemInfo = infoTable.revertItemInfo,
          stack = 1
        }
      }
    }
  }
  local changeBox = W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.DOUBLE_TITLE_BOX, changeData)
  wnd:RegisterStack(changeBox)
  local warning = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "revert_item_look_desc")
  }
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, warning))
end
X2DialogManager:SetHandler(DLG_TASK_REVERT_LOOK_ITEM, DialogRevertLookItemHandler)
local DialogLeaveFamilyHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "family_leave"))
  local haveCount = X2Bag:GetCountInBag(infoTable.itemInfo.itemType)
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = {
      infoTable.itemInfo.haveItemCount,
      infoTable.itemInfo.maxItemCount
    }
  }
  local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData)
  wnd:RegisterStack(itemIcon)
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "family_leave_warning")
  }
  local warning = W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(warning)
end
X2DialogManager:SetHandler(DLG_TASK_FAMILY_LEAVE, DialogLeaveFamilyHandler)
local DialogKickFamilyMemberHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "family_kick"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "family_kick_content", infoTable.name)
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = {
      infoTable.itemInfo.haveItemCount,
      infoTable.itemInfo.maxItemCount
    }
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "family_kick_warning")
  }
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_FAMILY_KICK, DialogKickFamilyMemberHandler)
local DialogDeleteRaidRecruitHandler = function(wnd, infoTable)
  wnd:SetTitle(GetCommonText("raid_recruit_delete_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("raid_recruit_delete_notify")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_RAID_RECRUIT_DEL, DialogDeleteRaidRecruitHandler)
local DialogRenameCharacterByItemHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "renameCharacter"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "rename_character_by_item_desc1", infoTable.charName)
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local haveCount = X2Bag:GetCountInBag(infoTable.itemInfo.itemType)
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = {haveCount, 1}
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "rename_character_by_item_desc2")
  }
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_RENAME_CHARACTER_BY_ITEM, DialogRenameCharacterByItemHandler)
local DialogRerollEvolvingWarringHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "reroll_chance_have_dlg_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "reroll_chance_have_dlg_info")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "reroll_chance_have_dlg_warning", tostring(infoTable.evolveChance))
  }
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_ITEM_REROLL_EVOLVING, DialogRerollEvolvingWarringHandler)
local DialogJoinFamilyHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "family_join"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "family_join_content", infoTable.name)
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = {
      infoTable.itemInfo.haveItemCount,
      infoTable.itemInfo.maxItemCount
    }
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
end
X2DialogManager:SetHandler(DLG_TASK_FAMILY_JOIN, DialogJoinFamilyHandler)
local DialogExpandInventoryHandler = function(wnd, infoTable)
  local title = ""
  local body = ""
  local changeboxTitle = ""
  local prevCount = 0
  local nextCount = 0
  if infoTable.kind == "bag" then
    title = X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "ask_expand_bag")
    changeboxTitle = X2Locale:LocalizeUiText(COMMON_TEXT, "expand_bag")
    prevCount = X2Bag:GetBagNumSlots(1)
    nextCount = X2Bag:ExpandedSlotCount()
  elseif infoTable.kind == "bank" then
    title = X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "ask_expand_bank")
    changeboxTitle = X2Locale:LocalizeUiText(COMMON_TEXT, "expand_bank")
    prevCount = X2Bank:Capacity()
    nextCount = X2Bank:ExpandedSlotCount()
  else
    return
  end
  wnd:SetTitle(title)
  local changeData = {
    titleInfo = {title = changeboxTitle},
    left = {
      UpdateValueFunc = function(leftValueWidget)
        leftValueWidget:SetText(GetUIText(COMMON_TEXT, "amount", tostring(prevCount)))
      end
    },
    right = {
      UpdateValueFunc = function(rightValueWidget)
        rightValueWidget:SetText(GetUIText(COMMON_TEXT, "amount", tostring(nextCount)))
      end
    }
  }
  wnd:RegisterStack(W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.CHANGE_BOX_A, changeData))
  if infoTable.dialog == "money" then
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = infoTable.currency,
      [W_MODULE.ATTRIBUTE.VALUE] = infoTable.cost
    }
    wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
  elseif infoTable.dialog == "item" then
    local data = {
      itemInfo = X2Item:GetItemInfoByType(infoTable.itemType),
      stack = {
        X2Bag:GetCountInBag(infoTable.itemType),
        infoTable.itemCount
      }
    }
    wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
  elseif infoTable.dialog == "item_money" then
    local data = {
      itemInfo = X2Item:GetItemInfoByType(infoTable.itemType),
      stack = {
        X2Bag:GetCountInBag(infoTable.itemType),
        infoTable.itemCount
      }
    }
    wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = infoTable.currency,
      [W_MODULE.ATTRIBUTE.VALUE] = infoTable.cost
    }
    wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
  end
end
X2DialogManager:SetHandler(DLG_TASK_EXPAND_INVENTORY, DialogExpandInventoryHandler)
local DialogIndunDirectTel = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "portal_indun_tel"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "portal_indun_tel_content", infoTable.zoneText)
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = {
      infoTable.haveItemCount,
      infoTable.useItemCount
    }
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
end
X2DialogManager:SetHandler(DLG_TASK_INDUN_DIRECT_TEL, DialogIndunDirectTel)
local DialogIncreaseFamilyMemberHandler = function(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(GetUIText(COMMON_TEXT, "family_increase_member"))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = {
      infoTable.itemInfo.haveItemCount,
      infoTable.itemInfo.maxItemCount
    }
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
  local changeData = {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "max_family_extend")
    },
    left = {
      UpdateValueFunc = function(leftValueWidget)
        leftValueWidget:SetText(GetUIText(SERVER_TEXT, "paramCountOfPersons", tostring(infoTable.itemInfo.curFamilyCount)))
      end
    },
    right = {
      UpdateValueFunc = function(rightValueWidget)
        rightValueWidget:SetText(GetUIText(SERVER_TEXT, "paramCountOfPersons", tostring(infoTable.itemInfo.nextFamilyCount)))
      end
    }
  }
  local maxFamilyExtend = W_MODULE:Create("maxFamilyExtend", wnd, W_MODULE.TYPES.CHANGE_BOX_A, changeData)
  wnd:RegisterStack(maxFamilyExtend)
end
X2DialogManager:SetHandler(DLG_TASK_FAMILY_INCREASE_MEMBER, DialogIncreaseFamilyMemberHandler)
local DialogDestroyItemHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "ask_item_destroy"))
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = infoTable.itemCount
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
  if infoTable.affectQuest ~= 0 then
    local questTitle = X2Quest:GetQuestContextMainTitle(infoTable.affectQuest)
    if questTitle ~= nul or questTitle ~= "" then
      local textData = {
        type = "warning",
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "ask_quest_item_destroy", questTitle)
      }
      wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    end
  end
  function wnd:GetOkSound()
    return "event_message_box_item_destroy_onok"
  end
end
X2DialogManager:SetHandler(DLG_TASK_DESTROY_ITEM, DialogDestroyItemHandler)
local DialogRestoreDisableEnchantItemHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "ask_restore_disable_enchant"))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
end
X2DialogManager:SetHandler(DLG_TASK_RESTORE_DISABLE_ENCHANT_ITEM, DialogRestoreDisableEnchantItemHandler)
local DialogHeirLevelUpHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "heir_level_up"))
  if infoTable.itemType ~= nil and infoTable.itemType ~= 0 then
    local data = {
      itemInfo = X2Item:GetItemInfoByType(infoTable.itemType),
      stack = {
        infoTable.has,
        infoTable.need
      }
    }
    wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
  end
end
X2DialogManager:SetHandler(DLG_TASK_HEIR_LEVEL_UP, DialogHeirLevelUpHandler)
local DialogSkinizeItemHandler = function(wnd, infoTable)
  local needItemName = GetUIText(COMMON_TEXT, "item_name_in_dialog", X2Item:GradeColor(infoTable.scrollGrade), X2Item:Name(infoTable.scrollType))
  local content = GetUIText(MSG_BOX_BODY_TEXT, "skinizeItem_body", needItemName)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "skinizeItem_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = content
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
end
X2DialogManager:SetHandler(DLG_TASK_SKINIZE_ITEM, DialogSkinizeItemHandler)
local DialogGetHeirSkillHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "get_heir_skill_title"))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = {
      X2Bag:GetCountInBag(infoTable.itemInfo.itemType),
      1
    }
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
end
X2DialogManager:SetHandler(DLG_TASK_GET_HEIR_SKILL, DialogGetHeirSkillHandler)
local DialogUnlockItemSecurity = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(INVEN_TEXT, "unlock_item"))
  local str = ""
  local delayMin = X2Item:GetSecurityUnlockDelayTime()
  if delayMin == 0 then
    str = GetUIText(MSG_BOX_BODY_TEXT, "ask_unlock_item")
  else
    str = GetUIText(COMMON_TEXT, "ask_unlock_item_with_delay", tostring(delayMin / 60))
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = str
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
end
X2DialogManager:SetHandler(DLG_TASK_SECURITY_UNLOCK_ITEM, DialogUnlockItemSecurity)
local DialogLearnSkillHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(LEARNING_TEXT, "title"))
  local skillInfo = X2Skill:Info(infoTable.skillType)
  local iconData = {
    skillType = infoTable.skillType
  }
  local iconButton = W_MODULE:Create("iconButton", wnd, W_MODULE.TYPES.ICON_VERTICAL, iconData, {
    [W_MODULE.ATTRIBUTE.ICON_BUTTON_TYPE] = W_MODULE.ICON_BUTTON_TYPE.SKILL
  })
  wnd:RegisterStack(iconButton)
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "skill_point",
    [W_MODULE.ATTRIBUTE.VALUE] = skillInfo.skillPoints
  }
  wnd:RegisterStack(W_MODULE:Create("skillPoint", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
end
X2DialogManager:SetHandler(DLG_TASK_LEARN_SKILL, DialogLearnSkillHandler)
local DialogLearnBuffHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(LEARNING_TEXT, "title"))
  local passiveBuffInfo = X2Ability:GetPassiveBuffInfo(infoTable.passiveBuffType)
  local buffInfo = X2Ability:GetBuffTooltip(passiveBuffInfo.buffType, 1)
  local iconData = {
    buffType = passiveBuffInfo.buffType
  }
  wnd:RegisterStack(W_MODULE:Create("iconButton", wnd, W_MODULE.TYPES.ICON_VERTICAL, iconData, {
    [W_MODULE.ATTRIBUTE.ICON_BUTTON_TYPE] = W_MODULE.ICON_BUTTON_TYPE.BUFF
  }))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "skill_point",
    [W_MODULE.ATTRIBUTE.VALUE] = passiveBuffInfo.skillPoints
  }
  wnd:RegisterStack(W_MODULE:Create("skillPoint", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
end
X2DialogManager:SetHandler(DLG_TASK_LEARN_BUFF, DialogLearnBuffHandler)
local DialogResetSkillsHandler = function(wnd, infoTable)
  wnd:SetTitle(GetCommonText("init"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(SKILL_TRAINING_MSG_TEXT, "skill_init_msg_2")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "cost",
    [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.skillsReset,
    [W_MODULE.ATTRIBUTE.VALUE] = infoTable.cost
  }
  wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "recovery_skill_point",
    [W_MODULE.ATTRIBUTE.VALUE] = infoTable.count
  }
  wnd:RegisterStack(W_MODULE:Create("recorverySkillPoint", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
end
X2DialogManager:SetHandler(DLG_TASK_RESET_SKILLS, DialogResetSkillsHandler)
local DialogUnlockLearnSkillHandler = function(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(GetUIText(COMMON_TEXT, "learn_skill_active_title"))
  local descData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "learn_skill_active_desc")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, descData))
  local changeData = {
    left = {
      type = "skill",
      infos = {
        skillType = infoTable.skillType
      }
    },
    right = {
      type = "item",
      infos = {
        {
          itemInfo = infoTable.itemInfo,
          stack = {
            infoTable.has,
            infoTable.need
          }
        }
      }
    }
  }
  wnd:RegisterStack(W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.DOUBLE_TITLE_BOX, changeData, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_2,
    [W_MODULE.ATTRIBUTE.TITLE] = {
      left = GetUIText(COMMON_TEXT, "learn_skill_active_skill"),
      right = GetUIText(COMMON_TEXT, "learn_skill_active_material")
    }
  }))
end
X2DialogManager:SetHandler(DLG_TASK_UNLOCK_LEARN_SKILL, DialogUnlockLearnSkillHandler)
local function NpcInteractionPriestRecoverExp(wnd, infoTable)
  if dialogLayoutPreset.priestRecoverExpUseExpand then
    wnd:UseExpandWidth()
  end
  wnd:SetTitle(GetUIText(PRIEST_TEXT, "title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(PRIEST_TEXT, "recover_exp")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local gettedHeaderTable = W_MODULE:Create("info", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
  })
  wnd:RegisterStack(gettedHeaderTable)
  gettedHeaderTable:AddRow("laborPowerCost", {
    title = {
      string = GetCommonText("laborpower_cost")
    },
    value = {
      string = infoTable.laborPowerCost
    }
  })
  local recoverableExp, _ = X2Player:GetRecoverableExp()
  gettedHeaderTable:AddRow("recoverExp", {
    title = {
      string = GetCommonText("recover_exp")
    },
    value = {
      string = recoverableExp or 0
    }
  })
end
X2DialogManager:SetHandler(DLG_TASK_PRIEST_RECOVER_EXP, NpcInteractionPriestRecoverExp)
local DialogChangeHeirSkillHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "change_heir_skill_title"))
  local changeData = {
    left = {
      type = "skill",
      infos = {
        skillType = infoTable.currentSkillType
      }
    },
    right = {
      type = "skill",
      infos = {
        skillType = infoTable.targetSkillType
      }
    }
  }
  wnd:RegisterStack(W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.DOUBLE_TITLE_BOX, changeData))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "cost",
    [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.heirSkillsReset,
    [W_MODULE.ATTRIBUTE.VALUE] = infoTable.cost
  }
  wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
end
X2DialogManager:SetHandler(DLG_TASK_CHANGE_HEIR_SKILL, DialogChangeHeirSkillHandler)
local DialogBuildShipyardHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "confirm_locate_shipyard_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "confirm_locate_shipyard_body")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "cost",
    [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.houseTax,
    [W_MODULE.ATTRIBUTE.VALUE] = infoTable.tax
  }
  wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
end
X2DialogManager:SetHandler(DLG_TASK_BUILD_SHIPYARD, DialogBuildShipyardHandler)
local DialogResetHeirSkillsForSlotHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "reset_heir_skill_title"))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "cost",
    [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.heirSkillsReset,
    [W_MODULE.ATTRIBUTE.VALUE] = infoTable.cost
  }
  wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
end
X2DialogManager:SetHandler(DLG_TASK_RESET_HEIR_SKILL_FOR_SLOT, DialogResetHeirSkillsForSlotHandler)
local DialogPurchaseHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "confirm_purchase_title"))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = infoTable.itemCount
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "cost",
    [W_MODULE.ATTRIBUTE.CURRENCY] = infoTable.currency,
    [W_MODULE.ATTRIBUTE.VALUE] = infoTable.moneyString
  }
  wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
  local events = {
    INTERACTION_END = function()
      X2DialogManager:OnCancel(wnd:GetId())
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_PURCHASE, DialogPurchaseHandler)
local DialogBuyFishHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "confirm_buy_fish_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "confirm_buy_fish_body")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "cost",
    [W_MODULE.ATTRIBUTE.VALUE] = infoTable.itemInfo.refund
  }
  wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data, {
    [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false
  }))
  local data = {
    [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
    [W_MODULE.ATTRIBUTE.VALUE] = infoTable.laborPower
  }
  wnd:RegisterStack(W_MODULE:Create("laborPower", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
  local events = {
    INTERACTION_END = function()
      X2DialogManager:OnCancel(wnd:GetId())
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_BUY_FISH, DialogBuyFishHandler)
local redHexColor = F_COLOR.GetColor("red", true)
local function DialogWarnExcutepHandler(wnd, infoTable)
  local content = infoTable.processedContent
  if infoTable.popupInfo and infoTable.popupInfo ~= "" then
    content = F_TEXT.SetEnterString(string.format("%s%s", redHexColor, infoTable.popupInfo), content, 2)
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = content
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_WARN_EXECUTE, DialogWarnExcutepHandler)
local function ShowActabilityFullNotice(dialog, infoTable)
  dialog:SetTitle(GetUIText(SKILL_TEXT, "actability_notify_title"))
  if dialogLayoutPreset.actabilityExpandWidth then
    dialog:UseExpandWidth()
  end
  local actabilityId = infoTable.actabilityGroupType
  local info = X2Ability:GetMyActabilityInfo(actabilityId)
  local gradeInfo = X2Ability:GetGradeInfo(info.grade)
  local maxAbilityPoint = X2Ability:GetMaxActabilityPoint(info.type)
  local isLanguage = X2Ability:IsLanguageActability(actabilityId)
  local upgradeable = X2Ability:CanUpgradeExpert(info.type)
  local contentStr = ""
  local pointStr = F_TEXT.SetCommaFormat(info.point)
  if isLanguage then
    contentStr = GetUIText(COMMON_TEXT, "unable_upgrade_actability_max_grade_in_that_language", pointStr)
  elseif upgradeable then
    contentStr = GetUIText(SKILL_TEXT, "able_upgrade_actability", pointStr)
  elseif info.grade == X2Ability:GetMaxGrade() then
    contentStr = GetUIText(SKILL_TEXT, "unable_upgrade_actability_max_grade", pointStr)
  else
    contentStr = GetUIText(SKILL_TEXT, "unable_upgrade_actability", pointStr)
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = contentStr
  }
  dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, textData))
  local gettedHeaderTable = W_MODULE:Create("actabilityInfo", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
  })
  dialog:RegisterStack(gettedHeaderTable)
  gettedHeaderTable:AddRow("info", {
    title = {
      string = GetUIText(SKILL_TEXT, "actability_notify_title")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        return CreateActabilityGradeIconWidget("prevGrade", rowFrame)
      end,
      [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
        valueWidget:SetGradeInfo(info.grade, string.format("%s (%s)", info.name, pointStr), gradeInfo.colorString)
      end
    }
  })
  if not isLanguage then
    local GetValue = function(value1, value2)
      return GetUIText(COMMON_TEXT, "percent_to_percent", tostring(value1), tostring(value2))
    end
    local prevGradeInfo = X2Ability:GetGradeInfo(info.grade - 1)
    if info.grade - 1 < 0 then
      prevGradeInfo = {}
      prevGradeInfo.advantage = 0
      prevGradeInfo.castAdvantage = 0
      prevGradeInfo.expMul = 0
    end
    local gettedHeaderTable = W_MODULE:Create("detailInfo", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
    })
    gettedHeaderTable:AddRow("exp", {
      title = {
        string = GetUIText(COMMON_TEXT, "livelihood_exp_increase")
      },
      value = {
        string = GetValue(prevGradeInfo.expMul, gradeInfo.expMul)
      }
    })
    gettedHeaderTable:AddRow("laborpower", {
      title = {
        string = GetUIText(COMMON_TEXT, "use_labor_power_decrease")
      },
      value = {
        string = GetValue(prevGradeInfo.advantage, gradeInfo.advantage)
      }
    })
    gettedHeaderTable:AddRow("castingTime", {
      title = {
        string = GetUIText(COMMON_TEXT, "casting_time_decrease")
      },
      value = {
        string = GetValue(prevGradeInfo.castAdvantage, gradeInfo.castAdvantage)
      }
    })
    dialog:RegisterStack(gettedHeaderTable)
    if upgradeable then
      local data = {
        type = "warning",
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(SKILL_TEXT, "must_condition_for_upgrade")
      }
      dialog:RegisterStack(W_MODULE:Create("tip", dialog, W_MODULE.TYPES.TEXTBOX, data))
    end
  end
  local OkProc = function()
    datas = {
      selectIdx = SKILL_WND_TAB.ACTABILIBY.index
    }
    ADDON:ShowContent(UIC_SKILL, true, datas)
  end
  dialog:RegisterModuleOkProc("default", OkProc)
  dialog:SetOkButtonString(GetUIText(SKILL_TEXT, "open_skill_ui"))
  function dialog:OnClose()
    X2DialogManager:Delete(DLG_TASK_ACTABILITY_FULL_NOTICE)
  end
  dialog:SetHandler("OnCloseByEsc", dialog.OnClose)
end
X2DialogManager:SetHandler(DLG_TASK_ACTABILITY_FULL_NOTICE, ShowActabilityFullNotice)
local GetAttrStr = function(name, value)
  return string.format("%s %s", locale.attribute(name), GetModifierCalcValue(name, value))
end
local function ShowEvolvingResultNotice(dialog, infoTable)
  dialog:SetTitle(GetCommonText("item_grade_up"))
  dialog:UseExpandWidth()
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  dialog:RegisterStack(W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, data))
  if infoTable.oldGrade ~= infoTable.curGrade then
    local changeData = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "warning_craft_downgrade")
      },
      left = {
        UpdateValueFunc = function(leftValueWidget)
          leftValueWidget:SetText(X2Item:GradeName(infoTable.oldGrade))
          F_COLOR.ApplyTextColor(leftValueWidget, F_COLOR.Hex2Dec(X2Item:GradeColor(infoTable.oldGrade)))
        end
      },
      right = {
        UpdateValueFunc = function(rightValueWidget)
          rightValueWidget:SetText(X2Item:GradeName(infoTable.curGrade))
          F_COLOR.ApplyTextColor(rightValueWidget, F_COLOR.Hex2Dec(X2Item:GradeColor(infoTable.curGrade)))
        end
      }
    }
    dialog:RegisterStack(W_MODULE:Create("changeData", dialog, W_MODULE.TYPES.CHANGE_BOX_A, changeData))
  end
  if #infoTable.add > 0 then
    local gettedHeaderTable = W_MODULE:Create("addTable", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
    })
    dialog:RegisterStack(gettedHeaderTable)
    local valueStr = ""
    for i = 1, #infoTable.add do
      local item = infoTable.add[i]
      valueStr = F_TEXT.SetEnterString(valueStr, GetAttrStr(item.name, item.value))
    end
    gettedHeaderTable:AddRow("addition", {
      title = {
        string = GetCommonText("addition")
      },
      value = {string = valueStr}
    })
  end
  if 0 < infoTable.bonusExp then
    local gettedHeaderTable = W_MODULE:Create("expTable", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
    })
    dialog:RegisterStack(gettedHeaderTable)
    gettedHeaderTable:AddRow("exp", {
      title = {
        string = GetCommonText("exp")
      },
      value = {
        string = GetUIText(COMMON_TEXT, "bonus_evolving_exp", tostring(infoTable.bonusPer), F_TEXT.SetCommaFormat(X2Util:NumberToString(infoTable.bonusExp)))
      }
    })
    F_SOUND.PlayUISound("item_synthesis_result", true)
  end
  if 0 < infoTable.addChance then
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "item_evolving_chance_notify", tostring(infoTable.addChance))
    }
    dialog:RegisterStack(W_MODULE:Create("evolving_chance", dialog, W_MODULE.TYPES.TEXTBOX, textData))
  end
end
X2DialogManager:SetHandler(DLG_TASK_EVOLVING_RESULT_NOTICE, ShowEvolvingResultNotice)
local function ShowReRollEvolvingResultNotice(dialog, infoTable)
  dialog:SetTitle(GetCommonText("change_evolving_effect"))
  dialog:UseExpandWidth()
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "re_roll_evolving_result_body")
  }
  dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, textData))
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  dialog:RegisterStack(W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, data))
  local gettedHeaderTable = W_MODULE:Create("changeTable", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
  })
  dialog:RegisterStack(gettedHeaderTable)
  gettedHeaderTable:AddRow("before", {
    title = {
      string = GetCommonText("evolving_dialog_before_attr_title")
    },
    value = {
      string = GetAttrStr(infoTable.before.name, infoTable.before.value)
    }
  })
  gettedHeaderTable:AddRow("after", {
    title = {
      string = GetCommonText("evolving_dialog_after_attr_title")
    },
    value = {
      string = GetAttrStr(infoTable.after.name, infoTable.after.value),
      colorKey = "blue"
    }
  })
end
X2DialogManager:SetHandler(DLG_TASK_RE_ROLL_EVOLVING_RESULT_NOTICE, ShowReRollEvolvingResultNotice)
local function RequestRaidJointDlgTask(dialog, infoTable)
  dialog:UseExpandWidth()
  dialog:SetTitle(GetCommonText("raid_joint_req_title"))
  local data = {
    title = GetCommonText("raid_joint_req_target"),
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = dialogLayoutPreset.raidJoin
  }
  local gettedHeaderTable = W_MODULE:Create("headerTable", dialog, W_MODULE.TYPES.HEADER_TABLE_B, data)
  dialog:RegisterStack(gettedHeaderTable)
  gettedHeaderTable:AddRow("name", {
    title = {
      string = GetUIText(RAID_TEXT, "raid_owner")
    },
    value = {
      string = infoTable.name
    }
  })
  gettedHeaderTable:AddRow("count", {
    title = {
      string = GetCommonText("raid_member_count")
    },
    value = {
      string = infoTable.memberCount
    }
  })
  local selectLeader = true
  local leaderIndex = 1
  local titleBox = W_MODULE:Create("titleBox", dialog, W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX, {
    titleInfo = {
      title = GetCommonText("raid_joint_res_source")
    },
    [W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = function(radioGroup, index, value)
      selectLeader = index == leaderIndex and true or false
    end
  }, {
    [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {
      {
        text = GetCommonText("raid_joint_owner"),
        image = {
          path = TEXTURE_PATH.HUD,
          key = "crown_gold"
        }
      },
      {
        text = GetCommonText("raid_joint_officer"),
        image = {
          path = TEXTURE_PATH.HUD,
          key = "crown_silver"
        }
      }
    }
  })
  dialog:RegisterStack(titleBox)
  local data = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("raid_joint_warning")
  }
  dialog:RegisterStack(W_MODULE:Create("warning", dialog, W_MODULE.TYPES.TEXTBOX, data))
  function dialog:OkProc()
    X2Team:JointOk(selectLeader)
  end
end
X2DialogManager:SetHandler(DLG_TASK_REQUEST_RAID_JOINT, RequestRaidJointDlgTask)
local DialogEnsembleSuggestHandler = function(wnd, infoTable)
  wnd:SetTitle(X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "ensemblesuggest"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "ensemblesuggest")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_ENSEMBLE_SUGGEST, DialogEnsembleSuggestHandler)
local DialogExpandCharacterCountHandler = function(wnd, infoTable)
  wnd:SetTitle(X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "ask_expand_character_count"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(MSG_BOX_BODY_TEXT, "ask_expand_character_count")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_EXPAND_CHARACTER_COUNT, DialogExpandCharacterCountHandler)
local DialogExpandedCharacterCountHandler = function(wnd, infoTable)
  local content
  if infoTable.result == true then
    content = X2Locale:LocalizeUiText(MSG_BOX_BODY_TEXT, "expanded_character_count")
  else
    content = infoTable.errorMsg
  end
  wnd:SetTitle(X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "expanded_character_count"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = content
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_EXPANDED_CHARACTER_COUNT, DialogExpandedCharacterCountHandler)
local DialogNoticeExpireIndunTicket = function(wnd, infoTable)
  wnd:SetTitle(locale.common.warning)
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(MSG_BOX_BODY_TEXT, "instance_zone_warning")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_NOTICE_EXPIRE_INSTANCE_TICKET, DialogNoticeExpireIndunTicket)
local DialogAskChargeAAPoint = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MONEY_TEXT, "aa_point"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MONEY_TEXT, "ask_charge_aa_point")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_ASK_CHARGE_AA_POINT, DialogAskChargeAAPoint)
local DialogUnpackItemHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "unpack_item_title"))
  local str
  if infoTable.isSoulBound then
    str = GetUIText(MSG_BOX_BODY_TEXT, "soul_bound_unpack_item_body")
  else
    str = GetUIText(MSG_BOX_BODY_TEXT, "unpack_item_body")
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = str
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_ITEM_UNPACK, DialogUnpackItemHandler)
local DialogZonePermissionExpelledHandler = function(wnd, infoTable)
  wnd:SetTitle(GetCommonText("zp_out_title"))
  local str = ""
  if infoTable.reason == 1 then
    str = GetCommonText("zp_out_text_level")
  elseif infoTable.reason == 2 then
    str = GetCommonText("zp_out_text_idle")
  elseif infoTable.reason == 3 then
    str = GetCommonText("zp_out_text_quest")
  else
    str = GetUIText(COMMON_TEXT, "zp_out_text_faction", X2Unit:GetFactionName("player"))
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = str
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_ZONE_PERMISSION_EXPELLED, DialogZonePermissionExpelledHandler)
local CreateEquipSlotReinForceLevelWidget = function(id, parent)
  value = parent:CreateChildWidget("textbox", id, 0, false)
  local arrowInset = 20
  local valueWidth = (parent:GetWidth() - parent.arrow:GetWidth() - arrowInset * 2) / 2
  value:SetExtent(valueWidth, FONT_SIZE.LARGE)
  value.style:SetFontSize(FONT_SIZE.LARGE)
  value.style:SetColorByKey("default")
  return value
end
local function DialogEquipSlotReinforceLevelUpHandler(wnd, infoTable)
  wnd:SetTitle(GetCommonText("equip_slot_reinforce_msg_levelup_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "equip_slot_reinforce_msg_levelup_desc", GetSlotText(infoTable.equipSlot))
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local changeData = {
    titleInfo = {
      title = X2Locale:LocalizeUiText(COMMON_TEXT, "changes")
    },
    left = {
      UpdateValueFunc = function(leftValueWidget)
        leftValueWidget:SetText(F_TEXT.GetEquipReinforceLevelString(infoTable.level))
      end
    },
    right = {
      UpdateValueFunc = function(rightValueWidget)
        rightValueWidget:SetText(F_TEXT.GetEquipReinforceLevelString(infoTable.level + 1))
      end
    }
  }
  wnd:RegisterStack(W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.CHANGE_BOX_A, changeData, {
    [W_MODULE.ATTRIBUTE.CREATE_VALUE_FUNC] = {
      left = function(id, parent)
        return CreateEquipSlotReinForceLevelWidget(id, parent)
      end,
      right = function(id, parent)
        return CreateEquipSlotReinForceLevelWidget(id, parent)
      end
    }
  }))
  local itemData = {
    itemInfo = X2Item:GetItemInfoByType(infoTable.itemType),
    stack = {
      infoTable.has,
      infoTable.count
    }
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
end
X2DialogManager:SetHandler(DLG_TASK_EQUIP_SLOT_REINFORCE_LEVEL_UP, DialogEquipSlotReinforceLevelUpHandler)
local DialogAskExitIndunHandler = function(wnd)
  wnd:SetTitle(GetCommonText("exit_indun_dlg_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("exit_indun_dlg_desc")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_ASK_EXIT_INDUN, DialogAskExitIndunHandler)
local DialogReportBadworduserHandler = function(wnd, infoTable)
  wnd:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "report_badword_user"))
  local textContext
  if infoTable.done == true then
    textContext = X2Locale:LocalizeUiText(TRIAL_TEXT, "report_badword_user_success")
  else
    textContext = X2Locale:LocalizeUiText(COMMON_TEXT, "report_badword_user_content", infoTable.charName, tostring(infoTable.max), tostring(infoTable.count))
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = textContext
  }
  local textboxWidget = wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  function textboxWidget:Satisfy()
    return infoTable.done == true or infoTable.count < infoTable.max
  end
end
X2DialogManager:SetHandler(DLG_TASK_REPORT_BADWORD_USER, DialogReportBadworduserHandler)
local DialogDisbandSquad = function(wnd)
  wnd:SetTitle(GetCommonText("squad_disband_dlg_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("squad_disband_dlg_content")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_DISBAND_SQUAD, DialogDisbandSquad)
local DialogDisbandSquadInRecruitList = function(wnd)
  wnd:SetTitle(GetCommonText("squad_disband_recruit_list_dlg_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("squad_disband_recruit_list_dlg_content")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_DISBAND_SQUAD_IN_RECRUIT_LIST, DialogDisbandSquadInRecruitList)
local function DialogItemEvolvingConfirm(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(GetCommonText("change_evolving_effect"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("item_evolving_confirm")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData)
  wnd:RegisterStack(itemIcon)
  local gettedHeaderTable = W_MODULE:Create("changeTable", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
  })
  wnd:RegisterStack(gettedHeaderTable)
  gettedHeaderTable:AddRow("before", {
    title = {
      string = GetCommonText("evolving_dialog_before_attr_title")
    },
    value = {
      string = GetAttrStr(infoTable.beforeChange.name, infoTable.beforeChange.value)
    }
  })
  gettedHeaderTable:AddRow("after", {
    title = {
      string = GetCommonText("evolving_dialog_after_attr_title")
    },
    value = {
      string = GetAttrStr(infoTable.afterChange.name, infoTable.afterChange.value),
      colorKey = "blue"
    }
  })
  local remainTime = W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = infoTable.remainTime
  })
  wnd:RegisterStack(remainTime)
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("item_evolving_cancel_info")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox_cancel_info", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_ITEM_EVOLVING_CONFIRM, DialogItemEvolvingConfirm)
local DialogJoinInstantGameHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "Battlefield_entrance"))
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(MSG_BOX_BODY_TEXT, "ask_to_join_instant_game", infoTable.name)
  }))
  local showTime = infoTable.autoCancelTime
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = showTime
  }))
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "ask_to_join_instant_game_dialog_guide_desc")
  }))
end
X2DialogManager:SetHandler(DLG_TASK_JOIN_INSTANT_GAME, DialogJoinInstantGameHandler)
local DialogInviteJuryHandler = function(wnd, infoTable)
  wnd:SetTitle(X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "ask_invite_jury"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(MSG_BOX_BODY_TEXT, "ask_invite_jury", infoTable.defendantName)
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  AddUISaveHandlerByKey("invite_jury_popup", wnd)
  wnd:ApplyLastWindowOffset()
end
X2DialogManager:SetHandler(DLG_TASK_INVITE_JURY, DialogInviteJuryHandler)
local DialogImprisionOrTrialHandler = function(wnd, infoTable)
  wnd:SetTitle(X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "ask_imprison_trial"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(MSG_BOX_BODY_TEXT, "ask_imprison_trial")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local bodyData = {
    titleInfo = {
      title = GetCommonText("imprison_trial_body_title")
    },
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "imprison_trial_body_msg")
  }
  wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, bodyData))
  local warningData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("imprison_trial_warning", tostring(infoTable.jailMinutes))
  }
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, warningData))
end
X2DialogManager:SetHandler(DLG_TASK_IMPRISION_OR_TRIAL, DialogImprisionOrTrialHandler)
local DialogJoinFamilyHandler = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "ask_family_invite"))
  local content = ""
  if infoTable.familyTitle == "" then
    content = GetCommonText("family_invitee_content", infoTable.invitorName)
  else
    content = X2Locale:LocalizeUiText(MSG_BOX_BODY_TEXT, "ask_family_invite", infoTable.invitorName, infoTable.familyTitle)
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = content
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_JOIN_FAMILY, DialogJoinFamilyHandler)
local function DialogIndunEntrance(wnd, infoTable)
  local title = ""
  local content = ""
  local countStr = ""
  local showItemIcon = false
  if dialogLayoutPreset.indunEntranceUseExpand then
    wnd:UseExpandWidth()
  end
  if infoTable.visitCount < infoTable.maxEnterCount then
    title = GetUIText(COMMON_TEXT, "indun_entrance_title")
    content = GetUIText(COMMON_TEXT, "indun_entrance_question", infoTable.zoneName)
    if X2Player:GetFeatureSet().indunDailyLimit then
      if infoTable.maxEnterCount == 1000 then
        countStr = GetUIText(COMMON_TEXT, "indun_entrance_daily_count_unlimited")
      else
        countStr = GetUIText(COMMON_TEXT, "indun_entrance_daily_count", tostring(infoTable.visitCount), tostring(infoTable.maxEnterCount))
      end
    end
  else
    if infoTable.maxEnterCount == 0 then
      reset = ""
      title = GetUIText(COMMON_TEXT, "indun_entrance_title")
      content = GetUIText(COMMON_TEXT, "indun_entrance_question", infoTable.zoneName)
    else
      title = GetUIText(COMMON_TEXT, "indun_entrance_item_title")
      content = GetUIText(COMMON_TEXT, "indun_entrance_item_question", infoTable.zoneName, tostring(infoTable.maxEnterCount))
    end
    showItemIcon = true
  end
  wnd:SetTitle(title)
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = content
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local gettedHeaderTable = W_MODULE:Create("condition", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
  })
  wnd:RegisterStack(gettedHeaderTable)
  local conditionStr = string.format("%s - %s", GetLevelToString(infoTable.minLevel), GetLevelToString(infoTable.maxLevel))
  if infoTable.party then
    conditionStr = string.format("%s, %s", conditionStr, GetUIText(CHAT_CHANNEL_TEXT, "party"))
  end
  gettedHeaderTable:AddRow("level", {
    title = {
      string = GetUIText(COMMON_TEXT, "indun_entrance_condition")
    },
    value = {string = conditionStr}
  })
  gettedHeaderTable:AddRow("maxPlayer", {
    title = {
      string = GetUIText(COMMON_TEXT, "indun_entrance_max_player")
    },
    value = {
      string = tostring(infoTable.maxPlayer)
    }
  })
  if showItemIcon then
    local itemData = {
      itemInfo = infoTable.itemInfo,
      stack = {
        infoTable.haveItemCount,
        1
      }
    }
    wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
  end
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "indun_entrance_reset")
  }
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  if countStr ~= "" then
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = countStr
    }
    wnd:RegisterStack(W_MODULE:Create("count", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  local events = {
    INTERACTION_END = function()
      X2DialogManager:OnCancel(wnd:GetId())
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_INDUN_ENTRANCE, DialogIndunEntrance)
function ShowDeclarationExpeditionWarDialog(unitId, name, money)
  local function DialogHandler(wnd)
    function wnd:OkProc()
      X2Faction:DeclareExpeditionWar(unitId, money)
    end
    wnd:SetTitle(GetCommonText("declare_expedition_war"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ask_declare_expedition_war", name)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local itemData = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = X2Player:GetFeatureSet().aaPoint and CURRENCY_AA_POINT or CURRENCY_GOLD,
      [W_MODULE.ATTRIBUTE.VALUE] = tostring(money)
    }
    wnd:RegisterStack(W_MODULE:Create("money", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, itemData))
    local textData = {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("alert_declaration_cost_per_expedition_war")
    }
    wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
UIParent:SetEventHandler("EXPEDITION_WAR_DECLARATION_MONEY", ShowDeclarationExpeditionWarDialog)
local DialogEnterBeautyShopHandler = function(wnd, infoTable)
  wnd:SetSounds("dialog_enter_beautyshop")
  wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "enter_beautyshop_title"))
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "enter_beautyshop_body")
  }))
  wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
    titleInfo = {type = "caution"},
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "enter_beautyshop_caution")
  }))
end
X2DialogManager:SetHandler(DLG_TASK_CONFIRM_ENTER_BEAUTYSHOP, DialogEnterBeautyShopHandler)
local DialogActiveHeirSkillHandler = function(wnd)
  wnd:SetTitle(GetCommonText("active_heir_skill_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "active_heir_skill_dialog_content")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_ACTIVE_HEIR_SKILL, DialogActiveHeirSkillHandler)
local GetLaborPowerTypeString = function(kind)
  local laborPowerStr = {
    GetCommonText("account_labor_power"),
    GetCommonText("local_labor_power")
  }
  if laborPowerStr[kind] == nil then
    return ""
  end
  return laborPowerStr[kind]
end
local function DialogRechargeLaborPowerByItemHandler(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(GetCommonText("recharge_lp_by_item_title"))
  local laborPowerName = GetLaborPowerTypeString(infoTable.kind)
  local topTextData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("recharge_lp_by_item_dialog_content")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, topTextData))
  local itemInfo = infoTable.itemInfo
  local itemData = {
    itemInfo = itemInfo,
    stack = {
      X2Bag:GetCountInBag(itemInfo.itemType),
      1
    }
  }
  wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
  local gettedHeaderTable = W_MODULE:Create("headerTable", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
  })
  wnd:RegisterStack(gettedHeaderTable)
  gettedHeaderTable:AddRow("account_labor", {
    title = {string = laborPowerName},
    value = {
      string = F_TEXT.SetSlashFormat(F_TEXT.SetCommaFormat(infoTable.lp, true), F_TEXT.SetCommaFormat(infoTable.maxLp, true))
    }
  })
  gettedHeaderTable:AddRow("recharge_labor", {
    title = {
      string = GetCommonText("recharge_labor_power")
    },
    value = {
      string = F_TEXT.SetCommaFormat(infoTable.rechargeLp, true)
    }
  })
  local ratioColorKey
  local ratio = infoTable.ratio * 100
  if ratio > infoTable.normal then
    ratioColorKey = "green"
  elseif ratio > infoTable.bad then
    ratioColorKey = "orange"
  else
    ratioColorKey = "red"
  end
  gettedHeaderTable:AddRow("recharge_ratio", {
    title = {
      string = GetCommonText("recharged_lp_efficiency")
    },
    value = {
      string = string.format("%d%%", ratio),
      colorKey = ratioColorKey
    }
  })
  gettedHeaderTable:AddRow("recharged_labor", {
    title = {
      string = GetCommonText("recharged_labor_power")
    },
    value = {
      string = F_TEXT.SetSlashFormat(F_TEXT.SetCommaFormat(infoTable.rechargedLp, true), F_TEXT.SetCommaFormat(infoTable.maxRechargedLp, true))
    }
  })
  local tailTextData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText("recharge_lp_by_item_dialog_tail", laborPowerName)
  }
  wnd:RegisterStack(W_MODULE:Create("tailTextbox", wnd, W_MODULE.TYPES.TEXTBOX, tailTextData))
end
X2DialogManager:SetHandler(DLG_TASK_RECHARGE_LP_BY_ITEM, DialogRechargeLaborPowerByItemHandler)
local function DialogRechargeLaborPowerWarringHandler(wnd, infoTable)
  wnd:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "recharge_lp_by_item_title"))
  local laborPowerName = GetLaborPowerTypeString(infoTable.kind)
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "recharge_lp_warning_dialog_content", laborPowerName)
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
end
X2DialogManager:SetHandler(DLG_TASK_RECHARGE_LP_WARRING, DialogRechargeLaborPowerWarringHandler)
local function DialogLoginDeniedHandler(wnd, infoTable)
  local timeLimit = 0
  if (infoTable.reason == "bad_secure_card_response" or infoTable.reason == "bad_otp_reponse") and 0 < #infoTable.sParams then
    timeLimit = tonumber(infoTable.sParams[1])
  end
  local content = ""
  if infoTable.content == "" then
    if 0 < infoTable.nParams then
      content = X2Locale:LocalizeUiText(LOGIN_ERROR, infoTable.reason, infoTable.sParams)
    else
      content = X2Locale:LocalizeUiText(LOGIN_ERROR, infoTable.reason)
    end
  end
  if content ~= "" then
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = content
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  if timeLimit > 0 then
    wnd:RegisterStack(W_MODULE:Create("question", wnd, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "secure_card_fail_notice", F_COLOR.GetColor("medium_brown", true), redHexColor)
    }))
    local showTime = timeLimit * 1000
    wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
      [W_MODULE.ATTRIBUTE.TIME] = showTime
    }))
    wnd:RegisterStack(W_MODULE:Create("questionWarning", wnd, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "secure_card_fail_warning", redHexColor)
    }))
  end
end
X2DialogManager:SetHandler(DLG_TASK_AUTH_LOGIN_DENIED, DialogLoginDeniedHandler)
local DialogWarnCraftItemHandler = function(wnd, infoTable)
  wnd:SetTitle(locale.common.warning)
  if infoTable.warningGrade ~= nil then
    do
      local materialGrade = infoTable.warningGrade.materialGrade
      local resultGrade = infoTable.warningGrade.resultGrade
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "warning_craft_grade")
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      local itemData = {
        itemInfo = infoTable.itemInfo[1],
        stack = 1
      }
      wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
      local changeData = {
        titleInfo = {
          title = GetUIText(COMMON_TEXT, "warning_craft_downgrade")
        },
        left = {
          UpdateValueFunc = function(leftValueWidget)
            leftValueWidget:SetText(materialGrade.grade)
            F_COLOR.ApplyTextColor(leftValueWidget, F_COLOR.Hex2Dec(materialGrade.gradeColor))
          end
        },
        right = {
          UpdateValueFunc = function(rightValueWidget)
            rightValueWidget:SetText(resultGrade.grade)
            F_COLOR.ApplyTextColor(rightValueWidget, F_COLOR.Hex2Dec(resultGrade.gradeColor))
          end
        }
      }
      wnd:RegisterStack(W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.CHANGE_BOX_A, changeData))
      local textData = {
        type = "warning",
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "warning_craft_grade_desc")
      }
      wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      return
    end
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "warning_remove")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local processedIconData = {}
  for i, v in pairs(infoTable.itemInfo) do
    local data = {info = v, stack = 1}
    table.insert(processedIconData, data)
  end
  local iconGroupData = {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "material_list")
    },
    iconGroupInfo = {iconInfo = processedIconData}
  }
  wnd:RegisterStack(W_MODULE:Create("iconGroup", wnd, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, iconGroupData))
  local titleBoxData = {
    titleInfo = {type = "caution"},
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, string.format("%s%s", "item_remove_warning_in_dialog_when_use_item", infoTable.warningFlag))
  }
  wnd:RegisterStack(W_MODULE:Create("titlBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, titleBoxData))
end
X2DialogManager:SetHandler(DLG_TASK_WARN_CRAFT_ITEM, DialogWarnCraftItemHandler)
local DialogEvolvingWarningHandler = function(wnd, infoTable)
  wnd:SetTitle(locale.common.warning)
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "evolving_dlg_info1")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local processedIconData = {}
  for i, v in pairs(infoTable.slotInfos) do
    local data = {info = v, stack = 1}
    table.insert(processedIconData, data)
  end
  local data = {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "material_list")
    },
    iconGroupInfo = {iconInfo = processedIconData}
  }
  wnd:RegisterStack(W_MODULE:Create("iconGroup", wnd, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, data))
  local titleBoxData = {
    titleInfo = {type = "caution"},
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "item_remove_warning_in_dialog_when_use_item")
  }
  wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, titleBoxData))
end
X2DialogManager:SetHandler(DLG_TASK_ITEM_EVOLVING_WARNING, DialogEvolvingWarningHandler)
local ShowItemElementResultNotice = function(dialog, infoTable)
  dialog:SetTitle(GetCommonText("item_element_result"))
  dialog:UseExpandWidth()
  local data = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  dialog:RegisterStack(W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, data))
  local changeData = {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "item_element_level_changed")
    },
    left = {
      UpdateValueFunc = function(leftValueWidget)
        leftValueWidget:SetText(string.format("Lv.%d", infoTable.oldElementLevel))
      end
    },
    right = {
      UpdateValueFunc = function(rightValueWidget)
        rightValueWidget:SetText(string.format("Lv.%d", infoTable.curElementLevel))
      end
    }
  }
  dialog:RegisterStack(W_MODULE:Create("changeData", dialog, W_MODULE.TYPES.CHANGE_BOX_A, changeData))
end
X2DialogManager:SetHandler(DLG_TASK_ITEM_ELEMENT_RESULT_NOTICE, ShowItemElementResultNotice)
local function DialogRaidAppliciantAccept(dialog, infoTable)
  dialog:UseExpandWidth()
  local titleStr = ""
  local subTypeCategory = ""
  if infoTable.isSiegeRaidTeam then
    titleStr = GetCommonText("siege_raid_join")
    subTypeCategory = GetCommonText("siege_raid_type")
  else
    titleStr = GetCommonText("raid_join")
    subTypeCategory = GetCommonText("raid_type")
  end
  dialog:SetTitle(titleStr)
  local gettedHeaderTable = W_MODULE:Create("headerTable", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = dialogLayoutPreset.raidAppliciantAccept
  })
  dialog:RegisterStack(gettedHeaderTable)
  gettedHeaderTable:AddRow("category", {
    title = {string = subTypeCategory},
    value = {
      string = infoTable.subTypeName
    }
  })
  gettedHeaderTable:AddRow("level", {
    title = {
      string = GetCommonText("raid_level_limit")
    },
    value = {
      string = GetLevelToString(infoTable.subTypeLevel, nil, nil, true)
    }
  })
  gettedHeaderTable:AddRow("gearPoint", {
    title = {
      string = GetCommonText("raid_gear_point_limit")
    },
    value = {
      string = string.format("%s", infoTable.subTypeGearPoint)
    }
  })
  gettedHeaderTable:AddRow("time", {
    title = {
      string = GetCommonText("raid_departure_time")
    },
    value = {
      string = locale.time.GetDateToDateFormat(infoTable, FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE):match("^%s*(.-)%s*$")
    }
  })
  gettedHeaderTable:AddRow("ownerLevel", {
    title = {
      string = GetCommonText("raid_recruit_owner_level")
    },
    value = {
      string = GetLevelToString(infoTable.ownerLevel, nil, nil, true)
    }
  })
  gettedHeaderTable:AddRow("ownerName", {
    title = {
      string = GetCommonText("raid_recruit_owner_name")
    },
    value = {
      string = infoTable.ownerName
    }
  })
  local showTime = 60000
  dialog:RegisterStack(W_MODULE:Create("remainTime", dialog, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = showTime
  }))
  function dialog:OkProc()
    X2Team:RaidApplicantAcceptReply(infoTable.ownerId, true, infoTable.role)
  end
  function dialog:CancelProc()
    X2Team:RaidApplicantAcceptReply(infoTable.ownerId, false, infoTable.role)
  end
  function dialog:TimeOutProc()
    dialog:CancelProc()
  end
end
X2DialogManager:SetHandler(DLG_TASK_RAID_APPLICANT_ACCEPT, DialogRaidAppliciantAccept)
local DialogBindButler = function(dialog)
  dialog:UseExpandWidth()
  dialog:SetTitle(GetCommonText("bind_butler"))
  local titleBoxData = {
    titleInfo = {type = "caution"},
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(BUTLER, "caution_bind_butler")
  }
  dialog:RegisterStack(W_MODULE:Create("titleBox", dialog, W_MODULE.TYPES.SCROLL_TITLE_BOX, titleBoxData))
end
X2DialogManager:SetHandler(DLG_TASK_BIND_BUTLER, DialogBindButler)
local GetConvertingPosString = function(posInfo)
  return tostring(table.concat(posInfo, " < "))
end
local function DialogExpeditionSummonSuggestHandler(wnd, infoTable)
  local result = false
  local showTime = 60000
  local summonerName = infoTable.name
  local summonerLocation = GetConvertingPosString(infoTable.zoneInfo)
  local zoneId = infoTable.zoneId
  local x = infoTable.posX
  local y = infoTable.posY
  local z = infoTable.posZ
  if dialogLayoutPreset.expeiditonSummonUseExpand then
    wnd:UseExpandWidth()
  end
  wnd:SetUILayer("game")
  wnd:SetTitle(GetUIText(COMMON_TEXT, "expedition_summon"))
  wnd:SetWindowModal(false)
  wnd:RegisterStack(W_MODULE:Create("question", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition_summon_move")
  }))
  local summonerTable = W_MODULE:Create("summoner", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = dialogLayoutPreset.leftWidthPresetExpeditionSummon
  })
  wnd:RegisterStack(summonerTable)
  summonerTable:AddRow("summonerName", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_summoner")
    },
    value = {
      string = string.format("%s", summonerName)
    }
  })
  summonerTable:AddRow("summonerLocation", {
    title = {
      string = GetUIText(COMMON_TEXT, "location")
    },
    value = {string = summonerLocation}
  })
  local mapBtn = W_MODULE:Create("mapBtn", wnd, W_MODULE.TYPES.BUTTON_SET, {})
  wnd:RegisterStack(mapBtn)
  mapBtn:AddButton("mapBtn", {
    text = GetUIText(COMMON_TEXT, "look_map"),
    clickFunc = function()
      worldmap:ToggleMapWithLocation(zoneId, x, y, z)
    end,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER
  })
  wnd:RegisterStack(W_MODULE:Create("notice", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "team_summon_caution")
    },
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition_summon_notice")
  }))
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = showTime
  }))
  local checkBtn = W_MODULE:Create("checkBtn", wnd, W_MODULE.TYPES.CHECKBOX, {
    text = GetUIText(COMMON_TEXT, "expedition_summon_not_open")
  })
  wnd:RegisterStack(checkBtn)
  local function OnHide()
    local checked = checkBtn:GetData()
    if checked then
      X2Faction:RequestExpeditionSummonNotRecv(checked)
    end
    if result == true and X2Player:PlayerInCombat() == true then
      AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "IMPOSSIBLE_COMBAT_STATE"))
      return
    end
    X2Faction:RequestExpeditionSummonReply(result, summonerName)
  end
  wnd:SetHandler("OnHide", OnHide)
  function wnd:OkProc()
    result = true
  end
end
X2DialogManager:SetHandler(DLG_TASK_EXPEDITION_SUMMON_SUGGEST, DialogExpeditionSummonSuggestHandler)
local function DialogRerollEvolvinChanceOverHandler(wnd, infoTable)
  if dialogLayoutPreset.rerollEvolvingUseExpand then
    wnd:UseExpandWidth()
  end
  wnd:SetTitle(locale.common.warning)
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "reroll_chance_dlg_info")
  }
  wnd:RegisterStack(W_MODULE:Create("descText", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local chanceInfo = W_MODULE:Create("chanceInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
  })
  wnd:RegisterStack(chanceInfo)
  chanceInfo:AddRow("cur_chance_count", {
    title = {
      string = GetCommonText("reroll_chance_dlg_cur_chance")
    },
    value = {
      string = string.format("%d", infoTable.curChance)
    }
  })
  chanceInfo:AddRow("add_chance_count", {
    title = {
      string = GetCommonText("reroll_chance_dlg_add_chance")
    },
    value = {
      string = string.format("%s", infoTable.addChance),
      colorKey = "green"
    }
  })
  chanceInfo:AddRow("max_chance_count", {
    title = {
      string = GetCommonText("reroll_chance_dlg_max_chance")
    },
    value = {
      string = string.format("%d", infoTable.maxChance)
    }
  })
  local warningText = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "reroll_chance_dlg_warning")
  }
  wnd:RegisterStack(W_MODULE:Create("warningText", wnd, W_MODULE.TYPES.TEXTBOX, warningText))
  local localData = X2Time:GetLocalDate()
  local checkData = {
    text = X2Locale:LocalizeUiText(COMMON_TEXT, "hide_window"),
    stamp = {
      key = infoTable.stampKey,
      subKey = string.format("%s-%s-%s", localData.year, localData.month, localData.day)
    }
  }
  wnd:RegisterStack(W_MODULE:Create("dailyHideCheck", wnd, W_MODULE.TYPES.CHECKBOX, checkData))
end
X2DialogManager:SetHandler(DLG_TASK_ITEM_REROLL_CHANCE_OVER, DialogRerollEvolvinChanceOverHandler)
local DialogChangeResolutionHandler = function(wnd)
  wnd:SetTitle(X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "ask_keep_config"))
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(MSG_BOX_BODY_TEXT, "ask_keep_config")
  }))
  local WAIT_TIME = 15000
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = WAIT_TIME
  }))
end
X2DialogManager:SetHandler(DLG_TASK_CONFIRM_CHANGE_RESOLUTION, DialogChangeResolutionHandler)
local DialogTeamJointResponse = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "raid_joint_req_title"))
  local datareq = {
    title = GetCommonText("raid_joint_res_target"),
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
  }
  local gettedHeaderTableReq = W_MODULE:Create("headerTableReq", wnd, W_MODULE.TYPES.HEADER_TABLE_B, datareq)
  wnd:RegisterStack(gettedHeaderTableReq)
  gettedHeaderTableReq:AddRow("name", {
    title = {
      string = GetUIText(RAID_TEXT, "raid_owner")
    },
    value = {
      string = infoTable.name
    }
  })
  gettedHeaderTableReq:AddRow("count", {
    title = {
      string = GetCommonText("raid_member_count")
    },
    value = {
      string = infoTable.memberCount
    }
  })
  gettedHeaderTableReq:AddRow("role", {
    title = {
      string = GetCommonText("raid_joint_setted_role")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local reqIcon = rowFrame:CreateDrawable(TEXTURE_PATH.HUD, "crown_gold", "artwork")
        reqIcon:AddAnchor("LEFT", rowFrame, "RIGHT", 17, 0)
        reqIcon:SetTextureInfo(infoTable.leader and "crown_silver" or "crown_gold")
        local reqContext = rowFrame:CreateChildWidget("label", "reqContext", 0, true)
        reqContext:SetExtent(220, FONT_SIZE.MIDDLE)
        reqContext.style:SetFontSize(FONT_SIZE.MIDDLE)
        reqContext.style:SetAlign(ALIGN_LEFT)
        reqContext:AddAnchor("LEFT", reqIcon, "RIGHT", 5, 0)
        reqContext:SetText(infoTable.leader and GetCommonText("raid_joint_officer") or GetCommonText("raid_joint_owner"))
        reqContext.style:SetColorByKey("default")
        return reqIcon
      end
    }
  })
  local datares = {
    title = GetCommonText("raid_joint_res_source"),
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
  }
  local gettedHeaderTableRes = W_MODULE:Create("headerTableRes", wnd, W_MODULE.TYPES.HEADER_TABLE_B, datares)
  wnd:RegisterStack(gettedHeaderTableRes)
  local myTeamOwnerIndex = X2Team:GetOwnerIndex(X2Team:GetMyTeamJointOrder())
  gettedHeaderTableRes:AddRow("name", {
    title = {
      string = GetUIText(RAID_TEXT, "raid_owner")
    },
    value = {
      string = X2Team:GetTeamMemberName(X2Team:GetMyTeamJointOrder(), myTeamOwnerIndex)
    }
  })
  gettedHeaderTableRes:AddRow("count", {
    title = {
      string = GetCommonText("raid_member_count")
    },
    value = {
      string = X2Team:CountTeamMembers(X2Team:GetMyTeamJointOrder())
    }
  })
  gettedHeaderTableRes:AddRow("role", {
    title = {
      string = GetCommonText("raid_joint_setted_role")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local resIcon = rowFrame:CreateDrawable(TEXTURE_PATH.HUD, "crown_gold", "artwork")
        resIcon:AddAnchor("LEFT", rowFrame, "RIGHT", 17, 0)
        resIcon:SetTextureInfo(infoTable.leader and "crown_gold" or "crown_silver")
        local resContext = rowFrame:CreateChildWidget("label", "resContext", 0, true)
        resContext:SetExtent(220, FONT_SIZE.MIDDLE)
        resContext.style:SetFontSize(FONT_SIZE.MIDDLE)
        resContext.style:SetAlign(ALIGN_LEFT)
        resContext:AddAnchor("LEFT", resIcon, "RIGHT", 5, 0)
        resContext:SetText(infoTable.leader and GetCommonText("raid_joint_owner") or GetCommonText("raid_joint_officer"))
        resContext.style:SetColorByKey("default")
        return resIcon
      end
    }
  })
  local REPLY_TIMEOUT = 60000
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = REPLY_TIMEOUT
  }))
  local dataWarring = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("raid_joint_warning")
  }
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, dataWarring))
  function wnd:OkProc()
    X2Team:JointOk(infoTable.leader)
  end
  function wnd:CancelProc()
    X2Team:JointCancel(infoTable.leader, false)
  end
  function wnd:TimeOutProc()
    X2Team:JointCancel(infoTable.leader, true)
  end
end
X2DialogManager:SetHandler(DLG_TASK_RESOPONSE_RAID_JOINT, DialogTeamJointResponse)
local function DialogTeamSummonSuggest(wnd, infoTable)
  local result = false
  wnd:SetTitle(GetUIText(COMMON_TEXT, "team_summon"))
  wnd:SetWindowModal(false)
  wnd:RegisterStack(W_MODULE:Create("question", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("team_summon_move")
  }))
  local summonerTable = W_MODULE:Create("summoner", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = dialogLayoutPreset.leftWidthPresetTeamsummon
  })
  wnd:RegisterStack(summonerTable)
  summonerTable:AddRow("summonerName", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_summoner")
    },
    value = {
      string = infoTable.name
    }
  })
  summonerTable:AddRow("summonerLocation", {
    title = {
      string = GetUIText(COMMON_TEXT, "location")
    },
    value = {
      string = GetConvertingPosString(infoTable.zoneInfo)
    }
  })
  local mapBtn = W_MODULE:Create("mapBtn", wnd, W_MODULE.TYPES.BUTTON_SET, {})
  wnd:RegisterStack(mapBtn)
  mapBtn:AddButton("mapBtn", {
    text = GetUIText(COMMON_TEXT, "look_map"),
    clickFunc = function()
      worldmap:ToggleMapWithLocation(infoTable.zoneId, infoTable.pos_x, infoTable.pos_y, infoTable.pos_z)
    end,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER
  })
  wnd:RegisterStack(W_MODULE:Create("notice", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "team_summon_caution")
    },
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "team_summon_notice")
  }))
  local showTime = 60000
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = showTime
  }))
  local checkBtn = W_MODULE:Create("checkBtn", wnd, W_MODULE.TYPES.CHECKBOX, {
    text = GetUIText(COMMON_TEXT, "expedition_summon_not_open")
  })
  wnd:RegisterStack(checkBtn)
  local function OnHide()
    local checked = checkBtn:GetData()
    if checked then
      X2Team:RequestSummonNotRecv(checked)
    end
    if result == true and X2Player:PlayerInCombat() == true then
      AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "IMPOSSIBLE_COMBAT_STATE"))
      return
    end
    X2Team:RequestSummonReply(result, infoTable.name)
  end
  wnd:SetHandler("OnHide", OnHide)
  function wnd:OkProc()
    result = true
  end
end
X2DialogManager:SetHandler(DLG_TASK_TEAM_SUMMON_SUGGEST, DialogTeamSummonSuggest)
local function DialogMobilizationOrderHandler(wnd, infoTable)
  local MOBILIZATION_ORDER_RESULT = {
    ACCEPT = 1,
    CANCEL = 2,
    TIME_OVER = 3
  }
  local result = MOBILIZATION_ORDER_RESULT.CANCEL
  wnd:UseExpandWidth()
  wnd:SetTitle(GetCommonText("mobilization_order"))
  wnd:SetWindowModal(false)
  wnd:RegisterStack(W_MODULE:Create("question", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "mobilization_order_question")
  }))
  local summonerTable = W_MODULE:Create("summoner", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = dialogLayoutPreset.leftWidthPresetMobilizationOrder
  })
  wnd:RegisterStack(summonerTable)
  summonerTable:AddRow("summonerName", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_summoner")
    },
    value = {
      string = infoTable.heroName
    }
  })
  summonerTable:AddRow("condition", {
    title = {
      string = GetUIText(COMMON_TEXT, "issuance_of_mobilization_order_condition")
    },
    value = {
      string = GetCommonText("issuance_of_mobilization_order_condition_text", tostring(infoTable.limitLevel), tostring(infoTable.limitLeadershipPoint))
    }
  })
  summonerTable:AddRow("summonerLocation", {
    title = {
      string = GetUIText(COMMON_TEXT, "issuance_of_mobilization_order_location")
    },
    value = {
      string = infoTable.zoneGroupName
    }
  })
  wnd:RegisterStack(W_MODULE:Create("notice", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "team_summon_caution")
    },
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "mobilization_order_notice")
  }))
  local showTime = 60000
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = showTime
  }))
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "mobilization_order_question_warning"),
    type = "warning"
  }))
  local checkBtn = W_MODULE:Create("checkBtn", wnd, W_MODULE.TYPES.CHECKBOX, {
    text = GetCommonText("issuance_of_mobilization_order_not_daily")
  })
  wnd:RegisterStack(checkBtn)
  local function OnHide()
    local checked = checkBtn:GetData()
    if checked then
      X2Faction:RequestMobilizationOrderNotRecv(checked)
    end
    X2Faction:RequestMobilizationOrder(result, infoTable.heroId, infoTable.zoneGroupType)
  end
  wnd:SetHandler("OnHide", OnHide)
  function wnd:CancelProc()
    X2Faction:RequestMobilizationOrder(MOBILIZATION_ORDER_RESULT.CANCEL, infoTable.heroId, infoTable.zoneGroupType)
  end
  function wnd:TimeOutProc()
    X2Faction:RequestMobilizationOrder(MOBILIZATION_ORDER_RESULT.TIME_OVER, infoTable.heroId, infoTable.zoneGroupType)
  end
  function wnd:OkProc()
    if X2Player:PlayerInCombat() == true then
      AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "IMPOSSIBLE_COMBAT_STATE"))
      return
    end
    X2Faction:RequestMobilizationOrder(MOBILIZATION_ORDER_RESULT.ACCEPT, infoTable.heroId, infoTable.zoneGroupType)
  end
  AddUISaveHandlerByKey("mobilization_order_popup", wnd)
  wnd:ApplyLastWindowOffset()
end
X2DialogManager:SetHandler(DLG_TASK_MOBILIZATION_ORDER, DialogMobilizationOrderHandler)
local function DialogMobilizationOrderCallHandler(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(GetCommonText("issuance_of_mobilization_order"))
  wnd:RegisterStack(W_MODULE:Create("inform", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "issuance_of_mobilization_order_question")
  }))
  local contentTable = wnd:RegisterStack(W_MODULE:Create("content", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = dialogLayoutPreset.leftWidthPresetMobilizationOrder
  }))
  contentTable:AddRow("condition", {
    title = {
      string = GetUIText(COMMON_TEXT, "issuance_of_mobilization_order_condition")
    },
    value = {
      string = GetUIText(COMMON_TEXT, "issuance_of_mobilization_order_condition_text", tostring(infoTable.limitLevel), tostring(infoTable.limitLeadershipPoint))
    }
  })
  contentTable:AddRow("location", {
    title = {
      string = GetUIText(COMMON_TEXT, "issuance_of_mobilization_order_location")
    },
    value = {
      string = infoTable.zoneGroupName
    }
  })
  wnd:RegisterStack(W_MODULE:Create("notice", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "team_summon_caution")
    },
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "mobilization_order_notice")
  }))
  wnd:RegisterStack(W_MODULE:Create("currentCount", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("issuance_of_mobilization_order_current_status", tostring(infoTable.todayCount), tostring(infoTable.todayCountMax))
  }))
  function wnd:OkProc()
    X2Faction:RequestIssuanceOfMobilizationOrder(infoTable.doodadId)
  end
end
X2DialogManager:SetHandler(DLG_TASK_MOBILIZATION_ORDER_CALL, DialogMobilizationOrderCallHandler)
local function DialogJoinInstantGameInvitationHandler(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(GetCommonText("ask_to_join_instant_game_title_for_squad"))
  local summonerTable = W_MODULE:Create("summoner", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = dialogLayoutPreset.leftWidthPresetInstantGameInvitation
  })
  wnd:RegisterStack(summonerTable)
  summonerTable:AddRow("fieldName", {
    title = {
      string = GetUIText(COMMON_TEXT, "instance_entrance_title")
    },
    value = {
      string = infoTable.name
    }
  })
  summonerTable:AddRow("entranceCount", {
    title = {
      string = GetUIText(COMMON_TEXT, "entrance_enable_count")
    },
    value = {
      string = F_TEXT.SetSlashFormat(infoTable.enterCount, infoTable.maxEnterCount)
    }
  })
  summonerTable:AddRow("count", {
    title = {
      string = GetUIText(COMMON_TEXT, "standby_personnel")
    },
    value = {
      string = F_TEXT.SetSlashFormat(infoTable.accept, infoTable.entrySize)
    }
  })
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = infoTable.autoCancelTime
  }))
  local textData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ask_to_join_instant_game_content_for_squad", F_COLOR.GetColor("red", true))
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local events = {
    UPDATE_INSTANT_GAME_INVITATION_COUNT = function(accept, totalSize)
      summonerTable:UpdateRow("count", {
        value = {
          string = F_TEXT.SetSlashFormat(accept, totalSize)
        }
      })
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_JOIN_INSTANT_GAME_INVITATION, DialogJoinInstantGameInvitationHandler)
function DialogJoinInstantGameInvitationWaitingHandler(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:UnuseButton()
  wnd:SetTitle(GetCommonText("waiting_for_entrance"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("view_entrance_waiting_content")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local headerTable = W_MODULE:Create("headerTable", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = dialogLayoutPreset.leftWidthPresetInstantGameInvitationWaiting
  })
  wnd:RegisterStack(headerTable)
  headerTable:AddRow("name", {
    title = {
      string = GetUIText(COMMON_TEXT, "instance_entrance_title")
    },
    value = {
      string = infoTable.name
    }
  })
  local personnelKey = "personnel"
  headerTable:AddRow(personnelKey, {
    title = {
      string = GetUIText(COMMON_TEXT, "standby_personnel")
    }
  })
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = infoTable.remainTime
  }))
  function wnd:TimeOutProc()
    wnd:Show(false)
  end
  local events = {
    UPDATE_INSTANT_GAME_INVITATION_COUNT = function(accept, totalSize)
      headerTable:UpdateRow(personnelKey, {
        value = {
          string = F_TEXT.SetSlashFormat(accept, totalSize)
        }
      })
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_JOIN_INSTANT_GAME_INVITATION_WAITING, DialogJoinInstantGameInvitationWaitingHandler)
function DialogBindSpecialRezDistrictHandler(wnd, infoTable)
  wnd:SetTitle(GetCommonText("bind_spceial_rez_district"))
  local duration = locale.time.GetDateFormatFromSec(infoTable.duration)
  local cooltime = locale.time.GetDateFormatFromSec(infoTable.cooltime)
  local description = W_MODULE:Create("description", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("bind_spceial_rez_district_description", locale.time.GetRemainDateToDateFormat(duration), locale.time.GetRemainDateToDateFormat(cooltime))
  })
  wnd:RegisterStack(description)
  local remainCount = W_MODULE:Create("remainCount", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = string.format("%s %s%s", GetUIText(COMMON_TEXT, "weekly_usable_count"), F_COLOR.GetColor("blue", true), F_TEXT.SetSlashFormat(infoTable.curCount, infoTable.maxCount))
  })
  wnd:RegisterStack(remainCount)
end
X2DialogManager:SetHandler(DLG_TASK_BIND_SPECIAL_REZ_DISTIRCT, DialogBindSpecialRezDistrictHandler)
local DialogInviteSquadMember = function(wnd, infoTable)
  wnd:SetTitle(GetCommonText("squad_invited_dlg_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "squad_invited_dlg_content", string.format("%s@%s", infoTable.inviterCharName, infoTable.worldName))
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local remainTime = W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = infoTable.timeOut
  })
  wnd:RegisterStack(remainTime)
end
X2DialogManager:SetHandler(DLG_TASK_INVITE_SQUAD_MEMBER, DialogInviteSquadMember)
local voteRadioData = {
  {
    text = GetCommonText("ban_vote_reason_non_participate"),
    value = BRT_NON_PARTICIPATE
  },
  {
    text = GetCommonText("ban_vote_reason_no_manner_chat"),
    value = BRT_NO_MANNER_CHAT
  },
  {
    text = GetCommonText("ban_vote_reason_cheating"),
    value = BRT_CHEATING
  },
  {
    text = GetCommonText("ban_vote_reason_chilling_effect"),
    value = BRT_CHILLING_EFFECT
  }
}
local function DialogBanVoteAnnounce(wnd, infoTable)
  wnd:SetTitle(GetCommonText("ban_vote_announce_title"))
  local targetData = {
    title = GetUIText(COMMON_TEXT, "ban_target")
  }
  local targetTitleBox = W_MODULE:Create("target", wnd, W_MODULE.TYPES.TITLE_BOX, targetData)
  targetTitleBox:AddModule("targetName", W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = infoTable.name
  })
  wnd:RegisterStack(targetTitleBox)
  local voteReasonTitleBox = W_MODULE:Create("roleInfo", wnd, W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "ban_vote_reason")
    }
  }, {
    [W_MODULE.ATTRIBUTE.SELECT_INDEX] = 1,
    [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = voteRadioData
  })
  wnd:RegisterStack(voteReasonTitleBox)
  local bottomTextData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ban_vote_announce_notice")
  }
  local bottomTextbox = W_MODULE:Create("bottom_textbox", wnd, W_MODULE.TYPES.TEXTBOX, bottomTextData)
  wnd:RegisterStack(bottomTextbox)
  function wnd:OkProc()
    X2Unit:BanVoteTarget(tostring(infoTable.target), BANVOTE_TYPE_START_VOTE, voteReasonTitleBox:GetCheckedData())
  end
  function wnd:CancelProc()
    X2Unit:BanVoteTarget(tostring(infoTable.target), BANVOTE_TYPE_START_VOTE, BRT_NO_REASON)
  end
end
X2DialogManager:SetHandler(DLG_TASK_BAN_VOTE_ANNOUNCE, DialogBanVoteAnnounce)
local function DialogBanVoteParticipate(wnd, infoTable)
  wnd:SetTitle(GetCommonText("ban_vote_announce_title"))
  local topTextData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ban_vote_participate_body", infoTable.starterName)
  }
  local topTextbox = W_MODULE:Create("top_textbox", wnd, W_MODULE.TYPES.TEXTBOX, topTextData)
  wnd:RegisterStack(topTextbox)
  local targetData = {
    title = GetUIText(COMMON_TEXT, "ban_target")
  }
  local targetTitleBox = W_MODULE:Create("target", wnd, W_MODULE.TYPES.TITLE_BOX, targetData)
  targetTitleBox:AddModule("targetName", W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = infoTable.name
  })
  wnd:RegisterStack(targetTitleBox)
  local reasonData = {
    title = GetUIText(COMMON_TEXT, "ban_vote_reason")
  }
  local reasonTitleBox = W_MODULE:Create("reason", wnd, W_MODULE.TYPES.TITLE_BOX, reasonData)
  reasonTitleBox:AddModule("reasonString", W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = voteRadioData[infoTable.reason].text
  })
  wnd:RegisterStack(reasonTitleBox)
  local bottomTextData = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ban_vote_participate_notice")
  }
  local bottomTextbox = W_MODULE:Create("bottom_textbox", wnd, W_MODULE.TYPES.TEXTBOX, bottomTextData)
  wnd:RegisterStack(bottomTextbox)
  function wnd:OkProc()
    X2Unit:BanVoteTarget(tostring(infoTable.target), BANVOTE_TYPE_VOTE_AGREE, infoTable.reason)
  end
  function wnd:CancelProc()
    X2Unit:BanVoteTarget(tostring(infoTable.target), BANVOTE_TYPE_VOTE_CLEAR, BRT_NO_REASON)
  end
end
X2DialogManager:SetHandler(DLG_TASK_BAN_VOTE_PARTICIPATE, DialogBanVoteParticipate)
local BanPlayerResult = function(param)
  local success = ture
  if param[1] ~= nil then
    success = param[1]
  end
  local type = "success"
  if success ~= true then
    type = "fail"
  end
  local func = locale.banPlayer.msgFunc[type]
  if func ~= nil then
    local name = param[2]
    if name ~= nil and name ~= "" then
      local notifyMsg = func(name)
      if notifyMsg ~= nil then
        X2Chat:DispatchChatMessage(CMF_PARTY_AND_RAID_INFO, notifyMsg)
      end
    end
  end
end
UIParent:SetEventHandler("BAN_PLAYER_RESULT", BanPlayerResult)
local DialogDoodadPhaseChangeByItemHandler = function(wnd, infoTable)
  if infoTable.title ~= nil then
    wnd:SetTitle(infoTable.title)
  end
  if infoTable.desc ~= nil then
    local desc = W_MODULE:Create("desc", wnd, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = infoTable.desc
    })
    wnd:RegisterStack(desc)
  end
  local bHasLaborPower = false
  local datas = {}
  local additionlInfo = {}
  local list = infoTable.list
  for i = 1, #list do
    local itemInfo = list[i].itemInfo
    local need = list[i].need
    local hasCount = list[i].hasCount
    local data = {
      text = string.format(string.format("[%s]x%d", itemInfo.name, need)),
      value = list[i].index,
      color = F_COLOR.GetColor("default"),
      disableColor = F_COLOR.GetColor("gray"),
      enable = need <= hasCount,
      useColor = true
    }
    table.insert(datas, data)
    local info = {
      itemInfo = itemInfo,
      hasCount = hasCount,
      need = need,
      requireLaborPower = list[i].requireLaborPower,
      skillType = list[i].skillType
    }
    if list[i].requireLaborPower > 0 then
      bHasLaborPower = true
    end
    table.insert(additionlInfo, info)
  end
  local comboBox = W_CTRL.CreateComboBox("comboBox", wnd)
  comboBox:SetVisibleItemCount(8)
  comboBox:AppendItems(datas, false)
  comboBox:SetGuideText(GetUIText(TOOLTIP_TEXT, "selectMaterialItem"))
  comboBox:SetEnable(true)
  wnd:RegisterStack(comboBox, 15)
  local iconInfo = {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "material_item_title")
    },
    itemIconInfo = {}
  }
  local itemIconBox = W_MODULE:Create("itemIconBox", wnd, W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX, iconInfo)
  wnd:RegisterStack(itemIconBox, 5)
  local valeuboxInfo, requireLaborPower
  if bHasLaborPower == true then
    valeuboxInfo = {
      [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
      [W_MODULE.ATTRIBUTE.VALUE] = 0
    }
    requireLaborPower = W_MODULE:Create("requireLaborPower", wnd, W_MODULE.TYPES.VALUE_BOX, valeuboxInfo)
    wnd:RegisterStack(requireLaborPower)
  end
  local function FillRequireLaborPower(amount)
    if amount == 0 then
      return
    end
    if requireLaborPower ~= nil then
      valeuboxInfo[W_MODULE.ATTRIBUTE.VALUE] = tostring(amount)
      requireLaborPower:SetData(valeuboxInfo)
    end
  end
  function comboBox:SelectedProc(selIdx)
    if additionlInfo[selIdx] ~= nil then
      local info = additionlInfo[selIdx]
      FillRequireLaborPower(info.requireLaborPower)
      iconInfo.itemIconInfo.itemInfo = info.itemInfo
      iconInfo.itemIconInfo.stack = info.need
      itemIconBox:SetData(iconInfo)
      local haveLp = X2Player:GetTotalLaborPower()
      wnd.btnOk:Enable(info.hasCount >= info.need and haveLp >= info.requireLaborPower)
      selectData = {
        itemType = info.itemInfo.itemType,
        needCount = info.need,
        skillType = info.skillType
      }
      X2DialogManager:SetInfoTable(wnd:GetId(), selectData)
    end
  end
  local function CancelData()
    selectData = {
      itemType = 0,
      needCount = 0,
      skillType = 0
    }
    X2DialogManager:SetInfoTable(wnd:GetId(), selectData)
    X2DialogManager:OnCancel(wnd:GetId())
  end
  local events = {
    INTERACTION_END = function()
      CancelData()
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_DOODAD_PHASE_CHANGE_BY_ITEM, DialogDoodadPhaseChangeByItemHandler)
local DialogSelectInstanceGameDifficultHandler = function(wnd, infoTable)
  wnd:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "select_instance_game_difficult_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = infoTable.instanceName
  }
  wnd:RegisterStack(W_MODULE:Create("instanceName", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local frame = W_MODULE:Create("frame", wnd, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("select_instance_game_difficult_item")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1
  })
  wnd:RegisterStack(frame)
  local itemData = {
    itemInfo = infoTable.itemInfo,
    stack = 1
  }
  local itemIcon = W_MODULE:Create("itemIcon", frame, W_MODULE.TYPES.ICON_VERTICAL, itemData)
  frame:AddBody(itemIcon, false)
  local instanceDifficultInfo = W_MODULE:Create("instanceDifficultInfo", frame, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = 270,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4603579539098121011,
    valueAnchor = "RIGHT"
  })
  local function OnSpinnerTextChanged(curString)
    if wnd.buttonSet == nil then
      return
    end
    local data = {
      enable = curString ~= ""
    }
    wnd.buttonSet:UpdateButton("okButton", data)
  end
  local rowInfo = {
    {
      key = "row",
      body = {
        [W_MODULE.ATTRIBUTE.LINE_ROW] = true
      }
    },
    {
      key = "difficult_count",
      body = {
        title = {
          string = GetCommonText("select_instance_game_difficult_label")
        },
        value = {
          [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
            local spinner = W_ETC.CreateSpinner(valueWidgetName, rowFrame, {useMaxButton = false, textUpdateFunc = OnSpinnerTextChanged})
            local difficulty = infoTable.difficult > 0 and infoTable.difficult or 1
            spinner:SetMinMaxValues(1, difficulty)
            spinner:SetValue(difficulty, true)
            spinner:ClearFocus()
            wnd.spinner = spinner
            return spinner
          end
        }
      }
    }
  }
  for i = 1, #rowInfo do
    instanceDifficultInfo:AddRow(rowInfo[i].key, rowInfo[i].body)
  end
  frame:AddBody(instanceDifficultInfo)
  local warningText = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "select_instance_game_difficult_warning")
  }
  wnd:RegisterStack(W_MODULE:Create("warningText", wnd, W_MODULE.TYPES.TEXTBOX, warningText))
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  wnd:RegisterStack(buttonSet, 20)
  buttonSet:AddButton("okButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      X2Indun:SetInstanceGameDifficult(wnd.spinner:GetCurValue())
      wnd:Show(false)
    end
  })
  buttonSet:AddButton("cancelButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      wnd:Show(false)
      X2DialogManager:OnCancel(wnd:GetId())
    end
  })
  wnd.buttonSet = buttonSet
end
X2DialogManager:SetHandler(DLG_TASK_SELECT_INSTANCE_GAME_DIFFICULT, DialogSelectInstanceGameDifficultHandler)
local DialogEquipSlotReinforceExpOverHandler = function(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(locale.common.warning)
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "equip_slot_reinforce_exp_over_confirm")
  }
  wnd:RegisterStack(W_MODULE:Create("descText", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  local chanceInfo = W_MODULE:Create("chanceInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
  })
  wnd:RegisterStack(chanceInfo)
  chanceInfo:AddRow("material_exp", {
    title = {
      string = GetCommonText("equip_slot_reinforce_material_exp_label")
    },
    value = {
      string = string.format("%d", infoTable.materialExp),
      colorKey = "green"
    }
  })
  chanceInfo:AddRow("gain_exp", {
    title = {
      string = GetCommonText("equip_slot_reinforce_gain_exp_label")
    },
    value = {
      string = string.format("%s", infoTable.gainExp)
    }
  })
  chanceInfo:AddRow("over_exp", {
    title = {
      string = GetCommonText("equip_slot_reinforce_over_exp_label")
    },
    value = {
      string = string.format("%d", infoTable.overExp),
      colorKey = "red"
    }
  })
  local warningText = {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "equip_slot_reinforce_over_exp_warn")
  }
  wnd:RegisterStack(W_MODULE:Create("warningText", wnd, W_MODULE.TYPES.TEXTBOX, warningText))
  local localData = X2Time:GetLocalDate()
  local checkData = {
    text = X2Locale:LocalizeUiText(COMMON_TEXT, "hide_window"),
    stamp = {
      key = infoTable.stampKey,
      subKey = string.format("%s-%s-%s", localData.year, localData.month, localData.day)
    }
  }
  local dailyHideCheckBtn = W_MODULE:Create("dailyHideCheck", wnd, W_MODULE.TYPES.CHECKBOX, checkData)
  wnd:RegisterStack(dailyHideCheckBtn)
  local function OnHide()
    local checked = dailyHideCheckBtn:GetData()
    if checked then
      UI:SetUIStamp(checkData.stamp.key, checkData.stamp.subKey)
    end
  end
  wnd:SetHandler("OnHide", OnHide)
end
X2DialogManager:SetHandler(DLG_TASK_EQUIP_SLOT_REINFORCE_EXP_OVER, DialogEquipSlotReinforceExpOverHandler)
local DialogZonePermissionHandler = function(wnd, infoTable)
  local function GetNumText(waitNum)
    if infoTable.window == ZPW_EXPEL then
      return GetCommonText("zp_wait_num_expel")
    elseif infoTable.permission == ZP_RESERVED then
      return GetCommonText("zp_wait_num_reserve")
    else
      return tostring(waitNum)
    end
  end
  wnd.titleBar:HideCloseButton()
  local numText = GetNumText(infoTable.waitNum)
  local waitPrefixString = string.format("%s[%s]", F_COLOR.GetColor("blue", true), infoTable.zoneName)
  if infoTable.waitName ~= "" then
    waitPrefixString = F_TEXT.SetEnterString(waitPrefixString, infoTable.waitName)
  end
  if infoTable.window == ZPW_ENTER then
    wnd:SetTitle(GetUIText(COMMON_TEXT, "zp_enter_title"))
    local enterText = string.format("%s%s", F_COLOR.GetColor("default", true), GetUIText(COMMON_TEXT, "zp_enter_text"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = F_TEXT.SetEnterString(waitPrefixString, enterText)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local remainTime = W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
      [W_MODULE.ATTRIBUTE.TIME] = infoTable.waitTime * 1000
    })
    wnd:RegisterStack(remainTime)
    local textData = {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "zp_enter_warning")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  elseif infoTable.window == ZPW_WAIT then
    wnd:SetTitle(GetUIText(COMMON_TEXT, "zp_wait_title"))
    local waitText = GetUIText(COMMON_TEXT, "zp_wait_text")
    if infoTable.permission == ZP_RESERVED then
      waitText = GetUIText(COMMON_TEXT, "zp_reserve_text")
    end
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = F_TEXT.SetEnterString(waitPrefixString, waitText)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local gettedHeaderTable = W_MODULE:Create("middleContent", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
    })
    wnd:RegisterStack(gettedHeaderTable)
    gettedHeaderTable:AddRow("waitNum", {
      title = {
        string = GetUIText(COMMON_TEXT, "zp_wait_number")
      },
      value = {string = numText}
    })
    if infoTable.permission == ZP_RESERVED then
      local bodyData = {
        titleInfo = {
          title = GetCommonText("guide_explanation")
        },
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "zp_reserve_guide_tooltip")
      }
      wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, bodyData))
    end
  elseif infoTable.window == ZPW_OUT or infoTable.window == ZPW_EXPEL then
    wnd:SetTitle(GetUIText(COMMON_TEXT, "zp_out_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = waitPrefixString
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local gettedHeaderTable = W_MODULE:Create("middleContent", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
    })
    wnd:RegisterStack(gettedHeaderTable)
    gettedHeaderTable:AddRow("waitNum", {
      title = {
        string = GetUIText(COMMON_TEXT, "zp_wait_number")
      },
      value = {string = numText}
    })
    local bodyData = {
      titleInfo = {
        title = GetCommonText("guide_explanation")
      },
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "zp_out_guide_tooltip")
    }
    wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, bodyData))
    local bodyData = {
      titleInfo = {
        title = GetCommonText("caution")
      },
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "zp_out_scroll")
    }
    wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, bodyData))
    local remainTime = W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
      [W_MODULE.ATTRIBUTE.TIME] = infoTable.waitTime * 1000
    })
    wnd:RegisterStack(remainTime)
    local textData = {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "zp_out_text")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    wnd.btnOk:SetText(GetUIText(COMMON_TEXT, "zp_out_now_button"))
    if infoTable.window == ZPW_OUT then
      wnd.btnCancel:SetText(GetUIText(COMMON_TEXT, "zp_out_wait_button"))
    end
  end
end
X2DialogManager:SetHandler(DLG_TASK_ZONE_PERMISSION, DialogZonePermissionHandler)
local RulingStatusHandler = function(wnd, infoTable)
  wnd:UseExpandWidth()
  wnd:SetTitle(locale.trial.rulingTitle)
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.rulingInProgress
  }
  local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(textbox)
  local bindInfo = W_MODULE:Create("bindInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_B, {
    title = locale.trial.crimeRecordTitle
  })
  wnd:RegisterStack(bindInfo)
  local crimeData = X2Trial:GetCrimeData()
  bindInfo:AddRow("assault", {
    title = {
      string = GetUIText(TRIAL_TEXT, "crime_type_assault")
    },
    value = {
      string = GetCommonText("ruling_status_crime_record_count", tostring(crimeData.assault))
    }
  })
  bindInfo:AddRow("theft", {
    title = {
      string = GetUIText(TRIAL_TEXT, "crime_type_theft")
    },
    value = {
      string = GetCommonText("ruling_status_crime_record_count", tostring(crimeData.theft))
    }
  })
  bindInfo:AddRow("murder", {
    title = {
      string = GetUIText(TRIAL_TEXT, "crime_type_murder")
    },
    value = {
      string = GetCommonText("ruling_status_crime_record_count", tostring(crimeData.murder))
    }
  })
  bindInfo:AddRow("etc", {
    title = {
      string = GetUIText(TRIAL_TEXT, "crime_type_etc")
    },
    value = {
      string = GetCommonText("ruling_status_crime_record_count", tostring(crimeData.etc))
    }
  })
  local targetData = {
    title = GetUIText(COMMON_TEXT, "trial_step_info")
  }
  local rulingStatusTitleBox = W_MODULE:Create("rulingStatusTitleBox", wnd, W_MODULE.TYPES.TITLE_BOX, targetData)
  local rulingStatusTextBox = rulingStatusTitleBox:AddModule("rulingStatusTextBox", W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.rulingStatus(infoTable.count, infoTable.total)
  })
  wnd:RegisterStack(rulingStatusTitleBox)
  wnd.btnOkSatisfied = false
  function wnd:UpdateData(count, total, sentenceType, sentenceTime)
    if count < total then
      textbox:SetData({
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ruling_status_waiting_title")
      })
      rulingStatusTitleBox:SetData({
        title = GetCommonText("trial_step_info_testimony")
      })
      rulingStatusTextBox:SetData({
        [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.rulingStatus(count, total)
      })
      wnd.btnOkSatisfied = false
    else
      textbox:SetData({
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ruling_status_ruling_result")
      })
      rulingStatusTitleBox:SetData({
        title = locale.trial.rulingResult
      })
      if sentenceType == 1 then
        rulingStatusTextBox:SetData({
          [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.rulingResultNotGuilty
        })
      elseif sentenceTime ~= 0 then
        rulingStatusTextBox:SetData({
          [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.jailMinutes(tostring(sentenceTime / 60000))
        })
      end
      wnd.btnOkSatisfied = true
    end
    wnd:ApplyOkButtonEnablement()
  end
  wnd:UpdateData(infoTable.count, infoTable.total, infoTable.sentenceType, infoTable.sentenceTime)
  function textbox:Satisfy()
    return wnd.btnOkSatisfied
  end
  local events = {
    RULING_CLOSED = function()
      wnd:Show(false)
    end,
    TRIAL_CLOSED = function()
      wnd:Show(false)
    end,
    RULING_STATUS = function(count, total, sentenceType, sentenceTime)
      wnd:UpdateData(count, total, sentenceType, sentenceTime)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
X2DialogManager:SetHandler(DLG_TASK_RULING_STATUS, RulingStatusHandler)
local DialogBattleFieldConfirmApply = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "Battlefield_entrance"))
  wnd:UseExpandWidth()
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "battle_field_no_reward_warning_content")
  }))
  local ACTION = {WITHOUT_RESET = 1, RESET = 2}
  local radioTitleBox = W_MODULE:Create("radioTitleBox", wnd, W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX, {
    titleInfo = {
      title = X2Locale:LocalizeUiText(COMMON_TEXT, "Battlefield_reset_visit_count_title")
    },
    [W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = function(radioGroup, index, value)
      local reset = value == ACTION.RESET and true or false
      X2DialogManager:SetInfoTable(wnd:GetId(), {reset = reset})
    end
  }, {
    [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {
      {
        text = GetUIText(COMMON_TEXT, "enter_without_reset"),
        value = ACTION.WITHOUT_RESET,
        enable = true
      },
      {
        text = GetUIText(COMMON_TEXT, "init"),
        value = ACTION.RESET,
        enable = infoTable.resetAvailable
      }
    }
  })
  wnd:RegisterStack(radioTitleBox)
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "enter_visit_count_max_warning"),
    [W_MODULE.ATTRIBUTE.TYPE] = "warning"
  }))
end
X2DialogManager:SetHandler(DLG_TASK_CONFIRM_APPLY_INSTANT_GAME, DialogBattleFieldConfirmApply)
local DialogBackpackStore = function(wnd, infoTable)
  wnd:SetTitle(GetUIText(STORE_TEXT, "backpack_store_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(STORE_TEXT, "backpack_store_body")
  }
  bodyText = W_MODULE:Create("bodyText", wnd, W_MODULE.TYPES.TEXTBOX, textData)
  wnd:RegisterStack(bodyText)
  local itemInfo = W_MODULE:Create("itemInfo", wnd, W_MODULE.TYPES.TITLE_BOX, {
    title = GetUIText(COMMON_TEXT, "backpack_store_header_title")
  })
  local info = X2Equipment:GetBackPackGoodsInfo("player")
  if info == nil then
    AddMessageToSysMsgWindow(X2Locale:LocalizeUiText(ERROR_MSG, "STORE_BACKPACK_NOGOODS"))
    X2DialogManager:OnCancel(wnd:GetId())
    return
  end
  local slotIdx = ES_BACKPACK
  local tooltip = X2Equipment:GetEquippedItemTooltipText("player", slotIdx)
  local itemData = {itemInfo = tooltip, stack = 0}
  local itemSlot = itemInfo:AddModule("itemSlot", W_MODULE.TYPES.ICON_VERTICAL, itemData, {
    [W_MODULE.ATTRIBUTE.USE_NAME_BG] = false
  })
  itemInfo:AddLine()
  local itemPrice = itemInfo:AddModule("itemPrice", W_MODULE.TYPES.VALUE_BOX, {
    [W_MODULE.ATTRIBUTE.TYPE] = "sell_price",
    [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
    [W_MODULE.ATTRIBUTE.VALUE] = tooltip.refund
  }, {
    [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
    [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false
  })
  wnd:RegisterStack(itemInfo)
  function wnd:OkProc()
    X2Store:SellBackPackGoods()
  end
  local events = {
    NPC_INTERACTION_END = function()
      X2DialogManager:OnCancel(wnd:GetId())
    end,
    UNIT_EQUIPMENT_CHANGED = function(equipSlot)
      if wnd:IsVisible() == false then
        return
      end
      if equipSlot == ES_BACKPACK then
        X2DialogManager:OnCancel(wnd:GetId())
      end
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  wnd:RegisterEvent("NPC_INTERACTION_END")
  wnd:RegisterEvent("UNIT_EQUIPMENT_CHANGED")
end
X2DialogManager:SetHandler(DLG_TRADE, DialogBackpackStore)
