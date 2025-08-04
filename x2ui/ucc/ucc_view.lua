function SetViewOfUCCWindow(id, parent)
  local UCC_MAX_COLOR_COUNT = 3
  local windowHeight = 592
  local window = CreateWindow(id, parent)
  window:SetTitle(GetUIText(UCC_TEXT, "title"))
  window:SetSounds("ucc")
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900), windowHeight)
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  local leftSectionWidth = 182
  local category = W_CTRL.CreateScrollListBox("category", window, window)
  category:SetExtent(leftSectionWidth, windowHeight - MARGIN.WINDOW_SIDE - MARGIN.WINDOW_TITLE)
  category:AddAnchor("TOPLEFT", window, MARGIN.WINDOW_SIDE, MARGIN.WINDOW_TITLE)
  category.content.itemStyle:SetFontSize(FONT_SIZE.LARGE)
  category.content:SetHeight(FONT_SIZE.MIDDLE)
  category.content.itemStyle:SetAlign(ALIGN_LEFT)
  category.content:SetTreeTypeIndent(true, 20, 20)
  category.content:UseChildStyle(true)
  category.content:ShowTooltip(true)
  category.content.childStyle:SetFontSize(FONT_SIZE.MIDDLE)
  category.content.childStyle:SetColorByKey("default")
  category.content:EnableSelectParent(false)
  category:SetTreeImage()
  local line = category.content:CreateSeparatorImageDrawable(TEXTURE_PATH.DEFAULT, "background")
  line:SetTextureInfo("line_01", "default")
  line:SetWidth(160, 3)
  local paletteWindow = W_PALETTE.CreatePaletteWindow("paletteWindow", window)
  paletteWindow:AddAnchor("TOPLEFT", window, "TOPRIGHT", 0, 0)
  paletteWindow.colorIndex = 1
  local colorHeaderTable = W_MODULE:Create("colorHeaderTable", window, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = 295,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4603129179135383962,
    valueAnchor = "RIGHT"
  })
  local initColor = {
    {
      r = 255,
      g = 255,
      b = 255
    },
    {
      r = 255,
      g = 10,
      b = 20
    },
    {
      r = 0,
      g = 114,
      b = 188
    }
  }
  local function GetInitColor(index)
    return initColor[index]
  end
  local colorIcons = {}
  local activatedColorIcon
  local function CreateColorIcon(id, parent, index)
    local icon = parent:CreateChildWidget("emptywidget", id, index, true)
    icon:Enable(false)
    icon:SetAlpha(4596373779694328218)
    local bg = icon:CreateDrawable(TEXTURE_PATH.UCC, "icon_color", "background")
    bg:AddAnchor("CENTER", icon, 0, 0)
    icon:SetExtent(bg:GetExtent())
    local color = GetInitColor(index)
    local function SetIconColor(newColor)
      bg:SetColor(ConvertColor(newColor.r), ConvertColor(newColor.g), ConvertColor(newColor.b), 1)
    end
    SetIconColor(color)
    function icon:SetColor(r, g, b)
      local newColor = {
        r = r,
        g = g,
        b = b
      }
      SetIconColor(newColor)
      color = newColor
    end
    function icon:GetCurrentColor()
      return color
    end
    local function OnClick(self)
      paletteWindow.colorIndex = index
      paletteWindow:SetData({color = color})
      paletteWindow:ShowPaletteWindow()
      activatedColorIcon = self
    end
    icon:SetHandler("OnClick", OnClick)
    local OnEnableChanged = function(self, enabled)
      if enabled then
        self:SetAlpha(1)
      else
        self:SetAlpha(4596373779694328218)
      end
    end
    icon:SetHandler("OnEnableChanged", OnEnableChanged)
    colorIcons[index] = icon
    return icon
  end
  colorHeaderTable:AddRow("color", {
    title = {
      string = GetUIText(UCC_TEXT, "color_pick")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
        for i = UCC_MAX_COLOR_COUNT, 1, -1 do
          local colorIcon = CreateColorIcon("colorIcon", frame, i)
          if i == UCC_MAX_COLOR_COUNT then
            colorIcon:AddAnchor("RIGHT", frame, 0, 0)
          else
            colorIcon:AddAnchor("RIGHT", frame.colorIcon[i + 1], "LEFT", -7, 0)
          end
        end
        frame:SetExtent(valueMaxWidth, frame.colorIcon[1]:GetHeight())
        return frame
      end
    }
  })
  local rightSectionWidth = 320
  local previewSection = window:CreateChildWidget("emptywidget", "previewSection", 0, false)
  previewSection:SetExtent(rightSectionWidth, rightSectionWidth)
  previewSection:AddAnchor("TOPRIGHT", window, -MARGIN.WINDOW_SIDE, 80)
  colorHeaderTable:AddAnchor("BOTTOM", previewSection, "TOP", 0, -2)
  local decoBg = previewSection:CreateDrawable(TEXTURE_PATH.RESIDENT_BG, "picture", "background")
  decoBg:AddAnchor("TOPLEFT", previewSection, 0, 0)
  decoBg:AddAnchor("BOTTOMRIGHT", previewSection, 0, 0)
  local patternSize = 256
  local patternDrawable = previewSection:CreateThreeColorDrawable(1024, 1024, "background")
  patternDrawable:SetExtent(patternSize, patternSize)
  patternDrawable:AddAnchor("CENTER", previewSection, 0, 0)
  patternDrawable:SetCoords(0, 0, 1024, 1024)
  patternDrawable:SetVisible(false)
  window.patternDrawable = patternDrawable
  local designSize = patternSize * 4602678819172646912
  designDrawable = previewSection:CreateImageDrawable(INVALID_ICON_PATH, "overlay")
  designDrawable:SetExtent(designSize, designSize)
  designDrawable:AddAnchor("CENTER", patternDrawable, 0, 0)
  designDrawable:SetVisible(false)
  designDrawable:SetSRGB(true)
  window.designDrawable = designDrawable
  local textbox = W_MODULE:Create("textbox", window, W_MODULE.TYPES.TEXTBOX, nil, {
    [W_MODULE.ATTRIBUTE.WIDTH] = rightSectionWidth
  })
  textbox:AddAnchor("TOP", previewSection, "BOTTOM", 0, 10)
  function window:ChangeDescription(categoryDesc)
    textbox:SetData({
      [W_MODULE.ATTRIBUTE.TEXT] = F_TEXT.SetEnterString(categoryDesc, GetUIText(COMMON_TEXT, "ucc_exception"), 2)
    })
  end
  local selectedPatternType = 0
  local selectedPatternInfo
  local selectedDesignType = 0
  local userSmapleIndex = 0
  local userSampleHighlighedImg
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET, nil, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = rightSectionWidth
  })
  buttonSet:AddAnchor("BOTTOMRIGHT", window, -MARGIN.WINDOW_SIDE, -MARGIN.WINDOW_SIDE)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    [W_MODULE.ATTRIBUTE.ENABLE] = false
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window.buttonSet = buttonSet
  local function UpdateOkButton()
    local enable = selectedDesignType ~= 0 or userSampleHighlighedImg == nil and true or userSampleHighlighedImg:IsVisible()
    buttonSet:UpdateButton("ok", {
      [W_MODULE.ATTRIBUTE.ENABLE] = enable
    })
  end
  function window:GetPatternColors()
    local colors = {}
    for i = 1, #colorIcons do
      table.insert(colors, colorIcons[i]:GetCurrentColor())
    end
    return colors
  end
  function window:EnablePatternColors(colorMax)
    for i = 1, #colorIcons do
      colorIcons[i]:Enable(i <= colorMax)
    end
    if paletteWindow:IsVisible() then
      paletteWindow:HidePaletteWindow()
    end
  end
  local function SetPattern(patternInfo)
    patternDrawable:SetVisible(false)
    for i = 1, #colorIcons do
      colorIcons[i]:Enable(false)
    end
    if patternInfo == nil then
      return
    end
    local colors = window:GetPatternColors()
    if colors == nil then
      return
    end
    patternDrawable:ChangeImageFile(patternInfo.type)
    patternDrawable:ChangeColor3(colors[3].r, colors[3].g, colors[3].b)
    patternDrawable:ChangeColor2(colors[2].r, colors[2].g, colors[2].b)
    patternDrawable:ChangeColor1(colors[1].r, colors[1].g, colors[1].b)
    patternDrawable:SetVisible(true)
    for i = 1, #colorIcons do
      colorIcons[i]:Enable(i <= patternInfo.colorCount)
    end
    if paletteWindow:IsVisible() then
      paletteWindow:HidePaletteWindow()
    end
  end
  local SetDesign = function(designInfo, userSample)
    designDrawable:SetVisible(false)
    if designInfo == nil then
      return
    end
    local path = designInfo.texturePath
    if userSample then
      local visible = designDrawable:SetTgaTexture(path)
      if not visible then
        AddMessageToSysMsgWindow(GetUIText(UCC_TEXT, "ucc_format_invalid"))
      end
    else
      designDrawable:SetTexture(path)
    end
    designDrawable:SetVisible(true)
  end
  local inset = 15
  local iconGroupWidth = window:GetWidth() - leftSectionWidth - rightSectionWidth - MARGIN.WINDOW_SIDE * 2 - inset * 2
  local iconSize = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_48)
  local function GetEmblemInfo(info, clickFunc)
    return {
      [W_MODULE.ATTRIBUTE.ICON_SIZE] = iconSize,
      newLineCount = 5,
      iconType = "ucc",
      iconInfo = info,
      [W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON] = {use = true, type = "ucc"},
      [W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] = clickFunc
    }
  end
  local initData = {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = iconGroupWidth,
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.CONTENT_HEIGHT] = iconSize * 3 + 10
  }
  local patternIconGroupInfo = {}
  local patterns = X2Ucc:GetPatterns()
  for i, v in ipairs(patterns) do
    table.insert(patternIconGroupInfo, {info = v})
  end
  local patternTitleBox = W_MODULE:Create("pattern", window, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(UCC_TEXT, "pattern_title")
    },
    iconGroupInfo = GetEmblemInfo(patternIconGroupInfo, function(arg, index, info)
      if arg ~= "LeftButton" then
        return
      end
      selectedPatternInfo = info
      selectedPatternType = info.type
      SetPattern(info)
      UpdateOkButton()
    end)
  }, initData)
  patternTitleBox:AddAnchor("TOPLEFT", category, "TOPRIGHT", inset, 0)
  local disablePatternBtn = patternTitleBox:CreateChildWidget("button", "disablePatternBtn", 0, false)
  ApplyButtonSkin(disablePatternBtn, BUTTON_BASIC.REMOVE)
  disablePatternBtn:AddAnchor("TOPRIGHT", patternTitleBox, -4, 4)
  local function ClearPattern()
    patternTitleBox:ClearPartially(W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON)
    patternDrawable:SetVisible(false)
    window:EnablePatternColors(0)
    selectedPatternType = 0
    selectedPatternInfo = nil
    UpdateOkButton()
  end
  ButtonOnClickHandler(disablePatternBtn, ClearPattern)
  local function ShowUserSampleHighlighedImg(show)
    userSampleHighlighedImg:SetVisible(show)
  end
  local designTitleBox = W_MODULE:Create("designTitleBox", window, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(UCC_TEXT, "sample_title")
    },
    iconGroupInfo = GetEmblemInfo(nil, function(arg, index, info)
      if arg ~= "LeftButton" then
        return
      end
      selectedDesignType = info.type
      ShowUserSampleHighlighedImg(false)
      SetDesign(info, false)
      UpdateOkButton()
    end)
  }, initData)
  designTitleBox:AddAnchor("TOP", patternTitleBox, "BOTTOM", 0, 2)
  function window:UpdateDesigns(info)
    local data = designTitleBox:GetData()
    data.iconGroupInfo.iconInfo = info
    designTitleBox:SetData(data)
  end
  local disableDesignBtn = designTitleBox:CreateChildWidget("button", "disableDesignBtn", 0, false)
  ApplyButtonSkin(disableDesignBtn, BUTTON_BASIC.REMOVE)
  disableDesignBtn:AddAnchor("TOPRIGHT", designTitleBox, -4, 4)
  local function ClearDesign()
    designTitleBox:ClearPartially(W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON)
    designDrawable:SetVisible(false)
    ShowUserSampleHighlighedImg(false)
    selectedDesignType = 0
    UpdateOkButton()
  end
  ButtonOnClickHandler(disableDesignBtn, ClearDesign)
  local OnEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "not_use"), self)
  end
  disablePatternBtn:SetHandler("OnEnter", OnEnter)
  disableDesignBtn:SetHandler("OnEnter", OnEnter)
  function window:GetTypes()
    if selectedDesignType == 0 and not userSampleHighlighedImg:IsVisible() then
      return
    end
    return {
      pattern = selectedPatternType,
      design = selectedDesignType,
      userSampleIndex = userSampleHighlighedImg:IsVisible() and userSampleIndex or 0
    }
  end
  local uccUploadBlock = X2Player:GetFeatureSet().uccUploadBlock
  if not uccUploadBlock then
    do
      local userSampleSection = window:CreateChildWidget("emptywidget", "userSampleSection", 0, true)
      userSampleSection:AddAnchor("TOPLEFT", designTitleBox, "BOTTOMLEFT", 0, 10)
      local inset = 5
      local size = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_48)
      local userSample = CreateIconButton("userSample", userSampleSection)
      userSample:AddAnchor("LEFT", userSampleSection, inset, 0)
      userSample:SetExtent(size, size)
      local samplePath
      function userSample:OnClickProc(arg)
        if arg ~= "LeftButton" then
          return
        end
        if samplePath == nil then
          return
        end
        ClearDesign()
        SetDesign({texturePath = samplePath}, true)
        ShowUserSampleHighlighedImg(true)
        UpdateOkButton()
      end
      userSampleSection:SetExtent(iconGroupWidth, userSample:GetHeight())
      userSampleHighlighedImg = F_TEXTURE.CreateIconHighlight(userSample, "ucc")
      local icon = userSample:CreateDrawable(TEXTURE_PATH.UCC, "icon_user_upload", "artwork")
      icon:AddAnchor("CENTER", userSample, 0, 0)
      local supportFileName = "ucc.png"
      local offset = 7
      local textbox = userSampleSection:CreateChildWidget("textbox", "textbox", 0, false)
      textbox:SetWidth(iconGroupWidth - userSample:GetWidth() - offset - inset)
      textbox:SetAutoResize(true)
      textbox:AddAnchor("LEFT", userSample, "RIGHT", offset, 0)
      textbox.style:SetColorByKey("default")
      textbox.style:SetAlign(ALIGN_LEFT)
      textbox:SetText(GetUIText(COMMON_TEXT, "ucc_user_sample_standard", string.format("%s%s", X2Ucc:GetUccUserDirectoryPath(), supportFileName)))
      function window:InitUserSample()
        userSampleIndex = 0
        for i = 1, X2Ucc:GetFgUserCount() do
          if userSampleIndex == 0 and X2Ucc:GetFgUserPath(i) == supportFileName then
            userSampleIndex = i
          end
        end
        if userSampleIndex ~= 0 then
          samplePath = X2Ucc:GetFgUserPath(userSampleIndex)
          if samplePath ~= nil then
            icon:SetTgaTexture(samplePath)
            userSample:Enable(true)
          else
            userSample:Enable(false)
          end
        end
      end
    end
  end
  function paletteWindow:OkProc(color)
    activatedColorIcon:SetColor(color.r, color.g, color.b)
    SetPattern(selectedPatternInfo)
  end
  return window
end
