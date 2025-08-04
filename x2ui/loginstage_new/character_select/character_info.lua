function CreateCharacterInfoWnd(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:Show(true)
  wnd:SetExtent(400, 270)
  local bg = wnd:CreateDrawable(SELECT_TEXTURE, "info_background", "background")
  bg:AddAnchor("TOPLEFT", wnd, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", wnd, 0, 0)
  local maxWidth = wnd:GetWidth() - 40
  local betweenInset = 10
  local levelOffset = 35
  local selectedIndex = 0
  local levelLabel = wnd:CreateChildWidget("label", "levelLabel", 0, true)
  levelLabel:SetHeight(FONT_SIZE.LARGE)
  levelLabel:SetAutoResize(true)
  levelLabel.style:SetFontSize(FONT_SIZE.LARGE)
  local heirIcon = wnd:CreateDrawable(TEXTURE_PATH.MONEY_WINDOW, "successor", "artwork")
  heirIcon:AddAnchor("RIGHT", levelLabel, "LEFT", 0, 0)
  heirIcon:SetVisible(false)
  local jobLabel = wnd:CreateChildWidget("label", "jobLabel", 0, true)
  jobLabel:SetHeight(FONT_SIZE.LARGE)
  jobLabel:SetAutoResize(true)
  jobLabel:AddAnchor("LEFT", levelLabel, "RIGHT", 5, 0)
  jobLabel.style:SetFontSize(FONT_SIZE.LARGE)
  local name = wnd:CreateChildWidget("textbox", "name", 0, true)
  name:SetExtent(maxWidth, FONT_SIZE.XXLARGE)
  name:SetAutoResize(true)
  name:AddAnchor("TOPLEFT", wnd, MARGIN.WINDOW_SIDE, levelLabel:GetHeight() + betweenInset + levelOffset)
  name.style:SetFont(FONT_PATH.SUB, FONT_SIZE.XXLARGE)
  name.style:SetAlign(ALIGN_LEFT)
  function name:UpdateInfo(index)
    local nameStr = X2LoginCharacter:GetLoginCharacterName(index)
    name:SetText(nameStr)
  end
  local featureSet = X2Player:GetFeatureSet()
  local representBtn, representIcon
  if featureSet.buyPremiuminSelChar then
    representBtn = wnd:CreateChildWidget("button", "representBtn", 0, true)
    representBtn:AddAnchor("TOPRIGHT", wnd, -20, 32)
    representBtn:SetStyle("char_select_page_represent_char")
    local function LeftClickFunc()
      if X2LoginCharacter:IsDeleteRequestedCharacter(selectedIndex) then
        ShowRepresentCharacterMsg(GetUIText(COMMON_TEXT, "waiting_delete_character_represent_character"), false)
      elseif X2LoginCharacter:IsTransferRequestedCharacter(selectedIndex) then
        ShowRepresentCharacterMsg(GetUIText(COMMON_TEXT, "server_transfer_character_represent_character"), false)
      else
        ShowRepresentCharacter(selectedIndex)
      end
    end
    representBtn:SetHandler("OnClick", LeftClickFunc)
    representIcon = wnd:CreateDrawable(LOGIN_STAGE_TEXT_TEXTURE, "representative", "artwork")
    representIcon:SetVisible(false)
    representIcon:AddAnchor("BOTTOMLEFT", name, "TOPLEFT", 0, -8)
    wnd.representIcon = representIcon
  end
  function wnd:UpdateUpperInfo(index)
    levelLabel:RemoveAllAnchors()
    if representIcon ~= nil then
      representIcon:SetVisible(false)
    end
    local representCharIndex = X2LoginCharacter:GetRepresentCharacterIndex()
    local isRepresentChar = representCharIndex == index
    local isHeirChar = IsHeirChar(index)
    local heirOffset = heirIcon:GetWidth() + 3
    heirIcon:SetVisible(isHeirChar)
    if isRepresentChar and representIcon ~= nil then
      representIcon:SetVisible(true)
      local representOffset = representIcon:GetWidth()
      if isHeirChar then
        levelLabel:AddAnchor("BOTTOMLEFT", name, "TOPLEFT", heirOffset + representOffset + 3, -betweenInset)
      else
        levelLabel:AddAnchor("BOTTOMLEFT", name, "TOPLEFT", representOffset + 5, -betweenInset)
      end
    elseif isHeirChar then
      levelLabel:AddAnchor("BOTTOMLEFT", name, "TOPLEFT", heirOffset, -betweenInset)
    else
      levelLabel:AddAnchor("BOTTOMLEFT", name, "TOPLEFT", 0, -betweenInset)
    end
  end
  function levelLabel:UpdateInfo(index)
    local displayLevel
    local heirLevel = X2LoginCharacter:GetLoginCharacterHeirLevel(index)
    if heirLevel ~= nil and heirLevel > 0 then
      displayLevel = heirLevel
      levelLabel.style:SetColorByKey("level_successor")
    else
      displayLevel = X2LoginCharacter:GetLoginCharacterLevel(index)
      levelLabel.style:SetColorByKey("white")
    end
    levelLabel:SetText(GetUIText(COMMON_TEXT, "character_level", tostring(displayLevel)))
  end
  function jobLabel:UpdateInfo(index)
    local abilities = X2LoginCharacter:GetLoginCharacterAbilities(index)
    jobLabel:SetText(F_UNIT.GetCombinedAbilityName(abilities[1], abilities[2], abilities[3]))
  end
  local bigOffset = 25
  local ownMoney = wnd:CreateChildWidget("textbox", "ownMoney", 0, true)
  ownMoney:SetExtent(maxWidth, FONT_SIZE.LARGE)
  ownMoney:AddAnchor("TOPLEFT", name, "BOTTOMLEFT", 0, bigOffset)
  ownMoney.style:SetColorByKey("light_gray")
  ownMoney.style:SetFontSize(FONT_SIZE.LARGE)
  ownMoney.style:SetAlign(ALIGN_LEFT)
  function ownMoney:UpdateInfo(index)
    local money = X2LoginCharacter:GetLoginCharacterMoney(index)
    local str = F_TEXT.SetColonFormat(GetUIText(REPAIR_TEXT, "myMoney"), F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, money))
    ownMoney:SetText(str)
  end
  local faction = wnd:CreateChildWidget("textbox", "faction", 0, true)
  faction:SetExtent(maxWidth, FONT_SIZE.LARGE)
  faction:SetAutoResize(true)
  faction:AddAnchor("TOPLEFT", ownMoney, "BOTTOMLEFT", 0, betweenInset)
  faction.style:SetColorByKey("light_gray")
  faction.style:SetFontSize(FONT_SIZE.LARGE)
  faction.style:SetAlign(ALIGN_LEFT)
  function faction:UpdateInfo(index)
    local factionName = ""
    local factionId = X2LoginCharacter:GetLoginCharacterFaction(index)
    if factionId == nil then
      factionName = locale.characterSelect.invalidIndex
    else
      local factionInfo = X2Faction:GetFactionInfo(factionId)
      if factionInfo ~= nil then
        factionName = factionInfo.name or locale.unknown
      else
        factionName = X2LoginCharacter:GetLoginCharacterFactionName(index)
        if string.len(factionName) == 0 then
          factionName = string.format("%s(%s)", locale.characterSelect.unknownFactionInfo, tostring(chrFaction))
        end
      end
    end
    local str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "belonged_to_faction"), tostring(factionName))
    faction:SetText(str)
  end
  local location = wnd:CreateChildWidget("textbox", "location", 0, true)
  location:SetExtent(maxWidth, FONT_SIZE.LARGE)
  location:SetAutoResize(true)
  location:AddAnchor("TOPLEFT", faction, "BOTTOMLEFT", 0, betweenInset)
  location.style:SetColorByKey("light_gray")
  location.style:SetFontSize(FONT_SIZE.LARGE)
  location.style:SetAlign(ALIGN_LEFT)
  function location:UpdateInfo(index)
    local zoneName = X2LoginCharacter:GetLoginCharacterZone(index)
    if zoneName == nil then
      zoneName = locale.unknown
    end
    local str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "current_position"), tostring(zoneName))
    location:SetText(str)
  end
  local visualRaceExpiredTime = wnd:CreateChildWidget("textbox", "visualRaceExpiredTime", 0, true)
  visualRaceExpiredTime:SetExtent(maxWidth, FONT_SIZE.LARGE)
  visualRaceExpiredTime:SetAutoResize(true)
  visualRaceExpiredTime:AddAnchor("TOPLEFT", location, "BOTTOMLEFT", 0, betweenInset)
  visualRaceExpiredTime.style:SetColorByKey("light_gray")
  visualRaceExpiredTime.style:SetFontSize(FONT_SIZE.LARGE)
  visualRaceExpiredTime.style:SetAlign(ALIGN_LEFT)
  function visualRaceExpiredTime:UpdateInfo(index)
    local str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "visual_race_title"), X2LoginCharacter:GetLoginCharacterVisualRaceExpiredTimeStr(index))
    visualRaceExpiredTime:SetText(str)
  end
  local warning = wnd:CreateChildWidget("textbox", "warning", 0, true)
  warning:SetWidth(maxWidth)
  warning:SetAutoResize(true)
  warning:AddAnchor("TOPLEFT", visualRaceExpiredTime, "BOTTOMLEFT", 0, bigOffset)
  warning.style:SetColorByKey("soft_red")
  warning.style:SetFontSize(FONT_SIZE.LARGE)
  warning.style:SetAlign(ALIGN_LEFT)
  warning:SetText(GetUIText(LOGIN_TEXT, "housing_authority_open"))
  warning:Show(false)
  local deleteBtnOffset = 20
  local deleteBtn = wnd:CreateChildWidget("button", "deleteBtn", 0, true)
  deleteBtn:SetText(GetUIText(LOGIN_DELETE_TEXT, "title"))
  deleteBtn:AddAnchor("BOTTOMRIGHT", wnd, "BOTTOMRIGHT", -25, -deleteBtnOffset)
  deleteBtn:SetStyle("login_stage_text_small")
  local function OnClickDeleteBtn()
    if X2LoginCharacter:IsDeleteRequestedCharacter(selectedIndex) then
      X2LoginCharacter:CancelCharacterDelete(selectedIndex)
    else
      X2Input:SetInputLanguage("Native")
      ShowDialogDeleteNameCharacter(parent, selectedIndex)
    end
  end
  deleteBtn:SetHandler("OnClick", OnClickDeleteBtn)
  local function OnEnterDeleteBtn()
    if not deleteBtn:IsEnabled() then
      return
    end
    if selectedIndex ~= nil and X2LoginCharacter:IsTransferRequestedCharacter(selectedIndex) then
      SetTargetAnchorTooltip(X2Locale:LocalizeUiText(CHARACTER_SELECT_TEXT, "delete_button_tip_transfer"), "TOPRIGHT", self, "BOTTOMRIGHT", 0, 0)
    end
  end
  deleteBtn:SetHandler("OnEnter", OnEnterDeleteBtn)
  function wnd:SetCharacterIndex(index)
    selectedIndex = index
    self:UpdateUpperInfo(index)
    levelLabel:UpdateInfo(index)
    jobLabel:UpdateInfo(index)
    name:UpdateInfo(index)
    ownMoney:UpdateInfo(index)
    faction:UpdateInfo(index)
    location:UpdateInfo(index)
    visualRaceExpiredTime:UpdateInfo(index)
    local height = deleteBtnOffset + deleteBtn:GetHeight() + levelOffset + 25
    local endWidget
    if X2LoginCharacter:IsDeleteRequestedCharacter(index) then
      warning:Show(true)
      deleteBtn:SetText(GetUIText(CHARACTER_SELECT_TEXT, "cancel_delete"))
      endWidget = warning
    else
      warning:Show(false)
      deleteBtn:SetText(GetUIText(LOGIN_DELETE_TEXT, "title"))
      endWidget = visualRaceExpiredTime
    end
    local _, contentHeight = F_LAYOUT.GetExtentWidgets(levelLabel, endWidget)
    if X2World:IsPreSelectCharacterPeriod() then
      deleteBtn:Enable(false)
    else
      deleteBtn:Enable(not X2LoginCharacter:IsTransferRequestedCharacter(index))
    end
    wnd:SetHeight(height + contentHeight)
  end
  return wnd
end
