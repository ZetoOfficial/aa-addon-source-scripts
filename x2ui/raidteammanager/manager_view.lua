local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local MAX_RAID_PARTIES = X2Team:GetMaxParties()
function SetViewOfRaidTeamManagerFrame(id, parent)
  local w = CreateWindow(id, parent)
  w:Show(false)
  w:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600), 410)
  w:AddAnchor("CENTER", "UIParent", 0, 0)
  w:SetTitle(locale.raid.title)
  w:SetCloseOnEscape(true)
  w:SetSounds("raid_team")
  local tab = W_TAB.CreateTab("tab", w)
  tab:AddAnchor("TOPLEFT", w, sideMargin, titleMargin)
  tab:AddAnchor("RIGHT", w, -sideMargin, 0)
  local tabTexts = {}
  table.insert(tabTexts, GetCommonText("raid_joint_name", 1))
  if not X2Player:GetFeatureSet().blockJointRaid then
    table.insert(tabTexts, GetCommonText("raid_joint_name", 2))
  end
  tab:AddTabs(tabTexts)
  w.tab = tab
  local dismissRaidBtn = w:CreateChildWidget("button", "dismissRaidBtn", 0, true)
  dismissRaidBtn:AddAnchor("BOTTOMRIGHT", w, -sideMargin, -sideMargin)
  dismissRaidBtn:SetText(locale.raid.dismissRaid)
  dismissRaidBtn:SetStyle("text_default")
  dismissRaidBtn:Show(false)
  local changeToRaidBtn = w:CreateChildWidget("button", "changeToRaidBtn", 0, true)
  changeToRaidBtn:AddAnchor("BOTTOMRIGHT", w, -sideMargin, -sideMargin)
  changeToRaidBtn:SetText(GetUIText(TEAM_TEXT, "change_to_raid"))
  changeToRaidBtn:SetStyle("text_default")
  local rangeInviteBtn = w:CreateChildWidget("button", "rangeInviteBtn", 0, true)
  rangeInviteBtn:AddAnchor("RIGHT", changeToRaidBtn, "LEFT", 0, 0)
  rangeInviteBtn:SetText(GetUIText(TEAM_TEXT, "range_invite"))
  rangeInviteBtn:SetStyle("text_default")
  local searchBtn = w:CreateChildWidget("button", "searchBtn", 0, true)
  searchBtn:AddAnchor("RIGHT", rangeInviteBtn, "LEFT", -8, 0)
  searchBtn:SetStyle("button_search")
  local buttonTable = {
    dismissRaidBtn,
    changeToRaidBtn,
    rangeInviteBtn
  }
  AdjustBtnLongestTextWidth(buttonTable)
  local raidOptionBtn = w:CreateChildWidget("button", "raidOptionBtn", 0, true)
  raidOptionBtn:AddAnchor("BOTTOMLEFT", w, sideMargin, -sideMargin)
  raidOptionBtn:SetText(locale.raid.option)
  raidOptionBtn:SetStyle("text_default")
  local raidRoleBtn = w:CreateChildWidget("button", "raidRoleBtn", 0, true)
  raidRoleBtn:AddAnchor("LEFT", raidOptionBtn, "RIGHT", 0, 0)
  raidRoleBtn:SetText(locale.raid.setMyRole)
  raidRoleBtn:SetStyle("text_default")
  local buttonTable = {raidOptionBtn, raidRoleBtn}
  AdjustBtnLongestTextWidth(buttonTable)
  local raidOptionFrame = CreateRaidOptionFrame("raidOptionFrame", raidOptionBtn)
  w.raidOptionFrame = raidOptionFrame
  local raidRoleFrame = CreateRoleFrame("raidRoleFrame", raidRoleBtn)
  raidRoleFrame:AddAnchor("TOPLEFT", raidRoleBtn, "TOPRIGHT", 0, 0)
  function raidRoleFrame:GetMyRole()
    local myIndex = X2Team:GetTeamPlayerIndex()
    local myJointOrder = X2Team:GetMyTeamJointOrder()
    local role = X2Team:GetRole(myJointOrder, myIndex)
    return role
  end
  function raidRoleFrame:SetMyRole(role)
    X2Team:SetRole(role)
  end
  w.raidRoleFrame = raidRoleFrame
  local party = {}
  for i = 1, MAX_RAID_PARTIES do
    party[i] = CreateRaidTeamManagerParty(string.format("party[%d]", i), w, i)
    if i < 6 then
      party[i]:AddAnchor("TOPLEFT", tab.selectedButton[1], "BOTTOMLEFT", (i - 1) * (RAID_TEAM_MANAGER_PARTY_WIDTH + sideMargin / 4608533498688228557), 16)
    else
      party[i]:AddAnchor("TOPLEFT", party[i - 5], "BOTTOMLEFT", 0, sideMargin * 4609434218613702656)
    end
  end
  w.party = party
  if not X2Player:GetFeatureSet().blockJointRaid then
    local rosterManagerBtn = w:CreateChildWidget("button", "rosterManagerBtn", 0, true)
    rosterManagerBtn:AddAnchor("TOPRIGHT", w, -sideMargin, 44)
    rosterManagerBtn:SetStyle("roster_setting")
    local summonBtn = w:CreateChildWidget("button", "summonBtn", 0, true)
    summonBtn:AddAnchor("RIGHT", rosterManagerBtn, "LEFT", 0, 0)
    summonBtn:SetStyle("raid_recall")
    local OnRosterManagerBtnEnter = function(self)
      SetTooltip(X2Locale:LocalizeUiText(COMMON_TEXT, "roster_save_button"), self)
    end
    rosterManagerBtn:SetHandler("OnEnter", OnRosterManagerBtnEnter)
    local OnSummonBtnEnter = function(self)
      SetTooltip(X2Locale:LocalizeUiText(COMMON_TEXT, "team_summon"), self)
    end
    summonBtn:SetHandler("OnEnter", OnSummonBtnEnter)
    function rosterManagerBtn:OnClick()
      ADDON:ShowContent(UIC_ROSTER_MANAGER_WND, true, {type = ROSTER_ROLE_MANAGE})
    end
    rosterManagerBtn:SetHandler("OnClick", rosterManagerBtn.OnClick)
  end
  return w
end
