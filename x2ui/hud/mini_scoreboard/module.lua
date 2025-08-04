MS_TYPE = {
  INSTANCE = 1,
  SIEGE = 2,
  FACTION_COMPETITION = 3,
  ZONE_SCORE = 4,
  SYSTEM = 5
}
MAX_MS_TYPE = 5
local scoreboardTypeString = {
  [MS_TYPE.INSTANCE] = "instance",
  [MS_TYPE.SIEGE] = "siege",
  [MS_TYPE.FACTION_COMPETITION] = "faction_competition",
  [MS_TYPE.ZONE_SCORE] = "zone_score",
  [MS_TYPE.SYSTEM] = "system"
}
MS_MODULE = {
  TITLE = 1,
  VALUE = 2,
  TIME = 3,
  SLASH_COUNT = 4,
  ICON_VALUE = 5,
  HP_BAR_A = 6,
  HP_BAR_B = 7,
  HELPER = 8,
  LINE = 9,
  ICON_SLASH_COUNT = 10,
  NAME_CACHE = 11
}
MS_SECTION_PART = {
  HEADER = 1,
  BODY = 2,
  FOOTER = 3
}
local miniScoreboardWidth = 290
local moduleHeight = 25
local moduleInset = 15
local moduleWidth = miniScoreboardWidth - moduleInset * 2
local function CreateTitleModule(id, miniScoreboard)
  local module = miniScoreboard:CreateChildWidget("label", id, 0, false)
  module:SetExtent(miniScoreboardWidth, moduleHeight)
  module:SetInset(0, 0, 0, 3)
  module.style:SetFontSize(FONT_SIZE.LARGE)
  module.style:SetColorByKey("bright_yellow")
  module.defaultHeight = moduleHeight
  module:EnablePick(false)
  local bg = module:CreateDrawable(TEXTURE_PATH.HUD, "team_bg", "background")
  bg:SetTextureColor("alpha40")
  bg:AddAnchor("TOPLEFT", module, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", module, 0, 0)
  local types = {
    victory_condition = GetUIText(COMMON_TEXT, "victory_condition_title"),
    progress_info = GetUIText(COMMON_TEXT, "progress_info"),
    my_record = GetUIText(COMMON_TEXT, "my_record"),
    round_info = GetUIText(COMMON_TEXT, "mini_scoreboard_round_info"),
    time_info = GetUIText(COMMON_TEXT, "time_info")
  }
  function module:SetData(data)
    if data == nil then
      return
    end
    if data.type == nil and data.title == nil then
      return
    end
    local str = ""
    if data.type ~= nil then
      str = types[data.type]
    else
      str = data.title
    end
    module:SetText(str)
  end
  return module
end
local function CreateValueModuleBase(id, miniScoreboard, useHighlight, useNameCache)
  local module = miniScoreboard:CreateChildWidget("emptywidget", id, 0, false)
  module:SetExtent(moduleWidth, moduleHeight)
  module.defaultHeight = moduleHeight
  module:EnablePick(false)
  local title
  if useNameCache then
    title = CreateCacheCharacterNameLabel("title", module, false, 0)
    title:SetWidth(180)
  else
    title = module:CreateChildWidget("label", "title", 0, true)
    title:SetAutoResize(true)
  end
  title:SetHeight(moduleHeight)
  title:AddAnchor("LEFT", module, 0, 0)
  local value = module:CreateChildWidget("label", "value", 0, true)
  value:SetHeight(moduleHeight)
  value:SetAutoResize(true)
  value:AddAnchor("RIGHT", module, 0, 0)
  if useHighlight then
    local highlightBg = module:CreateDrawable(TEXTURE_PATH.HUD, "my_influence_bg", "background")
    highlightBg:AddAnchor("TOPLEFT", module, -moduleInset + 2, 0)
    highlightBg:AddAnchor("BOTTOMRIGHT", module, moduleInset - 3, 0)
    highlightBg:SetTextureColor("default")
    highlightBg:SetVisible(false)
    module.highlightBg = highlightBg
  end
  return module
end
local AttachValueModueBaseFunction = function(module, useNameCache)
  module:EnablePick(false)
  module.value:SetNumberOnly(true)
  local savedData = {}
  function module:SetData(data)
    if data == nil then
      return
    end
    savedData = data
    self.highlightBg:SetVisible(false)
    if useNameCache then
      self.title:SetValue(data.nameCacheQueryId, data.title)
    else
      self.title:SetText(data.title or "")
    end
    self.value:SetText(tostring(data.value) or "")
    if data.highlight == true then
      self.highlightBg:SetVisible(true)
      self.title.style:SetColorByKey("emerald_green")
      self.value.style:SetColorByKey("emerald_green")
    else
      self.title.style:SetColorByKey("white")
      self.value.style:SetColorByKey("white")
    end
  end
  function module:GetData()
    return savedData
  end
  function module:InitValue()
    if savedData ~= nil then
      savedData.value = 0
      self:SetData(savedData)
    else
      local data = {value = 0}
      self:SetData(data)
    end
  end
end
local function CreateValueModule(id, miniScoreboard)
  local module = CreateValueModuleBase(id, miniScoreboard, true, false)
  AttachValueModueBaseFunction(module, false)
  return module
end
local function CreateNameCacheModule(id, miniScoreboard)
  local module = CreateValueModuleBase(id, miniScoreboard, true, true)
  AttachValueModueBaseFunction(module, true)
  return module
end
local function CreateTimeModule(id, miniScoreboard)
  local module = CreateValueModuleBase(id, miniScoreboard)
  module:EnablePick(false)
  local types = {
    ["end"] = GetUIText(COMMON_TEXT, "to_the_end"),
    left = GetUIText(TOOLTIP_TEXT, "left_time")
  }
  local timeFormat = {
    minute_second = function(time)
      local minute, second = GetMinuteSecondeFromSec(time)
      return string.format("%02d : %02d", minute, second)
    end,
    hour_minute_second = function(time)
      local hour, minute, second = GetHourMinuteSecondeFromSec(time)
      return string.format("%02d : %02d : %02d", hour, minute, second)
    end,
    hour_minute_second_each_other = function(time)
      return string.format("%02d : %02d : %02d", time.hour or 0, time.minute or 0, time.second or 0)
    end
  }
  local savedData = {}
  local savedTime = 0
  function module:SetData(data)
    if data == nil then
      return
    end
    local defaultFormat = data.format == nil and "hour_minute_second" or data.format
    local formatter = timeFormat[defaultFormat]
    if formatter == nil then
      return
    end
    savedData = data
    if data.type ~= nil then
      self.title:SetText(types[data.type] or "")
    else
      self.title:SetText(data.title or "")
    end
    local time = data.time == nil and 0 or data.time
    self.value:SetText(formatter(time))
    self.time = time
    savedTime = time
    if data.timeGetter ~= nil and type(data.timeGetter) == "function" and not self:HasHandler("OnUpdate") then
      do
        local standard = 500
        local elasped = standard
        local function TimeUpdate(self, dt)
          elasped = elasped + dt
          if elasped < standard then
            return
          end
          local time = data.timeGetter()
          if time == nil then
            self:ReleaseHandler("OnUpdate")
            return
          end
          if time <= 0 then
            time = 0
            self:ReleaseHandler("OnUpdate")
          end
          self.value:SetText(formatter(time))
        end
        self:SetHandler("OnUpdate", TimeUpdate)
      end
    end
  end
  function module:GetData()
    return savedData
  end
  function module:InitValue()
    if savedData ~= nil then
      savedData.time = 0
      self:SetData(savedData)
    else
      local data = {time = 0}
      self:SetData(data)
    end
  end
  return module
end
local function CreateSlashCount(id, miniScoreboard)
  local module = CreateValueModuleBase(id, miniScoreboard, true)
  module:EnablePick(false)
  local type = {
    round = GetUIText(COMMON_TEXT, "mini_scoreboard_current_round")
  }
  local formatter = {
    number = function(current, max)
      return F_TEXT.SetSlashFormat(X2Util:InsertComma(tostring(current)), X2Util:InsertComma(tostring(max)))
    end,
    percent = function(current, max)
      return F_TEXT.SetSlashFormat(string.format("%d%%", X2Util:InsertComma(tostring(current))), string.format("%d%%", X2Util:InsertComma(tostring(max))))
    end
  }
  local savedData = {}
  function module:SetData(data)
    if data == nil then
      return
    end
    savedData = data
    self.highlightBg:SetVisible(false)
    if data.highlight == true then
      self.highlightBg:SetVisible(true)
      self.title.style:SetColorByKey("emerald_green")
      self.value.style:SetColorByKey("emerald_green")
    else
      self.title.style:SetColorByKey("white")
      self.value.style:SetColorByKey("white")
    end
    if data.type ~= nil then
      self.title:SetText(type[data.type] or "")
    else
      self.title:SetText(data.title or "")
    end
    local countStr = ""
    local format = data.format == nil and "number" or data.format
    if data.current ~= nil and data.max ~= nil then
      countStr = formatter[format](data.current, data.max)
    end
    self.value:SetText(countStr)
  end
  function module:GetData()
    return savedData
  end
  function module:InitValue()
    if savedData ~= nil then
      savedData.current = 0
      savedData.max = 0
      self:SetData(savedData)
    else
      local data = {current = 0, max = 0}
      self:SetData(data)
    end
  end
  return module
end
local function CreateIconSlashCount(id, miniScoreboard)
  local height = 38
  local module = miniScoreboard:CreateChildWidget("emptywidget", id, 0, false)
  module:SetExtent(moduleWidth, height)
  module.defaultHeight = height
  module:EnablePick(false)
  local icon = module:CreateIconDrawable("background")
  icon:AddAnchor("LEFT", module, 0, 0)
  icon:SetExtent(28, 28)
  local title = module:CreateChildWidget("label", "title", 0, false)
  title:SetHeight(FONT_SIZE.MIDDLE)
  title:SetAutoResize(true)
  title:AddAnchor("LEFT", icon, "RIGHT", 5, 0)
  local value = module:CreateChildWidget("label", "value", 0, false)
  value:SetHeight(FONT_SIZE.MIDDLE)
  value:SetAutoResize(true)
  value:AddAnchor("RIGHT", module, 0, 0)
  local type = {
    round = GetUIText(COMMON_TEXT, "mini_scoreboard_current_round")
  }
  local formatter = {
    number = function(current, max)
      return F_TEXT.SetSlashFormat(X2Util:InsertComma(tostring(current)), X2Util:InsertComma(tostring(max)))
    end,
    percent = function(current, max)
      return F_TEXT.SetSlashFormat(string.format("%d%%", X2Util:InsertComma(tostring(current))), string.format("%d%%", X2Util:InsertComma(tostring(max))))
    end
  }
  local savedData = {}
  function module:SetData(data)
    if data == nil then
      return
    end
    savedData = data
    title:SetText(data.title or "")
    icon:ClearAllTextures()
    icon:AddTexture(data.iconPath)
    local countStr = ""
    local format = data.format == nil and "number" or data.format
    if data.current ~= nil and data.max ~= nil then
      countStr = formatter[format](data.current, data.max)
    end
    value:SetText(countStr)
  end
  function module:GetData()
    return savedData
  end
  function module:InitValue()
    if savedData ~= nil then
      savedData.current = 0
      savedData.max = 0
      self:SetData(savedData)
    else
      local data = {current = 0, max = 0}
      self:SetData(data)
    end
  end
  return module
end
local function CreateIconValueModule(id, miniScoreboard)
  local height = 38
  local module = miniScoreboard:CreateChildWidget("emptywidget", id, 0, false)
  module:SetExtent(moduleWidth, height)
  module.defaultHeight = height
  module:EnablePick(false)
  local icon = module:CreateIconDrawable("background")
  icon:AddAnchor("LEFT", module, 0, 0)
  icon:SetExtent(28, 28)
  local title = module:CreateChildWidget("label", "title", 0, false)
  title:SetHeight(FONT_SIZE.MIDDLE)
  title:SetAutoResize(true)
  title:AddAnchor("LEFT", icon, "RIGHT", 5, 0)
  local value = module:CreateChildWidget("label", "value", 0, false)
  value:SetHeight(FONT_SIZE.MIDDLE)
  value:SetNumberOnly(true)
  value:SetAutoResize(true)
  value:AddAnchor("RIGHT", module, 0, 0)
  local savedData = {}
  function module:SetData(data)
    if data == nil then
      return
    end
    savedData = data
    title:SetText(data.title or "")
    icon:ClearAllTextures()
    icon:AddTexture(data.iconPath)
    value:SetText(tostring(data.value))
  end
  function module:GetData()
    return savedData
  end
  function module:InitValue()
    if savedData ~= nil then
      savedData.value = 0
      self:SetData(savedData)
    else
      local data = {value = 0}
      self:SetData(data)
    end
  end
  return module
end
local function CreateHpBarA(id, miniScoreboard)
  local height = 71
  local module = miniScoreboard:CreateChildWidget("emptywidget", id, 0, false)
  module:SetExtent(moduleWidth, height)
  module.defaultHeight = height
  module:EnablePick(false)
  local cunstomInfo = {
    path = TEXTURE_PATH.SIEGE_HP_BAR,
    textureKey = "siege_gauge"
  }
  local statusBar = W_BAR.CreateCustomHpBar("stautsBar", module, cunstomInfo)
  statusBar:ReleaseHandler("OnLeave")
  statusBar:ReleaseHandler("OnEnter")
  local icon = statusBar:CreateDrawable(TEXTURE_PATH.BATTLEFIELD_STATUS, "hallows_disable", "overlay")
  icon:AddAnchor("RIGHT", module, 0, 0)
  local valueInset = 12
  local iconWidth = icon:GetWidth()
  statusBar:SetExtent(moduleWidth - iconWidth + valueInset, 16)
  statusBar:AddAnchor("BOTTOMRIGHT", icon, "BOTTOMLEFT", valueInset, -5)
  local value = statusBar:CreateChildWidget("label", "value", 0, false)
  value:SetExtent(statusBar:GetWidth() - valueInset * 2, FONT_SIZE.MIDDLE)
  value:AddAnchor("LEFT", statusBar, valueInset, 0)
  local title = module:CreateChildWidget("label", "title", 0, true)
  title:SetExtent(moduleWidth - iconWidth - 2, FONT_SIZE.MIDDLE)
  title:AddAnchor("BOTTOMLEFT", statusBar, "TOPLEFT", 0, -4)
  title.style:SetShadow(true)
  title.style:SetAlign(ALIGN_RIGHT)
  local savedData = {}
  function module:SetData(data)
    if data == nil then
      return
    end
    local enableInfo = data.enableInfo
    if enableInfo == nil then
      return
    end
    local iconInfo = enableInfo.iconInfo
    if iconInfo == nil then
      return
    end
    savedData = data
    local current = "0"
    local max = "0"
    local valueString = locale.dominion.unknown
    local barColor = data.statusBarColor
    local titleStr = ""
    local titleColorKey = "white"
    local titleInfo = data.titleInfo
    if titleInfo ~= nil then
      titleStr = titleInfo.string or ""
    end
    title:SetText(titleStr)
    local statusBarInfo = data.statusBarInfo
    if statusBarInfo ~= nil then
      current = statusBarInfo.current or "0"
      max = statusBarInfo.max or "0"
      valueString = string.format("%s (%d%%)", F_TEXT.SetSlashFormat(current, max), X2Util:GetHpPercent(tostring(current), tostring(max)))
    end
    local enable = data.enable or false
    local path = ""
    local textureKey = ""
    if enable then
      titleColorKey = titleInfo.colorKey or "white"
      value.style:SetColorByKey("white")
      local iconInfo = enableInfo.iconInfo
      path = iconInfo.path
      textureKey = iconInfo.textureKey
      statusBar:ChangeStatusBarBgColor("default")
    else
      titleColorKey = "gray"
      value.style:SetColorByKey("gray")
      local disableInfo = data.disableInfo
      if disableInfo == nil then
        UIParent:DevLog("[MiniScoreboard module] HP_BAR_A, you need to disable info")
        return
      end
      local disableIconInfo = disableInfo.iconInfo
      if disableIconInfo == nil then
        UIParent:DevLog("[MiniScoreboard module] HP_BAR_A, you need to disable icon info")
        return
      end
      path = disableIconInfo.path
      textureKey = disableIconInfo.textureKey
      current = "0"
      max = "0"
      statusBar:ChangeStatusBarBgColor("dark_gray")
      valueString = locale.dominion.unknown
    end
    title.style:SetColorByKey(titleColorKey)
    if barColor ~= nil then
      statusBar:ChangeStatusBarColor(barColor)
    end
    statusBar:SetMinMaxValuesForString("0", max)
    statusBar:SetValueForString(current)
    value:SetText(valueString)
    icon:SetTexture(path)
    icon:SetTextureInfo(textureKey)
  end
  function module:GetData()
    return savedData
  end
  function module:InitValue()
  end
  return module
end
local function CreateHpBarB(id, miniScoreboard)
  local height = 55
  local module = miniScoreboard:CreateChildWidget("emptywidget", id, 0, false)
  module:SetExtent(moduleWidth, height)
  module.defaultHeight = height
  module:EnablePick(false)
  local title = module:CreateChildWidget("label", "title", 0, true)
  title:SetExtent(moduleWidth, FONT_SIZE.MIDDLE)
  title:AddAnchor("TOP", module, 0, 8)
  local cunstomInfo = {
    path = TEXTURE_PATH.SIEGE_HP_BAR,
    textureKey = "siege_gauge"
  }
  local statusBar = W_BAR.CreateCustomHpBar("stautsBar", module, cunstomInfo)
  statusBar:SetExtent(moduleWidth, 16)
  statusBar:AddAnchor("TOP", title, "BOTTOM", 0, 7)
  statusBar:ReleaseHandler("OnLeave")
  statusBar:ReleaseHandler("OnEnter")
  statusBar:ChangeStatusBarColor("siege_red")
  statusBar:ChangeStatusBarBgColor("default")
  local value = statusBar:CreateChildWidget("label", "value", 0, false)
  value:SetExtent(statusBar:GetWidth(), FONT_SIZE.MIDDLE)
  value:AddAnchor("CENTER", statusBar, 0, 0)
  local savedData = {}
  function module:SetData(data)
    if data == nil then
      return
    end
    savedData = data
    local current = "0"
    local max = "0"
    local valueString = ""
    local titleInfo = data.titleInfo
    if titleInfo ~= nil then
      titleStr = titleInfo.string or ""
    end
    title:SetText(data.title or "")
    local statusBarInfo = data.statusBarInfo
    if statusBarInfo ~= nil then
      current = statusBarInfo.current or "0"
      max = statusBarInfo.max or "0"
      valueString = string.format("%s (%d%%)", F_TEXT.SetSlashFormat(current, max), X2Util:GetHpPercent(tostring(current), tostring(max)))
    end
    local enable = data.enable == nil and true or data.enable
    local textColorKey
    if enable then
      textColorKey = "white"
      statusBar:ChangeStatusBarBgColor("default")
    else
      textColorKey = "gray"
      current = "0"
      max = "0"
      statusBar:ChangeStatusBarBgColor("dark_gray")
      valueString = locale.dominion.unknown
    end
    title.style:SetColorByKey(textColorKey)
    value.style:SetColorByKey(textColorKey)
    statusBar:SetMinMaxValuesForString("0", max)
    statusBar:SetValueForString(current)
    value:SetText(valueString)
  end
  function module:GetData()
    return savedData
  end
  function module:InitValue()
    if savedData ~= nil then
      if savedData.statusBarInfo == nil then
        savedData.statusBarInfo = {}
      end
      savedData.statusBarInfo.current = "0"
      savedData.statusBarInfo.max = "0"
      self:SetData(savedData)
    else
      local data = {
        statusBarInfo = {current = "0", max = "0"}
      }
      self:SetData(data)
    end
  end
  return module
end
local function CreateHelper(id, miniScoreboard)
  local height = 30
  local module = miniScoreboard:CreateChildWidget("emptywidget", id, 0, false)
  module:SetExtent(moduleWidth, height)
  module.defaultHeight = height
  module:EnablePick(false)
  local bg = module:CreateDrawable(TEXTURE_PATH.HUD, "team_bg", "background")
  bg:SetTextureColor("alpha40")
  bg:AddAnchor("TOPLEFT", module, -moduleInset, 0)
  bg:AddAnchor("BOTTOMRIGHT", module, moduleInset, 0)
  local guideIcon = W_ICON.CreateGuideIconWidget(module, "helperGuide")
  guideIcon:AddAnchor("RIGHT", module, 0, 0)
  module.guideIcon = guideIcon
  miniScoreboard:RegisterRaiseModules(guideIcon)
  local OnEnter = function(self)
    SetTooltip(self.tooltip, self)
  end
  guideIcon:SetHandler("OnEnter", OnEnter)
  local title = module:CreateChildWidget("textbox", "title", 0, false)
  title:SetExtent(module:GetWidth() - guideIcon:GetWidth() - 5, FONT_SIZE.MIDDLE)
  title:AddAnchor("LEFT", module, 0, 0)
  title.style:SetAlign(ALIGN_LEFT)
  title:EnablePick(false)
  local savedData = {}
  function module:SetData(data)
    if data == nil then
      return
    end
    savedData = data
    title:SetText(data.title or "")
    guideIcon.tooltip = data.tooltip or ""
    guideIcon:Show(guideIcon.tooltip ~= "")
  end
  function module:GetData()
    return savedData
  end
  return module
end
local function CreateLine(id, miniScoreboard)
  local height = 10
  local module = miniScoreboard:CreateChildWidget("emptywidget", id, 0, false)
  module:SetExtent(moduleWidth, height)
  module.defaultHeight = height
  module:EnablePick(false)
  local line = module:CreateDrawable(TEXTURE_PATH.DEFAULT, "line_01", "background")
  line:AddAnchor("LEFT", module, 0, -1)
  line:AddAnchor("RIGHT", module, 0, -1)
  line:SetTextureColor("alpha_20")
  return module
end
local moduleCreater = {
  [MS_MODULE.TITLE] = CreateTitleModule,
  [MS_MODULE.VALUE] = CreateValueModule,
  [MS_MODULE.TIME] = CreateTimeModule,
  [MS_MODULE.SLASH_COUNT] = CreateSlashCount,
  [MS_MODULE.ICON_VALUE] = CreateIconValueModule,
  [MS_MODULE.HP_BAR_A] = CreateHpBarA,
  [MS_MODULE.HP_BAR_B] = CreateHpBarB,
  [MS_MODULE.HELPER] = CreateHelper,
  [MS_MODULE.LINE] = CreateLine,
  [MS_MODULE.ICON_SLASH_COUNT] = CreateIconSlashCount,
  [MS_MODULE.NAME_CACHE] = CreateNameCacheModule
}
local function CreateMiniScoreboard(id, parent)
  local frame = UIParent:CreateWidget("window", id, parent)
  frame:SetExtent(miniScoreboardWidth, moduleHeight)
  frame:AddAnchor("TOPLEFT", parent, 0, 0)
  frame:Show(false)
  local raiseModules = {}
  function frame:RegisterRaiseModules(module)
    table.insert(raiseModules, module)
  end
  function frame:RaiseModules()
    for i, v in ipairs(raiseModules) do
      if v.Raise ~= nil then
        v:Raise()
      end
      if v.Clickable ~= nil then
        v:Clickable(true)
      end
    end
  end
  local stackModules = {}
  local stackIndex = {}
  local firstModule, prevModule, lastModule, lastModuleType
  function frame:GetLastModuleType()
    return lastModuleType
  end
  function frame:CreateModule(moduleType, key, data)
    if moduleCreater[moduleType] == nil then
      UIParent:Warning(string.format("[miniScoreboard] moduleCreater nil, key: %s/type: %d", key, moduleType))
      return
    end
    if stackModules[key] ~= nil then
      UIParent:Warning(string.format("[miniScoreboard] contents existed, key: %s/type: %d", key, moduleType))
      return
    end
    local resultModule = moduleCreater[moduleType](key, frame)
    resultModule.moduleType = moduleType
    resultModule.dataCollecter = dataCollecter
    if resultModule.SetData ~= nil then
      resultModule:SetData(data)
    end
    if firstModule == nil then
      firstModule = resultModule
    end
    lastModule = resultModule
    lastModuleType = moduleType
    stackModules[key] = resultModule
    stackIndex[#stackIndex + 1] = key
    if prevModule == nil then
      resultModule:AddAnchor("TOP", self, 0, 0)
    else
      resultModule:AddAnchor("TOP", prevModule, "BOTTOM", 0, 0)
    end
    prevModule = resultModule
    function resultModule:GetKey()
      return key
    end
    return resultModule
  end
  function frame:GetModule(key)
    if stackModules[key] == nil then
      return
    end
    return stackModules[key]
  end
  function frame:ActivateModule(key, activate)
    local module = self:GetModule(key)
    if module == nil then
      return
    end
    if activate then
      module:Show(true)
      module:SetHeight(module.defaultHeight)
    else
      module:Show(false)
      module:SetHeight(0)
    end
    if module.guideIcon ~= nil then
      module.guideIcon:Show(activate)
    end
    for i = #stackIndex, 1, -1 do
      local module = self:GetModule(stackIndex[i])
      if module:IsVisible() then
        lastModule = module
        lastModuleType = module.moduleType
        break
      end
    end
    self:UpdateHeight()
  end
  function frame:CreateModuleInSection(section, moduleType, sectionPart, targetKey, key, data)
    if moduleCreater[moduleType] == nil then
      UIParent:Warning(string.format("[miniScoreboard] moduleCreater nil, key: %s/type: %d", key, moduleType))
      return
    end
    if stackModules[key] ~= nil then
      UIParent:Warning(string.format("[miniScoreboard] contents existed, key: %s/type: %d", key, moduleType))
      return
    end
    local resultModule = moduleCreater[moduleType](key, frame, parent)
    resultModule:SetData(data)
    function resultModule:GetModuleType()
      return moduleType
    end
    function resultModule:GetKey()
      return key
    end
    function resultModule:SetActivation(activation)
      if activation then
        self:SetHeight(self.defaultHeight)
      else
        self:SetHeight(0)
      end
      self:Show(activation)
      section:UpdateHeight()
    end
    section:AddRow(resultModule, sectionPart, targetKey)
    stackModules[key] = resultModule
  end
  local stackSections = {}
  local stackSectionCount = 0
  local sectionActivation = {}
  local GetTarget = function(table, key)
    local target, targetIndex, next
    for i, v in ipairs(table) do
      if target ~= nil then
        next = v
        break
      end
      if v:GetKey() == key then
        target = v
        targetIndex = i
      end
    end
    return targetIndex, target, next
  end
  local headerModule, footerModule
  function frame:CreateSection(targetKey, key, data)
    if key == nil or data == nil then
      return
    end
    if data.header == nil then
      return
    end
    local resultSection = self:CreateChildWidget("emptywidget", key, 0, false)
    resultSection:SetWidth(miniScoreboardWidth)
    function resultSection:GetKey()
      return key
    end
    local height = 0
    local rows = {}
    function resultSection:AddRow(row, sectionPart, targetKey)
      if sectionPart == MS_SECTION_PART.HEADER then
        row:AddAnchor("TOP", self, 0, 0)
        headerModule = row
        lastModuleType = row:GetModuleType()
      elseif sectionPart == MS_SECTION_PART.FOOTER then
        row:AddAnchor("BOTTOM", self, 0, 0)
        footerModule = row
        lastModuleType = row:GetModuleType()
      elseif #rows == 0 then
        row:AddAnchor("TOP", headerModule, "BOTTOM", 0, 0)
        table.insert(rows, row)
      elseif targetKey == nil then
        row:AddAnchor("TOP", rows[#rows], "BOTTOM", 0, 0)
        table.insert(rows, row)
        lastModuleType = row:GetModuleType()
      else
        local targetIndex, target, next = GetTarget(rows, targetKey)
        if target == nil then
          row:AddAnchor("TOP", rows[#rows], "BOTTOM", 0, 0)
          table.insert(rows, row)
          lastModuleType = row:GetModuleType()
        else
          row:AddAnchor("TOP", target, "BOTTOM", 0, 0)
          table.insert(rows, targetIndex + 1, row)
        end
        if next ~= nil and next ~= footerModule then
          next:RemoveAllAnchors()
          next:AddAnchor("TOP", row, "BOTTOM", 0, 0)
        else
          lastModuleType = row:GetModuleType()
        end
      end
      self:UpdateHeight()
    end
    function resultSection:UpdateHeight()
      if #rows == 0 then
        return
      end
      local calc = 0
      if headerModule ~= nil then
        calc = calc + headerModule:GetHeight()
      end
      if footerModule ~= nil then
        calc = calc + footerModule:GetHeight()
      end
      if #rows == 1 then
        calc = calc + rows[1]:GetHeight()
      else
        local _, height = F_LAYOUT.GetExtentWidgets(rows[1], rows[#rows])
        calc = calc + height
      end
      resultSection:SetHeight(calc)
      height = calc
    end
    function resultSection:GetHeaderRowKey()
      if #rows == 0 then
        return
      end
      return rows[1]:GetKey()
    end
    function resultSection:ShowRows()
      for i, v in ipairs(rows) do
        v:Show(true)
      end
    end
    function resultSection:HideRows()
      for i, v in ipairs(rows) do
        v:SetActivation(false)
      end
    end
    frame:CreateModuleInSection(resultSection, MS_MODULE.TITLE, MS_SECTION_PART.HEADER, nil, string.format("%s.header", key), data.header)
    if data.footer ~= nil then
      frame:CreateModuleInSection(resultSection, MS_MODULE.HELPER, MS_SECTION_PART.FOOTER, nil, string.format("%s.footer", key), data.footer)
    end
    for i, v in ipairs(data.body) do
      frame:CreateModuleInSection(resultSection, v.type, MS_SECTION_PART.BODY, nil, v.key, v.data)
    end
    function resultSection:GetSectionHeight()
      return height
    end
    if #stackSections == 0 then
      resultSection:AddAnchor("TOP", self, 0, 0)
      table.insert(stackSections, 1, resultSection)
    else
      local targetIndex, target, next = GetTarget(stackSections, targetKey)
      if target == nil then
        resultSection:AddAnchor("TOP", self, 0, 0)
        table.insert(stackSections, 1, resultSection)
        next = stackSections[2]
      else
        resultSection:AddAnchor("TOP", target, "BOTTOM", 0, 0)
        table.insert(stackSections, targetIndex + 1, resultSection)
      end
      if next ~= nil then
        next:RemoveAllAnchors()
        next:AddAnchor("TOP", resultSection, "BOTTOM", 0, 0)
      end
    end
    sectionActivation[key] = true
    return resultSection
  end
  function frame:GetSection(key)
    for i, v in ipairs(stackSections) do
      if v:GetKey() == key then
        return v
      end
    end
  end
  function frame:SectionActivation(key)
    return sectionActivation[key]
  end
  function frame:ActivateSection(key, activate)
    local section = frame:GetSection(key)
    if section == nil then
      return
    end
    if activate then
      section:SetHeight(section:GetSectionHeight())
      section:Show(true)
    else
      section:SetHeight(0)
      section:HideRows()
      section:Show(false)
    end
    sectionActivation[key] = activate
    self:UpdateHeight()
  end
  function frame:UpdateHeight()
    if firstModule ~= nil and lastModule ~= nil then
      local _, height = F_LAYOUT.GetExtentWidgets(firstModule, lastModule)
      self:SetHeight(height)
    elseif #stackSections ~= 0 then
      if #stackSections ~= 1 then
        local _, height = F_LAYOUT.GetExtentWidgets(stackSections[1], stackSections[#stackSections])
        self:SetHeight(height)
      else
        self:SetHeight(stackSections[1]:GetHeight())
      end
    end
    MS_MANAGER:UpdateLayout()
  end
  local OnShow = function(self)
    self:UpdateHeight()
  end
  frame:SetHandler("OnShow", OnShow)
  return frame
end
local anchorOffsetX = -295
local function CreateScoreboardWindow(id, parent)
  local frame = UIParent:CreateWidget("emptywidget", id, parent)
  frame:SetExtent(miniScoreboardWidth, 0)
  frame:AddAnchor("TOPRIGHT", "UIParent", anchorOffsetX, 0)
  frame:EnableDrag(true)
  frame:SetDragCondition(DC_SHIFT_KEY_DOWN)
  AddUISaveHandlerByKey(id, frame)
  frame:ApplyLastWindowOffset()
  local bg = frame:CreateDrawable(TEXTURE_PATH.HUD, "team_bg", "background")
  bg:SetTextureColor("alpha50")
  bg:AddAnchor("TOPLEFT", frame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  local OnDragStart = function(self)
    self:StartMoving()
    self.moving = true
  end
  frame:SetHandler("OnDragStart", OnDragStart)
  local OnDragStop = function(self)
    if self.moving == true then
      self:StopMovingOrSizing()
      self.moving = false
    end
  end
  frame:SetHandler("OnDragStop", OnDragStop)
  local miniScoreBoards = {}
  function frame:GetMiniScoreboard(type)
    if miniScoreBoards[type] == nil then
      local key = scoreboardTypeString[type]
      if key == nil then
        return nil
      end
      local newKey = string.format("%sMiniScoreboard", key)
      miniScoreBoards[type] = CreateMiniScoreboard(newKey, frame)
      miniScoreBoards[type]:EnableHidingIsRemove(true)
    end
    return miniScoreBoards[type]
  end
  function frame:IsCreatedMiniScoreboard(type)
    return miniScoreBoards[type] ~= nil
  end
  function frame:RemoveMiniScoreboard(type)
    if miniScoreBoards[type] ~= nil then
      miniScoreBoards[type]:Show(false)
      miniScoreBoards[type] = nil
    end
    frame:UpdateLayout()
  end
  function frame:UpdateLayout()
    local firstScoreboard, lastScoreboard
    for i = 1, MAX_MS_TYPE do
      if miniScoreBoards[i] ~= nil then
        miniScoreBoards[i]:RemoveAllAnchors()
        if lastScoreboard == nil then
          miniScoreBoards[i]:AddAnchor("TOPLEFT", frame, 0, 0)
          firstScoreboard = miniScoreBoards[i]
          miniScoreBoards[i]:EnablePick(false)
        else
          miniScoreBoards[i]:AddAnchor("TOPLEFT", lastScoreboard, "BOTTOMLEFT", 0, 0)
          miniScoreBoards[i]:EnablePick(false)
        end
        if miniScoreBoards[i].Clickable ~= nil then
          miniScoreBoards[i]:Clickable(false, true)
        end
        miniScoreBoards[i]:RaiseModules()
        lastScoreboard = miniScoreBoards[i]
      end
    end
    local height = 0
    if firstScoreboard ~= nil and lastScoreboard ~= nil then
      local _, h = F_LAYOUT.GetExtentWidgets(firstScoreboard, lastScoreboard)
      local added = lastScoreboard:GetLastModuleType() == MS_MODULE.HELPER and 0 or 5
      height = h + added
    end
    self:SetHeight(height)
    self:Show(height > 0)
  end
  function frame:MakeOriginWindowPos(reset)
    if frame == nil then
      return
    end
    frame:RemoveAllAnchors()
    frame:SetExtent(miniScoreboardWidth, 0)
    if reset then
      frame:AddAnchor("TOPRIGHT", parent, F_LAYOUT.CalcDontApplyUIScale(anchorOffsetX), 0)
    else
      frame:AddAnchor("TOPRIGHT", parent, anchorOffsetX, 0)
    end
    MS_MANAGER:UpdateLayout()
  end
  return frame
end
local scoreboardWnd = CreateScoreboardWindow("scoreboardWnd", "UIParent")
scoreboardWnd:Show(false)
MS_MANAGER = {}
function MS_MANAGER:IsCreatedMiniScoreboard(type)
  return scoreboardWnd:IsCreatedMiniScoreboard(type)
end
function MS_MANAGER:GetMiniScoreboard(type)
  return scoreboardWnd:GetMiniScoreboard(type)
end
function MS_MANAGER:HideMiniScoreboard(type, visible)
  scoreboardWnd:RemoveMiniScoreboard(type)
end
function MS_MANAGER:UpdateLayout()
  scoreboardWnd:UpdateLayout()
end
