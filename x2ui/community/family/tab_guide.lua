function CreateFamilyGuideTab(tabWindow)
  local width = tabWindow:GetWidth()
  local xInset = 10
  local mainDesc = tabWindow:CreateChildWidget("textbox", "mainDesc", 0, false)
  mainDesc:SetAutoResize(true)
  mainDesc:SetWidth(width)
  mainDesc.style:SetColorByKey("default")
  mainDesc:SetText(GetUIText(COMMON_TEXT, "family_guide_tab_main_desc"))
  mainDesc:AddAnchor("TOP", tabWindow, 0, MARGIN.WINDOW_SIDE)
  local middleTitle = tabWindow:CreateChildWidget("label", "middleTitle", 0, false)
  middleTitle:SetExtent(width, FONT_SIZE.XLARGE)
  middleTitle.style:SetColorByKey("middle_title")
  middleTitle.style:SetFontSize(FONT_SIZE.XLARGE)
  middleTitle:SetText(GetUIText(COMMON_TEXT, "making_a_family"))
  middleTitle:AddAnchor("TOP", mainDesc, "BOTTOM", 0, MARGIN.WINDOW_SIDE)
  local middleSectionWidth = width - MARGIN.WINDOW_SIDE * 2
  local guideInfo = X2Family:GetFamilyGuideInfo()
  local middleInfo = {
    {
      imgKey = "step_01",
      text = GetUIText(COMMON_TEXT, "making_a_family_step_desc_1", guideInfo.joinItemName or "")
    },
    {
      imgKey = "step_02",
      text = GetUIText(COMMON_TEXT, "making_a_family_step_desc_2", locale.family.add_family, guideInfo.slashCommand or "")
    },
    {
      imgKey = "step_01",
      text = GetUIText(COMMON_TEXT, "making_a_family_step_desc_3", guideInfo.joinItemName or "")
    },
    {
      imgKey = "step_04",
      text = GetUIText(COMMON_TEXT, "making_a_family_step_desc_4")
    }
  }
  local middleItemWidth = (middleSectionWidth - #middleInfo * xInset) / 4
  local middleInnerWidth = middleItemWidth - 20
  local iconOffset = 10
  local prev, firstMiddleItem
  local firstOffset = 25
  local function CreateMiddleItem(index, info)
    local bg = tabWindow:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new", "background")
    bg:SetTextureColor("default")
    bg:SetExtent(middleItemWidth, 200)
    if prev == nil then
      bg:AddAnchor("TOPLEFT", middleTitle, "BOTTOMLEFT", firstOffset, 10)
    else
      bg:AddAnchor("TOPLEFT", prev, "TOPRIGHT", xInset, 0)
    end
    local inner = tabWindow:CreateChildWidget("emptywidget", "inner", index, false)
    inner:AddAnchor("CENTER", bg, 0, 0)
    local icon = inner:CreateDrawable("ui/family/img_family.dds", info.imgKey, "background")
    icon:AddAnchor("TOP", inner, 0, 0)
    local textbox = inner:CreateChildWidget("textbox", "textbox", 0, false)
    textbox:SetWidth(middleInnerWidth)
    textbox:SetAutoResize(true)
    textbox:AddAnchor("TOP", icon, "BOTTOM", 0, iconOffset)
    textbox.style:SetColorByKey("default")
    textbox:SetText(info.text)
    inner:SetExtent(middleInnerWidth, icon:GetHeight() + iconOffset + textbox:GetHeight())
    prev = bg
    if firstMiddleItem == nil then
      firstMiddleItem = bg
    end
  end
  for i = 1, #middleInfo do
    CreateMiddleItem(i, middleInfo[i])
  end
  local newLineCount = 2
  local bottomOffset = 15
  local bottomItemWidth = (width - (newLineCount - 1) * xInset) / 2
  local bottomInnerWidth = bottomItemWidth - bottomOffset * 2
  local bottomBgHeight = 130
  local textboxOffset = 10
  prev = nil
  local function CreateBottomItem(index, info)
    if info.title == "" then
      return
    end
    local bottomItem = W_MODULE:Create(string.format("bottomItem[%d]", index), tabWindow, W_MODULE.TYPES.TITLE_BOX, {
      title = info.title
    }, {
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = bottomItemWidth
    })
    local textbox = bottomItem:AddModule("textbox", W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = info.text,
      [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT
    })
    if index % newLineCount == 0 then
      local height = bottomItem:GetHeight()
      local prevHeight = prev:GetHeight()
      if height > prevHeight then
        prev:SetHeight(height)
      else
        bottomItem:SetHeight(prevHeight)
      end
    end
    if prev == nil then
      bottomItem:AddAnchor("TOPLEFT", firstMiddleItem, "BOTTOMLEFT", -firstOffset, 10)
    elseif index % newLineCount == 1 then
      bottomItem:AddAnchor("TOPLEFT", prev, "BOTTOMLEFT", -bottomItem:GetWidth() - 10, 10)
    else
      bottomItem:AddAnchor("LEFT", prev, "RIGHT", 10, 0)
    end
    prev = bottomItem
  end
  local roleChangePeriod = locale.time.GetDateFormatFromSec(guideInfo.roleChangePeriod)
  local converted = locale.time.GetRemainDateToDateFormat(roleChangePeriod)
  local bottomInfo = {
    {
      title = GetUIText(COMMON_TEXT, string.format("family_guide_tab_bottom_title_1")),
      text = GetUIText(COMMON_TEXT, "family_guide_tab_bottom_desc_1", guideInfo.joinItemName or "", tostring(guideInfo.minMemberCount), tostring(guideInfo.maxMemberCount), tostring(guideInfo.minMemberCount - 1))
    },
    {
      title = GetUIText(COMMON_TEXT, string.format("family_guide_tab_bottom_title_2")),
      text = GetUIText(COMMON_TEXT, "family_guide_tab_bottom_desc_2", guideInfo.increaseItemName or "", converted)
    },
    {
      title = GetUIText(COMMON_TEXT, string.format("family_guide_tab_bottom_title_3")),
      text = GetUIText(COMMON_TEXT, "family_guide_tab_bottom_desc_3", GetUIText(COMMON_TEXT, "family_happy_life"), tostring(guideInfo.leaveDescExpPercent))
    },
    {
      title = GetUIText(COMMON_TEXT, string.format("family_guide_tab_bottom_title_4"), GetUIText(COMMON_TEXT, "living_point")),
      text = GetUIText(COMMON_TEXT, "family_guide_tab_bottom_desc_4", GetUIText(COMMON_TEXT, "family_happy_life"), GetUIText(COMMON_TEXT, "living_point"))
    }
  }
  for i = 1, #bottomInfo do
    CreateBottomItem(i, bottomInfo[i])
  end
end
