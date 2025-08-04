local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local labelHeight = 17
local RESET_GAME_OPTION = 1
local RESET_KEY_BINDING_OPTION = 2
LIST_BUTTON_HEIGHT = 21
local GAME_OPTION_COUNT = 8
local HOTKEY_OPTION_COUNT = 7
local TOTAL_OPTION_COUNT = GAME_OPTION_COUNT + HOTKEY_OPTION_COUNT
local function ResetGameOption()
  X2Option:Reset()
  local subFrames = optionFrame.contentWindow.pageWindow.subFrames
  for i = 4, GAME_OPTION_COUNT do
    subFrames[i]:Init()
  end
end
local function ResetKeyBindingOption()
  X2Hotkey:InitOptionHotKey()
  local subFrames = optionFrame.contentWindow.pageWindow.subFrames
  for i = GAME_OPTION_COUNT + 1, TOTAL_OPTION_COUNT do
    subFrames[i]:Init()
  end
end
local resetInfos = {
  {
    title = locale.menu.optionwindow.resetUI,
    func = ResetGameOption
  },
  {
    title = locale.menu.optionwindow.resetKeyBinding,
    func = ResetKeyBindingOption
  }
}
local function CreateMenuListFrame(parent)
  local frame = CreateScrollWindow(parent, "menuListFrame", 0)
  frame:RemoveAllAnchors()
  frame:AddAnchor("TOPLEFT", parent, 0, 0)
  local height = parent:GetHeight()
  frame:SetExtent(200, height)
  frame:Show(true)
  frame.totalHeight = 0
  local bg = CreateContentBackground(frame, "TYPE3", "brown")
  bg:AddAnchor("TOPLEFT", frame, -sideMargin, -sideMargin * 2)
  bg:AddAnchor("BOTTOMRIGHT", frame, sideMargin, sideMargin * 2)
  frame.categoryFrames = {}
  function frame:InsertMenuCategory(title, subCategoryTitle, subFrameIndex, resetKind, visibleRestartTip)
    local width = frame:GetWidth() - 30
    local categoryFrame
    for i = 1, #frame.categoryFrames do
      if frame.categoryFrames[i].titleLabel ~= nil and frame.categoryFrames[i].titleLabel:GetText() == title then
        categoryFrame = frame.categoryFrames[i]
      end
    end
    if categoryFrame == nil then
      categoryFrame = frame:CreateChildWidget("emptywidget", "categoryFrames", #frame.categoryFrames + 1, true)
      categoryFrame:Show(true)
      if #frame.categoryFrames == 1 then
        categoryFrame:AddAnchor("TOPLEFT", frame, 15, 0)
      else
        categoryFrame:AddAnchor("TOPLEFT", frame.categoryFrames[#frame.categoryFrames - 1], "BOTTOMLEFT", 0, sideMargin / 2)
      end
      local titleLabel = W_CTRL.CreateLabel("titleLabel", categoryFrame)
      titleLabel:SetText(title)
      titleLabel:SetExtent(width, labelHeight)
      titleLabel:AddAnchor("TOPLEFT", categoryFrame, 0, 0)
      titleLabel.style:SetAlign(ALIGN_LEFT)
      titleLabel.style:SetFontSize(FONT_SIZE.LARGE)
      titleLabel.style:SetColorByKey("high_title")
      categoryFrame.titleLabel = titleLabel
      categoryFrame.buttons = {}
    end
    local button = CreateEmptyButton(string.format("buttons[%d]", #categoryFrame.buttons + 1), categoryFrame)
    ApplyButtonSkin(button, BUTTON_CONTENTS.OPTION_LIST)
    if #categoryFrame.buttons == 0 then
      button:AddAnchor("TOPLEFT", categoryFrame.titleLabel, "BOTTOMLEFT", 0, 3)
    else
      button:AddAnchor("TOPLEFT", categoryFrame.buttons[#categoryFrame.buttons], "BOTTOMLEFT", 0, 0)
    end
    button:SetText(subCategoryTitle)
    button:SetExtent(width, LIST_BUTTON_HEIGHT)
    button.style:SetAlign(ALIGN_LEFT)
    categoryFrame.buttons[#categoryFrame.buttons + 1] = button
    button.subFrameIndex = subFrameIndex
    function button:OnClick(arg)
      if arg == "LeftButton" then
        local pageTitle = string.format("%s - %s", categoryFrame.titleLabel:GetText(), self:GetText())
        optionFrame.contentWindow.pageWindow.titleLabel:SetText(pageTitle)
        optionFrame:SelectSubFrame(self.subFrameIndex)
        optionFrame:ResetListButtons()
        SetBGPushed(button, true, GetOptionListButtonFontColor())
        if resetKind == nil or not X2:IsEnteredWorld() then
          optionFrame.contentWindow.buttonSet:UpdateButton("reset", {visible = false})
        else
          optionFrame.contentWindow.buttonSet:UpdateButton("reset", {
            visible = true,
            [W_MODULE.ATTRIBUTE.TEXT] = resetInfos[resetKind].title,
            tooltip = resetInfos[resetKind].tooltip
          })
          local resetBtn = optionFrame.contentWindow.buttonSet:GetButton("reset")
          resetBtn.resetProc = resetInfos[resetKind].func
        end
        optionFrame.contentWindow.buttonSet:UpdateButton("releaseKeyBinding", {
          visible = resetKind == RESET_KEY_BINDING_OPTION
        })
        optionFrame.contentWindow.restartTip:Show(visibleRestartTip)
      end
    end
    button:SetHandler("OnClick", button.OnClick)
    categoryFrame:SetExtent(width, labelHeight + LIST_BUTTON_HEIGHT * #categoryFrame.buttons + sideMargin / 2)
    local totalHeight = 0
    for i = 1, #frame.categoryFrames do
      totalHeight = totalHeight + frame.categoryFrames[i]:GetHeight()
    end
    self.totalHeight = totalHeight
  end
  parent.menuListFrame = frame
  return frame
end
optionFrame = nil
function CreateOptionFrame()
  local frame = CreateWindow("optionFrame", "UIParent")
  frame:Show(false)
  frame:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680), 615)
  frame:SetCloseOnEscape(true)
  frame:AddAnchor("CENTER", "UIParent", 0, 0)
  frame:SetTitle(locale.menu.option)
  frame:SetSounds("option")
  frame:EnableHidingIsRemove(true)
  function frame.titleBar.closeButton:OnClick()
    if frame:IsVisible() then
      ToggleOptionFrame(false)
    end
  end
  frame.titleBar.closeButton:SetHandler("OnClick", frame.titleBar.closeButton.OnClick)
  local contentWindow = frame:CreateChildWidget("emptywidget", "contentWindow", 0, true)
  contentWindow:AddAnchor("TOPLEFT", frame, sideMargin, titleMargin + sideMargin)
  contentWindow:AddAnchor("BOTTOMRIGHT", frame, -sideMargin, bottomMargin + -20)
  contentWindow:Show(true)
  local menuListFrame = CreateMenuListFrame(contentWindow)
  local pageWindow = contentWindow:CreateChildWidget("emptywidget", "pageWindow", 0, true)
  pageWindow:AddAnchor("TOPLEFT", menuListFrame, "TOPRIGHT", sideMargin / 2, 0)
  pageWindow:AddAnchor("BOTTOMRIGHT", contentWindow, 0, 0)
  pageWindow:Show(true)
  pageWindow.parent = contentWindow
  local titleLabel = W_CTRL.CreateLabel("titleLabel", pageWindow)
  titleLabel:AddAnchor("TOPLEFT", pageWindow, 0, 0)
  titleLabel:SetHeight(25)
  titleLabel:SetAutoResize(true)
  titleLabel:SetInset(5, 0, 0, 10)
  titleLabel.style:SetFontSize(FONT_SIZE.LARGE)
  titleLabel.style:SetAlign(ALIGN_LEFT)
  titleLabel.style:SetColorByKey("high_title")
  pageWindow.titleLabel = titleLabel
  local restartTip = contentWindow:CreateChildWidget("label", "restartTip", 0, true)
  restartTip:SetText(locale.menu.optionwindow.restartTip)
  restartTip:SetExtent(200, FONT_SIZE.MIDDLE)
  restartTip:AddAnchor("TOPLEFT", pageWindow, "BOTTOMLEFT", 5, 12)
  restartTip.style:SetAlign(ALIGN_LEFT)
  restartTip.style:SetColorByKey("gray")
  local buttonSet = W_MODULE:Create("buttonSet", contentWindow, W_MODULE.TYPES.BUTTON_SET, nil, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = contentWindow:GetWidth()
  })
  buttonSet:AddAnchor("BOTTOM", frame, 0, -MARGIN.WINDOW_SIDE)
  buttonSet:AddButton("reset", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.menu.optionwindow.resetUI,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    visible = false,
    clickFunc = function(self)
      if self.resetProc ~= nil then
        self.resetProc()
      end
    end
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      frame:Cancel()
      ToggleOptionFrame(false)
    end
  })
  buttonSet:AddButton("apply", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "apply"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      frame:Save()
    end
  })
  local releaseKeyBindingKey = "releaseKeyBinding"
  buttonSet:AddButton(releaseKeyBindingKey, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(OPTION_TEXT, "option_window_release_key_binding"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    [W_MODULE.ATTRIBUTE.ENABLE] = false,
    visible = false,
    tooltip = GetUIText(TOOLTIP_TEXT, "option_window_key_release_button_tooltip")
  })
  local lastKeyBidingWidget, lastKeyBidingPage
  function pageWindow:SetLastKeyBidingWidget(widget, frame)
    lastKeyBidingWidget = widget
    lastKeyBidingPage = frame
    buttonSet:UpdateButton(releaseKeyBindingKey, {
      [W_MODULE.ATTRIBUTE.ENABLE] = lastKeyBidingWidget ~= nil
    })
  end
  local localeOptionWnd = locale.optionWindow
  pageWindow.subFrames = {}
  local funcTable = {
    {
      func = CreateBasicScreenOptionFrame,
      titleText = localeOptionWnd.screen.title,
      buttonText = localeOptionWnd.screen.menuText[1],
      resetKind = nil,
      visibleRestartTip = true,
      showLoginStage = true
    },
    {
      func = CreateAdvancedScreenOptionFrame,
      titleText = localeOptionWnd.screen.title,
      buttonText = localeOptionWnd.screen.menuText[2],
      resetKind = nil,
      visibleRestartTip = true,
      showLoginStage = true
    },
    {
      func = CreateSoundOptionFrame,
      titleText = localeOptionWnd.sound.title,
      buttonText = localeOptionWnd.sound.setDefault,
      resetKind = nil,
      visibleRestartTip = false,
      showLoginStage = true
    },
    {
      func = CreateNameTagOptionFrame,
      titleText = localeOptionWnd.interface.title,
      buttonText = localeOptionWnd.interface.menuText[1],
      resetKind = RESET_GAME_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreateGameInfoOptionFrame,
      titleText = localeOptionWnd.interface.title,
      buttonText = localeOptionWnd.interface.menuText[2],
      resetKind = RESET_GAME_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreateFunctionOptionFrame,
      titleText = localeOptionWnd.interface.title,
      buttonText = localeOptionWnd.interface.menuText[3],
      resetKind = RESET_GAME_OPTION,
      visibleRestartTip = false,
      showLoginStage = true
    },
    {
      func = CreateInterfaceActionBarOptionFrame,
      titleText = localeOptionWnd.interface.title,
      buttonText = localeOptionWnd.interface.menuText[4],
      resetKind = RESET_GAME_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreateInterfaceAddonOptionFrame,
      titleText = localeOptionWnd.interface.title,
      buttonText = localeOptionWnd.interface.menuText[5],
      resetKind = nil,
      visibleRestartTip = true,
      showLoginStage = true
    },
    {
      func = CreatekeyBindgingFrame,
      titleText = localeOptionWnd.key.title,
      buttonText = localeOptionWnd.key.menuText[1],
      resetKind = RESET_KEY_BINDING_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreatekeyBindgingFrame,
      titleText = localeOptionWnd.key.title,
      buttonText = localeOptionWnd.key.menuText[2],
      resetKind = RESET_KEY_BINDING_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreatekeyBindgingFrame,
      titleText = localeOptionWnd.key.title,
      buttonText = localeOptionWnd.key.menuText[3],
      resetKind = RESET_KEY_BINDING_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreatekeyBindgingFrame,
      titleText = localeOptionWnd.key.title,
      buttonText = localeOptionWnd.key.menuText[4],
      resetKind = RESET_KEY_BINDING_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreatekeyBindgingFrame,
      titleText = localeOptionWnd.key.title,
      buttonText = localeOptionWnd.key.menuText[5],
      resetKind = RESET_KEY_BINDING_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreatekeyBindgingFrame,
      titleText = localeOptionWnd.key.title,
      buttonText = localeOptionWnd.key.menuText[6],
      resetKind = RESET_KEY_BINDING_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    },
    {
      func = CreatekeyBindgingFrame,
      titleText = localeOptionWnd.key.title,
      buttonText = localeOptionWnd.key.menuText[7],
      resetKind = RESET_KEY_BINDING_OPTION,
      visibleRestartTip = false,
      showLoginStage = false
    }
  }
  for i = 1, #funcTable do
    local skip = true
    if funcTable[i].showLoginStage then
      skip = false
    elseif X2:IsEnteredWorld() and not X2:IsInClientDrivenZone() then
      skip = false
    end
    if not skip then
      if funcTable[i].func ~= nil then
        local subFrame = funcTable[i].func(pageWindow, i)
        pageWindow.subFrames[i] = subFrame
      end
      menuListFrame:InsertMenuCategory(funcTable[i].titleText, funcTable[i].buttonText, i, funcTable[i].resetKind, funcTable[i].visibleRestartTip)
    end
  end
  menuListFrame:ResetScroll(menuListFrame.totalHeight)
  buttonSet:UpdateButton(releaseKeyBindingKey, {
    clickFunc = function()
      if lastKeyBidingWidget ~= nil then
        if lastKeyBidingWidget.arg ~= nil then
          X2Hotkey:RemoveOptionBinding(lastKeyBidingWidget.action, lastKeyBidingWidget.keyType, lastKeyBidingWidget.arg)
        else
          X2Hotkey:RemoveOptionBinding(lastKeyBidingWidget.action, lastKeyBidingWidget.keyType, 0)
        end
      end
      lastKeyBidingPage:Init()
    end
  })
  function frame:Init()
    X2Hotkey:BindingToOption()
    self:ResetListButtons()
    local button = self.contentWindow.menuListFrame.categoryFrames[1].buttons[1]
    SetBGPushed(button, true, GetOptionListButtonFontColor())
    local pageTitle = string.format("%s - %s", self.contentWindow.menuListFrame.categoryFrames[1].titleLabel:GetText(), button:GetText())
    self.contentWindow.pageWindow.titleLabel:SetText(pageTitle)
    for k, v in pairs(pageWindow.subFrames) do
      if pageWindow.subFrames[k] ~= nil then
        pageWindow.subFrames[k]:Init()
      end
    end
    pageWindow.subFrames[2]:AdjustUserSetGraphicQuality()
    X2Option:RemoveModifiedOption()
  end
  function frame:DiableOptimizationAndSave()
    local stampKey = "diable_optimization_by_option"
    local savedStamp = UI:GetUIStamp(stampKey)
    if savedStamp ~= nil and savedStamp == "ignore" then
      X2Option:OptimizationEnable(false)
      frame:DoSave()
      return
    end
    local function DialogHandler(wnd)
      wnd:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "optimization_button_off"))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "optimization_disable_by_option_text")
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      local checkData = {
        text = GetUIText(COMMON_TEXT, "dont_show_popup"),
        stamp = {key = stampKey, subKey = "ignore"}
      }
      wnd:RegisterStack(W_MODULE:Create("checkbox", wnd, W_MODULE.TYPES.CHECKBOX, checkData))
      function wnd:OkProc()
        X2Option:OptimizationEnable(false)
        frame:DoSave()
        ToggleOptionFrame(false)
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
  end
  function frame:Save()
    if X2:IsEnteredWorld() and X2Option:GetOptionItemValue(OIT_OPTION_OPTIMIZATION_ENABLE) ~= 0 then
      self:DiableOptimizationAndSave()
      return
    end
    self:DoSave()
  end
  function frame:DoSave()
    for k, v in pairs(pageWindow.subFrames) do
      if pageWindow.subFrames[k] ~= nil then
        pageWindow.subFrames[k]:Save()
      end
    end
    X2Hotkey:SaveHotKey()
    X2NameTag:SetNameTag()
    if frame:IsExistWarningAllSubOptions() == true then
      frame:ShowWarningInAllSubOptions()
    end
    X2Option:Save()
    ToggleOptionFrame(false)
  end
  function frame:Cancel()
    for k, v in pairs(pageWindow.subFrames) do
      if pageWindow.subFrames[k] ~= nil then
        pageWindow.subFrames[k]:Cancel()
      end
    end
  end
  frame:SetHandler("OnCloseByEsc", frame.Cancel)
  function frame:OnHide()
    optionFrame = nil
  end
  frame:SetHandler("OnHide", frame.OnHide)
  function frame:SelectSubFrame(index)
    for k, v in pairs(pageWindow.subFrames) do
      if pageWindow.subFrames[k] ~= nil then
        pageWindow.subFrames[k]:Show(k == index)
      end
    end
  end
  function frame:ResetListButtons()
    for i = 1, #self.contentWindow.menuListFrame.categoryFrames do
      local categoryFrame = self.contentWindow.menuListFrame.categoryFrames[i]
      if categoryFrame ~= nil then
        for j = 1, #categoryFrame.buttons do
          local button = categoryFrame.buttons[j]
          SetBGPushed(button, false, GetOptionListButtonFontColor())
        end
      end
    end
  end
  function frame:ShowProc()
    self:Init()
    self:SelectSubFrame(1)
    if skillAlertOptionWnd ~= nil then
      skillAlertOptionWnd:Show(false)
    end
  end
  function frame:IsExistWarningAllSubOptions()
    for _, wnd in pairs(pageWindow.subFrames) do
      if wnd.IsExistWarning ~= nil and wnd:IsExistWarning() == true then
        return true
      end
    end
    return false
  end
  function frame:ShowWarningInAllSubOptions()
    for _, wnd in pairs(pageWindow.subFrames) do
      if wnd.ShowWarningMessage ~= nil and wnd:ShowWarningMessage() == true then
        return
      end
    end
  end
  return frame
end
function ToggleOptionFrame(show)
  local optionFrameVisible
  if optionFrame == nil then
    optionFrame = CreateOptionFrame()
    ADDON:RegisterContentWidget(UIC_OPTION_FRAME, optionFrame)
    optionFrameVisible = false
  else
    optionFrameVisible = optionFrame:IsVisible()
  end
  if show == false then
    local subFrames = optionFrame.contentWindow.pageWindow.subFrames
    if subFrames[#subFrames].ConfirmHotkeyModifyMode ~= nil then
      subFrames[#subFrames]:ConfirmHotkeyModifyMode()
    end
    ShowSkillAlertOptionWnd(false)
  end
  if show ~= nil then
    optionFrame:Show(show)
  else
    optionFrame:Show(not optionFrameVisible)
  end
end
