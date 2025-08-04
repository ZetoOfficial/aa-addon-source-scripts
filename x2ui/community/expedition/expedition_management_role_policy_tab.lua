local RP = GetRolePolicyList()
local function CanChangePolicy(myPolicy, otherPolicy)
  if myPolicy[RP.SET_POLICY] == true and myPolicy[RP.ROLE] > otherPolicy[RP.ROLE] then
    return true
  end
  return false
end
function CreateRolePolicy(id, wnd)
  SetViewOfRolePolicy(id, wnd)
  local innerWnd = wnd.innerWnd
  function wnd:OnChangePolicy()
    local rolePolicies = GetRolePolicy("all")
    table.sort(rolePolicies, function(lhs, rhs)
      return lhs[RP.ROLE] > rhs[RP.ROLE] and true or false
    end)
    local myRolePolicy = GetRolePolicy("my")
    local function ResetChangeRoleName(editable)
      innerWnd.changeRoleName:Show(editable)
      innerWnd.roleName:Show(true)
    end
    local function SetSeletedRoleButton(index)
      for i = 1, #rolePolicies do
        if i == index then
          SetBGHighlighted_table(wnd.roles[i], true, ROLE_BUTTON_STYLE_TABLE[i])
        else
          SetBGHighlighted_table(wnd.roles[i], false, ROLE_BUTTON_STYLE_TABLE[i])
        end
      end
    end
    local function SetRoleInfo(btn, roleId, roleName, count)
      function btn:OnClick(arg)
        if arg == "LeftButton" then
          local rolePolicy = GetRolePolicy(roleId)
          SetSeletedRoleButton(count)
          innerWnd.roleName:SetText(roleName)
          innerWnd.roleIcon:SetRoleIcon(roleId)
          for i = 1, #innerWnd.chks do
            if rolePolicy[innerWnd.chks[i].rp] ~= nil then
              innerWnd.chks[i]:SetChecked(rolePolicy[innerWnd.chks[i].rp])
            end
          end
          local editable = CanChangePolicy(myRolePolicy, rolePolicy)
          for i = 1, #innerWnd.chks do
            innerWnd.chks[i]:SetEnableCheckButton(editable)
          end
          local guildBank = X2Player:GetFeatureSet().guildBank and X2Faction:IsGuildFunctionsUnlocked()
          for i = 1, #innerWnd.chks do
            if innerWnd.chks[i].rp >= RP.MANAGER_GF and innerWnd.chks[i].rp <= RP.MANAGER_CONTRIBUTION then
              innerWnd.chks[i]:Show(guildBank)
            end
          end
          btn.rolePolicy = rolePolicy
          wnd.curRoleBtn = btn
          if editable then
            innerWnd.titleStyle:SetColorByKey("default")
          else
            innerWnd.titleStyle:SetColorByKey("default_row_alpha")
          end
          innerWnd:ShowRightButtons(editable)
          local blockRename = X2Player:GetFeatureSet().blockRename
          if myRolePolicy[RP.ROLE] == 255 and not blockRename then
            ResetChangeRoleName(true)
          else
            ResetChangeRoleName(editable and not blockRename)
          end
        end
      end
      btn:SetHandler("OnClick", btn.OnClick)
    end
    for i = 1, #rolePolicies do
      SetRoleInfo(wnd.roles[i], rolePolicies[i][RP.ROLE], rolePolicies[i][RP.NAME], i)
    end
    innerWnd.buttonSet:UpdateButton("apply", {
      clickFunc = function()
        local policy = {}
        for i = 1, RP.MAX - 1 do
          policy[i] = wnd.curRoleBtn.rolePolicy[i]
        end
        for i = 1, #innerWnd.chks do
          policy[innerWnd.chks[i].rp] = innerWnd.chks[i]:GetChecked()
        end
        X2Faction:ChangeExpeditionRolePolicy(policy)
      end
    })
    innerWnd.buttonSet:UpdateButton("cancel", {
      clickFunc = function()
        wnd.curRoleBtn:OnClick("LeftButton")
      end
    })
    innerWnd.buttonSet:UpdateButton("dismiss", {
      clickFunc = function()
        X2Faction:DismissExpedition()
        local blockRename = X2Player:GetFeatureSet().blockRename
        ResetChangeRoleName(not blockRename)
      end
    })
    local owner = myRolePolicy[RP.ROLE] == 255 and true or false
    innerWnd:ShowLeftButtons(owner)
    innerWnd:ShowLeaveButton(not owner)
    if wnd.curRoleBtn == nil then
      wnd.roles[1]:OnClick("LeftButton")
    else
      wnd.curRoleBtn:OnClick("LeftButton")
    end
  end
  function wnd:RefreshTab()
    if X2Faction:IsExpedInfoLoaded() == false then
      return
    end
    self:OnChangePolicy()
  end
  function wnd:SetChangeRoleNameHandler()
    local function LeftClickFunc()
      ShowDialogChangeFactionRoleName(wnd, wnd.curRoleBtn.rolePolicy)
    end
    ButtonOnClickHandler(innerWnd.changeRoleName, LeftClickFunc)
  end
  wnd:SetChangeRoleNameHandler()
end
