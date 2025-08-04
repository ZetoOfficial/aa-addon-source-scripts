local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local mainItemHeight = 50
local subItemHeight = 28
local depthWidth = 30
local toggleIconWidth = 20
local mainItemCnt = 10
local dynamicList
local SetViewOfMainCategoryItem = function(frame)
  local iconBg = frame:CreateChildWidget("emptywidget", "iconBg", 0, true)
  iconBg:SetExtent(20, 20)
  iconBg:AddAnchor("LEFT", frame, 15, 0)
  local statusImg = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, "icon_locked", "artwork")
  statusImg:AddAnchor("TOPLEFT", iconBg, 0, 0)
  statusImg:AddAnchor("BOTTOMRIGHT", iconBg, 0, 0)
  statusImg:Show(false)
  frame.statusImg = statusImg
  local closeButton = frame:CreateChildWidget("button", "closeButton", 0, true)
  closeButton:SetStyle("grid_folder_down_arrow")
  closeButton:AddAnchor("TOPLEFT", iconBg, 3, 1)
  closeButton:Show(false)
  frame.closeButton = closeButton
  local openButton = frame:CreateChildWidget("button", "openButton", 0, true)
  openButton:SetStyle("grid_folder_right_arrow")
  openButton:AddAnchor("TOPLEFT", iconBg, 3, -1)
  openButton:Show(false)
  frame.openButton = openButton
  local title = frame:CreateChildWidget("label", "title", 0, true)
  title.style:SetEllipsis(true)
  title:SetExtent(250, FONT_SIZE.LARGE)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetFontSize(FONT_SIZE.LARGE)
  title:AddAnchor("LEFT", frame, 40, 0)
  title.style:SetColorByKey("middle_title")
  frame.title = title
  local checkbox = CreateCheckButton("checkbox", frame)
  checkbox:AddAnchor("RIGHT", frame, -12, 0)
  checkbox:Show(false)
  frame.checkbox = checkbox
  local selectedImg = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, "slot_ov", "overlay")
  selectedImg:AddAnchor("TOPLEFT", frame, -1, -1)
  selectedImg:AddAnchor("BOTTOMRIGHT", frame, 1, 1)
  selectedImg:Show(false)
  frame.selectedImg = selectedImg
  frame.mainKey = nil
end
local function SetViewOfSubCategoryItem(frame)
  local selectedImg = frame:CreateDrawable(TEXTURE_PATH.HUD, "my_influence_bg", "background")
  selectedImg:SetTextureColor("white")
  selectedImg:AddAnchor("TOPLEFT", frame, 1, 0)
  selectedImg:AddAnchor("BOTTOMRIGHT", frame, -1, 0)
  selectedImg:Show(false)
  frame.selectedImg = selectedImg
  local depthframe = frame:CreateChildWidget("emptywidget", "depthframe", 0, true)
  depthframe:SetExtent(depthWidth, 23)
  depthframe:AddAnchor("LEFT", frame, 15, 0)
  depthframe:Show(false)
  frame.depthFrame = depthframe
  local title = frame:CreateChildWidget("label", "title", 0, true)
  title.style:SetEllipsis(true)
  title:SetExtent(344, FONT_SIZE.MIDDLE)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetFontSize(FONT_SIZE.MIDDLE)
  title:AddAnchor("LEFT", frame, 15, 0)
  title.style:SetColorByKey("default")
  local iconBg = frame:CreateChildWidget("emptywidget", "iconBg", 0, true)
  iconBg:SetExtent(20, 20)
  iconBg:AddAnchor("LEFT", depthframe, 9, 0)
  frame.toggleIcon = iconBg
  local closeButton = frame:CreateChildWidget("button", "closeButton", 0, true)
  closeButton:SetStyle("grid_folder_down_arrow")
  closeButton:AddAnchor("LEFT", iconBg, 0, 2)
  closeButton:Show(false)
  frame.closeButton = closeButton
  local openButton = frame:CreateChildWidget("button", "openButton", 0, true)
  openButton:SetStyle("grid_folder_right_arrow")
  openButton:AddAnchor("LEFT", iconBg, 0, 0)
  openButton:Show(false)
  frame.openButton = openButton
  local cutSceneImg = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, "play", "artwork")
  cutSceneImg:AddAnchor("RIGHT", frame, -15, 0)
  cutSceneImg:Show(false)
  frame.cutSceneImg = cutSceneImg
  frame.title = title
  frame.info = nil
end
local function CreateChronicleStoryMainCategory(subItem, index)
  SetViewOfMainCategoryItem(subItem)
  local OnEnterMainItem = function(self)
  end
  subItem:SetHandler("OnEnter", OnEnterMainItem)
  local function OnToggleButtonClick()
    if dynamicList ~= nil and subItem.mainKey ~= nil then
      dynamicList:ToggleByMainKey(subItem.mainKey)
    end
  end
  subItem.closeButton:SetHandler("OnClick", OnToggleButtonClick)
  subItem.openButton:SetHandler("OnClick", OnToggleButtonClick)
  local function OnCheckBoxClick(self)
    if subItem.mainKey ~= nil then
      X2Quest:ToggleChronicleNotifier(subItem.mainKey)
    end
  end
  subItem.checkbox:SetHandler("OnClick", OnCheckBoxClick)
  function subItem:SetInfo(mainKey, isOpen, frameBg, subListSize, isClicked)
    local function ClickMainCategory(mainKey, isClicked)
      if isClicked == nil or isClicked == false then
        return
      end
      local isExist = X2Quest:IsExistChronicleInfo(mainKey)
      if isExist == nil then
        return
      end
      local touchUpdate = true
      if isExist == true then
        local info = X2Quest:GetChronicleInfoByMainKey(mainKey)
        if info == nil or info.status == nil or info.status == 0 then
          touchUpdate = false
        end
      end
      if touchUpdate then
        if dynamicList.updateJournalFunc ~= nil then
          dynamicList.updateJournalFunc(mainKey, nil)
        end
        dynamicList:SetSelectedItemInfo(mainKey, 0)
      else
        if dynamicList.updateJournalFunc ~= nil then
          dynamicList.updateJournalFunc(nil, nil, true)
        end
        dynamicList:SetSelectedItemInfo(-1, 0)
      end
    end
    local function UpdateMainInfo(frame, mainKey, isOpen, isClicked)
      local info = X2Quest:GetChronicleInfoByMainKey(mainKey)
      if frame == nil or info == nil then
        return "locked_box"
      end
      frame.title:Show(true)
      if isClicked == true and dynamicList:IsSelectedItem(mainKey, 0) == true then
        frame.selectedImg:Show(true)
      else
        frame.selectedImg:Show(false)
      end
      frame.mainKey = info.mainKey
      if info.status == nil then
        frame.title:SetText(string.format("%s", info.title))
        return "locked_box"
      elseif info.status == 0 then
        frame.statusImg:Show(false)
        frame.checkbox:Show(true)
        if isOpen == true then
          frame.closeButton:Show(true)
          frame.openButton:Show(false)
        else
          frame.closeButton:Show(false)
          frame.openButton:Show(true)
        end
        if X2Quest:IsExistChronicleNotifier(info.mainKey) == true then
          frame.checkbox:SetChecked(true, false)
        else
          frame.checkbox:SetChecked(false, false)
        end
        frame.title.style:SetColorByKey("default")
        frame.title:SetText(string.format("%s", info.title))
        return "activation_box"
      else
        frame.statusImg:SetTexture(TEXTURE_PATH.CHRONICLE)
        frame.statusImg:SetTextureInfo("icon_feather")
        frame.title:SetText(string.format("%s", info.title))
        return "completed_box"
      end
    end
    self.statusImg:SetTexture(TEXTURE_PATH.DEFAULT)
    self.statusImg:SetTextureInfo("icon_locked")
    self.statusImg:Show(true)
    self.selectedImg:Show(false)
    self.checkbox:Show(false)
    self.closeButton:Show(false)
    self.openButton:Show(false)
    self.title.style:SetColorByKey("middle_title")
    self.title:Show(false)
    self.mainKey = nil
    ClickMainCategory(mainKey, isClicked)
    bgType = UpdateMainInfo(self, mainKey, isOpen, isClicked)
    if frameBg ~= nil then
      if bgType == "completed_box" then
        frameBg:SetTexture(TEXTURE_PATH.CHRONICLE)
      else
        frameBg:SetTexture(TEXTURE_PATH.DEFAULT)
      end
      frameBg:SetTextureInfo(bgType)
    end
  end
end
local function CreateChronicleStorySubCategory(subItem, index)
  SetViewOfSubCategoryItem(subItem)
  local OnEnter = function(self)
  end
  subItem:SetHandler("OnEnter", OnEnter)
  local function OnToggleButtonClick()
    if dynamicList ~= nil and subItem.info ~= nil then
      dynamicList:ToggleSubItem(subItem.info.mainKey, subItem.info.depth, subItem.info.key)
    end
  end
  subItem.closeButton:SetHandler("OnClick", OnToggleButtonClick)
  subItem.openButton:SetHandler("OnClick", OnToggleButtonClick)
  function subItem:SetInfo(info, isClicked)
    local function ClickSubCategory(info, isClicked)
      if isClicked == nil or isClicked == false then
        return
      end
      if info.hasChild == false then
        if dynamicList.updateJournalFunc ~= nil then
          dynamicList.updateJournalFunc(nil, info.key)
        end
        dynamicList:SetSelectedItemInfo(info.key, info.depth)
      end
    end
    local function UpdateDepthInfo(frame, info, isClicked)
      if info.depth >= 2 then
        frame.depthframe:AddAnchor("TOPLEFT", self, (info.depth - 1) * depthWidth + 15, 0)
      else
        frame.depthframe:AddAnchor("TOPLEFT", self, 15, 0)
      end
      frame.depthFrame:Show(true)
      if info.hasChild == true then
        if info.isOpen == true then
          frame.closeButton:Show(true)
          frame.openButton:Show(false)
        else
          frame.closeButton:Show(false)
          frame.openButton:Show(true)
        end
        frame.title:SetInset(info.depth * depthWidth, 0, 0, 0)
      else
        if isClicked ~= nil and isClicked == true and dynamicList:IsSelectedItem(info.key, info.depth) == true then
          frame.selectedImg:Show(true)
        end
        frame.title:SetInset(info.depth * depthWidth - frame.toggleIcon:GetWidth(), 0, 0, 0)
      end
    end
    local function UpdateSubStatus(frame, info)
      local data = X2Quest:GetChronicleInfoBySubTableKey(info.mainKey, info.key)
      if data == nil then
        return
      end
      if info.hasChild == true then
        if data.title == nil then
          self.title:SetText(tostring(data.chapterIdx))
        else
          self.title:SetText(data.title)
        end
      else
        if data.status == "ready" or data.status == "progress" then
          self.title.style:SetColorByKey("orange_brown")
          self.title:SetText(string.format("[%s] %s", GetUIText(QUEST_STATUS_TEXT, data.status), data.name))
        elseif data.status == "completed" then
          self.title.style:SetColorByKey("gray_beige")
          self.title:SetText(data.name)
        else
          self.title:SetText(data.name)
        end
        self.cutSceneImg:Show(X2Quest:IsExistCinema(info.key))
      end
      self.title:Show(true)
    end
    local function UpdateSubInfo(frame, info, isClicked)
      if frame == nil or info == nil then
        return
      end
      if info.mainKey == nil or info.key == nil or info.depth == nil or info.hasChild == nil then
        return
      end
      ClickSubCategory(info, isClicked)
      UpdateDepthInfo(frame, info, isClicked)
      UpdateSubStatus(frame, info)
    end
    self.depthFrame:Show(false)
    self.cutSceneImg:Show(false)
    self.closeButton:Show(false)
    self.openButton:Show(false)
    self.selectedImg:Show(false)
    self.title:SetInset(0, 0, 0, 0)
    self.title:Show(false)
    self.title.style:SetColorByKey("default")
    self.info = nil
    if info == nil then
      return
    end
    self.info = info
    UpdateSubInfo(self, info, isClicked)
  end
end
local function mainLayoutFunc(subItem, index)
  CreateChronicleStoryMainCategory(subItem, index)
end
local mainDataFunc = function(subItem, mainKey, isOpen, frameBg, subListSize, isClicked)
  if subItem == nil or mainKey == nil then
    return
  end
  subItem:SetInfo(mainKey, isOpen, frameBg, subListSize, isClicked)
end
local function subLayoutFunc(subItem, index)
  CreateChronicleStorySubCategory(subItem, index)
end
local subDataFunc = function(subItem, subItemInfo, isClicked)
  if subItem == nil or subItemInfo == nil then
    return
  end
  subItem:SetInfo(subItemInfo, isClicked)
end
local function SetViewOfChronicleStoryTabWindow(tabWindow)
  local frame = tabWindow:CreateChildWidget("emptywidget", "chronicleStroyFrame", 0, true)
  frame:SetExtent(425, 550)
  frame:AddAnchor("TOPLEFT", tabWindow, 0, 15)
  local viewHeight = mainItemHeight * mainItemCnt
  dynamicList = CreateDynamicListWindow(frame, "dynamicList")
  dynamicList:SetExtent(425, viewHeight)
  dynamicList:AddAnchor("TOPLEFT", frame, 0, 0)
  dynamicList:EnableChildTouch(true)
  dynamicList.pageControl:Show(false)
  dynamicList.pageControl:SetPageByItemCount(1, mainItemCnt)
  dynamicList:InitFunc(mainLayoutFunc, mainDataFunc, subLayoutFunc, subDataFunc)
  dynamicList:InitBgType(UOT_NINE_PART_DRAWABLE)
  dynamicList:InitHeight(viewHeight, mainItemHeight, subItemHeight)
  dynamicList:InitCreateWidgetPool()
  dynamicList:SetGaps(5, 5)
  dynamicList.scroll:RemoveAllAnchors()
  dynamicList.scroll:AddAnchor("TOPRIGHT", dynamicList, 0, 0)
  dynamicList.scroll:AddAnchor("BOTTOMRIGHT", dynamicList, 0, 0)
  dynamicList.content:AddAnchor("RIGHT", dynamicList.scroll, "LEFT", -5, 0)
  dynamicList.updateJournalFunc = nil
  frame.dynamicList = dynamicList
  function frame:OpenList(mainKey, depth, key)
    self.dynamicList:OpenBySubItemInfo(mainKey, depth, key)
    self.dynamicList:SetSelectedItemInfo(key, depth)
    self.dynamicList:UpdateView()
  end
  local function PushData(list)
    if list == nil then
      return
    end
    for i = 1, #list do
      local mainKey = list[i]
      local subTableList = X2Quest:GetChronicleSubTableList(mainKey)
      dynamicList:PushPageData(mainKey, subTableList)
    end
  end
  local function UpdateMainData(info)
    local FindIndex = function(table, key, index)
      for i = 1, #table do
        if key == table[i] then
          return index + i
        end
      end
      return 0
    end
    if info.mainKey == nil or info.mainKey == 0 or info.status == nil then
      return
    end
    local sagaList = X2Quest:GetChronicleMainKeyList()
    if sagaList == nil then
      return
    end
    local prevIndex = dynamicList:GetMainIndexByKey(info.mainKey)
    if prevIndex == nil or prevIndex ~= dynamicList:FindIndex(info.mainKey) then
      return
    end
    local newIndex = 0
    if info.status == "active" then
      newIndex = FindIndex(sagaList.active, info.mainKey, newIndex)
    elseif info.status == "complete" then
      newIndex = #sagaList.active + #sagaList.lock
      newIndex = FindIndex(sagaList.complete, info.mainKey, newIndex)
    else
      newIndex = #sagaList.active
      newIndex = FindIndex(sagaList.lock, info.mainKey, newIndex)
    end
    if newIndex == 0 then
      return
    end
    dynamicList:DeletePageData(prevIndex, true)
    dynamicList:InsertPageData(newIndex, info.mainKey, X2Quest:GetChronicleSubTableList(info.mainKey), true)
    if dynamicList.updateJournalFunc ~= nil then
      dynamicList.updateJournalFunc(info.mainKey, nil)
    end
    if info.openKey ~= nil then
      frame:OpenList(info.mainKey, 2, info.openKey)
    end
  end
  local function UpdateSubData(mainKey, status)
    if mainKey == nil or mainKey == 0 then
      return
    end
    if X2Quest:IsExistChronicleInfo(mainKey) == true then
      if status == "reset" then
        dynamicList:UpdateDatas(mainKey, X2Quest:GetChronicleSubTableList(mainKey))
        return
      end
      if status == "completed" then
        local subList = X2Quest:GetChronicleSubTableList(mainKey)
        if subList ~= nil then
          local last = #subList
          if last > 0 then
            if subList[last].depthKey == subList[last].key then
              dynamicList:InsertSubItemInfo(mainKey, 1, subList[last].depthKey, subList[last].key)
            end
            dynamicList:InsertSubItemInfo(mainKey, subList[last].depth, subList[last].depthKey, subList[last].key)
            dynamicList:SetSelectedItemInfo(subList[last].key, subList[last].depth)
          end
        end
      end
      dynamicList:UpdateView()
    end
  end
  local function InitOpenList()
    local activeList = X2Quest:GetProgressSagaQuestGroupList()
    if activeList ~= nil then
      for i = 1, #activeList do
        if activeList[i].mainKey ~= nil and activeList[i].qType ~= nil then
          dynamicList:OpenBySubItemInfo(activeList[i].mainKey, 2, activeList[i].qType)
          dynamicList:UpdateView()
        end
      end
    end
  end
  function frame:InitPageData()
    self.dynamicList:ClearPageData()
    local sagaList = X2Quest:GetChronicleMainKeyList()
    if sagaList ~= nil then
      PushData(sagaList.active)
      PushData(sagaList.lock)
      PushData(sagaList.complete)
    end
    self.dynamicList.pageControl:MoveFirstPage()
    InitOpenList()
  end
  function frame:SetUpdateJournalFunc(func)
    self.dynamicList.updateJournalFunc = func
  end
  local chronicleTabEvents = {
    UI_RELOADED = function()
      frame:InitPageData()
    end,
    INIT_CHRONICLE_INFO = function()
      frame:InitPageData()
    end,
    UPDATE_CHRONICLE_INFO = function(info)
      if info ~= nil then
        UpdateMainData(info)
      end
    end,
    QUEST_CONTEXT_UPDATED = function(qtype, status)
      if status == nil then
        return
      end
      if qtype ~= nil and X2Quest:IsSagaQuest(qtype) == true then
        UpdateSubData(X2Quest:GetChronicleInfoSagaGroupType(qtype), status)
      end
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    chronicleTabEvents[event](...)
  end)
  RegistUIEvent(frame, chronicleTabEvents)
  return frame
end
local SetViewOfJournalWindow = function(id, parent)
  local baseFrame = UIParent:CreateWidget("emptywidget", id, parent)
  baseFrame:SetExtent(425, 550)
  local journal = CreateNormalJournalFrame("journal", baseFrame, "questList")
  journal:SetExtent(424, 455)
  journal:SetContentsWidth()
  journal:MakeDefaultJournalButton(parent:GetId(), 11)
  journal:AddAnchor("TOPLEFT", baseFrame, 0, 50)
  local guideBookWindow = CreateGuideBookBaseFrame(journal, {
    25,
    0,
    -15,
    0,
    13
  })
  guideBookWindow:Show(false)
  journal.guideBookWindow = guideBookWindow
  journal:Init()
  journal.scrollWnd:ResetScroll(0)
  baseFrame.journal = journal
  local emptyLabel = journal:CreateChildWidget("textbox", "emptyLabel", 0, true)
  emptyLabel:AddAnchor("TOPLEFT", journal, 20, 182)
  emptyLabel:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
  emptyLabel:SetExtent(376, 90)
  emptyLabel.style:SetColorByKey("default")
  emptyLabel:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_no_purchase_msg"))
  emptyLabel:Show(true)
  local buyChronicleButton = journal:CreateChildWidget("button", "buyChronicleButton", 0, true)
  buyChronicleButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "buy"))
  buyChronicleButton:AddAnchor("TOP", journal, "BOTTOM", 0, 11)
  buyChronicleButton:SetStyle("text_default")
  buyChronicleButton:Show(false)
  local function BuyChronicleBtnLeftClickFunc()
    local chronicleType = journal:GetCurQuestType()
    if chronicleType == nil then
      return
    end
    local function DialogHandler(wnd)
      wnd:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_buy_episode"))
      local msg = X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_info_not_found")
      local info = X2Quest:GetChronicleInfoByMainKey(chronicleType)
      if info ~= nil then
        msg = GetCommonText("chronicle_info_buy_msg", info.title)
      else
        chronicleType = nil
      end
      local topTextData = {
        [W_MODULE.ATTRIBUTE.TEXT] = msg
      }
      wnd:RegisterStack(W_MODULE:Create("topTextbox", wnd, W_MODULE.TYPES.TEXTBOX, topTextData))
      if chronicleType ~= nil then
        local requireInfo = X2Quest:GetRequireInfoByPurchase(chronicleType)
        if requireInfo == nil then
          chronicleType = nil
          return
        end
        if requireInfo.itemList ~= nil then
          local itemData = {}
          for i, v in pairs(requireInfo.itemList) do
            local data = {
              info = X2Item:GetItemInfoByType(v.itemType),
              stack = {
                v.hasCnt,
                v.needCnt
              }
            }
            table.insert(itemData, data)
          end
          local iconGroupData = {
            titleInfo = {
              title = X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_buy_consume_material")
            },
            iconGroupInfo = {iconInfo = itemData}
          }
          wnd:RegisterStack(W_MODULE:Create("iconGroup", wnd, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, iconGroupData))
        end
        local bottomText = X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_buy_wrong_currency_info")
        if requireInfo.currencyType >= CURRENCY_GOLD then
          local data = {
            [W_MODULE.ATTRIBUTE.TYPE] = "cost",
            [W_MODULE.ATTRIBUTE.CURRENCY] = requireInfo.currencyType,
            [W_MODULE.ATTRIBUTE.VALUE] = requireInfo.currencyValue
          }
          wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
          bottomText = X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_buy_warning_msg")
        end
        local bottomTextData = {
          type = "warning",
          [W_MODULE.ATTRIBUTE.TEXT] = bottomText
        }
        wnd:RegisterStack(W_MODULE:Create("bottomTextbox", wnd, W_MODULE.TYPES.TEXTBOX, bottomTextData))
      end
      function wnd:OkProc()
        X2Quest:BuyChronicleInfo(chronicleType)
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
  end
  ButtonOnClickHandler(buyChronicleButton, BuyChronicleBtnLeftClickFunc)
  local IsExistChronicleInfo = function()
    local sagaList = X2Quest:GetChronicleMainKeyList()
    if sagaList ~= nil then
      local cnt = #sagaList.active + #sagaList.complete
      if cnt > 0 then
        return true
      end
    end
    return false
  end
  local function ResetJournalView()
    journal:Init()
    journal.guideBookWindow:Show(false)
    journal.scrollWnd:Show(true)
    journal.scrollWnd:ResetScroll(0)
    journal.emptyLabel:Show(false)
    journal.mapViewBtn:Show(false)
    journal.questDropBtn:Show(false)
    journal.replayButton:Show(false)
    journal.buyChronicleButton:Show(false)
  end
  function journal:JournalProc()
    local questType = self:GetCurQuestType()
    if questType == nil then
      self.mapViewBtn:Enable(false)
      self.questDropBtn:Enable(false)
      self.replayButton:Show(false)
      self.buyChronicleButton:Show(false)
      return
    end
    if X2Quest:IsSagaQuest(questType) == false then
      return
    end
    local isComplete = X2Quest:IsCompleted(questType)
    self.mapViewBtn:Enable(X2Decal:CanMakeDirectionGuide(questType, false))
    if isComplete == true or X2Quest:GetActiveQuestListStatusByType(questType) == 0 then
      self.mapViewBtn:Show(false)
      self.questDropBtn:Show(false)
      self.replayButton:Show(isComplete)
      if X2Quest:IsExistCinema(questType) == true then
        self.replayButton:Enable(true)
      else
        self.replayButton:Enable(false)
      end
    else
      self.questDropBtn:Enable(true)
    end
  end
  function journal:UpdateJournalInfo(chronicleType, qtype, reset)
    if chronicleType == nil and qtype == nil then
      if reset ~= nil and reset == true then
        ResetJournalView()
      end
      return
    end
    ResetJournalView()
    if chronicleType ~= nil then
      self:FillSummaryInfo("chronicle", chronicleType)
      local info = X2Quest:GetChronicleInfoByMainKey(chronicleType)
      if info ~= nil then
        if info.status == nil then
          self.buyChronicleButton:Show(true)
        elseif info.bookType > 0 then
          bookInfo = X2Book:GetBookInfo(info.bookType)
          if bookInfo then
            self.scrollWnd:Show(false)
            self.guideBookWindow:Show(true)
            self.guideBookWindow:SetBookInfo(bookInfo)
            self.guideBookWindow:ShowPage()
          end
        end
      end
    elseif qtype ~= nil then
      self:FillJournal("questList", qtype)
      if self.title:GetText() == "" then
        self.title:SetText(X2Quest:GetQuestContextMainTitle(qtype))
      end
      local isComplete = X2Quest:IsCompleted(qtype)
      if isComplete == true or X2Quest:GetActiveQuestListStatusByType(qtype) == 0 then
        self.replayButton:Show(isComplete)
        if X2Quest:IsExistCinema(qtype) == true then
          self.replayButton:Enable(true)
        else
          self.replayButton:Enable(false)
        end
      else
        self.mapViewBtn:Show(true)
        self.mapViewBtn:Enable(X2Decal:CanMakeDirectionGuide(qtype, false))
        self.questDropBtn:Show(true)
        self.questDropBtn:Enable(true)
      end
    end
  end
  function journal:InitJournal()
    ResetJournalView()
    self.emptyLabel:Show(not IsExistChronicleInfo())
  end
  local chronicleJournalEvents = {
    INIT_CHRONICLE_INFO = function()
      journal:InitJournal()
    end,
    UPDATE_CHRONICLE_INFO = function(info)
      if info == nil or info.mainKey == journal:GetCurQuestType() then
        journal:InitJournal()
      end
    end
  }
  journal:SetHandler("OnEvent", function(this, event, ...)
    chronicleJournalEvents[event](...)
  end)
  RegistUIEvent(journal, chronicleJournalEvents)
  return baseFrame
end
function CreateChronicleStoryTabWindow(tabWindow)
  return SetViewOfChronicleStoryTabWindow(tabWindow), SetViewOfJournalWindow("chronicle_journal", tabWindow)
end
