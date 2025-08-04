local ShowNpcInfoBroadcasting = function(miniScoreboard, info)
  if info == nil then
    return
  end
  local timeModuleKey = "time"
  local leftTimeCount = X2Indun:GetNpcInfoBroadcastingCountOfLeftTime()
  if leftTimeCount ~= 0 then
    local conditionTitleKey = "conditionTitle"
    if miniScoreboard:GetModule(conditionTitleKey) == nil then
      miniScoreboard:CreateModule(MS_MODULE.TITLE, conditionTitleKey, {
        type = "victory_condition"
      })
    end
    for i = 1, leftTimeCount do
      local key = string.format("%s%d", timeModuleKey, i)
      if miniScoreboard:GetModule(key) == nil then
        miniScoreboard:CreateModule(MS_MODULE.TIME, key)
      end
    end
  end
  local stackModuleKey = "stackModule"
  local stackCount = X2Indun:GetNpcInfoBroadcastingCountOfStack()
  if stackCount ~= 0 then
    local progressKey = "progressInfo"
    if miniScoreboard:GetModule(progressKey) == nil then
      miniScoreboard:CreateModule(MS_MODULE.TITLE, progressKey, {
        type = "progress_info"
      })
    end
    for i = 1, stackCount do
      local key = string.format("%s%d", stackModuleKey, i)
      if miniScoreboard:GetModule(key) == nil then
        miniScoreboard:CreateModule(MS_MODULE.ICON_VALUE, key)
      end
    end
  end
  local function FillInfo(info)
    local leftTimeCount = 1
    local stackCount = 1
    for i, v in ipairs(info) do
      local infoType = v.broadcastingType
      if infoType == NIBC_BUFF_LEFT_TIME then
        local module = miniScoreboard:GetModule(string.format("%s%d", timeModuleKey, leftTimeCount))
        if module ~= nil then
          local data = module:GetData()
          data.title = v.buffName
          data.time = v.leftTime / 1000
          module:SetData(data)
        end
        leftTimeCount = leftTimeCount + 1
      elseif infoType == NIBC_BUFF_STACK then
        local module = miniScoreboard:GetModule(string.format("%s%d", stackModuleKey, stackCount))
        if module ~= nil then
          local data = module:GetData()
          data.title = v.buffName
          data.iconPath = v.iconPath
          data.value = v.stack
          module:SetData(data)
        end
        stackCount = stackCount + 1
      end
    end
  end
  FillInfo(info)
end
local function UpdateNpcInfo(info)
  local miniScoreboard = MS_MANAGER:GetMiniScoreboard(MS_TYPE.INSTANCE)
  if miniScoreboard == nil then
    return
  end
  ShowNpcInfoBroadcasting(miniScoreboard, info)
  miniScoreboard:Show(true)
end
UIParent:SetEventHandler("UPDATE_NPC_INFO_BROADCASTING", UpdateNpcInfo)
