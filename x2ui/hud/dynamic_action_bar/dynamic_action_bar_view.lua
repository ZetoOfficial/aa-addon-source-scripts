MAX_DYNAMIC_ACTION_COUNT = 10
ACTION_BUTTON_EXTENT = 48
ACTION_BUTTON_GAP = 2
function SetViewOfDynamicActionBar(id, parent)
  local w = CreateEmptyWindow(id, parent)
  w:Show(false)
  w:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
  w:SetUILayer("game")
  for i = 1, MAX_DYNAMIC_ACTION_COUNT do
    local x = (i - 1) * ACTION_BUTTON_EXTENT + (i - 1) * ACTION_BUTTON_GAP
    local button = w:CreateChildWidget("button", "button", i, true)
    button:SetExtent(ACTION_BUTTON_EXTENT, ACTION_BUTTON_EXTENT)
    button:AddAnchor("TOPLEFT", w, x, 0)
    button:SetSounds("")
    local bindingText = F_TEXT.ConvertAbbreviatedBindingText(X2Hotkey:GetBinding(string.format("do_interaction_%d", i), 1) or "")
    local keyBindingLabel = button:CreateChildWidget("label", "keyBindingLabel", 0, true)
    keyBindingLabel:EnablePick(false)
    keyBindingLabel:SetAutoResize(true)
    keyBindingLabel:AddAnchor("BOTTOM", button, 0, 3)
    keyBindingLabel:SetText(bindingText)
    keyBindingLabel.style:SetOutline(true)
    keyBindingLabel.style:SetColorByKey("level_normal")
    button.stateBgs = {}
    for i = 1, 4 do
      local drawable = button:CreateIconDrawable("background")
      drawable:AddAnchor("TOPLEFT", button, 0, 0)
      drawable:AddAnchor("BOTTOMRIGHT", button, 0, 0)
      button.stateBgs[i] = drawable
    end
    function button:SetBackgroundTexture(state, path)
      local drawable = self.stateBgs[state]
      drawable:ClearAllTextures()
      drawable:AddTexture(path)
      if state == BUTTON_STATE.NORMAL then
        button:SetNormalBackground(drawable)
      elseif state == BUTTON_STATE.HIGHLIGHTED then
        button:SetHighlightBackground(drawable)
      elseif state == BUTTON_STATE.PUSHED then
        button:SetPushedBackground(drawable)
      elseif state == BUTTON_STATE.DISABLED then
        button:SetDisabledBackground(drawable)
      end
    end
  end
  return w
end
