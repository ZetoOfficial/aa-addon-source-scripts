local testServerCount = 0
function SetTestServer(count)
  testServerCount = count
  RefreshWorldList()
end
local allRacePossible = {
  LOW_CONGESTION,
  LOW_CONGESTION,
  LOW_CONGESTION,
  LOW_CONGESTION,
  LOW_CONGESTION,
  LOW_CONGESTION
}
local testServerList = {
  {
    35,
    "\235\136\132\236\157\180",
    0,
    WT_LEGACY,
    WET_ACCEPTED,
    WAT_ENABLE,
    0,
    LOW_CONGESTION,
    allRacePossible,
    0
  },
  {
    52,
    "\235\139\164\235\175\184\236\149\136",
    0,
    WT_LEGACY,
    WET_ACCEPTED,
    WAT_ENABLE,
    0,
    LOW_CONGESTION,
    allRacePossible,
    0
  },
  {
    53,
    "\237\149\152\236\160\156",
    0,
    WT_INTEGRATION,
    WET_ACCEPTED,
    WAT_ENABLE,
    0,
    LOW_CONGESTION,
    allRacePossible,
    0
  },
  {
    38,
    "\236\152\164\237\130\164\235\147\156\235\130\152",
    0,
    WT_LEGACY,
    WET_ACCEPTED,
    WAT_ENABLE,
    0,
    LOW_CONGESTION,
    allRacePossible,
    0
  },
  {
    39,
    "\236\152\164\237\130\164\235\147\156\235\130\152 : \236\132\177\236\158\165\236\167\128\236\155\144",
    38,
    WT_NEW,
    WET_ACCEPTED,
    WAT_ENABLE,
    0,
    LOW_CONGESTION,
    allRacePossible,
    0
  }
}
if X2Util:GetGameProvider() == KAKAONA then
  testServerList[1][2] = "Aranzeb"
  testServerList[2][2] = "Kyprosa"
  testServerList[3][2] = "Tahyang"
  testServerList[4][2] = "Kraken"
  testServerList[5][2] = "Nazar"
end
local serverTable
function GetWorldListInfos()
  serverTable = {}
  for i = 1, testServerCount do
    local info = testServerList[i]
    if info == nil then
      info = {}
    end
    local data = {}
    data.id = info[1] and info[1] or i
    data.name = info[2] and string.format("%s(%d)", info[2], info[1]) or string.format("server_%d", i)
    data.parentId = info[3] and info[3] or 0
    data.type = info[4] and info[4] or WT_LEGACY
    data.entry = info[5] and info[5] or WET_ACCEPTED
    data.available = info[6] and info[6] or WAT_ENABLE
    data.colorIndex = info[7] and info[7] or 0
    data.congestion = info[8] and info[8] or LOW_CONGESTION
    data.raceCongestions = info[9] and {
      nuian = info[9][RACE_NUIAN],
      elf = info[9][RACE_ELF],
      ferre = info[9][RACE_FERRE],
      hariharan = info[9][RACE_HARIHARAN],
      warborn = info[9][RACE_WARBORN],
      dwarf = info[9][RACE_DWARF],
      fairy = LOW_CONGESTION,
      returned = LOW_CONGESTION
    } or {
      nuian = LOW_CONGESTION,
      elf = LOW_CONGESTION,
      ferre = LOW_CONGESTION,
      hariharan = LOW_CONGESTION,
      warborn = LOW_CONGESTION,
      dwarf = LOW_CONGESTION,
      fairy = LOW_CONGESTION,
      returned = LOW_CONGESTION
    }
    data.chCount = info[10] and info[10] or 0
    serverTable[#serverTable + 1] = data
  end
  local world = X2World:GetWorldInfo()
  for i = 1, #world do
    world[i].chCount = X2World:GetCharactersCountPerWorld(world[i].id)
    local found = false
    for j = 1, #serverTable do
      if serverTable[j].id == world[i].id then
        serverTable[j] = world[i]
        found = true
        break
      end
    end
    if found == false then
      serverTable[#serverTable + 1] = world[i]
    end
  end
  return serverTable
end
function GetIntegrationWorldIds()
  local ids = {}
  for i = 1, #serverTable do
    local info = serverTable[i]
    if X2Util:AND(info.type, WT_INTEGRATION) ~= 0 then
      ids[#ids + 1] = info.id
    end
  end
  return ids
end
function SortWorldListIndices(worldInfos)
  local MakePriority = function(infos)
    local LAST_PLAY_POINT = 1000000
    local CHAR_COUNT_POINT = 10000
    local WORLD_ID_POINT = 10
    local PARENT_POINT = 1
    local lastPlayedWorldName = X2LoginCharacter:GetLastPlayedWorldInfo()
    for i = 1, #infos do
      local info = infos[i]
      if info.parentId == 0 then
        local priority = info.chCount * CHAR_COUNT_POINT + info.id * WORLD_ID_POINT
        if info.name == lastPlayedWorldName then
          priority = priority + LAST_PLAY_POINT
        end
        info.priority = priority + PARENT_POINT
      end
    end
    for i = 1, #infos do
      local info = infos[i]
      if info.parentId ~= 0 then
        for j = 1, #infos do
          local parent = infos[j]
          if parent.id == info.parentId then
            parent.priority = parent.priority + info.chCount * CHAR_COUNT_POINT
            if info.name == lastPlayedWorldName then
              parent.priority = parent.priority + LAST_PLAY_POINT
            end
            info.priority = parent.priority - PARENT_POINT
            break
          end
        end
      end
    end
  end
  local MakeIndexGroup = function(infos)
    local independentIndices = {}
    local legacyIndices = {}
    for i = 1, #infos do
      if X2Util:AND(infos[i].type, WT_INDEPENDENCE) ~= 0 then
        table.insert(independentIndices, i)
      else
        table.insert(legacyIndices, i)
      end
    end
    return independentIndices, legacyIndices
  end
  local Sort = function(indices, tbl)
    table.sort(indices, function(a, b)
      return tbl[a].priority > tbl[b].priority
    end)
  end
  MakePriority(worldInfos)
  local independentIndices, legacyIndices = MakeIndexGroup(worldInfos)
  Sort(independentIndices, worldInfos)
  Sort(legacyIndices, worldInfos)
  return independentIndices, legacyIndices
end
