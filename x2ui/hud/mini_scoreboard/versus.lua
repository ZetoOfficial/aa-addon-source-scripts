function ShowMiniScoreboardVersus(miniScoreboard)
  local info = X2BattleField:GetProgressEntireInfo(true)
  if info.playRoundCount > 1 then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, "roundTitle", {type = "round_info"})
    do
      local roundModule = miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, "roundInfo", {type = "round"})
      function miniScoreboard:FillRoundInfo(timeInfo)
        local roundData = roundModule:GetData()
        roundData.current = tonumber(timeInfo.curPlayRoundCount)
        roundData.max = tonumber(timeInfo.playRoundCount)
        roundModule:SetData(roundData)
      end
    end
  end
  miniScoreboard:CreateModule(MS_MODULE.TITLE, "conditionTitle", {
    type = "victory_condition"
  })
  if info.targetNpcInfo then
    do
      local key = "targetNpcInfo"
      local targetNpcInfoModules = {}
      for i, v in ipairs(info.targetNpcInfo) do
        local module = miniScoreboard:CreateModule(MS_MODULE.HP_BAR_B, string.format("%s_%d", key, i))
        local data = module:GetData()
        data.enable = false
        data.title = v.name
        module:SetData(data)
        targetNpcInfoModules[v.type] = module
      end
      miniScoreboard:CreateModule(MS_MODULE.LINE, "line")
      function miniScoreboard:FillTargeNpcInfo(npcInfo)
        if npcInfo == nil then
          return
        end
        for i, v in ipairs(npcInfo) do
          local target = targetNpcInfoModules[v.npcType]
          if target ~= nil then
            local data = target:GetData()
            local enable = v.cur ~= nil
            data.statusBarInfo = {
              current = enable and v.cur or 0,
              max = enable and v.max or 0
            }
            data.enable = enable
            target:SetData(data)
          end
        end
      end
    end
  end
  local corpsInfoModules = {}
  local corpsKey = "corps"
  for i, v in ipairs(info.corpsInfo) do
    local module = miniScoreboard:CreateModule(MS_MODULE.VALUE, string.format("%s_%d", corpsKey, i))
    local data = module:GetData()
    data.title = v.name
    data.highlight = v.myCorpsNo
    module:SetData(data)
    table.insert(corpsInfoModules, module)
    function miniScoreboard:FillScoreInfo(victoryInfo, scoreInfo, battleFieldType)
      for i, v in ipairs(scoreInfo) do
        local target = corpsInfoModules[i]
        if target ~= nil then
          local data = target:GetData()
          if battleFieldType == 9000001 or battleFieldType == 9000002 then
            data.value = v.score
          elseif scoreInfo.victoryDefault == 2 then
            data.value = v.roundWinCount
          elseif scoreInfo.victoryDefault == 11 then
            data.value = v.score
          else
            data.value = v.killScore
          end
          target:SetData(data)
        end
      end
    end
  end
  local scoreModules = {}
  local scoreColumnInfo = X2BattleField:GetScoreColumnInfo(true)
  if scoreColumnInfo ~= nil and scoreColumnInfo.columns ~= nil and #scoreColumnInfo.columns > 0 then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, "myRecord", {type = "my_record"})
    for idx = 1, #scoreColumnInfo.columns do
      local key = scoreColumnInfo.columns[idx]
      local module = miniScoreboard:CreateModule(MS_MODULE.VALUE, key, {
        title = GetInstanceRankRuleName(key),
        value = 0
      })
      scoreModules[key] = module
    end
    function miniScoreboard:FillMyScoreInfo(scoreInfo)
      for k, v in pairs(scoreInfo) do
        local target = scoreModules[k]
        if target ~= nil then
          local data = target:GetData()
          data.value = v
          target:SetData(data)
        end
      end
    end
  end
  miniScoreboard:CreateModule(MS_MODULE.TITLE, "timeInfoTitle", {type = "time_info"})
  local timeModule = miniScoreboard:CreateModule(MS_MODULE.TIME, "remainTime", {type = "left"})
  local function FillInstantTimeInfo()
    local timeInfo = X2BattleField:GetProgressTimeInfo()
    if timeInfo == nil then
      return
    end
    if miniScoreboard.FillRoundInfo ~= nil then
      miniScoreboard:FillRoundInfo(timeInfo)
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
    miniScoreboard:FillScoreInfo(victoryInfo, scoreTable.scoreInfo)
    if miniScoreboard.FillMyScoreInfo ~= nil then
      miniScoreboard:FillMyScoreInfo(scoreTable)
    end
  end
  FillInstantScoreInfo()
  local events = {
    UPDATE_INSTANT_GAME_TIME = function()
      FillInstantTimeInfo()
    end,
    UPDATE_INSTANT_GAME_SCORES = function()
      FillInstantScoreInfo()
    end,
    UPDATE_INSTANT_GAME_TARGET_NPC_INFO = function()
      local info = X2BattleField:GetProgressTargetNpcInfo()
      if info == nil then
        return
      end
      if miniScoreboard.FillTargeNpcInfo ~= nil then
        miniScoreboard:FillTargeNpcInfo(info)
      end
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
