function SetViewOfExpBar(id, parent)
  local window = parent:CreateChildWidget("emptywidget", id, 0, true)
  window:Show(true)
  local bg = window:CreateDrawable(TEXTURE_PATH.HUD, "default_guage", "background")
  bg:SetTextureColor("exp_bar_bg")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  local statusBar = window:CreateChildWidget("statusbar", "statusBar", 0, true)
  statusBar:AddAnchor("TOPLEFT", window, 0, 0)
  statusBar:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  statusBar:SetBarTexture(TEXTURE_PATH.HUD, "artwork")
  statusBar:SetBarTextureByKey("default_guage")
  statusBar:SetOrientation("HORIZONTAL")
  statusBar:SetBarColorByKey("exp_status_bar_bg")
  statusBar:SetMinMaxValues(0, 1000)
  statusBar:SetValue(1000)
  statusBar:Show(true)
  function window:ChangeStatusBarDefaultColor()
    self.statusBar:SetBarColorByKey("exp_status_bar_bg")
  end
  function window:ChangeStatusBarColor(color)
    if color ~= nil then
      self.statusBar:SetBarColorByKey(color)
    end
  end
  return window
end
function SetViewOfLaborPowerBar(id, parent)
  local window = UIParent:CreateWidget("emptywidget", id, parent)
  window:Show(true)
  window:SetExtent(400, 5)
  local bg = window:CreateDrawable(TEXTURE_PATH.HUD, "default_guage", "background")
  bg:SetTextureColor("labor_power_bar_bg")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  window.bg = bg
  local statusBar = UIParent:CreateWidget("statusbar", "statusBar", window)
  statusBar:AddAnchor("TOPLEFT", window, 0, 0)
  statusBar:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  statusBar:SetBarTexture(TEXTURE_PATH.HUD, "artwork")
  statusBar:SetBarTextureByKey("default_guage")
  statusBar:SetOrientation("HORIZONTAL")
  statusBar:SetBarColorByKey("labor_power_bar")
  statusBar:SetMinMaxValues(0, 1000)
  statusBar:SetValue(1000)
  window.statusBar = statusBar
  local leftDeco = window:CreateDrawable(TEXTURE_PATH.HUD, "bar_left_round_deco", "overlay")
  leftDeco:AddAnchor("LEFT", window, 0, 0)
  local rightDeco = window:CreateDrawable(TEXTURE_PATH.HUD, "bar_right_round_deco", "overlay")
  rightDeco:AddAnchor("RIGHT", window, 0, 0)
  return window
end
function SetViewOfHpBar(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  local bg = window:CreateDrawable(TEXTURE_PATH.HUD, "siege_gauge_bg", "background")
  bg:SetTextureColor("default")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  local hp = UIParent:CreateWidget("statusbar", "hp", window)
  hp:AddAnchor("TOPLEFT", window, 3, 1)
  hp:AddAnchor("BOTTOMRIGHT", window, -3, -3)
  hp:SetBarTexture(TEXTURE_PATH.SIEGE_HP_BAR, "artwork")
  hp:SetBarTextureByKey("siege_gauge")
  hp:SetOrientation("HORIZONTAL")
  hp:SetBarColorByKey("siege_red")
  window.hp = hp
  return window
end
function SetViewOfSkillBar(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:SetExtent(0, 11)
  window:Show(true)
  local bg = window:CreateDrawable(TEXTURE_PATH.SKILL, "skill_bar_bg", "background")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  window.bg = bg
  local statusBar = UIParent:CreateWidget("statusbar", "statusBar", window)
  statusBar:Show(true)
  statusBar:AddAnchor("TOPLEFT", window, 2, 1)
  statusBar:AddAnchor("BOTTOMRIGHT", window, -2, -2)
  statusBar:SetBarTexture(TEXTURE_PATH.SKILL, "background")
  statusBar:SetBarTextureByKey("skill_status_bar")
  statusBar:SetBarColorByKey("default")
  statusBar:SetOrientation("HORIZONTAL")
  window.statusBar = statusBar
  function window:ChangeStatusBarTextureOfActabilityGrade(colorString)
    if colorString ~= nil then
      local colors = F_COLOR.Hex2Dec(colorString)
      self.statusBar:SetBarColor(colors[1], colors[2], colors[3], colors[4])
    end
  end
  function window:ChangeStatusBarDefaultColor()
    self.statusBar:SetBarColorByKey("default")
  end
  function window:ChangeStatusBarColor(color)
    if color ~= nil then
      self.statusBar:SetBarColorByKey(color)
    end
  end
  return window
end
function SetViewOfHeirExpBar(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:SetExtent(0, 11)
  window:Show(true)
  local bg = window:CreateDrawable(TEXTURE_PATH.SKILL, "skill_bar_bg", "background")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  window.bg = bg
  local statusBar = UIParent:CreateWidget("statusbar", "statusBar", window)
  statusBar:Show(true)
  statusBar:AddAnchor("TOPLEFT", window, 2, 1)
  statusBar:AddAnchor("BOTTOMRIGHT", window, -2, -2)
  statusBar:SetBarTexture(TEXTURE_PATH.HEIR_SKILL, "background")
  statusBar:SetBarTextureByKey("gauge_bar")
  statusBar:SetBarColorByKey("successor_bg")
  statusBar:SetOrientation("HORIZONTAL")
  window.statusBar = statusBar
  function window:ChangeStatusBarDefaultColor()
    self.statusBar:SetBarColorByKey("successor_bg")
  end
  function window:ChangeStatusBarColor(color)
    if color ~= nil then
      self.statusBar:SetBarColorByKey(color)
    end
  end
  return window
end
function SetViewOfStatusBarOfUnitFrame(id, parent, barType, textureKey)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  local bg = window:CreateDrawable(TEXTURE_PATH.HUD_GAUGE, textureKey, "artwork")
  bg:AddAnchor("TOPLEFT", window, "TOPLEFT", 0, 0)
  window.bg = bg
  window:SetExtent(bg:GetWidth(), bg:GetHeight())
  if barType == "hp_target" then
    window.stackBar = UIParent:CreateWidget("statusbar", "stackBar", window)
    window.stackBar:AddAnchor("TOPLEFT", window, 2, 2)
    window.stackBar:AddAnchor("BOTTOMRIGHT", window, -2, -2)
    window.stackBar:SetBarTexture(TEXTURE_PATH.HUD_GAUGE, "background")
    window.stackBar:SetOrientation("HORIZONTAL")
    window.stackBar:Show(true)
  end
  if barType == "hp" or barType == "hp_target" then
    window.statusBarAfterImage = UIParent:CreateWidget("statusbar", "statusBarAfterImage", window)
    window.statusBarAfterImage:AddAnchor("TOPLEFT", window, 2, 2)
    window.statusBarAfterImage:AddAnchor("BOTTOMRIGHT", window, -2, -2)
    window.statusBarAfterImage:SetBarTexture(TEXTURE_PATH.HUD_GAUGE, "background")
    window.statusBarAfterImage:SetOrientation("HORIZONTAL")
    window.statusBarAfterImage:Show(true)
    window.statusBarSplitColors = X2:GetHpBarSplitColors()
  end
  window.statusBar = UIParent:CreateWidget("statusbar", "statusBar", window)
  window.statusBar:AddAnchor("TOPLEFT", window, 2, 2)
  window.statusBar:AddAnchor("BOTTOMRIGHT", window, -2, -2)
  window.statusBar:SetBarTexture(TEXTURE_PATH.HUD_GAUGE, "background")
  window.statusBar:SetOrientation("HORIZONTAL")
  window.statusBar:Show(true)
  function window:ChangeBgStyle(textureKey)
    self.bg:SetTextureInfo(textureKey)
    self:SetExtent(self.bg:GetWidth(), self.bg:GetHeight())
  end
  function window:ApplyBarTexture(textureInfo)
    if self.statusBar == nil then
      return
    end
    self.statusBar:SetBarTextureByKey(textureInfo.statusCoords)
    if self.statusBarAfterImage ~= nil then
      self.statusBarAfterImage:SetBarTextureByKey(textureInfo.afterImageCoords)
    end
    if self.stackBar ~= nil then
      self.stackBar:SetBarTextureByKey(textureInfo.statusCoords)
    end
  end
  function window:ApplyBarColor(textureInfo)
    if self.statusBar == nil then
      return
    end
    self.statusBar:SetBarColorByKey(textureInfo.statusColors)
    if self.statusBarAfterImage ~= nil then
      self.statusBarAfterImage:SetBarColorByKey(textureInfo.afterImageColors)
    end
    if self.stackBar ~= nil then
      self.stackBar:SetBarColorByKey("white")
    end
  end
  function window:ApplyBarStyle(styleInfo)
    self:ApplyBarTexture(styleInfo)
    self:ApplyBarColor(styleInfo)
    self.styleInfo = styleInfo
  end
  return window
end
function SetViewOfStatusBarOfRaidFrame(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  local statusBar = UIParent:CreateWidget("statusbar", "statusBar", window)
  statusBar:AddAnchor("TOPLEFT", window, 0, 0)
  statusBar:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  statusBar:SetBarTexture(TEXTURE_PATH.RAID, "background")
  statusBar:SetOrientation("HORIZONTAL")
  statusBar:Show(true)
  window.statusBar = statusBar
  function window:ApplyBarTexture(coordKey)
    if self.statusBar == nil then
      return
    end
    self.statusBar:SetBarTextureByKey(coordKey)
  end
  return window
end
function SetViewOfStatusBar(id, parent, style)
  local window = parent:CreateChildWidget("emptywidget", id, 0, false)
  window:Show(true)
  local statusBar = window:CreateChildWidget("statusbar", "statusBar", 0, true)
  statusBar:SetOrientation("HORIZONTAL")
  local GetBarHeight = function(path, coordKey)
    local info = UIParent:GetTextureData(path, coordKey)
    if info == nil then
      return 0
    end
    return info.coords[4]
  end
  local GetBarExtent = function(path, coordKey)
    local info = UIParent:GetTextureData(path, coordKey)
    if info == nil then
      return 0, 0
    end
    return info.extent[1], info.extent[2]
  end
  function window:SetStyle(style)
    if style == nil or style == "" then
      return
    end
    if style == "item_smelting_prob_yellow" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.SMELTING_ENCHANT, "gauge_bg", "background")
        bg:AddAnchor("CENTER", window, 0, 0)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.SMELTING_ENCHANT, "artwork")
      self.statusBar:SetBarTextureByKey("gauge_yellow")
      self:SetExtent(GetBarExtent(TEXTURE_PATH.SMELTING_ENCHANT, "gauge_yellow"))
    elseif style == "item_smelting_prob_blue" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.SMELTING_ENCHANT, "gauge_bg", "background")
        bg:AddAnchor("CENTER", window, 0, 0)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.SMELTING_ENCHANT, "artwork")
      self.statusBar:SetBarTextureByKey("gauge_blue")
      self:SetExtent(GetBarExtent(TEXTURE_PATH.SMELTING_ENCHANT, "gauge_blue"))
    elseif style == "item_smelting_prob_red" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.SMELTING_ENCHANT, "gauge_bg", "background")
        bg:AddAnchor("CENTER", window, 0, 0)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.SMELTING_ENCHANT, "artwork")
      self.statusBar:SetBarTextureByKey("gauge_red")
      self:SetExtent(GetBarExtent(TEXTURE_PATH.SMELTING_ENCHANT, "gauge_red"))
    elseif style == "item_evolving_target" then
      self.statusBar:SetBarTexture(TEXTURE_PATH.COMMON_GAUGE, "artwork")
      self.statusBar:SetBarTextureByKey("gage")
      self.statusBar:SetHeight(GetBarHeight(TEXTURE_PATH.COMMON_GAUGE, "gage"))
      self:SetHeight(GetBarHeight(TEXTURE_PATH.COMMON_GAUGE, "gage") + 2)
    elseif style == "item_evolving_material" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "gage_bg", "background")
        bg:AddAnchor("TOPLEFT", window, -1, -1)
        bg:AddAnchor("BOTTOMRIGHT", window, 1, 1)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.COMMON_GAUGE, "artwork")
      self.statusBar:SetBarTextureByKey("gage")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.COMMON_GAUGE, "gage") + 2)
    elseif style == "craft" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "gage_bg", "background")
        bg:AddAnchor("TOPLEFT", window, -1, -1)
        bg:AddAnchor("BOTTOMRIGHT", window, 1, 1)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.COMMON_GAUGE, "artwork")
      self.statusBar:SetBarTextureByKey("gage")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.COMMON_GAUGE, "gage") + 2)
    elseif style == "equip_slot_reinforce" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.EQUIP_SLOT_REINFORCE, "gauge_bg", "background")
        bg:AddAnchor("TOPLEFT", window, -1, -1)
        bg:AddAnchor("BOTTOMRIGHT", window, 1, 1)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.EQUIP_SLOT_REINFORCE, "artwork")
      self.statusBar:SetBarTextureByKey("gauge")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.EQUIP_SLOT_REINFORCE, "gauge") + 2)
    elseif style == "reinforceAddExpGuage" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.COSPLAY_ENCHANT, "gage_bg", "background")
        bg:AddAnchor("TOPLEFT", window, -1, -1)
        bg:AddAnchor("BOTTOMRIGHT", window, 1, 1)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.COSPLAY_ENCHANT, "artwork")
      self.statusBar:SetBarTextureByKey("gage")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.COMMON_GAUGE, "gage") + 2)
    elseif style == "reinforceExpGuage" then
      self.statusBar:SetBarTexture(TEXTURE_PATH.COSPLAY_ENCHANT, "artwork")
      self.statusBar:SetBarTextureByKey("gage")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.COMMON_GAUGE, "gage") + 2)
    elseif style == "butlerProductionCostGuage" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.COSPLAY_ENCHANT, "gage_bg", "background")
        bg:AddAnchor("TOPLEFT", window, -1, -1)
        bg:AddAnchor("BOTTOMRIGHT", window, 1, 1)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.ACHIEVEMENT_MAIN_PAGE, "artwork")
      self.statusBar:SetBarTextureByKey("gauge_blue")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.ACHIEVEMENT_MAIN_PAGE, "gauge_blue") + 2)
    elseif style == "butlerLpGuage" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.COSPLAY_ENCHANT, "gage_bg", "background")
        bg:AddAnchor("TOPLEFT", window, -1, -1)
        bg:AddAnchor("BOTTOMRIGHT", window, 1, 1)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.ACHIEVEMENT_MAIN_PAGE, "artwork")
      self.statusBar:SetBarTextureByKey("gauge_yellow")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.ACHIEVEMENT_MAIN_PAGE, "gauge_yellow") + 2)
    elseif style == "butlerExpGuage" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.COSPLAY_ENCHANT, "gage_bg", "background")
        bg:AddAnchor("TOPLEFT", window, -1, -1)
        bg:AddAnchor("BOTTOMRIGHT", window, 1, 1)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.COSPLAY_ENCHANT, "artwork")
      self.statusBar:SetBarTextureByKey("grade_bonus_1")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.COSPLAY_ENCHANT, "grade_bonus_1") + 2)
    elseif style == "moduleRemainTime" then
      if self.bg == nil then
        local bg = window:CreateDrawable(TEXTURE_PATH.COSPLAY_ENCHANT, "gage_bg", "background")
        bg:AddAnchor("TOPLEFT", window, -1, -1)
        bg:AddAnchor("BOTTOMRIGHT", window, 1, 1)
        self.bg = bg
      end
      self.statusBar:SetBarTexture(TEXTURE_PATH.COMMON_GAUGE, "artwork")
      self.statusBar:SetBarTextureByKey("gage")
      self.statusBar:SetBarColorByKey("time")
      self:SetHeight(GetBarHeight(TEXTURE_PATH.COMMON_GAUGE, "gage") + 2)
    end
  end
  statusBar:AddAnchor("TOPLEFT", window, 0, 0)
  statusBar:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  window:SetStyle(style)
  return window
end
function SetViewOfAppellationBar(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  local bg = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "gage_bg", "background")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  local statusBar = UIParent:CreateWidget("statusbar", "status", window)
  statusBar:Show(true)
  statusBar:AddAnchor("TOPLEFT", window, 2, 1)
  statusBar:AddAnchor("BOTTOMRIGHT", window, -2, -2)
  statusBar:SetBarTexture(TEXTURE_PATH.COMMON_GAUGE, "background")
  statusBar:SetBarTextureByKey("gage")
  statusBar:SetBarColorByKey("grade_title")
  statusBar:SetOrientation("HORIZONTAL")
  statusBar:SetMinMaxValues(0, 100)
  window.statusBar = statusBar
  local shadowDeco = statusBar:CreateDrawable(TEXTURE_PATH.DEFAULT, "gage_shadow", "artwork")
  statusBar:AddAnchorChildToBar(shadowDeco, "TOPLEFT", "TOPRIGHT", 0, -1)
  window.shadowDeco = shadowDeco
  return window
end
function SetViewOfCustomHpBar(id, parent, custom)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  local bg = window:CreateDrawable(custom.path, custom.textureKey, "background")
  bg:SetTextureColor("default")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  window.bg = bg
  local hp = UIParent:CreateWidget("statusbar", "hp", window)
  hp:AddAnchor("TOPLEFT", window, 1, 1)
  hp:AddAnchor("BOTTOMRIGHT", window, -2, -1)
  hp:SetBarTexture(custom.path, "artwork")
  hp:SetBarTextureByKey(custom.textureKey)
  hp:SetOrientation("HORIZONTAL")
  hp:SetBarColorByKey("white")
  window.hp = hp
  function window:ChangeStatusBarColor(color)
    self.hp:SetBarColorByKey(color)
  end
  function window:ChangeStatusBarBgColor(color)
    self.bg:SetTextureColor(color)
  end
  return window
end
function SetViewOfArchePassBar(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  local bg = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "gage_bg", "background")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  local statusBar = UIParent:CreateWidget("statusbar", "status", window)
  statusBar:Show(true)
  statusBar:AddAnchor("TOPLEFT", window, 2, 1)
  statusBar:AddAnchor("BOTTOMRIGHT", window, -2, -1)
  statusBar:SetBarTexture("ui/eventcenter/archepass_gauge.dds", "background")
  statusBar:SetBarTextureByKey("gauge_blue")
  statusBar:SetOrientation("HORIZONTAL")
  statusBar:SetMinMaxValues(0, 100)
  window.statusBar = statusBar
  local shadowDeco = statusBar:CreateDrawable(TEXTURE_PATH.DEFAULT, "gage_shadow", "artwork")
  statusBar:AddAnchorChildToBar(shadowDeco, "TOPLEFT", "TOPRIGHT", 0, -1)
  window.shadowDeco = shadowDeco
  return window
end
