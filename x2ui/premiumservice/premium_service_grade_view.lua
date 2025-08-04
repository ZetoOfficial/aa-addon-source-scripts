function CreatePremiumPointStatusBar(id, parent, guideAnchorTarget)
  local gradePointTable = X2PremiumService:GetPremiumGradePoint()
  local maxGrade = X2PremiumService:GetPremiumMaxGrade()
  local frame = parent:CreateChildWidget("emptywidget", id, 0, false)
  frame:Show(true)
  local progressBg = frame:CreateDrawable(TEXTURE_PATH.PREMIUM_SERVICE_GRADE_PROGRESS_BAR, "graph_bg", "background")
  progressBg:AddAnchor("CENTER", frame, 0, 0)
  frame:SetExtent(progressBg:GetWidth(), progressBg:GetHeight() + 40)
  local guideIcon = W_ICON.CreateGuideIconWidget(frame)
  if guideAnchorTarget ~= nil then
    guideIcon:AddAnchor("RIGHT", guideAnchorTarget, -15, 0)
  else
    guideIcon:AddAnchor("BOTTOMRIGHT", progressBg, "TOPRIGHT", 0, 0)
  end
  local OnEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "premium_point_guide_tooltip_custom"), self)
  end
  guideIcon:SetHandler("OnEnter", OnEnter)
  local offsets = {}
  for i = PG_PREMIUM_1, maxGrade do
    local index = i - 1
    local textureData = UIParent:GetTextureData(TEXTURE_PATH.PREMIUM_SERVICE_GRADE_PROGRESS_BAR, string.format("grade_line_%d", index))
    if textureData ~= nil and textureData.offset ~= nil then
      local offset = textureData.offset
      offsets[index] = offset[1] * 4612474148362177741
      local verticalLine = frame:CreateDrawable(TEXTURE_PATH.PREMIUM_SERVICE_GRADE_PROGRESS_BAR, "line", "background")
      verticalLine:AddAnchor("LEFT", progressBg, offset[1] * 4612474148362177741, offset[2])
      local pointIcon = frame:CreateDrawable(TEXTURE_PATH.PREMIUM_SERVICE_GRADE_PROGRESS_BAR, "point_color", "background")
      pointIcon:SetTextureColor(string.format("step_%d", index))
      pointIcon:AddAnchor("BOTTOM", verticalLine, "TOP", 0, 0)
      local pointLabel = frame:CreateChildWidget("label", "progressgradepointlabel", index, true)
      pointLabel:SetHeight(FONT_SIZE.SMALL)
      pointLabel:SetAutoResize(true)
      pointLabel.style:SetFontSize(FONT_SIZE.SMALL)
      pointLabel.style:SetColorByKey("default")
      pointLabel:SetText(tostring(gradePointTable[index]))
      pointLabel:AddAnchor("LEFT", pointIcon, "RIGHT", 2, 0)
      local gradeNameLabel = frame:CreateChildWidget("label", "gradeNameLabel", index, true)
      gradeNameLabel:SetHeight(FONT_SIZE.LARGE)
      gradeNameLabel:SetAutoResize(true)
      gradeNameLabel.style:SetFontSize(FONT_SIZE.LARGE)
      gradeNameLabel.style:SetColorByKey("middle_title")
      gradeNameLabel:SetText(locale.premium.grade(tostring(index)))
      gradeNameLabel:AddAnchor("TOPLEFT", verticalLine, "BOTTOMLEFT", 5, 5)
    end
  end
  local statusBar = frame:CreateChildWidget("statusbar", "statusBar", 0, true)
  statusBar:SetExtent(progressBg:GetWidth() - 2, progressBg:GetHeight() - 2)
  statusBar:AddAnchor("CENTER", progressBg, 0, 0)
  statusBar:SetBarTexture(TEXTURE_PATH.PREMIUM_SERVICE_GRADE_PROGRESS_BAR, "artwork")
  statusBar:SetBarTextureByKey("graph_color")
  local statusBarWidth = statusBar:GetWidth()
  statusBar:SetMinMaxValues(0, statusBarWidth)
  local function GetMyGrade(point)
    for i, v in ipairs(gradePointTable) do
      if point == v then
        return i
      end
    end
    return maxGrade
  end
  function frame:SetProgressValue(point)
    if #offsets == 0 then
      return
    end
    local convertedValue = 0
    local myGrade = GetMyGrade(point)
    if myGrade ~= 0 then
      if myGrade ~= maxGrade then
        local nextGradeOffset = offsets[myGrade + 1] or statusBarWidth
        local myOffset = offsets[myGrade]
        local curGradeStart = gradePointTable[myGrade]
        local nextGradeStart = gradePointTable[myGrade + 1]
        convertedValue = nextGradeOffset
      else
        myGrade = maxGrade - 1
        convertedValue = statusBarWidth
      end
    end
    statusBar:SetValue(convertedValue)
    statusBar:SetBarColorByKey(string.format("step_%d", myGrade))
  end
  local OnEnter = function(self)
    SetTargetAnchorTooltip(string.format("%s %s", locale.premium.my_premium_point, tostring(X2PremiumService:GetPremiumPoint())), "BOTTOMLEFT", self, "TOPLEFT", tonumber(self:GetValue()), 0)
  end
  statusBar:SetHandler("OnEnter", OnEnter)
  frame:SetProgressValue(X2PremiumService:GetPremiumPoint())
  return frame
end
