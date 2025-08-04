function CreateZoneNameInformer(parent)
  local zoneNameFrame = parent:CreateChildWidget("emptywidget", "zoneNameFrame", 0, true)
  zoneNameFrame:Show(true)
  zoneNameFrame:SetExtent(185, 40)
  local locationNameLabel = zoneNameFrame:CreateChildWidget("label", "locationNameLabel", 0, true)
  locationNameLabel:Show(true)
  locationNameLabel:SetAutoResize(true)
  locationNameLabel:SetHeight(FONT_SIZE.XLARGE + 2)
  locationNameLabel:AddAnchor("TOPRIGHT", zoneNameFrame, "TOPRIGHT", -6, 0)
  locationNameLabel.style:SetAlign(ALIGN_RIGHT)
  locationNameLabel.style:SetShadow(true)
  locationNameLabel.style:SetFontSize(FONT_SIZE.XLARGE)
  locationNameLabel.style:SetColorByKey("zone_informer_name")
  zoneNameFrame.locationNameLabel = locationNameLabel
  local bg = zoneNameFrame:CreateDrawable(TEXTURE_PATH.HUD, "map_txt_bg", "background")
  bg:SetTextureColor("black")
  bg:AddAnchor("TOPLEFT", zoneNameFrame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", zoneNameFrame, 0, 0)
  zoneNameFrame.bg = bg
  local warStateWnd = zoneNameFrame:CreateChildWidget("emptywidget", "warStateWindow", 0, true)
  warStateWnd:Show(false)
  warStateWnd:SetExtent(182, 20)
  warStateWnd:AddAnchor("TOPRIGHT", zoneNameFrame, "TOPRIGHT", -6, 18)
  zoneNameFrame.warStateWnd = warStateWnd
  local GAGE_BAR_WIDTH = 65
  local GAGE_BAR_HEIGHT = 6
  local GAGE_STEP_WIDTH = 13
  local width, height = warStateWnd:GetExtent()
  local titleWidth = width - GAGE_BAR_WIDTH
  local honorPointWarRemainTime = zoneNameFrame:CreateChildWidget("label", "honorPointWarRemainTime", 0, true)
  honorPointWarRemainTime:Show(true)
  honorPointWarRemainTime:SetExtent(GAGE_BAR_WIDTH, FONT_SIZE.LARGE)
  honorPointWarRemainTime:SetAutoResize(true)
  honorPointWarRemainTime:AddAnchor("RIGHT", warStateWnd, -1, 0)
  honorPointWarRemainTime:SetInset(0, 0, 2, 0)
  honorPointWarRemainTime.style:SetFontSize(FONT_SIZE.LARGE)
  honorPointWarRemainTime.style:SetAlign(ALIGN_RIGHT)
  honorPointWarRemainTime.style:SetShadow(true)
  zoneNameFrame.honorPointWarRemainTime = honorPointWarRemainTime
  local honorPointWarTitle = zoneNameFrame:CreateChildWidget("label", "honorPointWarTitle", 0, true)
  honorPointWarTitle:Show(true)
  honorPointWarTitle:SetExtent(titleWidth, FONT_SIZE.LARGE)
  honorPointWarTitle:SetAutoResize(true)
  honorPointWarTitle:AddAnchor("LEFT", warStateWnd, 0, 0)
  honorPointWarTitle:SetInset(0, 0, 0, 0)
  honorPointWarTitle.style:SetShadow(true)
  honorPointWarTitle.style:SetFontSize(FONT_SIZE.LARGE)
  zoneNameFrame.honorPointWarTitle = honorPointWarTitle
  local zoneStateIcon = zoneNameFrame:CreateDrawable(TEXTURE_PATH.HUD, "map_icon_state01", "background")
  zoneStateIcon:AddAnchor("TOPRIGHT", zoneNameFrame, "TOPRIGHT", -6, 0)
  zoneStateIcon:Show(false)
  zoneNameFrame.zoneStateIcon = zoneStateIcon
  local zoneStateLabel = zoneNameFrame:CreateChildWidget("label", "zoneStateLabel", 0, true)
  zoneStateLabel:Show(false)
  zoneStateLabel:SetAutoResize(true)
  zoneStateLabel:SetHeight(FONT_SIZE.XXLARGE)
  zoneStateLabel:AddAnchor("CENTER", zoneStateIcon, -1, -1)
  zoneStateLabel.style:SetShadow(true)
  zoneStateLabel.style:SetFontSize(FONT_SIZE.XXLARGE)
  zoneStateLabel.style:SetColorByKey("tooltip_zone_color_state_default")
  zoneNameFrame.zoneStateLabel = zoneStateLabel
  zoneNameFrame.attachedWidget = nil
  function zoneNameFrame:Attach(widget)
    self.attachedWidget = widget
    self:RemoveAllAnchors()
    self:AddAnchor("RIGHT", widget, "LEFT", 0, 0)
    if widget.ancherOffset ~= nil then
      zoneNameFrame.ancherOffset = widget.ancherOffset
    end
    RunIndicatorStackRule()
  end
  function zoneNameFrame:Detach()
    self.attachedWidget = nil
    zoneNameFrame.ancherOffset = {0, 0}
    RunIndicatorStackRule()
  end
  return zoneNameFrame
end
