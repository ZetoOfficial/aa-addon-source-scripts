local familyWnd, reservedOpenTabIdx
function CreateFamilyFrame(id, parent)
  familyWnd = SetViewOfFamilyFrame(id, parent)
  familyWnd:Show(false)
  local function TabButtonRefresh(idx)
    local isFamily = X2Family:IsFamily()
    for i = 1, FAMILY_TAB.MEMBER do
      familyWnd.tab:EnableTab(i, isFamily)
    end
    local tabIndex = reservedOpenTabIdx and reservedOpenTabIdx or familyWnd.tab:GetSelectedTab()
    if isFamily then
      familyWnd.tab:SelectTab(familyWnd.tab:GetSelectedTab())
    else
      familyWnd.tab:SelectTab(FAMILY_TAB.INTRODUCE)
    end
  end
  local function Refresh()
    TabButtonRefresh()
    local tabWnds = familyWnd.tab.window
    tabWnds[FAMILY_TAB.INFO]:Refresh()
    tabWnds[FAMILY_TAB.MEMBER]:Refresh()
  end
  function parent:OnShow()
    TabButtonRefresh(idx)
    reservedOpenTabIdx = nil
  end
  parent:SetHandler("OnShow", parent.OnShow)
  function familyWnd.tab:OnTabChangedProc(selected)
    if selected == FAMILY_TAB.HAPPY_LIFE then
      X2Family:UpdateTodayAssignment()
    end
  end
  local events = {
    FAMILY_INFO_REFRESH = function()
      Refresh()
      X2Family:UpdateTodayAssignment()
    end
  }
  familyWnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(familyWnd, events)
end
function ToggleFamilyAssignmentWithQuest(qType)
  if X2Player:GetFeatureSet().blockFamilyContents == true then
    return
  end
  reservedOpenTabIdx = FAMILY_TAB.HAPPY_LIFE
  ToggleFamilyWindow(true)
  familyWnd.tab:SelectTab(FAMILY_TAB.HAPPY_LIFE)
  familyWnd.tab.window[FAMILY_TAB.HAPPY_LIFE]:ToggleWithQuest(qType)
end
