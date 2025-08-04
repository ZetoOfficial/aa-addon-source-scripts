local MAX_RAID_PARTY_MEMBERS = X2Team:GetMaxPartyMembers()
local RAID_MARKER_SIZE = 18
RaidFrameMaxDist = UNIT_VISIBLE_MAX_DISTANCE
RaidFrameDistanceLabel = false
RaidFrameDistanceOnFaded = false
function LoadRaidFrameSettings()
  RaidFrameMaxDist = GetOptionItemValue("RaidFrameMaxDist")
  if RaidFrameMaxDist < 0 or RaidFrameMaxDist > UNIT_VISIBLE_MAX_DISTANCE then
    RaidFrameMaxDist = UNIT_VISIBLE_MAX_DISTANCE
  end
  RaidFrameDistanceLabel = GetOptionItemValue("RaidFrameDistanceLabel") == 1
  RaidFrameDistanceOnFaded = GetOptionItemValue("RaidFrameDistanceOnFaded") == 1
end
function SaveRaidFrameSettings()
  SetOptionItemValue("RaidFrameMaxDist", RaidFrameMaxDist)
  if RaidFrameDistanceLabel then
    SetOptionItemValue("RaidFrameDistanceLabel", 1)
  else
    SetOptionItemValue("RaidFrameDistanceLabel", 0)
  end
  if RaidFrameDistanceOnFaded then
    SetOptionItemValue("RaidFrameDistanceOnFaded", 1)
  else
    SetOptionItemValue("RaidFrameDistanceOnFaded", 0)
  end
end
LoadRaidFrameSettings()
function CreateRaidMember(parent, ownId, party, slot)
  local w = SetViewOfRaidMember(parent, ownId, slot)
  w:Show(false)
  w.memberIndex = (party - 1) * MAX_RAID_PARTY_MEMBERS + (slot - 1) + 1
  w.party = party
  w.slot = slot
  w.term = 0
  local raidFrame = parent:GetParent()
  function w:Target()
    local jointOrder = raidFrame:GetCurrentJointOrder()
    if jointOrder == 0 then
      return string.format("team%d", self.memberIndex)
    else
      return string.format("team_%d_%d", jointOrder, self.memberIndex)
    end
  end
  function w:IsJointMember()
    if X2Team:IsJointTeam() then
      local jointOrder, memberIndex = X2Team:GetMemberIndex(w:Target())
      if jointOrder ~= X2Team:GetMyTeamJointOrder() then
        return true
      end
    end
    return false
  end
  function w:ShowCombatIcon(arg1, arg2)
    if X2Unit:GetUnitId(w:Target()) == arg2 then
      self.combatIcon:SetVisible(arg1)
    end
  end
  function w:SetName(name)
    if name ~= nil then
      w.nameLabel:SetText(name)
    end
  end
  function w:SetMaxHp(maxHp)
    if maxHp ~= nil then
      w.hpBar.statusBar:SetMinMaxValuesForString("0", maxHp)
    end
  end
  function w:SetHp(hp)
    if hp ~= nil then
      w.hpBar.statusBar:SetValueForString(hp)
    end
  end
  function w:SetMaxMp(maxMp)
    if maxMp ~= nil then
      w.mpBar.statusBar:SetMinMaxValuesForString("0", maxMp)
    end
  end
  function w:SetMp(mp)
    if mp ~= nil then
      w.mpBar.statusBar:SetValueForString(mp)
    end
  end
  function w:UpdateName()
    local name = X2Unit:UnitName(w:Target())
    local myName = X2Unit:UnitName("player")
    if name == myName then
      self.nameLabel.style:SetColorByKey("raid_frame_my_name")
    else
      self.nameLabel.style:SetColorByKey("white")
    end
    self:SetName(name)
  end
  function w:UpdateMaxHp()
    local maxHp = X2Unit:UnitMaxHealth(w:Target())
    if maxHp == nil and self:IsJointMember() then
      maxHp = "100"
    end
    self:SetMaxHp(maxHp)
  end
  function w:UpdateHp()
    local hp = X2Unit:UnitHealth(w:Target())
    if hp == nil and self:IsJointMember() then
      hp = "100"
    end
    self:SetHp(hp)
  end
  function w:UpdateMaxMp()
    local maxMp = X2Unit:UnitMaxMana(w:Target())
    if maxMp == nil and self:IsJointMember() then
      maxMp = "100"
    end
    self:SetMaxMp(maxMp)
  end
  function w:UpdateMp()
    local mp = X2Unit:UnitMana(w:Target())
    if mp == nil and self:IsJointMember() then
      mp = "100"
    end
    self:SetMp(mp)
  end
  function w:UpdateBuff()
    w.buffWindow:BuffUpdate(w:Target())
  end
  function w:UpdateCombatIcon()
    if self:IsVisible() and self:Target() ~= nil then
      self.combatIcon:SetVisible(X2Unit:UnitCombatState(self:Target()))
    end
  end
  function w:ChangeHpBarTexture_role(simpleMode, role)
    if simpleMode then
      if role == TMROLE_TANKER then
        self.hpBar:ApplyBarTexture("s_hp_raid_tanker")
      elseif role == TMROLE_HEALER then
        self.hpBar:ApplyBarTexture("s_hp_raid_healer")
      elseif role == TMROLE_DEALER then
        self.hpBar:ApplyBarTexture("s_hp_raid_dealer")
      elseif role == TMROLE_RANGED_DEALER then
        self.hpBar:ApplyBarTexture("s_hp_raid_attacker_range")
      else
        self.hpBar:ApplyBarTexture("s_hp_raid")
      end
    elseif role == TMROLE_TANKER then
      self.hpBar:ApplyBarTexture("hp_raid_tanker")
    elseif role == TMROLE_HEALER then
      self.hpBar:ApplyBarTexture("hp_raid_healer")
    elseif role == TMROLE_DEALER then
      self.hpBar:ApplyBarTexture("hp_raid_dealer")
    elseif role == TMROLE_RANGED_DEALER then
      self.hpBar:ApplyBarTexture("hp_raid_attacker_range")
    else
      self.hpBar:ApplyBarTexture("hp_raid")
    end
  end
  function w:UpdateRoleOfHpBarTexture()
    local role = X2Team:GetRole(raidFrame:GetCurrentJointOrder(), self.memberIndex)
    local isOffline = X2Unit:UnitIsOffline(self:Target())
    if isOffline then
      if self.simple then
        self.hpBar:ApplyBarTexture("s_hp_raid_offline")
      else
        self.hpBar:ApplyBarTexture("hp_raid_offline")
      end
    else
      self:ChangeHpBarTexture_role(self.simple, role)
      if self.simple then
        self.mpBar:ApplyBarTexture("s_mp_raid")
      else
        self.mpBar:ApplyBarTexture("mp_raid")
      end
    end
  end
  function w:UpdateNameLabelWidth()
    local width = self.hpBar:GetWidth()
    if self.marker:IsVisible() then
      width = width - self.marker:GetWidth()
      if self.lootIcon:IsVisible() then
        width = width - self.lootIcon:GetWidth()
      elseif self.leaderMark:IsVisible() then
        width = width - self.leaderMark:GetWidth()
      end
    else
      width = width - 5
      if self.lootIcon:IsVisible() and self.leaderMark:IsVisible() then
        width = width - self.lootIcon:GetWidth() - self.leaderMark:GetWidth()
      elseif self.lootIcon:IsVisible() then
        width = width - self.lootIcon:GetWidth()
      elseif self.leaderMark:IsVisible() then
        width = width - self.leaderMark:GetWidth()
      end
    end
    self.nameLabel:SetWidth(width)
  end
  function w:UpdateLeaderMark()
    local authority = X2Unit:UnitTeamAuthority(self:Target())
    local targetName = X2Unit:UnitName(self:Target())
    local distributorName = X2Team:GetTeamDistributorName()
    self.leaderMark:Show(false)
    self.lootIcon:Show(false)
    if authority ~= nil then
      self.leaderMark:Show(true)
      self.leaderMark:SetMark(authority, true)
    end
    if distributorName == targetName then
      self.lootIcon:Show(true)
      self.lootIcon:RemoveAllAnchors()
      if self.leaderMark:IsVisible() then
        self.lootIcon:AddAnchor("TOPLEFT", self.leaderMark, "TOPRIGHT", 1, -2)
      else
        self.lootIcon:AddAnchor("TOPLEFT", self.leaderMark, 0, -2)
      end
    end
    self:UpdateNameLabelWidth()
    if self.lootIcon:IsVisible() then
      self.nameLabel:RemoveAllAnchors()
      self.nameLabel:AddAnchor("TOPLEFT", self.lootIcon, "TOPRIGHT", 1, 1)
    elseif self.leaderMark:IsVisible() then
      self.nameLabel:RemoveAllAnchors()
      self.nameLabel:AddAnchor("TOPLEFT", self.leaderMark, "TOPRIGHT", 2, -1)
    else
      self.nameLabel:RemoveAllAnchors()
      self.nameLabel:AddAnchor("TOPLEFT", self.hpBar, 3, 2)
    end
    if not self.simple then
      self.offlineLabel:RemoveAllAnchors()
      self.offlineLabel:AddAnchor("TOPLEFT", self.nameLabel, "BOTTOMLEFT", 0, -1)
    end
  end
  local GetTeamInPlayer = function()
    local myMemberIndex = X2Team:GetTeamPlayerIndex()
    local myJointOrder = X2Team:GetMyTeamJointOrder()
    if myJointOrder == 0 then
      return string.format("team%d", myMemberIndex)
    else
      return string.format("team_%d_%d", myJointOrder, myMemberIndex)
    end
  end
  function w:UpdateOffline()
    if self:Target() == GetTeamInPlayer() then
      return
    end
    local isOffline = X2Unit:UnitIsOffline(self:Target())
    if isOffline then
      self:TranslucenceFrame(false)
      if self.simple then
        self.hpBar:ApplyBarTexture("s_hp_raid_offline")
        self.mpBar:ApplyBarTexture("s_mp_raid_offline")
      else
        self.hpBar:ApplyBarTexture("hp_raid_offline")
        self.mpBar:ApplyBarTexture("mp_raid_offline")
      end
      self.nameLabel.style:SetColorByKey("dark_gray")
      self.offlineLabel:Show(not self.simple)
      self.distLabel:Show(false)
    else
      self.offlineLabel:Show(false)
      if RaidFrameDistanceLabel then
        self.distLabel:Show(not self.simple)
      end
      if self.simple then
        self.mpBar:ApplyBarTexture("s_mp_raid")
      else
        self.mpBar:ApplyBarTexture("mp_raid")
      end
    end
  end
  function w:UpdateDistance()
    if self:Target() == nil then
      return
    end
    local info = X2Unit:UnitDistance(self:Target())
    if info == nil then
      local myJointOrder = X2Team:GetMyTeamJointOrder()
      if X2Team:IsJointTeam() and raidFrame:GetCurrentJointOrder() ~= myJointOrder then
        local unitType = X2Unit:GetUnitTypeString(self:Target())
        if unitType == "party" then
          self:TranslucenceFrame(true)
          self.distLabel:Show(false)
        else
          self:TranslucenceFrame(false)
          self.distLabel:Show(false)
        end
      else
        self:TranslucenceFrame(false)
      end
      return
    end
    local targetName = X2Unit:UnitName(self:Target())
    local myName = X2Unit:UnitName("player")
    local showdistdata = false
    if info.distance >= UNIT_VISIBLE_MAX_DISTANCE or info.distance >= RaidFrameMaxDist then
      self:TranslucenceFrame(true)
      if RaidFrameDistanceOnFaded and RaidFrameDistanceLabel then
        showdistdata = true
      end
    else
      self:TranslucenceFrame(false)
      if RaidFrameDistanceLabel then
        showdistdata = true
      end
    end
    if showdistdata and targetName ~= myName then
      self.distLabel:Show(not self.simple)
      local str
      if info.over_distance then
        str = X2Locale:LocalizeUiText(COMMON_TEXT, "meter_initial", string.format("???"))
      else
        if info.distance < 0 then
          info.distance = 0
        end
        str = X2Locale:LocalizeUiText(COMMON_TEXT, "meter_initial", string.format("%.1f", info.distance))
      end
      self.distLabel:SetText(str)
    else
      self.distLabel:Show(false)
    end
  end
  function w:Refresh()
    if X2Team:IsRaidTeam() == true and X2Unit:UnitIsTeamMember(self:Target()) == true then
      self:Show(true)
      self:UpdateRoleOfHpBarTexture()
      self:UpdateName()
      self:UpdateMaxHp()
      self:UpdateHp()
      self:UpdateMaxMp()
      self:UpdateMp()
      self:UpdateBuff()
      self:UpdateLeaderMark()
      self:UpdateCombatIcon()
      self:UpdateDistance()
      self:UpdateOffline()
      self:UpdateMarker()
      w.term = 0
      return true
    else
      self:Show(false)
    end
    return false
  end
  function w:UpdateMarker()
    self.marker:SetVisible(self.marker:SetMarker(X2Unit:GetOverHeadMarker(self:Target()), RAID_MARKER_SIZE))
  end
  function w:OnUpdate(dt)
    w.term = w.term + dt
    if w.term < 500 then
      return
    end
    w.term = 0
    if not X2Unit:UnitIsTeamMember(self:Target()) then
      return false
    end
    self:UpdateMaxHp()
    self:UpdateHp()
    self:UpdateMaxMp()
    self:UpdateMp()
    self:UpdateBuff()
    self:UpdateCombatIcon()
    self:UpdateMarker()
    if X2Unit:UnitIsOffline(self:Target()) then
      self:UpdateOffline()
    else
      if self.offlineLabel:IsVisible() then
        self.offlineLabel:Show(false)
      end
      self:UpdateDistance()
    end
    return true
  end
  w:SetHandler("OnUpdate", w.OnUpdate)
  local event = w.eventWindow
  function event:OnClick(arg)
    if not self:IsVisible() then
      return
    end
    local targetName = X2Unit:UnitName(w:Target())
    local myName = X2Unit:UnitName("player")
    if RaidFrame ~= nil and arg == "RightButton" then
      if myName == targetName then
        ActivatePopupMenu(w, "player")
      else
        local data = {
          jointOrder = raidFrame:GetCurrentJointOrder(),
          memberIndex = w.memberIndex
        }
        ActivatePopupMenu(w, "team", data)
      end
    end
    if arg == "LeftButton" and w:Target() ~= nil then
      X2Unit:TargetUnit(w:Target())
    end
  end
  event:SetHandler("OnClick", event.OnClick)
  local OnDragStart = function(delegator, callbacker)
    delegator:StartMoving()
  end
  event:SetDelegator("OnDragStart", raidFrame, OnDragStart)
  local OnDragStop = function(delegator, callbacker)
    delegator:StopMovingOrSizing()
  end
  event:SetDelegator("OnDragStop", raidFrame, OnDragStop)
  function event:OnEvent(event, ...)
    if event == "TEAM_MEMBERS_CHANGED" then
      if (arg[1] == "owner_changed" or arg[1] == "officer_changed") and (arg[2].memberIndex == w.memberIndex or arg[2].newMemberIndex == w.memberIndex) then
        w:UpdateLeaderMark()
      end
      local func = locale.team.msgFunc[arg1]
      if func ~= nil then
        local notifyMsg = func(arg[2].isParty, arg[2].jointOrder, arg[2].name, arg[2].teamRoleType)
        if notifyMsg ~= nil then
          X2Chat:DispatchChatMessage(CMF_PARTY_AND_RAID_INFO, notifyMsg)
        end
      end
    elseif event == "TEAM_MEMBER_DISCONNECTED" then
      if arg[1] == false and arg[2] == raidFrame:GetCurrentJointOrder() and arg[4] == w.memberIndex then
        w:UpdateOffline()
      end
    elseif event == "SET_OVERHEAD_MARK" then
      local memberId = X2Unit:GetUnitId(w:Target())
      if arg[1] ~= memberId then
        return
      end
      if not arg[3] then
        w.marker:SetVisible(false)
        w:UpdateNameLabelWidth()
        return
      end
      w:UpdateMarker()
      w:UpdateNameLabelWidth()
    elseif event == "ENTERED_WORLD" then
      w:UpdateMarker()
      w:UpdateNameLabelWidth()
    end
  end
  event:SetHandler("OnEvent", event.OnEvent)
  event:RegisterEvent("TEAM_MEMBERS_CHANGED")
  event:RegisterEvent("TEAM_MEMBER_DISCONNECTED")
  event:RegisterEvent("SET_OVERHEAD_MARK")
  event:RegisterEvent("ENTERED_WORLD")
  return w
end
