function CreateClockBar(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  window:AddAnchor("TOPRIGHT", parent, -2, 2)
  window:SetUILayer("game")
  local amImg = window:CreateDrawable(TEXTURE_PATH.HUD, "clock_bar_am_img", "background")
  amImg:AddAnchor("TOPRIGHT", window, 0, 0)
  amImg:SetVisible(false)
  window.amImg = amImg
  window:SetExtent(amImg:GetExtent())
  local pmImg = window:CreateDrawable(TEXTURE_PATH.HUD, "clock_bar_pm_img", "background")
  pmImg:AddAnchor("TOPRIGHT", window, 0, 0)
  pmImg:SetVisible(false)
  window.pmImg = pmImg
  local sun = window:CreateDrawable(TEXTURE_PATH.HUD, "clock_bar_sun", "background")
  sun:SetVisible(false)
  window.sun = sun
  local moon = window:CreateDrawable(TEXTURE_PATH.HUD, "clock_bar_moon", "background")
  moon:SetVisible(false)
  window.moon = moon
  return window
end
function CreateFpsAlertInfo(id, parent, anchorInfo)
  local emptywidget = parent:CreateChildWidget("emptywidget", id, 0, false)
  emptywidget:Show(GetOptionItemValue(OIT_SHOWFPS) == 1)
  emptywidget:SetExtent(90, FONT_SIZE.LARGE)
  emptywidget:AddAnchor("RIGHT", anchorInfo.target, "LEFT", anchorInfo.x, anchorInfo.y)
  local fpsLabel = emptywidget:CreateChildWidget("label", "fpsLabel", 0, true)
  fpsLabel:SetAutoResize(true)
  fpsLabel:SetText("FPS")
  fpsLabel:SetHeight(FONT_SIZE.SMALL)
  fpsLabel.style:SetFontSize(FONT_SIZE.SMALL)
  fpsLabel.style:SetShadow(true)
  fpsLabel:AddAnchor("RIGHT", emptywidget, 0, 0)
  local fpsInfoLabel = emptywidget:CreateChildWidget("label", "fpsInfoLabel", 0, true)
  fpsInfoLabel:SetAutoResize(true)
  fpsInfoLabel:SetHeight(FONT_SIZE.LARGE)
  fpsInfoLabel.style:SetFontSize(FONT_SIZE.LARGE)
  fpsInfoLabel:AddAnchor("BOTTOMRIGHT", fpsLabel, "BOTTOMLEFT", -1, 0)
  fpsInfoLabel.style:SetShadow(true)
  fpsInfoLabel:SetText(string.format("%dms %3d", UIParent:GetSmoothPing(), UIParent:GetFrameRate()))
  emptywidget.time = 0
  function emptywidget:OnUpdate(dt)
    emptywidget.time = emptywidget.time + dt
    if emptywidget.time >= 1000 then
      self.fpsInfoLabel:SetText(string.format("%dms %3d", UIParent:GetSmoothPing(), UIParent:GetFrameRate()))
      emptywidget.time = 0
    end
  end
  emptywidget:SetHandler("OnUpdate", emptywidget.OnUpdate)
  fpsLabel:EnableDrag(true)
  fpsInfoLabel:EnableDrag(true)
  function emptywidget:OnDragStart()
    self:StartMoving()
    self.moving = true
  end
  emptywidget:SetHandler("OnDragStart", emptywidget.OnDragStart)
  function fpsLabel:OnDragStart()
    emptywidget:OnDragStart()
  end
  fpsLabel:SetHandler("OnDragStart", fpsLabel.OnDragStart)
  function fpsInfoLabel:OnDragStart()
    emptywidget:OnDragStart()
  end
  fpsInfoLabel:SetHandler("OnDragStart", fpsInfoLabel.OnDragStart)
  function emptywidget:OnDragStop()
    self:StopMovingOrSizing()
    self.moving = false
  end
  emptywidget:SetHandler("OnDragStop", emptywidget.OnDragStop)
  function fpsLabel:OnDragStop(arg)
    emptywidget:OnDragStop(arg)
  end
  fpsLabel:SetHandler("OnDragStop", fpsLabel.OnDragStop)
  function fpsInfoLabel:OnDragStop(arg)
    emptywidget:OnDragStop(arg)
  end
  fpsInfoLabel:SetHandler("OnDragStop", fpsInfoLabel.OnDragStop)
  function emptywidget:OnScale()
    self:AddAnchor("TOPRIGHT", localeView.fpsInfoAnchor[1], localeView.fpsInfoAnchor[2])
  end
  emptywidget:SetHandler("OnScale", emptywidget.OnScale)
  local events = {
    CHANGE_OPTION = function(optionType, infoTable)
      if optionType ~= OIT_SHOWFPS then
        return
      end
      emptywidget:Show(infoTable.display)
    end
  }
  emptywidget:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(emptywidget, events)
  return emptywidget
end
function CreateGameTimeInfo(id, parent, anchorInfo)
  if GetOptionItemValue(OIT_SHOWFPS) == 1 then
    anchorInfo.target = anchorInfo.target2
    anchorInfo.x = -15
    anchorInfo.y = -2
  end
  local emptywidget = parent:CreateChildWidget("emptywidget", id, 0, false)
  emptywidget:Show(GetOptionItemValue(OIT_SHOWGAMETIME) == 1)
  emptywidget:SetExtent(40, FONT_SIZE.LARGE)
  emptywidget:AddAnchor("RIGHT", anchorInfo.target, "LEFT", anchorInfo.x, anchorInfo.y)
  local gameTimeLabel = emptywidget:CreateChildWidget("label", "gameTimeLabel", 0, true)
  gameTimeLabel:SetAutoResize(true)
  gameTimeLabel:SetHeight(FONT_SIZE.LARGE)
  gameTimeLabel.style:SetFontSize(FONT_SIZE.LARGE)
  gameTimeLabel.style:SetShadow(true)
  gameTimeLabel:AddAnchor("RIGHT", emptywidget, 0, 0)
  gameTimeLabel:SetText("00:00")
  emptywidget.time = 0
  function emptywidget:OnUpdate(dt)
    emptywidget.time = emptywidget.time + dt
    if emptywidget.time >= 1000 then
      local isAm, hour, minute = X2Time:GetGameTime()
      if not isAm and hour < 12 then
        hour = hour + 12
      end
      self.gameTimeLabel:SetText(string.format("%02d:%02d", hour, minute))
      emptywidget.time = 0
    end
  end
  emptywidget:SetHandler("OnUpdate", emptywidget.OnUpdate)
  gameTimeLabel:EnableDrag(true)
  function emptywidget:OnDragStart()
    self:StartMoving()
    self.moving = true
  end
  emptywidget:SetHandler("OnDragStart", emptywidget.OnDragStart)
  function gameTimeLabel:OnDragStart()
    emptywidget:OnDragStart()
  end
  gameTimeLabel:SetHandler("OnDragStart", gameTimeLabel.OnDragStart)
  function emptywidget:OnDragStop()
    self:StopMovingOrSizing()
    self.moving = false
  end
  emptywidget:SetHandler("OnDragStop", emptywidget.OnDragStop)
  function gameTimeLabel:OnDragStop(arg)
    emptywidget:OnDragStop(arg)
  end
  gameTimeLabel:SetHandler("OnDragStop", gameTimeLabel.OnDragStop)
  function emptywidget:OnScale()
    self:AddAnchor("TOPRIGHT", localeView.gameTimeLabelAnchor[1], localeView.gameTimeLabelAnchor[2])
  end
  emptywidget:SetHandler("OnScale", emptywidget.OnScale)
  local events = {
    CHANGE_OPTION = function(optionType, infoTable)
      if optionType ~= OIT_SHOWGAMETIME then
        return
      end
      emptywidget:Show(infoTable.display)
    end
  }
  emptywidget:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(emptywidget, events)
  return emptywidget
end
function CreateServerTimeInfo(id, parent, anchorInfo)
  if GetOptionItemValue(OIT_SHOWFPS) == 1 then
    anchorInfo.target = anchorInfo.target2
    anchorInfo.x = -15
    anchorInfo.y = -2
  end
  if GetOptionItemValue(OIT_SHOWGAMETIME) == 1 then
    anchorInfo.target = anchorInfo.target3
    anchorInfo.x = -15
    anchorInfo.y = 0
  end
  local emptywidget = parent:CreateChildWidget("emptywidget", id, 0, false)
  emptywidget:Show(GetOptionItemValue(OIT_SHOWSERVERTIME) == 1)
  emptywidget:SetExtent(60, FONT_SIZE.LARGE)
  emptywidget:AddAnchor("RIGHT", anchorInfo.target, "LEFT", anchorInfo.x, anchorInfo.y)
  local serverTimeLabel = emptywidget:CreateChildWidget("label", "serverTimeLabel", 0, true)
  serverTimeLabel:SetAutoResize(true)
  serverTimeLabel:SetHeight(FONT_SIZE.LARGE)
  serverTimeLabel.style:SetFontSize(FONT_SIZE.LARGE)
  serverTimeLabel.style:SetShadow(true)
  serverTimeLabel:AddAnchor("RIGHT", emptywidget, 0, 0)
  local curtime = UI:GetServerTimeTable()
  serverTimeLabel:SetText(string.format("%02d:%02d:%02d", curtime.hour, curtime.minute, curtime.second))
  emptywidget.time = 0
  function emptywidget:OnUpdate(dt)
    emptywidget.time = emptywidget.time + dt
    if emptywidget.time >= 1000 then
      local curtime = UI:GetServerTimeTable()
      self.serverTimeLabel:SetText(string.format("%02d:%02d:%02d", curtime.hour, curtime.minute, curtime.second))
      emptywidget.time = 0
    end
  end
  emptywidget:SetHandler("OnUpdate", emptywidget.OnUpdate)
  serverTimeLabel:EnableDrag(true)
  function emptywidget:OnDragStart()
    self:StartMoving()
    self.moving = true
  end
  emptywidget:SetHandler("OnDragStart", emptywidget.OnDragStart)
  function serverTimeLabel:OnDragStart()
    emptywidget:OnDragStart()
  end
  serverTimeLabel:SetHandler("OnDragStart", serverTimeLabel.OnDragStart)
  function emptywidget:OnDragStop()
    self:StopMovingOrSizing()
    self.moving = false
  end
  emptywidget:SetHandler("OnDragStop", emptywidget.OnDragStop)
  function serverTimeLabel:OnDragStop(arg)
    emptywidget:OnDragStop(arg)
  end
  serverTimeLabel:SetHandler("OnDragStop", serverTimeLabel.OnDragStop)
  function emptywidget:OnScale()
    self:AddAnchor("TOPRIGHT", localeView.serverTimeLabelAnchor[1], localeView.serverTimeLabelAnchor[2])
  end
  emptywidget:SetHandler("OnScale", emptywidget.OnScale)
  local events = {
    CHANGE_OPTION = function(optionType, infoTable)
      if optionType ~= OIT_SHOWSERVERTIME then
        return
      end
      emptywidget:Show(infoTable.display)
    end
  }
  emptywidget:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(emptywidget, events)
  return emptywidget
end
