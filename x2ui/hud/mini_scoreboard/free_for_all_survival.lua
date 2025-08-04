function ShowMiniScoreboardFreeForAllForSurvival(miniScoreboard)
  miniScoreboard:CreateModule(MS_MODULE.TITLE, "conditionTitle", {
    type = "victory_condition"
  })
  local remainPlayer = miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, "remainPlayer", {
    title = GetUIText(COMMON_TEXT, "remain_player")
  })
  local timeModule = miniScoreboard:CreateModule(MS_MODULE.TIME, "remainTime", {type = "end"})
  miniScoreboard:CreateModule(MS_MODULE.TITLE, "progressInfo", {
    type = "progress_info"
  })
  local safeAreaPhase = miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, "safeAreaPhase", {
    title = GetUIText(BATTLE_FIELD_TEXT, "safe_area_phase")
  })
  local nextPhaseRemainTime = miniScoreboard:CreateModule(MS_MODULE.TIME, "nextPhaseRemainTime", {
    title = GetUIText(BATTLE_FIELD_TEXT, "safe_area_remain_time")
  })
  local ruleRows = {}
  local scoreColumnInfo = X2BattleField:GetScoreColumnInfo(true)
  if scoreColumnInfo ~= nil and scoreColumnInfo.showMyRecord and scoreColumnInfo.columns ~= nil then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, "myRecord", {type = "my_record"})
    for idx = 1, #scoreColumnInfo.columns do
      local row
      local key = scoreColumnInfo.columns[idx]
      if key == "retireTime" then
        row = miniScoreboard:CreateModule(MS_MODULE.TIME, key, {
          title = GetInstanceRankRuleName(key),
          format = "minute_second"
        })
      else
        row = miniScoreboard:CreateModule(MS_MODULE.VALUE, key, {
          title = GetInstanceRankRuleName(key)
        })
      end
      table.insert(ruleRows, row)
    end
  end
  local function Reset()
    remainPlayer:InitValue()
    timeModule:InitValue()
    safeAreaPhase:InitValue()
    nextPhaseRemainTime:InitValue()
    for i, v in ipairs(ruleRows) do
      v:InitValue()
    end
  end
  Reset()
  local function FillVictoryConditions()
    local conditions = X2BattleField:GetProgressVictoryConditionInfo()
    local timeInfo = X2BattleField:GetProgressTimeInfo()
    if conditions == nil or timeInfo == nil then
      return
    end
    if conditions.remainSoldiers ~= nil then
      local rpData = remainPlayer:GetData()
      rpData.current = conditions.remainSoldiers.remain
      rpData.max = conditions.remainSoldiers.count
      remainPlayer:SetData(rpData)
    end
  end
  FillVictoryConditions()
  local function FillProgressInfos()
    local timeInfo = X2BattleField:GetProgressTimeInfo()
    if timeInfo == nil then
      return
    end
    local timeData = timeModule:GetData()
    timeData.time = tonumber(timeInfo.remainTime)
    timeModule:SetData(timeData)
    if timeInfo.safeAreaPhaseInfos ~= nil then
      local sapData = safeAreaPhase:GetData()
      sapData.current = timeInfo.safeAreaPhaseInfos.currentPhase
      sapData.max = timeInfo.safeAreaPhaseInfos.count
      safeAreaPhase:SetData(sapData)
    end
    local nprtData = nextPhaseRemainTime:GetData()
    nprtData.time = timeInfo.safeAreaRemainTime
    nextPhaseRemainTime:SetData(nprtData)
  end
  FillProgressInfos()
  local function FillMyRecords()
    local info = X2BattleField:GetProgressScoreInfo(true)
    for i, v in ipairs(ruleRows) do
      local key = v:GetKey()
      local value = info[key]
      if value ~= nil then
        local data = v:GetData()
        if key == "retireTime" then
          data.time = value
        else
          data.value = value
        end
        v:SetData(data)
      end
    end
  end
  local events = {
    UPDATE_INSTANT_GAME_SCORES = function()
      FillMyRecords()
      FillVictoryConditions()
    end,
    UPDATE_INSTANT_GAME_TIME = function()
      FillProgressInfos()
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
