local FillIndunRound = function(miniScoreboard, totalRound)
  local titleModuleKey = "roundTitle"
  if miniScoreboard:GetModule(titleModuleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, "roundTitle", {type = "round_info"})
  end
  local roundModuleKey = "roundInfo"
  local roundModule = miniScoreboard:GetModule(roundModuleKey)
  if roundModule == nil then
    roundModule = miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, roundModuleKey, {
      type = "round",
      current = 0,
      max = totalRound
    })
  else
    local roundData = roundModule:GetData()
    roundData.max = totalRound
    roundModule:SetData(roundData)
  end
  local timeModuleKey = "remainTime"
  local timeModule = miniScoreboard:GetModule(timeModuleKey)
  if timeModule == nil then
    timeModule = miniScoreboard:CreateModule(MS_MODULE.TIME, timeModuleKey, {type = "left"})
  end
  local function Fill()
    local info = X2Indun:GetRoundInfo()
    if info == nil then
      return
    end
    local curRound = info.currentRound
    local roundData = roundModule:GetData()
    roundData.current = curRound > totalRound and totalRound or curRound
    roundModule:SetData(roundData)
    local timeLimitRound = X2Indun:GetTimeLimitRound()
    local timeData = timeModule:GetData()
    if timeLimitRound then
      miniScoreboard:ActivateModule(timeModuleKey, true)
      function timeData.timeGetter()
        local time = X2Indun:GetRoundLeftTime()
        if time == nil then
          return 0
        end
        return time / 1000
      end
      timeModule:SetData(timeData)
    else
      miniScoreboard:ActivateModule(timeModuleKey, false)
    end
  end
  Fill()
  local events = {
    INDUN_UPDATE_ROUND_INFO = function()
      Fill()
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
local function ShowMiniScoreboard()
  if X2Indun:IsNonRoundUiInstance() then
    return
  end
  if not X2Indun:GetRoundIndunActivation() then
    return
  end
  local miniScoreboard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.INSTANCE)
  if miniScoreboard == nil then
    return
  end
  FillIndunRound(miniScoreboard, X2Indun:GetTotalRound())
  miniScoreboard:Show(true)
end
UIParent:SetEventHandler("INDUN_INITAL_ROUND_INFO", ShowMiniScoreboard)
local FillMiniScoreboard = function(miniScoreboard, gameMode)
  local mode = X2BattleField:GetGameMode()
  if mode == 2 then
    local victoryConditions = X2BattleField:GetProgressVictoryConditionInfo()
    if victoryConditions.remainSoldiers == nil then
      ShowMiniScoreboardFreeForAll(miniScoreboard)
    else
      ShowMiniScoreboardFreeForAllForSurvival(miniScoreboard)
    end
  elseif mode == 5 then
    ShowMiniScoreboardVersusExpedition(miniScoreboard)
  else
    ShowMiniScoreboardVersus(miniScoreboard)
  end
end
local function ShowBattleFieldMiniScoreboard()
  local mode = X2BattleField:GetGameMode()
  if mode == 0 then
    return
  end
  local miniScoreboard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.INSTANCE)
  if miniScoreboard == nil then
    return
  end
  FillMiniScoreboard(miniScoreboard)
  miniScoreboard:Show(true)
end
UIParent:SetEventHandler("INSTANT_GAME_START", ShowBattleFieldMiniScoreboard)
local InstantGameEnd = function()
  local isCreatedMiniScoreBoard = MS_MANAGER:IsCreatedMiniScoreboard(MS_TYPE.INSTANCE)
  if isCreatedMiniScoreBoard then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.INSTANCE)
  end
end
UIParent:SetEventHandler("INSTANT_GAME_END", InstantGameEnd)
UIParent:SetEventHandler("INSTANT_GAME_RETIRE", InstantGameEnd)
local function EnteredWorld()
  if not X2BattleField:IsInGlobalField() and not X2Indun:IsEntranceIndunMatch() then
    local isCreatedMiniScoreBoard = MS_MANAGER:IsCreatedMiniScoreboard(MS_TYPE.INSTANCE)
    if isCreatedMiniScoreBoard then
      MS_MANAGER:HideMiniScoreboard(MS_TYPE.INSTANCE)
    end
    return
  end
  local info = X2BattleField:GetProgressTimeInfo()
  if info ~= nil and info.state == "STARTED" then
    ShowBattleFieldMiniScoreboard()
    return
  end
  MS_MANAGER:HideMiniScoreboard(MS_TYPE.INSTANCE)
end
UIParent:SetEventHandler("LEFT_LOADING", EnteredWorld)
UIParent:SetEventHandler("ENTERED_WORLD", EnteredWorld)
