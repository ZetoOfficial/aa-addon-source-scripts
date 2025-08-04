function SetViewOfRelationshipFrame(id, parent, parentTabBtn)
  local AttachAlarmMark = function(tab)
    tab:SetTabAlarmImage(FRIEND_TAB.WAIT)
  end
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local tab = W_TAB.CreateTab("tab", parent)
  tab:AddAnchor("TOPLEFT", parent, 0, 0)
  tab:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  tab:AddTabs(locale.relationship.tabText)
  AttachAlarmMark(tab)
  CreateFriendTabWindow(tab.window[FRIEND_TAB.FRIEND])
  CreateWaitFriendTabWindow(tab.window[FRIEND_TAB.WAIT])
  CreateBlockTabWindow(tab.window[FRIEND_TAB.BLOCK])
  return parent
end
