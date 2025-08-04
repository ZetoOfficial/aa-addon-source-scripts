local GetCompleteNpcQuestType = function()
  local completeCount = X2Quest:GetNpcQuestContextCountComplete()
  if completeCount > 0 then
    return X2Quest:GetNpcQuestContextQuestTypeComplete()
  end
  return 0
end
local function CanCompleteNpcQuest()
  local qtype = GetCompleteNpcQuestType()
  if qtype == 0 then
    return false
  end
  return true
end
local function DoNpcQuestComplete(npcId)
  local qtype = GetCompleteNpcQuestType() or 0
  if qtype ~= 0 then
    X2Quest:CallQuestUi(2, qtype, npcId)
  end
end
local DoAcceptNpcQuest = function(qtype, npcId)
  X2Quest:CallQuestUi(0, qtype, npcId)
end
local GetBestPriorityNpcQuestType = function()
  local startCount = X2Quest:GetNpcQuestContextCountStart()
  if startCount > 0 then
    return X2Quest:GetNpcQuestContextQuestTypeStart(1)
  end
  return 0
end
local CanQuestTalk = function()
  local talkCount = X2Quest:GetNpcQuestContextCountTalk()
  if talkCount > 0 then
    return true
  end
  return false
end
local DoQuestTalk = function(npcId)
  local count = X2Quest:GetActiveQuestListCount()
  for i = 1, count do
    local talkData = X2Quest:GetNpcQuestContextQuestTypeTalk(i)
    if talkData ~= nil then
      local quest = talkData.qtype
      local questC = talkData.ctype
      X2Quest:CallQuestTalk(quest, questC, npcId, "")
    end
  end
end
local DoQuestSelect = function(npcId, value)
  X2Quest:CallQuestSelectByNpc(npcId, value)
end
local IsMultiQuest = function(value)
  if value == "talk" or value == "complete" or value == "start" then
    local multiQuestCnt = X2Quest:GetNpcQuestContextCountStart() + X2Quest:GetNpcQuestContextCountComplete()
    if multiQuestCnt > 1 then
      return true
    end
  end
  return false
end
local function StartQuest(value, npcId)
  if value == "talk" and CanQuestTalk() == true then
    DoQuestTalk(npcId)
    return
  end
  if IsMultiQuest(value) then
    DoQuestSelect(npcId, value)
    return
  end
  if value == "complete" and CanCompleteNpcQuest() then
    DoNpcQuestComplete(npcId)
    return
  end
  if value == "start" then
    local qtype = GetBestPriorityNpcQuestType()
    if qtype ~= nil and qtype ~= 0 then
      DoAcceptNpcQuest(qtype, npcId)
      return
    end
  end
end
local function NpcInteractionStart(value, addedValue, npcId)
  if value == "quest" or value == nil then
    StartQuest(addedValue, npcId)
  end
end
UIParent:SetEventHandler("NPC_INTERACTION_START", NpcInteractionStart)
local NpcInteractionEnd = function()
  X2Interaction:CancelNPCInteraction()
end
UIParent:SetEventHandler("NPC_INTERACTION_END", NpcInteractionEnd)
