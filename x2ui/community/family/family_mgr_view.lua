FAMILY_TAB = {
  INFO = 1,
  HAPPY_LIFE = 2,
  MEMBER = 3,
  INTRODUCE = 4
}
function SetViewOfFamilyFrame(id, parent)
  local tab = W_TAB.CreateTab("tab", parent)
  tab:AddAnchor("TOPLEFT", parent, 0, 0)
  tab:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  local tabTexts = {}
  if X2Player:GetFeatureSet().blockFamilyContents == true then
    FAMILY_TAB.MEMBER = 2
    FAMILY_TAB.INTRODUCE = 3
    FAMILY_TAB.HAPPY_LIFE = 4
    tabTexts[FAMILY_TAB.INFO] = GetCommonText("family_info")
    tabTexts[FAMILY_TAB.MEMBER] = GetCommonText("family_member")
    tabTexts[FAMILY_TAB.INTRODUCE] = GetCommonText("family_introduce")
  else
    FAMILY_TAB.HAPPY_LIFE = 2
    FAMILY_TAB.MEMBER = 3
    FAMILY_TAB.INTRODUCE = 4
    tabTexts[FAMILY_TAB.INFO] = GetCommonText("family_info")
    tabTexts[FAMILY_TAB.HAPPY_LIFE] = GetCommonText("family_happy_life")
    tabTexts[FAMILY_TAB.MEMBER] = GetCommonText("family_member")
    tabTexts[FAMILY_TAB.INTRODUCE] = GetCommonText("family_introduce")
  end
  tab:AddTabs(tabTexts)
  CreateFamilyInfoTab(tab.window[FAMILY_TAB.INFO])
  if X2Player:GetFeatureSet().blockFamilyContents == false then
    CreateFamilyAssignmentTab(tab.window[FAMILY_TAB.HAPPY_LIFE])
  end
  ShowFamilyMemberTab(tab.window[FAMILY_TAB.MEMBER])
  CreateFamilyGuideTab(tab.window[FAMILY_TAB.INTRODUCE])
  return parent
end
