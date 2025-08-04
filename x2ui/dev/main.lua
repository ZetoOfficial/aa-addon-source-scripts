local function PrintTables(title, tables, prefix)
  if type(tables) == "userdata" then
    UIParent:Warning(string.format("[Lua Error] can't display userdata table~!"))
    return
  end
  if prefix == nil then
    UIParent:DevLog(string.format("==========[%s : %s]==========", title or "", type(tables)))
    if prefix == nil then
      prefix = ""
    end
  end
  local prefixBar = prefix
  if #tables > 0 then
    for index, val in ipairs(tables) do
      if type(val) == "table" then
        UIParent:DevLog(string.format("%s[%s]", tostring(prefix), tostring(index)))
        PrintTables(nil, val, string.format("%s-", prefixBar))
      else
        UIParent:DevLog(string.format("%s[%s] %s", tostring(prefix), tostring(index), tostring(val)))
      end
    end
  else
    for key, val in pairs(tables) do
      if key == "__index" then
        UIParent:DevLog("===[end of table]===")
        return
      end
      if type(val) == "table" then
        UIParent:DevLog(string.format("%s[%s]", tostring(prefix), key))
        if val.GetObjectType then
          UIParent:DevLog(string.format("[LOG] [%s] object type [%s]", key, val:GetObjectType()))
          if string.find(val:GetObjectType(), "drawable") or string.find(val:GetObjectType(), "emptywidget") then
            UIParent:DevLog(string.format("[LOG] drawable turn on~!"))
            val:Show(true)
          end
          if val.SetText then
            val:SetText(val:GetObjectType())
          end
        end
        PrintTables(nil, val, string.format("%s-", prefixBar))
      else
        UIParent:DevLog(string.format("%s[%s] %s", tostring(prefix), key, tostring(val)))
      end
    end
  end
end
local function PrintUserDataTable(object)
  local res = debug.getmetatable(selectWidget)
  PrintTables(selectWidget:GetName(), res)
end
local devTargetTable = {
  SystemMessage = GetImgEventPriority(),
  DialogModule = W_MODULE:GetType()
}
local function GetDropDownList()
  local itemList = {}
  local index = 1
  for key, _ in pairs(devTargetTable) do
    local data = {text = key, value = index}
    table.insert(itemList, data)
  end
  return itemList
end
local CreateDummyWidget = function(parent)
  local dummy = parent:CreateChildWidget("emptywidget", "dummy", 0, true)
  dummy:SetExtent(ICON_SIZE.DEFAULT, ICON_SIZE.DEFAULT)
  dummy:AddAnchor("CENTER", parent, "CENTER", 0, 0)
  return dummy
end
local CreateStyleListBtns = function(preview, selectWidget)
  if selectWidget.GetStyleList == nil then
    return
  end
  local styleList = selectWidget:GetStyleList()
  if styleList == nil then
    return
  end
  local btnIndex = 1
  for key, applyFunc in pairs(styleList) do
    local styleBtn = preview:CreateChildWidget("button", "styleBtn", btnIndex, true)
    if btnIndex == 1 then
      styleBtn:AddAnchor("TOPLEFT", preview, 0, 0)
    else
      styleBtn:AddAnchor("LEFT", preview.styleBtn[btnIndex - 1], "RIGHT", 3, 0)
    end
    styleBtn:SetText(key)
    styleBtn:SetStyle("text_default")
    local function OnClick(self)
      applyFunc(selectWidget)
    end
    styleBtn:SetHandler("OnClick", OnClick)
    btnIndex = btnIndex + 1
  end
end
local comboSelValue = ""
local SECTION_HEIGHT = 0
local selectWidget
local function CreateLeftSecttion(wnd)
  local tempDialog
  local leftSection = wnd:CreateChildWidget("emptywidget", "leftSection", 0, true)
  leftSection:SetExtent(240, SECTION_HEIGHT)
  leftSection:AddAnchor("TOPLEFT", wnd.titleBar, "BOTTOMLEFT", 5, 0)
  local combo = W_CTRL.CreateComboBox("combo", leftSection)
  combo:SetWidth(leftSection:GetWidth())
  combo:AddAnchor("TOP", leftSection, "TOP", 0, 0)
  combo:AppendItems(GetDropDownList())
  local funcList = W_CTRL.CreateScrollListBox("funcList", leftSection, wnd)
  funcList:SetExtent(leftSection:GetWidth(), leftSection:GetHeight() - combo:GetHeight() - 10)
  funcList:AddAnchor("TOP", combo, "BOTTOM", 0, 10)
  local nameLabel = wnd:CreateChildWidget("label", "nameLabel", 0, true)
  nameLabel:SetText("Window Width")
  nameLabel.style:SetAlign(ALIGN_LEFT)
  nameLabel:SetWidth(80)
  nameLabel.style:SetColorByKey("default")
  nameLabel:AddAnchor("TOPLEFT", funcList, "BOTTOMLEFT", 0, 20)
  local widthCombo = W_CTRL.CreateComboBox("widthCombo", wnd)
  widthCombo:SetWidth(80)
  widthCombo:AddAnchor("LEFT", nameLabel, "RIGHT", 5, 0)
  widthCombo:AppendItems(F_PREFIX_SIZE:GetWindowWidthForCombos())
  local createButton = wnd:CreateChildWidget("button", "createButton", 0, true)
  createButton:SetText("Create")
  createButton:SetStyle("text_default")
  createButton:AddAnchor("LEFT", widthCombo, "RIGHT", 0, 0)
  local function CreateButtonClickFunc()
    if tempDialog ~= nil then
      tempDialog:Show(false)
      tempDialog = nil
    end
    local info = widthCombo:GetSelectedInfo()
    tempDialog = CreateWindow("tempDialog", wnd)
    tempDialog:EnableHidingIsRemove(true)
    tempDialog:AddAnchor("LEFT", wnd, "RIGHT", 0, 0)
    tempDialog:SetTitle("Temp Dialog")
    tempDialog:SetExtent(info.value, MARGIN.WINDOW_TITLE - MARGIN.WINDOW_BOTTOM)
    tempDialog:Show(true)
    function tempDialog:OnHide()
      tempDialog = nil
    end
    tempDialog:SetHandler("OnHide", tempDialog.OnHide)
  end
  ButtonOnClickHandler(createButton, CreateButtonClickFunc)
  local function ToggleSubWindowCreateForm(visible)
    nameLabel:Show(visible)
    widthCombo:Show(visible)
    createButton:Show(visible)
    local leftHeight = SECTION_HEIGHT
    if visible then
      leftHeight = leftHeight - 32
    end
    leftSection:SetHeight(leftHeight)
    funcList:SetHeight(leftSection:GetHeight() - combo:GetHeight() - 10)
    devWindow.rightSection.sectionTitle:SetText("")
    devWindow.rightSection.sectionDesc:SetText("")
    local targetView = devWindow.rightSection:PickView("bigButtonView")
    if targetView ~= nil then
      targetView:Show(false)
    end
  end
  function combo:SelectedProc(selIndex)
    funcList:ClearItem()
    local info = combo:GetSelectedInfo()
    comboSelValue = info.text
    if comboSelValue == "SystemMessage" then
      do
        local sysMsgPriority = devTargetTable[comboSelValue]
        local messageOrder = {}
        for eventName, priority in pairs(sysMsgPriority) do
          table.insert(messageOrder, eventName)
        end
        table.sort(messageOrder, function(a, b)
          return sysMsgPriority[a] < sysMsgPriority[b]
        end)
        for idx, name in ipairs(messageOrder) do
          funcList:AppendItem(name, idx)
        end
        ToggleSubWindowCreateForm(false)
      end
    end
    if comboSelValue == "DialogModule" then
      local dialogModules = devTargetTable[comboSelValue]
      local messageOrder = {}
      for eventName, priority in pairs(dialogModules) do
        table.insert(messageOrder, eventName)
      end
      table.sort(messageOrder, function(a, b)
        return a < b
      end)
      for idx, name in ipairs(messageOrder) do
        funcList:AppendItem(name, dialogModules[name])
      end
      ToggleSubWindowCreateForm(true)
    end
  end
  function funcList:OnSelChanged(selIndex)
    local rightSection = devWindow.rightSection
    local title = F_TEXT.SetColonFormat(tostring(comboSelValue), tostring(self.content:GetSelectedText()))
    rightSection.sectionTitle:SetText(title)
    rightSection.sectionDesc:SetText("No explanation \239\188\136\194\180\239\188\191\239\189\128\239\188\137")
    if comboSelValue == "SystemMessage" then
      do
        local targetView = rightSection:PickView("bigButtonView")
        if targetView == nil then
          return
        end
        targetView.pingButton:SetText("Please show me the system message")
        targetView:Show(true)
        targetView.types:SetData(rightSection.contents.bigButtonView.radioData)
        targetView.types:Show(true)
        targetView:Initialize()
        local messageType = tostring(self.content:GetSelectedText())
        local targetSample = GetSystemMessageSamples()[messageType]
        if targetSample == nil or type(targetSample) ~= "table" or targetSample.testTargets == nil or targetSample.SysMessageTester == nil then
          return
        end
        if targetSample.explanation ~= nil then
          rightSection.sectionDesc:SetText(targetSample.explanation)
        end
        local sampleSize = #targetSample.testTargets
        for i = 1, targetView.types:GetSize() do
          targetView.types:EnableIndex(i, i <= sampleSize)
        end
        targetView.pingButton:Enable(sampleSize > 0)
        local function PingButtonLeftClickFunc()
          local testImgEvent = targetSample:SysMessageTester(targetView.types:GetChecked())
          AddImgEventQueue(testImgEvent)
        end
        ButtonOnClickHandler(targetView.pingButton, PingButtonLeftClickFunc)
      end
    end
    if comboSelValue == "DialogModule" then
      do
        local targetView = rightSection:PickView("bigButtonView")
        if targetView == nil then
          return
        end
        targetView:Show(true)
        targetView.pingButton:SetText("Add Module To Temp Dialog")
        local radioData = {}
        local messageType = tostring(self.content:GetSelectedText())
        local targetSample = W_MODULE:GetSamples(messageType)
        if targetSample == nil or type(targetSample) ~= "table" then
          targetView.types:Show(false)
          targetView.pingButton:Enable(false)
          return
        end
        local sampleSize = 0
        for k, v in pairs(targetSample) do
          if string.sub(k, -5) ~= "_init" then
            sampleSize = sampleSize + 1
            local item = {
              text = k,
              value = sampleSize,
              data = v
            }
            table.insert(radioData, item)
          end
        end
        if sampleSize == 0 then
          targetView.types:Show(false)
          targetView.pingButton:Enable(false)
          return
        end
        table.sort(radioData, function(a, b)
          return a.text < b.text
        end)
        targetView.types:Show(true)
        targetView.types:SetData(radioData)
        targetView:Initialize()
        for i = 1, targetView.types:GetSize() do
          targetView.types:EnableIndex(i, i <= sampleSize)
        end
        targetView.pingButton:Enable(sampleSize > 0)
        local function PingButtonLeftClickFunc()
          if tempDialog == nil then
            return
          end
          local radioData = targetView.types:GetData()
          local moduleName = string.format("%s%s", messageType, radioData[targetView.types:GetChecked()].text)
          local inputData = radioData[targetView.types:GetChecked()].data
          local inputInit = targetSample[string.format("%s_init", radioData[targetView.types:GetChecked()].text)]
          local module = W_MODULE:Create(moduleName, tempDialog, W_MODULE:GetType()[messageType], inputData, inputInit)
          tempDialog:RegisterStack(module)
          local setupFuncs = W_MODULE:GetSampleSetups(messageType)
          if setupFuncs ~= nil and setupFuncs[radioData[targetView.types:GetChecked()].text] ~= nil then
            setupFuncs[radioData[targetView.types:GetChecked()].text](module)
          end
          local height = tempDialog:GetAutoHeightByStack(true)
          tempDialog:SetHeight(height)
        end
        ButtonOnClickHandler(targetView.pingButton, PingButtonLeftClickFunc)
      end
    end
  end
  return leftSection
end
local function CreateRightSecttion(wnd)
  local rightSection = wnd:CreateChildWidget("emptywidget", "rightSection", 0, true)
  rightSection:SetExtent(wnd:GetWidth() - wnd.leftSection:GetWidth() - 20, SECTION_HEIGHT)
  rightSection:AddAnchor("TOPLEFT", wnd.leftSection, "TOPRIGHT", 5, 0)
  local sectionTitle = rightSection:CreateChildWidget("label", "sectionTitle", 0, true)
  sectionTitle:SetExtent(rightSection:GetWidth(), 40)
  sectionTitle:AddAnchor("TOP", rightSection, "TOP", 0, 0)
  sectionTitle.style:SetFontSize(FONT_SIZE.LARGE)
  sectionTitle.style:SetAlign(ALIGN_LEFT)
  sectionTitle.style:SetColorByKey("default")
  local sectionDesc = rightSection:CreateChildWidget("textbox", "sectionDesc", 0, true)
  sectionDesc:SetExtent(rightSection:GetWidth(), 40)
  sectionDesc:AddAnchor("TOP", sectionTitle, "BOTTOM", 0, 0)
  sectionDesc:SetAutoWordwrap(true)
  sectionDesc.style:SetFontSize(FONT_SIZE.LARGE)
  sectionDesc.style:SetAlign(ALIGN_LEFT)
  sectionDesc.style:SetColorByKey("default")
  local CreateSystemMessageView = function(parent)
    local view = parent:CreateChildWidget("emptywidget", "bigButtonView", 0, false)
    view:SetExtent(513, 465)
    view.radioData = {}
    for i = 1, 15 do
      local item = {
        text = string.format("Type%02d", i),
        value = i
      }
      table.insert(view.radioData, item)
    end
    radioButtons = CreateRadioGroup("radioButtons", view, "vertical")
    radioButtons:SetAutoWidth(true)
    radioButtons:SetData(view.radioData)
    radioButtons:AddAnchor("TOPLEFT", view, "TOPLEFT", 20, 10)
    view.types = radioButtons
    local pingButton = view:CreateChildWidget("button", "pingButton", 0, true)
    pingButton:SetText("Please show me the system message")
    pingButton:AddAnchor("BOTTOM", view, "BOTTOM", 0, -20)
    pingButton:SetStyle("text_default")
    function view:Initialize()
      self.types:Check(1)
      for i = 1, radioButtons:GetSize() do
        self.types:EnableIndex(i, false)
      end
      self.pingButton:Enable(false)
    end
    return view
  end
  rightSection.contents = {}
  local preview = rightSection:CreateChildWidget("emptywidget", "preview", 0, false)
  local bigButtonView = CreateSystemMessageView(rightSection)
  rightSection.contents.preview = preview
  rightSection.contents.bigButtonView = bigButtonView
  for key, widget in pairs(rightSection.contents) do
    widget:AddAnchor("TOPLEFT", sectionDesc, "BOTTOMLEFT", 0, 0)
    widget:AddAnchor("BOTTOMRIGHT", rightSection, "BOTTOMRIGHT", 0, 0)
  end
  function rightSection:PickView(widgetName)
    if self.contents[widgetName] == nil then
      return nil
    end
    for name, viewWidget in pairs(self.contents) do
      viewWidget:Show(name == widgetName)
    end
    return self.contents[widgetName]
  end
  return rightSection
end
local function CreateDevWindow()
  local wnd = CreateWindow("devWindow", "UIParent")
  wnd:SetTitle("Dev Window _(\226\148\144\227\128\140\206\181:)_")
  wnd:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600), 600)
  SECTION_HEIGHT = wnd:GetHeight() - wnd.titleBar:GetHeight() - 10
  wnd.leftSection = CreateLeftSecttion(wnd)
  wnd.rightSection = CreateRightSecttion(wnd)
  return wnd
end
function ToggleDevWindow()
  if not X2Debug:GetDevMode() then
    return
  end
  devWindow:Show(not devWindow:IsVisible())
  devWindow:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
end
devWindow = CreateDevWindow()
devWindow.leftSection.combo:Select(1)
devWindow.leftSection.funcList:Select(0)
ADDON:RegisterContentTriggerFunc(UIC_DEV_WINDOW, ToggleDevWindow)
