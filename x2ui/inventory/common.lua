MAX_EXTEND_TAB = 4
function GetInventoryTabIconMaxCount()
  return 18
end
function GetInventoryTabIconKey(index)
  if index > GetInventoryTabIconMaxCount() then
    return
  end
  return string.format("tab_icon_%02d_df", index)
end
function SetGuideTooltipIncludeItemGrade(target, upperStr)
  local function CreateGuideToolip()
    local tooltip = target:CreateChildWidget("emptywidget", "tooltip", 0, false)
    tooltip:SetExtent(500, 500)
    CreateTooltipDrawable(tooltip)
    local upperSection = tooltip:CreateChildWidget("textbox", "upperSection", 0, true)
    upperSection:SetExtent(DEFAULT_SIZE.TOOLTIP_MAX_WIDTH, 300)
    upperSection:AddAnchor("TOPLEFT", tooltip, 15, 15)
    upperSection.style:SetAlign(ALIGN_LEFT)
    upperSection:SetAutoResize(true)
    upperSection:SetText(upperStr)
    local longestWidth = math.min(upperSection:GetLongestLineWidth() + 5, DEFAULT_SIZE.TOOLTIP_MAX_WIDTH)
    upperSection:SetWidth(longestWidth)
    local upperWidth, upperHeight = upperSection:GetExtent()
    local lowerSection = tooltip:CreateChildWidget("emptywidget", "lowerSection", 0, true)
    lowerSection:SetWidth(upperSection:GetWidth())
    lowerSection:AddAnchor("TOPLEFT", upperSection, "BOTTOMLEFT", 0, 15)
    local title = lowerSection:CreateChildWidget("label", "title", 0, true)
    title:SetAutoResize(true)
    title:SetHeight(FONT_SIZE.MIDDLE)
    title:SetText(GetUIText(COMMON_TEXT, "item_grade"))
    title.style:SetAlign(ALIGN_LEFT)
    title:AddAnchor("TOPLEFT", lowerSection, 0, 0)
    title.style:SetColorByKey("soft_yellow")
    local lowerSectionChild = {}
    local leftDrawable = lowerSection:CreateDrawable(TEXTURE_PATH.INVENTORY_GRADE, "left", "background")
    leftDrawable:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, 8)
    table.insert(lowerSectionChild, leftDrawable)
    local grades = X2Item:NoPoorGradeTypes(1)
    local leftTexts = ""
    local rightTexts = ""
    local AddText = function(originalText, gradeText)
      if originalText == "" then
        return gradeText
      else
        return string.format([[
%s
%s]], originalText, gradeText)
      end
    end
    for i = 1, #grades do
      local grade = grades[i]
      local gradeText = X2Item:GradeName(grade)
      local gradeColor = F_COLOR.SetHexFormatToGradeColor(X2Item:GradeColor(grade))
      if i == 1 then
        gradeColor = F_COLOR.SetHexFormatToGradeColor(X2Item:GradeColor(0))
      end
      if i % 2 == 0 then
        rightTexts = AddText(rightTexts, string.format("%s%s|r", gradeColor, gradeText))
      else
        leftTexts = AddText(leftTexts, string.format("%s%s|r", gradeColor, gradeText))
      end
    end
    local inset = inventoryLocale.guideInset
    local leftText = lowerSection:CreateChildWidget("textbox", "leftText", 0, true)
    leftText:SetWidth(500)
    leftText:SetText(leftTexts)
    leftText:SetInset(inset[1], inset[2], inset[3], inset[4])
    leftText:SetLineSpace(UIParent:GetEtcValue("inventory_guide_line_space"))
    leftText.style:SetAlign(ALIGN_LEFT)
    leftText:SetExtent(leftText:GetLongestLineWidth() + 5, leftText:GetTextHeight())
    leftText:AddAnchor("TOPLEFT", leftDrawable, "TOPRIGHT", 5, 7)
    table.insert(lowerSectionChild, leftText)
    local rightDrawable = lowerSection:CreateDrawable(TEXTURE_PATH.INVENTORY_GRADE, "right", "background")
    table.insert(lowerSectionChild, rightDrawable)
    local rightText = lowerSection:CreateChildWidget("textbox", "rightText", 0, true)
    rightText:SetWidth(500)
    rightText:SetText(rightTexts)
    rightText:SetInset(inset[1], inset[2], inset[3], inset[4])
    rightText:SetLineSpace(UIParent:GetEtcValue("inventory_guide_line_space"))
    rightText.style:SetAlign(ALIGN_LEFT)
    rightText:SetExtent(rightText:GetLongestLineWidth() + 5, rightText:GetTextHeight())
    rightText:AddAnchor("TOPLEFT", rightDrawable, "TOPRIGHT", 5, 7)
    table.insert(lowerSectionChild, rightText)
    lowerSection:SetHeight(leftDrawable:GetHeight() + title:GetHeight() + 15)
    local width = leftDrawable:GetWidth() + leftText:GetWidth() + rightDrawable:GetWidth() + rightText:GetWidth() + 25
    if upperWidth < width then
      lowerSection:SetWidth(width)
      local offset = leftDrawable:GetWidth() + leftText:GetWidth() + 20
      rightDrawable:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", offset, 8)
    else
      local offset = (lowerSection:GetWidth() - leftDrawable:GetWidth() - rightDrawable:GetWidth() - leftText:GetWidth() - rightText:GetWidth()) / 2
      rightDrawable:AddAnchor("TOPLEFT", leftText, "TOPRIGHT", offset, -7)
    end
    local function GetWidth()
      local lowerWidth = 0
      for i = 1, #lowerSectionChild do
        lowerWidth = lowerWidth + lowerSectionChild[i]:GetWidth()
      end
      lowerWidth = lowerWidth + 35
      if lowerWidth < upperWidth then
        return upperWidth + 30
      else
        return lowerWidth + 20
      end
    end
    local function GetHeight()
      return upperHeight + lowerSection:GetHeight() + 40
    end
    tooltip:SetExtent(GetWidth(), GetHeight())
    return tooltip
  end
  local function OnEnter(self)
    if target.tooltip == nil then
      target.tooltip = CreateGuideToolip(self, upperStr)
    else
      target.tooltip:Show(true)
    end
    SetDefaultTooltipAnchor(target, target.tooltip)
  end
  target:SetHandler("OnEnter", OnEnter)
  local function OnLeave()
    target.tooltip:Show(false)
  end
  target:SetHandler("OnLeave", OnLeave)
end
function UpdateSlot(slot, itemInfo, useLookType)
  if itemInfo ~= nil then
    local type = useLookType ~= nil and itemInfo.lookType or itemInfo.itemType
    slot:SetInfo(itemInfo)
  else
    slot:Init()
  end
end
