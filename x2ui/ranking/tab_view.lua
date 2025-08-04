local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
function SetViewOfRankTab(parent, tabCode, idx)
  local widget = parent:CreateChildWidget("emptywidget", "rankTab", idx, false)
  local rankInfos = X2Rank:BuildRankTabInfo(tabCode)
  local tabNameBg = widget:CreateDrawable(TEXTURE_PATH.DEFAULT, "enchant_title_bg", "background")
  tabNameBg:AddAnchor("TOPLEFT", widget, 0, 5)
  local tabName = widget:CreateChildWidget("label", "tabName", 0, true)
  tabName:AddAnchor("LEFT", tabNameBg, 20, 0)
  tabName:SetText(GetCommonText(tabCode))
  tabName:SetAutoResize(true)
  tabName:SetHeight(FONT_SIZE.LARGE)
  tabName.style:SetFontSize(FONT_SIZE.LARGE)
  tabName.style:SetAlign(ALIGN_LEFT)
  tabName.style:SetColorByKey("default")
  local upperFrame = CreateUpperFrame("upperFrame", widget)
  upperFrame:AddAnchor("TOPLEFT", widget, 0, 40)
  local snapshotFrames = CreateSnapshotFrames(rankInfos, widget)
  for i = 1, #snapshotFrames do
    snapshotFrames[i]:AddAnchor("TOP", upperFrame, "BOTTOM", 0, 5)
  end
  if #rankInfos > 1 then
    local comboData = {}
    for i = 1, #rankInfos do
      local rankInfo = rankInfos[i]
      local data = {
        text = rankInfo.rankName,
        value = i
      }
      table.insert(comboData, data)
    end
    local subRankCombo = W_CTRL.CreateComboBox("subRankCombo", widget)
    subRankCombo:SetWidth(250)
    subRankCombo:AddAnchor("TOPRIGHT", widget, "TOPRIGHT", -5, 5)
    subRankCombo:AppendItems(comboData, false)
    local subRankLabel = widget:CreateChildWidget("label", "subRankLabel", 0, false)
    subRankLabel:SetAutoResize(true)
    subRankLabel:SetHeight(FONT_SIZE.LARGE)
    subRankLabel.style:SetFontSize(FONT_SIZE.LARGE)
    subRankLabel:AddAnchor("RIGHT", subRankCombo, "LEFT", -5, 0)
    subRankLabel:SetText(GetUIText(COMMON_TEXT, "detail_rank"))
    subRankLabel.style:SetColorByKey("default")
    widget.rankCombo = subRankCombo
  end
  local snapshotTime = widget:CreateChildWidget("label", "snapshotTime", 0, false)
  snapshotTime:SetAutoResize(true)
  snapshotTime:SetHeight(FONT_SIZE.MIDDLE)
  snapshotTime:AddAnchor("TOPLEFT", snapshotFrames[1], "BOTTOMLEFT", 0, 10)
  snapshotTime.style:SetColorByKey("default")
  local guideIcon = W_ICON.CreateGuideIconWidget(widget)
  guideIcon:AddAnchor("TOPLEFT", snapshotTime, "BOTTOMLEFT", 0, 3)
  local function OnEnterGuideIcon(self)
    SetTooltip(guideIcon.tooltip or nil, self)
  end
  guideIcon:SetHandler("OnEnter", OnEnterGuideIcon)
  local guideTip = widget:CreateChildWidget("label", "guideTip", 0, false)
  guideTip:SetExtent(300, FONT_SIZE.MIDDLE)
  guideTip:AddAnchor("LEFT", guideIcon, "RIGHT", 5, 0)
  guideTip:SetText(GetUIText(COMMON_TEXT, "ranking_information"))
  guideTip:SetAutoResize(true)
  guideTip.style:SetColorByKey("gray")
  widget.rankInfos = rankInfos
  widget.upperFrame = upperFrame
  widget.snapshotFrames = snapshotFrames
  widget.snapshotTime = snapshotTime
  widget.guideIcon = guideIcon
  widget.guideTip = guideTip
  return widget
end
