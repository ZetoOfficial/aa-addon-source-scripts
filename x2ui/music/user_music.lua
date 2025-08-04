composition = {}
composition.score = nil
composition.methodWnd = nil
function CreateScoreWindow(id, parent, itemLimit)
  local frame = CreateWindow(id, parent)
  frame:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_510))
  frame:AddAnchor("CENTER", parent, 0, 0)
  frame:SetTitle(locale.composition.score)
  frame:SetSounds("composition_score")
  local width = frame:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local upperSection = frame:CreateChildWidget("emptywidget", "upperSection", 0, false)
  upperSection:SetExtent(width, 75)
  local guide = W_ICON.CreateGuideIconWidget(frame)
  guide:AddAnchor("TOPRIGHT", upperSection, 0, 0)
  frame.guide = guide
  local actabilityLabel = frame:CreateChildWidget("label", "actabilityLabel", 0, true)
  actabilityLabel:SetAutoResize(true)
  actabilityLabel:SetHeight(FONT_SIZE.MIDDLE)
  actabilityLabel:AddAnchor("RIGHT", frame.guide, "LEFT", -3, -1)
  actabilityLabel.style:SetColorByKey("default")
  local headerTable = W_MODULE:Create("upperSection", upperSection, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = width
  })
  headerTable:AddAnchor("BOTTOMRIGHT", upperSection, 0, 0)
  local key = "title"
  local titleEdit
  headerTable:AddRow(key, {
    title = {
      string = locale.mail.title
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local editbox = W_CTRL.CreateEdit("titleEdit", rowFrame)
        editbox:SetWidth(valueMaxWidth)
        editbox:SetMaxTextLength(48)
        editbox:AddAnchor("LEFT", rowFrame, 0, 0)
        titleEdit = editbox
        rowFrame:GetHeight(FONT_SIZE.MIDDLE)
        return editbox
      end
    }
  })
  frame:RegisterStack(upperSection)
  local middleSection = frame:CreateChildWidget("emptywidget", "middleSection", 0, false)
  local editScrollHeight = 510
  local editScroll = CreateEditScroll(frame, "editScroll")
  editScroll:SetExtent(width - 15, editScrollHeight)
  editScroll:AddAnchor("TOP", middleSection, 2, 0)
  editScroll.editbox:SetMaxTextLength(itemLimit)
  local inputStateHeight = FONT_SIZE.SMALL
  local inputState = frame:CreateChildWidget("textbox", "inputState", 0, false)
  inputState:SetExtent(300, inputStateHeight)
  inputState:AddAnchor("BOTTOMRIGHT", middleSection, 0, 0)
  inputState.style:SetAlign(ALIGN_RIGHT)
  inputState.style:SetColorByKey("default")
  middleSection:SetExtent(width, editScrollHeight + inputStateHeight + 10)
  frame:RegisterStack(middleSection, 15)
  local buttonSet = W_MODULE:Create("buttonSet", frame, W_MODULE.TYPES.BUTTON_SET)
  frame:RegisterStack(buttonSet)
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.messageBoxBtnText.cancel,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      frame:Show(false)
    end
  })
  buttonSet:AddButton("save", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.composition.saveMusic,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    [W_MODULE.ATTRIBUTE.ENABLE] = false,
    clickFunc = function()
      local titleText = titleEdit:GetText()
      local msg = editScroll.editbox:GetText()
      if not X2UserMusic:PrepareToSaveMusicSheet(frame.itemIdString, titleText, msg) then
        return
      end
      local DialogHandler = function(wnd, infoTable)
        function wnd:OkProc()
          X2UserMusic:TryToSaveMusicSheet()
        end
        wnd:SetTitle(locale.composition.saveMusic)
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMPOSITION_TEXT, "save_dialog_content")
        }
        wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      end
      X2DialogManager:RequestDialog(DialogHandler, frame:GetId())
    end
  })
  buttonSet:AddButton("sample", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.composition.musicSample,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    [W_MODULE.ATTRIBUTE.ENABLE] = false,
    clickFunc = function()
      local msg = editScroll.editbox:GetText()
      X2UserMusic:PlayMusicSheet(msg)
    end
  })
  buttonSet:AddButton("method", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.composition.method,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    clickFunc = function()
      ShowCompositionMethodWnd(true)
    end
  })
  frame:ApplyAutoHeightByStack()
  local limit = 0
  local gradeName = ""
  local infos = X2UserMusic:GetCompositionLimitInfos()
  local function SetGuideTooltip()
    local str = locale.composition.actability_tip
    local myInfo = X2Ability:GetMyActabilityInfo(33)
    for k = 1, #infos do
      local info = infos[k]
      local gradeInfo = X2Ability:GetGradeInfo(info.grade)
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(string.format("%s%s", F_COLOR.SetHexFormatToGradeColor(gradeInfo.colorString), info.name), info.compositionLimit))
      if myInfo.grade == info.grade then
        limit = info.compositionLimit
        gradeName = info.name
        if limit > itemLimit then
          limit = itemLimit
        end
      end
    end
    inputState:SetText(F_TEXT.SetSlashFormat("0", limit))
    local function OnEnter(self)
      SetTooltip(str, self)
    end
    frame.guide:SetHandler("OnEnter", OnEnter)
  end
  SetGuideTooltip()
  local function SetActability()
    local info = X2Ability:GetMyActabilityInfo(33)
    if info == nil then
      return
    end
    local gradeInfo = X2Ability:GetGradeInfo(info.grade)
    local color = F_COLOR.GetColor("default")
    if info.grade ~= 0 then
      color = F_COLOR.Hex2Dec(gradeInfo.colorString)
    end
    local str = F_TEXT.SetColonFormat(locale.composition.actability, gradeName)
    actabilityLabel:SetText(str)
    actabilityLabel.style:SetColor(color[1], color[2], color[3], color[4])
  end
  SetActability()
  local function CheckEnableSave()
    local len = string.len(titleEdit:GetText())
    if len < 1 then
      return false
    end
    local score_len = editScroll.editbox:GetTextLength()
    if score_len < 1 then
      return false
    end
    if score_len > limit then
      return false
    end
    return true
  end
  local function CheckEnableMusicSample()
    local len = string.len(editScroll.editbox:GetText())
    if len < 1 then
      return false
    end
    return true
  end
  local function OnTextChangedTitleEdit()
    buttonSet:UpdateButton("save", {
      [W_MODULE.ATTRIBUTE.ENABLE] = CheckEnableSave()
    })
  end
  titleEdit:SetHandler("OnTextChanged", OnTextChangedTitleEdit)
  function editScroll:OnTextChangedProc()
    local len = editScroll.editbox:GetTextLength()
    local color
    if len > limit then
      color = F_COLOR.GetColor("red", true)
    else
      color = F_COLOR.GetColor("default", true)
    end
    local str = F_TEXT.SetSlashFormat(string.format("%s%s|r", color, len), limit)
    inputState:SetText(str)
    buttonSet:UpdateButton("save", {
      [W_MODULE.ATTRIBUTE.ENABLE] = CheckEnableSave()
    })
    buttonSet:UpdateButton("sample", {
      [W_MODULE.ATTRIBUTE.ENABLE] = CheckEnableMusicSample()
    })
  end
  function frame:ShowProc()
    titleEdit:SetText("")
    titleEdit:SetFocus()
    editScroll.editbox:SetText("")
  end
  local OnHide = function()
    composition.score = nil
    composition.methodWnd = nil
    X2UserMusic:StopMusicSheet()
  end
  frame:SetHandler("OnHide", OnHide)
  return frame
end
