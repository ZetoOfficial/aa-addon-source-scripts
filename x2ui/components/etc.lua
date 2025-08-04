W_ETC = {}
F_ETC = {}
function W_ETC.CreatePeriodWidget(id, parent, anchorPoint, customKeys)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
  frame:SetExtent(100, FONT_SIZE.LARGE)
  if anchorPoint == nil then
    anchorPoint = "LEFT"
  end
  local periodLabel = frame:CreateChildWidget("label", "periodLabel", 0, false)
  periodLabel:SetAutoResize(true)
  periodLabel:SetHeight(FONT_SIZE.LARGE)
  periodLabel.style:SetFontSize(FONT_SIZE.LARGE)
  periodLabel.style:SetColorByKey("middle_title")
  local icon = W_ICON.CreateTextBadge("icon", frame, {
    info = {
      ongoing = {
        text = GetUIText(COMMON_TEXT, "ongoing"),
        colorKey = "green"
      },
      waiting = {
        text = GetUIText(COMMON_TEXT, "waiting"),
        colorKey = "orange"
      },
      ended = {
        text = GetUIText(COMMON_TEXT, "period_ended"),
        colorKey = "red"
      },
      scheduled = {
        text = GetUIText(COMMON_TEXT, "period_scheduled"),
        colorKey = "orange"
      },
      done = {
        text = GetUIText(COMMON_TEXT, "period_done"),
        colorKey = "gray"
      }
    },
    fontSize = GetLayoutSetComponents().periodBadgeFontSize
  })
  local inProgressLabel = frame:CreateChildWidget("label", "inProgressLabel", 0, false)
  inProgressLabel:SetAutoResize(true)
  inProgressLabel:SetHeight(FONT_SIZE.LARGE)
  inProgressLabel.style:SetFontSize(FONT_SIZE.LARGE)
  if anchorPoint == "LEFT" then
    periodLabel:AddAnchor("LEFT", frame, 0, 0)
    icon:AddAnchor("LEFT", periodLabel, "RIGHT", 3, 1)
    inProgressLabel:AddAnchor("LEFT", periodLabel, "RIGHT", 3, 1)
  else
    inProgressLabel:AddAnchor("RIGHT", frame, 0, 0)
    icon:AddAnchor("RIGHT", frame, 0, 0)
    periodLabel:AddAnchor("RIGHT", icon, "LEFT", -3, -1)
  end
  local showStatusIcon = true
  local keys = {}
  if customKeys == nil then
    keys.inProgress = "ongoing"
    keys.ended = "ended"
  else
    keys.inProgress = customKeys.inProgress
    keys.ended = customKeys.ended
  end
  function frame:ShowStatusIcon(show)
    showStatusIcon = show
  end
  function frame:SetPeriod(periodStr, inProgress, existEnded)
    local key = ""
    local color = "middle_title"
    if inProgress then
      key = keys.inProgress
    else
      key = keys.ended
      if existEnded then
        color = "gray"
      end
    end
    local width = 0
    if showStatusIcon then
      icon:Set(key)
      width = icon:GetWidth() + 3
    else
      icon:ResetWidth()
    end
    icon:Show(showStatusIcon)
    if periodStr ~= nil then
      periodLabel:SetText(periodStr)
      width = width + periodLabel:GetWidth()
    end
    periodLabel.style:SetColorByKey(color)
    self:SetWidth(width)
  end
  function frame:SetPeriodWithCheckProgress(startTime, endTime, startFilter, endFilter, doneCheckFunc)
    if startFilter == nil then
      startFilter = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
    end
    if endFilter == nil then
      endFilter = FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
    end
    local str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "period"), locale.common.from_to(locale.time.GetDateToDateFormat(startTime, startFilter), locale.time.GetDateToDateFormat(endTime, endFilter)))
    periodLabel:SetText(str)
    self.doneCheckFunc = doneCheckFunc
    local function Done()
      icon:Set("done")
    end
    local function CheckProgressState()
      if self.doneCheckFunc ~= nil and self:doneCheckFunc() then
        Done()
        return
      end
      local curTime = X2Time:GetServerTime()
      local compare1 = X2Time:CompareTime(startTime, curTime)
      local compare2 = X2Time:CompareTime(curTime, endTime)
      local key
      if compare1 == 0 or compare1 == 1 and compare2 == 1 then
        key = "ongoing"
      elseif compare2 == -1 or compare2 == 0 then
        key = "ended"
      else
        key = "scheduled"
      end
      icon:Set(key)
    end
    CheckProgressState()
  end
  return frame
end
function W_ETC.CreateScoreBoardGuageSection(id, parent, width)
  if width == nil then
    width = parent:GetWidth()
  end
  local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
  frame:SetExtent(width, 100)
  frame:AddAnchor("TOP", parent, 0, 0)
  local leftTeamName = frame:CreateChildWidget("label", "leftTeamName", 0, true)
  leftTeamName:SetAutoResize(true)
  leftTeamName:SetExtent(150, FONT_SIZE.LARGE)
  leftTeamName.style:SetFontSize(FONT_SIZE.LARGE)
  leftTeamName.style:SetAlign(ALIGN_LEFT)
  leftTeamName:SetInset(MARGIN.WINDOW_SIDE / 4609434218613702656, 0, 0, 0)
  leftTeamName.style:SetColorByKey("battlefield_blue")
  local bg = CreateContentBackground(leftTeamName, "TYPE7", "black", "artwork")
  bg:SetTextureInfo("type_07_reverse")
  bg:SetExtent(300, 39)
  bg:AddAnchor("LEFT", leftTeamName, -10, 2)
  leftTeamName.bg = bg
  local rightTeamName = frame:CreateChildWidget("label", "rightTeamName", 0, true)
  rightTeamName:SetAutoResize(true)
  rightTeamName:SetExtent(150, FONT_SIZE.LARGE)
  rightTeamName.style:SetFontSize(FONT_SIZE.LARGE)
  rightTeamName.style:SetAlign(ALIGN_RIGHT)
  rightTeamName:SetInset(0, 0, MARGIN.WINDOW_SIDE / 4609434218613702656, 0)
  rightTeamName.style:SetColorByKey("battlefield_red")
  local bg = CreateContentBackground(rightTeamName, "TYPE7", "black", "artwork")
  bg:SetExtent(300, 39)
  bg:AddAnchor("RIGHT", rightTeamName, 10, 2)
  rightTeamName.bg = bg
  local totalKillScore = frame:CreateChildWidget("label", "totalKillScore", 0, true)
  totalKillScore:SetAutoResize(true)
  totalKillScore:SetExtent(50, FONT_SIZE.SMALL)
  totalKillScore.style:SetFontSize(FONT_SIZE.SMALL)
  local bg = totalKillScore:CreateDrawable(TEXTURE_PATH.BATTLEFIELD_SCOREBOARD, "total_kill_score_bg", "background")
  bg:SetExtent(4642278829958627328, 39)
  bg:AddAnchor("CENTER", totalKillScore, 0, 5)
  local leftScore = frame:CreateChildWidget("label", "leftScore", 0, true)
  leftScore:SetAutoResize(true)
  leftScore:SetHeight(FONT_SIZE.XLARGE)
  leftScore:AddAnchor("RIGHT", totalKillScore, "LEFT", -MARGIN.WINDOW_SIDE / 2, -2)
  leftScore.style:SetFontSize(FONT_SIZE.XLARGE)
  leftScore.style:SetColorByKey("battlefield_blue")
  local rightScore = frame:CreateChildWidget("label", "rightScore", 0, true)
  rightScore:SetAutoResize(true)
  rightScore:SetHeight(FONT_SIZE.XLARGE)
  rightScore:AddAnchor("LEFT", totalKillScore, "RIGHT", MARGIN.WINDOW_SIDE / 2, -2)
  rightScore.style:SetFontSize(FONT_SIZE.XLARGE)
  rightScore.style:SetColorByKey("battlefield_red")
  local gauge = W_BAR.CreateDoubleGauge("gauge", frame)
  gauge:SetExtent(frame:GetWidth(), 8)
  gauge:AddAnchor("BOTTOM", frame, 0, 0)
  gauge:SetLayout("big")
  frame.gauge = gauge
  local gaugeLeftDeco = gauge:CreateDrawable(TEXTURE_PATH.BATTLEFIELD_SCOREBOARD, "guage_left_deco", "overlay")
  gaugeLeftDeco:AddAnchor("BOTTOMLEFT", gauge, "TOPLEFT", -4, 9)
  local gaugeRightDeco = gauge:CreateDrawable(TEXTURE_PATH.BATTLEFIELD_SCOREBOARD, "guage_right_deco", "overlay")
  gaugeRightDeco:AddAnchor("BOTTOMRIGHT", gauge, "TOPRIGHT", 4, 9)
  totalKillScore:AddAnchor("BOTTOM", gauge, "TOP", 0, -6)
  leftTeamName:AddAnchor("BOTTOMLEFT", gauge, "TOPLEFT", 0, -7)
  rightTeamName:AddAnchor("BOTTOMRIGHT", gauge, "TOPRIGHT", 0, -7)
  return frame
end
function W_ETC.CreateGradeCombobox(id, parent, width)
  local comboBox = W_CTRL.CreateComboBox(id, parent)
  comboBox:SetWidth(width)
  local texts = {
    X2Locale:LocalizeUiText(COMMON_TEXT, "all"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_uncommon"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_rare"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_acient"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_heroic"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_unique"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_artifact"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_wonder"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_epic"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_legendary"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_mythic"),
    X2Locale:LocalizeUiText(ITEM_GRADE, "item_grade_arche")
  }
  local colors = {
    F_COLOR.GetColor("all_in_item_grade_combobox")
  }
  local allGrades = X2Item:AllGradeTypes()
  local unCommonGrade = 2
  for i = 0, #allGrades - 1 do
    if i >= unCommonGrade then
      table.insert(colors, F_COLOR.Hex2Dec(X2Item:GradeColor(i)))
    end
  end
  local datas = {}
  for i = 1, #texts do
    local data = {
      text = texts[i],
      value = i,
      color = colors[i],
      disableColor = F_COLOR.GetColor("gray"),
      useColor = true,
      enable = true
    }
    table.insert(datas, data)
  end
  comboBox:AppendItems(datas, false)
  return comboBox
end
function W_ETC.CreateSpinner(id, parent, initData)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
  local textbox = W_CTRL.CreateEdit("textbox", frame)
  textbox:AddAnchor("LEFT", frame, 0, 0)
  textbox:SetInset(0, 0, 12, 0)
  textbox:SetDigit(true)
  textbox:SetDigitEmpty(true)
  textbox.style:SetAlign(ALIGN_CENTER)
  local upButton = frame:CreateChildWidget("button", "upButton", 0, false)
  upButton:SetStyle("grid_folder_up_arrow")
  upButton:AddAnchor("RIGHT", textbox, -2, -(upButton:GetHeight() / 2))
  local downButton = frame:CreateChildWidget("button", "downButton", 0, false)
  downButton:SetStyle("grid_folder_down_arrow")
  downButton:AddAnchor("TOP", upButton, "BOTTOM", 0, 1)
  local _, height = F_LAYOUT.GetExtentWidgets(upButton, downButton)
  textbox:SetExtent(75, height + 10)
  local maxButton
  local maxButtonWidth = 0
  local curValue = 1
  local minValue = 1
  local maxValue = 1
  local useMaxButton = true
  local widthIncludedMaxButton = true
  local OnSpinnerTextChanged
  if initData ~= nil then
    useMaxButton = initData.useMaxButton == nil and true or initData.useMaxButton
    widthIncludedMaxButton = initData.widthIncludedMaxButton == nil and true or initData.widthIncludedMaxButton
    if initData.textUpdateFunc ~= nil then
      OnSpinnerTextChanged = initData.textUpdateFunc
    end
    if initData.spinnerWidth ~= nil then
      textbox:SetWidth(initData.spinnerWidth)
    end
  end
  if useMaxButton then
    do
      local offset = 5
      maxButton = frame:CreateChildWidget("button", "maxButton", 0, false)
      maxButton:SetText(GetUIText(COMMON_TEXT, "maximum"))
      maxButton:SetStyle("text_default_small")
      maxButton:AddAnchor("LEFT", textbox, "RIGHT", offset, 0)
      if widthIncludedMaxButton then
        maxButtonWidth = maxButton:GetWidth() + offset
      end
      local function OnClickMaxButton()
        frame:SetValue(maxValue, true)
      end
      maxButton:SetHandler("OnClick", OnClickMaxButton)
      local tooltip
      function frame:SetMaxButtonTooltip(newTooltip)
        tooltip = newTooltip
      end
      local function OnEnter()
        if tooltip == nil then
          return
        end
        SetTooltip(tooltip, self)
      end
      maxButton:SetHandler("OnEnter", OnEnter)
    end
  end
  local tWidth, tHeight = textbox:GetExtent()
  frame:SetExtent(tWidth + maxButtonWidth, tHeight)
  function frame:SetSpinnerWidth(width)
    textbox:SetWidth(width)
    frame:SetWidth(width + maxButtonWidth)
  end
  function frame:SetFocus()
    textbox:SetFocus()
  end
  function frame:ClearFocus()
    textbox:ClearFocus()
  end
  function frame:GetCurValue()
    return curValue
  end
  local curEnable = true
  function frame:SetEnable(enable)
    upButton:Enable(enable)
    downButton:Enable(enable)
    textbox:Enable(enable)
    if maxButton ~= nil then
      maxButton:Enable(enable)
    end
    curEnable = enable
  end
  function frame:IsEnabled()
    return curEnable
  end
  local function OnEnterPressed(self)
    if frame.OnSpinnerEnterPressed ~= nil then
      frame:OnSpinnerEnterPressed()
      parent:Show(false)
    end
  end
  textbox:SetHandler("OnEnterPressed", OnEnterPressed)
  local function OnTextChanged(self)
    local curString = self:GetText()
    if OnSpinnerTextChanged ~= nil then
      OnSpinnerTextChanged(curString)
    end
    if curString == "" then
      return
    end
    local newValue = tonumber(self:GetText()) or 0
    if newValue < minValue then
      newValue = minValue
    elseif newValue > maxValue then
      newValue = maxValue
    end
    downButton:Enable(newValue ~= minValue)
    local maxEnable = newValue ~= maxValue
    upButton:Enable(maxEnable)
    if maxButton ~= nil then
      maxButton:Enable(maxEnable)
    end
    if newValue == curValue then
      frame:SetValue(newValue, false)
      return
    end
    frame:SetValue(newValue, false)
    curValue = newValue
    if frame.OnSpinnerValueChangeProc ~= nil then
      frame:OnSpinnerValueChangeProc(newValue)
    end
  end
  textbox:SetHandler("OnTextChanged", OnTextChanged)
  local function OnClickUpButton(self, arg)
    if arg ~= "LeftButton" then
      return
    end
    local newValue = tonumber(textbox:GetText()) or 1
    newValue = newValue + 1
    frame:SetValue(tostring(newValue), true)
    frame:ClearFocus()
  end
  upButton:SetHandler("OnClick", OnClickUpButton)
  local function OnClickDownButton(self, arg)
    if arg ~= "LeftButton" then
      return
    end
    local newValue = tonumber(textbox:GetText()) or 1
    newValue = newValue - 1
    frame:SetValue(tostring(newValue), true)
    frame:ClearFocus()
  end
  downButton:SetHandler("OnClick", OnClickDownButton)
  function frame:SetValue(arg, trigger)
    textbox:SetText(tostring(arg), trigger or false)
  end
  function frame:SetMinMaxValues(_min, _max)
    minValue = tonumber(_min)
    if minValue <= 0 then
      minValue = 1
    end
    maxValue = tonumber(_max)
    local correcttedMaxValue = maxValue <= 0
    if correcttedMaxValue then
      maxValue = 1
    end
    textbox:SetInitVal(minValue)
    textbox:SetDigitMax(maxValue)
    local enable = minValue <= maxValue and not correcttedMaxValue
    if enable then
      self:SetEnable(true)
      self:SetValue(minValue, true)
    else
      self:SetValue(minValue, true)
      self:SetEnable(false)
    end
  end
  function frame:GetMinMaxValues()
    return minValue, maxValue
  end
  function frame:IsEmpyValue()
    local curString = textbox:GetText()
    return curString == ""
  end
  return frame
end
function W_ETC.CreateRewardItem(id, parent, index, isSmall)
  local frame = parent:CreateChildWidget("label", id, index, true)
  frame:Show(false)
  frame:SetInset(ICON_SIZE.DEFAULT + 5, 0, 0, 0)
  frame.style:SetAlign(ALIGN_LEFT)
  frame.style:SetEllipsis(true)
  frame.style:SetColorByKey("reward")
  local itemIcon = CreateIconButton("itemIcon", frame)
  itemIcon:Show(true)
  itemIcon:AddAnchor("LEFT", frame, 0, 0)
  frame.itemIcon = itemIcon
  local key = isSmall and "reward_item_small_df" or "reward_item_df"
  local bg = frame:CreateDrawable(TEXTURE_PATH.REWARD, key, "background")
  bg:AddAnchor("LEFT", frame, 0, 0)
  frame:SetExtent(bg:GetExtent())
  function frame:SetInfo(info, stack)
    itemIcon:SetInfo(info)
    frame:SetText(info.name)
    if stack ~= nil then
      itemIcon:SetStack(stack)
    end
  end
  return frame
end
