W_TAB = {}
function DrawTabSkin(tab, tabWindow, selectedButton, styleInfo)
  if styleInfo == nil then
    styleInfo = {lineType = "TYPE2", useBg = true}
  end
  local firstLine, secondLine = CreateLine(tab, styleInfo.lineType, "background")
  firstLine:AddAnchor("TOPLEFT", tabWindow, -17, -3)
  firstLine:AddAnchor("TOPRIGHT", selectedButton, "BOTTOMLEFT", 2, 0)
  tab.firstLine = firstLine
  secondLine:AddAnchor("TOPLEFT", selectedButton, "BOTTOMRIGHT", -2, -3)
  secondLine:AddAnchor("TOPRIGHT", tabWindow, 15, 0)
  tab.secondLine = secondLine
  if styleInfo.useBg then
    local bg = tab:CreateDrawable(TEXTURE_PATH.TAB_LIST, "tab_bg", "background")
    bg:AddAnchor("TOPLEFT", tab, -16, 29)
    bg:AddAnchor("BOTTOMRIGHT", tab, 16, 0)
  end
end
function ReAnhorTabLine(widget, index, style)
  if style == "customizing_pupil_range" then
    if widget.firstLine ~= nil then
      if index == 1 then
        widget.firstLine:SetVisible(false)
      else
        widget.firstLine:SetVisible(true)
        widget.firstLine:RemoveAllAnchors()
        widget.firstLine:AddAnchor("TOPLEFT", widget.window[index], 0, 0)
        widget.firstLine:AddAnchor("TOPRIGHT", widget.selectedButton[index], "BOTTOMLEFT", 1, 0)
      end
    end
    if widget.secondLine ~= nil then
      widget.secondLine:RemoveAllAnchors()
      widget.secondLine:AddAnchor("TOPLEFT", widget.selectedButton[index], "BOTTOMRIGHT", -1, 0)
      widget.secondLine:AddAnchor("TOPRIGHT", widget.window[index], 1, 0)
    end
  else
    if widget.firstLine ~= nil then
      widget.firstLine:RemoveAllAnchors()
      widget.firstLine:AddAnchor("TOPLEFT", widget.window[index], -15, -1)
      widget.firstLine:AddAnchor("TOPRIGHT", widget.selectedButton[index], "BOTTOMLEFT", 2, 0)
    end
    if widget.secondLine ~= nil then
      widget.secondLine:RemoveAllAnchors()
      widget.secondLine:AddAnchor("TOPLEFT", widget.selectedButton[index], "BOTTOMRIGHT", -2, -1)
      widget.secondLine:AddAnchor("TOPRIGHT", widget.window[index], 15, 0)
    end
  end
end
local InitForStackInTab = function(tab)
  local moduleTypeStr = "moduleType"
  local widgetStr = "widget"
  local keyStr = "key"
  local stack = {}
  local function Find(tabIndex, key)
    for i, v in ipairs(stack[tabIndex]) do
      if v[keyStr] == key then
        return true
      end
    end
    return false
  end
  local startOffset = 10
  local commonTabIndex = 1
  local maxTabIndex = 0
  function tab:RegisterStack(tabIndex, widget, offset)
    if tab.selectedButton == nil then
      UIParent:DevLog("[tab stack system] you must add tab, need tab button.")
      return
    end
    if tab.window == nil then
      UIParent:DevLog("[tab stack system] you must add tab, need tab window.")
    end
    if tabIndex < 0 and tabIndex > #tab.window then
      UIParent:DevLog("[tab stack system] Tab index is invalid.")
    end
    local forceIndex = tabIndex + 1
    if stack[forceIndex] == nil then
      stack[forceIndex] = {}
      if forceIndex > maxTabIndex then
        maxTabIndex = forceIndex
      end
    end
    local stackCount = #stack[forceIndex]
    local stackTarget = stack[forceIndex]
    local moduleType
    if widget.GetModuleType ~= nil then
      moduleType = widget:GetModuleType()
    end
    local key = widget:GetId()
    local anchorTarget = tabIndex == 0 and tab or tab.window[tabIndex]
    local calcOffset = offset or 0
    if stackCount == 0 then
      if maxTabIndex == commonTabIndex then
        widget:AddAnchor("TOP", anchorTarget, 0, tab.selectedButton[1]:GetHeight() + startOffset + calcOffset)
      else
        widget:AddAnchor("TOP", anchorTarget, 0, startOffset + calcOffset)
      end
    else
      if Find(forceIndex, key) then
        UIParent:DevLog(string.format("[tab stack system] the widget is already added. check please, widget name: %s", widget:GetName()))
        return widget
      end
      local prevStackInfo = stackTarget[#stackTarget]
      if moduleType ~= nil and prevStackInfo[moduleTypeStr] ~= nil and calcOffset == 0 then
        calcOffset = W_MODULE:AnchorOffset(moduleType, prevStackInfo[moduleTypeStr])
      end
      widget:AddAnchor("TOP", prevStackInfo[widgetStr], "BOTTOM", 0, calcOffset)
    end
    table.insert(stackTarget, {
      [moduleTypeStr] = moduleType,
      [widgetStr] = widget,
      [keyStr] = key
    })
    return widget
  end
  local function GetAutoHeightByStack()
    local highest = 0
    if maxTabIndex == commonTabIndex then
      if #stack == 0 then
        return tab.selectedButton[1]:GetHeight()
      end
      for i, tabStack in ipairs(stack) do
        local _, yOffset = F_LAYOUT.GetExtentWidgets(tab.selectedButton[1], tabStack[#tabStack][widgetStr])
        if highest < yOffset then
          highest = yOffset
        end
      end
    else
      for i = commonTabIndex + 1, maxTabIndex do
        if stack[i] ~= nil then
          local _, yOffset = F_LAYOUT.GetExtentWidgets(stack[i][1][widgetStr], stack[i][#stack[i]][widgetStr])
          if highest < yOffset then
            highest = yOffset
          end
        end
      end
      highest = highest + tab.selectedButton[1]:GetHeight() + startOffset
    end
    return highest
  end
  function tab:ApplyAutoHeightByStack()
    self:SetHeight(GetAutoHeightByStack())
  end
end
function W_TAB.CreateTab(id, parent, style)
  local tab = parent:CreateChildWidget("tab", id, 0, true)
  tab:AddAnchor("TOPLEFT", parent, MARGIN.WINDOW_SIDE, MARGIN.WINDOW_TITLE)
  tab:AddAnchor("BOTTOMRIGHT", parent, -MARGIN.WINDOW_SIDE, -MARGIN.WINDOW_SIDE)
  tab:SetCorner("TOPLEFT")
  local tabButtonMaxWidth = 0
  tab.style = style
  local GetTabStyleInfo = function(style)
    local styles = {
      default = {
        selected = BUTTON_BASIC.TAB_SELECT,
        unselected = BUTTON_BASIC.TAB_UNSELECT,
        lineType = "TYPE2",
        useBg = true,
        fixedWidth = 0,
        tabGap = -1
      },
      uthstin_page_tab = {
        selected = BUTTON_BASIC.TAB_SELECT,
        unselected = BUTTON_BASIC.TAB_UNSELECT,
        lineType = "TYPE2",
        useBg = false,
        fixedWidth = 64,
        tabGap = -1
      },
      customizing_pupil_range = {
        selected = {
          drawableType = "threePart",
          path = TEXTURE_PATH.DEFAULT_NEW,
          coordsKey = "tab_selected",
          autoResize = true,
          fontColor = {
            normal = F_COLOR.GetColor("bright_gray", false),
            highlight = F_COLOR.GetColor("bright_gray", false),
            pushed = F_COLOR.GetColor("bright_gray", false),
            disabled = F_COLOR.GetColor("bright_gray", false)
          },
          fontInset = {
            left = 15,
            right = 15,
            top = 0,
            bottom = 0
          },
          fontSize = FONT_SIZE.LARGE
        },
        unselected = {
          drawableType = "threePart",
          path = TEXTURE_PATH.DEFAULT_NEW,
          coordsKey = "tab_unselected",
          autoResize = true,
          fontColor = {
            normal = F_COLOR.GetColor("bright_gray", false),
            highlight = F_COLOR.GetColor("bright_gray", false),
            pushed = F_COLOR.GetColor("bright_gray", false),
            disabled = F_COLOR.GetColor("bright_gray", false)
          },
          fontInset = {
            left = 15,
            right = 15,
            top = 0,
            bottom = 0
          },
          fontSize = FONT_SIZE.LARGE
        },
        lineType = "TYPE5",
        useBg = false,
        fixedWidth = 0,
        tabGap = 0
      },
      instance_scoreboard = {
        selected = BUTTON_BASIC.TAB_SELECT_BATTLEFIELD_RESULT,
        unselected = BUTTON_BASIC.TAB_UNSELECT_BATTLEFIELD_RESULT,
        lineType = nil,
        useBg = false,
        fixedWidth = 148,
        tabGap = 3,
        tabOffset = 25
      },
      troop = {
        selected = BUTTON_BASIC.TAB_SELECT_RAID,
        unselected = BUTTON_BASIC.TAB_UNSELECT_RAID,
        lineType = nil,
        useBg = false,
        fixedWidth = 0,
        tabGap = 1
      }
    }
    if style == nil then
      style = "default"
    end
    return styles[style]
  end
  InitForStackInTab(tab)
  function tab:AddTabs(textTable)
    for i = 1, #textTable do
      self:AddSimpleTab(textTable[i])
    end
    local styleInfo = GetTabStyleInfo(style)
    tab:UpdateTabButtonWidth()
    tab:SetGap(styleInfo.tabGap)
    if styleInfo.tabOffset ~= nil then
      tab:SetOffset(styleInfo.tabOffset)
    end
    if styleInfo.lineType ~= nil then
      DrawTabSkin(self, self.window[1], self.selectedButton[1], styleInfo)
      ReAnhorTabLine(self, 1, self.style)
    end
  end
  function tab:UpdateTabButtonWidth()
    local buttonTable = {}
    local styleInfo = GetTabStyleInfo(style)
    for i = 1, #self.window do
      ApplyButtonSkin(self.selectedButton[i], styleInfo.selected)
      ApplyButtonSkin(self.unselectedButton[i], styleInfo.unselected)
      table.insert(buttonTable, tab.selectedButton[i])
      table.insert(buttonTable, tab.unselectedButton[i])
    end
    tabButtonMaxWidth = AdjustBtnLongestTextWidth(buttonTable, styleInfo.fixedWidth)
    self:AlignTabButtons()
  end
  local tabChangedTargets = {}
  function tab:RegisterTabChangedTarget(tabIndex, target)
    if target == nil then
      return
    end
    if tab.window[tabIndex] == nil then
      return
    end
    if tabChangedTargets[tabIndex] == nil then
      tabChangedTargets[tabIndex] = {}
    end
    table.insert(tabChangedTargets[tabIndex], target)
  end
  local prevTabIndex
  local function OnTabChanged(self, selected)
    ReAnhorTabLine(self, selected, self.style)
    if prevTabIndex ~= nil then
      X2DialogManager:DeleteByOwnerWindow(tab.window[prevTabIndex]:GetId())
      if tabChangedTargets[prevTabIndex] ~= nil then
        for i, v in ipairs(tabChangedTargets[prevTabIndex]) do
          v:Show(false)
        end
      end
    end
    if self.OnTabChangedProc ~= nil then
      self:OnTabChangedProc(selected)
    end
    prevTabIndex = selected
  end
  tab:SetHandler("OnTabChanged", OnTabChanged)
  function tab:GetTabButtonHeight()
    if self.selectedButton == nil or #self.selectedButton == 0 then
      return 0
    end
    return self.selectedButton[1]:GetHeight()
  end
  function tab:GetTabButtonMaxWidth()
    return tabButtonMaxWidth
  end
  function tab:EnableTab(index, enable)
    if self.window[index] == nil then
      return
    end
    self.selectedButton[index]:Enable(enable)
    self.unselectedButton[index]:Enable(enable)
  end
  function tab:SetTabAlarmImage(index)
    if self.window[index] == nil then
      return
    end
    if self.unselectedButton[index] ~= nil then
      local alarmIcon = self.unselectedButton[index]:CreateDrawable(TEXTURE_PATH.HUD_TEXT, "everyday_n_small", "overlay")
      alarmIcon:AddAnchor("TOPLEFT", self.unselectedButton[index], 0, -3)
      alarmIcon:SetVisible(false)
      self.unselectedButton[index].alarmIcon = alarmIcon
    end
  end
  return tab
end
function W_TAB.CreateImageTab(id, parent)
  local tab = parent:CreateChildWidget("tab", id, 0, true)
  tab.divisionLine = {}
  local function AnchorDivisionLine(index, needRevers)
    if index <= 0 then
      return
    end
    local divisionLine = tab.divisionLine[index]
    if divisionLine == nil then
      return
    end
    local xOffset = index * tab.selectedButton[1]:GetWidth()
    local yOffset = tab.selectedButton[1]:GetHeight() / 2 + 2
    local offset = 0
    if index % 2 == 1 then
      if needRevers then
        xOffset = xOffset - 2
      end
    elseif not needRevers then
      xOffset = xOffset - 2
    end
    divisionLine:RemoveAllAnchors()
    divisionLine:AddAnchor("TOPLEFT", tab, xOffset, yOffset)
  end
  function tab:AddTab(tabInfo)
    if tabInfo.tabName == nil then
      tabInfo.tabName = ""
    end
    self:AddSimpleTab(tabInfo.tabName)
    local tabSize = #self.window
    local selectedBtn = self.selectedButton[tabSize]
    local unselectedBtn = self.unselectedButton[tabSize]
    if tabInfo.defaultTab then
      selectedBtn:SetExtent(BUTTON_SIZE.IMAGE_TAB.WIDTH, BUTTON_SIZE.IMAGE_TAB.HEIGHT)
      unselectedBtn:SetExtent(BUTTON_SIZE.IMAGE_TAB.WIDTH, BUTTON_SIZE.IMAGE_TAB.HEIGHT)
      SetButtonFontColor(selectedBtn, GetButtonDefaultFontColor())
      SetButtonFontColor(unselectedBtn, GetButtonDefaultFontColor())
      selectedBtn:SetInset(0, 0, 2, 0)
      unselectedBtn:SetInset(0, 0, 2, 0)
    else
      ApplyButtonSkin(selectedBtn, tabInfo.buttonStyle)
      ApplyButtonSkin(unselectedBtn, tabInfo.buttonStyle)
    end
    local divisionLine = self:CreateDrawable(TEXTURE_PATH.DEFAULT, "line_column_half_1", "artwork")
    divisionLine:SetTextureColor("default")
    self.divisionLine[tabSize] = divisionLine
    AnchorDivisionLine(tabSize, false)
    if tabInfo.tooltip ~= nil then
      local function OnEnter()
        SetVerticalTooltip(tabInfo.tooltip, selectedBtn)
        SetVerticalTooltip(tabInfo.tooltip, unselectedBtn)
      end
      selectedBtn:SetHandler("OnEnter", OnEnter)
      unselectedBtn:SetHandler("OnEnter", OnEnter)
    end
    if self.firstLine == nil and self.secondLine == nil then
      if styleInfo == nil then
        styleInfo = {lineType = "TYPE2", useBg = false}
      end
      DrawTabSkin(self, self.window[1], self.selectedButton[1], styleInfo)
      self.firstLine:SetVisible(false)
    end
  end
  function tab:AddTabs(tabInfos)
    for i = 1, #tabInfos do
      tab:AddTab(tabInfos[i])
    end
  end
  local prevselected = 0
  local function OnTabChanged(self, selected, viewSelcted)
    if self.OnTabChangedProc ~= nil then
      self:OnTabChangedProc(selected)
    end
    if self.firstLine == nil or self.secondLine == nil or #self.divisionLine == 0 then
      return
    end
    if viewSelcted == 1 then
      self.firstLine:SetVisible(false)
      self.secondLine:RemoveAllAnchors()
      self.secondLine:AddAnchor("TOPLEFT", self.selectedButton[1], "BOTTOMRIGHT", 0, 0)
      self.secondLine:AddAnchor("TOPRIGHT", tab, 11, 0)
      local divisionLine = self.divisionLine[viewSelcted]
      AnchorDivisionLine(1, false)
    else
      local selectedBtn = self.selectedButton[viewSelcted]
      AnchorDivisionLine(viewSelcted, false)
      AnchorDivisionLine(viewSelcted - 1, true)
      self.firstLine:SetVisible(true)
      self.firstLine:RemoveAllAnchors()
      self.firstLine:AddAnchor("TOPLEFT", self.window[1], -10, 0)
      self.firstLine:AddAnchor("TOPRIGHT", self.selectedButton[selected], "BOTTOMLEFT", 0, 0)
      self.secondLine:SetVisible(true)
      self.secondLine:RemoveAllAnchors()
      self.secondLine:AddAnchor("TOPLEFT", self.selectedButton[selected], "BOTTOMRIGHT", 0, 0)
      self.secondLine:AddAnchor("TOPRIGHT", self.window[1], 0, 0)
    end
    prevselected = selected
  end
  tab:SetHandler("OnTabChanged", OnTabChanged)
  function tab:EnableTab(index, enable)
    if self.window[index] == nil then
      return
    end
    self.selectedButton[index]:Enable(enable)
    self.unselectedButton[index]:Enable(enable)
  end
  return tab
end
