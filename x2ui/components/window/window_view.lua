function SettingWindowSkin(window)
  if window.setSkin ~= true then
    do
      local bg = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "main_bg", "background")
      bg:AddAnchor("TOPLEFT", window, -5, -5)
      bg:AddAnchor("BOTTOMRIGHT", window, 5, 5)
      local deco = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "main_bg_deco", "background")
      deco:AddAnchor("TOP", window, 0, -5)
      local width, height = deco:GetExtent()
      function window:GetDecoOriginalExtent()
        return width, height
      end
      function window:SetDecoExtent(width, height)
        deco:SetExtent(width, height)
      end
      window.setSkin = true
    end
  end
  local width, height = window:GetDecoOriginalExtent()
  local windowWidth = window:GetWidth()
  if width > windowWidth then
    local ratio = windowWidth / width
    window:SetDecoExtent(width * ratio, height * ratio)
  else
    window:SetDecoExtent(width, height)
  end
end
function GetWindowMargin(style)
  local sideMargin = 20
  local titleMargin = 50
  local bottomMargin = -65
  if style == "popup" then
    sideMargin = 20
    titleMargin = 50
    bottomMargin = -30
  elseif style == "tabWindow" then
    sideMargin = 10
    titleMargin = 50
    bottomMargin = -20
  end
  return sideMargin, titleMargin, bottomMargin
end
function SetViewOfTitleBar(id, parent, showInHud)
  local title = UIParent:CreateWidget("window", id, parent)
  title.titleStyle:SetAlign(ALIGN_CENTER)
  title:AddAnchor("TOPLEFT", parent, 0, 0)
  title:AddAnchor("TOPRIGHT", parent, 0, 0)
  title.titleStyle:SetSnap(true)
  title.titleStyle:SetFont(FONT_PATH.SUB, FONT_SIZE.XLARGE)
  local closeButton = title:CreateChildWidget("button", "closeButton", 0, true)
  if showInHud then
    title.titleStyle:SetColorByKey("tutorial_title")
    title:SetHeight(60)
    title:SetTitleInset(0, 20, 0, 0)
    closeButton:AddAnchor("TOPRIGHT", title, -5, 5)
    closeButton:SetStyle("quest_cutscene_close")
  else
    title:SetHeight(45)
    title.titleStyle:SetColorByKey("title")
    closeButton:AddAnchor("TOPRIGHT", title, 3, -3)
    closeButton:SetStyle("btn_close_default")
  end
  return title
end
function SetViewOfSubOptionWindow(id, parent)
  local window = CreateEmptyWindow(id, parent)
  window:SetSounds("dialog_common")
  CreateTooltipDrawable(window)
  local closeButton = window:CreateChildWidget("button", "closeButton", 0, true)
  closeButton:AddAnchor("TOPRIGHT", window, -5, 5)
  closeButton:SetStyle("btn_close_mini")
  return window
end
function SetViewOfSplitItemWindow(id, parent)
  local window = CreateWindow(id, parent)
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  window:SetTitle(GetUIText(COMMON_TEXT, "split_item"))
  local spinner = W_ETC.CreateSpinner("window!spinner", window, {spinnerWidth = 100, widthIncludedMaxButton = false})
  window:RegisterStack(spinner)
  window.spinner = spinner
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  window.buttonSet = buttonSet
  window:ApplyAutoHeightByStack()
  return window
end
function SetViewOfCheckGroupWindow(id, parent, info)
  local window = CreateEmptyWindow(id, parent)
  window:Show(true)
  local fixedWidth = 0
  local offsetX = 0
  local offsetY = 0
  local insetX = 4
  local height = 5
  local insetY = 21
  if info.width ~= nil and info.newLineCount ~= nil then
    window:SetWidth(info.width)
    fixedWidth = (info.width - insetX * info.newLineCount) / info.newLineCount
  else
    offsetY = 4
    if info.insetY ~= nil then
      insetY = info.insetY
    end
    if info.offsetX ~= nil then
      offsetX = info.offsetX
    end
    if info.offsetY ~= nil then
      offsetY = info.offsetY
    end
  end
  window.checks = {}
  window.subChecks = {}
  if info.menuTexts ~= nil then
    local lastCheck
    local maxHeight = 0
    for i = 1, #info.menuTexts do
      local data = {
        textData = {
          text = info.menuTexts[i]
        }
      }
      if fixedWidth > 0 then
        data.textData.autoWordwrap = true
        data.textData.fixedWidth = fixedWidth
      end
      local check = CreateCheckButton(string.format("check[%d]", i), window, data)
      check.id = i
      check:AddAnchor("TOPLEFT", window, offsetX, offsetY)
      if info.iconInfo ~= nil then
        local iconInfo = info.iconInfo[i]
        local icon = check:CreateImageDrawable(iconInfo.path, "background")
        if iconInfo.coord ~= nil then
          icon:SetTextureInfo(iconInfo.coord)
        end
        icon:AddAnchor("BOTTOMLEFT", check, "BOTTOMRIGHT", iconInfo.anchorX, iconInfo.anchorY)
        check.textButton:RemoveAllAnchors()
        check.textButton:AddAnchor("LEFT", icon, "RIGHT", 2, 1)
        check.icon = icon
      end
      if info.newLineCount ~= nil then
        if maxHeight < check:GetMaxHeight() then
          maxHeight = check:GetMaxHeight()
        end
        if i % info.newLineCount == 0 then
          offsetX = 0
          offsetY = offsetY + maxHeight + 10
          maxHeight = 0
        else
          if i == #info.menuTexts then
            offsetY = offsetY + maxHeight
          end
          offsetX = offsetX + fixedWidth + insetX
        end
      else
        offsetY = offsetY + insetY
        if info.enterCount ~= nil and i % info.enterCount == 0 then
          offsetX = offsetX + info.enterCountOffsetX
          offsetY = 4
        end
        if info.enterCount ~= nil then
          if i <= info.enterCount then
            height = height + insetY
          end
        else
          height = height + insetY
        end
      end
      window.checks[i] = check
      lastCheck = check
    end
    if lastCheck ~= nil and info.subMenuTexts ~= nil and #info.subMenuTexts ~= 0 then
      offsetY = 4
      local subOffsetX = offsetX + 18
      if info.subOffsetX ~= nil then
        subOffsetX = info.subOffsetX
      end
      for j = 1, #info.subMenuTexts do
        local subCheck = CreateCheckButton(string.format("subCheck[%d]", j), window, {
          textData = {
            text = info.subMenuTexts[j]
          }
        })
        subCheck.parentCheck = lastCheck
        subCheck:AddAnchor("TOPLEFT", lastCheck, "BOTTOMLEFT", subOffsetX, offsetY)
        if info.subIconInfo ~= nil then
          local iconInfo = info.subIconInfo[j]
          local icon = subCheck:CreateImageDrawable(iconInfo.path, "background")
          if iconInfo.coord ~= nil then
            icon:SetTextureInfo(iconInfo.coord)
          end
          icon:AddAnchor("BOTTOMLEFT", subCheck, "BOTTOMRIGHT", iconInfo.anchorX, iconInfo.anchorY)
          subCheck.textButton:RemoveAllAnchors()
          subCheck.textButton:AddAnchor("LEFT", icon, "RIGHT", 2, 1)
          subCheck.icon = icon
        end
        offsetY = offsetY + insetY
        if info.enterCount ~= nil and j % info.enterCount == 0 then
          offsetX = offsetX + 140
          offsetY = 0
        end
        if info.enterCount ~= nil then
          if j <= info.enterCount then
            height = height + insetY
          end
        else
          height = height + insetY
        end
        window.subChecks[j] = subCheck
      end
    end
    if info.newLineCount ~= nil then
      height = offsetY
    end
    window:SetHeight(height)
  end
  return window
end
function CreateHudCommonWindow(id, parent, useCloseButton)
  local window = CreateBaseWindow(id, parent, nil, useCloseButton, true)
  local bg = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "type_05", "background")
  bg:SetTextureColor("hud_bg")
  bg:AddAnchor("TOPLEFT", window, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  local decoOffset = 5
  local upperDeco = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "bg_deco_01", "background")
  upperDeco:AddAnchor("TOP", window, 0, decoOffset)
  local lowerDeco = window:CreateDrawable(TEXTURE_PATH.DEFAULT, "bg_deco_01_usd", "background")
  lowerDeco:AddAnchor("BOTTOM", window, 0, -decoOffset)
  function window:GetUpperOffset()
    return decoOffset + upperDeco:GetHeight()
  end
  function window:GetLowerOffset()
    return decoOffset + lowerDeco:GetHeight()
  end
  function window:BottomInset()
    return self:GetLowerOffset() + MARGIN.WINDOW_SIDE
  end
  return window
end
