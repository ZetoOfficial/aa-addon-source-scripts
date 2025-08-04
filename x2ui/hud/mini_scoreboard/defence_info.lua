local init = false
local iconPath = X2Util:GetConstIconPath("instance_defence_of_feast_buff")
local function ShowDefenceInfo(miniScoreboard, info, curHp, maxHp)
  local roundInfoTitleKey = "roundTitle"
  if miniScoreboard:GetModule(roundInfoTitleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, roundInfoTitleKey, {type = "round_info"})
  end
  local roundKey = "round"
  local roundModule = miniScoreboard:GetModule(roundKey)
  if roundModule == nil then
    roundModule = miniScoreboard:CreateModule(MS_MODULE.SLASH_COUNT, roundKey, {type = "round"})
    roundModule:InitValue()
  end
  local conditionTitleKey = "conditionTitle"
  if miniScoreboard:GetModule(conditionTitleKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, conditionTitleKey, {
      type = "victory_condition"
    })
  end
  local hpBarKey = "hpBar"
  local hpModule = miniScoreboard:GetModule(hpBarKey)
  if hpModule == nil then
    hpModule = miniScoreboard:CreateModule(MS_MODULE.HP_BAR_B, hpBarKey)
    hpModule:InitValue()
  end
  local progressKey = "progressInfo"
  if miniScoreboard:GetModule(progressKey) == nil then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, progressKey, {
      type = "progress_info"
    })
  end
  local stackModuleKey = "stackModule"
  local stackModule = miniScoreboard:GetModule(stackModuleKey)
  if stackModule == nil then
    stackModule = miniScoreboard:CreateModule(MS_MODULE.ICON_VALUE, stackModuleKey, {
      iconPath = iconPath,
      title = GetUIText(COMMON_TEXT, "defence_of_feast_resource_body")
    })
    stackModule:InitValue()
  end
  local function FillRound()
    local info = X2Indun:GetRoundInfo()
    if info == nil then
      return
    end
    local data = roundModule:GetData()
    data.current = info.currentRound
    data.max = info.totalRound
    roundModule:SetData(data)
  end
  if info ~= nil then
    local data = stackModule:GetData()
    if info.iconPath ~= nil then
      data.iconPath = info.iconPath
    end
    if info.resource ~= nil then
      data.value = info.resource
    end
    stackModule:SetData(data)
    if info.objectName ~= nil then
      local hpData = hpModule:GetData()
      hpData.title = info.objectName
      hpModule:SetData(hpData)
    end
  end
  if curHp ~= nil and maxHp ~= nil then
    local hpData = hpModule:GetData()
    hpData.statusBarInfo = {current = curHp, max = maxHp}
    hpModule:SetData(hpData)
  end
  if init == false then
    FillRound()
  end
  local events = {
    INDUN_INITAL_ROUND_INFO = function()
      FillRound()
    end,
    INDUN_UPDATE_ROUND_INFO = function()
      FillRound()
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
local function UpdateDefenceInfo(info)
  local miniScoreboard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.INSTANCE)
  if miniScoreboard == nil then
    return
  end
  ShowDefenceInfo(miniScoreboard, info)
  miniScoreboard:Show(true)
  init = true
end
UIParent:SetEventHandler("UPDATE_DEFENCE_INFO", UpdateDefenceInfo)
local function ChangedHealthDefenceInfo(curHp, maxHp)
  local miniScoreboard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.INSTANCE)
  if miniScoreboard == nil then
    return
  end
  ShowDefenceInfo(miniScoreboard, nil, curHp, maxHp)
  miniScoreboard:Show(true)
  init = true
end
UIParent:SetEventHandler("TARGET_NPC_HEALTH_CHANGED_FOR_DEFENCE_INFO", ChangedHealthDefenceInfo)
