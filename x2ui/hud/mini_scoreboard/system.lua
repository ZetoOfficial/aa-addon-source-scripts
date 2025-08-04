local init = false
local function MakeScoreBoard(received, info)
  local sectionKeyFormat = "section[%d]"
  local rowKeyFormat = "row[%d.%d]"
  local sections = {}
  local rows = {}
  local function GetSectionTargetKey(visibleOrder)
    local prev
    for k, v in pairs(sections) do
      if visibleOrder < k then
        break
      end
      prev = v
    end
    return prev
  end
  local function GetRowTargetKey(section, msOrder, rowOrder)
    if rowOrder == 1 then
      return section:GetHeaderRowKey()
    end
    local prev, last
    for k, v in pairs(rows[msOrder]) do
      if rowOrder < k then
        last = v
        break
      end
      prev = v
    end
    return prev == nil and last or prev
  end
  local function NewSection(newInfo)
    local data = {
      header = {
        title = newInfo.name
      }
    }
    if newInfo.footer ~= "" or newInfo.footerGuide ~= "" then
      data.footer = {
        title = newInfo.footer,
        tooltip = newInfo.footerGuide
      }
    end
    rows[newInfo.visibleOrder] = {}
    data.body = {}
    for i, v2 in ipairs(newInfo.rows) do
      local rowInfo = {
        key = string.format(rowKeyFormat, newInfo.type, v2.type),
        visibleOrder = v2.visibleOrder
      }
      if v2.moduleType == ENSMK_HP then
        rowInfo.type = MS_MODULE.HP_BAR_B
        rowInfo.data = {
          title = v2.name,
          statusBarInfo = {
            current = v2.curHp,
            max = v2.maxHp
          }
        }
      end
      table.insert(data.body, rowInfo)
      rows[newInfo.visibleOrder][v2.visibleOrder] = v2.type
    end
    local targetKey
    local prevKey = GetSectionTargetKey(newInfo.visibleOrder)
    if prevKey ~= nil then
      targetKey = string.format(sectionKeyFormat, prevKey)
    end
    local newSectionKey = string.format(sectionKeyFormat, newInfo.type)
    received:CreateSection(targetKey, newSectionKey, data)
    sections[newInfo.visibleOrder] = newInfo.type
  end
  local function Init()
    for k, v in pairs(info) do
      NewSection(v)
    end
  end
  Init()
  local function UpdateSection(info)
    local sectionKey = string.format(sectionKeyFormat, info.type)
    local section = received:GetSection(sectionKey)
    if section == nil then
      NewSection(info)
      return
    end
    if not received:SectionActivation(key) then
      received:ActivateSection(sectionKey, true)
    end
    for i, v in ipairs(info.rows) do
      local myKey = string.format(rowKeyFormat, info.type, v.type)
      local module = received:GetModule(myKey)
      if module == nil then
        local rowInfo = {
          key = myKey,
          visibleOrder = v.visibleOrder
        }
        if v.moduleType == ENSMK_HP then
          rowInfo.type = MS_MODULE.HP_BAR_B
          rowInfo.data = {
            title = v.name,
            statusBarInfo = {
              current = v.curHp,
              max = v.maxHp
            }
          }
        end
        local targetKey = GetRowTargetKey(section, info.visibleOrder, v.visibleOrder)
        received:CreateModuleInSection(section, rowInfo.type, MS_SECTION_PART.BODY, targetKey, myKey, rowInfo.data)
      elseif v.moduleType == ENSMK_HP then
        local data = module:GetData()
        data.statusBarInfo.max = v.maxHp
        data.statusBarInfo.current = v.curHp
        module:SetData(data)
        module:SetActivation(true)
      end
      rows[info.visibleOrder][v.visibleOrder] = v.type
    end
  end
  local function Update(info)
    for i, v in pairs(info) do
      UpdateSection(v)
    end
    received:UpdateHeight()
  end
  local function Remove(info)
    for i, v in ipairs(info) do
      received:ActivateSection(string.format(sectionKeyFormat, v), false)
    end
  end
  local events = {
    MINI_SCOREBOARD_CHANGED = function(status, info)
      if status == "update" then
        Update(info)
      elseif status == "remove" then
        Remove(info)
      elseif status == "inactive" then
        MS_MANAGER:HideMiniScoreboard(MS_TYPE.SYSTEM)
        init = false
      end
    end,
    ENTERED_LOADING = function()
      MS_MANAGER:HideMiniScoreboard(MS_TYPE.SYSTEM)
      init = false
    end
  }
  received:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(received, events)
end
local function MakeMiniScoreboard()
  local info = X2MiniScoreboard:GetInfo()
  if info == nil then
    MS_MANAGER:HideMiniScoreboard(MS_TYPE.SYSTEM)
    init = false
    return
  end
  if init then
    return
  end
  received = MS_MANAGER:GetMiniScoreboard(MS_TYPE.SYSTEM)
  if not init then
    init = true
  end
  MakeScoreBoard(received, info)
  received:Show(true)
end
UIParent:SetEventHandler("LEFT_LOADING", MakeMiniScoreboard)
UIParent:SetEventHandler("MINI_SCOREBOARD_CHANGED", MakeMiniScoreboard)
UIParent:SetEventHandler("ENTERED_WORLD", MakeMiniScoreboard)
