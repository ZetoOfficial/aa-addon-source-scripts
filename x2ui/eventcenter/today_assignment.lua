function CreateATodayWnd(parent)
  parent.isTodayAssignmentWnd = true
  local assignDesc = CreateTodayAssignDescWnd("assignDesc", parent, TADT_TODAY)
  assignDesc:AddAnchor("TOPLEFT", parent, 0, 8)
  local rewardWnd = CreateEventCenterAdditionalRewardWnd("rewardWnd", assignDesc, 3)
  rewardWnd:AddAnchor("BOTTOMLEFT", assignDesc, 0, 0)
  local rewardTitle = rewardWnd:CreateChildWidget("label", "rewardTitle", 0, true)
  rewardTitle:SetAutoResize(true)
  rewardTitle:SetHeight(FONT_SIZE.MIDDLE)
  rewardTitle.style:SetColorByKey("default")
  rewardTitle:SetText(GetCommonText("today_assignment_goal_title"))
  rewardTitle:AddAnchor("BOTTOMLEFT", rewardWnd, "TOPLEFT", 5, -5)
  local assignList = CreateCommonTodayAssignmentListWnd("assignList", parent, assignDesc, TADT_TODAY)
  local function UpdateBottomFunc(todayType)
    local updateInfo = {
      changeStr = "",
      completeStr = "",
      changeBtnState = false,
      autoAcceptBtnState = false
    }
    local resetCount, maxCount = X2Achievement:GetTodayAssignmentResetCount(todayType)
    local count = 0
    for index = 1, X2Achievement:GetTodayAssignmentCount(todayType) do
      local info = X2Achievement:GetTodayAssignmentInfo(todayType, index)
      if info.status == A_TODAY_STATUS.PROGRESS then
        count = count + 1
      end
    end
    updateInfo.changeStr = GetCommonText("today_assignment_reset_count", tostring(resetCount), tostring(maxCount))
    local done, total = X2Achievement:GetTodayAssignmentStatus()
    updateInfo.completeStr = GetCommonText("complete_today_quest", tostring(done), tostring(total))
    updateInfo.changeBtnState = resetCount < maxCount and count > 0 and true or false
    updateInfo.autoAcceptBtnState = X2Achievement:IsPossibleTodayAssignmentAllAccept(todayType)
    assignList:UpdateBottomInfo(updateInfo)
  end
  assignList.listWnd:RegistBottomUpdateFunc(UpdateBottomFunc)
  local function ChangeButtonFunc(todayType)
    if parent.changeObjectWnd == nil then
      parent.changeObjectWnd = CreateChangeObjectWnd("changeObjectWnd_Today", parent, todayType)
      function parent.changeObjectWnd:OnDeleted()
        parent.changeObjectWnd = nil
      end
      parent.changeObjectWnd:SetDeletedHandler(parent.changeObjectWnd.OnDeleted)
    end
    parent.changeObjectWnd:Show(true)
  end
  assignList.listWnd:RegistButtonSetFunc(ChangeButtonFunc, nil)
  local OnEnterChangeButton = function(self)
    if self:IsEnabled() then
      return
    end
    SetTooltip(GetUIText(TOOLTIP_TEXT, "today_assignment_reset_limit"), self)
  end
  assignList.listWnd:RegisterButtonTooltipFunc("change", OnEnterChangeButton)
  function assignDesc:Update()
    local goalInfo = X2Achievement:GetTodayAssignmentGoal()
    if goalInfo == nil or #goalInfo == 0 then
      rewardWnd:Show(false)
      return
    end
    local rewardInfo = {}
    for i = 1, #goalInfo do
      rewardInfo[i] = X2Item:GetItemInfoByType(goalInfo[i].itemType)
      rewardInfo[i].dayCount = goalInfo[i].goal
      rewardInfo[i].itemCount = goalInfo[i].itemCount
    end
    rewardWnd:SetRewardInfos(rewardInfo)
    local done, total = X2Achievement:GetTodayAssignmentStatus()
    rewardWnd:CheckTodayAssignmentRewardState(done, total)
    rewardWnd:Show(true)
  end
  assignList:Update()
  assignDesc:Update()
  function parent:ToggleWithQuest(qType)
    assignList:ToggleWithQuest(qType, TADT_TODAY)
  end
  function parent:Update()
    if parent:IsVisible() then
      assignDesc:Update()
      assignList:Update()
    end
  end
  function parent:OnTabChangedProc()
    parent:Update()
  end
  local todayAssignmentEvents = {
    UPDATE_TODAY_ASSIGNMENT = function()
      parent:Update()
    end,
    LEVEL_CHANGED = function(_, stringId)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      parent:Update()
    end,
    QUEST_CONTEXT_UPDATED = function(qType, status)
      if X2Quest:IsTodayQuest(qType) == true and status == "updated" then
        parent:Update()
      end
    end,
    ADDED_ITEM = function()
      parent:Update()
    end,
    REMOVED_ITEM = function()
      parent:Update()
    end,
    UPDATE_TODAY_ASSIGNMENT_RESET_COUNT = function(count)
      assignList.listWnd:Update()
    end
  }
  parent:SetHandler("OnEvent", function(this, event, ...)
    todayAssignmentEvents[event](...)
  end)
  RegistUIEvent(parent, todayAssignmentEvents)
end
