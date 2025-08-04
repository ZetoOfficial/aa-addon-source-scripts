EVENT_BUTTON_TYPE = {
  APPLY = 1,
  APPLY_CANCEL = 2,
  RECRUIT_CANCEL = 3
}
local recruitTypeList = X2Team:GetRaidRecruitTypeList()
local function SetViewRecruitTypeIcon(parent, anchorWidget)
  parent.typeIcon = {}
  local offset_x = 10
  local lastIcon = anchorWidget
  for i = 1, #recruitTypeList do
    local icon = parent:CreateChildWidget("emptywidget", "icon", i, true)
    local texture = icon:CreateDrawable(TEXTURE_PATH.RAID_RECRUIT, string.format("icon_%s", recruitTypeList[i].iconKey), "background")
    texture:AddAnchor("CENTER", icon, 0, 0)
    icon:SetExtent(texture:GetExtent())
    icon:AddAnchor("LEFT", lastIcon, "RIGHT", offset_x, 0)
    icon:Show(true)
    local function OnEnter(self)
      SetTooltip(recruitTypeList[i].name, self)
    end
    icon:SetHandler("OnEnter", OnEnter)
    function icon:SetDisable(disable)
      local key = disable and string.format("icon_%s_dis", recruitTypeList[i].iconKey) or string.format("icon_%s", recruitTypeList[i].iconKey)
      texture:SetTextureInfo(key)
    end
    lastIcon = icon
    offset_x = 0
    parent.typeIcon[i] = icon
  end
  return lastIcon
end
function SetViewRaidRecruitTypeOptionWindow(id, parent)
  local window = CreateSubOptionWindow(id, parent)
  local title = window:CreateChildWidget("label", "title", 0, true)
  title:SetExtent(30, FONT_SIZE.LARGE)
  title:SetAutoResize(true)
  title.style:SetFontSize(FONT_SIZE.LARGE)
  title:SetText(GetCommonText("raid_type_1"))
  title:AddAnchor("TOPLEFT", window, MARGIN.WINDOW_SIDE, MARGIN.WINDOW_SIDE)
  title.style:SetAlign(ALIGN_LEFT)
  title.style:SetColorByKey("soft_brown")
  window.interestChks = {}
  local maxWidth = title:GetWidth()
  local offsetY = 10
  for i = 1, #recruitTypeList do
    local str = recruitTypeList[i].name
    local path = TEXTURE_PATH.RAID_RECRUIT
    local key = string.format("icon_%s", recruitTypeList[i].iconKey)
    local initData = {
      textData = {
        type = recruitTypeList[i].type,
        text = str,
        color = "check_button_light"
      }
    }
    local checkbox = CreateCheckButton(string.format("checkbox[%d]", i), window, initData)
    checkbox:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, offsetY)
    local icon = checkbox:CreateDrawable(path, key, "background")
    icon:AddAnchor("LEFT", checkbox, "RIGHT", 5, 0)
    checkbox.textButton:RemoveAllAnchors()
    checkbox.textButton:AddAnchor("LEFT", icon, "RIGHT", 5, 0)
    local width = checkbox:GetWidth() + icon:GetWidth() + checkbox.textButton:GetWidth() + 10
    maxWidth = math.max(maxWidth, width)
    offsetY = offsetY + 25
    window.interestChks[i] = checkbox
  end
  maxWidth = maxWidth + MARGIN.WINDOW_SIDE * 4612136378390124954
  local height = MARGIN.WINDOW_SIDE * 2
  local _, contentHeight = F_LAYOUT.GetExtentWidgets(title, window.interestChks[#recruitTypeList])
  if contentHeight ~= nil then
    height = height + contentHeight
  end
  window:SetExtent(maxWidth, height)
  return window
end
function SetViewOfRaidRecruit(parent)
  local wnd = CreateWindow("raidRecruitMgr", parent)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600))
  wnd:AddAnchor("CENTER", parent, 0, 0)
  wnd:SetTitle(GetCommonText("raid_recruit_and_search"))
  local contentWidth = wnd:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local upperSection = wnd:CreateChildWidget("emptywidget", "upperSection", 0, false)
  local initButton = wnd:CreateChildWidget("button", "initButton", 0, true)
  initButton:SetText(GetCommonText("init"))
  initButton:AddAnchor("LEFT", upperSection, 0, 0)
  initButton:SetStyle("text_default")
  local recruitTypeButton = wnd:CreateChildWidget("button", "recruitTypeButton", 0, true)
  recruitTypeButton:AddAnchor("LEFT", initButton, "RIGHT", 10, 0)
  recruitTypeButton:SetStyle("button_common_option")
  local recruitTypeIcon = SetViewRecruitTypeIcon(wnd, recruitTypeButton)
  local searchButton = wnd:CreateChildWidget("button", "searchButton", 0, true)
  searchButton:SetText(GetCommonText("search"))
  searchButton:AddAnchor("RIGHT", upperSection, 0, 0)
  searchButton:SetStyle("text_default")
  local subTypeComboBox = W_CTRL.CreateComboBox("subTypeComboBox", wnd)
  subTypeComboBox:AddAnchor("RIGHT", searchButton, "LEFT", -5, 0)
  subTypeComboBox:SetWidth(247)
  subTypeComboBox:SetVisibleItemCount(10)
  upperSection:SetExtent(contentWidth, initButton:GetHeight())
  wnd:RegisterStack(upperSection)
  local function GetRecruitTypeIconName(type)
    for i = 1, #recruitTypeList do
      if recruitTypeList[i].type == type then
        return recruitTypeList[i].iconKey
      end
    end
    return ""
  end
  local localeLayoutSet = GetLayoutSetRaidRecruiment()
  local recruitList = W_MODULE:Create("recruitList", wnd, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 4,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 104,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_4",
    [W_MODULE.ATTRIBUTE.ROW_CLICK_FUNC] = function(listCtrl, row, clickButton, data)
      if clickButton ~= "LeftButton" then
        return
      end
      if not X2Input:IsShiftKeyDown() then
        return
      end
      if not X2Chat:IsActivatedChatInput() then
        return
      end
      if not data.myRecruit then
        return
      end
      local raidRecruitLinkText = X2Team:GetLinkText()
      X2Chat:AddRaidRecruitLinkToActiveChatInput(raidRecruitLinkText)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = contentWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local boardImage = subItem:CreateDrawable(TEXTURE_PATH.RAID_RECRUIT_BOARD, "dungeon_image", "background")
          boardImage:AddAnchor("LEFT", subItem, 10, 0)
          subItem.boardImage = boardImage
          local typeIcon = subItem:CreateDrawable(TEXTURE_PATH.RAID_RECRUIT, "icon_dungeon", "overlay")
          typeIcon:AddAnchor("TOPLEFT", boardImage, 2, 2)
          subItem.typeIcon = typeIcon
          local timeIcon = subItem:CreateDrawable(TEXTURE_PATH.DEFAULT, "clock_common", "overlay")
          timeIcon:AddAnchor("BOTTOMLEFT", boardImage, 4, -5)
          timeIcon:SetTextureColor("raid")
          subItem.timeIcon = timeIcon
          local siegeRaidTypeIcon = subItem:CreateDrawable(TEXTURE_PATH.SIEGE_RAID_RECRUIT_BOARD, "war_flag", "background")
          siegeRaidTypeIcon:AddAnchor("RIGHT", subItem, "RIGHT", 0, 0)
          siegeRaidTypeIcon:SetVisible(false)
          subItem.siegeRaidTypeIcon = siegeRaidTypeIcon
          local timeText = subItem:CreateChildWidget("label", "timeText", 0, true)
          timeText.style:SetAlign(ALIGN_LEFT)
          timeText:AddAnchor("TOPLEFT", timeIcon, "TOPRIGHT", 5, -5)
          timeText:AddAnchor("BOTTOMRIGHT", boardImage, "BOTTOMRIGHT", 0, 0)
          timeText.style:SetColorByKey("blue")
          local levelBg = CreateContentBackground(subItem, "TYPE2", "white_3")
          levelBg:AddAnchor("TOPLEFT", boardImage, "TOPRIGHT", 7, -2)
          local offset = 1
          local levelString = subItem:CreateChildWidget("textbox", "levelString", 0, true)
          levelString:SetAutoWordwrap(false)
          levelString:SetAutoResize(true)
          levelString:SetHeight(FONT_SIZE.MIDDLE)
          levelString.style:SetColorByKey("default")
          levelString:AddAnchor("CENTER", levelBg, 0, -offset)
          local line = CreateLine(subItem, "TYPE1")
          line:AddAnchor("LEFT", boardImage, "RIGHT", 10, -8)
          line:AddAnchor("RIGHT", subItem, -10, 0)
          local recruiterBg = CreateContentBackground(subItem, "TYPE2", "white_3")
          recruiterBg:AddAnchor("TOPLEFT", levelBg, "BOTTOMLEFT", 0, 7)
          local recruiterLabel = subItem:CreateChildWidget("label", "recruiterLabel", 0, true)
          recruiterLabel:SetAutoResize(true)
          recruiterLabel:SetHeight(FONT_SIZE.MIDDLE)
          recruiterLabel.style:SetColorByKey("default")
          recruiterLabel:SetText(GetCommonText("raid_recruiter"))
          recruiterLabel:AddAnchor("CENTER", recruiterBg, 0, -offset)
          function subItem:SetBadgeWidth()
            local levelWidth = levelString:GetWidth()
            local recruiterWidth = recruiterLabel:GetWidth()
            local fixWidth = levelWidth > recruiterWidth and levelWidth or recruiterWidth
            fixWidth = fixWidth + 30
            local height = FONT_SIZE.MIDDLE + 18
            levelBg:SetExtent(fixWidth, height)
            recruiterBg:SetExtent(fixWidth, height)
          end
          local eventButton = subItem:CreateChildWidget("button", "eventButton", 0, true)
          eventButton:AddAnchor("BOTTOMRIGHT", subItem, -13, -14)
          eventButton:SetText(GetCommonText("apply_for_instance"))
          eventButton:SetStyle("text_default")
          local function EventButtonLeftClickFunc(self, arg)
            if self.buttonType == EVENT_BUTTON_TYPE.APPLY then
              X2Team:RaidRecruitDetail(subItem.ownerId, subItem.createTime)
            elseif self.buttonType == EVENT_BUTTON_TYPE.APPLY_CANCEL then
              X2Team:RaidApplicantDel(subItem.ownerId)
            elseif self.buttonType == EVENT_BUTTON_TYPE.RECRUIT_CANCEL then
              X2Team:RaidRecruitDel()
            end
          end
          ButtonOnClickHandler(eventButton, EventButtonLeftClickFunc)
          local headCountText = subItem:CreateChildWidget("label", "headCountText", 0, true)
          headCountText:SetHeight(FONT_SIZE.MIDDLE)
          headCountText:SetAutoResize(true)
          headCountText.style:SetAlign(ALIGN_LEFT)
          headCountText:AddAnchor("TOPRIGHT", subItem, -20, 17)
          headCountText.style:SetColorByKey("blue")
          local headCountIcon = subItem:CreateDrawable(TEXTURE_PATH.PEOPLE, "people", "overlay")
          headCountIcon:AddAnchor("RIGHT", headCountText, "LEFT", -3, 0)
          local offsetX = 5
          local subTypeText = subItem:CreateChildWidget("textBox", "subTypeText", 0, true)
          subTypeText:SetHeight(FONT_SIZE.MIDDLE)
          subTypeText:SetAutoResize(true)
          subTypeText.style:SetAlign(ALIGN_LEFT)
          subTypeText:AddAnchor("LEFT", levelBg, "RIGHT", offsetX, 0)
          subTypeText:AddAnchor("RIGHT", headCountIcon, "LEFT", -15, 0)
          subTypeText.style:SetColorByKey("default")
          local statusBadge = W_ICON.CreateTextBadge("statusBadge", subItem, {
            info = {
              awaiting_approval = {
                text = GetUIText(COMMON_TEXT, "raid_recruting_awaiting_approval"),
                colorKey = "green"
              },
              unable_to_apply = {
                text = GetUIText(COMMON_TEXT, "unable_to_apply"),
                colorKey = "red"
              }
            },
            fontSize = localeLayoutSet.textBadgeFontSize
          })
          statusBadge:Set("awaiting_approval")
          statusBadge:AddAnchor("RIGHT", eventButton, "LEFT", -3, 0)
          subItem.statusBadge = statusBadge
          local charInfoText = subItem:CreateChildWidget("textBox", "charInfoText", 0, true)
          charInfoText:SetHeight(FONT_SIZE.MIDDLE)
          charInfoText:SetAutoResize(true)
          charInfoText.style:SetAlign(ALIGN_LEFT)
          charInfoText:AddAnchor("TOPLEFT", recruiterBg, "TOPRIGHT", offsetX, 8)
          charInfoText:AddAnchor("RIGHT", statusBadge, "LEFT", -3, 0)
          charInfoText.style:SetColorByKey("blue")
          local OnEnter = function(self)
            if self.tip == nil or self.tip == "" then
              return
            end
            SetTooltip(self.tip, self)
          end
          subItem.timeText:SetHandler("OnEnter", OnEnter)
          subItem.charInfoText:SetHandler("OnEnter", OnEnter)
          subItem.headCountText:SetHandler("OnEnter", OnEnter)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data then
            row:ShowRowBackground(true)
            local siegeRaidRecruit = X2Team:IsSiegeRaidRecruitType(data.type, data.subType)
            subItem.boardImage:SetVisible(true)
            subItem.boardImage:SetTextureInfo(string.format("%s_image", GetRecruitTypeIconName(data.type)))
            subItem.ownerId = data.ownerId
            subItem.createTime = data.createTime
            subItem.typeIcon:SetVisible(true)
            subItem.typeIcon:SetTextureInfo(string.format("icon_%s", GetRecruitTypeIconName(data.type)))
            subItem.siegeRaidTypeIcon:SetVisible(siegeRaidRecruit)
            subItem.levelString:SetText(GetCommonText("raid_limit"))
            subItem.headCountText:SetText(F_TEXT.SetSlashFormat(data.memberCount, data.headCount))
            subItem.timeText:SetText(string.format("%02d : %02d", data.hour, data.minute))
            local timeInfo = {}
            timeInfo.hour = data.hour
            timeInfo.minute = data.minute
            subItem.timeText.tip = F_TEXT.SetColonFormat(GetCommonText("raid_departure_time"), locale.time.GetDateToDateFormat(timeInfo, FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE))
            local limitStr = ""
            limitStr = F_TEXT.SetSlashFormat(GetLevelToString(data.limitLevel, nil, nil, true), GetCommonText("limit_point", data.limitGearPoint))
            limitStr = F_TEXT.SetEnterString(limitStr, data.subTypeName)
            subItem.subTypeText:SetText(limitStr)
            subItem:SetBadgeWidth()
            subItem.charInfoText:SetText(string.format([[
%s|r
%s]], GetLevelToString(data.ownerLevel, nil, nil, true), data.ownerName))
            if data.ownerExpedition == "" then
              data.ownerExpedition = X2Locale:LocalizeUiText(TOOLTIP_TEXT, "nobody")
            end
            local str = ""
            str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(GetCommonText("expedition"), data.ownerExpedition))
            str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(GetUIText(COMMUNITY_TEXT, "job"), F_UNIT.GetCombinedAbilityName(data.ownerAbilities[1], data.ownerAbilities[2], data.ownerAbilities[3])))
            str = F_TEXT.SetEnterString(str, string.format("%s%s|r", F_COLOR.GetColor("bright_blue", true), F_TEXT.SetColonFormat(GetCommonText("gear_score"), data.gearPoint)))
            str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(GetCommonText("leadership_point"), data.leadershipPoint))
            subItem.charInfoText.tip = str
            local tooltip = F_TEXT.SetColonFormat(GetCommonText("raid_applicant_count"), F_TEXT.SetSlashFormat(data.applicantCount, data.maxApplicantCount))
            subItem.eventButton:Show(true)
            subItem.eventButton:Enable(true)
            subItem.eventButton.buttonType = EVENT_BUTTON_TYPE.APPLY
            subItem.eventButton:SetText(GetCommonText("apply_for_instance"))
            row:ChangeColorRowBackground("not_apply_raid_list")
            subItem.statusBadge:Show(false)
            if data.myRecruit then
              row:ChangeColorRowBackground("my_team_raid_list")
              subItem.eventButton:SetText(GetCommonText("delete"))
              if siegeRaidRecruit then
                subItem.eventButton:Enable(false)
              else
                subItem.eventButton.buttonType = EVENT_BUTTON_TYPE.RECRUIT_CANCEL
              end
            elseif data.myApplicant then
              subItem.statusBadge:Set("awaiting_approval")
              subItem.statusBadge:Show(true)
              subItem.eventButton.buttonType = EVENT_BUTTON_TYPE.APPLY_CANCEL
              subItem.eventButton:SetText(GetCommonText("apply_cancel"))
              row:ChangeColorRowBackground("applied_raid_list")
            else
              local level = X2Unit:UnitLevel("player") + X2Unit:UnitHeirLevel("player")
              local gearScore = X2Unit:UnitGearScore("player", false)
              if data.fullApplicant or data.myTeamOwner or data.memberCount >= data.headCount or data.applicantCount >= data.maxApplicantCount or level < data.limitLevel or tonumber(gearScore) < data.limitGearPoint then
                subItem.statusBadge:Set("unable_to_apply")
                subItem.statusBadge:Show(true)
                subItem.eventButton:Enable(false)
                row:ChangeColorRowBackground("cant_apply_raid_list")
              end
            end
            subItem:Show(true)
          else
            row:ShowRowBackground(false)
            subItem:Show(false)
            subItem.ownerId = nil
            subItem.createTime = nil
          end
        end
      }
    }
  })
  wnd:RegisterStack(recruitList, 10)
  wnd.recruitList = recruitList
  local refreshButton = wnd:CreateChildWidget("button", "refreshButton", 0, true)
  ApplyButtonSkin(refreshButton, BUTTON_BASIC.RESET)
  refreshButton:AddAnchor("BOTTOMRIGHT", recruitList, 0, -3)
  refreshButton:Enable(false)
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("applicantList", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("raid_applicant_managemanet"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT
  })
  buttonSet:AddButton("recruit", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("raid_recruit"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      ShowRecruitmentOfRaidDialog(wnd)
    end
  })
  local tooltipIcon = W_ICON.CreateGuideIconWidget(wnd)
  tooltipIcon:AddAnchor("LEFT", buttonSet, 0, 0)
  local tooltipText = wnd:CreateChildWidget("label", "tooltipText", 0, true)
  tooltipText:SetAutoResize(true)
  tooltipText:SetHeight(FONT_SIZE.MIDDLE)
  tooltipText:AddAnchor("LEFT", tooltipIcon, "RIGHT", 0, 0)
  tooltipText:SetText(GetCommonText("raid_recruit_auto_delete"))
  tooltipText.style:SetColorByKey("default")
  local OnEnter = function(self)
    SetTooltip(X2Locale:LocalizeUiText(COMMON_TEXT, "raid_recruit_auto_delete_tooltip", F_COLOR.GetColor("original_dark_orange", true), tostring(RAID_RECRUIT_EXPIRE_DELAY_MINUTE)), self)
  end
  tooltipIcon:SetHandler("OnEnter", OnEnter)
  wnd:RegisterStack(buttonSet)
  local recruitTypeOptWnd = SetViewRaidRecruitTypeOptionWindow("recruitType", wnd)
  recruitTypeOptWnd:Show(false)
  recruitTypeOptWnd:AddAnchor("TOPLEFT", wnd.recruitTypeButton, "TOPRIGHT", 0, 10)
  wnd.recruitTypeOptWnd = recruitTypeOptWnd
  wnd:ApplyAutoHeightByStack()
  return wnd
end
