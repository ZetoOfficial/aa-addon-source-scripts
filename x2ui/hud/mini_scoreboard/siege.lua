local winScore = X2Dominion:GetSiegeWinScore()
local function ShowSiegeMiniScoreboard(miniScoreboard, secondHalf, data)
  local conditionTitleKey = "conditionTitle"
  if miniScoreboard:GetModule(conditionTitleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, conditionTitleKey, {
      type = "victory_condition"
    })
  end
  local offenseModuleKey = "offenseModule"
  if miniScoreboard:GetModule(offenseModuleKey) == nil then
    offsetModule = miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, offenseModuleKey, {
      title = GetUIText(DOMINION, "siege_score_body_title_offense"),
      highlight = X2Dominion:IsNotOutlawOffensebyMyFaction(),
      current = 0,
      max = winScore.offense,
      format = "percent"
    })
  end
  local outlawModuleKey = "outlawModule"
  if miniScoreboard:GetModule(outlawModuleKey) == nil then
    outlawModule = miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, outlawModuleKey, {
      title = GetUIText(DOMINION, "siege_score_body_title_outlaw"),
      highlight = X2Dominion:IsOutlawOffensebyMyFaction(),
      current = 0,
      max = winScore.offense,
      format = "percent"
    })
  end
  local hpBarModuleKey = "hpBarModule"
  if miniScoreboard:GetModule(hpBarModuleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.HP_BAR_A, hpBarModuleKey, {
      enable = false,
      titleInfo = {
        string = GetUIText(COMMON_TEXT, "siege_guard_tower")
      },
      statusBarColor = "siege_red",
      enableInfo = {
        iconInfo = {
          path = TEXTURE_PATH.SIEGE_ATTACK_ICON,
          textureKey = "attack"
        }
      },
      disableInfo = {
        iconInfo = {
          path = TEXTURE_PATH.BATTLEFIELD_STATUS,
          textureKey = "hallows_disable"
        }
      }
    })
  end
  local lineModuleKey = "lineModule"
  if miniScoreboard:GetModule(lineModuleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.LINE, lineModuleKey)
  end
  local playerModuleKey = "playerModule"
  if miniScoreboard:GetModule(playerModuleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, playerModuleKey, {
      title = GetUIText(COMMON_TEXT, "the_number_of_player")
    })
  end
  local timeModuleKey = "timeModule"
  local timeModule = miniScoreboard:GetModule(timeModuleKey)
  if timeModule == nil then
    timeModule = miniScoreboard:CreateModule(MS_MODULE.TIME, timeModuleKey, {type = "end"})
  end
  local time = X2Dominion:GetCurPeriodRemainDateByCurrentZone()
  if time ~= nil then
    local data = timeModule:GetData()
    data.format = "hour_minute_second_each_other"
    data.time = time
    timeModule:SetData(data)
  end
  local helperModuleKey = "helper"
  if miniScoreboard:GetModule(helperModuleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.HELPER, helperModuleKey, {
      title = GetUIText(DOMINION, "siege_score_win_condition"),
      tooltip = GetUIText(DOMINION, "siege_score_guide")
    })
  end
  local function SetActivateModule()
    miniScoreboard:ActivateModule(hpBarModuleKey, not secondHalf)
    miniScoreboard:ActivateModule(lineModuleKey, not secondHalf)
    miniScoreboard:ActivateModule(playerModuleKey, not secondHalf)
    miniScoreboard:ActivateModule(offenseModuleKey, secondHalf)
    miniScoreboard:ActivateModule(outlawModuleKey, secondHalf)
    miniScoreboard:ActivateModule(helperModuleKey, secondHalf)
  end
  SetActivateModule()
  local function FillInfo()
    local hpBarModule = miniScoreboard:GetModule(hpBarModuleKey)
    local hpBarModuleData = hpBarModule:GetData()
    if data.curHp ~= nil and data.maxHp ~= nil then
      hpBarModuleData.enable = true
      hpBarModuleData.statusBarInfo = {
        current = data.curHp,
        max = data.maxHp,
        enable = true
      }
    else
      hpBarModuleData.enable = false
    end
    if data.team ~= nil then
      if teamInfo == "defense_team" then
        hpBarModuleData.enableInfo = {
          iconInfo = {
            path = TEXTURE_PATH.SIEGE_DEFENSE_ICON,
            textureKey = "defense"
          }
        }
      elseif teamInfo == "offense_team" then
        hpBarModuleData.enableInfo = {
          iconInfo = {
            path = TEXTURE_PATH.SIEGE_ATTACK_ICON,
            textureKey = "attack"
          }
        }
      end
    end
    hpBarModule:SetData(hpBarModuleData)
    if data.current ~= nil and data.max ~= nil then
      local playerModule = miniScoreboard:GetModule(playerModuleKey)
      local numberOfPlayerdata = playerModule:GetData()
      numberOfPlayerdata.current = data.current
      numberOfPlayerdata.max = data.max
      playerModule:SetData(numberOfPlayerdata)
    end
    if data.offensePoint ~= nil then
      local offenseModule = miniScoreboard:GetModule(offenseModuleKey)
      local offenseData = offenseModule:GetData()
      offenseData.current = data.offensePoint
      offenseModule:SetData(offenseData)
    end
    if data.outlawPoint ~= nil then
      local outlawModule = miniScoreboard:GetModule(outlawModuleKey)
      local outlawdata = outlawModule:GetData()
      outlawdata.current = data.outlawPoint
      outlawModule:SetData(outlawdata)
    end
  end
  FillInfo()
  local events = {
    DOMINION_SIEGE_PERIOD_CHANGED = function(info)
      if info.periodName == "siege_period_peace" then
        miniScoreboard:Show(false)
      end
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
local IsSiegePeriod = function()
  local period = X2Dominion:GetSiegePeriodName()
  if period ~= "siege_period_siege" then
    return false
  end
  return true
end
local GetTeamInfo = function()
  local zoneGroupType = X2Dominion:GetSiegeZoneGroup()
  local result, team = X2Dominion:IsSiegeExpedition(zoneGroupType)
  if not result then
    return
  end
  return team
end
local function UpdateSiegeScore(offensePoint, outlawPoint)
  if not IsSiegePeriod() then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SIEGE)
    return
  end
  local zoneGroupType = X2Dominion:GetSiegeZoneGroup()
  if zoneGroupType == nil then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SIEGE)
    return
  end
  if GetTeamInfo() == nil then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SIEGE)
    return
  end
  local miniScoreboard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.SIEGE)
  if miniScoreboard == nil then
    return
  end
  local data = {
    offensePoint = offensePoint or 0,
    outlawPoint = outlawPoint or 0
  }
  ShowSiegeMiniScoreboard(miniScoreboard, true, data)
  miniScoreboard:Show(true)
end
UIParent:SetEventHandler("UPDATE_SIEGE_SCORE", UpdateSiegeScore)
local function Update()
  if not IsSiegePeriod() then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SIEGE)
    return
  end
  local zoneGroupType = X2Dominion:GetSiegeZoneGroup()
  if zoneGroupType == nil then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SIEGE)
    return
  end
  local teamInfo = GetTeamInfo()
  if teamInfo == nil then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SIEGE)
    return
  end
  local miniScoreboard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.SIEGE)
  if miniScoreboard == nil then
    return
  end
  local data = {}
  local secondHalf = X2Dominion:IsSiegeSecondHalf(zoneGroupType)
  if not secondHalf then
    if teamInfo == "defense_team" then
      local memberCount, memberLimit, reinforcedLimit = X2Dominion:GetCurDefenseSiegeParticipantCount(zoneGroupType)
      data.current = memberCount
      data.max = memberLimit
    elseif teamInfo == "offense_team" then
      local memberCount, memberLimit, reinforcedLimit = X2Dominion:GetCurOffenseSiegeParticipantCount(zoneGroupType)
      data.current = memberCount
      data.max = memberLimit
    end
    local curHp, maxHp = X2Dominion:GetGuardTowerHp(zoneGroupType)
    data.curHp = curHp
    data.maxHp = maxHp
  end
  data.team = teamInfo
  ShowSiegeMiniScoreboard(miniScoreboard, secondHalf, data)
  miniScoreboard:Show(true)
end
UIParent:SetEventHandler("DOMINION_SIEGE_PARTICIPANT_COUNT_CHANGED", Update)
UIParent:SetEventHandler("DOMINION_SIEGE_UPDATE_TIMER", Update)
UIParent:SetEventHandler("ENTERED_WORLD", Update)
UIParent:SetEventHandler("DOMINION_SIEGE_PERIOD_CHANGED", Update)
local function UpdateGuardTowerState(key)
  local index = key + 1
  if index <= 4 then
    return
  end
  Update()
end
UIParent:SetEventHandler("DOMINION_GUARD_TOWER_STATE_NOTICE", UpdateGuardTowerState)
local function SiegePeriodChanged(info)
  if not info.isMyInfo then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SIEGE)
    return
  end
  Update()
end
UIParent:SetEventHandler("DOMINION_SIEGE_PERIOD_CHANGED", SiegePeriodChanged)
local function SiegePeriodChanged(info)
  if not info.isMyInfo then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SIEGE)
    return
  end
  Update()
end
UIParent:SetEventHandler("DOMINION_SIEGE_PERIOD_CHANGED", SiegePeriodChanged)
