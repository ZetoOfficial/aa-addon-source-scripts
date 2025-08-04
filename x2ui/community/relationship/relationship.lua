local relationshipFrame
function CreateRelationshipFrame(id, parent, parentTabBtn)
  local frame = SetViewOfRelationshipFrame(id, parent)
  for i = 1, #frame.tab.unselectedButton do
    frame.tab.unselectedButton[i].parentTabBtn = nil
    if i == FRIEND_TAB.WAIT then
      frame.tab.unselectedButton[FRIEND_TAB.WAIT].parentAlramIcon = parentTabBtn.alarmIcon
    end
  end
  local function HideTabAlarmImage(selected)
    if selected == nil or frame.tab.unselectedButton[selected].alarmIcon == nil then
      return
    end
    frame.tab.unselectedButton[selected].alarmIcon:SetVisible(false)
    if frame.tab.unselectedButton[selected].parentAlramIcon ~= nil then
      frame.tab.unselectedButton[selected].parentAlramIcon:SetVisible(false)
    end
  end
  function frame.tab:OnTabChangedProc(selected)
    if selected == 1 then
      self.window[1]:ShowFreindTab()
    end
    HideTabAlarmImage(selected)
  end
  frame.tab:OnTabChangedProc(1)
  function parent:OnShow()
    local idx = frame.tab:GetSelectedTab()
    frame.tab:OnTabChangedProc(idx)
  end
  frame:SetHandler("OnShow", frame.OnShow)
  function parent:IsActiveTab(tabIdx)
    if frame:IsVisible() == true then
      return tabIdx == frame.tab:GetSelectedTab() and true or false
    else
      return false
    end
  end
  function parent:ShowWaitFriendAlarm(tabIdx)
    local btnCnt = #frame.tab.unselectedButton
    if tabIdx > btnCnt then
      return
    end
    if frame.tab.unselectedButton[tabIdx].parentAlramIcon ~= nil then
      frame.tab.unselectedButton[tabIdx].parentAlramIcon:SetVisible(true)
    end
    if frame.tab.unselectedButton[tabIdx].alarmIcon ~= nil then
      frame.tab.unselectedButton[tabIdx].alarmIcon:SetVisible(true)
    end
  end
  relationshipFrame = frame
  return relationshipFrame
end
