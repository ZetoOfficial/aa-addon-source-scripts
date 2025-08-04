ROADMAP_OFFSET_X = -10
ROADMAP_OFFSET_Y = 70
optionInfo = nil
function SetRoadmapUpdate()
  if optionInfo == nil then
    optionInfo = X2:GetRoadmapOptionUiData()
    if optionInfo == nil then
      optionInfo = {}
    end
  end
  X2:SetRoadmapOptionUiData(optionInfo)
end
local CreateMapFrame = function()
  local frame = CreateEmptyWindow("roadmapFrame", "UIParent")
  frame:SetExtent(300, 300)
  frame:Show(true)
  frame:EnableUIAnimation()
  frame.sizeIndex = 1
  roadmapWindow = frame:CreateChildWidget("window", "roadmapWindow", 0, true)
  roadmapWindow:SetExtent(300, 300)
  roadmapWindow:AddAnchor("TOPLEFT", frame, "TOPLEFT", 0, 0)
  roadmapWindow:SetUILayer("game")
  roadmapWindow:EnableScroll(true)
  roadmapWindow:EnablePick(false, true)
  frame.roadmapWindow = roadmapWindow
  local background = frame:CreateDrawable(TEXTURE_PATH.HUD, "map_frame", "background")
  background:AddAnchor("TOPLEFT", frame, 0, 0)
  background:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  background:SetVisible(true)
  frame.background = background
  local coordinateLabel
  if baselibLocale.openedSextant then
    coordinateLabel = frame:CreateChildWidget("textbox", "coordinateLabel", 0, true)
    coordinateLabel:SetExtent(180, FONT_SIZE.MIDDLE)
    coordinateLabel:AddAnchor("TOPLEFT", frame, 5, 6)
    coordinateLabel.style:SetAlign(ALIGN_RIGHT)
    coordinateLabel.style:SetShadow(true)
    coordinateLabel:SetAutoResize(true)
    coordinateLabel:SetAutoWordwrap(false)
    coordinateLabel:Show(true)
  end
  frame.coordinateLabel = coordinateLabel
  roadmap = roadmapWindow:CreateChildWidget("roadmap", "roadmap", 0, true)
  roadmap:SetMapSize(300)
  local playerDrawable = roadmap:CreateDrawable("ui/map/icon/player_cursor.dds", "player_cursor", "overlay")
  roadmap:SetPlayerDrawable(playerDrawable)
  roadmap:EnableScroll(true)
  roadmap:EnableDrag(true)
  roadmapWindow.player = playerDrawable
  roadmap:AddAnchor("TOPLEFT", roadmapWindow, "TOPLEFT", 0, 0)
  roadmap:SetExtent(WORLDMAP_VISIBLE_WIDTH, WORLDMAP_VISIBLE_HEIGHT)
  roadmap:SetTooltipColor(F_COLOR.GetColor("soft_yellow", true), F_COLOR.GetColor("soft_yellow", true))
  roadmap:InitMapData()
  roadmapOption = frame:CreateChildWidget("emptywidget", "roadmapOption", 0, true)
  roadmapOption:SetHeight(26)
  roadmapOption:AddAnchor("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
  roadmapOption:AddAnchor("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
  local optionBackground = roadmapOption:CreateDrawable(TEXTURE_PATH.HUD, "map_option_bg", "background")
  optionBackground:AddAnchor("TOPLEFT", roadmapOption, 0, 0)
  optionBackground:AddAnchor("BOTTOMRIGHT", roadmapOption, 0, 0)
  optionBackground:SetVisible(true)
  roadmapOption.optionBackground = optionBackground
  local resizeBtn = roadmapOption:CreateChildWidget("button", "resizeBtn", 0, true)
  resizeBtn:AddAnchor("BOTTOMLEFT", roadmapOption, "BOTTOMLEFT", 0, 0)
  resizeBtn:SetStyle("minimap_resize")
  frame.resizeBtn = resizeBtn
  local playerCenterBtn = roadmapOption:CreateChildWidget("button", "playerCenterBtn", 0, true)
  playerCenterBtn:AddAnchor("LEFT", roadmapOption, 21, 2)
  playerCenterBtn:SetStyle("minimap_playercenter")
  frame.playerCenterBtn = playerCenterBtn
  local subOptionBtn = roadmapOption:CreateChildWidget("button", "subOptionBtn", 0, true)
  subOptionBtn:AddAnchor("LEFT", playerCenterBtn, "RIGHT", 8, 0)
  subOptionBtn:SetStyle("minimap_suboption")
  frame.subOptionBtn = subOptionBtn
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local function CreateRoadMapOptionWindow(id, parent)
    local optWnd = CreateSubOptionWindow(id, parent)
    optWnd:Show(false)
    optWnd:SetExtent(100, 100)
    optWnd:AddAnchor("TOP", parent, "BOTTOM", 0, 3)
    local ableChecks = {}
    local initData = {
      textData = {
        text = locale.clock.visibleRodemap,
        color = "check_button_light"
      }
    }
    initData.textData.text = locale.clock.visibleRoadmapIcon
    local chkNpcShow = CreateCheckButton("checkButtonNpcShow", optWnd, initData)
    chkNpcShow:AddAnchor("TOPLEFT", optWnd, sideMargin - 5, sideMargin)
    chkNpcShow:SetChecked(false)
    optWnd.chkNpcShow = chkNpcShow
    table.insert(ableChecks, chkNpcShow)
    initData.textData.text = GetCommonText("show_my_sextant")
    local chkSextantShow = CreateCheckButton("checkButtonSextantShow ", optWnd, initData)
    chkSextantShow:AddAnchor("TOPLEFT", chkNpcShow, "BOTTOMLEFT", 0, sideMargin / 4615063718147915776)
    chkSextantShow:SetChecked(false)
    optWnd.chkSextantShow = chkSextantShow
    local nextChk = chkSextantShow
    if baselibLocale.openedSextant then
      chkSextantShow:Show(true)
      table.insert(ableChecks, chkSextantShow)
    else
      chkSextantShow:Show(false)
      nextChk = chkNpcShow
    end
    local _, height = F_LAYOUT.GetExtentWidgets(chkNpcShow, nextChk)
    local width = 0
    for i = 1, #ableChecks do
      local textWidth = ableChecks[i].textButton:GetWidth()
      if width < textWidth then
        width = textWidth
      end
    end
    width = width + ableChecks[1]:GetWidth() + MARGIN.WINDOW_SIDE * 4609434218613702656
    optWnd:SetExtent(width, height + MARGIN.WINDOW_SIDE * 4609434218613702656)
    return optWnd
  end
  subOptionBtn.wnd = CreateRoadMapOptionWindow("subOptionBtnWindow", frame)
  local pingBtn = roadmapOption:CreateChildWidget("button", "pingBtn", 0, true)
  pingBtn:AddAnchor("LEFT", subOptionBtn, "RIGHT", 8, 0)
  pingBtn:SetStyle("minimap_ping")
  frame.pingBtn = pingBtn
  local CreateRoadMapDrawWindow = function(id, parent)
    local drawWnd = CreateSubOptionWindow(id, parent)
    drawWnd:Show(false)
    drawWnd:SetExtent(220, 40)
    drawWnd:AddAnchor("TOPRIGHT", parent, "BOTTOMRIGHT", 0, 6)
    drawWnd.btn = {}
    local pingBtn = drawWnd:CreateChildWidget("button", "pingBtn", 0, true)
    ApplyButtonSkin(pingBtn, BUTTON_CONTENTS.MAP_PING_BTN)
    pingBtn:AddAnchor("TOPLEFT", drawWnd, 5, 5)
    drawWnd.btn[PING_TYPE_PING] = pingBtn
    local OnEnter = function(self)
      SetTooltip(GetCommonText("roadmap_ping_position"), self)
    end
    pingBtn:SetHandler("OnEnter", OnEnter)
    local enemyBtn = drawWnd:CreateChildWidget("button", "enemyBtn", 0, true)
    ApplyButtonSkin(enemyBtn, BUTTON_CONTENTS.MAP_ENEMY_BTN)
    enemyBtn:AddAnchor("TOPLEFT", pingBtn, "TOPRIGHT", 2, 0)
    drawWnd.btn[PING_TYPE_ENEMY] = enemyBtn
    local OnEnter = function(self)
      local msg = string.format("%s", GetCommonText("roadmap_ping_enemy"))
      SetTooltip(msg, self)
    end
    enemyBtn:SetHandler("OnEnter", OnEnter)
    local attackBtn = drawWnd:CreateChildWidget("button", "attackBtn", 0, true)
    ApplyButtonSkin(attackBtn, BUTTON_CONTENTS.MAP_ATTACK_BTN)
    attackBtn:AddAnchor("TOPLEFT", enemyBtn, "TOPRIGHT", 2, 0)
    drawWnd.btn[PING_TYPE_ATTACK] = attackBtn
    local OnEnter = function(self)
      local msg = string.format("%s", GetCommonText("roadmap_ping_attack"))
      SetTooltip(msg, self)
    end
    attackBtn:SetHandler("OnEnter", OnEnter)
    local lineBtn = drawWnd:CreateChildWidget("button", "lineBtn", 0, true)
    ApplyButtonSkin(lineBtn, BUTTON_CONTENTS.MAP_LINE_BTN)
    lineBtn:AddAnchor("TOPLEFT", attackBtn, "TOPRIGHT", 8, 0)
    drawWnd.btn[PING_TYPE_LINE] = lineBtn
    local OnEnter = function(self)
      SetTooltip(GetCommonText("roadmap_ping_line"), self)
    end
    lineBtn:SetHandler("OnEnter", OnEnter)
    local eraserBtn = drawWnd:CreateChildWidget("button", "eraserBtn", 0, true)
    eraserBtn:SetStyle("map_eraser")
    eraserBtn:AddAnchor("TOPLEFT", lineBtn, "TOPRIGHT", 8, 0)
    drawWnd.btn[PING_TYPE_ERASER] = eraserBtn
    local OnEnter = function(self)
      SetTooltip(GetCommonText("roadmap_ping_del"), self)
    end
    eraserBtn:SetHandler("OnEnter", OnEnter)
    return drawWnd
  end
  pingBtn.wnd = CreateRoadMapDrawWindow("RoadmapPingWindow", frame)
  local zoomInBtn = roadmapOption:CreateChildWidget("button", "zoomInBtn", 0, true)
  zoomInBtn:AddAnchor("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, -2)
  zoomInBtn:SetStyle("minimap_zoomin")
  frame.zoomInBtn = zoomInBtn
  local slider = CreateSlider("slider", roadmapOption)
  slider.controlType = "sliderbar"
  slider:AddAnchor("RIGHT", zoomInBtn, "LEFT", -2, -1)
  slider:SetExtent(54, 5)
  slider:SetMinThumbLength(12)
  slider:SetOrientation(1)
  slider:SetMinMaxValues(0, 3)
  slider:SetInitialValue(0, false)
  slider:SetInset(2)
  slider.bg:SetVisible(false)
  ApplyButtonSkin(slider.thumb, BUTTON_HUD.MAP_ZOOMINOUT_SLIDER)
  local sliderBackground = roadmapOption:CreateDrawable(TEXTURE_PATH.HUD, "map_scale_bar", "background")
  sliderBackground:SetTextureColor("default")
  sliderBackground:SetHeight(5)
  sliderBackground:AddAnchor("LEFT", slider, 3, 2)
  sliderBackground:AddAnchor("RIGHT", slider, -3, 2)
  local zoomOutBtn = roadmapOption:CreateChildWidget("button", "zoomOutBtn", 0, true)
  zoomOutBtn:AddAnchor("RIGHT", slider, "LEFT", -2, 3)
  zoomOutBtn:SetStyle("minimap_zoomout")
  frame.zoomOutBtn = zoomOutBtn
  frame.slider = slider
  roadmapOption:Show(false)
  local OnEnter = function(self)
    roadmapOption:Show(true)
  end
  frame:SetHandler("OnEnter", OnEnter)
  local OnLeave = function(self)
    roadmapOption:Show(false)
  end
  frame:SetHandler("OnLeave", OnLeave)
  return frame
end
local CreateMapOnFrame = function()
  local frame = CreateEmptyWindow("roadmapOnFrame", "UIParent")
  frame:SetExtent(40, 40)
  local onBtn = frame:CreateChildWidget("button", "onBtn", 0, true)
  onBtn:AddAnchor("TOPRIGHT", frame, 1, 1)
  onBtn:SetStyle("minimap_on")
  frame.onBtn = onBtn
  frame:Show(false)
  return frame
end
local CreateMapOffFrame = function()
  local frame = CreateEmptyWindow("roadmapOffFrame", "UIParent")
  local offBtn = frame:CreateChildWidget("button", "offBtn", 0, true)
  offBtn:AddAnchor("TOPRIGHT", frame, 1, 1)
  offBtn:SetStyle("minimap_off")
  frame.offBtn = offBtn
  frame:AddAnchor("TOPRIGHT", roadmapFrame, "TOPLEFT", -2, 0)
  frame:Show(true)
  return frame
end
roadmapFrame = CreateMapFrame()
roadmapOnFrame = CreateMapOnFrame()
roadmapOffFrame = CreateMapOffFrame()
SetMapFrame(roadmapFrame, roadmapOnFrame)
function GetRoadmapFrame()
  return roadmapFrame
end
