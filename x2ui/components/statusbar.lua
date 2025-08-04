function W_BAR.CreateExpBar(id, parent)
  parent = parent or "UIParent"
  local window = SetViewOfExpBar(id, parent)
  function window:SetOrientation(arg)
    self.statusBar:SetOrientation(arg)
  end
  function window:SetMinMaxValues(_min, _max)
    self.statusBar:SetMinMaxValues(_min, _max)
  end
  function window:SetValue(value)
    self.statusBar:SetValue(value)
  end
  return window
end
function W_BAR.CreateLaborPowerBar(id, parent)
  local window = SetViewOfLaborPowerBar(id, parent)
  function window:SetMinMaxValues(_min, _max)
    self.statusBar:SetMinMaxValues(_min, _max)
  end
  function window:SetValue(value)
    self.statusBar:SetValue(value)
  end
  return window
end
function W_BAR.CreateHpBar(id, parent)
  parent = parent or "UIParent"
  local window = SetViewOfHpBar(id, parent)
  function window:SetMinMaxValues(_min, _max)
    self.hp:SetMinMaxValues(_min, _max)
  end
  function window:SetValue(arg)
    self.hp:SetValue(arg)
  end
  function window:GetValue()
    return self.hp:GetValue()
  end
  local function OnEnter(self)
    local hpValue = F_TEXT.SetSlashFormat(X2Unit:UnitHealth(parent.target), X2Unit:UnitMaxHealth(parent.target))
    SetTooltip(hpValue, self)
  end
  window:SetHandler("OnEnter", OnEnter)
  return window
end
function W_BAR.CreateSkillBar(id, parent)
  parent = parent or "UIParent"
  local window = SetViewOfSkillBar(id, parent)
  function window:SetMinMaxValues(_min, _max)
    self.statusBar:SetMinMaxValues(_min, _max)
  end
  function window:SetValue(arg)
    self.statusBar:SetValue(arg)
  end
  return window
end
function W_BAR.CreateHeirExpBar(parent)
  parent = parent or "UIParent"
  local window = SetViewOfHeirExpBar("heirExpBar", parent)
  function window:SetMinMaxValues(_min, _max)
    self.statusBar:SetMinMaxValues(_min, _max)
  end
  function window:SetValue(arg)
    self.statusBar:SetValue(arg)
  end
  return window
end
function W_BAR.CreateStatusBarOfUnitFrame(id, parent, barType, textureKey)
  parent = parent or "UIParent"
  local w = SetViewOfStatusBarOfUnitFrame(id, parent, barType, textureKey)
  function w:OnEnter()
    if parent.target == nil then
      parent.target = "player"
    end
    local value
    if barType == "hp" or barType == "hp_target" then
      value = F_TEXT.SetSlashFormat(X2Unit:UnitHealth(parent.target), X2Unit:UnitMaxHealth(parent.target))
    elseif barType == "mp" then
      value = F_TEXT.SetSlashFormat(X2Unit:UnitMana(parent.target), X2Unit:UnitMaxMana(parent.target))
    elseif barType == "laborPower" and self.tip ~= nil then
      SetTooltip(string.format("%f%%", self.tip.levelPercent), self)
    end
    SetTooltip(value, self)
  end
  w:SetHandler("OnEnter", w.OnEnter)
  return w
end
function W_BAR.CreateStatusBarOfRaidFrame(id, parent, barType)
  parent = parent or "UIParent"
  local w = SetViewOfStatusBarOfRaidFrame(id, parent, barType)
  function w:OnEnter()
    if parent.target == nil then
      parent.target = "player"
    end
    local value
    if barType == "hp" then
      value = F_TEXT.SetSlashFormat(X2Unit:UnitHealth(parent.target), X2Unit:UnitMaxHealth(parent.target))
    elseif barType == "mp" then
      value = F_TEXT.SetSlashFormat(X2Unit:UnitMana(parent.target), X2Unit:UnitMaxMana(parent.target))
    elseif barType == "laborPower" and self.tip ~= nil then
      SetTooltip(string.format("%f%%", self.tip.levelPercent), self)
    end
    SetTooltip(value, self, false)
  end
  w:SetHandler("OnEnter", w.OnEnter)
  return w
end
function W_BAR.CreateStatusBar(id, parent, style)
  local frame = SetViewOfStatusBar(id, parent, style)
  function frame:SetMinMaxValues(_min, _max)
    self.statusBar:SetMinMaxValues(_min, _max)
  end
  function frame:SetBarColor(color)
    self.statusBar:SetBarColor(color[1], color[2], color[3], color[4])
  end
  function frame:SetBarColorByKey(colorKey)
    self.statusBar:SetBarColorByKey(colorKey)
  end
  function frame:SetBarTextureCoords(barPath, coordsKey, bgPath, bgCoordsKey, shadowPath, shadowCoordsKey)
    local textureData = UIParent:GetTextureData(barPath, coordsKey)
    if textureData == nil then
      return
    end
    if self.bg == nil and bgCoordsKey ~= nil then
      local bg = self:CreateDrawable(bgPath, bgCoordsKey, "background")
      bg:AddAnchor("TOPLEFT", self, -1, -1)
      bg:AddAnchor("BOTTOMRIGHT", self, 1, 1)
      self.bg = bg
    end
    self.statusBar:SetBarTexture(barPath, "artwork")
    self.statusBar:SetBarTextureByKey(coordsKey)
    self:SetHeight(textureData.extent[2] + 2)
    if self.statusBarShadow == nil and shadowCoordsKey ~= nil then
      local shadowTextureData = UIParent:GetTextureData(shadowPath, shadowCoordsKey)
      if shadowTextureData ~= nil then
        local statusBarShadow = self:CreateDrawable(shadowPath, shadowCoordsKey, "background")
        self.statusBar:AddAnchorChildToBar(statusBarShadow, "TOPLEFT", "TOPRIGHT", 0, 0)
        self.statusBar:AddAnchorChildToBar(statusBarShadow, "BOTTOMLEFT", "BOTTOMRIGHT", 0, 0)
        statusBarShadow.ORIGIN_WIDTH = shadowTextureData.extent[1]
        self.statusBarShadow = statusBarShadow
      end
    end
  end
  function frame:SetBarTextureByKey(info)
    if info == nil then
      return
    end
    if self.bg == nil and bgCoordsKey ~= nil then
      local bg = self:CreateDrawable(info.bgPath, info.brCoordsKey, "background")
      bg:AddAnchor("TOPLEFT", self, -1, -1)
      bg:AddAnchor("BOTTOMRIGHT", self, 1, 1)
      self.bg = bg
    end
    self.statusBar:SetBarTexture(info.barPath("artwork"))
    self.statusBar:SetBarTextureByKey(info.barCoordsKey)
  end
  function frame:SetValue(value)
    self.statusBar:SetValue(value)
    if self.statusBarShadow ~= nil then
      local maxValue, minValue = self.statusBar:GetMinMaxValues()
      local leftWidth = self.statusBar:GetLeftWidth(self:GetWidth())
      local curShadowWidth = F_CALC.Round(self.statusBarShadow:GetWidth(), 2)
      self.statusBarShadow:SetWidth(leftWidth > curShadowWidth and self.statusBarShadow.ORIGIN_WIDTH or leftWidth)
      self.statusBarShadow:SetVisibleForString(minValue, maxValue, tostring(value))
    end
  end
  return frame
end
function W_BAR.CreateAppellationBar(id, parent)
  parent = parent or "UIParent"
  local window = SetViewOfAppellationBar(id, parent)
  function window:SetMinMaxValues(_min, _max)
    self.statusBar:SetMinMaxValues(_min, _max)
  end
  function window:SetValue(arg)
    self.statusBar:SetValue(arg)
  end
  return window
end
function W_BAR.CreateCustomHpBar(id, parent, custom)
  parent = parent or "UIParent"
  local window = SetViewOfCustomHpBar(id, parent, custom)
  function window:SetMinMaxValues(_min, _max)
    self.hp:SetMinMaxValues(_min, _max)
  end
  function window:SetMinMaxValuesForString(_min, _max)
    self.hp:SetMinMaxValuesForString(tostring(_min), tostring(_max))
  end
  function window:GetHpPercent(_min, _max)
    return self.hp:GetHpPercent(tostring(_min), tostring(_max))
  end
  function window:SetValue(arg)
    self.hp:SetValue(arg)
  end
  function window:SetValueForString(arg)
    self.hp:SetValueForString(tostring(arg))
  end
  function window:GetValue()
    return self.hp:GetValue()
  end
  local function OnEnter(self)
    local hpValue = F_TEXT.SetSlashFormat(X2Unit:UnitHealth(parent.target), X2Unit:UnitMaxHealth(parent.target))
    SetTooltip(hpValue, self)
  end
  window:SetHandler("OnEnter", OnEnter)
  return window
end
function W_BAR.CreateArchePassBar(id, parent)
  parent = parent or "UIParent"
  local window = SetViewOfArchePassBar(id, parent)
  function window:SetMinMaxValues(_min, _max)
    self.statusBar:SetMinMaxValues(_min, _max)
  end
  function window:SetValue(arg)
    self.statusBar:SetValue(arg)
  end
  return window
end
