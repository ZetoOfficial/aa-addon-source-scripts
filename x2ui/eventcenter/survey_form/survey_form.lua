local CreateSurveyFormDialogWnd = function(parent)
  local surveyFormDialogWnd = CreateWindow("surveyFormDialogWnd", "UIParent")
  surveyFormDialogWnd:SetWindowModal(true)
  surveyFormDialogWnd:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450), 600)
  surveyFormDialogWnd:AddAnchor("CENTER", "UIParent", 0, 0)
  surveyFormDialogWnd:SetTitle(GetCommonText("survey_form_reply_title"))
  surveyFormDialogWnd:EnableHidingIsRemove(true)
  surveyFormDialogWnd.sType = nil
  CreateWindowDefaultTextButtonSet(surveyFormDialogWnd)
  local leftButton = surveyFormDialogWnd.leftButton
  local rightButton = surveyFormDialogWnd.rightButton
  leftButton:Enable(false)
  local scrollWnd = CreateScrollWindow(surveyFormDialogWnd, "scrollWnd", 0)
  scrollWnd:AddAnchor("TOPLEFT", surveyFormDialogWnd, 20, 65)
  scrollWnd:SetExtent(408, 458)
  local bodyBg = CreateContentBackground(surveyFormDialogWnd, "TYPE2", "default", "artwork")
  bodyBg:AddAnchor("TOPLEFT", scrollWnd, 0, -15)
  bodyBg:AddAnchor("BOTTOMRIGHT", scrollWnd, 0, 15)
  local bodyFrame = scrollWnd.content
  local widthIndent = 15
  local contentWidth = scrollWnd.content:GetWidth()
  local itemWidth = contentWidth - widthIndent * 1
  local questions = {}
  local function QuestionAnchor(targetWidget, parent)
    local anchorTarget = parent
    local anchorTargetAlign = "TOPLEFT"
    local gapHeight = 0
    if #questions ~= 0 then
      anchorTarget = questions[#questions]
      anchorTargetAlign = "BOTTOMLEFT"
      gapHeight = 25
    end
    targetWidget:AddAnchor("TOPLEFT", anchorTarget, anchorTargetAlign, 0, gapHeight)
    return gapHeight
  end
  local function UpdateSurveyBtnStatus()
    if questions == nil or #questions == 0 then
      leftButton:Enable(false)
      return
    end
    for i = 1, #questions do
      local question = questions[i]
      local valid = question:IsValid()
      if valid == false then
        leftButton:Enable(false)
        return
      end
    end
    leftButton:Enable(true)
  end
  local questionFontSize = FONT_SIZE.LARGE
  local questionFontColorKey = "middle_title"
  local function AddCheckItem(parent, data, index)
    local questionFrame = parent:CreateChildWidget("emptywidget", "questionFrame", index, false)
    questionFrame.qType = data.qType
    local questionTitle = questionFrame:CreateChildWidget("textbox", "questionTitle", 0, true)
    questionTitle:AddAnchor("TOPLEFT", questionFrame, widthIndent, 0)
    questionTitle:SetAutoResize(true)
    questionTitle.style:SetFontSize(questionFontSize)
    questionTitle:SetExtent(itemWidth, questionFontSize)
    questionTitle.style:SetColorByKey(questionFontColorKey)
    questionTitle:SetText(string.format("%d.%s", index, data.text))
    questionTitle.style:SetAlign(ALIGN_LEFT)
    local firstWidget = questionTitle
    local lastAnchorWidget = questionTitle
    local checkWidgets = {}
    local function UpdateClickableCheckState()
      if #checkWidgets == 0 then
        return
      end
      local cnt = 0
      for i = 1, #checkWidgets do
        if checkWidgets[i]:GetChecked() then
          cnt = cnt + 1
        end
      end
      local enableState = not (cnt >= data.maxClickableCheckCount)
      for i = 1, #checkWidgets do
        local check = checkWidgets[i]
        if not check:GetChecked() then
          checkWidgets[i]:Enable(enableState)
        end
      end
    end
    local options = data.options
    for i = 1, #options do
      local option = options[i]
      local initData = {
        textData = {
          fixedWidth = itemWidth,
          text = option.text
        }
      }
      local checkWidget = CreateCheckButton(string.format("checkWidget[%d]", i), questionFrame, initData)
      local text = checkWidget.textButton
      if text:GetLineCount() ~= 1 then
        text:RemoveAllAnchors()
        text:AddAnchor("TOPLEFT", checkWidget, "TOPRIGHT", 0, 0)
      else
      end
      checkWidget.gapHeight = text:GetHeight() - checkWidget:GetHeight()
      if 0 > checkWidget.gapHeight then
        checkWidget.gapHeight = 0
      end
      local target = questionTitle
      local gapHeight = 15
      local checkBoxGap = 0
      if i ~= 1 then
        target = checkWidgets[i - 1]
        gapHeight = 8
        checkBoxGap = target.gapHeight
      end
      checkWidget:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", 0, gapHeight + checkBoxGap)
      table.insert(checkWidgets, checkWidget)
      lastAnchorWidget = checkWidget
      function checkWidget:CheckBtnCheckChagnedProc(checked)
        UpdateClickableCheckState()
        UpdateSurveyBtnStatus()
      end
    end
    local _, height = F_LAYOUT.GetExtentWidgets(firstWidget, lastAnchorWidget)
    questionFrame:SetExtent(contentWidth, height)
    function questionFrame:IsValid()
      if #checkWidgets == 0 then
        return false
      end
      for i = 1, #checkWidgets do
        local check = checkWidgets[i]
        local checked = check:GetChecked()
        if checked == true then
          return true
        end
      end
      return false
    end
    function questionFrame:GetReplyData()
      local reply = {}
      reply.qType = data.qType
      reply.oType = {}
      for i = 1, #checkWidgets do
        local check = checkWidgets[i]
        local option = data.options[i]
        local checked = check:GetChecked()
        if checked == true then
          table.insert(reply.oType, option.oType)
        end
      end
      return reply
    end
    UpdateClickableCheckState()
    return questionFrame
  end
  local function AddRadioItem(parent, data, index)
    local questionFrame = parent:CreateChildWidget("emptywidget", "questionFrame", index, false)
    questionFrame.qType = data.qType
    local questionTitle = questionFrame:CreateChildWidget("textbox", "questionTitle", 0, true)
    questionTitle:AddAnchor("TOPLEFT", questionFrame, widthIndent, 0)
    questionTitle:SetAutoResize(true)
    questionTitle.style:SetFontSize(questionFontSize)
    questionTitle:SetExtent(itemWidth, questionFontSize)
    questionTitle.style:SetColorByKey(questionFontColorKey)
    questionTitle:SetText(string.format("%d.%s", index, data.text))
    questionTitle.style:SetAlign(ALIGN_LEFT)
    local options = data.options
    local radioData = {}
    for i = 1, #options do
      local option = options[i]
      local t = {}
      t.text = option.text
      t.value = option.oType
      table.insert(radioData, t)
    end
    local radioGroup = CreateRadioGroup("radioButton", questionFrame, "vertical")
    radioGroup:SetWidth(itemWidth)
    radioGroup:SetGapHeight(8)
    radioGroup:SetData(radioData)
    radioGroup:AddAnchor("TOPLEFT", questionTitle, "BOTTOMLEFT", 0, 15)
    radioGroup:Check(1)
    local _, height = F_LAYOUT.GetExtentWidgets(questionTitle, radioGroup)
    questionFrame:SetExtent(contentWidth, height)
    function radioGroup:OnRadioChanged(index, dataValue)
      UpdateSurveyBtnStatus()
    end
    radioGroup:SetHandler("OnRadioChanged", radioGroup.OnRadioChanged)
    function questionFrame:IsValid()
      local checkIndex = radioGroup:GetChecked()
      return checkIndex ~= 1
    end
    function questionFrame:GetReplyData()
      local reply = {}
      reply.qType = data.qType
      reply.oType = {
        radioGroup:GetCheckedData()
      }
      return reply
    end
    return questionFrame
  end
  function surveyFormDialogWnd:SetData(surveyFormType)
    surveyFormDialogWnd.sType = surveyFormType
    local datas = X2SurveyForm:GetSurveyFormQuestionData(surveyFormType)
    if datas == nil then
      return
    end
    for i = 1, #datas do
      local data = datas[i]
      local sfqk = data.kind
      if sfqk == SFQK_RADIO then
        local questionFrame = AddRadioItem(bodyFrame, data, i)
        QuestionAnchor(questionFrame, bodyFrame)
        table.insert(questions, questionFrame)
      elseif sfqk == SFQK_CHECK then
        local questionFrame = AddCheckItem(bodyFrame, data, i)
        QuestionAnchor(questionFrame, bodyFrame)
        table.insert(questions, questionFrame)
      end
    end
    if questions ~= nil and #questions > 0 then
      local firstWidget = questions[1]
      local lastWidget = questions[#questions]
      local _, height = F_LAYOUT.GetExtentWidgets(firstWidget, lastWidget)
      scrollWnd:ResetScroll(height)
    else
      scrollWnd:ResetScroll(0)
    end
  end
  local function CancelButtonOnClick()
    surveyFormDialogWnd:Show(false)
  end
  ButtonOnClickHandler(rightButton, CancelButtonOnClick)
  function surveyFormDialogWnd:SendSurvey()
    local replyData = {}
    replyData.sType = surveyFormDialogWnd.sType
    replyData.datas = {}
    for i = 1, #questions do
      local question = questions[i]
      table.insert(replyData.datas, question:GetReplyData())
    end
    X2SurveyForm:SendReply(replyData)
    surveyFormDialogWnd:Show(false)
  end
  local function OkButtonOnClick()
    local function DialogHandler(wnd)
      wnd:SetTitle(GetCommonText("survey_form_submit"))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("survey_form_submit_desc")
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      function wnd:OkProc()
        surveyFormDialogWnd:SendSurvey()
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, surveyFormDialogWnd:GetId())
  end
  ButtonOnClickHandler(leftButton, OkButtonOnClick)
  return surveyFormDialogWnd
end
local CreateSurveyFormListWnd = function(id, parent)
  local layoutData = {
    title = GetCommonText("survey_form_list"),
    inProgress = {
      datas = {
        [ESFP_INVALID] = {text = "INVALID", color = "red"},
        [ESFP_NONE] = {
          text = GetCommonText("period_in_progress"),
          color = "blue"
        },
        [ESFP_DONE] = {
          text = GetCommonText("period_done"),
          color = "gray"
        },
        [ESFP_EXPIERED] = {
          text = GetCommonText("period_ended"),
          color = "gray"
        },
        [ESFP_TODO] = {
          text = GetCommonText("period_scheduled"),
          color = "red"
        }
      }
    }
  }
  local wnd = CreateEventCenterListWnd(id, parent, layoutData)
  local listWidget = wnd.listWnd.content
  function wnd:UpdateList()
    local selectedValue = listWidget:GetSelectedValue()
    listWidget:ClearItem()
    local list = X2SurveyForm:GetSurveyFormList()
    if list == nil or #list == 0 then
      return
    end
    local items = {}
    local progressData = layoutData.inProgress.datas
    for i = 1, #list do
      local listItem = list[i]
      local item = {}
      item.text = listItem.title
      item.value = listItem.type
      item.subtext = progressData[listItem.progress].text
      item.subColor = progressData[listItem.progress].color
      table.insert(items, item)
      if selectedValue == nil and i == 1 then
        selectedValue = item.value
      end
    end
    wnd.listWnd:SetItemTrees(items)
    listWidget:SelectWithValue(selectedValue, true)
    wnd:UpdateInProgressList()
  end
  function wnd:UpdateInProgressList()
    local data = layoutData.inProgress.datas
    local infos = listWidget:GetViewItemsInfo()
    for i = 1, #infos do
      local surveyType = infos[i].value
      local surveyData = X2SurveyForm:GetSurveyFormData(surveyType)
      local targetData = data[surveyData.progress]
      local item = {
        indexing = infos[i].indexing,
        subtext = ""
      }
      item.subtext = string.format("(%s)", targetData.text)
      item.subColor = F_COLOR.GetColor(targetData.color)
      wnd.listWnd.content:UpdateItem(item)
    end
  end
  function wnd.listWnd:ProcSliderChanged()
    wnd.UpdateInProgressList()
  end
  function wnd:UpdateSurveyFormData()
    wnd:UpdateInProgressList()
  end
  return wnd
end
local function CreateSurveyFormDescWnd(id, parent, listWnd)
  local layoutData = {
    bottom = {
      button = {
        text = GetCommonText("survey_form_survey_btn"),
        bottomText = GetCommonText("survey_form_tip_1")
      }
    }
  }
  local wnd = CreateEventCenterDescWnd(id, parent, layoutData, listWnd)
  local function ToggleSurveyFormDialogWnd()
    if parent.surveyFormDialogWnd == nil then
      parent.surveyFormDialogWnd = CreateSurveyFormDialogWnd(parent)
      local function OnHideSurveyFormDlg()
        parent.surveyFormDialogWnd = nil
      end
      parent.surveyFormDialogWnd:SetHandler("OnHide", OnHideSurveyFormDlg)
    end
    if parent.surveyFormDialogWnd:IsVisible() == false then
      parent.surveyFormDialogWnd:SetData(wnd.bottomBtn.surveyFormType)
      parent.surveyFormDialogWnd:Show(true)
    else
      parent.surveyFormDialogWnd:Show(false)
    end
  end
  local function SurveyButtonOnClick(self)
    ToggleSurveyFormDialogWnd()
  end
  ButtonOnClickHandler(wnd.bottomBtn, SurveyButtonOnClick)
  function wnd:FillBody(surveyFormType)
    local data = X2SurveyForm:GetSurveyFormData(surveyFormType)
    wnd.bottomBtn.surveyFormType = surveyFormType
    if data == nil then
      return
    end
    local stdf = locale.time.CreateDF(data.stYear, data.stMonth, data.stDay, data.stDisplayHour, data.stDisplayMin, 0)
    local eddf = locale.time.CreateDF(data.edYear, data.edMonth, data.edDay, data.edDisplayHour, data.edDisplayMin, 0)
    local stFilter = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
    local edFilter = FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
    local function IsDone()
      return data.progress == ESFP_DONE
    end
    wnd.period:SetPeriodWithCheckProgress(stdf, eddf, stFilter, edFilter, IsDone)
    wnd.title:SetText(data.title)
    wnd.body:SetText(data.description)
    wnd.body:SetHeight(wnd.body:GetTextHeight())
    if data.item == nil or data.itemNum == 0 then
      local nullInfo = {}
      nullInfo.items = {}
      wnd.rewardWnd:FillReward(nullInfo)
    else
      local info = {}
      info.items = {}
      local itemInfo = {}
      itemInfo.itemType = data.item.itemType
      itemInfo.itemCount = data.itemNum
      table.insert(info.items, itemInfo)
      wnd.rewardWnd:FillReward(info)
    end
    wnd.bottomBtn:Enable(X2SurveyForm:CanSurvey(data.progress))
    wnd:UpdateScrollHeight()
  end
  function wnd:UpdateSurveyFormData()
    self:FillBody(self.bottomBtn.surveyFormType)
  end
  return wnd
end
function CreateSurveyFormWnd(parent)
  parent.isSurveyFormWnd = true
  local listWnd = CreateSurveyFormListWnd("listWnd", parent)
  local descWnd = CreateSurveyFormDescWnd("descWnd", parent, listWnd)
  local listWidget = listWnd.list.content
  function listWidget:OnSelChanged()
    local surveyFormType = listWidget:GetSelectedValue()
    if surveyFormType == nil then
      descWnd:Show(false)
      return
    end
    descWnd:FillBody(surveyFormType)
    descWnd:Show(true)
  end
  listWidget:SetHandler("OnSelChanged", listWidget.OnSelChanged)
  local events = {
    SURVEY_FORM_UPDATE = function()
      listWnd:UpdateSurveyFormData()
      descWnd:UpdateSurveyFormData()
      ShowSurveyFormAlarmAlert(SurveyFormActived())
    end
  }
  listWnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(listWnd, events)
  function parent:Update()
    if parent:IsVisible() then
      listWnd:UpdateList()
    end
  end
  listWnd:UpdateList()
end
