BUTTON_TYPE = {
  APPLY = 1,
  APPLY_CANCEL = 2,
  RECRUITMENT_CANCEL = 3
}
function SetViewOfRecruit(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local initButton = parent:CreateChildWidget("button", "initButton", 0, true)
  initButton:Enable(true)
  initButton:SetText(GetCommonText("init"))
  initButton:AddAnchor("TOPLEFT", parent, "TOPLEFT", 0, 7)
  initButton:SetStyle("text_default")
  local interestButton = parent:CreateChildWidget("button", "interestButton", 0, true)
  interestButton:Enable(true)
  interestButton:AddAnchor("LEFT", initButton, "RIGHT", 12, 0)
  interestButton:SetStyle("button_common_option")
  parent.interestIcon = {}
  local offset_x = 10
  local lastIcon = interestButton
  local IR = GetInterestList()
  for i = 1, #IR do
    local icon = parent:CreateChildWidget("emptywidget", "icon", i, true)
    local iconTexture = icon:CreateDrawable(TEXTURE_PATH.RAID_RECRUIT, string.format("icon_%s", IR[i]), "background")
    iconTexture:AddAnchor("CENTER", icon, 0, 0)
    icon:SetExtent(iconTexture:GetExtent())
    icon:Show(true)
    icon:AddAnchor("LEFT", lastIcon, "RIGHT", offset_x, 0)
    local function OnEnter(self)
      SetTooltip(GetUIText(COMMON_TEXT, string.format("expedition_interest_%s", IR[i])), self)
    end
    icon:SetHandler("OnEnter", OnEnter)
    parent.interestIcon[i] = icon
    lastIcon = icon
    offset_x = 0
  end
  local interestBg = CreateContentBackground(parent, "TYPE2", "orange")
  interestBg:AddAnchor("TOPLEFT", interestButton, "TOPLEFT", -14, -9)
  interestBg:AddAnchor("BOTTOMRIGHT", lastIcon, "BOTTOMRIGHT", 14, 9)
  parent.interestBg = interestBg
  local levelLabal = parent:CreateChildWidget("label", "levelLabal", 0, true)
  levelLabal:SetText(GetCommonText("level"))
  levelLabal:SetHeight(FONT_SIZE.MIDDLE)
  levelLabal:SetAutoResize(true)
  levelLabal.style:SetAlign(ALIGN_RIGHT)
  levelLabal:AddAnchor("LEFT", interestButton, "RIGHT", 160, 0)
  levelLabal.style:SetColorByKey("default")
  local editWidth = 40
  local minLevelEdit = W_CTRL.CreateEdit("minLevelEdit", parent)
  minLevelEdit:AddAnchor("LEFT", levelLabal, "RIGHT", 4, 0)
  minLevelEdit:SetWidth(editWidth)
  minLevelEdit:SetDigit(true)
  minLevelEdit:SetMaxTextLength(2)
  minLevelEdit:SetInitVal(MIN_MAX_LEVEL_INIT_VAL)
  minLevelEdit:SetText(tostring(1))
  local tildeLabel = parent:CreateChildWidget("label", "tildeLabel", 0, true)
  tildeLabel:SetExtent(15, 15)
  tildeLabel:SetText("~")
  tildeLabel:AddAnchor("LEFT", minLevelEdit, "RIGHT", 2, 0)
  tildeLabel.style:SetColorByKey("title")
  local maxLevelEdit = W_CTRL.CreateEdit("maxLevelEdit", parent)
  maxLevelEdit:SetWidth(editWidth)
  maxLevelEdit:SetDigit(true)
  maxLevelEdit:SetMaxTextLength(2)
  maxLevelEdit:SetInitVal(MIN_MAX_LEVEL_INIT_VAL)
  maxLevelEdit:SetText(tostring(X2Faction:GetExpeditionMaxLevel()))
  maxLevelEdit:AddAnchor("LEFT", tildeLabel, "RIGHT", 3, 0)
  local expeditionName = W_CTRL.CreateEdit("expeditionName", parent)
  expeditionName:SetWidth(200)
  expeditionName:AddAnchor("LEFT", maxLevelEdit, "RIGHT", 10, 0)
  local searchButton = parent:CreateChildWidget("button", "searchButton", 0, true)
  searchButton:SetText(GetCommonText("search"))
  searchButton:AddAnchor("LEFT", expeditionName, "RIGHT", 4, 0)
  searchButton:SetStyle("text_default")
  local datas = {}
  for i = 1, #expeditionLocale.texts.recruitComboBox do
    local data = {
      text = expeditionLocale.texts.recruitComboBox[i],
      value = i
    }
    table.insert(datas, data)
  end
  local comboBox = W_CTRL.CreateComboBox("comboBox", parent)
  comboBox:SetWidth(122)
  comboBox:AppendItems(datas)
  comboBox:AddAnchor("LEFT", searchButton, "RIGHT", 10, 0)
  local recruitmentList = W_CTRL.CreatePageScrollListCtrl("listCtrl", parent)
  recruitmentList.scroll:RemoveAllAnchors()
  recruitmentList.scroll:AddAnchor("TOPRIGHT", recruitmentList, 0, 0)
  recruitmentList.scroll:AddAnchor("BOTTOMRIGHT", recruitmentList, 0, 0)
  recruitmentList:SetExtent(parent:GetWidth(), 470)
  recruitmentList:AddAnchor("TOPLEFT", initButton, "BOTTOMLEFT", 0, MARGIN.WINDOW_SIDE / 2)
  recruitmentList:Show(true)
  parent.recruitmentList = recruitmentList
  parent.expeditionBuffs = {}
  local function SetDataFunc(subItem, data, setValue)
    if setValue then
      subItem:Show(true)
      local lastIcon
      local IR = GetInterestList()
      for i = 1, #IR do
        local icon = subItem.interestIcon[i]
        if data.interests[i] == 1 then
          icon:Show(true)
          icon:RemoveAllAnchors()
          if lastIcon == nil then
            icon:AddAnchor("TOPLEFT", subItem.introduce, "BOTTOMLEFT", -2, 28)
          else
            icon:AddAnchor("LEFT", lastIcon, "RIGHT", 0, 0)
          end
          lastIcon = icon
        else
          icon:Show(false)
        end
      end
      subItem.buttonType = BUTTON_TYPE.APPLY
      subItem.expeditionId = data.expeditionId
      subItem.level:ChangedLevel(tostring(data.expedition_level), 0)
      subItem.expeditionName:SetText(data.expedition_name)
      subItem.expeditionName.style:SetColorByKey("middle_title")
      subItem.ownerName:SetText(F_TEXT.SetColonFormat(GetUIText(EXPEDITION_TEXT, "role_name_255"), data.owner_name))
      subItem.introduce:SetText(data.introduce)
      subItem.memberCount:SetText(F_TEXT.SetColonFormat(GetUIText(EXPEDITION_TEXT, "expedition_member"), tostring(data.memberCount)))
      subItem.eventButton:Show(true)
      subItem.eventButton:Enable(true)
      subItem.eventButton:SetText(GetCommonText("apply_for_instance"))
      subItem.bg:SetTextureColor("brown")
      subItem.timeIcon:SetTextureColor("expedition_01")
      if data.remainTime < 21600 then
        subItem.timeIcon:SetTextureColor("expedition_02")
      end
      subItem.timeIcon:Show(true)
      subItem.timeString:SetText(FormatTime(data.remainTime * 1000, false))
      subItem.timeString:Show(true)
      subItem.badge:Show(false)
      local buffs = X2Faction:GetExpeditionBuffs(data.expeditionId)
      subItem.effectButton:Show(true)
      subItem.effectButton:Enable(buffs ~= nil)
      parent.expeditionBuffs[data.expeditionId] = buffs
      if data.apply == true then
        subItem.buttonType = BUTTON_TYPE.APPLY_CANCEL
        subItem.eventButton:SetText(GetCommonText("apply_cancel"))
        subItem.badge:Show(true)
        subItem.badge:Set("awaiting_approval")
        subItem.expeditionName.style:SetColorByKey("blue")
        subItem.bg:SetTextureColor("blue_3")
      elseif data.pull == true then
        subItem.eventButton:Enable(false)
        subItem.badge:Show(true)
        subItem.badge:Set("unable_to_apply")
      end
      if X2Faction:GetMyExpeditionId() == 0 then
        return
      end
      if X2Unit:UnitName("player") == data.owner_name then
        subItem.buttonType = BUTTON_TYPE.RECRUITMENT_CANCEL
        subItem.effectButton:Show(false)
        subItem.eventButton:SetText(GetCommonText("delete"))
        subItem.expeditionName.style:SetColorByKey("blue")
        subItem.bg:SetTextureColor("blue_3")
      else
        subItem.eventButton:Enable(false)
      end
    else
      subItem:Show(false)
    end
  end
  local function LayoutFunc(frame, rowIndex, colIndex, subItem)
    local bg = CreateContentBackground(subItem, "TYPE2", "brown")
    bg:AddAnchor("TOPLEFT", subItem, 0, 0)
    bg:AddAnchor("BOTTOMRIGHT", subItem, 5, 5)
    subItem.bg = bg
    local level = W_UNIT.CreateLevelLabel("level", subItem, LEVEL_LAYOUT_TYPES.HAS_BACKGROUND)
    level:AddAnchor("LEFT", subItem, 10, 3)
    subItem.level = level
    local xInset = 10
    local yInset = 12
    local effectButton = subItem:CreateChildWidget("button", "effectButton", 0, true)
    effectButton:Show(false)
    effectButton:Enable(false)
    effectButton:AddAnchor("TOPRIGHT", subItem, -xInset, yInset + 2)
    effectButton:SetText(GetCommonText("buff_effect"))
    effectButton:SetStyle("text_default")
    local function LeftButtonClickFunc(self)
      local function CreateBuffWindow()
        local window = CreateWindow("buffWindow", parent)
        window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430))
        window:SetTitle(GetUIText(COMMON_TEXT, "expedition_buff_title"))
        window:EnableHidingIsRemove(true)
        window:AddAnchor("CENTER", "UIParent", 0, 0)
        local offset = 20
        local buffWin = W_MODULE:Create("buffWin", window, W_MODULE.TYPES.ICON_GROUP, nil, {
          [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
          [W_MODULE.ATTRIBUTE.CONTENT_HEIGHT] = 255,
          [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 380
        })
        window:RegisterStack(buffWin, offset)
        local bg = buffWin:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new", "background")
        bg:SetTextureColor("default")
        bg:AddAnchor("TOPLEFT", buffWin, -10, -offset)
        bg:AddAnchor("BOTTOMRIGHT", buffWin, 10, 15)
        local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
        buttonSet:AddButton("okBtn", {
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
          [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
          clickFunc = function()
            window:Show(false)
          end
        })
        window:RegisterStack(buttonSet)
        function window:FooterStackGap()
          return 30
        end
        window:ApplyAutoHeightByStack()
        function window:SetData(info)
          local buffIconData = {}
          for i = 1, #info do
            local buff = info[i]
            local data = {
              info = buff,
              stack = {
                buff.grade,
                buff.maxGrade
              }
            }
            table.insert(buffIconData, data)
          end
          buffWin:SetData({
            iconType = "textureWithCoords",
            iconInfo = buffIconData,
            newLineCount = 5,
            [W_MODULE.ATTRIBUTE.ICON_SIZE] = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_58),
            [W_MODULE.ATTRIBUTE.ICON_GAP] = 13
          })
        end
        function window:OnDeleted()
          parent.buffWindow = nil
        end
        window:SetDeletedHandler(window.OnDeleted)
        return window
      end
      if parent.buffWindow == nil then
        parent.buffWindow = CreateBuffWindow()
      end
      parent.buffWindow.expeditionId = subItem.expeditionId
      parent.buffWindow:SetData(parent.expeditionBuffs[parent.buffWindow.expeditionId])
      parent.buffWindow:Show(true)
    end
    ButtonOnClickHandler(effectButton, LeftButtonClickFunc)
    local eventButton = subItem:CreateChildWidget("button", "eventButton", 0, true)
    eventButton:Show(false)
    eventButton:AddAnchor("BOTTOMRIGHT", subItem, -xInset, -(yInset - 2))
    eventButton:SetText(GetCommonText("apply_for_instance"))
    eventButton:SetStyle("text_default")
    local width = 285
    local expeditionName = subItem:CreateChildWidget("label", "expeditionName", 0, true)
    expeditionName:SetExtent(width, FONT_SIZE.LARGE)
    expeditionName.style:SetEllipsis(true)
    expeditionName.style:SetAlign(ALIGN_LEFT)
    expeditionName.style:SetFontSize(FONT_SIZE.LARGE)
    expeditionName:AddAnchor("TOPLEFT", level, "TOPRIGHT", 15, -5)
    expeditionName.style:SetColorByKey("middle_title")
    F_TEXT.ApplyAutoEllipsisTooltipText(expeditionName)
    local ownerName = subItem:CreateChildWidget("label", "ownerName", 0, true)
    ownerName:SetExtent(width, FONT_SIZE.MIDDLE)
    ownerName.style:SetAlign(ALIGN_LEFT)
    ownerName.style:SetEllipsis(true)
    ownerName:AddAnchor("TOPLEFT", expeditionName, "BOTTOMLEFT", 0, 10)
    ownerName.style:SetColorByKey("default")
    F_TEXT.ApplyAutoEllipsisTooltipText(ownerName)
    yInset = 8
    local memberCount = subItem:CreateChildWidget("label", "memberCount", 0, true)
    memberCount:SetExtent(100, FONT_SIZE.MIDDLE)
    memberCount:SetAutoResize(true)
    memberCount.style:SetAlign(ALIGN_LEFT)
    memberCount:AddAnchor("TOPLEFT", ownerName, "BOTTOMLEFT", 0, yInset)
    memberCount.style:SetColorByKey("default")
    local timeString = subItem:CreateChildWidget("label", "timeString", 0, true)
    timeString:SetAutoResize(true)
    timeString:SetHeight(FONT_SIZE.MIDDLE)
    timeString:AddAnchor("TOPRIGHT", ownerName, "BOTTOMRIGHT", 0, yInset)
    timeString.style:SetColorByKey("default")
    local timeBg = subItem:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new", "background")
    timeBg:SetTextureColor("white_3")
    local timeIcon = subItem:CreateDrawable(TEXTURE_PATH.DEFAULT, "clock_common", "background")
    timeIcon:AddAnchor("RIGHT", timeString, "LEFT", -2, 0)
    subItem.timeIcon = timeIcon
    xInset = 10
    yInset = 5
    timeBg:AddAnchor("TOPLEFT", timeIcon, -xInset, -yInset)
    timeBg:AddAnchor("BOTTOMRIGHT", timeString, xInset, yInset)
    local introduce = subItem:CreateChildWidget("label", "introduce", 0, true)
    introduce:SetExtent(320, FONT_SIZE.MIDDLE)
    introduce:AddAnchor("BOTTOMLEFT", expeditionName, "BOTTOMRIGHT", 30, 0)
    introduce.style:SetAlign(ALIGN_LEFT)
    introduce.style:SetEllipsis(true)
    introduce.style:SetColorByKey("default")
    F_TEXT.ApplyAutoEllipsisTooltipText(introduce)
    subItem.interestIcon = {}
    local anchor
    local IR = GetInterestList()
    for i = 1, #IR do
      local icon = subItem:CreateChildWidget("emptywidget", "icon", i, true)
      local iconTexture = icon:CreateDrawable(TEXTURE_PATH.RAID_RECRUIT, string.format("icon_%s", IR[i]), "background")
      iconTexture:AddAnchor("CENTER", icon, 0, 0)
      icon:SetExtent(iconTexture:GetWidth(), iconTexture:GetHeight())
      icon:Show(false)
      subItem.interestIcon[i] = icon
      local function OnEnter(self)
        SetTooltip(GetUIText(COMMON_TEXT, string.format("expedition_interest_%s", IR[i])), self)
      end
      icon:SetHandler("OnEnter", OnEnter)
    end
    local badge = W_ICON.CreateTextBadge("badge", subItem, {
      info = {
        awaiting_approval = {
          text = GetUIText(COMMON_TEXT, "raid_recruting_awaiting_approval"),
          colorKey = "green",
          tooltip = GetCommonText("applicant_stanby")
        },
        unable_to_apply = {
          text = GetUIText(COMMON_TEXT, "unable_to_apply"),
          colorKey = "red",
          tooltip = GetCommonText("applicant_impossible")
        }
      },
      fontSize = GetLayoutSetExpedition().textBadgeFontSize
    })
    badge:Show(false)
    badge:AddAnchor("TOPRIGHT", introduce, "BOTTOMRIGHT", 0, 28)
    subItem.badge = badge
    local function EventButtonOnClick()
      ShowEventButtonWnd(subItem, subItem.expeditionName:GetText())
    end
    eventButton:SetHandler("OnClick", EventButtonOnClick)
  end
  recruitmentList:InsertColumn("", 838, LCCIT_WINDOW, SetDataFunc, nil, nil, LayoutFunc)
  recruitmentList:InsertRows(5, false)
  recruitmentList.listCtrl:SetHeaderColumnHeight(0)
  recruitmentList:DeleteAllDatas()
  local buttonSet = W_MODULE:Create("buttonSet", parent, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  buttonSet:AddButton("applicantManagement", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("expedition_applicant_managemanet"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      ShowApplicantManagemanet("ApplicantManagemanet", parent)
    end
  })
  buttonSet:AddButton("recruitment", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("expedition_recruitment"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      ShowRecruitmentDlg(parent)
    end
  })
  local check = CreateCheckButton("checkbox", parent, {
    textData = {text = ""}
  })
  check:AddAnchor("BOTTOMLEFT", parent, 0, -5)
  parent.check = check
  local rejoinWaiting = parent:CreateChildWidget("label", "rejoinWaiting", 0, true)
  rejoinWaiting:SetAutoResize(true)
  rejoinWaiting:AddAnchor("TOPLEFT", check, "BOTTOMLEFT", 0, 10)
  rejoinWaiting.style:SetColorByKey("red")
  function rejoinWaiting:OnUpdate(dt)
    local remain = X2Player:GetInstantTime(INSTANT_TIME_EXPEDITION_REJOIN)
    if remain == 0 then
      self:SetText("")
    else
      self:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_rejoin_waiting", tostring(MakeTimeString(remain))))
    end
  end
  rejoinWaiting:SetHandler("OnUpdate", rejoinWaiting.OnUpdate)
  return parent
end
