function ShowMiniScoreboardVersusExpedition(miniScoreboard)
  miniScoreboard:CreateModule(MS_MODULE.TITLE, "conditionTitle", {
    type = "progress_info"
  })
  local firstCorpsModule = miniScoreboard:CreateModule(MS_MODULE.NAME_CACHE, "firstCorps")
  local secondCorpsModule = miniScoreboard:CreateModule(MS_MODULE.NAME_CACHE, "seondCorps")
  local timeModule = miniScoreboard:CreateModule(MS_MODULE.TIME, "remainTime", {type = "left"})
  local function Reset()
    timeModule:InitValue()
    local info = X2BattleField:GetProgressEntireInfo(true)
    if info == nil then
      firstCorpsModule:InitValue()
      secondCorpsModule:InitValue()
    else
      local target = {firstCorpsModule, secondCorpsModule}
      for i, v in ipairs(info.corpsInfo) do
        local target = target[i]
        if target ~= nil then
          local data = target:GetData()
          data.title = v.name
          data.nameCacheQueryId = v.nameCacheQueryId
          data.highlight = v.myCorpsNo
          target:SetData(data)
        end
      end
    end
  end
  Reset()
  local function FillInstantTimeInfo()
    local timeInfo = X2BattleField:GetProgressTimeInfo()
    if timeInfo == nil then
      return
    end
    local timeData = timeModule:GetData()
    timeData.time = tonumber(timeInfo.remainTime)
    timeModule:SetData(timeData)
  end
  FillInstantTimeInfo()
  local function FillInstantScoreInfo()
    local victoryInfo = X2BattleField:GetProgressVictoryConditionInfo()
    local scoreTable = X2BattleField:GetProgressScoreInfo(true)
    if victoryInfo == nil or scoreTable == nil then
      return
    end
    local target = {firstCorpsModule, secondCorpsModule}
    for i, v in ipairs(scoreTable.scoreInfo) do
      local target = target[i]
      if target ~= nil then
        local data = target:GetData()
        if victoryInfo.victoryDefault == 2 then
          data.value = v.roundWinCount
        elseif victoryInfo.victoryDefault == 11 then
          data.value = v.score
        else
          data.value = v.killScore
        end
        target:SetData(data)
      end
    end
  end
  FillInstantScoreInfo()
  local events = {
    UPDATE_INSTANT_GAME_TIME = function()
      FillInstantTimeInfo()
    end,
    UPDATE_INSTANT_GAME_SCORES = function()
      FillInstantScoreInfo()
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
