local nationMgrView
local HideAllNationWnd = function()
  if friendlyReqWnd then
    friendlyReqWnd:Show(false)
  end
  if hostileReqWnd then
    hostileReqWnd:Show(false)
  end
  if dominionGuideWnd then
    dominionGuideWnd:Show(false)
  end
  if relationHistory then
    relationHistory:Show(false)
  end
  if relationRequest then
    relationRequest:Show(false)
  end
end
function CreateNationFrame(id, parent)
  local frame = SetViewOfNationMgrView(id, parent)
  local prevTab
  function frame.tab:OnTabChangedProc(selected)
    if prevTab ~= nil and frame.tab.window[prevTab].Close ~= nil then
      frame.tab.window[prevTab]:Close()
    end
    frame.tab.window[selected]:Init()
    HideAllNationWnd()
    prevTab = selected
  end
  function parent:OnHide()
    HideAllNationWnd()
    prevTab = nil
    local siegeRaidTeamWnd = frame.tab.window[NATION_TAB.SIEGE_RAID_TEAM]
    if siegeRaidTeamWnd ~= nil then
      siegeRaidTeamWnd:OnHide()
    end
    local siegeInfoWnd = frame.tab.window[NATION_TAB.SIEGE_INFO]
    if siegeInfoWnd ~= nil then
      siegeInfoWnd:OnHide()
    end
  end
  parent:SetHandler("OnHide", parent.OnHide)
  function parent:OnShow()
    self.tab:EnableTab(NATION_TAB.SIEGE_RAID_TEAM, X2Team:IsExistSiegeRaidTeam())
    self.tab:EnableTab(NATION_TAB.SIEGE_INFO, true)
    self.tab:SelectTab(NATION_TAB.RELATION)
  end
  parent:SetHandler("OnShow", parent.OnShow)
  function ShowSiegeScheduleTab()
    if frame:IsVisible() then
      ADDON:ShowContent(UIC_NATION, false)
    else
      ADDON:ShowContent(UIC_NATION, true)
      frame.tab:SelectTab(NATION_TAB.SIEGE_INFO)
    end
  end
  local events = {
    RAID_RECRUIT_LIST = function(data)
      if frame ~= nil and frame.tab ~= nil then
        frame.tab:EnableTab(NATION_TAB.SIEGE_RAID_TEAM, X2Team:IsExistSiegeRaidTeam())
      end
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(frame, events)
  return frame
end
