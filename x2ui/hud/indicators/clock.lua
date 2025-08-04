local clockBar = GetIndicators().clockBar
local defaultOption = false
local saveOption = true
local beforeMinForEffect = -1
local beforeMinForUpdete = -1
local IsMorning = function()
  local isAm, hour, minute = X2Time:GetGameTime()
  if isAm == false then
    hour = hour + 12
  end
  minute = hour * 60 + minute
  if minute >= 210 and minute <= 1230 then
    return true
  else
    return false
  end
end
local GetDayCoords = function()
  local isAm, hour, minute = X2Time:GetGameTime()
  local copyMin = minute
  if isAm == false then
    hour = hour + 12
  end
  minute = hour * 60 + minute
  local minTime = 210
  local limitTime = 1230
  local currentTime = hour * 60 + copyMin
  limitTime = limitTime - minTime
  currentTime = currentTime - minTime
  local ratio = currentTime / limitTime
  local r = 100
  local startAng = math.pi / 4
  local endAng = startAng + math.pi / 2
  local currAng = startAng + (endAng - startAng) * ratio
  x = math.cos(currAng) * r * -1
  y = math.sin(currAng) * r
  return x, y
end
local GetNightCoords = function()
  local isAm, hour, minute = X2Time:GetGameTime()
  local x, y
  if isAm == false then
    hour = hour + 12
  end
  minute = hour * 60 + minute
  local copyMin = minute
  if minute >= 1230 then
    minute = minute - 1230
  else
    minute = minute + 210
  end
  local limitTime = 1650
  if copyMin < 1230 then
    copyMin = copyMin + 1440
  end
  limitTime = limitTime - 1230
  copyMin = copyMin - 1230
  local ratio = copyMin / limitTime
  local r = 100
  local startAng = math.pi / 4
  local endAng = startAng + math.pi / 2
  local currAng = startAng + (endAng - startAng) * ratio
  x = math.cos(currAng) * r * -1
  y = math.sin(currAng) * r
  return x, y
end
local function OnEffect(self, dt)
  if saveOption ~= defaultOption then
    self:Show(true)
  else
    self:Show(false)
  end
  local isAm, hour, minute = X2Time:GetGameTime()
  if beforeMinForEffect > 0 and math.abs(minute - beforeMinForEffect) <= 4602678819172646912 then
    return
  end
  beforeMinForEffect = minute
  if defaultOption == false then
    if IsMorning() == true then
      self.amImg:SetVisible(true)
      self.pmImg:SetVisible(false)
      self.sun:SetVisible(true)
      self.moon:SetVisible(false)
      local x, _ = GetDayCoords()
      self.sun:AddAnchor("LEFT", self, x + 80, 0)
    else
      self.amImg:SetVisible(false)
      self.pmImg:SetVisible(true)
      self.sun:SetVisible(false)
      self.moon:SetVisible(true)
      local x, _ = GetNightCoords()
      self.moon:AddAnchor("LEFT", self, x + 80, 0)
    end
  end
end
clockBar:SetHandler("OnEffect", OnEffect)
local OnUpdate = function(self, dt)
  local isAm, hour, minute = X2Time:GetGameTime()
  minute = math.floor(minute)
  if beforeMinForUpdate > 0 and minute == beforeMinForUpdate then
    return
  end
  beforeMinForUpdate = minute
  if not isAm and hour < 12 then
    hour = hour + 12
  end
end
clockBar:SetHandler("OnUpdate", OnUpdate)
local function LeftLoading()
  beforeMinForUpdate = -1
  beforeMinForEffect = -1
  OnEffect(clockBar, 0)
end
UIParent:SetEventHandler("LEFT_LOADING", LeftLoading)
UIParent:SetEventHandler("ENTERED_WORLD", LeftLoading)
local tipText = locale.tooltip
function GetRemainTimeString(msec)
  totalSec = msec / 1000
  if totalSec < 60 then
    return GetCommonText("remain_time", GetUIText(SERVER_TEXT, "timeBelowOneMinute"))
  end
  totalMinute = math.floor(totalSec / 60)
  if 60 > totalMinute then
    return GetCommonText("remain_time", string.format("%d%s", totalMinute, tipText.minute))
  end
  minute = totalMinute % 60
  totalHour = math.floor(totalMinute / 60)
  if totalHour < 24 then
    if minute == 0 then
      return GetCommonText("remain_time", string.format("%d%s", totalHour, tipText.hour))
    end
    return GetCommonText("remain_time", string.format("%d%s %d%s", totalHour, tipText.hour, minute, tipText.minute))
  end
  hour = totalHour % 24
  day = math.floor(totalHour / 24)
  if hour == 0 then
    return GetCommonText("remain_time", string.format("%d%s", day, tipText.day))
  end
  return GetCommonText("remain_time", string.format("%d%s %d%s", day, tipText.day, hour, tipText.hour))
end
