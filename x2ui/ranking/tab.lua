local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
function CreateRankTab(parent, tabCode, idx)
  local widget = SetViewOfRankTab(parent, tabCode, idx)
  if widget.rankCombo ~= nil then
    function widget.rankCombo:SelectedProc(idx)
      for i = 1, #widget.rankInfos do
        widget.snapshotFrames[i]:Show(false)
      end
      local rankType = widget.rankInfos[idx].rankType
      widget.snapshotFrames[idx]:Init(rankType)
      widget.snapshotFrames[idx]:Show(true)
      widget.snapshotFrames[idx].worldCombo:Select(1)
    end
    widget.rankCombo:Select(1)
  else
    local rankType = widget.rankInfos[1].rankType
    widget.snapshotFrames[1]:Init(rankType)
    widget.snapshotFrames[1]:Show(true)
    widget.snapshotFrames[1].worldCombo:Select(1)
  end
  local function OnRefreshButtonClick(self)
    widget:ActivateRank()
    DisableForSeconds(self, 1)
  end
  ButtonOnClickHandler(widget.upperFrame.refreshButton, OnRefreshButtonClick)
  for i = 1, #widget.snapshotFrames do
    local eachFrame = widget.snapshotFrames[i]
    if eachFrame.worldCombo ~= nil then
      function eachFrame.worldCombo:SelectedProc(idx)
        widget:ActivateRank()
      end
    end
  end
  local function FillMetaInfo(rankType, divisionId)
    local isPreSeason = IsDataMode(constants.RANK_DATA_MODE_PRESEASON)
    local metaInfo = X2Rank:GetMetaInfo(rankType, divisionId, isPreSeason)
    widget.guideTip:SetText(GetUIText(COMMON_TEXT, "ranking_information", metaInfo.rankName))
    widget.guideIcon.tooltip = GetUIText(COMMON_TEXT, metaInfo.guideDesc)
    local str = ""
    if metaInfo.snapTime ~= nil then
      str = F_TEXT.SetColonFormat(GetUIText(RANKING_TEXT, "standard"), locale.time.GetDateToDateFormat(metaInfo.snapTime, DEFAULT_FORMAT_FILTER))
      if metaInfo.snapTerm ~= nil then
        local timeTable = {
          year = 0,
          month = 0,
          day = 0,
          hour = metaInfo.snapTerm.hour,
          minute = 0,
          second = 0
        }
        local termStr = locale.time.GetRemainDateToDateFormat(timeTable, DEFAULT_FORMAT_FILTER)
        str = string.format("%s(%s)", str, locale.ranking.updateTip(termStr))
      end
    end
    widget.snapshotTime:SetText(str)
  end
  function widget:HasRankKinds(kinds)
    for i = 1, #self.rankInfos do
      for j = 1, #kinds do
        if self.rankInfos[i].rankKind == kinds[j] then
          return true
        end
      end
    end
    return false
  end
  function widget:GetCurrentRankInfo()
    local idx = self.rankCombo and self.rankCombo:GetSelectedIndex() or nil
    local curSnap = self.snapshotFrames[idx or 1]
    local rankInfo = {
      rankIndex = idx,
      rankType = self.rankInfos[idx or 1].rankType,
      divisionId = curSnap:GetCurrentDivision(),
      snapshotFrame = curSnap
    }
    return rankInfo
  end
  function widget:ActivateRank()
    DisableForSeconds(self.upperFrame.refreshButton, 1)
    self:LoadRankData(true, true)
    local info = self:GetCurrentRankInfo()
    local rankType = info.rankType
    local divisionId = info.divisionId
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      X2Rank:RequestPersonalData(rankType, divisionId)
      X2Rank:RequestSnapshot(rankType, divisionId)
    else
      X2Rank:RequestRewardSnapshot(rankType, divisionId)
    end
  end
  function widget:LoadRankData(loadUpper, loadSnapshot)
    HideRankRewardWindow()
    local info = self:GetCurrentRankInfo()
    local rankType = info.rankType
    local divisionId = info.divisionId
    local curSnapshotFrame = info.snapshotFrame
    if loadUpper ~= false then
      self.upperFrame:SetRankType(rankType, divisionId)
    end
    if loadSnapshot ~= false then
      curSnapshotFrame:FillData(rankType)
      FillMetaInfo(rankType, divisionId)
    end
    parent.seasonButton:Enable(X2Rank:HasRankReward(rankType, divisionId))
  end
  function widget:GetRankTabHeight()
    local _, height = F_LAYOUT.GetExtentWidgets(self.upperFrame, self.guideIcon)
    return height + 40
  end
  function widget:Lock(lock)
    local info = self:GetCurrentRankInfo()
    local curSnapshotFrame = info.snapshotFrame
    if self.rankCombo ~= nil then
      self.rankCombo:SetEnable(not lock)
    end
    if curSnapshotFrame.worldCombo ~= nil then
      curSnapshotFrame.worldCombo:SetEnable(not lock)
    end
  end
  return widget
end
