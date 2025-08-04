local hideTargets = {}
local alphaToggled = false
local function CreateMapFrame()
  local frame = CreateEmptyWindow("mapFrame", "UIParent")
  frame:SetExtent(1170, 643)
  frame:AddAnchor("CENTER", "UIParent", 0, 0)
  frame:Show(false)
  frame:SetSounds("world_map")
  frame:SetCloseOnEscape(true)
  frame:EnableUIAnimation()
  function frame:InsertHideTarget(target)
    table.insert(hideTargets, target)
  end
  local bg = frame:CreateDrawable("ui/map/frame_map.dds", "world_map_bg", "background")
  bg:AddAnchor("TOPLEFT", frame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  bg:SetSnap(false)
  frame:InsertHideTarget(bg)
  local titleBar = CreateTitleBar("titleBar", frame)
  titleBar:SetTitleText(locale.map.title)
  titleBar.closeButton:AddAnchor("TOPRIGHT", frame, 0, 5)
  frame:InsertHideTarget(titleBar)
  local guide = W_ICON.CreateGuideIconWidget(frame)
  guide:AddAnchor("BOTTOMLEFT", frame, 20, -15)
  frame:InsertHideTarget(guide)
  local OnEnter = function(self)
    SetTooltip(locale.map.guide, self)
  end
  guide:SetHandler("OnEnter", OnEnter)
  local guideLabel = guide:CreateChildWidget("label", "guideLabel", 0, true)
  guideLabel:SetAutoResize(true)
  guideLabel:SetHeight(FONT_SIZE.MIDDLE)
  guideLabel:AddAnchor("LEFT", guide, "RIGHT", 0, 0)
  guideLabel:SetText(GetCommonText("how_to_use_map"))
  guideLabel.style:SetColorByKey("default")
  mapWindow = frame:CreateChildWidget("emptywidget", "mapWindow", 0, true)
  mapWindow:SetExtent(WORLDMAP_VISIBLE_WIDTH, WORLDMAP_VISIBLE_HEIGHT)
  mapWindow:AddAnchor("TOPLEFT", frame, "TOPLEFT", 25, 43)
  mapWindow:EnableScroll(true)
  mapWindow:Show(true)
  worldmap = mapWindow:CreateChildWidget("worldmap", "worldmap", 0, true)
  worldmap:Show(false)
  worldmap:EnableDrag(true)
  worldmap:SetExtent(WORLDMAP_VISIBLE_WIDTH, WORLDMAP_VISIBLE_HEIGHT)
  worldmap:AddAnchor("TOPLEFT", mapWindow, "TOPLEFT", 0, 0)
  local playerDrawable = worldmap:CreateDrawable("ui/map/icon/player_cursor.dds", "player_cursor", "overlay")
  worldmap:SetPlayerDrawable(playerDrawable)
  local playerEffect = CreateEffect(worldmap, playerDrawable)
  playerEffect:SetRepeatCount(4)
  function frame:StartPlayerEffect(start)
    if not playerDrawable:IsVisible() then
      return
    end
    playerEffect:SetStartEffect(start)
  end
  function frame:ShowPlayerEffect(visible, target)
    if target ~= playerDrawable then
      return
    end
    playerEffect:SetVisible(visible)
  end
  local portalDrawable = worldmap:CreateEffectDrawableByKey(TEXTURE_PATH.MAP_ICON, X2Map:GetMapIconCoord(MST_PORTAL), "overlay")
  portalDrawable:SetVisible(false)
  portalDrawable:SetEffectPriority(1, "alpha", 4602678819172646912, 4600877379321698714)
  portalDrawable:SetMoveRepeatCount(0)
  portalDrawable:SetMoveRotate(false)
  portalDrawable:SetMoveEffectType(1, "right", 0, 0, 4600877379321698714, 4600877379321698714)
  portalDrawable:SetMoveEffectEdge(1, 4599075939470750515, 4602678819172646912)
  portalDrawable:SetMoveEffectType(2, "right", 0, 0, 4600877379321698714, 4600877379321698714)
  portalDrawable:SetMoveEffectEdge(2, 4602678819172646912, 4599075939470750515)
  worldmap:SetPortalDrawable(portalDrawable)
  local portalEffect = CreateEffect(worldmap, portalDrawable, "portal")
  portalEffect:SetRepeatCount(0)
  portalEffect:SetVisible(false)
  function frame:StartPortalEffect(start)
    portalDrawable:SetStartEffect(start)
    portalEffect:SetStartEffect(start)
  end
  function frame:ShowPortalEffect(visible, target)
    if target ~= portalDrawable then
      return
    end
    portalEffect:SetVisible(visible)
  end
  function frame:HidePortalEffect()
    portalEffect:SetVisible(false)
  end
  worldmap:SetCommonFarmDrawable(portalDrawable)
  local scrollFilterWindow = CreateScrollFilterWindow("scrollFilterWindow", frame)
  scrollFilterWindow:AddAnchor("TOPLEFT", mapWindow, "TOPRIGHT", 15, 15)
  frame:InsertHideTarget(scrollFilterWindow)
  local function CreateClimateFrame()
    local climateFrame = frame:CreateChildWidget("emptywidget", "climateFrame", 0, true)
    climateFrame:SetHeight(49)
    local posX = frame:GetWidth() - WORLDMAP_VISIBLE_WIDTH - 25
    climateFrame:AddAnchor("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -posX, -45)
    local bg = climateFrame:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "icon_bg", "background")
    bg:AddAnchor("TOPLEFT", climateFrame, 0, 0)
    bg:AddAnchor("BOTTOMRIGHT", climateFrame, 0, 0)
    climateFrame.tip = ""
    local function OnEnter(self)
      if climateFrame.tip == "" then
        return
      end
      SetTooltip(climateFrame.tip, self)
    end
    climateFrame:SetHandler("OnEnter", OnEnter)
    local icons = {}
    for i = 1, 4 do
      local icon = climateFrame:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "icon_bg", "overlay")
      icon:SetVisible(false)
      table.insert(icons, icon)
    end
    local GetClimateCoords = function(index)
      local keys = {
        "none",
        "icon_tempere",
        "icon_tropical",
        "icon_subarctique",
        "icon_arid"
      }
      return keys[index]
    end
    local GetClimateText = function(index)
      local stringTable = {
        "",
        GetCommonText("temperate_climate"),
        GetCommonText("tropical_climate"),
        GetCommonText("microthermal_climate"),
        GetCommonText("dry_climate")
      }
      return stringTable[index]
    end
    function climateFrame:Fill(info)
      if info == nil or #info == 0 then
        self:Show(false)
        bg:SetVisible(false)
        return
      end
      if frame:IsAlphaMode() then
        self:Show(false)
        bg:SetVisible(false)
        return
      end
      local xOffset = 15
      local climateStr = ""
      for i = 1, #info do
        climateStr = F_TEXT.SetEnterString(climateStr, GetClimateText(info[i]))
        icons[i]:SetVisible(true)
        icons[i]:SetTextureInfo(GetClimateCoords(info[i]))
        icons[i]:AddAnchor("LEFT", self, xOffset, 0)
        xOffset = xOffset + icons[i]:GetWidth()
      end
      for j = #info + 1, #icons do
        icons[j]:SetVisible(false)
      end
      if #info ~= 1 then
        self.tip = F_TEXT.SetEnterString(GetCommonText("multiple_climate_desc"), climateStr)
      else
        self.tip = climateStr
      end
      self:SetWidth(xOffset + 5)
      self:Show(true)
      bg:SetVisible(true)
    end
    return climateFrame
  end
  CreateClimateFrame()
  frame:InsertHideTarget(frame.climateFrame)
  local doodadStateFrame = frame:CreateChildWidget("emptywidget", "doodadStateFrame", 0, true)
  local doodadStateBg = doodadStateFrame:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "buff", "overlay")
  doodadStateFrame.doodadStateBg = doodadStateBg
  doodadStateBg:AddAnchor("BOTTOMRIGHT", doodadStateFrame, 0, 0)
  doodadStateFrame:AddAnchor("BOTTOMRIGHT", frame.climateFrame, "TOPRIGHT", 0, 0)
  doodadStateFrame:Show(false)
  frame:InsertHideTarget(doodadStateFrame)
  function frame:IsAlphaMode()
    return alphaToggled
  end
  return frame
end
mapFrame = CreateMapFrame()
local CreateSextantsWnd = function(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:SetExtent(420, 22)
  local cursorImg = wnd:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "cursor_coordinate", "background")
  cursorImg:AddAnchor("LEFT", wnd, 0, 0)
  local cursorWnd = wnd:CreateChildWidget("emptywidget", "cursorWnd", 0, true)
  cursorWnd:AddAnchor("TOPLEFT", cursorImg, 0, 0)
  cursorWnd:AddAnchor("BOTTOMRIGHT", cursorImg, 0, 0)
  local cursorLabel1 = wnd:CreateChildWidget("textbox", "cursorLabel", 1, true)
  cursorLabel1:SetExtent(90, FONT_SIZE.MIDDLE)
  cursorLabel1:AddAnchor("LEFT", cursorImg, "RIGHT", 5, 0)
  cursorLabel1.style:SetAlign(ALIGN_LEFT)
  local cursorLabel2 = wnd:CreateChildWidget("textbox", "cursorLabel", 2, true)
  cursorLabel2:SetExtent(90, FONT_SIZE.MIDDLE)
  cursorLabel2:AddAnchor("LEFT", cursorLabel1, "RIGHT", 0, 0)
  cursorLabel2.style:SetAlign(ALIGN_LEFT)
  local cursorUnknown = wnd:CreateChildWidget("label", "cursorUnknown", 0, true)
  cursorUnknown:AddAnchor("LEFT", cursorImg, "RIGHT", 5, 0)
  cursorUnknown.style:SetAlign(ALIGN_LEFT)
  cursorUnknown:SetHeight(FONT_SIZE.MIDDLE)
  cursorUnknown:SetAutoResize(true)
  cursorUnknown.style:SetColorByKey("default")
  cursorUnknown:SetText(GetCommonText("invalid_sextant"))
  local playerImg = wnd:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "my_coordinate", "background")
  playerImg:AddAnchor("LEFT", cursorLabel2, "RIGHT", 5, 0)
  local playerWnd = wnd:CreateChildWidget("emptywidget", "playerWnd", 0, true)
  playerWnd:AddAnchor("TOPLEFT", playerImg, 0, 0)
  playerWnd:AddAnchor("BOTTOMRIGHT", playerImg, 0, 0)
  local playerLabel1 = wnd:CreateChildWidget("textbox", "playerLabel", 1, true)
  playerLabel1:SetExtent(90, FONT_SIZE.MIDDLE)
  playerLabel1:AddAnchor("LEFT", playerImg, "RIGHT", 5, 0)
  playerLabel1.style:SetAlign(ALIGN_LEFT)
  local playerLabel2 = wnd:CreateChildWidget("textbox", "playerLabel", 2, true)
  playerLabel2:SetExtent(90, FONT_SIZE.MIDDLE)
  playerLabel2:AddAnchor("LEFT", playerLabel1, "RIGHT", 0, 0)
  playerLabel2.style:SetAlign(ALIGN_LEFT)
  local playerUnknown = wnd:CreateChildWidget("label", "playerUnknown", 0, true)
  playerUnknown:AddAnchor("LEFT", playerImg, "RIGHT", 5, 0)
  playerUnknown.style:SetAlign(ALIGN_LEFT)
  playerUnknown:SetHeight(FONT_SIZE.MIDDLE)
  playerUnknown:SetAutoResize(true)
  playerUnknown.style:SetColorByKey("default")
  playerUnknown:SetText(GetCommonText("invalid_sextant_zone"))
  function wnd:Update()
    if worldmap == nil then
      return
    end
    if not mapFrame:IsVisible() then
      return
    end
    local colorStr1 = F_COLOR.GetColor("world_map_longitude", true)
    local colorStr2 = F_COLOR.GetColor("world_map_latitude", true)
    local sextantInfo = worldmap:GetPlayerSextants()
    if sextantInfo == nil then
      playerUnknown:Show(true)
      playerLabel1:Show(false)
      playerLabel2:Show(false)
    else
      local longStr = locale.map.makeLongitudeStr(sextantInfo, colorStr1, colorStr2)
      local latStr = locale.map.makeLatitudeStr(sextantInfo, colorStr1, colorStr2)
      playerLabel1:SetText(longStr)
      playerLabel2:SetText(latStr)
      playerLabel1:Show(true)
      playerLabel2:Show(true)
      playerUnknown:Show(false)
    end
    local cursorSextant = worldmap:GetCursorSextants()
    if cursorSextant == nil then
      cursorUnknown:Show(true)
      cursorLabel1:Show(false)
      cursorLabel2:Show(false)
    else
      local longStr = locale.map.makeLongitudeStr(cursorSextant, colorStr1, colorStr2)
      local latStr = locale.map.makeLatitudeStr(cursorSextant, colorStr1, colorStr2)
      cursorLabel1:SetText(longStr)
      cursorLabel2:SetText(latStr)
      cursorLabel1:Show(true)
      cursorLabel2:Show(true)
      cursorUnknown:Show(false)
    end
  end
  function cursorWnd:OnEnter()
    SetTargetAnchorTooltip(GetCommonText("tooltip_cursor_sextant"), "TOP", self, "BOTTOM", 0, 0)
  end
  cursorWnd:SetHandler("OnEnter", cursorWnd.OnEnter)
  function playerWnd:OnEnter()
    SetTargetAnchorTooltip(GetCommonText("tooltip_my_sextant"), "TOP", self, "BOTTOM", 0, 0)
  end
  playerWnd:SetHandler("OnEnter", playerWnd.OnEnter)
  return wnd
end
if baselibLocale.openedSextant == true then
  local sextantsWnd = CreateSextantsWnd("sextantsWnd", mapFrame)
  sextantsWnd:AddAnchor("TOPLEFT", mapFrame, "BOTTOM", -170, -35)
  mapFrame:InsertHideTarget(sextantsWnd)
  mapFrame.sextantsWnd = sextantsWnd
end
mapFrame.PingBtn = {}
mapFrame.PingBtn[PING_TYPE_PING] = mapFrame:CreateChildWidget("button", "pingBtn", 0, true)
local pingBtn = mapFrame.PingBtn[PING_TYPE_PING]
ApplyButtonSkin(pingBtn, BUTTON_CONTENTS.MAP_PING_BTN)
pingBtn:AddAnchor("TOPLEFT", mapWindow, "BOTTOMRIGHT", 15, -100)
mapFrame:InsertHideTarget(pingBtn)
local OnEnter = function(self)
  local msg = string.format([[
%s
%s]], locale.map.pingPosition, locale.map.pingBtn)
  SetTooltip(msg, self)
end
pingBtn:SetHandler("OnEnter", OnEnter)
mapFrame.PingBtn[PING_TYPE_ENEMY] = mapFrame:CreateChildWidget("button", "enemyBtn", 0, true)
local enemyBtn = mapFrame.PingBtn[PING_TYPE_ENEMY]
ApplyButtonSkin(enemyBtn, BUTTON_CONTENTS.MAP_ENEMY_BTN)
enemyBtn:AddAnchor("TOPLEFT", pingBtn, "TOPRIGHT", 2, 0)
mapFrame:InsertHideTarget(enemyBtn)
local OnEnter = function(self)
  local msg = string.format("%s", GetCommonText("ping_enemy"))
  SetTooltip(msg, self)
end
enemyBtn:SetHandler("OnEnter", OnEnter)
mapFrame.PingBtn[PING_TYPE_ATTACK] = mapFrame:CreateChildWidget("button", "attackBtn", 0, true)
local attackBtn = mapFrame.PingBtn[PING_TYPE_ATTACK]
ApplyButtonSkin(attackBtn, BUTTON_CONTENTS.MAP_ATTACK_BTN)
attackBtn:AddAnchor("TOPLEFT", enemyBtn, "TOPRIGHT", 2, 0)
mapFrame:InsertHideTarget(attackBtn)
local OnEnter = function(self)
  local msg = string.format("%s", GetCommonText("ping_attack"))
  SetTooltip(msg, self)
end
attackBtn:SetHandler("OnEnter", OnEnter)
mapFrame.PingBtn[PING_TYPE_LINE] = mapFrame:CreateChildWidget("button", "lineBtn", 0, true)
local lineBtn = mapFrame.PingBtn[PING_TYPE_LINE]
ApplyButtonSkin(lineBtn, BUTTON_CONTENTS.MAP_LINE_BTN)
lineBtn:AddAnchor("TOPLEFT", attackBtn, "TOPRIGHT", 8, 0)
mapFrame:InsertHideTarget(lineBtn)
local OnEnter = function(self)
  local msg = string.format("%s", GetCommonText("ping_line"))
  SetTooltip(msg, self)
end
lineBtn:SetHandler("OnEnter", OnEnter)
mapFrame.PingBtn[PING_TYPE_ERASER] = mapFrame:CreateChildWidget("button", "eraserBtn", 0, true)
local eraserBtn = mapFrame.PingBtn[PING_TYPE_ERASER]
eraserBtn:SetStyle("map_eraser")
eraserBtn:AddAnchor("TOPLEFT", lineBtn, "TOPRIGHT", 8, 0)
mapFrame:InsertHideTarget(eraserBtn)
local OnEnter = function(self)
  local msg = string.format("%s", GetCommonText("ping_del"))
  SetTooltip(msg, self)
end
eraserBtn:SetHandler("OnEnter", OnEnter)
local focusBtn = mapFrame:CreateChildWidget("button", "focusBtn", 0, true)
focusBtn:SetStyle("map_position")
focusBtn:AddAnchor("TOPLEFT", pingBtn, "BOTTOMLEFT", 0, 20)
mapFrame:InsertHideTarget(focusBtn)
local OnEnter = function(self)
  local msg = string.format("%s", locale.map.lookMyPosition)
  SetTooltip(msg, self)
end
focusBtn:SetHandler("OnEnter", OnEnter)
local routeBtn = mapFrame:CreateChildWidget("button", "routeBtn", 0, true)
ApplyButtonSkin(routeBtn, BUTTON_CONTENTS.MAP_ROUTE_BTN)
routeBtn:AddAnchor("LEFT", focusBtn, "RIGHT", 5, 0)
mapFrame:InsertHideTarget(routeBtn)
local OnEnter = function(self)
  local msg = string.format([[
%s
%s]], GetCommonText("map_route_btn"), GetCommonText("map_route_btn_desc"))
  SetTooltip(msg, self)
end
routeBtn:SetHandler("OnEnter", OnEnter)
local changeMapScaleLabel = mapFrame:CreateChildWidget("label", "changeMapScaleLabel", 0, true)
changeMapScaleLabel:SetText(locale.map.changeMapScale)
changeMapScaleLabel:SetExtent(80, FONT_SIZE.LARGE)
changeMapScaleLabel:AddAnchor("TOPLEFT", focusBtn, "BOTTOMLEFT", 10, 10)
changeMapScaleLabel.style:SetFontSize(FONT_SIZE.LARGE)
changeMapScaleLabel.style:SetColorByKey("title")
mapFrame:InsertHideTarget(changeMapScaleLabel)
mapFrame.expandBtn = {}
for i = 1, 3 do
  local expandBtn = mapFrame:CreateChildWidget("button", "expandBtn", i, true)
  ApplyButtonSkin(expandBtn, BUTTON_CONTENTS.MAP_SCALE[i])
  expandBtn:SetExtent(15, 15)
  mapFrame:InsertHideTarget(expandBtn)
  if i == 1 then
    expandBtn:AddAnchor("LEFT", changeMapScaleLabel, "RIGHT", MARGIN.WINDOW_SIDE / 2, 0)
  else
    expandBtn:AddAnchor("LEFT", mapFrame.expandBtn[i - 1], "RIGHT", 5, 0)
  end
  function expandBtn:OnClick()
    SetExpandLevel(i, worldmap.isSameZone)
  end
  expandBtn:SetHandler("OnClick", expandBtn.OnClick)
  mapFrame.expandBtn[i] = expandBtn
end
worldmap:SetTooltipColor(F_COLOR.GetColor("soft_yellow", true), F_COLOR.GetColor("soft_yellow", true))
PEACE_TAX_TEXT_ANCHOR_X = 28
PEACE_TAX_TEXT_BG_ANCHOR_X = 13
function CreateBottomInfoFrame(parent)
  local bottomInfoFrame = parent:CreateChildWidget("emptywidget", "bottomInfoFrame", 0, true)
  bottomInfoFrame:SetExtent(200, 100)
  bottomInfoFrame:AddAnchor("BOTTOMLEFT", parent, "BOTTOMLEFT", 18, -51)
  bottomInfoFrame:EnablePick(false)
  local bg = bottomInfoFrame:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "area_bg", "background")
  bg:SetTextureColor("default")
  bg:SetExtent(500, 200)
  bg:AddAnchor("BOTTOMLEFT", bottomInfoFrame, 0, 17)
  bg:SetVisible(true)
  bottomInfoFrame.bg = bg
  local conflictParent = bottomInfoFrame:CreateChildWidget("emptywidget", "conflictParent", 0, true)
  conflictParent:SetExtent(180, 35)
  conflictParent:EnablePick(false)
  conflictParent:AddAnchor("BOTTOMLEFT", bottomInfoFrame, 13, 0)
  local title = conflictParent:CreateChildWidget("label", "title", 0, true)
  title:SetHeight(FONT_SIZE.XLARGE)
  title:SetAutoResize(true)
  title:AddAnchor("TOPLEFT", conflictParent, 0, 0)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetFont(FONT_PATH.SUB, FONT_SIZE.XLARGE)
  local stateMark = title:CreateDrawable("ui/map/frame_map.dds", "state_mark", "background")
  stateMark:AddAnchor("TOPLEFT", title, "TOPRIGHT", 0, -2)
  stateMark:SetVisible(true)
  conflictParent.stateMark = stateMark
  local remainTime = conflictParent:CreateChildWidget("label", "remainTime", 0, true)
  remainTime:SetHeight(FONT_SIZE.MIDDLE)
  remainTime:SetAutoResize(true)
  remainTime:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 2, 6)
  remainTime.style:SetAlign(ALIGN_LEFT)
  remainTime.style:SetColorByKey("soft_brown")
  local lockRemainTime = conflictParent:CreateChildWidget("label", "lockRemainTime", 0, true)
  lockRemainTime:SetHeight(FONT_SIZE.MIDDLE)
  lockRemainTime:SetAutoResize(true)
  lockRemainTime:AddAnchor("BOTTOMLEFT", title, "TOPLEFT", 2, -4)
  lockRemainTime.style:SetAlign(ALIGN_LEFT)
  lockRemainTime.style:SetColorByKey("soft_brown")
  local lockTitle = conflictParent:CreateChildWidget("label", "lockTitle", 0, true)
  lockTitle:SetHeight(FONT_SIZE.MIDDLE)
  lockTitle:SetAutoResize(true)
  lockTitle:AddAnchor("BOTTOMLEFT", lockRemainTime, "TOPLEFT", 0, -4)
  lockTitle.style:SetAlign(ALIGN_LEFT)
  lockTitle:SetText(GetCommonText("zone_conflict_locked"))
  lockTitle.style:SetColorByKey("soft_brown")
  local towerDefAlarm = conflictParent:CreateChildWidget("emptywidget", "towerDefAlarm", 0, true)
  towerDefAlarm:SetExtent(98, 65)
  towerDefAlarm:AddAnchor("BOTTOMLEFT", conflictParent, "TOPLEFT", -7, -2)
  local alarmBG = towerDefAlarm:CreateDrawable("ui/map/frame_map.dds", "emblem_bg", "background")
  alarmBG:AddAnchor("TOPLEFT", towerDefAlarm, 0, 0)
  alarmBG:AddAnchor("BOTTOMRIGHT", towerDefAlarm, 0, 0)
  alarmBG:SetVisible(true)
  alarmBG:SetTextureColor("default")
  local tooltip = towerDefAlarm:CreateChildWidget("label", "tooltip", 0, true)
  tooltip:AddAnchor("TOPLEFT", towerDefAlarm, "TOPLEFT", 27, 11)
  tooltip:AddAnchor("BOTTOMRIGHT", towerDefAlarm, "BOTTOMRIGHT", -26, -9)
  tooltip.str = ""
  towerDefAlarm.alarmBG = alarmBG
  towerDefAlarm.alarmIcon = nil
  towerDefAlarm.tooltip = tooltip
  function towerDefAlarm:UpdateAlarmInfo(mapIconInfo)
    local isHide = false
    if mapIconInfo == nil then
      isHide = true
    elseif mapIconInfo.mapIconPath == nil or string.len(mapIconInfo.mapIconPath) <= 0 then
      isHide = true
    elseif mapIconInfo.mapIconKey == nil or 0 >= string.len(mapIconInfo.mapIconKey) then
      isHide = true
    end
    if isHide == true then
      self.alarmBG:SetTextureColor("default")
      self.tooltip:ReleaseHandler("OnEnter")
      self:Show(false)
      return
    end
    self.alarmBG:SetTextureColor(mapIconInfo.mapIconKey)
    if self.alarmIcon == nil then
      local icon = self:CreateDrawable(mapIconInfo.mapIconPath, mapIconInfo.mapIconKey, "overlay")
      icon:AddAnchor("TOPLEFT", self, "TOPLEFT", 27, 11)
      icon:AddAnchor("BOTTOMRIGHT", self, "BOTTOMRIGHT", -26, -9)
      self.alarmIcon = icon
    else
      self.alarmIcon:SetTexture(mapIconInfo.mapIconPath)
      self.alarmIcon:SetTextureInfo(mapIconInfo.mapIconKey)
    end
    self.tooltip.str = ""
    if mapIconInfo.mapIconTooltip ~= nil and 0 < string.len(mapIconInfo.mapIconTooltip) then
      self.tooltip.str = mapIconInfo.mapIconTooltip
      local OnEnter = function(self)
        SetTooltip(self.str, self)
      end
      self.tooltip:SetHandler("OnEnter", OnEnter)
    end
    self:Show(true)
  end
  local GAGE_BAR_WIDTH = 157
  local gradeBg = conflictParent:CreateDrawable(TEXTURE_PATH.HUD, "map_icon_state01", "background")
  gradeBg:AddAnchor("LEFT", title, "RIGHT", 3, 0)
  local gradeLabel = conflictParent:CreateChildWidget("label", "gradeLabel", 0, true)
  gradeLabel:SetHeight(FONT_SIZE.SMALL)
  gradeLabel:SetAutoResize(true)
  gradeLabel.style:SetAlign(ALIGN_CENTER)
  gradeLabel.style:SetColorByKey("white")
  gradeLabel:AddAnchor("CENTER", gradeBg, 0, 0)
  function conflictParent:SetGrade(grade)
    if grade == nil or grade == 0 then
      gradeBg:Show(false)
      gradeLabel:Show(false)
      return
    end
    gradeBg:Show(true)
    gradeLabel:Show(true)
    gradeLabel:SetText(tostring(grade))
  end
  local localParent = bottomInfoFrame:CreateChildWidget("emptywidget", "localParent", 0, true)
  localParent:SetExtent(180, 35)
  localParent:EnablePick(false)
  local localBg = bottomInfoFrame:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "resident_bg", "background")
  localBg:SetTextureColor("local")
  localBg:AddAnchor("BOTTOMRIGHT", localParent, 2, 15)
  bottomInfoFrame.localBg = localBg
  local title = localParent:CreateChildWidget("label", "title", 0, true)
  title:SetHeight(FONT_SIZE.XLARGE)
  title:SetAutoResize(true)
  title:AddAnchor("TOPRIGHT", localParent, -2, 0)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetFont(FONT_PATH.SUB, FONT_SIZE.XLARGE)
  local stateIcon = localParent:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "icon_resident", "artwork")
  stateIcon:AddAnchor("RIGHT", title, "LEFT", 0, 2)
  stateIcon:SetSnap(false)
  local LOCAL_GAGE_BAR_WIDTH = 157
  local gageBar = localParent:CreateChildWidget("emptywidget", "gageBar", 0, true)
  gageBar:SetExtent(GAGE_BAR_WIDTH, 25)
  gageBar:AddAnchor("TOPRIGHT", title, "BOTTOMRIGHT", 0, -1)
  gageBar:Show(false)
  local LOCAL_GAGE_STEP_WIDTH = 49
  local LOCAL_GAGE_STEP_HEIGHT = 6
  local gageBg = gageBar:CreateDrawable(TEXTURE_PATH.HUD, "zone_danger_step_bg", "background")
  gageBg:SetExtent(LOCAL_GAGE_STEP_WIDTH * 3, LOCAL_GAGE_STEP_HEIGHT)
  gageBg:AddAnchor("RIGHT", gageBar, 0, 0)
  gageBg:SetVisible(true)
  gageBar.on = {}
  for i = 1, 3 do
    local startPosX = (i - 1) * LOCAL_GAGE_STEP_WIDTH
    local on = gageBar:CreateDrawable(TEXTURE_PATH.HUD, "zone_danger_step_full", "background")
    on:SetTextureColor("green")
    on:SetExtent(LOCAL_GAGE_STEP_WIDTH, LOCAL_GAGE_STEP_HEIGHT)
    on:AddAnchor("RIGHT", gageBar, -startPosX, 0)
    on:SetVisible(false)
    gageBar.on[i] = on
  end
  local peacetax = bottomInfoFrame:CreateChildWidget("label", "peacetax", 0, true)
  peacetax:AddAnchor("TOPLEFT", conflictParent.title, "BOTTOMLEFT", 2, 6)
  peacetax:SetExtent(180, FONT_SIZE.MIDDLE)
  peacetax:SetAutoResize(true)
  peacetax.style:SetAlign(ALIGN_LEFT)
  peacetax.bg = peacetax:CreateDrawable(BUTTON_TEXTURE_PATH.MAP, "money_bg", "background")
  peacetax.bg:AddAnchor("LEFT", peacetax, -PEACE_TAX_TEXT_BG_ANCHOR_X, 0)
  peacetax.bg:Show(false)
  local anchorTarget = peacetax
  local isConvertTaxItemToAAPoint = X2House:IsConvertTaxItemToAAPoint()
  if F_MONEY.currency.houseTax ~= CURRENCY_GOLD or isConvertTaxItemToAAPoint ~= false then
    local peaceTaxAAPoint = peacetax:CreateChildWidget("textbox", "peaceTaxAAPoint", 0, true)
    peaceTaxAAPoint:AddAnchor("LEFT", anchorTarget, "RIGHT", PEACE_TAX_TEXT_ANCHOR_X, 0)
    peaceTaxAAPoint:SetExtent(180, FONT_SIZE.MIDDLE)
    peaceTaxAAPoint.style:SetAlign(ALIGN_LEFT)
    anchorTarget = peaceTaxAAPoint
  end
  local peaceTaxMoney = peacetax:CreateChildWidget("textbox", "peaceTaxMoney", 0, true)
  peaceTaxMoney:AddAnchor("LEFT", anchorTarget, "RIGHT", PEACE_TAX_TEXT_ANCHOR_X, 0)
  peaceTaxMoney:SetExtent(180, FONT_SIZE.MIDDLE)
  peaceTaxMoney.style:SetAlign(ALIGN_LEFT)
end
CreateBottomInfoFrame(mapFrame)
mapFrame:InsertHideTarget(mapFrame.bottomInfoFrame)
local alphaToggleBtn = worldmap:CreateChildWidget("button", "alphaToggleBtn", 0, false)
alphaToggleBtn:AddAnchor("TOPRIGHT", mapFrame.scrollFilterWindow, "TOPLEFT", -20, -10)
alphaToggleBtn:Raise()
alphaToggleBtn:SetStyle("map_alpha")
local OnEnter = function(self)
  SetTooltip(GetUIText(COMMON_TEXT, "map_alpha_mode_button_tooltip"), self)
end
alphaToggleBtn:SetHandler("OnEnter", OnEnter)
local function OnClick(self)
  alphaToggled = not alphaToggled
  if alphaToggled then
    mapFrame:EnablePick(false, true)
    worldmap:EnablePick(true, true)
    worldmap:SetDrawableLayerAlpha(4600877379321698714, "background")
    for i, v in ipairs(hideTargets) do
      if v.Show ~= nil then
        v:Show(false)
      else
        v:SetVisible(false)
      end
    end
    self:SetStyle("map_alpha_select")
  else
    mapFrame:Raise()
    mapFrame:EnablePick(true, true)
    worldmap:SetDrawableLayerAlpha(1, "background")
    for i, v in ipairs(hideTargets) do
      if v.Show ~= nil then
        v:Show(true)
      else
        v:SetVisible(true)
      end
    end
    UpdateConflictZoneInfo()
    self:SetStyle("map_alpha")
  end
end
alphaToggleBtn:SetHandler("OnClick", OnClick)
