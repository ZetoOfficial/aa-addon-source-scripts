function CreateFamilyAssignmentTab(tabWindow)
  local assignDesc = CreateTodayAssignDescWnd("assignDesc", tabWindow, TADT_FAMILY)
  assignDesc:AddAnchor("TOPLEFT", tabWindow, 0, 8)
  local assignList = CreateCommonTodayAssignmentListWnd("assignList", tabWindow, assignDesc, TADT_FAMILY)
  local function UpdateBottomFunc(todayType)
    local updateInfo = {autoAcceptBtnState = false}
    updateInfo.autoAcceptBtnState = X2Achievement:IsPossibleTodayAssignmentAllAccept(todayType)
    assignList:UpdateBottomInfo(updateInfo)
  end
  assignList.listWnd:RegistBottomUpdateFunc(UpdateBottomFunc)
  function tabWindow:ToggleWithQuest(qType)
    assignList:ToggleWithQuest(qType, TADT_FAMILY)
  end
  function tabWindow:Update(force)
    if force == true or tabWindow:IsVisible() == true then
      assignList:Update()
    end
  end
  function tabWindow:RefreshTab()
    tabWindow:Update(true)
  end
  local todayAssignmentEvents = {
    UPDATE_TODAY_ASSIGNMENT = function()
      tabWindow:Update(false)
    end,
    LEVEL_CHANGED = function(_, stringId)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      tabWindow:Update(false)
    end,
    QUEST_CONTEXT_UPDATED = function(qType, status)
      if X2Achievement:IsTodayAssignmentQuest(TADT_FAMILY, qType) == true and status == "updated" then
        tabWindow:Update(false)
      end
    end,
    ADDED_ITEM = function()
      tabWindow:Update(false)
    end,
    REMOVED_ITEM = function()
      tabWindow:Update(false)
    end
  }
  tabWindow:SetHandler("OnEvent", function(this, event, ...)
    todayAssignmentEvents[event](...)
  end)
  RegistUIEvent(tabWindow, todayAssignmentEvents)
end
