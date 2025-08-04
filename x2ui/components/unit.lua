W_UNIT = {}
LEVEL_LAYOUT_TYPES = {DEFAULT = 1, HAS_BACKGROUND = 2}
function W_UNIT.CreateLevelLabel(id, parent, type)
  parent = parent or "UIParent"
  local frame = parent:CreateChildWidget("emptywidget", id, 0, false)
  local label = frame:CreateChildWidget("label", "label", 0, true)
  label:SetHeight(FONT_SIZE.XXLARGE)
  label:SetAutoResize(true)
  label.style:SetFontSize(FONT_SIZE.XXLARGE)
  local GetColorKey = function(showHeirLevel)
    return showHeirLevel and "level_successor" or "level_normal"
  end
  if type == LEVEL_LAYOUT_TYPES.HAS_BACKGROUND then
    do
      local levelBackground = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, "deco_level", "background")
      levelBackground:AddAnchor("CENTER", frame, 0, 0)
      frame:SetExtent(levelBackground:GetExtent())
      label:AddAnchor("CENTER", frame, 0, 2)
      label.style:SetShadow(false)
      local heirIcon = frame:CreateDrawable(TEXTURE_PATH.MONEY_WINDOW, "successor", "artwork")
      heirIcon:AddAnchor("TOP", levelBackground, 0, -2)
      function frame:ChangedLevel(level, heirLevel)
        local showHeirLevel = heirLevel > 0
        label.style:SetColorByKey(GetColorKey(showHeirLevel))
        label:SetText(tostring(showHeirLevel and heirLevel or level))
        heirIcon:SetVisible(showHeirLevel)
      end
    end
  else
    frame:SetHeight(FONT_SIZE.XXLARGE)
    label:AddAnchor("RIGHT", frame, 0, 0)
    label.style:SetShadow(true)
    function frame:ChangedLevel(level, heirLevel)
      local showHeirLevel = heirLevel > 0
      label.style:SetColorByKey(GetColorKey(showHeirLevel))
      label:SetText(tostring(showHeirLevel and heirLevel or level))
      self:SetWidth(label:GetWidth())
    end
  end
  return frame
end
function W_UNIT.IsMyUnitId(stringId)
  return X2Unit:GetUnitId("player") == stringId
end
