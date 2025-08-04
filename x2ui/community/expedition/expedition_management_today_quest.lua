function CreateTodayAssignTypeWnd(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, false)
  wnd:SetExtent(293, 91)
  local list = W_CTRL.CreateList("list", wnd)
  list:SetWidth(220)
  list:AddAnchor("TOPLEFT", wnd, 0, 0)
  list:AddAnchor("BOTTOMLEFT", wnd, 0, 0)
  list.itemStyle:SetFontSize(FONT_SIZE.LARGE)
  list:SetListItemStateTexture(TEXTURE_PATH.DEFAULT)
  list:SetListItemStateTextureInset(-10, -3, -10, -3)
  list:SetItemDefaultTextureInfo("sub_tab_df", "default")
  list:SetItemOveredTextureInfo("sub_tab_ov", "default")
  list:SetItemSelectedTextureInfo("sub_tab_se", "default")
  list:AppendItemByTable({
    text = GetUIText(COMMON_TEXT, "private_today_quest"),
    value = TADT_EXPEDITION,
    enable = true
  })
  list:AppendItemByTable({
    text = GetUIText(COMMON_TEXT, "public_today_quest"),
    value = TADT_EXPEDITION_PUBLIC,
    enable = true
  })
  list:SelectWithValue(TADT_EXPEDITION, false)
  list:SetHeight(28)
  return wnd
end
function CreateExpeditionTodayAssignDescWnd(id, parent)
  local WINDOW_WIDTH = 293
  local WINDOW_HEIGHT = 496
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:SetExtent(WINDOW_WIDTH, WINDOW_HEIGHT)
  local leftBg = wnd:CreateDrawable(TEXTURE_PATH.EXPEDITION_MISSION, "bg", "background")
  leftBg:AddAnchor("TOPLEFT", wnd, 0, 0)
  local SetTitleStyle = function(w, text)
    w:SetAutoResize(true)
    w:SetHeight(FONT_SIZE.MIDDLE)
    w.style:SetFontSize(FONT_SIZE.MIDDLE)
    w.style:SetAlign(ALIGN_LEFT)
    w.style:SetColorByKey("middle_title")
    w:SetText(text)
  end
  local function SetDescStyle(w, text)
    w:SetAutoResize(true)
    w:SetWidth(WINDOW_WIDTH - 20)
    w.style:SetFontSize(FONT_SIZE.MIDDLE)
    w.style:SetAlign(ALIGN_LEFT)
    w.style:SetColorByKey("default")
    w:SetText(text)
    w:SetWidth(w:GetLongestLineWidth() + 4)
  end
  local offsetY_Title = 20
  local offsetY_Desc = 8
  local questTitle = wnd:CreateChildWidget("label", "questTitle", 0, true)
  SetTitleStyle(questTitle, GetCommonText("expedition_today_quest"))
  questTitle:AddAnchor("TOPLEFT", wnd, 10, offsetY_Title)
  local questDesc = wnd:CreateChildWidget("textbox", "questDesc", 0, true)
  SetDescStyle(questDesc, GetCommonText("expedition_today_quest_notice"))
  questDesc:AddAnchor("TOPLEFT", questTitle, "BOTTOMLEFT", 0, offsetY_Desc)
  local resetTitle = wnd:CreateChildWidget("label", "resetTitle", 0, true)
  SetTitleStyle(resetTitle, GetCommonText("expedition_today_quest_reset"))
  resetTitle:AddAnchor("TOPLEFT", questDesc, "BOTTOMLEFT", 0, offsetY_Title)
  local resetDesc = wnd:CreateChildWidget("textbox", "resetDesc", 0, true)
  SetDescStyle(resetDesc, GetCommonText("expedition_today_quest_reset_desc", GetCommonText(X2Faction:GetExpeditionPublicQuestResetWeeklyDay())))
  resetDesc:AddAnchor("TOPLEFT", resetTitle, "BOTTOMLEFT", 0, offsetY_Desc)
  local changeTitle = wnd:CreateChildWidget("label", "changeTitle", 0, true)
  SetTitleStyle(changeTitle, GetCommonText("expedition_today_quest_change"))
  changeTitle:AddAnchor("TOPLEFT", resetDesc, "BOTTOMLEFT", 0, offsetY_Title)
  local changeDesc1 = wnd:CreateChildWidget("textbox", "changeDesc1", 0, true)
  SetDescStyle(changeDesc1, GetCommonText("expedition_today_quest_change_desc1"))
  changeDesc1:AddAnchor("TOPLEFT", changeTitle, "BOTTOMLEFT", 0, offsetY_Desc)
  local changeDesc2 = wnd:CreateChildWidget("textbox", "changeDesc2", 0, true)
  SetDescStyle(changeDesc2, GetCommonText("expedition_today_quest_change_desc2"))
  changeDesc2:AddAnchor("TOPLEFT", changeDesc1, "BOTTOMLEFT", 0, offsetY_Title)
  return wnd
end
local CreateChangeObjectExpeditionWnd = function(id, parent)
  local window = CreateWindow(id, "UIParent")
  window:SetWindowModal(true)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_510), 530)
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  window:SetTitle(GetCommonText("today_assignment_reset_title"))
  window.todayType = TADT_EXPEDITION
  local selectRealStep = 0
  local listCtrl
  local contentWidth = window:GetWidth() - 60
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false,
    clickFunc = function()
      local data = listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        return
      end
      if window.todayType == TADT_EXPEDITION then
        X2Achievement:ResetTodayAssignment(window.todayType, data.realStep)
        window:Show(false)
      else
        local function DialogHandler(wnd)
          wnd:SetTitle(GetUIText(COMMON_TEXT, "today_assignment_reset_title"))
          local req = X2Faction:GetExpeditionPublicAssignmentChangeCost()
          local warningDesc = W_MODULE:Create("warningDesc", wnd, W_MODULE.TYPES.TEXTBOX, {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "today_assignment_reset_warning", tostring(req))
          })
          wnd:RegisterStack(warningDesc)
          if false == X2Faction:EnoughExpeditionPublicAssignmentChangeCost() then
            wnd.btnOk:Enable(false)
          end
          function wnd:OkProc()
            X2Achievement:ResetTodayAssignment(window.todayType, data.realStep)
            window:Show(false)
          end
        end
        X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
      end
    end
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = true,
    clickFunc = function()
      window:Show(false)
    end
  })
  listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_3",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_large",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_large",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_4",
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      if window.todayType == TADT_EXPEDITION then
        local resetCount, maxCount = X2Achievement:GetTodayAssignmentResetCount(TADT_EXPEDITION)
        buttonSet:UpdateButton("ok", {
          enable = resetCount < maxCount
        })
      else
        buttonSet:UpdateButton("ok", {
          enable = X2Faction:EnoughExpeditionPublicAssignmentChangeCost()
        })
      end
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = contentWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local size = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_52)
          local iconOffset = 10
          local iconBg = subItem:CreateDrawable(TEXTURE_PATH.DEFAULT, "icon_button_bg", "background")
          iconBg:SetExtent(size, size)
          iconBg:AddAnchor("LEFT", subItem, iconOffset, 0)
          local icon = subItem:CreateIconDrawable("artwork")
          icon:AddAnchor("TOPLEFT", iconBg, 2, 2)
          icon:AddAnchor("BOTTOMRIGHT", iconBg, -2, -2)
          subItem.icon = icon
          local inset = 5
          local width = subItem:GetWidth() - iconBg:GetWidth() - inset - iconOffset - 15
          local title = subItem:CreateChildWidget("label", "title", 0, true)
          title:SetExtent(width, FONT_SIZE.MIDDLE)
          title.style:SetAlign(ALIGN_LEFT)
          title.style:SetEllipsis(true)
          title.style:SetColorByKey("high_title")
          title:AddAnchor("LEFT", iconBg, "RIGHT", inset, -10)
          subItem.title = title
          local desc = subItem:CreateChildWidget("label", "desc", 0, true)
          desc:SetExtent(width, FONT_SIZE.MIDDLE)
          desc.style:SetAlign(ALIGN_LEFT)
          desc.style:SetEllipsis(true)
          desc:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, inset)
          desc.style:SetColorByKey("default")
          subItem.desc = desc
          local OnEnter = function(self)
            local curText = self:GetText()
            if self.style:GetTextWidth(curText) < self:GetWidth() then
              return
            end
            SetTooltip(curText, self)
          end
          title:SetHandler("OnEnter", OnEnter)
          desc:SetHandler("OnEnter", OnEnter)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data then
            subItem.icon:ClearAllTextures()
            subItem.icon:AddTexture(data.iconPath)
            subItem.icon:SetVisible(true)
            subItem.title:SetText(data.title)
            local qInfo = MakeTodayQuestInfo(A_SUBJECT_STYLE.TODAY_ASSIGNMENT_LIST, data.questType)
            subItem.desc:SetText(qInfo.titleStr or "")
            row:ShowRowBackground(true)
          else
            subItem.icon:SetVisible(false)
            row:ShowRowBackground(false)
          end
        end
      }
    }
  })
  window:RegisterStack(listCtrl)
  local valueBox = W_MODULE:Create("valueBox", window, W_MODULE.TYPES.VALUE_BOX, {
    [W_MODULE.ATTRIBUTE.TYPE] = "contribution",
    [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_CONTRIBUTION_POINT,
    [W_MODULE.ATTRIBUTE.VALUE] = 0
  }, {
    [W_MODULE.ATTRIBUTE.USE_ENOUGH] = true,
    [W_MODULE.ATTRIBUTE.ENOUGH_FUNC] = function(dataType, currency, convertedValue)
      return X2Faction:EnoughExpeditionPublicAssignmentChangeCost()
    end
  })
  window:RegisterStack(valueBox)
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  function window:ShowProc()
    buttonSet:UpdateButton("ok", {enable = false})
    local maxCnt = X2Achievement:GetTodayAssignmentCount(window.todayType)
    local datas = {}
    for i = 1, maxCnt do
      local info = X2Achievement:GetTodayAssignmentInfoForChange(window.todayType, i)
      if info ~= nil and info.status == A_TODAY_STATUS.PROGRESS then
        table.insert(datas, info)
      end
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
    valueBox:SetData({
      [W_MODULE.ATTRIBUTE.TYPE] = "contribution",
      [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_CONTRIBUTION_POINT,
      [W_MODULE.ATTRIBUTE.VALUE] = X2Faction:GetExpeditionPublicAssignmentChangeCost()
    })
  end
  function window:Update()
    if window.todayType == TADT_EXPEDITION_PUBLIC then
      valueBox:Activate(true)
    else
      valueBox:Activate(false)
    end
    window:ApplyAutoHeightByStack()
  end
  return window
end
function CreateExpeditionTodayQuest(id, parent)
  local assignType = CreateTodayAssignTypeWnd("assignType", parent)
  assignType:AddAnchor("TOPLEFT", parent, 0, 8)
  local assignDesc = CreateExpeditionTodayAssignDescWnd("assignDesc", parent)
  assignDesc:AddAnchor("TOPLEFT", assignType, "BOTTOMLEFT", 0, 0)
  local assignList = CreateCommonTodayAssignmentListWnd("assignList", parent, assignType, TADT_EXPEDITION)
  local changeObjectExpeditionWnd = CreateChangeObjectExpeditionWnd("changeObjectExpeditionWnd", parent)
  parent.changeObjectExpeditionWnd = changeObjectExpeditionWnd
  local function UpdateBottomFunc(todayType)
    local updateInfo = {
      changeStr = "",
      completeStr = "",
      changeBtnState = false,
      autoAcceptBtnState = false
    }
    if todayType == TADT_EXPEDITION then
      local resetCount, maxCount = X2Achievement:GetTodayAssignmentResetCount(todayType)
      local count = 0
      for index = 1, X2Achievement:GetTodayAssignmentCount(todayType) do
        local info = X2Achievement:GetTodayAssignmentInfo(todayType, index)
        if info.status == A_TODAY_STATUS.PROGRESS then
          count = count + 1
        end
      end
      updateInfo.changeStr = GetCommonText("today_assignment_reset_count", resetCount, maxCount)
      updateInfo.changeBtnState = resetCount < maxCount and count > 0 and true or false
      updateInfo.autoAcceptBtnState = X2Achievement:IsPossibleTodayAssignmentAllAccept(todayType)
    elseif todayType == TADT_EXPEDITION_PUBLIC then
      local owner = X2Faction:IsMyRoleExpeditionOwner()
      updateInfo.changeBtnState = owner ~= nil and owner or false
    end
    assignList:UpdateBottomInfo(updateInfo)
  end
  assignList.listWnd:RegistBottomUpdateFunc(UpdateBottomFunc)
  local function ChangeButtonFunc(todayType)
    if parent.changeObjectExpeditionWnd then
      parent.changeObjectExpeditionWnd.todayType = todayType
      parent.changeObjectExpeditionWnd:Update()
      parent.changeObjectExpeditionWnd:Show(true)
    end
  end
  assignList.listWnd:RegistButtonSetFunc(ChangeButtonFunc, nil)
  function parent:ToggleWithQuest(qType)
    local todayType = TADT_EXPEDITION
    assignList:UpdateTodayType(todayType)
    assignType.list:SelectWithValue(todayType)
    assignList:ToggleWithQuest(qType, todayType)
  end
  function parent:Update(force)
    if force == true or parent:IsVisible() == true then
      assignList:Update()
    end
  end
  function parent:RefreshTab()
    parent:Update(true)
  end
  function assignType:OnSelChanged()
    assignList:UpdateTodayType(self.list:GetSelectedValue())
    if assignList.descWnd:IsVisible() then
      assignList.descWnd.prevPageBtn:OnClick()
    end
    parent:Update(true)
  end
  local todayAssignmentEvents = {
    UPDATE_TODAY_ASSIGNMENT = function()
      if assignList.descWnd:IsVisible() then
        assignList.descWnd.prevPageBtn:OnClick()
      end
      parent:Update(false)
    end,
    LEVEL_CHANGED = function(_, stringId)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      parent:Update(false)
    end,
    QUEST_CONTEXT_UPDATED = function(qType, status)
      if (X2Achievement:IsTodayAssignmentQuest(TADT_EXPEDITION, qType) == true or X2Achievement:IsTodayAssignmentQuest(TADT_EXPEDITION_PUBLIC, qType) == true) and status == "updated" then
        parent:Update(false)
      end
    end,
    ADDED_ITEM = function()
      parent:Update(false)
    end,
    REMOVED_ITEM = function()
      parent:Update(false)
    end,
    UPDATE_EXPEDITION_TODAY_ASSIGNMENT_RESET_COUNT = function(count)
      assignList.listWnd:Update()
    end
  }
  parent:SetHandler("OnEvent", function(this, event, ...)
    todayAssignmentEvents[event](...)
  end)
  RegistUIEvent(parent, todayAssignmentEvents)
end
