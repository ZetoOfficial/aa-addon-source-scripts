local GetCheckedSagaQuest = function()
  return nil
end
local CreateTitleWnd = function(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:SetHeight(32)
  wnd.mainKey = nil
  wnd.subkey = nil
  local line = wnd:CreateDrawable(TEXTURE_PATH.DEFAULT, "line_01", "background")
  line:SetTextureColor("black_50")
  line:SetWidth(180)
  line:AddAnchor("TOPLEFT", wnd, 0, 0)
  line:AddAnchor("TOPRIGHT", wnd, 0, 0)
  local toggle = wnd:CreateChildWidget("button", "toggle", 0, true)
  toggle:AddAnchor("TOPRIGHT", line, "BOTTOMRIGHT", 0, 0)
  toggle:SetStyle("quest_close")
  toggle.isOpen = true
  local title = wnd:CreateChildWidget("label", "title", 0, true)
  title:SetHeight(toggle:GetHeight())
  title.style:SetFontSize(FONT_SIZE.LARGE)
  title.style:SetSnap(true)
  title.style:SetShadow(true)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetEllipsis(true)
  title:AddAnchor("TOPLEFT", line, "BOTTOMLEFT", 20, 0)
  title:AddAnchor("TOPRIGHT", toggle, "TOPLEFT", 0, 0)
  title.style:SetColorByKey("level_successor")
  function wnd:SetInfo(mainkey, subkey)
    self.mainKey = mainkey
    self.subkey = subkey
  end
  function wnd:SetLineVisible(visible)
    line:SetVisible(visible)
    line:SetHeight(visible and 3 or 0)
  end
  function wnd:OnClick()
    if self.mainKey ~= nil and self.subkey ~= nil then
      local info = {
        main = self.mainKey,
        depth = 2,
        key = self.subkey
      }
      ADDON:ShowContent(UIC_CHRONICLE_BOOK_WND, true, info)
    end
  end
  wnd:SetHandler("OnClick", wnd.OnClick)
  return wnd
end
local CreateBodyWnd = function(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local line = wnd:CreateDrawable(TEXTURE_PATH.DEFAULT, "line_01", "background")
  line:SetTextureColor("black_50")
  line:SetWidth(180)
  line:AddAnchor("TOPLEFT", wnd, 0, 0)
  line:AddAnchor("TOPRIGHT", wnd, 0, 0)
  wnd.line = line
  local emptyLabel = wnd:CreateChildWidget("textbox", "emptyLabel", 0, true)
  emptyLabel:AddAnchor("TOPLEFT", line, 7, 5)
  emptyLabel:SetExtent(questLocale.notifier.gridWidth, 45)
  emptyLabel:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
  emptyLabel.style:SetColorByKey("original_light_gray")
  emptyLabel:Show(false)
  wnd.grid = nil
  wnd.qType = nil
  wnd.mainKey = nil
  wnd.emptyLabel = emptyLabel
  wnd:ReleaseHandler("OnClick")
  local offsetY = 10
  function wnd:ApplyHeight()
    local height = line:GetHeight() + offsetY
    if self.grid ~= nil then
      height = height + self.grid:GetHeight()
    end
    if self.emptyLabel:IsVisible() then
      height = height + self.emptyLabel:GetHeight()
    end
    self:SetHeight(height)
  end
  function wnd:ResetBody()
    if self.emptyLabel ~= nil then
      self.emptyLabel:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_empty_notifier_msg"))
      self.emptyLabel:Show(true)
    end
    self.mainKey = nil
    self.qType = nil
    if self.grid == nil then
      return
    end
    if self.grid.clockWnd ~= nil then
      self.grid.clockWnd:Show(false)
      self.grid.clockWnd:ReleaseHandler("OnEvent")
    end
    self.grid:Show(false)
    self.grid:RemoveAllItems()
    self.grid.isUsed = false
    self.grid.questType = nil
    if self.grid.navigation.ReleaseEventHandler ~= nil then
      self.grid.navigation:ReleaseEventHandler()
    end
    if self.grid.ReleaseEventHandler ~= nil then
      self.grid:ReleaseEventHandler()
    end
    self.grid = nil
  end
  function wnd:RefreshList(mainKey, qType)
    self:ResetBody()
    self:ApplyHeight()
    if qType == nil then
      return
    end
    self.mainKey = mainKey
    self.qType = qType
    local questInfo = GetQuestInfo(IndexFromQuestType(qType), qType)
    if questInfo == nil then
      return
    end
    if questInfo.status == 0 then
      self.emptyLabel:SetText(GetCommonText("chronicle_default_notifier_msg", questInfo.title))
    else
      local grid, height
      grid, height = MakeNotifierQuestObjectiveGrid(self, questInfo)
      grid:RemoveAllAnchors()
      grid:AddAnchor("TOPLEFT", self, 7, offsetY)
      grid:SetExtent(questLocale.notifier.gridWidth, height)
      grid:Show(true)
      SetNotifierNavigationEventHandler(grid.navigation, questInfo.questType)
      grid:SetItemInset(1, 1, 0, -5, 0, 0)
      grid:SetItem(grid.navigation, 1, 1, true, 0, true)
      MakeNotifierQuestEmptyWidgetEventHandler(grid, grid.title, questInfo.questIndex, questInfo.questType)
      function grid:OnClick()
        if mainKey ~= nil and qType ~= nil then
          local info = {
            main = mainKey,
            depth = 2,
            key = qType
          }
          ADDON:ShowContent(UIC_CHRONICLE_BOOK_WND, true, info)
        end
      end
      grid:SetHandler("OnClick", grid.OnClick)
      self.grid = grid
      self.emptyLabel:Show(false)
    end
    self:ApplyHeight()
  end
  return wnd
end
local function CreateSagaGroupWnd(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local titleWnd = CreateTitleWnd("titleWnd", wnd)
  titleWnd:AddAnchor("TOPLEFT", wnd, 0, 0)
  titleWnd:AddAnchor("TOPRIGHT", wnd, 0, 0)
  titleWnd.title:SetText("")
  local bodyWnd = CreateBodyWnd("bodyWnd", wnd)
  bodyWnd:AddAnchor("TOPLEFT", titleWnd, "BOTTOMLEFT", 0, 0)
  bodyWnd:AddAnchor("TOPRIGHT", titleWnd, "BOTTOMRIGHT", 0, 0)
  bodyWnd:Show(true)
  wnd.mainKey = nil
  wnd.qType = nil
  wnd.toggleCallbackFunc = nil
  local UpdateNotifierDecal = function(qType, status)
    if qType == nil then
      return
    end
    if status then
      X2Map:UpdateNotifyQuestInfo(0, qType, true)
    else
      X2Map:RemoveNotifyQuestInfo(qType)
    end
  end
  function wnd:ApplyHeight()
    local height = titleWnd:GetHeight()
    if bodyWnd:IsVisible() then
      height = height + bodyWnd:GetHeight()
    end
    self:SetHeight(height)
  end
  function wnd:RefreshList(mainKey, qType)
    bodyWnd:RefreshList(mainKey, qType)
    self:ApplyHeight()
  end
  function wnd:SetToggleCallback(func)
    self.toggleCallbackFunc = func
  end
  function wnd:ResetData()
    UpdateNotifierDecal(self.qType, false)
    self.mainKey = nil
    self.qType = nil
    self.toggleCallbackFunc = nil
    bodyWnd:RefreshList(nil, nil)
  end
  function wnd:SetData(mainKey, qType)
    UpdateNotifierDecal(self.qType, false)
    self.mainKey = mainKey
    self.qType = qType
    if mainKey ~= nil then
      local info = X2Quest:GetChronicleInfoByMainKey(mainKey)
      if info ~= nil and info.title ~= nil then
        titleWnd.title:SetText(info.title)
      else
        titleWnd.title:SetText(GetUIText(COMMON_TEXT, "unknown_name"))
      end
      titleWnd:SetInfo(mainKey, qType)
      titleWnd.title:Show(true)
      if qType ~= nil and X2Quest:GetChronicleNotifierCheckStatus(qType) then
        UpdateNotifierDecal(qType, true)
      end
    end
  end
  function wnd:SetOpenState(open)
    titleWnd.toggle.isOpen = open
    if open == true then
      titleWnd.toggle:SetStyle("quest_close")
    else
      titleWnd.toggle:SetStyle("quest_open")
    end
    bodyWnd:Show(open)
    self:ApplyHeight()
    if self.toggleCallbackFunc ~= nil then
      self.toggleCallbackFunc(open)
    end
  end
  function titleWnd.toggle:OnClick()
    wnd:SetOpenState(not titleWnd.toggle.isOpen)
  end
  titleWnd.toggle:SetHandler("OnClick", titleWnd.toggle.OnClick)
  wnd:ApplyHeight()
  return wnd
end
function SetViewOfChronicleNotifierWnd(id, parent)
  local wnd = CreateScrollWindow(parent, id, 0)
  wnd:SetValue(0)
  wnd:ResetScroll(0)
  wnd.sagaGroups = {}
  wnd.lastWnd = nil
  wnd.firstWnd = nil
  function wnd:AnchorLast(subwnd)
    if self.firstWnd == subwnd then
      self.lastWnd = subwnd
      return
    end
    subwnd:RemoveAllAnchors()
    if self.lastWnd == nil then
      self.firstWnd = subwnd
      self.scroll.vs:SetValue(0, true)
      subwnd:AddAnchor("TOPLEFT", self.content, 0, 10)
      subwnd:AddAnchor("TOPRIGHT", self.content, 0, 0)
      subwnd.titleWnd:SetLineVisible(false)
    else
      subwnd:AddAnchor("TOPLEFT", self.lastWnd, "BOTTOMLEFT", 0, 0)
      subwnd:AddAnchor("TOPRIGHT", self.lastWnd, "BOTTOMRIGHT", 0, 0)
      subwnd.titleWnd:SetLineVisible(true)
    end
    self.lastWnd = subwnd
  end
  function wnd:CreateNotifierItem(id, mainKey, qType)
    local sagaWnd = CreateSagaGroupWnd(id, self.content)
    if sagaWnd ~= nil then
      sagaWnd:SetData(mainKey, qType)
    end
    return sagaWnd
  end
  return wnd
end
