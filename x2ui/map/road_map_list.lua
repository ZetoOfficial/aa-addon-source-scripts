function UpdateRoadmapAnchor(file)
  if roadmapFrame == nil then
    return
  end
  optionInfo = X2:GetRoadmapOptionUiData()
  if optionInfo == nil then
    optionInfo = {}
  end
  if optionInfo.npcShow ~= nil then
    roadmapFrame.subOptionBtn.wnd.chkNpcShow:SetChecked(optionInfo.npcShow, true)
  end
  if optionInfo.sextantShow ~= nil then
    roadmapFrame.subOptionBtn.wnd.chkSextantShow:SetChecked(optionInfo.sextantShow, true)
  end
  SetPlayerToCenterForRoadMap()
end
