local buttonExtent = 28
function CreateMainMenuBar(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  window:AddAnchor("BOTTOM", "UIParent", 0, 0)
  window:SetUILayer("game")
  local left_deco = window:CreateDrawable(TEXTURE_PATH.HUD, "main_menu_bar_left_deco", "background")
  left_deco:AddAnchor("BOTTOMLEFT", window, "TOPLEFT", 0, 0)
  local exp_bar_set = CreateExpBarSet("exp_bar_set", window)
  exp_bar_set:AddAnchor("BOTTOM", window, 0, -1)
  window.exp_bar_set = exp_bar_set
  local exp_bar_bg = window:CreateDrawable(TEXTURE_PATH.HUD, "default_guage", "background")
  exp_bar_bg:SetTextureColor("black")
  exp_bar_bg:AddAnchor("BOTTOM", window, 0, 0)
  window.exp_bar_bg = exp_bar_bg
  local laborpower_bar_set = CreateLaborPowerBarSet("laborpower_bar_set", window)
  laborpower_bar_set:AddAnchor("BOTTOMLEFT", exp_bar_set, "TOPLEFT", 90, -2)
  window.laborpower_bar_set = laborpower_bar_set
  return window
end
