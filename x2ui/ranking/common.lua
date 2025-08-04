constants = {RANK_DATA_MODE_CURRENT = 1, RANK_DATA_MODE_PRESEASON = 2}
local rankDataMode = constants.RANK_DATA_MODE_CURRENT
function GetDataMode()
  return rankDataMode
end
function IsDataMode(mode)
  return rankDataMode == mode
end
function SetDataMode(mode)
  rankDataMode = mode
end
function DisableForSeconds(widget, sec, checkEnable)
  widget:Enable(false)
  local registerTime = os.clock()
  local function OnUpdate(self)
    if os.clock() - registerTime >= sec then
      if checkEnable ~= nil then
        self:Enable(checkEnable())
      else
        self:Enable(true)
      end
      self:ReleaseHandler("OnUpdate")
    end
  end
  widget:SetHandler("OnUpdate", OnUpdate)
end
function ChangeColorForPlayer(label, isMine)
  if isMine == true then
    label.style:SetColorByKey("blue")
  else
    label.style:SetColorByKey("default")
  end
end
function BuildWorldName(worldInfo)
  local datas = {}
  for i = 1, #worldInfo do
    local data = {
      text = worldInfo[i].worldName == "entire_server" and GetUIText(COMMON_TEXT, "entire_server") or worldInfo[i].worldName,
      value = i
    }
    table.insert(datas, data)
  end
  return datas
end
