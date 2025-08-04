function CreateChronicleNotifierWnd(id, parent)
  local wnd = SetViewOfChronicleNotifierWnd(id, parent)
  function wnd:ResetScrollInfo()
    local scrollValue = self.scroll.vs:GetValue()
    self:SetValue(0)
    self:ResetScroll(0)
    local height = 10
    local cnt = #self.sagaGroups
    for i = 1, cnt do
      if self.sagaGroups[i] ~= nil then
        height = height + self.sagaGroups[i]:GetHeight()
      end
    end
    self.height = height
    self:ResetScroll(height)
    if height > self:GetHeight() then
      self:SetValue(math.min(math.max(scrollValue, 0), height - self:GetHeight()))
    end
    local lockScroll = false
    if height ~= nil and GetNotifierOpenState() then
      if height < self:GetHeight() then
        height = 0
        lockScroll = true
      end
      self:Lock(lockScroll)
      self:ResetScroll(height)
    end
  end
  function wnd:RefreshList()
    local cnt = #self.sagaGroups
    for i = 1, cnt do
      if self.sagaGroups[i] ~= nil then
        if self.sagaGroups[i].mainKey ~= nil then
          self.sagaGroups[i]:RefreshList(self.sagaGroups[i].mainKey, self.sagaGroups[i].qType)
          self.sagaGroups[i]:Show(true)
          function UpdateScroll()
            self:ResetScrollInfo()
          end
          self.sagaGroups[i]:SetToggleCallback(UpdateScroll)
          self:AnchorLast(self.sagaGroups[i])
        else
          self.sagaGroups[i]:Show(false)
        end
      end
    end
    self:ResetScrollInfo()
  end
  local function MakeList()
    local oldCnt = #wnd.sagaGroups
    local groupTypeList = X2Quest:GetProgressSagaQuestGroupList()
    if groupTypeList == nil then
      for i = 1, oldCnt do
        wnd.sagaGroups[i]:ResetData()
        wnd.sagaGroups[i]:Show(false)
      end
      wnd.lastWnd = nil
      wnd.firstWnd = nil
      wnd:RefreshList()
      return
    end
    local newCnt = #groupTypeList
    for i = 1, oldCnt do
      if i <= newCnt then
        wnd.sagaGroups[i]:SetData(groupTypeList[i].mainKey, groupTypeList[i].qType)
        wnd.sagaGroups[i]:Show(true)
      else
        wnd.sagaGroups[i]:ResetData()
        wnd.sagaGroups[i]:Show(false)
      end
    end
    if oldCnt < newCnt then
      for j = oldCnt + 1, newCnt do
        wnd.sagaGroups[j] = wnd:CreateNotifierItem(string.format("chronicleNotifier_%d", j), groupTypeList[j].mainKey, groupTypeList[j].qType)
        wnd.sagaGroups[j]:Show(true)
      end
    end
    wnd:RefreshList()
  end
  local function ClearNotifierInfo(mainKey)
    local cnt = #wnd.sagaGroups
    for i = 1, cnt do
      if wnd.sagaGroups[i].mainKey == mainKey then
        RemoveNotifierDecal(0, wnd.sagaGroups[i].qType)
        wnd.sagaGroups[i].qType = nil
      end
    end
    wnd:RefreshList()
  end
  local chronicleNotifierEvents = {
    LEFT_LOADING = function()
      MakeList()
    end,
    UI_RELOADED = function()
      MakeList()
    end,
    UPDATE_CHRONICLE_INFO = function(info)
      if info ~= nil then
        MakeList()
      else
        wnd:RefreshList()
      end
    end,
    UPDATE_CHRONICLE_NOTIFIER = function(init, mainKey)
      if init == nil or init == true or mainKey == nil then
        MakeList()
      else
        ClearNotifierInfo(mainKey)
      end
    end,
    QUEST_CONTEXT_UPDATED = function(qtype, status)
      if qtype ~= nil and X2Quest:IsSagaQuest(qtype) then
        if status == "updated" then
          wnd:RefreshList()
        else
          if status == "started" then
            if X2Quest:IsExistChronicleNotifier(X2Quest:GetChronicleInfoSagaGroupType(qtype)) then
              SetNotifierDecal(0, qtype)
            end
          elseif status == "dropped" then
            RemoveNotifierDecal(0, qtype)
          end
          MakeList()
        end
      end
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    chronicleNotifierEvents[event](...)
  end)
  RegistUIEvent(wnd, chronicleNotifierEvents)
  return wnd
end
