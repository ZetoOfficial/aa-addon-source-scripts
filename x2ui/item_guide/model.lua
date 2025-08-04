local SetViewOfGuideModelWindow = function(id, parent)
  local modelWindow = CreateWindow(id, parent)
  modelWindow:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_300), 600)
  modelWindow:AddAnchor("CENTER", "UIParent", 0, 0)
  modelWindow:SetTitle(GetUIText(COMMON_TEXT, "item_guide_preview"))
  local decoBg = modelWindow:CreateDrawable("ui/dialog/dyeing.dds", "bg", "artwork")
  local modelView = CreateModelview("modelView", modelWindow)
  modelView:AddAnchor("TOP", modelWindow.titleBar, "BOTTOM", 0, 0)
  modelView.rotateLeft:AddAnchor("RIGHT", modelView, 0, 0)
  modelView.rotateRight:AddAnchor("LEFT", modelView, 0, 0)
  modelWindow.modelView = modelView
  decoBg:AddAnchor("CENTER", modelView, 0, 40)
  local reset = modelView:CreateChildWidget("button", "reset", 0, true)
  reset:AddAnchor("BOTTOMRIGHT", modelView, -8, 0)
  ApplyButtonSkin(reset, BUTTON_BASIC.RESET)
  return modelWindow
end
function CreateGuideModelWindow(id, parent)
  local window = SetViewOfGuideModelWindow(id, parent)
  local info = {}
  if window.modelView.reset ~= nil then
    function window.modelView.reset:OnClick()
      window.modelView:StopAnimation()
      window.modelView:ResetEquips()
      window.modelView:PlayAnimation(RELAX_ANIMATION_NAME, true)
    end
    window.modelView.reset:SetHandler("OnClick", window.modelView.reset.OnClick)
  end
  window.equippedWeapon = false
  function window:SetSample(lookType, impl)
    self.modelView:StopAnimation()
    self.modelView:EquipItem(lookType)
    if impl == "weapon" then
      self.modelView:PlayAnimation(ONEHAND_WEAPON_ANIMATION_NAME, true)
    else
      self.modelView:PlayAnimation(RELAX_ANIMATION_NAME, true)
    end
  end
  function window:ShowProc()
    self.modelView:Init("player", true)
    self.modelView:SetIngameShopMode(true)
    local adjust = GetAdjustCamera(X2Unit:UnitVisualRace("player"), X2Unit:UnitGender("player"))
    if adjust ~= nil then
      self.modelView:AdjustCameraPos(adjust.center, adjust.zoom, adjust.height)
    end
    self.modelView:PlayAnimation(RELAX_ANIMATION_NAME, true)
  end
  local function OnHide()
    window.modelView:StopAnimation()
    window.modelView:ClearModel()
    if window.OnHide ~= nil then
      window:OnHide()
    end
  end
  window:SetHandler("OnHide", OnHide)
  return window
end
