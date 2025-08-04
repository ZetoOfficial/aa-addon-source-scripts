function roadmap:OnEnter()
  roadmap:ResetCursor(false)
end
roadmap:SetHandler("OnEnter", roadmap.OnEnter)
function roadmap:OnLeave()
  roadmap:ResetCursor(true)
end
roadmap:SetHandler("OnLeave", roadmap.OnLeave)
function roadmap:Resize(size)
  if size == nil then
    return
  end
  local length = 300
  if size == 1 then
    length = 300
  elseif size == 2 then
    length = 260
  elseif size == 3 then
    length = 220
  end
  roadmapFrame:SetExtent(length, length)
  roadmapWindow:SetExtent(length, length)
  roadmap:SetMapSize(length)
  SetPlayerToCenterForRoadMap()
end
function roadmap:GetBaseSize()
  local roadmapWidth = WORLDMAP_VISIBLE_WIDTH
  local roadmapHeight = WORLDMAP_VISIBLE_HEIGHT
  return roadmapWidth, roadmapHeight
end
local roadmapSliderOnSliderChanged = function()
  local value = math.floor(roadmapFrame.slider:GetValue())
  local min, max = roadmapFrame.slider:GetMinMaxValues()
  if value > max or value < min then
    return
  end
  SetExpandLevelForRoadMap(value + 1)
end
local tooltipController = roadmap:GetTooltipController()
function roadmapFrame.resizeBtn:OnClick()
  roadmapFrame.sizeIndex = 1 + roadmapFrame.sizeIndex % 3
  roadmap:Resize(roadmapFrame.sizeIndex)
end
roadmapFrame.resizeBtn:SetHandler("OnClick", roadmapFrame.resizeBtn.OnClick)
function roadmapOffFrame.offBtn:OnClick()
  roadmapFrame:Show(false)
  roadmapFrame:Lower()
  roadmapOffFrame:Show(false)
  roadmapOffFrame:Lower()
  roadmapOnFrame:Show(true)
  roadmapOnFrame:Lower()
  if roadmap:MapWidgetShown() then
    X2:SetRoadMapUiData(false)
  end
  if X2Player:GetFeatureSet().squad then
    squadMiniViewAnchoerChange(false)
  end
  RunIndicatorStackRule()
end
roadmapOffFrame.offBtn:SetHandler("OnClick", roadmapOffFrame.offBtn.OnClick)
function roadmapOnFrame.onBtn:OnClick()
  roadmapFrame:Show(true)
  roadmapFrame:Lower()
  roadmapOffFrame:Show(true)
  roadmapOffFrame:Lower()
  roadmapOnFrame:Show(false)
  roadmapOnFrame:Lower()
  X2:SetRoadMapUiData(true)
  if X2Player:GetFeatureSet().squad then
    squadMiniViewAnchoerChange(true)
  end
  RunIndicatorStackRule()
end
roadmapOnFrame.onBtn:SetHandler("OnClick", roadmapOnFrame.onBtn.OnClick)
function RoadmapStatusUpdate()
  if not roadmap:MapWidgetShown() then
    roadmapOffFrame.offBtn:OnClick()
    roadmapOnFrame.onBtn:Enable(false)
  else
    roadmapOnFrame.onBtn:Enable(true)
    if X2:GetRoadMapUiData() then
      roadmapOnFrame.onBtn:OnClick()
    else
      roadmapOffFrame.offBtn:OnClick()
    end
  end
end
local roadMapEvents = {
  TOGGLE_ROADMAP = function()
    roadmapFrame.resizeBtn:OnClick()
    RunIndicatorStackRule()
  end,
  SHOW_ROADMAP_TOOLTIP = function(tooltipInfo, tooltipCount)
    ShowMapTooltip(tooltipInfo, tooltipCount, tooltipController, M_TOOLTIP_OFFSET_X, M_TOOLTIP_OFFSET_Y, M_TOOLTIP_OFFSET_REVERSE_X, M_TOOLTIP_OFFSET_REVERSE_Y)
  end,
  HIDE_ROADMAP_TOOLTIP = function(text)
    HideMapTooltip()
  end,
  UPDATE_ZONE_INFO = function()
    roadmap:UpdateZoneInfo()
    RoadmapStatusUpdate()
    SetPlayerToCenterForRoadMap()
  end,
  UPDATE_NPC_INFO = function()
    roadmap:UpdateNpcInfo()
  end,
  UPDATE_DOODAD_INFO = function()
    roadmap:UpdateDoodadInfo(true)
  end,
  UPDATE_GIVEN_QUEST_STATIC_INFO = function()
    roadmap:UpdateGivenQuestStaticInfo()
  end,
  UPDATE_HOUSING_INFO = function()
    roadmap:UpdateHousingInfo()
  end,
  UPDATE_SHIP_TELESCOPE_INFO = function()
    roadmap:UpdateShipTelescopeInfo()
  end,
  UPDATE_TRANSFER_TELESCOPE_INFO = function()
    roadmap:UpdateTransferTelescopeInfo()
  end,
  UPDATE_BOSS_TELESCOPE_INFO = function()
    roadmap:UpdateBossTelescopeInfo()
  end,
  UPDATE_CARRYING_BACKPACK_SLAVE_INFO = function()
    roadmap:UpdateCarryingBackpackSlaveInfo()
  end,
  UPDATE_FISH_SCHOOL_INFO = function()
    roadmap:UpdateFishSchoolInfo()
  end,
  UPDATE_CORPSE_INFO = function()
    roadmap:UpdateCorpseInfo()
  end,
  UPDATE_MY_SLAVE_POS_INFO = function()
    roadmap:UpdateMySlaveInfo()
  end,
  CLEAR_NPC_INFO = function()
    roadmap:ClearNpcInfo()
  end,
  CLEAR_DOODAD_INFO = function()
    roadmap:ClearDoodadInfo()
  end,
  CLEAR_GIVEN_QUEST_STATIC_INFO = function()
    roadmap:ClearGivenQuestStaticInfo()
  end,
  CLEAR_HOUSING_INFO = function()
    roadmap:ClearHousingInfo()
  end,
  CLEAR_SHIP_TELESCOPE_INFO = function()
    roadmap:ClearShipTelescopeInfo()
  end,
  CLEAR_TRANSFER_TELESCOPE_INFO = function()
    roadmap:ClearTransferTelescopeInfo()
  end,
  CLEAR_BOSS_TELESCOPE_INFO = function()
    roadmap:ClearBossTelescopeInfo()
  end,
  CLEAR_CARRYING_BACKPACK_SLAVE_INFO = function()
    roadmap:ClearCarryingBackpackSlaveInfo()
  end,
  CLEAR_FISH_SCHOOL_INFO = function()
    roadmap:ClearFishSchoolInfo()
  end,
  CLEAR_CORPSE_INFO = function()
    roadmap:ClearCorpseInfo()
  end,
  CLEAR_MY_SLAVE_POS_INFO = function()
    roadmap:ClearMySlaveInfo()
  end,
  UPDATE_PING_INFO = function()
    roadmap:UpdatePingInfo()
    EnablePingBtn()
  end,
  ADD_GIVEN_QUEST_INFO = function(arg1, arg2)
    roadmap:AddGivenQuestInfo(arg1, arg2)
  end,
  REMOVE_GIVEN_QUEST_INFO = function(arg1, arg2)
    roadmap:RemoveGivenQuestInfo(arg1, arg2)
  end,
  UPDATE_COMPLETED_QUEST_INFO = function()
    roadmap:UpdateCompletedQuestInfo()
  end,
  CLEAR_COMPLETED_QUEST_INFO = function()
    roadmap:ClearCompletedQuestInfo()
  end,
  ADD_NOTIFY_QUEST_INFO = function(arg)
    roadmap:AddNotifyQuestInfo(arg)
  end,
  REMOVE_NOTIFY_QUEST_INFO = function(arg)
    roadmap:RemoveNotifyQuestInfo(arg)
  end,
  CLEAR_NOTIFY_QUEST_INFO = function()
    roadmap:ClearNotifyQuestInfo()
  end,
  UPDATE_DOMINION_INFO = function()
    roadmap:UpdateDominionInfo()
  end,
  UI_RELOADED = function()
    roadmap:ReloadAllInfo()
    roadmapSliderOnSliderChanged()
    RoadmapStatusUpdate()
    SetPlayerToCenterForRoadMap()
  end,
  LEFT_LOADING = function()
    roadmap:ReloadAllInfo()
    roadmapSliderOnSliderChanged()
    RoadmapStatusUpdate()
    SetPlayerToCenterForRoadMap()
  end,
  ENTERED_WORLD = function()
    roadmap:ReloadAllInfo()
    roadmapSliderOnSliderChanged()
    RoadmapStatusUpdate()
  end,
  ENTERED_LOADING = function()
    roadmap:ClearAllInfo()
  end,
  UPDATE_ROADMAP_ANCHOR = function(file)
    UpdateRoadmapAnchor(file)
  end,
  SET_ROADMAP_PICKABLE = function(pick)
    roadmapWindow:EnablePick(pick, true)
  end,
  UPDATE_TELESCOPE_AREA = function()
    roadmap:UpdateTelescopeArea()
  end,
  UPDATE_TRANSFER_TELESCOPE_AREA = function()
    roadmap:UpdateTransferTelescopeArea()
  end,
  UPDATE_BOSS_TELESCOPE_AREA = function()
    roadmap:UpdateBossTelescopeArea()
  end,
  UPDATE_FISH_SCHOOL_AREA = function()
    roadmap:UpdateFishSchoolArea()
  end,
  REMOVE_SHIP_TELESCOPE_INFO = function(arg)
    roadmap:RemoveShipTelescopeInfo(arg)
  end,
  REMOVE_TRANSFER_TELESCOPE_INFO = function(arg)
    roadmap:RemoveTransferTelescopeInfo(arg)
  end,
  REMOVE_BOSS_TELESCOPE_INFO = function(arg)
    roadmap:RemoveBossTelescopeInfo(arg)
  end,
  REMOVE_CARRYING_BACKPACK_SLAVE_INFO = function(arg)
    roadmap:RemoveCarryingBackpackSlaveInfo(arg)
  end,
  REMOVE_FISH_SCHOOL_INFO = function(arg)
    roadmap:RemoveFishSchoolInfo(arg)
  end,
  UPDATE_MONITOR_NPC = function()
    roadmap:UpdateMonitorNpcInfo()
  end,
  UPDATE_FACTION_REZ_DISTRICT = function()
    roadmap:UpdateFactionRezDistrictInfo()
  end
}
roadmap:SetHandler("OnEvent", function(this, event, ...)
  roadMapEvents[event](...)
end)
RegistUIEvent(roadmap, roadMapEvents)
function roadmapFrame.playerCenterBtn:OnClick()
  SetPlayerToCenterForRoadMap()
end
roadmapFrame.playerCenterBtn:SetHandler("OnClick", roadmapFrame.playerCenterBtn.OnClick)
function roadmapFrame.subOptionBtn:RoadmapOptionSetHandler()
  function self:OnClick()
    local show = not self.wnd:IsVisible()
    self.wnd:Show(show)
    if show then
      ToggleOptionFrame(false)
    end
  end
  self:SetHandler("OnClick", self.OnClick)
  local chkNpcShow = self.wnd.chkNpcShow
  local function OnNpcShowCheckChanged()
    local checked = chkNpcShow:GetChecked()
    roadmap:SetRoadMapNpc(checked)
    optionInfo.npcShow = checked
    SetRoadmapUpdate()
  end
  chkNpcShow:SetHandler("OnCheckChanged", OnNpcShowCheckChanged)
  local chkSextantShow = self.wnd.chkSextantShow
  local function OnSextantShowCheckChanged()
    if roadmapFrame.coordinateLabel == nil then
      return
    end
    local checked = chkSextantShow:GetChecked()
    roadmapFrame.sextantWindowToggle = checked
    roadmapFrame.coordinateLabel:Show(checked)
    optionInfo.sextantShow = checked
    SetRoadmapUpdate()
  end
  chkSextantShow:SetHandler("OnCheckChanged", OnSextantShowCheckChanged)
  local function OnEnterSextantShowCheck()
    SetTooltip(GetCommonText("tooltip_invalid_sextant_zone"), chkSextantShow)
  end
  chkSextantShow:SetHandler("OnEnter", OnEnterSextantShowCheck)
end
roadmapFrame.subOptionBtn:RoadmapOptionSetHandler()
function roadmapFrame.pingBtn:RoadmapPingSetHandler()
  parentWnd = self:GetParent()
  function self:OnClick()
    local show = not self.wnd:IsVisible()
    self.wnd:Show(show)
    if show then
      ToggleOptionFrame(false)
    end
  end
  self:SetHandler("OnClick", self.OnClick)
  function self.wnd:OnHide()
    ResetPingBtn()
  end
  self.wnd:SetHandler("OnHide", self.wnd.OnHide)
  local pintBtn = self.wnd.btn[PING_TYPE_PING]
  function pintBtn:OnClick()
    if M_EXPAND_CLICKED then
      SetExpansion(false, true)
    end
    DrawBtnClick(PING_TYPE_PING)
  end
  pintBtn:SetHandler("OnClick", pintBtn.OnClick)
  local enemyBtn = self.wnd.btn[PING_TYPE_ENEMY]
  function enemyBtn:OnClick()
    DrawBtnClick(PING_TYPE_ENEMY)
  end
  enemyBtn:SetHandler("OnClick", enemyBtn.OnClick)
  local attackBtn = self.wnd.btn[PING_TYPE_ATTACK]
  function attackBtn:OnClick()
    DrawBtnClick(PING_TYPE_ATTACK)
  end
  attackBtn:SetHandler("OnClick", attackBtn.OnClick)
  local lineBtn = self.wnd.btn[PING_TYPE_LINE]
  function lineBtn:OnClick()
    DrawBtnClick(PING_TYPE_LINE)
  end
  lineBtn:SetHandler("OnClick", lineBtn.OnClick)
  local eraserBtn = self.wnd.btn[PING_TYPE_ERASER]
  function eraserBtn:OnClick()
    RemovePingAll()
  end
  eraserBtn:SetHandler("OnClick", eraserBtn.OnClick)
end
roadmapFrame.pingBtn:RoadmapPingSetHandler()
local pingEvents = {
  SET_PING_MODE = function(arg)
    DrawBtnClick(PING_TYPE_PING, arg)
  end,
  SET_EFFECT_ICON_VISIBLE = function(isShow, arg)
    if arg == nil or arg.effect == nil then
      return
    end
    arg.effect:SetStartEffect(isShow)
  end,
  REMOVE_PING = function()
    RemovePingAll()
  end
}
roadmapFrame.pingBtn:SetHandler("OnEvent", function(this, event, ...)
  pingEvents[event](...)
end)
RegistUIEvent(roadmapFrame.pingBtn, pingEvents)
function roadmapFrame.zoomInBtn:OnClick()
  local value = roadmapFrame.slider:GetValue()
  local _, max = roadmapFrame.slider:GetMinMaxValues()
  if value >= max then
    return
  end
  roadmapFrame.slider:SetValue(math.floor(value) + 1, true)
end
roadmapFrame.zoomInBtn:SetHandler("OnClick", roadmapFrame.zoomInBtn.OnClick)
function roadmapFrame.zoomOutBtn:OnClick()
  local value = roadmapFrame.slider:GetValue()
  local min, _ = roadmapFrame.slider:GetMinMaxValues()
  if value <= min then
    return
  end
  roadmapFrame.slider:SetValue(math.floor(value) - 1, true)
end
roadmapFrame.zoomOutBtn:SetHandler("OnClick", roadmapFrame.zoomOutBtn.OnClick)
roadmapFrame.slider:SetHandler("OnSliderChanged", roadmapSliderOnSliderChanged)
function roadmap:OnWheelUp(arg)
  local seleted = roadmapFrame.slider:GetValue()
  local _, max = roadmapFrame.slider:GetMinMaxValues()
  if seleted >= max then
    return
  end
  roadmapFrame.slider:SetValue(math.floor(seleted) + 1, true)
end
roadmap:SetHandler("OnWheelUp", roadmap.OnWheelUp)
function roadmap:OnWheelDown(arg)
  local seleted = roadmapFrame.slider:GetValue()
  local min, _ = roadmapFrame.slider:GetMinMaxValues()
  if seleted <= min then
    return
  end
  roadmapFrame.slider:SetValue(math.floor(seleted) - 1, true)
end
roadmap:SetHandler("OnWheelDown", roadmap.OnWheelDown)
function roadmap:OnUpdate(arg)
  local pX, pY = roadmap:GetPlayerViewPos()
  if roadmap:IsPingMode() == false and pX ~= roadmap.lastPosX and pY ~= roadmap.lastPosY then
    SetPlayerToCenterForRoadMap()
  end
  roadmap.lastPosX = pX
  roadmap.lastPosY = pY
end
roadmap:SetHandler("OnUpdate", roadmap.OnUpdate)
if roadmapFrame.coordinateLabel ~= nil then
  function roadmapFrame:OnUpdate(dt)
    if roadmapFrame.coordinateLabel ~= nil then
      local isShow = false
      if worldmap ~= nil then
        local sextantInfo = worldmap:GetPlayerSextants()
        if sextantInfo ~= nil and roadmapFrame.sextantWindowToggle == true then
          local colorStr1 = F_COLOR.GetColor("world_map_longitude_2", true)
          local colorStr2 = F_COLOR.GetColor("white", true)
          local longStr = locale.map.makeLongitudeStr(sextantInfo, colorStr1, colorStr2)
          local latStr = locale.map.makeLatitudeStr(sextantInfo, colorStr1, colorStr2)
          self.coordinateLabel:SetText(string.format("%s  %s", longStr, latStr))
          isShow = true
        end
      end
      roadmapFrame.coordinateLabel:Show(isShow)
    end
  end
  roadmapFrame:SetHandler("OnUpdate", roadmapFrame.OnUpdate)
  function roadmapFrame.coordinateLabel:OnEnter()
    SetTooltip(GetCommonText("tooltip_my_sextant"), self)
  end
  roadmapFrame.coordinateLabel:SetHandler("OnEnter", roadmapFrame.coordinateLabel.OnEnter)
end
