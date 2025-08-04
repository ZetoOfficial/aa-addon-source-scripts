function AutoEnemyTargetChanged(isChecked)
  if isChecked then
    SetOptionItemValue(OIT_AUTO_ENEMY_TARGETING, 2)
  end
end
local interfaceOptions = {
  {
    id = "OptionBackCarryingOrder1st",
    default = 2,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "OptionBackCarryingOrder2nd",
    default = 3,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "OptionBackCarryingOrder3rd",
    default = 4,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "OptionBackCarryingOrder4th",
    default = 1,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "ShowPlayerHelmet",
    default = 1,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "ShowMyBackHoldable",
    default = 1,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "ShowMyCosplay",
    default = 1,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "ShowMyBackPackWithCosplay",
    default = 0,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "ChangeMyCosplayVisual",
    default = 0,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "RaidFrameMaxDist",
    default = UNIT_VISIBLE_MAX_DISTANCE,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "RaidFrameDistanceLabel",
    default = 0,
    saveLevel = OISLT_CHARACTER
  },
  {
    id = "RaidFrameDistanceOnFaded",
    default = 0,
    saveLevel = OISLT_CHARACTER
  }
}
RegisterOptionItem(interfaceOptions)
local msgDistanceControl
function MakeCombatMsgLevelControl(frame)
  local combatMsgLevelControl = frame:InsertNewOption("sliderbar", optionTexts.gameInfo.combatMsgLevel, nil, OIT_COMBAT_MSG_LEVEL)
  combatMsgLevelControl:SetMinMaxValues(1, 5)
  combatMsgLevelControl:SetValueStep(1)
  combatMsgLevelControl:SetPageStep(1)
  combatMsgLevelControl:SetValue(1, false)
  function combatMsgLevelControl:Init()
    self.originalValue = GetOptionItemValue(OIT_COMBAT_MSG_LEVEL)
    self:SetValue(self.originalValue + 1, false)
  end
  function combatMsgLevelControl:Save()
    local value = math.floor(self:GetValue()) - 1
    SetOptionItemValue(OIT_COMBAT_MSG_LEVEL, value)
  end
  function combatMsgLevelControl:OnSliderChanged(value)
    if msgDistanceControl ~= nil then
      if value == 1 then
        msgDistanceControl:SetValue(100, true)
        msgDistanceControl:SetEnable(false)
      else
        local dist = GetOptionItemValue(OIT_COMBAT_MSG_VISIBILITY)
        msgDistanceControl:SetValue(dist, true)
        msgDistanceControl:SetEnable(true)
      end
    end
  end
  combatMsgLevelControl:SetHandler("OnSliderChanged", combatMsgLevelControl.OnSliderChanged)
end
function MakeMouseSensitivityControl(frame)
  local sensitivityControl = frame:InsertNewOption("sliderbar", optionTexts.gameFunction.mouseSensitivity, nil, OIT_CR_SENSITIVITY, nil, true)
  local MIN, MAX = X2Option:GetMinxMaxOfMouseSensitivity()
  MIN = MIN or 0
  MAX = MAX or 20
  sensitivityControl:SetMinMaxValues(0, math.floor(MAX - MIN))
  local width = sensitivityControl:GetExtent()
  sensitivityControl:SetWidth(width - 37)
  local valLabel = W_CTRL.CreateLabel(".valLabel", sensitivityControl)
  valLabel:SetExtent(30, 20)
  valLabel:AddAnchor("LEFT", sensitivityControl, "RIGHT", 5, 0)
  valLabel.style:SetFontSize(FONT_SIZE.LARGE)
  valLabel.style:SetColorByKey("blue")
  sensitivityControl.valLabel = valLabel
  function sensitivityControl:OnSliderChanged(arg)
    local value = self:GetValue() or 0
    valLabel:SetText(tostring(math.floor(value)))
  end
  sensitivityControl:SetHandler("OnSliderChanged", sensitivityControl.OnSliderChanged)
  function sensitivityControl:Init()
    local value = GetOptionItemValue(OIT_CR_SENSITIVITY)
    if value ~= nil then
      value = value - MIN
      if value > 0 and value < 1 then
        value = 0
      end
      valLabel:SetText(tostring(value))
      self:SetValue(value, false)
    end
  end
  function sensitivityControl:Save()
    local value = math.floor(self:GetValue())
    value = value + MIN
    SetOptionItemValue(OIT_CR_SENSITIVITY, value)
  end
end
function MakeCombatMsgDstControl(frame)
  local localePath = optionTexts.gameInfo
  local distance = {}
  distance[1] = localePath.combatMsgDistance.controlStr[1]
  distance[2] = localePath.combatMsgDistance.controlStr[#localePath.combatMsgDistance.controlStr]
  local combatMsgDistanceControl = frame:InsertNewOption("sliderbar", localePath.combatMsgDistance, nil, OIT_COMBAT_MSG_VISIBILITY, nil, true)
  combatMsgDistanceControl:SetMinMaxValues(0, 100)
  combatMsgDistanceControl:SetValue(50, false)
  local width = combatMsgDistanceControl:GetExtent()
  combatMsgDistanceControl:SetWidth(width - 37)
  local percentLabel = W_CTRL.CreateLabel(".percentLabel", combatMsgDistanceControl)
  percentLabel:SetExtent(30, 20)
  percentLabel:AddAnchor("LEFT", combatMsgDistanceControl, "RIGHT", 5, 0)
  percentLabel.style:SetColorByKey("blue")
  percentLabel.style:SetFontSize(FONT_SIZE.LARGE)
  combatMsgDistanceControl.percentLabel = percentLabel
  function combatMsgDistanceControl:OnSliderChanged(arg)
    local value = self:GetValue() or 0
    percentLabel:SetText(tostring(math.floor(value)))
  end
  combatMsgDistanceControl:SetHandler("OnSliderChanged", combatMsgDistanceControl.OnSliderChanged)
  function combatMsgDistanceControl:Init()
    local msgLevel = GetOptionItemValue(OIT_COMBAT_MSG_LEVEL)
    if msgLevel == 0 then
      self:SetValue(100, true)
      self:SetEnable(false)
    else
      self.originalValue = GetOptionItemValue(OIT_COMBAT_MSG_VISIBILITY)
      percentLabel:SetText(tostring(math.floor(self.originalValue)))
      self:SetValue(self.originalValue, false)
    end
  end
  msgDistanceControl = combatMsgDistanceControl
end
function MakeMapQuestDstControl(frame)
  local displayMode = frame:InsertNewOption("radiobuttonV", optionTexts.gameInfo.givenQuestDisplayMode, nil, OIT_GIVEN_QUEST_DISTANCE_DISPLAY_MODE)
  local mapQuestDistanceControl = frame:InsertNewOption("sliderbar", optionTexts.gameInfo.mapQuestDistance, nil, OIT_OPTION_MAP_GIVEN_QUEST_DISTANCE)
  mapQuestDistanceControl:SetMinMaxValues(1, 4)
  mapQuestDistanceControl:SetValueStep(1)
  mapQuestDistanceControl:SetPageStep(1)
  mapQuestDistanceControl:SetValue(1, false)
  function mapQuestDistanceControl:Init()
    self.originalValue = GetOptionItemValue(OIT_OPTION_MAP_GIVEN_QUEST_DISTANCE)
    self:SetValue(self.originalValue, false)
  end
  function mapQuestDistanceControl:Save()
    local value = math.floor(self:GetValue())
    SetOptionItemValue(OIT_OPTION_MAP_GIVEN_QUEST_DISTANCE, value)
    worldmap:ReloadAllInfo()
    roadmap:ReloadAllInfo()
  end
  local function OnRadioChanged(self, index, dataValue)
    local enable = dataValue == 2
    mapQuestDistanceControl:SetEnable(enable)
  end
  displayMode:SetHandler("OnRadioChanged", OnRadioChanged)
  displayMode.InitProc = OnRadioChanged
end
function MakeGameLogsControl(frame)
  local localePath = optionTexts.gameInfo
  local gameLogsLifeTimeControl = frame:InsertNewOption("sliderbar", localePath.gameLogsLifeTime, nil, OIT_OPTION_GAME_LOGS_LIFE_TIME, nil, true)
  gameLogsLifeTimeControl:SetMinMaxValues(0, 60)
  gameLogsLifeTimeControl:SetValue(0, false)
  local width = gameLogsLifeTimeControl:GetExtent()
  gameLogsLifeTimeControl:SetWidth(width - 37)
  local percentLabel = W_CTRL.CreateLabel(".percentLabel", gameLogsLifeTimeControl)
  percentLabel:SetExtent(30, 20)
  percentLabel:AddAnchor("LEFT", gameLogsLifeTimeControl, "RIGHT", 5, 0)
  percentLabel.style:SetAlign(ALIGN_CENTER)
  percentLabel.style:SetColorByKey("blue")
  percentLabel.style:SetFontSize(FONT_SIZE.LARGE)
  gameLogsLifeTimeControl.percentLabel = percentLabel
  function gameLogsLifeTimeControl:OnSliderChanged(arg)
    local value = self:GetValue() or 0
    percentLabel:SetText(tostring(math.floor(value)))
  end
  gameLogsLifeTimeControl:SetHandler("OnSliderChanged", gameLogsLifeTimeControl.OnSliderChanged)
  function gameLogsLifeTimeControl:Init()
    self.originalValue = GetOptionItemValue(OIT_OPTION_GAME_LOGS_LIFE_TIME)
    percentLabel:SetText(tostring(math.floor(self.originalValue)))
    self:SetValue(self.originalValue, false)
  end
  function gameLogsLifeTimeControl:Save()
    local value = math.floor(self:GetValue())
    SetOptionItemValue(OIT_OPTION_GAME_LOGS_LIFE_TIME, value)
  end
end
function MakeNameTagModeControl(frame)
  local indentation = 10
  local titleControl = frame:InsertNewOption("subBigTitle", optionTexts.nameTagInfo.subtitleNameTagMode)
  local nameTagModeControl = frame:InsertNewOption("radiobuttonG", optionTexts.nameTagInfo.nameTagMode, nil, OIT_NAME_TAG_MODE, nil, nil, indentation)
  local nameTagModeFrame = nameTagModeControl:GetParent()
  local desc = nameTagModeFrame:CreateChildWidget("label", "desc", 0, true)
  desc:SetHeight(FONT_SIZE.MIDDLE)
  desc:SetWidth(nameTagModeControl:GetWidth())
  desc.style:SetAlign(ALIGN_LEFT)
  desc.style:SetColorByKey("original_light_gray")
  desc:SetText(GetUIText(OPTION_TEXT, "option_item_subtitle_nameTag_mode_desc"))
  nameTagModeControl:AttachChildWidget(nameTagModeControl, desc, {
    "TOPLEFT",
    nameTagModeControl,
    "BOTTOMLEFT",
    0,
    17
  }, 25)
  local bg = CreateContentBackground(nameTagModeControl, "TYPE2", "default")
  bg:AddAnchor("TOPLEFT", nameTagModeControl, -10, -10)
  bg:AddAnchor("BOTTOMRIGHT", nameTagModeControl, 0, 10)
  local startCtrl = titleControl
  local lastCtrl = nameTagModeControl
  MakeBackgroundImg(startCtrl, lastCtrl)
  local function NameTagModeChanged(self, index, dataValue)
    if index == nil or index == 0 then
      return
    end
    local nameTagMode = index - 1
    local list = X2Option:GetSubOptionItemList(OIT_NAME_TAG_MODE, nameTagMode)
    if list == nil then
      return
    end
    frame:UpdateOptionControlList(list)
    frame:UpdateNameTagEnableStates()
  end
  nameTagModeControl:SetHandler("OnRadioChanged", NameTagModeChanged)
  return nameTagModeControl
end
function MakeNameTagShowControl(frame)
  local localePath = optionTexts.nameTagInfo
  local indentation = 10
  frame:InsertNewOption("checkbox", localePath.showAppellation, nil, OIT_NAME_TAG_APPELLATION_SHOW, nil, nil, indentation)
  frame:InsertNewOption("checkbox", localePath.showFaction, nil, OIT_NAME_TAG_FACTION_SHOW, nil, nil, indentation, OPTION_ITEM_TARGET_ANCHOR_LEFT)
  frame:InsertNewOption("checkbox", localePath.showHp, nil, OIT_NAME_TAG_HP_SHOW, nil, nil, indentation)
end
function MakeCustomCloneControl(parent)
  local modeChkBox = parent:InsertNewOption("checkbox", optionTexts.gameFunction.customCloneMode, nil, OIT_E_CUSTOM_CLONE_MODE)
  local modeSlider = parent:InsertNewOption("sliderbar", optionTexts.gameFunction.customMaxCloneModel, nil, OIT_E_CUSTOM_MAX_CLONE_MODEL)
  local valueStrs = optionTexts.gameFunction.customMaxCloneModel.controlStr
  modeSlider:SetMinMaxValues(1, #valueStrs)
  modeSlider:SetValueStep(1)
  modeSlider:SetPageStep(1)
  local disableBg = modeSlider:CreateDrawable(TEXTURE_PATH.SCROLL, "disable_bg", "background")
  disableBg:SetInset(0, 0, 0, 0)
  disableBg:SetHeight(6)
  disableBg:RemoveAllAnchors()
  disableBg:AddAnchor("LEFT", modeSlider, "CENTER", 0, -1)
  disableBg:AddAnchor("RIGHT", modeSlider, "RIGHT", -7, -1)
  disableBg:SetTextureColor("disable")
  local customMaxCloneModel, customMaxModel
  function SetCustomCloneMode()
    local isMode = modeChkBox:GetChecked()
    if isMode then
      modeSlider:SetValue(customMaxCloneModel, false)
    else
      modeSlider:SetValue(customMaxModel, false)
    end
    local labelColor = isMode and "default" or "gray"
    for i = 4, 5 do
      modeSlider.label[i].style:SetColorByKey(labelColor)
      modeSlider.marking[i]:SetTextureColor(labelColor)
    end
    disableBg:SetVisible(not isMode)
  end
  function modeChkBox:OnCheckChanged()
    SetCustomCloneMode()
  end
  modeChkBox:SetHandler("OnCheckChanged", modeChkBox.OnCheckChanged)
  function modeSlider:Init()
    customMaxCloneModel = GetOptionItemValue(OIT_E_CUSTOM_MAX_CLONE_MODEL)
    customMaxModel = GetOptionItemValue(OIT_E_CUSTOM_MAX_MODEL)
    SetCustomCloneMode()
  end
  function modeSlider:OnSliderChanged(arg)
    if modeChkBox:GetChecked() then
      customMaxCloneModel = arg
    else
      if arg > 3 then
        modeSlider:SetValue(3, false)
      end
      customMaxModel = math.min(arg, 3)
    end
  end
  modeSlider:SetHandler("OnSliderChanged", modeSlider.OnSliderChanged)
  function modeSlider:Save()
    SetOptionItemValue(OIT_E_CUSTOM_MAX_CLONE_MODEL, customMaxCloneModel)
    SetOptionItemValue(OIT_E_CUSTOM_MAX_MODEL, customMaxModel)
  end
  function modeSlider:Cancel()
  end
end
function CreateNameTagOptionFrame(parent, subFrameIndex)
  local indentation = 10
  local localePath = optionTexts.nameTagInfo
  local frame = CreateOptionSubFrame(parent, subFrameIndex)
  local nameTagModeControl = MakeNameTagModeControl(frame)
  frame:InsertNewOption("subBigTitle", localePath.subtitleNameTag)
  MakeNameTagShowControl(frame)
  frame:InsertNewOption("subBigTitle", localePath.subtitleNameTagDetail)
  frame:InsertNewOption("checkbox", localePath.visibleMyName, nil, OIT_NAME_TAG_SELF_ENABLE, nil, nil, indentation)
  frame:InsertNewOption("checkbox", localePath.visibleNpc, nil, OIT_NAME_TAG_NPC_SHOW, nil, nil, indentation, OPTION_ITEM_TARGET_ANCHOR_LEFT)
  frame:InsertNewOption("checkbox", localePath.visibleParty, nil, OIT_NAME_TAG_PARTY_SHOW, nil, nil, indentation)
  frame:InsertNewOption("checkbox", localePath.visibleExpeditionMember, nil, OIT_NAME_TAG_EXPEDITION_SHOW, nil, nil, indentation, OPTION_ITEM_TARGET_ANCHOR_LEFT)
  frame:InsertNewOption("checkbox", localePath.visibleFriendlyPlayer, nil, OIT_NAME_TAG_FRIENDLY_SHOW, nil, nil, indentation)
  frame:InsertNewOption("checkbox", localePath.visibleHostilePlayer, nil, OIT_NAME_TAG_HOSTILE_SHOW, nil, nil, indentation, OPTION_ITEM_TARGET_ANCHOR_LEFT)
  frame:InsertNewOption("checkbox", localePath.visibleMyMate, nil, OIT_NAME_TAG_MY_MATE_SHOW, nil, nil, indentation)
  frame:InsertNewOption("checkbox", localePath.visibleFriendlyMate, nil, OIT_NAME_TAG_FRIENDLY_MATE_SHOW, nil, nil, indentation)
  frame:InsertNewOption("checkbox", localePath.visibleHostileMate, nil, OIT_NAME_TAG_HOSTILE_MATE_SHOW, nil, nil, indentation, OPTION_ITEM_TARGET_ANCHOR_LEFT)
  frame:InsertNewOption("checkbox", localePath.visibleExpeditionFamily, nil, OIT_NAME_TAG_EXPEDITIONFAMILY_SHOW, nil, nil, indentation)
  frame:InsertNewOption("radiobuttonH", localePath.characterPrivacyStatus, GetFeatureSet("useCharacterPrivacy"), OIT_OPTION_CHARACTER_PRIVACY_STATUS)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  frame:InsertNewOption("subBigTitle", localePath.selectionFactionInfo)
  local factionCtrl = frame:InsertNewOption("radiobuttonV", optionTexts.nameTagInfo.factionSelection, nil, OIT_NAME_TAG_FACTION_SELECTION, nil, nil, indentation)
  local factionCtrlFrame = factionCtrl:GetParent()
  local desc = factionCtrlFrame:CreateChildWidget("textbox", "desc", 0, true)
  desc:SetExtent(factionCtrl:GetWidth(), FONT_SIZE.MIDDLE)
  desc.style:SetAlign(ALIGN_LEFT)
  desc.style:SetColorByKey("gray")
  desc:SetText(GetUIText(OPTION_TEXT, "option_item_subtitle_faction_desc"))
  desc:SetAutoResize(true)
  factionCtrl:AttachChildWidget(factionCtrl, desc, {
    "TOPLEFT",
    factionCtrl,
    "BOTTOMLEFT",
    0,
    17
  }, 25)
  function frame:UpdateNameTagEnableStates()
    local enableList = {
      OIT_NAME_TAG_APPELLATION_SHOW,
      OIT_NAME_TAG_FACTION_SHOW,
      OIT_NAME_TAG_HP_SHOW,
      OIT_NAME_TAG_FACTION_SELECTION
    }
    self:EnableOptionControlList(enableList, true)
    local isInInstance = X2BattleField:IsInInstantGame() or X2Indun:IsEntranceIndunMatch()
    if isInInstance == true then
      self:EnableOptionControlList(enableList, false)
    else
      local selectedNameTagMode = nameTagModeControl:GetChecked() - 1
      if selectedNameTagMode ~= NAME_TAG_MODE_DEFAULT then
        self:EnableOptionControlList(enableList, false)
      end
    end
  end
  function frame:InitAfter()
    self:UpdateNameTagEnableStates()
  end
  return frame
end
local MakeEnableCombatChatLogControl = function(frame)
  local checkEnableCombatChatLog = frame:InsertNewOption("checkbox", optionTexts.gameInfo.enableCombatChatLog, nil, OIT_OPTION_ENABLE_COMBAT_CHAT_LOG)
  function checkEnableCombatChatLog:Init()
    local enable = GetOptionItemValue(OIT_OPTION_ENABLE_COMBAT_CHAT_LOG)
    self:SetChecked(enable, false)
  end
  function checkEnableCombatChatLog:Save()
    if self:GetChecked() then
      SetOptionItemValue(OIT_OPTION_ENABLE_COMBAT_CHAT_LOG, 1)
    else
      SetOptionItemValue(OIT_OPTION_ENABLE_COMBAT_CHAT_LOG, 0)
    end
  end
end
local MakeEnableMiscChatLogControl = function(frame)
  local checkEnableMiscChatLog = frame:InsertNewOption("checkbox", optionTexts.gameInfo.enableMiscChatLog, nil, OIT_OPTION_ENABLE_MISC_CHAT_LOG)
  function checkEnableMiscChatLog:Init()
    local enable = GetOptionItemValue(OIT_OPTION_ENABLE_MISC_CHAT_LOG)
    self:SetChecked(enable, false)
  end
  function checkEnableMiscChatLog:Save()
    if self:GetChecked() then
      SetOptionItemValue(OIT_OPTION_ENABLE_MISC_CHAT_LOG, 1)
    else
      SetOptionItemValue(OIT_OPTION_ENABLE_MISC_CHAT_LOG, 0)
    end
  end
end
function CreateGameInfoOptionFrame(parent, subFrameIndex)
  local localePath = optionTexts.gameInfo
  local frame = CreateOptionSubFrame(parent, subFrameIndex)
  frame:InsertNewOption("checkbox", localePath.visibleHealthText, nil, OIT_SHOWHEATLTHNUMBER)
  frame:InsertNewOption("checkbox", localePath.visibleManaPointText, nil, OIT_SHOWMAGICPOINTNUMBER)
  frame:InsertNewOption("checkbox", localePath.visibleBuffDuration, nil, OIT_SHOWBUFFDURATION)
  frame:InsertNewOption("checkbox", localePath.visibleTargetCastingBar, nil, OIT_SHOWTARGETCASTINGBAR)
  frame:InsertNewOption("checkbox", localePath.visibleTargetTargetCastingBar, nil, OIT_SHOWTARGETTOTARGETCASTINGBAR)
  frame:InsertNewOption("radiobuttonH", localePath.visibleMyEquipInfo, GetFeatureSet("targetEquipmentWnd"), OIT_VISIBLEMYEQUIPINFO)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  frame:InsertNewOption("checkbox", localePath.visibleTooltipSynergyInfo, nil, OIT_SKILL_SYNERGY_INFO_SHOW_TOOLTIP)
  frame:InsertNewOption("checkbox", localePath.visibleTooltipSkillDatailDamage, nil, OIT_SKILL_DETAIL_DAMAGE_SHOW_TOOLTIP)
  frame:InsertNewOption("checkbox", localePath.visibleMakerInfo, nil, OIT_ITEM_MAKER_INFO_SHOW_TOOLTIP)
  frame:InsertNewOption("radiobuttonH", localePath.SetFixedTooltipPosition, nil, OIT_FIXEDTOOLTIPPOSITION)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  frame:InsertNewOption("checkbox", localePath.visibleEmptyBagSlotCount, nil, OIT_SHOWEMPTYBAGSLOTCOUNTER)
  frame:InsertNewOption("checkbox", localePath.visibleChatBubble, nil, OIT_SHOWCHATBUBBLE)
  frame:InsertNewOption("checkbox", localePath.hideTutorial, nil, OIT_G_HIDE_TUTORIAL)
  frame:InsertNewOption("checkbox", localePath.visibleFps, nil, OIT_SHOWFPS)
  frame:InsertNewOption("checkbox", localePath.visibleGameTime, nil, OIT_SHOWGAMETIME)
  frame:InsertNewOption("checkbox", localePath.visibleServerTime, nil, OIT_SHOWSERVERTIME)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  frame:InsertNewOption("checkbox", localePath.enableSkillAlert, nil, OIT_OPTION_SKILL_ALERT_ENABLE)
  local skillAlertControl = frame:InsertNewOption("button", localePath.skillAlert)
  function skillAlertControl:OnClick()
    skillAlertControl.execute = true
    ShowSkillAlertOptionWnd(true)
  end
  skillAlertControl:SetHandler("OnClick", skillAlertControl.OnClick)
  function skillAlertControl:Init()
    skillAlertControl.execute = false
  end
  function skillAlertControl:Save()
    if skillAlertControl.execute then
    end
  end
  local skillAlertPositionControl = frame:InsertNewOption("radiobuttonH", localePath.skillAlertPosition, nil, OIT_OPTION_SKILL_ALERT_POSITION)
  local skillAlertOnRadioChangedFunc = function(self, index, dataValue)
    if dataValue == nil then
      return
    end
    ChangeSkillAlertPos(dataValue)
  end
  skillAlertPositionControl:SetHandler("OnRadioChanged", skillAlertOnRadioChangedFunc)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  MakeCombatMsgLevelControl(frame)
  frame:InsertNewOption("checkbox", localePath.combatMsgDisplayShipCollision, nil, OIT_COMBAT_MSG_DISPLAY_SHIP_COLLISION)
  MakeCombatMsgDstControl(frame)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  MakeMapQuestDstControl(frame)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  MakeEnableCombatChatLogControl(frame)
  MakeEnableMiscChatLogControl(frame)
  MakeGameLogsControl(frame)
  return frame
end
function CreateFunctionOptionFrame(parent, subFrameIndex)
  local localePath = optionTexts.gameFunction
  local frame = CreateOptionSubFrame(parent, subFrameIndex)
  if X2:IsEnteredWorld() then
    frame:InsertNewOption("checkbox", localePath.clickToMove, nil, OIT_CLICK_TO_MOVE)
    frame:InsertNewOption("checkbox", localePath.fireSkillOnDown, nil, OIT_FIRE_ACTION_ON_BUTTON_DOWN)
    frame:InsertNewOption("checkbox", localePath.AutoEnemyTarget, nil, OIT_AUTO_ENEMY_TARGETING, AutoEnemyTargetChanged)
    frame:InsertNewOption("checkbox", localePath.smartGroundTargeting, nil, OIT_SMART_GROUND_TARGETING)
    frame:InsertNewOption("checkbox", localePath.useCelerity, nil, OIT_USE_CELERITY_WITH_DOUBLE_FORWARD)
    frame:InsertNewOption("checkbox", localePath.useGliderWithDoubleJump, nil, OIT_GLIDER_START_WITH_DOUBLE_JUMP)
    frame:InsertNewOption("checkbox", localePath.useDoodadSmartPositioning, nil, OIT_DOODAD_SMART_POSITIONING)
    frame:InsertNewOption("checkbox", localePath.useDecorationSmartPositioning, nil, OIT_DECORATION_SMART_POSITIONING)
    frame:InsertNewOption("checkbox", localePath.mountOnlyMyPet, nil, OIT_OPTION_ITEM_MOUNT_ONLY_MY_PET)
    frame:InsertNewOption(OPTION_PARTITION_LINE)
    frame:InsertNewOption("checkbox", localePath.useCameraShake, nil, OIT_CAMERA_USE_SHAKE)
    frame:InsertNewOption("checkbox", localePath.showPlayerFrameLifeAlertEffect, nil, OIT_SHOWPLAYERFRAMELIFEALERTEFFECT)
    frame:InsertNewOption("checkbox", localePath.useQuestDirectingCloseUpCamera, nil, OIT_USEQUESTDIRECTINGCLOSEUPCAMERA)
    frame:InsertNewOption("checkbox", localePath.showGuideDecal, nil, OIT_SHOW_GUIDEDECAL)
    frame:InsertNewOption("checkbox", localePath.showLootWindow, nil, OIT_G_SHOW_LOOT_WINDOW)
    frame:InsertNewOption("checkbox", localePath.useOnlyMyPortal, nil, OIT_AUTO_USE_ONLY_MY_PORTAL)
    frame:InsertNewOption("checkbox", localePath.showCombatResourceWindow, nil, OIT_OPTION_SHOW_COMBAT_RESOURCE_WINDOW, ShowCombatResourceWindowHandler)
    frame:InsertNewOption("checkbox", localePath.useAutoRegistDistrict, nil, OIT_USE_AUTO_REGIST_DISTRICT)
    MakeCustomCloneControl(frame)
    frame:InsertNewOption(OPTION_PARTITION_LINE)
    frame:InsertNewOption("subBigTitle", localePath.subTitleInviteReject)
    frame:InsertNewOption("checkbox", localePath.ignorePartyInvitation, nil, OIT_G_IGNORE_PARTY_INVITE)
    frame:InsertNewOption("checkbox", localePath.ignoreRaidInvitation, nil, OIT_G_IGNORE_RAID_INVITE)
    if GetFeatureSet("blockJointRaid") == false then
      frame:InsertNewOption("checkbox", localePath.ignoreRaidJoint, nil, OIT_G_IGNORE_RAID_JOINT)
    end
    if GetFeatureSet("squad") then
      frame:InsertNewOption("checkbox", localePath.ignoreSquadInvitation, nil, OIT_G_IGNORE_SQUAD_INVITE)
    end
    frame:InsertNewOption("checkbox", localePath.ignoreExpeditionInvitation, nil, OIT_G_IGNORE_EXPEDITION_INVITE)
    frame:InsertNewOption("checkbox", localePath.ignoreFamilyInvitation, nil, OIT_G_IGNORE_FAMILY_INVITE)
    frame:InsertNewOption("checkbox", localePath.ignoreJuryInvitation, nil, OIT_G_IGNORE_JURY_INVITE)
    if GetFeatureSet("blockTradeByNft") == false then
      frame:InsertNewOption("checkbox", localePath.ignoreTradeInvitation, nil, OIT_G_IGNORE_TRADE_INVITE)
    end
    frame:InsertNewOption("checkbox", localePath.ignoreDuelInvitation, nil, OIT_G_IGNORE_DUEL_INVITE)
    frame:InsertNewOption(OPTION_PARTITION_LINE)
    frame:InsertNewOption("checkbox", localePath.ignoreWhisperInvitation, nil, OIT_G_IGNORE_WHISPER_INVITE)
    if optionLocale.useIgnoreChatFilter then
      frame:InsertNewOption("checkbox", localePath.ignoreChatFilter, nil, OIT_G_IGNORE_CHAT_FILTER)
    end
    frame:InsertNewOption("checkbox", localePath.useChatTimeStamp, nil, OIT_G_USE_CHAT_TIME_STAMP)
    frame:InsertNewOption(OPTION_PARTITION_LINE)
  end
  frame:InsertNewOption("subBigTitle", localePath.subTitleMouseInputOption)
  MakeMouseSensitivityControl(frame)
  frame:InsertNewOption("checkbox", localePath.mouseInvertXAxis, nil, OIT_CR_INVERT_X_AXIS)
  frame:InsertNewOption("checkbox", localePath.mouseInvertYAxis, nil, OIT_CR_INVERT_Y_AXIS)
  local cursorSizeCombobox = frame:InsertNewOption("combobox", localePath.cursorSize, nil, OIT_CURSOR_SIZE)
  local cursorSizes = X2Option:GetCursorSize()
  function cursorSizeCombobox:Init()
    self:Clear()
    local datas = {}
    for i = 1, #cursorSizes do
      table.insert(datas, {
        text = GetUIText(OPTION_TEXT, string.format("option_item_cursor_size_%d", cursorSizes[i])),
        value = cursorSizes[i]
      })
    end
    self:AppendItems(datas, false)
    self:SelectByValue(GetOptionItemValue(OIT_CURSOR_SIZE))
  end
  function cursorSizeCombobox:Save()
    local info = self:GetSelectedInfo()
    if info == nil then
      return
    end
    SetOptionItemValue(OIT_CURSOR_SIZE, info.value)
  end
  local basicCursorShapeCombobox = frame:InsertNewOption("combobox", localePath.basicCursorShape, nil, OIT_BASIC_CURSOR_SHAPE)
  local basicCursorShapes = X2Option:GetBasicCursorShape()
  function basicCursorShapeCombobox:Init()
    self:Clear()
    local datas = {}
    for i = 1, #basicCursorShapes do
      table.insert(datas, {
        text = GetUIText(OPTION_TEXT, string.format("option_item_basic_cursor_shape_%d", basicCursorShapes[i])),
        value = basicCursorShapes[i]
      })
    end
    self:AppendItems(datas, false)
    self:SelectByValue(GetOptionItemValue(OIT_BASIC_CURSOR_SHAPE))
  end
  function basicCursorShapeCombobox:Save()
    local info = self:GetSelectedInfo()
    if info == nil then
      return
    end
    SetOptionItemValue(OIT_BASIC_CURSOR_SHAPE, info.value)
  end
  if X2:IsEnteredWorld() then
    frame:InsertNewOption(OPTION_PARTITION_LINE)
    frame:InsertNewOption("checkbox", localePath.hideEnchantBroadcast, nil, OIT_OPTION_HIDE_ENCHANT_BROADCAST)
    frame:InsertNewOption("checkbox", localePath.overheadMarkerFixedSize, nil, OIT_OPTION_OVERHEAD_MARKER_FIXED_SIZE)
    frame:InsertNewOption("checkbox", localePath.hideMobilizationOrder, nil, OIT_OPTION_HIDE_MOBILIZATION_ORDER)
    frame:InsertNewOption("checkbox", localePath.hideBloodlustMode, nil, OIT_OPTION_HIDE_BLOODLUST_MODE)
    frame:InsertNewOption("checkbox", localePath.customSkillQueue, nil, OIT_OPTION_CUSTOM_SKILL_QUEUE)
  end
  return frame
end
