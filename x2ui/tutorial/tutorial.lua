local soundId = 0
local prevSoundId = 0
local tutorialWindow, waitQueue
local function IsExistWaitQueue(id)
  for i, v in ipairs(waitQueue) do
    if id == v.id then
      return true
    end
  end
  return false
end
local split = function(str, delimeter)
  local res = {}
  local index = 1
  local initPos = 1
  while true do
    local findPos = string.find(str, delimeter, initPos)
    if findPos == nil then
      res[index] = string.sub(str, initPos)
      return res
    end
    res[index] = string.sub(str, initPos, findPos - 1)
    initPos = findPos + string.len(delimeter)
    findPos = 0
    index = index + 1
  end
  return res
end
local function ShowTutorialWindow(infoTable)
  local contentsInfo = infoTable.pageInfos[1][1]
  if contentsInfo.explanation == "hidden" then
    X2Player:OpendTutorialWindow(infoTable.id)
    soundId = 0
    return
  end
  if waitQueue == nil then
    waitQueue = {}
  end
  if tutorialWindow ~= nil then
    if not IsExistWaitQueue(infoTable.id) then
      table.insert(waitQueue, infoTable)
    end
    return
  end
  if tutorialWindow == nil then
    tutorialWindow = SetViewofTutorialWindow(string.format("tutorial_%d", infoTable.id))
    do
      local function OnHide(self)
        if tutorialWindow.hideFromOption == true and waitQueue ~= nil then
          waitQueue = nil
        end
        if soundId > 0 then
          F_SOUND:StopSound(soundId)
        end
      end
      tutorialWindow:SetHandler("OnHide", OnHide)
      function tutorialWindow:OnDeleted()
        tutorialWindow = nil
        if waitQueue ~= nil and #waitQueue > 0 then
          if waitQueue[#waitQueue].id == infoTable.id then
            table.remove(waitQueue, #waitQueue)
          end
          if #waitQueue == 0 then
            return
          end
          ShowTutorialWindow(waitQueue[#waitQueue])
        end
      end
      tutorialWindow:SetDeletedHandler(tutorialWindow.OnDeleted)
      function tutorialWindow.pageControl:OnPageChanged(pageIndex, countPerPage)
        tutorialWindow:ChangedPage(infoTable, pageIndex)
        F_SOUND:StopSound(soundId)
        soundId = F_SOUND.PlayUISound(infoTable.pageInfos[pageIndex][1].explanation, true)
      end
      local events = {
        TUTORIAL_HIDE_FROM_OPTION = function()
          tutorialWindow.hideFromOption = true
          tutorialWindow:Show(false)
        end
      }
      tutorialWindow:SetHandler("OnEvent", function(this, event, ...)
        events[event](...)
      end)
      RegistUIEvent(tutorialWindow, events)
    end
  end
  if prevSoundId ~= 0 then
    F_SOUND:StopSound(prevSoundId, true)
  end
  soundId = F_SOUND.PlayUISound(contentsInfo.explanation, true)
  tutorialWindow:FillTitle(infoTable, 1)
  tutorialWindow:Fill(infoTable)
  tutorialWindow:UpdateWindowAnchor(infoTable.id)
  tutorialWindow:Show(true)
  prevSoundId = soundId
  X2Player:OpendTutorialWindow(infoTable.id)
end
local function TutorialEvent(id, info)
  local infoTable = {}
  infoTable.id = id
  infoTable.pageInfos = {}
  for pageIdx = 1, #info do
    infoTable.pageInfos[pageIdx] = {}
    local pageInfo = infoTable.pageInfos[pageIdx]
    if string.len(info[pageIdx][1].title) > 0 then
      pageInfo.title = X2Locale:LocalizeUiText(TUTORIAL_TEXT, info[pageIdx][1].title)
    else
      pageInfo.title = X2Locale:LocalizeUiText(TUTORIAL_TEXT, string.format("tutorial_title_%d", id))
    end
    local explanations = split(info[pageIdx][2][1], "@")
    for explanationIdx = 1, #explanations do
      infoTable.pageInfos[pageIdx][explanationIdx] = {}
      local explanationPart = infoTable.pageInfos[pageIdx][explanationIdx]
      explanationPart.explanation = explanations[explanationIdx]
    end
  end
  ShowTutorialWindow(infoTable)
end
UIParent:SetEventHandler("TUTORIAL_EVENT", TutorialEvent)
