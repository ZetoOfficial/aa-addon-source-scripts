local MAX_RAID_PARTY_MEMBERS = X2Team:GetMaxPartyMembers()
function CreateRaidTeamManagerParty(id, parent, party)
  local w = SetViewOfRaidTeamManagerParty(id, parent, party)
  w.party = party
  local event = w.eventWindow
  event:EnableDrag(true)
  function event:OnEnter()
    local myMemberIndex = X2Team:GetTeamPlayerIndex()
    local myJointOrder = X2Team:GetMyTeamJointOrder()
    if RaidTeamManager.jointOrder == myJointOrder and X2Team:IsTeamOwner(myJointOrder, myMemberIndex) then
      if raidteam_moving_member_index ~= nil and raidteam_moving_member_party ~= w.party then
        w.bg:SetVisible(false)
        self.bg:SetVisible(true)
      end
    elseif X2Team:IsPossibleMoveTeamMember(myMemberIndex) and raidteam_moving_member_index ~= nil and raidteam_moving_member_party ~= w.party then
      w.bg:SetVisible(false)
      self.bg:SetVisible(true)
    end
  end
  event:SetHandler("OnEnter", event.OnEnter)
  function event:OnLeave()
    self.bg:SetVisible(false)
    w.bg:SetVisible(w.visiblePartyBtn:GetChecked())
  end
  event:SetHandler("OnLeave", event.OnLeave)
  function event:OnDragReceive()
    self.bg:SetVisible(false)
    w.bg:SetVisible(w.visiblePartyBtn:GetChecked())
    local myMemberIndex = X2Team:GetTeamPlayerIndex()
    local myJointOrder = X2Team:GetMyTeamJointOrder()
    if RaidTeamManager.jointOrder == myJointOrder and X2Team:IsTeamOwner(myJointOrder, myMemberIndex) then
      if raidteam_moving_member_index ~= nil and raidteam_moving_member_party ~= w.party then
        X2Team:MoveTeamMemberToParty(raidteam_moving_member_index, w.party)
      end
    elseif X2Team:IsPossibleMoveTeamMember(myMemberIndex) and raidteam_moving_member_index ~= nil and raidteam_moving_member_party ~= w.party then
      X2Team:MoveTeamMemberToParty(raidteam_moving_member_index, w.party)
    end
  end
  event:SetHandler("OnDragReceive", event.OnDragReceive)
  function w:Refresh()
    for i = 1, MAX_RAID_PARTY_MEMBERS do
      w.member[i]:Refresh()
    end
    if RaidTeamManager == nil then
      return
    end
    local visible = X2Team:GetPartyVisible(RaidTeamManager.jointOrder, self.party)
    if visible ~= nil then
      self.visiblePartyBtn:SetChecked(visible)
    end
    if RaidFrame ~= nil then
      RaidFrame:SetPartyVisible(self.party, X2Team:GetPartyVisible(RaidTeamManager.jointOrder, self.party))
    end
  end
  function w.visiblePartyBtn:OnCheckChanged()
    X2Team:SetPartyVisible(RaidTeamManager.jointOrder, w.party, self:GetChecked())
    w.bg:SetVisible(self:GetChecked())
  end
  w.visiblePartyBtn:SetHandler("OnCheckChanged", w.visiblePartyBtn.OnCheckChanged)
  return w
end
