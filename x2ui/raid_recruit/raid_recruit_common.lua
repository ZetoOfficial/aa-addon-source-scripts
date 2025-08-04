function GetRiadJoinTextList(withToolTip)
  local radioItems = {
    {
      text = GetCommonText("raid_join_auto"),
      tooltip = withToolTip == true and GetCommonText("raid_join_auto_explain") or nil,
      value = 1
    },
    {
      text = GetCommonText("raid_join_manual"),
      tooltip = withToolTip == true and GetCommonText("raid_join_manual_explain") or nil,
      value = 2
    }
  }
  return radioItems
end
