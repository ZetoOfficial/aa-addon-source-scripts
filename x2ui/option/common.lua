OPTION_PARTITION_LINE = "OptionPartitionLine"
MAX_COMBOBOX_LIMIT_COUNT = 10
function SetOptionItemValue(optionId, value)
  if type(optionId) == "string" then
    if type(value) == "string" then
      X2Option:SetItemStringValueByName(optionId, value)
    elseif type(value) == "number" then
      X2Option:SetItemFloatValueByName(optionId, value)
    end
  elseif type(optionId) == "number" then
    if type(value) == "string" then
      X2Option:SetItemStringValue(optionId, value)
    elseif type(value) == "number" then
      X2Option:SetItemFloatValue(optionId, value)
    end
  end
end
function GetOptionItemValue(optionId)
  if type(optionId) == "string" then
    return X2Option:GetOptionItemValueByName(optionId)
  elseif type(optionId) == "number" then
    return X2Option:GetOptionItemValue(optionId)
  end
end
function RegisterOptionItem(optionTable)
  for i = 1, #optionTable do
    local itemValue
    if type(optionTable[i].id) == "string" then
      itemValue = X2Option:GetOptionItemValueByName(optionTable[i].id)
    elseif type(optionId) == "number" then
      itemValue = X2Option:GetOptionItemValue(optionTable[i].id)
    end
    if itemValue ~= nil then
      if type(optionTable[i].id) == "string" then
        if type(optionTable[i].default) == "string" then
          X2Option:SetItemDefaultStringValueByName(optionTable[i].id, optionTable[i].default)
        elseif type(optionTable[i].default) == "number" then
          X2Option:SetItemDefaultFloatValueByName(optionTable[i].id, optionTable[i].default)
        end
      elseif type(optionId) == "number" then
        if type(optionTable[i].default) == "string" then
          X2Option:SetItemDefaultStringValue(optionTable[i].id, optionTable[i].default)
        elseif type(optionTable[i].default) == "number" then
          X2Option:SetItemDefaultFloatValue(optionTable[i].id, optionTable[i].default)
        end
      end
    elseif type(optionTable[i].id) == "string" then
      if optionTable[i].funcDefaultValue ~= nil then
        optionTable[i].default = optionTable[i].funcDefaultValue()
      end
      if type(optionTable[i].default) == "string" then
        X2Option:CreateOptionItemString(optionTable[i].id, optionTable[i].default, optionTable[i].saveLevel)
      elseif type(optionTable[i].default) == "number" then
        X2Option:CreateOptionItemFloat(optionTable[i].id, optionTable[i].default, optionTable[i].saveLevel)
      end
      itemValue = optionTable[i].default
    end
    if optionTable[i].funcOnChanged ~= nil then
      optionTable[i].funcOnChanged(itemValue)
    end
  end
end
local CreateOptionTextBox = function(parent, controlArg, optionId, leftInset)
  local textbox = parent:CreateChildWidget("textbox", "textbox", 0, true)
  textbox.controlType = "textbox"
  textbox:SetText(controlArg)
  textbox:SetWidth(parent:GetWidth() - leftInset)
  textbox.style:SetAlign(ALIGN_LEFT)
  textbox:SetAutoResize(true)
  textbox.style:SetColorByKey("gray")
  function textbox:UpdateValue(value)
  end
  function textbox:Init()
  end
  function textbox:Save()
  end
  return textbox
end
local CreateOptionCheckbox = function(parent, controlArgTable, optionId, leftInset)
  local checkbox = optionLocale:CreateCheckButton(parent, controlArgTable, leftInset)
  checkbox.controlType = "checkbox"
  parent.checkbox = checkbox
  function checkbox:UpdateValue(value)
    if value == nil then
      return
    end
    if type(value) == "string" then
      value = tonumber(value)
    end
    self:SetChecked(value, true)
  end
  function checkbox:Init()
    if optionId ~= nil then
      local val = GetOptionItemValue(optionId)
      if val ~= nil then
        self.originalValue = val
        self:SetChecked(self.originalValue, false)
      end
    end
  end
  function checkbox:Save()
    if optionId ~= nil then
      local isChecked = self:GetChecked()
      if isChecked then
        SetOptionItemValue(optionId, 1)
      else
        SetOptionItemValue(optionId, 0)
      end
      if parent.changeHandler ~= nil then
        parent.changeHandler(isChecked)
      end
    end
  end
  return checkbox
end
local CreateOptionCombobox = function(parent, controlArg, optionId, limitItemCount)
  local combobox = W_CTRL.CreateComboBox("combobox", parent)
  combobox.controlType = "combobox"
  combobox:SetWidth(175)
  combobox:SetVisibleItemCount(limitItemCount ~= nil and limitItemCount or MAX_COMBOBOX_LIMIT_COUNT)
  if controlArg ~= nil then
    local datas = {}
    for i = 1, #controlArg do
      local data = {
        text = controlArg[i],
        value = i
      }
      table.insert(datas, data)
    end
    combobox:AppendItems(datas, false)
  end
  function combobox:UpdateValue(value)
    if value == nil then
      return
    end
    if type(value) == "string" then
      value = tonumber(value)
    end
    self:select(value)
  end
  function combobox:Init()
    if optionId ~= nil then
      self.originalValue = GetOptionItemValue(optionId)
      self:Select(self.originalValue)
    end
  end
  function combobox:Save()
    if optionId ~= nil then
      local value = self:GetSelectedIndex()
      SetOptionItemValue(optionId, value)
      if parent.changeHandler ~= nil then
        parent:changeHandler(value)
      end
    end
  end
  return combobox
end
local CreateOptionSliderBar = function(parent, controlArg, optionId, sliderValue)
  local sliderbar = CreateSlider("sliderbar", parent)
  sliderbar.controlType = "sliderbar"
  local titleBarWidth = 0
  if parent.optionTitle ~= nil then
    sliderbar:AddAnchor("LEFT", parent, 0, 0)
    titleBarWidth = parent.optionTitle:GetExtent()
  else
    sliderbar:AddAnchor("TOPLEFT", parent, 15, 0)
  end
  if sliderValue ~= nil then
    sliderbar:AddAnchor("RIGHT", parent, -40, 0)
  else
    sliderbar:AddAnchor("RIGHT", parent, -15, 0)
  end
  parent.sliderbar = sliderbar
  if controlArg ~= nil and type(controlArg) == "table" then
    sliderbar.label = {}
    for i = 1, #controlArg do
      local label = W_CTRL.CreateLabel(string.format("label[%d]", i), sliderbar)
      label:SetHeight(15)
      label:SetAutoResize(true)
      label.style:SetFontSize(FONT_SIZE.SMALL)
      label:SetText(tostring(controlArg[i]))
      sliderbar.label[i] = label
    end
    if sliderValue == nil then
      local insetTable = {
        {123, 240},
        {
          90,
          183,
          273
        },
        {
          73,
          147,
          217,
          292
        }
      }
      sliderbar.marking = {}
      for i = 1, #controlArg do
        local marking = sliderbar:CreateDrawable(TEXTURE_PATH.OPTION, "marking", "background")
        if i == 1 then
          marking:AddAnchor("LEFT", sliderbar, 0, 0)
        elseif i == #controlArg then
          marking:AddAnchor("RIGHT", sliderbar, -2, 0)
        else
          marking:AddAnchor("LEFT", sliderbar, insetTable[#controlArg - 3][i - 1], 0)
        end
        sliderbar.marking[i] = marking
      end
    end
  end
  function sliderbar:UpdateValue(value)
    if value == nil then
      return
    end
    if type(value) == "string" then
      value = tonumber(value)
    end
    self:SetValue(value, true)
  end
  function sliderbar:Init()
    if optionId ~= nil then
      self.originalValue = GetOptionItemValue(optionId)
      self:SetValue(self.originalValue, false)
    end
  end
  function sliderbar:Save()
    if optionId ~= nil then
      local value = math.floor(self:GetValue())
      SetOptionItemValue(optionId, value)
      if parent.changeHandler ~= nil then
        parent.changeHandler(value)
      end
    end
  end
  return sliderbar
end
local CreateOptionRadioButton = function(parent, controlArg, optionId, direction, leftInset)
  local radioButtons = CreateRadioGroup("radioButtons", parent, direction)
  if leftInset == nil then
    leftInset = 0
  end
  radioButtons:SetWidth(parent:GetWidth() - 10 - leftInset)
  local layoutData = controlArg.layout
  if layoutData ~= nil then
    if layoutData.fontColor ~= nil then
      radioButtons:SetFontColor(layoutData.fontColor)
    end
    if layoutData.autoWidth ~= nil then
      radioButtons:SetAutoWidth(layoutData.autoWidth)
    end
    if layoutData.gridColumnCount ~= nil then
      radioButtons:SetMaxColumnCount(layoutData.gridColumnCount)
    end
    if layoutData.gapWidth ~= nil then
      radioButtons:SetGapWidth(layoutData.gapWidth)
    end
    if layoutData.gapHeight ~= nil then
      radioButtons:SetGapHeight(layoutData.gapHeight)
    end
  end
  if direction == "vertical" then
    radioButtons.controlType = "radiobuttonV"
  elseif direction == "horizen" then
    radioButtons.controlType = "radiobuttonH"
  elseif direction == "grid" then
    radioButtons.controlType = "radiobuttonG"
  end
  parent.radioButtons = radioButtons
  function radioButtons:UpdateValue(dataValue)
    if dataValue == nil then
      return
    end
    if type(dataValue) == "string" then
      dataValue = tonumber(dataValue)
    end
    local index = self:GetIndexByValue(dataValue)
    if index == nil or index == 0 then
      return
    end
    self:Check(index, true)
  end
  function radioButtons:Init()
    if optionId == nil then
      return
    end
    local dataValue = GetOptionItemValue(optionId)
    self.originalValue = dataValue
    local index = self:GetIndexByValue(dataValue)
    if index == nil or index == 0 then
      return
    end
    self:Check(index, false)
    if self.InitProc ~= nil then
      self:InitProc(self, index, dataValue)
    end
  end
  function radioButtons:Save()
    if optionId ~= nil then
      local dataValue = self:GetCheckedData()
      if dataValue == nil then
        return
      end
      SetOptionItemValue(optionId, dataValue)
      if parent.changeHandler ~= nil then
        parent.changeHandler(dataValue)
      end
    end
  end
  radioButtons:SetData(controlArg.data)
  return radioButtons
end
local CreateOptionKeyBindingControl = function(parent, controlArg, optionId)
  local primaryKeyEdit = parent:CreateChildWidget("button", "primaryKeyEdit", 0, true)
  primaryKeyEdit:AddAnchor("LEFT", parent, "RIGHT", 0, 0)
  ApplyButtonSkin(primaryKeyEdit, BUTTON_CONTENTS.OPTION_KEY)
  local secondaryKeyEdit = parent:CreateChildWidget("button", "secondaryKeyEdit", 0, true)
  secondaryKeyEdit:AddAnchor("LEFT", primaryKeyEdit, "RIGHT", 5, 0)
  ApplyButtonSkin(secondaryKeyEdit, BUTTON_CONTENTS.OPTION_KEY)
  function primaryKeyEdit:Init()
  end
  function primaryKeyEdit:Save()
  end
  return primaryKeyEdit
end
local CreatePartitionImage = function(frame, optionFrame, lastOptionFrame)
  local line = CreateLine(optionFrame, "TYPE1")
  line:AddAnchor("TOP", lastOptionFrame, "BOTTOM", 0, 5)
  line:AddAnchor("LEFT", frame, 0, 0)
  line:AddAnchor("RIGHT", frame, -20, 0)
  frame.insetHeight = 15
end
OPTION_ITEM_TARGET_ANCHOR_BOTTOM = 1
OPTION_ITEM_TARGET_ANCHOR_LEFT = 2
function CreateOptionSubFrame(parent, index)
  local frame = CreateScrollWindow(parent, "subFrame", index)
  frame:Show(false)
  frame:AddAnchor("TOPLEFT", parent.titleLabel, "BOTTOMLEFT", 0, 0)
  frame:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  frame.totalHeight = 0
  frame.insetHeight = 0
  frame.content.optionFrames = {}
  frame.controlMap = {}
  function frame:InsertNewOption(controlType, textInfo, insertable, optionId, changeHandler, controlArg2, indentation, targetAnchorType)
    if insertable == false then
      return
    end
    local tip = ""
    local titleText = ""
    local controlArg
    if type(optionId) == "string" then
      if X2Option:GetOptionItemValueByName(optionId) == nil then
        return
      end
    elseif type(optionId) == "number" then
      local info = X2Option:GetOptionInfo(optionId)
      if info ~= nil then
        titleText = info.restart and string.format("%s*", info.title) or info.title
        tip = info.tooltip
      end
    end
    if textInfo ~= nil then
      if titleText == "" then
        titleText = textInfo.titleStr
      end
      if tip == "" then
        tip = textInfo.tooltipStr
      end
      controlArg = textInfo.controlStr
      chkStrColor = textInfo.chkStrColor
    end
    local index = #self.content.optionFrames + 1
    local optionFrame = self.content:CreateChildWidget("emptywidget", "optionFrames", index, true)
    optionFrame:Show(true)
    optionFrame.changeHandler = changeHandler
    optionFrame.controlType = controlType
    local width = self.content:GetExtent()
    if index == 1 then
      optionFrame:AddAnchor("TOPLEFT", self.content, 0, 0)
    elseif self.content.optionFrames[index - 1] ~= nil then
      optionFrame.targetAnchorType = targetAnchorType or OPTION_ITEM_TARGET_ANCHOR_BOTTOM
      local targetAnchor, offsetX
      if optionFrame.targetAnchorType == OPTION_ITEM_TARGET_ANCHOR_LEFT then
        targetAnchor = "TOPLEFT"
        if self.content.optionFrames[index - 1].targetAnchorType == OPTION_ITEM_TARGET_ANCHOR_LEFT then
          offsetX = 0
        else
          offsetX = width / 2
        end
      else
        targetAnchor = "BOTTOMLEFT"
        if self.content.optionFrames[index - 1].targetAnchorType == OPTION_ITEM_TARGET_ANCHOR_LEFT then
          offsetX = -width / 2
        else
          offsetX = 0
        end
      end
      optionFrame:AddAnchor("TOPLEFT", self.content.optionFrames[index - 1], targetAnchor, offsetX, 0)
      if controlType == OPTION_PARTITION_LINE then
        CreatePartitionImage(frame, optionFrame, self.content.optionFrames[index - 1])
        optionFrame:AddAnchor("TOPLEFT", self.content.optionFrames[index - 1], targetAnchor, offsetX, self.insetHeight)
        self.totalHeight = self.totalHeight + self.insetHeight
        return optionFrame
      end
    end
    indentation = indentation or 0
    local leftInset = 10 + indentation
    local optionTitle
    local optionContent = {}
    local tooltipTarget = optionFrame
    if titleText ~= nil and titleText ~= "" then
      optionTitle = optionLocale:CreatTitleWidget(optionFrame)
      optionTitle:Show(true)
      optionTitle:AddAnchor("LEFT", optionFrame, leftInset, 0)
      optionLocale:SetTitleExtent(controlType, optionTitle, width, leftInset)
      optionTitle.style:SetAlign(ALIGN_LEFT)
      optionTitle:SetText(titleText)
      optionTitle.style:SetColorByKey("middle_title")
      if controlType == "subBigTitle" then
        optionTitle.style:SetFontSize(FONT_SIZE.LARGE)
        optionTitle.style:SetAlign(ALIGN_LEFT)
      end
      optionFrame.optionTitle = optionTitle
      tooltipTarget = optionTitle
    end
    if controlType == "textAndButton" and textInfo ~= nil and textInfo.contentStr ~= nil then
      for i, contentStr in next, textInfo.contentStr, nil do
        optionContent[i] = optionFrame:CreateChildWidget("textbox", "optionContent", i, false)
        optionContent[i]:SetAutoResize(true)
        optionContent[i]:SetHeight(FONT_SIZE.MIDDLE)
        optionContent[i]:SetWidth(width)
        optionContent[i].style:SetAlign(ALIGN_LEFT)
        optionContent[i].style:SetColorByKey("default")
        optionContent[i]:SetText(contentStr)
      end
    end
    if controlType == "sliderbar" then
      if optionTitle ~= nil then
        optionFrame:SetExtent(width, 80)
        optionTitle:RemoveAllAnchors()
        optionTitle:AddAnchor("TOPLEFT", optionFrame, leftInset, 10)
      else
        optionFrame:SetExtent(width, 60)
      end
    elseif controlType == "radiobuttonH" or controlType == "radiobuttonV" or controlType == "radiobuttonG" then
      optionFrame:SetWidth(width)
      if optionTitle ~= nil then
        optionTitle:RemoveAllAnchors()
        optionTitle:AddAnchor("TOPLEFT", optionFrame, leftInset, 8)
        optionFrame:SetHeight(optionTitle:GetHeight())
      end
    elseif controlType == "textAndButton" then
      local contentHeight = 0
      for _, content in next, optionContent, nil do
        if contentHeight > 0 then
          contentHeight = contentHeight + 12
        end
        contentHeight = contentHeight + content:GetHeight()
      end
      if optionTitle ~= nil then
        optionTitle:RemoveAllAnchors()
        optionTitle:AddAnchor("TOPLEFT", optionFrame, leftInset, 8)
        optionFrame:SetExtent(width, 130 + contentHeight)
      else
        optionFrame:SetExtent(width, 64 + contentHeight)
      end
    else
      optionFrame:SetExtent(width, 30)
    end
    local optionControl
    if controlType == "checkbox" then
      local chkStrData = {color = chkStrColor, str = controlArg}
      optionControl = CreateOptionCheckbox(optionFrame, chkStrData, optionId, leftInset)
      if titleText == nil then
        tooltipTarget = optionControl.textButton
      end
    elseif controlType == "combobox" then
      optionControl = CreateOptionCombobox(optionFrame, controlArg, optionId, controlArg2)
    elseif controlType == "sliderbar" then
      optionControl = CreateOptionSliderBar(optionFrame, controlArg, optionId, controlArg2)
    elseif controlType == "radiobuttonH" or controlType == "radiobuttonV" or controlType == "radiobuttonG" then
      local direction
      if controlType == "radiobuttonH" then
        direction = "horizen"
      elseif controlType == "radiobuttonV" then
        direction = "vertical"
      elseif controlType == "radiobuttonG" then
        direction = "grid"
      end
      optionControl = CreateOptionRadioButton(optionFrame, controlArg, optionId, direction, leftInset, controlArg2)
      optionFrame:SetHeight(optionFrame:GetHeight() + optionControl:GetHeight() + 16)
    elseif controlType == "keybindingcontrol" then
      optionControl = CreateOptionKeyBindingControl(optionFrame, controlArg, optionId)
    elseif controlType == "textAndButton" then
      optionControl = optionFrame:CreateChildWidget("button", "textAndButton", 0, true)
      optionControl.controlType = "textAndButton"
      optionControl:SetText(controlArg)
      optionControl:SetStyle("text_default")
    elseif controlType == "button" then
      optionControl = optionFrame:CreateChildWidget("button", "button", 0, true)
      optionControl:SetText(controlArg)
      optionControl:SetStyle("text_default")
    elseif controlType == "textbox" then
      optionControl = CreateOptionTextBox(optionFrame, controlArg, optionId, leftInset)
      optionFrame:SetHeight(optionControl:GetHeight())
    else
      self.totalHeight = self.totalHeight + optionFrame:GetHeight()
      return optionFrame
    end
    tooltipTarget.tip = tip
    if optionControl ~= nil then
      optionControl.title = optionTitle
      function optionControl:Cancel()
        if self.originalValue ~= nil then
          SetOptionItemValue(optionId, self.originalValue)
        end
      end
      function optionControl:AttachChildWidget(targetWidget, attachWidget, anchors, offsetY)
        attachWidget:AddAnchor(unpack(anchors))
        local _, sheight = F_LAYOUT.GetExtentWidgets(targetWidget, attachWidget)
        optionFrame:SetHeight(sheight + offsetY)
      end
      if controlType == "sliderbar" then
        local target = optionTitle == nil and optionControl or optionTitle
        optionControl:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", 0, 5)
        local controlWidth = optionControl:GetWidth()
        for i = 1, #optionControl.label do
          local label = optionControl.label[i]
          if i == 1 then
            label:AddAnchor("TOPLEFT", optionControl, "BOTTOMLEFT", 0, 3)
          elseif i == #controlArg then
            label:AddAnchor("TOPRIGHT", optionControl, "BOTTOMRIGHT", 0, 3)
          else
            local labelWidth = label:GetWidth()
            label:AddAnchor("TOPLEFT", optionControl, "BOTTOMLEFT", controlWidth / (#optionControl.label - 1) * (i - 1) - labelWidth / 2, 3)
          end
        end
      end
      if optionTitle ~= nil then
        if controlType == "radiobuttonH" or controlType == "radiobuttonV" or controlType == "radiobuttonG" then
          optionControl:AddAnchor("TOPLEFT", optionTitle, "BOTTOMLEFT", leftInset, 8)
        elseif controlType == "textAndButton" then
          local prevControl = optionTitle
          local height = 15
          for _, content in next, optionContent, nil do
            content:AddAnchor("TOPLEFT", prevControl, "BOTTOMLEFT", 0, height)
            prevControl = content
            height = 12
          end
          optionControl:AddAnchor("TOPLEFT", prevControl, "BOTTOMLEFT", 0, 15)
        else
          optionControl:AddAnchor("LEFT", optionTitle, "RIGHT", 0, 0)
        end
      else
        if controlType == "radiobuttonH" or controlType == "radiobuttonV" or controlType == "radiobuttonG" then
          optionControl:AddAnchor("TOPLEFT", optionFrame, leftInset, 8)
        end
        optionControl:AddAnchor("LEFT", optionFrame, leftInset, 0)
      end
      optionFrame.optionControl = optionControl
      if tooltipTarget.tip ~= nil and tooltipTarget.tip ~= "" then
        local OnEnter = function(self)
          SetHorizonTooltip(self.tip, self, 5)
        end
        tooltipTarget:SetHandler("OnEnter", OnEnter)
      end
    end
    self.totalHeight = self.totalHeight + optionFrame:GetHeight()
    if optionId ~= nil then
      self.controlMap[optionId] = optionControl
    end
    return optionControl
  end
  function frame:FindControl(optionId)
    if optionId == nil then
      return
    end
    return self.controlMap[optionId]
  end
  function frame:UpdateOptionControlList(list)
    if list == nil or #list == 0 then
      return
    end
    for i = 1, #list do
      local id = list[i].optionId
      local value = list[i].value
      local control = self:FindControl(id)
      if control ~= nil and control.UpdateValue ~= nil then
        control:UpdateValue(value)
      end
    end
  end
  function frame:EnableOptionControlList(list, enable)
    if list == nil or #list == 0 or enable == nil then
      return
    end
    for i = 1, #list do
      local id = list[i]
      local control = self:FindControl(id)
      if control ~= nil then
        control:Enable(enable, true)
      end
    end
  end
  function frame:Init()
    for k, v in pairs(self.content.optionFrames) do
      if self.content.optionFrames[k].optionControl ~= nil then
        self.content.optionFrames[k].optionControl:Init()
      end
    end
    if self.InitAfter ~= nil then
      self:InitAfter()
    end
  end
  function frame:Save()
    for k, v in pairs(self.content.optionFrames) do
      if self.content.optionFrames[k].optionControl ~= nil then
        self.content.optionFrames[k].optionControl:Save()
        if self.content.optionFrames[k].optionControl.Applyfunc ~= nil then
          self.content.optionFrames[k].optionControl:Applyfunc()
        end
      end
    end
  end
  function frame:Cancel()
    for k, v in pairs(self.content.optionFrames) do
      if self.content.optionFrames[k].optionControl ~= nil then
        self.content.optionFrames[k].optionControl:Cancel()
      end
    end
  end
  function frame:OnShow()
    frame:ResetScroll(frame.totalHeight)
  end
  frame:SetHandler("OnShow", frame.OnShow)
  return frame
end
