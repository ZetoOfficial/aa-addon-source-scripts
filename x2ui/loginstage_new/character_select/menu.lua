function CreateMenuWnd(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local buttonOffset = 10
  local wndHeight = 0
  local exitBtn = wnd:CreateChildWidget("button", "exitBtn", 0, true)
  exitBtn:AddAnchor("TOPRIGHT", wnd, 0, 0)
  exitBtn:SetStyle("login_stage_exit_game")
  wndHeight = math.max(wndHeight, exitBtn:GetHeight())
  local OnClickExitBtn = function()
    X2World:LeaveWorld(EXIT_CLIENT)
  end
  exitBtn:SetHandler("OnClick", OnClickExitBtn)
  local OnEnterExitBtn = function(self)
    SetTooltip(GetUIText(LOGIN_TEXT, "connectExit"), self)
  end
  exitBtn:SetHandler("OnEnter", OnEnterExitBtn)
  local optionBtn = wnd:CreateChildWidget("button", "optionBtn", 0, true)
  optionBtn:AddAnchor("RIGHT", exitBtn, "LEFT", -buttonOffset, 0)
  optionBtn:SetStyle("login_stage_option_game")
  wndHeight = math.max(wndHeight, optionBtn:GetHeight())
  local OnClickOptionBtn = function()
    ToggleOptionFrame()
  end
  optionBtn:SetHandler("OnClick", OnClickOptionBtn)
  local OnEnterOptionBtn = function(self)
    SetTooltip(GetUIText(OPTION_TEXT, "option"), self)
  end
  optionBtn:SetHandler("OnEnter", OnEnterOptionBtn)
  local lastBtn = optionBtn
  if ADDON:GetFeatureset() == true then
    local addonUiBtn = wnd:CreateChildWidget("button", "addonUiBtn", 0, true)
    addonUiBtn:AddAnchor("RIGHT", lastBtn, "LEFT", -buttonOffset, 0)
    addonUiBtn:SetStyle("login_stage_user_ui")
    wndHeight = math.max(wndHeight, addonUiBtn:GetHeight())
    lastBtn = addonUiBtn
    local OnClickAddonUiBtn = function()
      ToggleAddonFrame()
    end
    addonUiBtn:SetHandler("OnClick", OnClickAddonUiBtn)
    local OnEnteraAddonUiBtn = function(self)
      SetTooltip(GetUIText(INFOBAR_MENU_TEXT, "uiaddon"), self)
    end
    addonUiBtn:SetHandler("OnEnter", OnEnteraAddonUiBtn)
  end
  local staffBtn = wnd:CreateChildWidget("button", "staffBtn", 0, true)
  staffBtn:AddAnchor("RIGHT", lastBtn, "LEFT", -buttonOffset, 0)
  staffBtn:SetStyle("login_stage_staff")
  wndHeight = math.max(wndHeight, staffBtn:GetHeight())
  local staffWnd = CreateStaffWidnow()
  local function OnClickStaffBtn()
    staffWnd:Show(true, 500)
  end
  staffBtn:SetHandler("OnClick", OnClickStaffBtn)
  local OnEnterStaffBtn = function(self)
    SetTooltip(GetUIText(LOGIN_TEXT, "developer"), self)
  end
  staffBtn:SetHandler("OnEnter", OnEnterStaffBtn)
  local width, _ = F_LAYOUT.GetExtentWidgets(staffBtn, exitBtn)
  wnd:SetExtent(width, wndHeight)
  return wnd
end
