function CreateMenuWnd(id, parent)
  local wnd = CreateEmptyWindow(id, parent)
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
  local width, _ = F_LAYOUT.GetExtentWidgets(optionBtn, exitBtn)
  wnd:SetExtent(width, wndHeight)
  return wnd
end
