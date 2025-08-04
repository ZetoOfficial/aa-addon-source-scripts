local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local makeScore = {
  simple = function(scoreData)
    local str
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      str = F_TEXT.SetColonFormat(locale.ranking.curRecord, scoreData.v1)
    else
      local position = GetUIText(COMMON_TEXT, "ranking_position", scoreData.ranking > 0 and tostring(scoreData.ranking) or "--")
      local score = F_TEXT.SetSlashFormat(0 < X2Util:StrNumericComp(tostring(scoreData.v1), "0") and scoreData.v1 or "--", position)
      str = F_TEXT.SetColonFormat(locale.ranking.record, score)
    end
    return str
  end,
  detail = function(scoreData)
    local scoreStr = string.format("%d (%d + %d)", scoreData.v1, scoreData.v2, scoreData.v1 - scoreData.v2)
    local str
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      str = F_TEXT.SetColonFormat(locale.ranking.curRecord, scoreStr)
    else
      local position = GetUIText(COMMON_TEXT, "ranking_position", scoreData.ranking > 0 and tostring(scoreData.ranking) or "--")
      local myScore = scoreData.v1 > 0 and scoreStr or "--"
      local score = F_TEXT.SetSlashFormat(myScore, position)
      str = F_TEXT.SetColonFormat(locale.ranking.record, score)
    end
    return str
  end,
  heirRank = function(scoreData)
    local str = scoreData.expBonusPercent > 0 and GetUIText(COMMON_TEXT, "exp_take_rate_increase", string.format("%d", scoreData.expBonusPercent)) or GetUIText(COMMON_TEXT, "exp_take_rate_no_increase")
    return str
  end,
  centimeter = function(scoreData)
    local scoreStr = rankLocale:GetStringBySpace(string.format("%.2f", scoreData.v1 / 1000), GetUIText(COMMON_TEXT, "centimeter"))
    local str
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      str = F_TEXT.SetColonFormat(locale.ranking.curRecord, scoreStr)
    else
      local position = GetUIText(COMMON_TEXT, "ranking_position", scoreData.ranking > 0 and tostring(scoreData.ranking) or "--")
      local score = F_TEXT.SetSlashFormat(scoreData.v1 > 0 and scoreStr or "--", position)
      str = F_TEXT.SetColonFormat(locale.ranking.record, score)
    end
    return str
  end,
  kilogram = function(scoreData)
    local scoreStr = rankLocale:GetStringBySpace(string.format("%.2f", scoreData.v1 / 1000), GetUIText(COMMON_TEXT, "kilogram"))
    local str
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      str = F_TEXT.SetColonFormat(locale.ranking.curRecord, scoreStr)
    else
      local position = GetUIText(COMMON_TEXT, "ranking_position", scoreData.ranking > 0 and tostring(scoreData.ranking) or "--")
      local score = F_TEXT.SetSlashFormat(scoreData.v1 > 0 and scoreStr or "--", position)
      str = F_TEXT.SetColonFormat(locale.ranking.record, score)
    end
    return str
  end
}
local makeTooltip = {
  default = function(scoreData)
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      local str = GetUIText(COMMON_TEXT, "ranking_tip_gear_score_mine", scoreData.ranking > 0 and tostring(scoreData.ranking) or GetUIText(COMMON_TEXT, "no_ranking"))
      return str
    end
  end,
  heirRank = function(scoreData)
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      return GetUIText(COMMON_TEXT, "ranking_tip_heir_level_exp_no_increase")
    end
  end,
  fishLength = function(scoreData)
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      return GetUIText(COMMON_TEXT, "rank_record_tooltip_fish_length")
    end
  end,
  fishWeight = function(scoreData)
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      return GetUIText(COMMON_TEXT, "rank_record_tooltip_fish_weight")
    end
  end,
  goodsValue = function(scoreData)
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      return GetUIText(COMMON_TEXT, "rank_record_tooltip_goods_value")
    end
  end
}
local function MakeScoreFromKind(rankKind, scoreData)
  local score = ""
  local tooltip
  if rankKind == RK_CHARACTER_GEAR_SCORE then
    score = makeScore.detail(scoreData)
    tooltip = makeTooltip.default(scoreData)
  elseif rankKind == RK_ITEM_SCORE then
    score = makeScore.detail(scoreData)
    tooltip = makeTooltip.default(scoreData)
  elseif rankKind == RK_HEIR_LEVEL then
    score = makeScore.heirRank(scoreData)
    tooltip = makeTooltip.heirRank(scoreData)
  elseif rankKind == RK_INSTANCE_RATING then
    score = makeScore.simple(scoreData)
    tooltip = makeTooltip.default(scoreData)
  elseif rankKind == RK_FISHING_TOP then
    score = makeScore.centimeter(scoreData)
    tooltip = makeTooltip.fishLength(scoreData)
  elseif rankKind == RK_FISHING_SUM then
    score = makeScore.kilogram(scoreData)
    tooltip = makeTooltip.fishWeight(scoreData)
  elseif rankKind == RK_GOODS_VALUE then
    score = makeScore.simple(scoreData)
    tooltip = makeTooltip.goodsValue(scoreData)
  elseif rankKind == RK_ZONE_SCORE_SUM_BY_QUEST_COMPLETE then
    score = makeScore.simple(scoreData)
    tooltip = makeTooltip.default(scoreData)
  elseif rankKind == RK_GAME_POINTS then
    score = makeScore.simple(scoreData)
    tooltip = makeTooltip.default(scoreData)
  end
  return score, tooltip
end
local function SetViewOfUpperFrame(id, parent)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, false)
  frame:SetExtent(760, 40)
  local bg = CreateContentBackground(frame, "TYPE5", "brown")
  bg:AddAnchor("TOPLEFT", frame, -sideMargin * 4609434218613702656, -4)
  bg:AddAnchor("BOTTOMRIGHT", frame, sideMargin * 4609434218613702656, 4)
  local period = W_ETC.CreatePeriodWidget("period", frame)
  period:AddAnchor("LEFT", frame, sideMargin / 2, 0)
  local rewardButton = frame:CreateChildWidget("button", "rewardButton", 0, false)
  rewardButton:SetText(locale.ranking.reward)
  rewardButton:AddAnchor("RIGHT", frame, 0, 0)
  rewardButton:SetStyle("text_default")
  local refreshButton = frame:CreateChildWidget("button", "refreshButton", 0, false)
  refreshButton:AddAnchor("RIGHT", rewardButton, "LEFT", -5, 0)
  ApplyButtonSkin(refreshButton, BUTTON_BASIC.RESET)
  local myCurRecord = frame:CreateChildWidget("label", "myCurRecord", 0, false)
  myCurRecord:SetAutoResize(true)
  myCurRecord:SetHeight(FONT_SIZE.LARGE)
  myCurRecord.style:SetFontSize(FONT_SIZE.LARGE)
  myCurRecord:AddAnchor("RIGHT", refreshButton, "LEFT", -5, 0)
  myCurRecord.style:SetColorByKey("blue")
  local function OnEnterMyRecord(self)
    SetTooltip(myCurRecord.tooltip or nil, self)
  end
  myCurRecord:SetHandler("OnEnter", OnEnterMyRecord)
  frame.period = period
  frame.rewardButton = rewardButton
  frame.refreshButton = refreshButton
  frame.myRecord = myCurRecord
  return frame
end
function CreateUpperFrame(id, parent)
  local frame = SetViewOfUpperFrame(id, parent)
  local function RewardButtonLeftClickFunc(self)
    local rewardWindow = GetRankRewardWindow()
    if rewardWindow == nil then
      return
    end
    rewardWindow:RemoveAllAnchors()
    rewardWindow:AddAnchor("TOPRIGHT", self, "BOTTOMRIGHT", 0, sideMargin / 2)
    rewardWindow:Raise()
    rewardWindow:ApplyAutoHeightByStack()
    rewardWindow:Show(not rewardWindow:IsVisible())
  end
  ButtonOnClickHandler(frame.rewardButton, RewardButtonLeftClickFunc)
  local function ReAnchorUpperFrame(rankType, isPreSeason)
    local divisions = X2Rank:GetRankRewardDivisions(rankType)
    local hasReward = divisions ~= nil and #divisions > 0
    frame.refreshButton:Show(not isPreSeason)
    frame.rewardButton:Show(not isPreSeason and hasReward)
    if isPreSeason then
      frame.myRecord:RemoveAllAnchors()
      frame.myRecord:AddAnchor("RIGHT", frame, -5, 0)
    else
      frame.myRecord:RemoveAllAnchors()
      frame.myRecord:AddAnchor("RIGHT", frame.refreshButton, "LEFT", -5, 0)
      if hasReward then
        frame.refreshButton:RemoveAllAnchors()
        frame.refreshButton:AddAnchor("RIGHT", frame.rewardButton, "LEFT", -5, 0)
      else
        frame.refreshButton:RemoveAllAnchors()
        frame.refreshButton:AddAnchor("RIGHT", frame, -5, 0)
      end
    end
  end
  local function SetPeriod(rankType, isPreSeason)
    local seasonInfo = X2Rank:GetRankSeasonInformation(rankType, isPreSeason)
    local periodStr
    local inProgress = true
    if seasonInfo == nil or seasonInfo.isAlways == true then
      periodStr = F_TEXT.SetColonFormat(locale.common.period, GetUIText(COMMON_TEXT, "always_in_progress"))
    else
      local startFilter = rankLocale.timeFilter.periodStart
      local endFilter = rankLocale.timeFilter.periodEnd
      periodStr = F_TEXT.SetColonFormat(locale.common.period, locale.common.from_to(locale.time.GetDateToDateFormat(seasonInfo.periodStart, startFilter), locale.time.GetDateToDateFormat(seasonInfo.periodEnd, endFilter)))
      inProgress = seasonInfo.inProgress
    end
    frame.period:SetPeriod(periodStr, inProgress, true)
  end
  local SetReward = function(rankType, isPreSeason)
    local divisions = X2Rank:GetRankRewardDivisions(rankType)
    local hasReward = divisions ~= nil and #divisions > 0
    if not hasReward or isPreSeason then
      return
    end
    GetRankRewardWindow():SetReward(rankType)
  end
  local function SetScore(rankType, divisionId, isPreSeason)
    local rankKind = X2Rank:GetRankKind(rankType)
    local scoreData = X2Rank:GetPersonalData(rankType, divisionId, isPreSeason)
    local scoreStr, tooltipStr = MakeScoreFromKind(rankKind, scoreData)
    frame.myRecord:SetText(scoreStr)
    frame.myRecord.tooltip = tooltipStr
  end
  function frame:SetRankType(rankType, divisionId)
    local isPreSeason = IsDataMode(constants.RANK_DATA_MODE_PRESEASON)
    ReAnchorUpperFrame(rankType, isPreSeason)
    SetPeriod(rankType, isPreSeason)
    SetReward(rankType, isPreSeason)
    SetScore(rankType, divisionId, isPreSeason)
  end
  return frame
end
