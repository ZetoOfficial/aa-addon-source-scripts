function CreateInterfaceActionBarOptionFrame(parent, subFrameIndex)
  local localePath = optionTexts.actionBar
  local useWarringText = {
    titleStr = nil,
    tooltipStr = "",
    controlStr = string.format("%s", GetCommonText("option_short_cur_resolution_warning"))
  }
  local frame = CreateOptionSubFrame(parent, subFrameIndex)
  frame:InsertNewOption("textbox", useWarringText, nil, OPTION_SLOT_WARNING_TEXT)
  frame:InsertNewOption("checkbox", localePath.useDefaultAB, nil, OIT_SHOWACTIONBAR_1)
  frame:InsertNewOption("checkbox", localePath.useExpandedFirstAB, nil, OIT_SHOWACTIONBAR_2)
  frame:InsertNewOption("checkbox", localePath.useExpandedSecondAB, nil, OIT_SHOWACTIONBAR_3)
  frame:InsertNewOption("checkbox", localePath.useExpandedThirdAB, nil, OIT_SHOWACTIONBAR_4)
  frame:InsertNewOption("checkbox", localePath.useExpandedFourthAB, nil, OIT_SHOWACTIONBAR_5)
  frame:InsertNewOption("checkbox", localePath.useExpandedFifthAB, nil, OIT_SHOWACTIONBAR_6)
  frame:InsertNewOption("checkbox", localePath.visibleSkillDuration, nil, OIT_SLOT_COOLDOWN_VISIBLE)
  return frame
end
