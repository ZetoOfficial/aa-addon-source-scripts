local MakeZoneScoreBoard = function(miniScoreboard, states)
  local contents = {}
  local GetScoreKey = function(key)
    return string.format("score[%d]", key)
  end
  local GetLevelKey = function(key)
    return string.format("level[%d]", key)
  end
  local GetContentKey = function(key)
    return string.format("content[%d]", key)
  end
  local function Fill(kind, curLevel, curScore, maxScore)
    local levelModule = miniScoreboard:GetModule(GetLevelKey(kind))
    if levelModule ~= nil then
      local levelData = levelModule:GetData()
      if levelData.max ~= nil then
        levelData.current = curLevel
      else
        levelData.value = curLevel
      end
      levelModule:SetData(levelData)
    end
    local scoreModule = miniScoreboard:GetModule(GetScoreKey(kind))
    if scoreModule ~= nil then
      local scoreData = scoreModule:GetData()
      if scoreData.max ~= nil then
        scoreData.current = curScore
        scoreData.max = maxScore
      else
        scoreData.value = curScore
      end
      scoreModule:SetData(scoreData)
    end
  end
  local function InitModule()
    local infos = X2Player:GetZoneScoreContents()
    for cIndex, cInfo in ipairs(infos) do
      contents[cInfo.type] = {}
      miniScoreboard:CreateModule(MS_MODULE.TITLE, GetContentKey(cInfo.type), {
        title = cInfo.name
      })
      for kIndex, kInfo in ipairs(cInfo) do
        contents[cInfo.type][kIndex] = kInfo.type
        local data = X2Player:GetZoneScore(kInfo.type)
        if kInfo.levelName ~= nil then
          if kInfo.maxLevel ~= nil then
            miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, GetLevelKey(kInfo.type), {
              title = kInfo.levelName,
              current = data.curLevel,
              max = kInfo.maxLevel
            })
          else
            miniScoreboard:CreateModule(MS_MODULE.VALUE, GetLevelKey(kInfo.type), {
              title = kInfo.levelName,
              value = data.curLevel
            })
          end
        end
        if kInfo.iconPath ~= nil then
          if kInfo.maxScore ~= nil then
            miniScoreboard:CreateModule(MS_MODULE.ICON_SLASH_COUNT, GetScoreKey(kInfo.type), {
              iconPath = kInfo.iconPath,
              title = kInfo.scoreName,
              current = data.curScore,
              max = data.maxScore
            })
          else
            miniScoreboard:CreateModule(MS_MODULE.ICON_VALUE, GetScoreKey(kInfo.type), {
              iconPath = kInfo.iconPath,
              title = kInfo.scoreName,
              value = data.curScore
            })
          end
        elseif kInfo.maxScore ~= nil then
          miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, GetScoreKey(kInfo.type), {
            title = kInfo.scoreName,
            current = data.curScore,
            max = data.maxScore
          })
        else
          miniScoreboard:CreateModule(MS_MODULE.VALUE, GetScoreKey(kInfo.type), {
            title = kInfo.scoreName,
            value = data.curScore
          })
        end
      end
    end
  end
  function miniScoreboard:UpdateContentState(states)
    for index, state in ipairs(states) do
      local cType = state.type
      local active = state.active
      miniScoreboard:ActivateModule(GetContentKey(cType), active)
      for kIndex, kType in ipairs(contents[cType]) do
        miniScoreboard:ActivateModule(GetLevelKey(kType), active)
        miniScoreboard:ActivateModule(GetScoreKey(kType), active)
      end
    end
  end
  InitModule()
  local events = {
    ZONE_SCORE_UPDATED = function(kind, info)
      Fill(kind, info.curLevel, info.curScore, info.maxScore)
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
local function UpdateZoneScoreBoard(states)
  local isCreatedMiniScoreBoard = MS_MANAGER:IsCreatedMiniScoreboard(MS_TYPE.ZONE_SCORE)
  if states == nil then
    if isCreatedMiniScoreBoard then
      MS_MANAGER:HideMiniScoreboard(MS_TYPE.ZONE_SCORE)
    end
    return
  end
  local zoneScoreBoard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.ZONE_SCORE)
  if zoneScoreBoard == nil then
    return
  end
  if zoneScoreBoard ~= nil and not isCreatedMiniScoreBoard then
    MakeZoneScoreBoard(zoneScoreBoard)
  end
  zoneScoreBoard:UpdateContentState(states)
  zoneScoreBoard:Show(true)
end
UIParent:SetEventHandler("ZONE_SCORE_CONTENT_STATE", UpdateZoneScoreBoard)
local InitializeState = function()
  X2Player:UpdateZoneScoreContentState()
end
UIParent:SetEventHandler("LEFT_LOADING", InitializeState)
InitializeState()
