local expandLevel = 1
local anchorX, anchorY
local EXPAND_RATIO_ROADMAP = {
  4603579539098121011,
  4605380978949069210,
  1,
  4608083138725491507
}
local function SetExpandMapAnchor(x, y)
  local frameWidth, frameHeight = roadmapWindow:GetExtent()
  local mapWidth, mapHeight = roadmap:GetExtent()
  x = math.min(math.max(x, 0), mapWidth - frameWidth)
  y = math.min(math.max(y, 0), mapHeight - frameHeight)
  roadmapWindow:ChangeChildAnchorByScrollValue("horz", x)
  roadmapWindow:ChangeChildAnchorByScrollValue("vert", y)
  anchorX = x
  anchorY = y
end
function SetPlayerToCenterForRoadMap()
  local frameWidth, frameHeight = roadmapWindow:GetExtent()
  local mapWidth, mapHeight = roadmap:GetExtent()
  local pX, pY = roadmap:GetPlayerViewPos()
  if pX < 0 or mapWidth < pX or pY < 0 or mapHeight < pY then
    pX = (mapWidth - frameWidth) / 2
    pY = (mapHeight - frameHeight) / 2
  else
    if pX < frameWidth / 2 then
      pX = 0
    elseif pX > mapWidth - frameWidth / 2 then
      pX = mapWidth - frameWidth
    else
      pX = pX - frameWidth / 2
    end
    if pY < frameHeight / 2 then
      pY = 0
    elseif pY > mapHeight - frameHeight / 2 then
      pY = mapHeight - frameHeight
    else
      pY = pY - frameHeight / 2
    end
  end
  SetExpandMapAnchor(pX, pY)
end
function SetExpandLevelForRoadMap(value)
  expandLevel = value
  roadmap:SetExtent(WORLDMAP_VISIBLE_WIDTH * EXPAND_RATIO_ROADMAP[expandLevel], WORLDMAP_VISIBLE_HEIGHT * EXPAND_RATIO_ROADMAP[expandLevel])
  roadmap:SetExpandRatio(EXPAND_RATIO_ROADMAP[expandLevel])
  SetPlayerToCenterForRoadMap()
end
function GetExpandLevelForRoadMap()
  return expandLevel
end
local onMove = false
local lastX, lastY
function roadmapWindow:OnUpdate()
  local curX, curY = X2Input:GetMousePos()
  anchorX = anchorX + lastX - curX
  anchorY = anchorY + lastY - curY
  SetExpandMapAnchor(anchorX, anchorY)
  lastX = curX
  lastY = curY
end
local function StartMoving()
  onMove = true
  lastX, lastY = X2Input:GetMousePos()
  roadmapWindow:SetHandler("OnUpdate", roadmapWindow.OnUpdate)
end
local function StopMoving()
  onMove = false
  roadmapWindow:ReleaseHandler("OnUpdate")
end
local function OnDragStart()
  if not WORLDMAP_PING_CLICKED then
    StartMoving()
  end
  return true
end
roadmapWindow.roadmap:SetHandler("OnDragStart", OnDragStart)
local function OnDragStop()
  if not WORLDMAP_PING_CLICKED then
    StopMoving()
  end
  return true
end
roadmapWindow.roadmap:SetHandler("OnDragStop", OnDragStop)
function roadmapWindow:OnLeave()
  if onMove then
    StopMoving()
  end
end
roadmapWindow:SetHandler("OnLeave", roadmapWindow.OnLeave)
