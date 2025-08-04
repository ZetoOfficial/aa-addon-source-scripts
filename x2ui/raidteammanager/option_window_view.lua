local SetWidetTip = function(widget, tip)
  local function OnEnter(self)
    SetTooltip(tip, self)
  end
  widget:SetHandler("OnEnter", OnEnter)
end
function SetViewOfRaidOptionFrame(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local offset = sideMargin
  local window = CreateSubOptionWindow(id, parent)
  window:AddAnchor("TOPRIGHT", parent, "TOPLEFT", 0, 0)
  local section = {}
  local sectionHeight = {
    45,
    62,
    40
  }
  for i = 1, 3 do
    section[i] = CreateEmptyWindow(string.format("section[%d]", i), window)
    section[i]:Show(true)
    section[i]:SetHeight(sectionHeight[i])
    section[i]:AddAnchor("TOPLEFT", window, sideMargin, offset)
    section[i]:AddAnchor("TOPRIGHT", window, -sideMargin, offset)
    offset = offset + sectionHeight[i] + sideMargin / 2
  end
  local left_inset = sideMargin / 2 - 5
  local raidModeTitle = window:CreateChildWidget("label", "raidModeTitle", 0, false)
  raidModeTitle:SetHeight(20)
  raidModeTitle:SetText(locale.raid.setMode)
  raidModeTitle:AddAnchor("TOPLEFT", section[1], 0, 0)
  raidModeTitle:AddAnchor("TOPRIGHT", section[1], 0, 0)
  raidModeTitle.style:SetAlign(ALIGN_LEFT)
  raidModeTitle.style:SetColorByKey("middle_brown")
  local radioItems = {
    {
      text = locale.raid.normalMode,
      value = 1
    },
    {
      text = locale.raid.simpleMode,
      value = 2
    }
  }
  local modeCheckBoxes = CreateRadioGroup("modeCheckBoxes", raidModeTitle, "horizen")
  modeCheckBoxes:SetFontColor("soft_brown")
  modeCheckBoxes:SetData(radioItems)
  modeCheckBoxes:Check(1, true)
  modeCheckBoxes:AddAnchor("TOPLEFT", raidModeTitle, "BOTTOMLEFT", 0, 5)
  window.modeCheckBoxes = modeCheckBoxes
  local raidArrayModeTitle = window:CreateChildWidget("label", "raidArrayModeTitle", 0, false)
  raidArrayModeTitle:SetHeight(20)
  raidArrayModeTitle:SetText(locale.raid.setArray)
  raidArrayModeTitle:AddAnchor("TOPLEFT", section[2], 0, 0)
  raidArrayModeTitle:AddAnchor("TOPRIGHT", section[2], 0, 0)
  raidArrayModeTitle.style:SetAlign(ALIGN_LEFT)
  raidArrayModeTitle.style:SetColorByKey("middle_brown")
  local initData = {
    textData = {
      text = locale.raid.partyVisibleToRaid,
      color = "check_button_light"
    }
  }
  local partyVisibleToRaidCheckBox = CreateCheckButton("partyVisibleToRaidCheckBox", section[2], initData)
  partyVisibleToRaidCheckBox:AddAnchor("TOPLEFT", raidArrayModeTitle, "BOTTOMLEFT", left_inset, 2)
  window.partyVisibleToRaidCheckBox = partyVisibleToRaidCheckBox
  initData.textData.text = locale.raid.invisibleRaidFrame
  local invisibleRaidFrameCheckBox = CreateCheckButton("invisibleRaidFrameCheckBox", section[2], initData)
  invisibleRaidFrameCheckBox:AddAnchor("TOPLEFT", partyVisibleToRaidCheckBox, "BOTTOMLEFT", 0, 2)
  window.invisibleRaidFrameCheckBox = invisibleRaidFrameCheckBox
  local invitationTitle = window:CreateChildWidget("label", "invitationTitle", 0, false)
  invitationTitle:SetHeight(20)
  invitationTitle:SetText(locale.raid.setInvitation)
  invitationTitle:AddAnchor("TOPLEFT", section[3], 0, 0)
  invitationTitle:AddAnchor("TOPRIGHT", section[3], 0, 0)
  invitationTitle.style:SetAlign(ALIGN_LEFT)
  invitationTitle.style:SetColorByKey("middle_brown")
  initData.textData.text = locale.raid.refuseInvitation
  local refuseInvitationCheckBox = CreateCheckButton("refuseInvitationCheckBox", section[3], initData)
  refuseInvitationCheckBox:AddAnchor("BOTTOMLEFT", section[3], left_inset, 0)
  window.refuseInvitationCheckBox = refuseInvitationCheckBox
  SetWidetTip(refuseInvitationCheckBox.textButton, X2Locale:LocalizeUiText(TOOLTIP_TEXT, "range_invite_tip"))
  offset = offset + sideMargin / 2
  window:SetExtent(215, offset)
  return window
end
