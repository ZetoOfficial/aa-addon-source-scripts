local RESURRECTION = {
  IN_PLACE = 1,
  BY_SELF = 2,
  BY_OTHER = 3
}
local GetGraveyardBtnText = function()
  if X2BattleField:IsInInstantGame() then
    return locale.graveyard.revive_battle_field
  elseif X2Dominion:IsInSiegeTeam() then
    return locale.graveyard.revive_siege
  elseif X2Player:IsInIndunWithGraveyard() then
    return locale.graveyard.revive_indun
  elseif X2:IsInClientDrivenZone() == true then
    return GetCommonText("grave_yard_instant_resurrection")
  end
  return locale.graveyard.revive
end
local GetDeadMessage = function()
  if X2BattleField:IsInInstantGame() then
    return locale.graveyard.dead_battle_field_wnd_msg
  elseif X2Dominion:IsInSiegeTeam() then
    return locale.graveyard.dead_siege_wnd_msg
  elseif X2Player:IsInIndunWithGraveyard() then
    return locale.graveyard.dead_indun_wnd_msg
  elseif X2:IsInClientDrivenZone() == true then
    return locale.graveyard.dead_battle_field_wnd_msg
  end
  return locale.graveyard.dead_wnd_msg
end
local function CreateDeathAndResurrectionWindow(id)
  local wnd = CreateWindow(id, "UIParent")
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  wnd:SetTitle(locale.graveyard.title)
  wnd.titleBar:HideCloseButton()
  wnd:SetCloseOnEscape(false)
  wnd:AddAnchor("CENTER", "UIParent", 0, 0)
  local rezDesc = W_MODULE:Create("rezDesc", wnd, W_MODULE.TYPES.TEXTBOX, {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = locale.graveyard.dead_msg
  })
  rezDesc.style:SetFontSize(FONT_SIZE.LARGE)
  wnd:RegisterStack(rezDesc, 20)
  local bg = rezDesc:CreateDrawable(TEXTURE_PATH.DEATH, "death", "background")
  bg:AddAnchor("CENTER", rezDesc, 0, 5)
  bg:SetTextureColor("alpha_70")
  local lossDesc = W_MODULE:Create("lossDesc", wnd, W_MODULE.TYPES.TEXTBOX, {
    type = "period",
    [W_MODULE.ATTRIBUTE.TEXT] = ""
  })
  wnd:RegisterStack(lossDesc)
  local gettedHeaderTable = W_MODULE:Create("lossInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large"
  })
  wnd:RegisterStack(gettedHeaderTable)
  local lossExpKey = "lossExp"
  local lossDurabilityRatioKey = "lossDurabilityRatio"
  local recoverExpKey = "recoverExp"
  gettedHeaderTable:AddRow(lossExpKey, {
    title = {
      string = GetCommonText("resurection_loss_exp")
    },
    value = {string = 0}
  })
  gettedHeaderTable:AddRow(lossDurabilityRatioKey, {
    title = {
      string = GetCommonText("resurection_loss_durability")
    },
    value = {string = 0}
  })
  gettedHeaderTable:AddRow(recoverExpKey, {
    title = {
      string = GetCommonText("recover_exp")
    },
    value = {string = 0}
  })
  local rezPosition = W_MODULE:Create("rezPosition", wnd, W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX, {
    titleInfo = {
      title = X2Locale:LocalizeUiText(GRAVE_YARD_TEXT, "choice_rez_position")
    },
    [W_MODULE.ATTRIBUTE.SELECT_INDEX] = 0,
    [W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = function(radioGroup, index, value)
      wnd.value = value
    end
  }, {
    [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = nil
  })
  wnd:RegisterStack(rezPosition)
  local CanResurrectionInPlace = function()
    local infoTable = X2Player:GetResurrectionInfo()
    if infoTable == nil then
      return
    end
    if infoTable.canFreeRez == false then
      return false
    end
    if X2Unit:IsInResurrectPeaceArea() then
      return false
    end
    if X2:IsInClientDrivenZone() then
      return false
    end
    if X2BattleField:IsInInstantGame() then
      return false
    end
    if X2Dominion:IsInSiegeTeam() then
      return false
    end
    if X2Player:GetFeatureSet().freeResurrectionInPlace == false and infoTable.nowFreeCnt == 0 then
      return false
    end
    return X2Player:GetFeatureSet().freeResurrectionInPlace
  end
  local remainTime = W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = 0
  })
  wnd:RegisterStack(remainTime)
  wnd.remainTime = remainTime
  function wnd:UpdateRemainTime()
    local infoTable = X2Player:GetResurrectionInfo()
    if infoTable == nil then
      return
    end
    wnd.remainTime:SetData({
      [W_MODULE.ATTRIBUTE.TIME] = math.max(infoTable.autoRezWaitingTime - infoTable.elapsed, 0),
      [W_MODULE.ATTRIBUTE.LIMIT] = infoTable.autoRezWaitingTime
    })
  end
  wnd.lossExp = 0
  wnd.lossDurabilityRatio = 0
  local autoRezDesc = W_MODULE:Create("autoRezDesc", wnd, W_MODULE.TYPES.TEXTBOX, {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = GetDeadMessage()
  })
  wnd:RegisterStack(autoRezDesc)
  local GetOkSound = function()
    return "event_message_box_default_onok"
  end
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.messageBoxBtnText.ok,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local infoTable = X2Player:GetResurrectionInfo()
      if infoTable == nil then
        return
      end
      if wnd.value == RK_IN_PLACE and wnd.kind == RESURRECTION.IN_PLACE and X2Player:GetFeatureSet().freeResurrectionInPlace and infoTable.nowFreeCnt == 0 then
        local function UseResurrectionItemDialogHandler(wnd)
          wnd:SetTitle(GetUIText(GRAVE_YARD_TEXT, "inplace_resurrection"))
          local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "need_item_msg_for_resurrection")
          })
          wnd:RegisterStack(textbox)
          local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, {
            itemInfo = X2Item:GetItemInfoByType(infoTable.requireItem),
            stack = {
              X2Bag:CountBagItemByItemType(infoTable.requireItem),
              1
            }
          })
          wnd:RegisterStack(itemIcon)
          function wnd:OkProc()
            X2Player:Resurrect(RK_IN_PLACE)
          end
        end
        X2DialogManager:RequestDialog(UseResurrectionItemDialogHandler, UIParent:GetId())
        return
      end
      X2Player:Resurrect(wnd.value)
      F_SOUND.PlayUISound(GetOkSound(), true)
    end
  })
  wnd:RegisterStack(buttonSet)
  function CheckBtnState()
    if not wnd:IsVisible() then
      return
    end
    local infoTable = X2Player:GetResurrectionInfo()
    if infoTable == nil then
      return
    end
    local elapsed = infoTable.elapsed
    local remain = 0
    local enable = false
    local buttonText = ""
    if wnd.value == RK_NORMAL or wnd.value == RK_IN_PLACE then
      remain = infoTable.rezWaitingTime - elapsed
    elseif wnd.value == RK_SPECIAL then
      remain = infoTable.specialRezWaitingTime - elapsed
    end
    if remain > 0 then
      buttonText = string.format("%d%s", remain / 1000, locale.tooltip.second)
      enable = false
    else
      buttonText = locale.messageBoxBtnText.ok
      enable = true
    end
    wnd.buttonSet:UpdateButton("ok", {
      enable = enable,
      [W_MODULE.ATTRIBUTE.TEXT] = buttonText
    })
  end
  buttonSet:SetHandler("OnUpdate", CheckBtnState)
  wnd:ApplyAutoHeightByStack()
  function wnd:UpdateRezPosition(kind, name)
    local infoTable = X2Player:GetResurrectionInfo()
    if infoTable == nil then
      return
    end
    wnd.kind = kind
    wnd.value = RK_NORMAL
    local desc = ""
    local defaultIndex = 1
    local rezChoice = {}
    local isResurrectedByOther = false
    table.insert(rezChoice, {
      text = GetGraveyardBtnText(),
      value = RK_NORMAL
    })
    if kind == RESURRECTION.IN_PLACE then
      if X2Unit:UnitLevel("player") < 10 then
        desc = locale.graveyard.notDecreaseExp
      else
        desc = locale.graveyard.expRecoverGuide
      end
      if CanResurrectionInPlace() then
        local tooltip
        local inPlaceText = GetUIText(GRAVE_YARD_TEXT, "inplace_resurrection")
        if infoTable.nowFreeCnt >= 0 then
          if X2Player:GetFeatureSet().freeResurrectionInPlace == true then
            tooltipText = GetCommonText("inplace_resurrection_tooltip", infoTable.maxFreeCnt, infoTable.maxFreeCnt + 1)
          end
          inPlaceText = string.format("%s (%s)", inPlaceText, F_TEXT.SetSlashFormat(infoTable.nowFreeCnt, infoTable.maxFreeCnt))
        end
        defaultIndex = 2
        table.insert(rezChoice, {
          text = inPlaceText,
          value = RK_IN_PLACE,
          tooltip = tooltipText
        })
      end
    elseif kind == RESURRECTION.BY_SELF then
      defaultIndex = 2
      table.insert(rezChoice, {
        text = locale.graveyard.graceRevive,
        value = RK_IN_PLACE
      })
    elseif kind == RESURRECTION.BY_OTHER then
      defaultIndex = 2
      table.insert(rezChoice, {
        text = GetUIText(GRAVE_YARD_TEXT, "inplace_resurrection"),
        value = RK_IN_PLACE
      })
      local blueHexColor = F_COLOR.GetColor("blue", true)
      local grayHexColor = F_COLOR.GetColor("default_gray", true)
      if X2Unit:UnitLevel("player") < 10 then
        desc = GetUIText(COMMON_TEXT, "revive_msg_beginner", blueHexColor, name, grayHexColor)
      else
        desc = GetUIText(GRAVE_YARD_TEXT, "revive_wnd_msg", blueHexColor, name, grayHexColor)
      end
      isResurrectedByOther = true
    end
    gettedHeaderTable:UpdateRow(lossExpKey, {
      value = {
        string = tostring(wnd.lossExp)
      }
    })
    gettedHeaderTable:UpdateRow(lossDurabilityRatioKey, {
      value = {
        string = string.format("%s%s", tostring(wnd.lossDurabilityRatio), "%")
      }
    })
    local recoverableExp, _ = X2Player:GetRecoverableExp()
    gettedHeaderTable:UpdateRow(recoverExpKey, {
      value = {
        string = recoverableExp or 0
      }
    })
    if infoTable.canSpecialRez == true then
      defaultIndex = 2
      table.insert(rezChoice, {
        text = X2Locale:LocalizeUiText(GRAVE_YARD_TEXT, "special_revive"),
        value = RK_SPECIAL
      })
    end
    autoRezDesc:SetData({
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetDeadMessage()
    })
    gettedHeaderTable:ShowRowAll()
    gettedHeaderTable:ShowRow(lossExpKey, not isResurrectedByOther)
    gettedHeaderTable:ShowRow(lossDurabilityRatioKey, not isResurrectedByOther)
    gettedHeaderTable:ShowRow(recoverExpKey, isResurrectedByOther)
    lossDesc:SetDataPartially(W_MODULE.ATTRIBUTE.TEXT, desc)
    rezPosition:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA, rezChoice)
    rezPosition:SetDataPartially(W_MODULE.ATTRIBUTE.SELECT_INDEX, defaultIndex)
    rezPosition:Refresh()
    wnd:ApplyAutoHeightByStack()
  end
  wnd:UpdateRezPosition(RESURRECTION.IN_PLACE)
  local events = {
    UNIT_DEAD = function(stringId, lossExp, lossDurabilityRatio)
      local playerId = X2Unit:GetUnitId("player")
      if stringId ~= playerId then
        return
      end
      wnd.lossExp = lossExp
      wnd.lossDurabilityRatio = lossDurabilityRatio
      wnd:UpdateRezPosition(RESURRECTION.IN_PLACE)
      wnd:UpdateRemainTime()
      wnd:Show(true)
    end,
    PLAYER_RESURRECTION = function(name)
      if name == nil then
        wnd:UpdateRezPosition(RESURRECTION.BY_SELF)
      else
        wnd:UpdateRezPosition(RESURRECTION.BY_OTHER, name)
      end
    end,
    PLAYER_RESURRECTED = function()
      wnd:Show(false)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  return wnd
end
local deathAndResurrectionWnd = CreateDeathAndResurrectionWindow("deathAndResurrectionWindow")
ADDON:RegisterContentWidget(UIC_DEATH_AND_RESURRECTION_WND, deathAndResurrectionWnd)
