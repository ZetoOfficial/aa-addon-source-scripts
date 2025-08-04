function GetRolePolicyList()
  return {
    ROLE = 1,
    NAME = 2,
    INVITE = 3,
    EXPEL = 4,
    PROMOTE = 5,
    MANAGER_GF = 6,
    GF_BANK_VIEW = 7,
    GF_BANK_DEPOSIT = 8,
    GF_BANK_FETCH = 9,
    MANAGER_CONTRIBUTION = 10,
    JOIN_SIEGE = 11,
    SIEGEMASTER = 12,
    DOMINION_DECLARE = 13,
    CHAT = 14,
    MANAGER_CHAT = 15,
    INVITE_RAID = 16,
    MEMO = 17,
    SET_POLICY = 18,
    USE_INSTANCE = 19,
    MAX = 20
  }
end
function GetInterestList()
  return {
    "dungeon",
    "war",
    "sea",
    "raid",
    "adventure",
    "production"
  }
end
function GetTabViewOrderList()
  return {
    NAME = 1,
    LEVEL = 2,
    CLASS = 3,
    CONTRIBUTION = 4,
    WEEKLY_CONTRIBUTION_POINT = 5,
    POS = 6,
    MAX = 6
  }
end
function GetRolePolicy(mode)
  local RP = GetRolePolicyList()
  local function RolePolicy(rolePolicy)
    if rolePolicy == nil then
      return
    end
    rolePolicy[RP.INVITE_RAID] = true
    rolePolicy[RP.MEMO] = false
    rolePolicy[RP.SET_POLICY] = rolePolicy[RP.ROLE] == 255 and true or false
    return rolePolicy
  end
  if mode == "all" then
    local rolePolicies = X2Faction:GetAllExpeditionRolePolicies()
    if rolePolicies == nil then
      return
    end
    for i = 1, #rolePolicies do
      rolePolicies[i] = RolePolicy(rolePolicies[i])
    end
    return rolePolicies
  elseif mode == "my" then
    local rolePolicy = X2Faction:GetExpeditionMyRolePolicy()
    return RolePolicy(rolePolicy)
  elseif type(mode) == "number" then
    local rolePolicy = X2Faction:GetExpeditionRolePolicy(mode)
    return RolePolicy(rolePolicy)
  end
end
function CreateRoleIconDrawable(widget, smallIcon)
  local roleIcon = widget:CreateChildWidget("label", "roleIcon", 0, true)
  roleIcon:AddAnchor("TOPLEFT", widget, 0, 0)
  roleIcon:Raise()
  local texture = widget:CreateDrawable("ui/button/expedition.dds", "none_df", "artwork")
  texture:AddAnchor("CENTER", roleIcon, 0, 0)
  roleIcon.texture = texture
  local coordKeys = {}
  if smallIcon then
    table.insert(coordKeys, "none_df_small")
    table.insert(coordKeys, "member_df_small")
    table.insert(coordKeys, "officer_df_small")
    table.insert(coordKeys, "subowner_df_small")
    table.insert(coordKeys, "owner_df_small")
  else
    table.insert(coordKeys, "none_df")
    table.insert(coordKeys, "member_df")
    table.insert(coordKeys, "officer_df")
    table.insert(coordKeys, "subowner_df")
    table.insert(coordKeys, "owner_df")
  end
  roleIcon.coordKeys = coordKeys
  function roleIcon:SetRoleIcon(role, offsetX, offsetY)
    local coordKey
    if role == 255 then
      coordKey = self.coordKeys[#self.coordKeys]
    else
      coordKey = self.coordKeys[role + 1]
    end
    self.texture:SetTextureInfo(coordKey)
  end
end
function CreateExpeditionInterestWnd(id, parent)
  local window = CreateSubOptionWindow(id, parent)
  window:SetExtent(160, 205)
  local title = window:CreateChildWidget("label", "title", 0, true)
  title:SetExtent(30, FONT_SIZE.LARGE)
  title:SetAutoResize(true)
  title.style:SetFontSize(FONT_SIZE.LARGE)
  title:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_interest_title"))
  title:AddAnchor("TOPLEFT", window, MARGIN.WINDOW_SIDE, MARGIN.WINDOW_SIDE)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetColorByKey("soft_brown")
  window.interestChks = {}
  local max_width = title:GetWidth()
  local function CheckWindowMaxWidth(width)
    if width > max_width then
      max_width = width
    end
  end
  local offset_y = 10
  local IR = GetInterestList()
  local initData = {
    textData = {
      text = "",
      color = "check_button_light"
    }
  }
  for i = 1, #IR do
    initData.textData.text = X2Locale:LocalizeUiText(COMMON_TEXT, string.format("expedition_interest_%s", IR[i]))
    initData.imageData = {
      path = TEXTURE_PATH.RAID_RECRUIT,
      key = string.format("icon_%s", IR[i])
    }
    local checkbox = CreateCheckButton(string.format("checkbox[%d]", i), window, initData)
    checkbox:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, offset_y)
    CheckWindowMaxWidth(checkbox:GetMaxWidth())
    offset_y = offset_y + 25
    window.interestChks[i] = checkbox
  end
  max_width = max_width + MARGIN.WINDOW_SIDE * 4612136378390124954
  window:SetWidth(max_width)
  return window
end
function GetConnetionStatusString(isOnline, posInfo)
  local posStr = ""
  if isOnline then
    posStr = GetUIText(COMMON_TEXT, "connection_status_connecting")
  else
    posStr = GetWorldLeaveTime(posInfo)
  end
  return posStr
end
