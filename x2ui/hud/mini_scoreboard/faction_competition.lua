local zoneGroup
local function ShowFactionCompetitionMiniScoreboard(miniScoreboard, info)
  local conditionTitleKey = "conditionTitle"
  if miniScoreboard:GetModule(conditionTitleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, conditionTitleKey, {
      type = "victory_condition"
    })
  end
  local tableSetting = {
    nuiaModule = {mode = "pvp", factionId = NUIA_FACTION_ID},
    hariharanModule = {mode = "pvp", factionId = HARIHARA_FACTION_ID},
    outlawModule = {mode = "pvp", factionId = OUTLAW_FACTION_ID},
    playerModule = {
      mode = "pve",
      factionId = PC_IN_ALL_FACTION_ID,
      title = info.playerName,
      highlight = true
    },
    monsterModule = {
      mode = "pve",
      factionId = MONSTER_FACTION_ID,
      title = info.npcName,
      highlight = false
    }
  }
  for n, v in pairs(tableSetting) do
    local initData = {
      title = v.title ~= nil and v.title or X2Unit:GetTopLevelFactionNameById(v.factionId),
      highlight = v.highlight ~= nil and v.highlight or X2Unit:GetTopLevelFactionId("player") == v.factionId
    }
    local scoreModule = miniScoreboard:GetModule(n)
    if scoreModule == nil then
      scoreModule = miniScoreboard:CreateModule(MS_MODULE.VALUE, n, initData)
    else
      scoreModule:SetData(initData)
    end
    scoreModule:InitValue()
    if info.mode == v.mode then
      miniScoreboard:ActivateModule(n, true)
    else
      miniScoreboard:ActivateModule(n, false)
    end
  end
  local timeModuleKey = "time"
  if miniScoreboard:GetModule(timeModuleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.TIME, timeModuleKey, {type = "end"})
  end
  local helperModuleKey = "helper"
  if miniScoreboard:GetModule(helperModuleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.HELPER, helperModuleKey)
  end
  local function Init(info)
    local helperMoudle = miniScoreboard:GetModule(helperModuleKey)
    if helperMoudle ~= nil then
      if info.reqPoint ~= nil then
        local data = helperMoudle:GetData()
        data.title = GetUIText(COMMON_TEXT, "faction_competition_win_condition", F_TEXT.SetCommaFormat(info.reqPoint))
        helperMoudle:SetData(data)
      end
      if info.tooltip ~= nil then
        local data = helperMoudle:GetData()
        data.tooltip = info.tooltip
        helperMoudle:SetData(data)
      end
    end
    local timeMoudule = miniScoreboard:GetModule(timeModuleKey)
    if timeMoudule ~= nil then
      if zoneGroup ~= nil then
        local data = timeMoudule:GetData()
        function data.timeGetter()
          return X2Map:GetZoneFactionCompetitionRemainTime(zoneGroup)
        end
        timeMoudule:SetData(data)
      else
        timeMoudule:InitValue()
      end
    end
  end
  Init(info)
  local function FillPoint(info)
    if info.pointList ~= nil then
      local function GetTarget(factionId)
        for n, v in pairs(tableSetting) do
          local scoreModule = miniScoreboard:GetModule(n)
          if v.factionId == factionId then
            return scoreModule
          end
        end
      end
      for i, v in ipairs(info.pointList) do
        local target = GetTarget(v.factionId)
        if target ~= nil then
          local data = target:GetData()
          data.value = v.point
          target:SetData(data)
        end
      end
    end
  end
  FillPoint(info)
  local events = {
    FACTION_COMPETITION_UPDATE_POINT = function(info)
      if info == nil then
        return
      end
      FillPoint(info)
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
local function RequestFactionCompetitionInfo()
  local info = X2Map:GetZoneFactionCompetitionInfo()
  if info == nil then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.FACTION_COMPETITION)
    return
  end
  if info.remainTime == nil or info.remainTime <= 0 then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.FACTION_COMPETITION)
    return
  end
  local miniScoreboard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.FACTION_COMPETITION)
  if miniScoreboard == nil then
    return
  end
  if info.zoneGroup ~= nil then
    zoneGroup = info.zoneGroup
  end
  ShowFactionCompetitionMiniScoreboard(miniScoreboard, info)
  miniScoreboard:Show(true)
end
UIParent:SetEventHandler("LEFT_LOADING", RequestFactionCompetitionInfo)
UIParent:SetEventHandler("ENTERED_WORLD", RequestFactionCompetitionInfo)
local function UpdateFactionCompetitionInfo(info)
  if info == nil or not info.zoneIn then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.FACTION_COMPETITION)
    return
  end
  RequestFactionCompetitionInfo()
end
UIParent:SetEventHandler("FACTION_COMPETITION_INFO", UpdateFactionCompetitionInfo)
local HideFactionCompetition = function()
  MS_MANAGER:HideMiniScoreboard(MS_TYPE.FACTION_COMPETITION)
end
UIParent:SetEventHandler("FACTION_COMPETITION_RESULT", HideFactionCompetition)
