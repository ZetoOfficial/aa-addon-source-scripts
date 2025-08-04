RaidFrame = nil
RaidFrame2 = nil
RaidFrameSelectedTab = 1
RaidFrame2SelectedTab = 1
function GetPartyAndSlotIndex(memberIndex)
  if memberIndex == nil then
    return
  end
  memberIndex = memberIndex - 1
  if memberIndex < 0 then
    LuaAssert(string.format("memberIndex is invalid"))
    return
  end
  local maxPartyMember = X2Team:GetMaxPartyMembers()
  local party = math.floor(memberIndex / maxPartyMember) + 1
  local slot = math.floor(memberIndex % maxPartyMember) + 1
  return party, slot
end
function CreateRaidFrame(id)
  local w = SetViewOfRaidFrame(id)
  w.jointOrder = X2Team:GetMyTeamJointOrder()
  function w:OnShow()
    self:Refresh()
  end
  w:SetHandler("OnShow", w.OnShow)
  function w:Refresh(memberIndex)
    local MAX_RAID_PARTIES = X2Team:GetMaxParties()
    local party, slot = GetPartyAndSlotIndex(memberIndex)
    if X2Team:IsRaidTeam() == false then
      return
    end
    local curJointOrder = w:GetCurrentJointOrder()
    if party ~= nil then
      if slot ~= nil then
        if w.party[party].members[slot]:Refresh() then
          w.party[party]:Show(true)
        end
      else
        w.party[party]:Refresh()
      end
      if X2Team:CountTeamMembersInParty(curJointOrder, party) > 0 and X2Team:GetPartyVisible(curJointOrder, party) == true then
        w.party[party]:Show(true)
      else
        w.party[party]:Show(false)
      end
    else
      for i = 1, MAX_RAID_PARTIES do
        w.party[i]:Refresh()
        if X2Team:CountTeamMembersInParty(curJointOrder, i) > 0 and X2Team:GetPartyVisible(curJointOrder, i) == true then
          w.party[i]:Show(true)
        else
          w.party[i]:Show(false)
        end
      end
    end
  end
  function w:UpdateMovedMembers(fromMemberIndex, toMemberIndex)
    local party1, slot1 = GetPartyAndSlotIndex(fromMemberIndex)
    local party2, slot2 = GetPartyAndSlotIndex(toMemberIndex)
    if party1 == nil or slot1 == nil or party2 == nil or slot2 == nil then
      return
    end
    local MAX_RAID_PARTY_MEMBERS = X2Team:GetMaxPartyMembers()
    local memberIndex_1 = (party1 - 1) * MAX_RAID_PARTY_MEMBERS + (slot1 - 1) + 1
    local memberIndex_2 = (party2 - 1) * MAX_RAID_PARTY_MEMBERS + (slot2 - 1) + 1
    local member_1 = string.format("team%d", memberIndex_1)
    local member_2 = string.format("team%d", memberIndex_2)
    self.party[party1].members[slot1].combatIcon:SetVisible(X2Unit:UnitCombatState(member_1))
    self.party[party2].members[slot2].combatIcon:SetVisible(X2Unit:UnitCombatState(member_2))
    self.party[party1].members[slot1]:UpdateMarker()
    self.party[party1].members[slot1]:UpdateNameLabelWidth()
    self.party[party2].members[slot2]:UpdateMarker()
    self.party[party2].members[slot2]:UpdateNameLabelWidth()
  end
  function w:GetCurrentJointOrder()
    local curJointOrder = X2Team:GetMyTeamJointOrder()
    if curJointOrder ~= 0 then
      curJointOrder = w.jointOrder
    end
    return curJointOrder
  end
  function w:SetPartyVisible(party, visible)
    if party == nil or visible == nil then
      return
    end
    w.party[party]:Show(visible)
    if visible then
      w.party[party]:Refresh()
    end
  end
  function w:UpdateAllMembersCombatState()
    local maxPartyMembers = X2Team:GetMaxPartyMembers()
    local maxParties = X2Team:GetMaxParties()
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        local memberIndex = (i - 1) * maxPartyMembers + (j - 1) + 1
        RaidFrame.party[i].members[j].combatIcon:SetVisible(X2Unit:UnitCombatState(string.format("team%d", memberIndex)))
        if RaidFrame2 ~= nil then
          RaidFrame2.party[i].members[j].combatIcon:SetVisible(X2Unit:UnitCombatState(string.format("team%d", memberIndex)))
        end
      end
    end
  end
  function w:OnScale()
    self:OnShow()
  end
  w:SetHandler("OnScale", w.OnScale)
  local function ShowTroopBtn(visible)
    if visible ~= true then
      visible = false
    end
    w.tab:Show(visible)
    w.troopBtnBg:Show(visible)
  end
  ShowTroopBtn(false)
  local function UpdateTroopButton()
    if X2Team:GetMyTeamJointOrder() == 0 then
      ShowTroopBtn(false)
    else
      ShowTroopBtn(true)
    end
  end
  function w.tab:OnTabChangedProc(selected)
    UpdateTroopButton()
    w.jointOrder = selected
    if id == "raidFrame" then
      RaidFrameSelectedTab = selected
    else
      RaidFrame2SelectedTab = selected
    end
    w:Refresh()
  end
  w.tab:SelectTab(w.jointOrder)
  return w
end
local raidFrameEvents = {
  TEAM_MEMBERS_CHANGED = function(reason, value)
    if RaidFrame == nil then
      return
    end
    if reason == "joined" and value.isParty == false or reason == "refreshed" and value.isParty == false or reason == "leaved" and value.isParty == false or reason == "kicked" and value.isParty == false then
      if RaidFrame:GetCurrentJointOrder() == value.jointOrder then
        RaidFrame:Refresh(value.memberIndex)
      end
    elseif reason == "leaved_by_self" and value.isParty == false or reason == "dismissed" and value.isParty == false or reason == "kicked_by_self" and value.isParty == false then
      ToggleRaidFrame(false)
    elseif reason == "moved" then
      if RaidFrame:GetCurrentJointOrder() == value.jointOrder then
        RaidFrame:Refresh(value.memberIndex)
        RaidFrame:Refresh(value.newMemberIndex)
        RaidFrame:UpdateMovedMembers(value.memberIndex, value.newMemberIndex)
      end
    elseif reason == "refresh" then
      RaidFrame:Refresh()
    elseif RaidFrame:GetCurrentJointOrder() == value.jointOrder then
      RaidFrame:Refresh()
    end
    if reason ~= "refresh" and reason ~= "moved" then
      X2BattleField:RequestLeaveUserList()
    end
  end,
  TOGGLE_RAID_FRAME_PARTY = function(party, visible)
    if RaidFrame == nil then
      return
    end
    RaidFrame:SetPartyVisible(party, visible)
  end,
  TEAM_ROLE_CHANGED = function(jointOrder, memberIndex, role)
    local party, slot = GetPartyAndSlotIndex(memberIndex)
    if RaidFrame:GetCurrentJointOrder() == jointOrder then
      RaidFrame.party[party].members[slot]:ChangeHpBarTexture_role(RaidFrame.simple, role)
    end
  end,
  LOOTING_RULE_MASTER_CHANGED = function()
    if RaidFrame == nil then
      return
    end
    local maxPartyMembers = X2Team:GetMaxPartyMembers()
    local maxParties = X2Team:GetMaxParties()
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        RaidFrame.party[i].members[j]:UpdateLeaderMark()
      end
    end
  end,
  LOOTING_RULE_METHOD_CHANGED = function()
    if RaidFrame == nil then
      return
    end
    local maxPartyMembers = X2Team:GetMaxPartyMembers()
    local maxParties = X2Team:GetMaxParties()
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        RaidFrame.party[i].members[j]:UpdateLeaderMark()
      end
    end
  end,
  RAID_FRAME_SIMPLE_VIEW = function(simple)
    if RaidFrame == nil then
      return
    end
    RaidFrame:SetSimpleMode(simple)
  end,
  UNIT_COMBAT_STATE_CHANGED = function(arg1, arg2)
    if RaidFrame == nil then
      return
    end
    local maxPartyMembers = X2Team:GetMaxPartyMembers()
    local maxParties = X2Team:GetMaxParties()
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        RaidFrame.party[i].members[j]:ShowCombatIcon(arg1, arg2)
      end
    end
  end,
  TEAM_JOINT_BROKEN = function()
    if RaidFrame == nil then
      return
    end
    local jointOrder = X2Team:GetMyTeamJointOrder()
    if jointOrder == 0 then
      RaidFrame.tab:SelectTab(1)
      RaidFrameSelectedTab = 1
    else
      RaidFrame.tab:SelectTab(jointOrder)
      RaidFrameSelectedTab = jointOrder
    end
  end,
  TEAM_JOINTED = function()
    if RaidFrame == nil then
      return
    end
    local jointOrder = X2Team:GetMyTeamJointOrder()
    if jointOrder == 0 then
      RaidFrame.tab:SelectTab(RaidFrameSelectedTab)
    else
      RaidFrame.jointOrder = RaidFrameSelectedTab
      RaidFrame.tab:SelectTab(RaidFrameSelectedTab)
    end
  end
}
local raidFrame2Events = {
  TEAM_MEMBERS_CHANGED = function(reason, value)
    if RaidFrame2 == nil then
      return
    end
    if reason == "joined" and value.isParty == false or reason == "refreshed" and value.isParty == false or reason == "leaved" and value.isParty == false or reason == "kicked" and value.isParty == false then
      if RaidFrame2:GetCurrentJointOrder() == value.jointOrder then
        RaidFrame2:Refresh(value.memberIndex)
      end
    elseif reason == "leaved_by_self" and value.isParty == false or reason == "dismissed" and value.isParty == false or reason == "kicked_by_self" and value.isParty == false then
      ToggleRaidFrame2(false)
    elseif reason == "moved" then
      if RaidFrame2:GetCurrentJointOrder() == value.jointOrder then
        RaidFrame2:Refresh(value.memberIndex)
        RaidFrame2:Refresh(value.newMemberIndex)
        RaidFrame2:UpdateMovedMembers(value.memberIndex, value.newMemberIndex)
      end
    elseif reason == "refresh" then
      RaidFrame2:Refresh()
    elseif RaidFrame2:GetCurrentJointOrder() == value.jointOrder then
      RaidFrame2:Refresh()
    end
    if reason ~= "refresh" and reason ~= "moved" then
      X2BattleField:RequestLeaveUserList()
    end
  end,
  TOGGLE_RAID_FRAME_PARTY = function(party, visible)
    if RaidFrame2 == nil then
      return
    end
    RaidFrame2:SetPartyVisible(party, visible)
  end,
  TEAM_ROLE_CHANGED = function(jointOrder, memberIndex, role)
    local party, slot = GetPartyAndSlotIndex(memberIndex)
    if RaidFrame2:GetCurrentJointOrder() == jointOrder then
      RaidFrame2.party[party].members[slot]:ChangeHpBarTexture_role(RaidFrame2.simple, role)
    end
  end,
  LOOTING_RULE_MASTER_CHANGED = function()
    if RaidFrame2 == nil then
      return
    end
    local maxPartyMembers = X2Team:GetMaxPartyMembers()
    local maxParties = X2Team:GetMaxParties()
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        RaidFrame2.party[i].members[j]:UpdateLeaderMark()
      end
    end
  end,
  LOOTING_RULE_METHOD_CHANGED = function()
    if RaidFrame2 == nil then
      return
    end
    local maxPartyMembers = X2Team:GetMaxPartyMembers()
    local maxParties = X2Team:GetMaxParties()
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        RaidFrame2.party[i].members[j]:UpdateLeaderMark()
      end
    end
  end,
  RAID_FRAME_SIMPLE_VIEW = function(simple)
    if RaidFrame2 == nil then
      return
    end
    RaidFrame2:SetSimpleMode(simple)
  end,
  UNIT_COMBAT_STATE_CHANGED = function(arg1, arg2)
    if RaidFrame2 == nil then
      return
    end
    local maxPartyMembers = X2Team:GetMaxPartyMembers()
    local maxParties = X2Team:GetMaxParties()
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        RaidFrame2.party[i].members[j]:ShowCombatIcon(arg1, arg2)
      end
    end
  end,
  TEAM_JOINT_BROKEN = function()
    if RaidFrame2 == nil then
      return
    end
    local jointOrder = X2Team:GetMyTeamJointOrder()
    if jointOrder == 0 then
      RaidFrame2.tab:SelectTab(1)
      RaidFrame2SelectedTab = 1
    else
      RaidFrame2.tab:SelectTab(jointOrder)
      RaidFrame2SelectedTab = jointOrder
    end
  end,
  TEAM_JOINTED = function()
    if RaidFrame2 == nil then
      return
    end
    local jointOrder = X2Team:GetMyTeamJointOrder()
    if jointOrder == 0 then
      RaidFrame2.tab:SelectTab(RaidFrame2SelectedTab)
    else
      RaidFrame2.jointOrder = RaidFrame2SelectedTab
      RaidFrame2.tab:SelectTab(RaidFrame2SelectedTab)
    end
  end
}
function ToggleRaidFrame(show)
  if show and not X2Team:IsRaidTeam() then
    return
  end
  if show == false and RaidFrame == nil then
    return
  end
  if RaidFrame == nil then
    RaidFrame = CreateRaidFrame("raidFrame", "UIParent")
    RaidFrame:SetSimpleMode(X2Team:GetSimpleView())
    RaidFrame:EnableHidingIsRemove(true)
    RaidFrame:SetHandler("OnEvent", function(this, event, ...)
      raidFrameEvents[event](...)
    end)
    RegistUIEvent(RaidFrame, raidFrameEvents)
    AddUISaveHandlerByKey("raidFrame", RaidFrame)
    RaidFrame:ApplyLastWindowOffset()
    function RaidFrame:OnDeleted()
      RaidFrame = nil
    end
    RaidFrame:SetDeletedHandler(RaidFrame.OnDeleted)
  end
  local isShow = show
  if isShow == nil then
    isShow = not RaidFrame:IsVisible()
  end
  if isShow then
    if X2Team:GetRaidFrameVisible() == false then
      RaidFrame:Show(false)
      return
    end
    RaidFrame:UpdateAllMembersCombatState()
    local jointOrder = X2Team:GetMyTeamJointOrder()
    if RaidFrame.jointOrder ~= jointOrder then
      if jointOrder == 0 then
        RaidFrame.tab:SelectTab(1)
      else
        RaidFrame.tab:SelectTab(jointOrder)
      end
      RaidFrame.jointOrder = jointOrder
    end
  end
  RaidFrame:Show(isShow)
end
UIParent:SetEventHandler("TOGGLE_RAID_FRAME", ToggleRaidFrame)
if X2Team:IsRaidTeam() then
  ToggleRaidFrame(true)
end
local ConvertToRaidTeam = function()
  ToggleRaidFrame(true)
end
UIParent:SetEventHandler("CONVERT_TO_RAID_TEAM", ConvertToRaidTeam)
local LeftLoading = function()
  ToggleRaidFrame(X2Team:IsRaidTeam() and X2Team:GetRaidFrameVisible())
end
UIParent:SetEventHandler("LEFT_LOADING", LeftLoading)
function ToggleSecondRaidFrame()
  if RaidFrame2 == nil then
    ToggleRaidFrame2(true)
  else
    ToggleRaidFrame2(not RaidFrame2:IsVisible())
  end
end
function ToggleRaidFrame2(show)
  if show and not X2Team:IsRaidTeam() then
    return
  end
  if show == false and RaidFrame2 == nil then
    return
  end
  if RaidFrame2 == nil then
    RaidFrame2 = CreateRaidFrame("raidFrame2", "UIParent")
    RaidFrame2:SetSimpleMode(X2Team:GetSimpleView())
    RaidFrame2:EnableHidingIsRemove(true)
    RaidFrame2:SetHandler("OnEvent", function(this, event, ...)
      raidFrame2Events[event](...)
    end)
    RegistUIEvent(RaidFrame2, raidFrame2Events)
    AddUISaveHandlerByKey("raidFrame2", RaidFrame2)
    RaidFrame2:ApplyLastWindowOffset()
    function RaidFrame2:OnDeleted()
      RaidFrame2 = nil
    end
    RaidFrame2:SetDeletedHandler(RaidFrame2.OnDeleted)
  end
  local isShow = show
  if isShow == nil then
    isShow = not RaidFrame2:IsVisible()
  end
  if isShow then
    if X2Team:GetRaidFrameVisible() == false then
      RaidFrame2:Show(false)
      return
    end
    RaidFrame2:UpdateAllMembersCombatState()
    local jointOrder = X2Team:GetMyTeamJointOrder()
    if RaidFrame2.jointOrder ~= jointOrder then
      if jointOrder == 0 then
        RaidFrame2.tab:SelectTab(1)
      else
        RaidFrame2.tab:SelectTab(jointOrder)
      end
      RaidFrame2.jointOrder = jointOrder
    end
  end
  RaidFrame2:Show(isShow)
end
UIParent:SetEventHandler("TOGGLE_RAID_FRAME2", ToggleSecondRaidFrame)
function CopyRaidMembersToClipboard()
  local raidNameList = ""
  local maxPartyMembers = X2Team:GetMaxPartyMembers()
  local maxParties = X2Team:GetMaxParties()
  if RaidFrame ~= nil then
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        local charName = X2Unit:UnitName(RaidFrame.party[i].members[j]:Target())
        if charName ~= nil and charName ~= "" then
          if raidNameList == "" then
            raidNameList = charName
          else
            raidNameList = raidNameList .. "," .. charName
          end
        end
      end
    end
  end
  if RaidFrame2 ~= nil then
    for i = 1, maxParties do
      for j = 1, maxPartyMembers do
        local charName = X2Unit:UnitName(RaidFrame2.party[i].members[j]:Target())
        if charName ~= nil and charName ~= "" then
          if raidNameList == "" then
            raidNameList = charName
          else
            raidNameList = raidNameList .. "," .. charName
          end
        end
      end
    end
  end
  X2:SetClipboardText(raidNameList)
end
UIParent:SetEventHandler("COPY_RAID_MEMBERS_TO_CLIPBOARD", CopyRaidMembersToClipboard)
local raidFrameSettings
function ShowRaidFrameSettings()
  if raidFrameSettings == nil then
    raidFrameSettings = CreateWindow("raidFadeSettingWnd", "UIParent")
    raidFrameSettings:AddAnchor("CENTER", "UIParent", 0, 0)
    raidFrameSettings:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350), 250)
    raidFrameSettings:SetTitle(X2Locale:LocalizeUiText(RAID_TEXT, "raid_window_settings_title"))
    do
      local verticalOffset = 40
      local section = {}
      local sectionHeight = {
        70,
        100,
        50
      }
      for i = 1, 3 do
        section[i] = CreateEmptyWindow(string.format("section[%d]", i), raidFrameSettings)
        section[i]:Show(true)
        section[i]:SetHeight(sectionHeight[i])
        section[i]:AddAnchor("TOPLEFT", raidFrameSettings, 20, verticalOffset)
        section[i]:AddAnchor("TOPRIGHT", raidFrameSettings, -20, verticalOffset)
        verticalOffset = verticalOffset + sectionHeight[i]
      end
      local memberFadeDistTitle = raidFrameSettings:CreateChildWidget("label", "memberFadeDistTitle", 0, false)
      memberFadeDistTitle:SetHeight(20)
      memberFadeDistTitle:SetText(X2Locale:LocalizeUiText(RAID_TEXT, "raid_window_settings_fade_dist"))
      memberFadeDistTitle:AddAnchor("TOPLEFT", section[1], 0, 0)
      memberFadeDistTitle:AddAnchor("TOPRIGHT", section[1], 0, 0)
      memberFadeDistTitle.style:SetAlign(ALIGN_LEFT)
      memberFadeDistTitle.style:SetColorByKey("middle_brown")
      local spinner = W_ETC.CreateSpinner("window!spinner", raidFrameSettings, {spinnerWidth = 100, widthIncludedMaxButton = false})
      raidFrameSettings:RegisterStack(spinner)
      raidFrameSettings.spinner = spinner
      raidFrameSettings.spinner:AddAnchor("TOPLEFT", memberFadeDistTitle, "BOTTOMLEFT", 0, 2)
      raidFrameSettings.spinner:SetMinMaxValues(1, UNIT_VISIBLE_MAX_DISTANCE)
      raidFrameSettings.spinner:SetValue(RaidFrameMaxDist, true)
      raidFrameSettings.spinner:SetEnable(true)
      local miscSettingsTitle = raidFrameSettings:CreateChildWidget("label", "miscSettingsTitle", 0, false)
      miscSettingsTitle:SetHeight(20)
      miscSettingsTitle:SetText(X2Locale:LocalizeUiText(RAID_TEXT, "raid_window_settings_misc_title"))
      miscSettingsTitle:AddAnchor("TOPLEFT", section[2], 0, 0)
      miscSettingsTitle:AddAnchor("TOPRIGHT", section[2], 0, 0)
      miscSettingsTitle.style:SetAlign(ALIGN_LEFT)
      miscSettingsTitle.style:SetColorByKey("middle_brown")
      local checkboxDistanceLabelsData = {
        textData = {
          text = X2Locale:LocalizeUiText(RAID_TEXT, "raid_window_settings_dist_label")
        }
      }
      local checkboxDistanceLabels = CreateCheckButton("checkboxDistanceLabels", section[2], checkboxDistanceLabelsData)
      checkboxDistanceLabels:AddAnchor("TOPLEFT", miscSettingsTitle, "BOTTOMLEFT", 0, 2)
      checkboxDistanceLabels:SetChecked(RaidFrameDistanceLabel, false)
      raidFrameSettings.checkboxDistanceLabels = checkboxDistanceLabels
      local checkboxFadedDistanceButtonData = {
        textData = {
          text = X2Locale:LocalizeUiText(RAID_TEXT, "raid_window_settings_dist_label_faded")
        }
      }
      local checkboxFadedDistanceButton = CreateCheckButton("checkboxFadedDistanceButton", section[2], checkboxFadedDistanceButtonData)
      checkboxFadedDistanceButton:AddAnchor("TOPLEFT", checkboxDistanceLabels, "BOTTOMLEFT", 0, 2)
      checkboxFadedDistanceButton:SetChecked(RaidFrameDistanceOnFaded, false)
      raidFrameSettings.checkboxFadedDistanceButton = checkboxFadedDistanceButton
      local buttonSet = W_MODULE:Create("buttonSet", raidFrameSettings, W_MODULE.TYPES.BUTTON_SET)
      buttonSet:AddAnchor("TOPLEFT", section[3], 0, 0)
      buttonSet:AddButton("ok", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
        clickFunc = function()
          RaidFrameMaxDist = raidFrameSettings.spinner:GetCurValue()
          RaidFrameDistanceLabel = checkboxDistanceLabels:GetChecked()
          RaidFrameDistanceOnFaded = checkboxFadedDistanceButton:GetChecked()
          SaveRaidFrameSettings()
          raidFrameSettings:Show(false)
        end
      })
      buttonSet:AddButton("cancel", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
        clickFunc = function()
          raidFrameSettings:Show(false)
        end
      })
      raidFrameSettings:RegisterStack(buttonSet)
      raidFrameSettings.buttonSet = buttonSet
      raidFrameSettings:Enable(true)
    end
  else
    raidFrameSettings.spinner:SetValue(RaidFrameMaxDist, true)
    raidFrameSettings.checkboxDistanceLabels:SetChecked(RaidFrameDistanceLabel, false)
    raidFrameSettings.checkboxFadedDistanceButton:SetChecked(RaidFrameDistanceOnFaded, false)
  end
  raidFrameSettings:Show(true)
end
UIParent:SetEventHandler("SHOW_RAID_FRAME_SETTINGS", ShowRaidFrameSettings)
