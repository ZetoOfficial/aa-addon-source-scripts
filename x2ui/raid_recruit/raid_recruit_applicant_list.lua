function CreateRaidApplicantList(parent)
  local wnd = CreateWindow("raidApplicant", parent)
  wnd:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680), 525)
  wnd:AddAnchor("CENTER", "UIParent", 0, 0)
  wnd:SetTitle(GetCommonText("expedition_applicant_managemanet"))
  local contentWidth = wnd:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local offset = 5
  local upperSection = wnd:CreateChildWidget("emptywidget", "upperSection", 0, false)
  local joinTypeLabel = wnd:CreateChildWidget("label", "joinTypeLabel", 0, true)
  joinTypeLabel:SetAutoResize(true)
  joinTypeLabel:SetHeight(FONT_SIZE.LARGE)
  joinTypeLabel.style:SetFontSize(FONT_SIZE.LARGE)
  joinTypeLabel:AddAnchor("LEFT", upperSection, 5, -1)
  joinTypeLabel:SetText(GetCommonText("raid_join_type"))
  joinTypeLabel.style:SetColorByKey("default")
  local JOIN_TEXTS = GetRiadJoinTextList(false)
  local joinRadioBoxes = CreateRadioGroup("applicantJoinRadioBoxes", wnd, "horizen")
  joinRadioBoxes:SetData(JOIN_TEXTS)
  joinRadioBoxes:Check(1)
  joinRadioBoxes:AddAnchor("LEFT", joinTypeLabel, "RIGHT", 10, 1)
  wnd.joinRadioBoxes = joinRadioBoxes
  local bg = CreateContentBackground(joinTypeLabel, "TYPE2", "brown")
  bg:AddAnchor("TOPLEFT", joinTypeLabel, -10, -8)
  bg:AddAnchor("BOTTOMRIGHT", joinRadioBoxes, 10, 10)
  local refreshButton = wnd:CreateChildWidget("button", "refreshButton", 0, true)
  ApplyButtonSkin(refreshButton, BUTTON_BASIC.RESET)
  refreshButton:AddAnchor("RIGHT", upperSection, 0, 0)
  local applicantCount = wnd:CreateChildWidget("textbox", "applicantCount", 0, true)
  applicantCount:SetHeight(FONT_SIZE.LARGE)
  applicantCount.style:SetFontSize(FONT_SIZE.LARGE)
  applicantCount:SetAutoWordwrap(false)
  applicantCount:SetAutoResize(true)
  applicantCount:AddAnchor("RIGHT", refreshButton, "LEFT", -5, 0)
  applicantCount.style:SetColorByKey("default")
  local bg = CreateContentBackground(applicantCount, "TYPE2", "brown")
  bg:AddAnchor("TOPLEFT", applicantCount, -10, -8)
  bg:AddAnchor("BOTTOMRIGHT", refreshButton, offset, offset)
  upperSection:SetExtent(contentWidth, refreshButton:GetHeight() + offset * 2)
  wnd:RegisterStack(upperSection)
  local listCtrl
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  local rejectButtonKey = "reject"
  local accecptButtonKey = "accept"
  local layoutSet = GetLayoutSetRaidRecruiment()
  local inset = 5
  local function UpdateBottomButtonsEnablement(enable)
    buttonSet:UpdateButton(rejectButtonKey, {enable = enable})
    buttonSet:UpdateButton(accecptButtonKey, {enable = enable})
  end
  listCtrl = W_MODULE:Create("listCtrl", wnd, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.USE_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.USE_ALL_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.COLUMN_FONT_SIZE] = layoutSet.raidManageApplicantColumnFontSize,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 12,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC] = function()
      local enable = listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA_COUNT) > 0
      UpdateBottomButtonsEnablement(enable)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 220,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("name"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local checkboxWidth = row:GetCheckboxWidth()
          local inset = 10
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem:SetInset(checkboxWidth, 0, inset, 0)
          subItem.style:SetEllipsis(true)
          subItem.style:SetColorByKey("default")
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, checkboxWidth + inset * 2)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.name)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 60,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("level"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem:SetInset(inset, 0, inset, 0)
          subItem.style:SetEllipsis(true)
          subItem.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(GetLevelToString(data.level))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 100,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "role"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local roleLabel = CreateRoleLabel("roleLabel", subItem)
          roleLabel:AddAnchor("CENTER", subItem, 0, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.roleLabel:SetRole(data.role)
            subItem.roleLabel:Show(true)
          else
            subItem.roleLabel:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 125,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "gear_score"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(F_TEXT.SetCommaFormat(data.gearPoint, true))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 135,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMUNITY_TEXT, "job"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local jobStr = F_UNIT.GetCombinedAbilityName(data.abilities[1], data.abilities[2], data.abilities[3])
            subItem:SetText(jobStr)
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  wnd:RegisterStack(listCtrl)
  wnd:RegisterStack(buttonSet)
  local function GetCheckedCharIds()
    local datas = listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
    if #datas == 0 then
      return
    end
    local charIds = {}
    for i, v in ipairs(datas) do
      table.insert(charIds, v.charId)
    end
    return charIds
  end
  buttonSet:AddButton(rejectButtonKey, {
    [W_MODULE.ATTRIBUTE.TEXT] = expeditionLocale.texts.reject,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      local charIds = GetCheckedCharIds()
      if charIds == nil then
        return
      end
      X2Team:RaidApplicantReject(#charIds, charIds)
    end
  })
  buttonSet:AddButton(accecptButtonKey, {
    [W_MODULE.ATTRIBUTE.TEXT] = expeditionLocale.texts.accept,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      local charIds = GetCheckedCharIds()
      if charIds == nil then
        return
      end
      X2Team:RaidApplicantAccept(#charIds, charIds)
    end
  })
  local tooltipIcon = W_ICON.CreateGuideIconWidget(buttonSet)
  tooltipIcon:AddAnchor("LEFT", buttonSet, 0, 0)
  local OnEnter = function(self)
    SetTooltip(GetCommonText("raid_recruit_join_tooltip"), self)
  end
  tooltipIcon:SetHandler("OnEnter", OnEnter)
  local tooltipText = wnd:CreateChildWidget("label", "tooltipText", 0, true)
  tooltipText:SetAutoResize(true)
  tooltipText:SetHeight(FONT_SIZE.MIDDLE)
  tooltipText:AddAnchor("LEFT", tooltipIcon, "RIGHT", 0, 0)
  tooltipText:SetText(GetCommonText("raid_join_type"))
  tooltipText.style:SetColorByKey("default")
  wnd:ApplyAutoHeightByStack()
  function wnd:ShowProc()
    X2Team:RaidApplicantList()
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = nil
    })
    buttonSet:UpdateButton("accept", {enable = false})
    buttonSet:UpdateButton("reject", {enable = false})
    joinRadioBoxes:Enable(false)
  end
  function joinRadioBoxes:OnRadioChanged(index, dataValue)
    if X2Team:IsSiegeRaidTeam() then
      return
    end
    X2Team:RaidRecruitOption(dataValue == 1)
  end
  joinRadioBoxes:SetHandler("OnRadioChanged", joinRadioBoxes.OnRadioChanged)
  local OnClickRefreshButton = function()
    X2Team:RaidApplicantList()
  end
  refreshButton:SetHandler("OnClick", OnClickRefreshButton)
  local events = {
    RAID_APPLICANT_LIST = function(data)
      local checkIndex = data.autoJoin and 1 or 2
      local enable = true
      if X2Team:IsSiegeRaidTeam() then
        checkIndex = 2
        enable = false
      elseif X2Team:IsRaidTeam() then
        local IsTeamOwner = X2Team:IsTeamOwner(X2Team:GetMyTeamJointOrder(), X2Team:GetTeamPlayerIndex())
        local IsTeamOfficer = X2Team:IsMyTeamOwner(X2Team:GetTeamPlayerIndex())
        if IsTeamOwner == false and IsTeamOfficer == false then
          enable = false
          data.memberCount = 1
        else
          enable = #data.applicantList == 0
        end
      else
        enable = #data.applicantList == 0
        data.memberCount = 1
      end
      wnd.joinRadioBoxes:Check(checkIndex, false)
      wnd.joinRadioBoxes:Enable(enable)
      local str = F_TEXT.SetColonFormat(GetCommonText("raid_volume_recruitment"), string.format("%s%s", F_COLOR.GetColor("blue", true), F_TEXT.SetSlashFormat(data.memberCount, data.headcount)))
      wnd.applicantCount:SetText(str)
      UpdateBottomButtonsEnablement(false)
      if #data.applicantList == 0 then
        listCtrl:SetData({
          [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true
        })
        return
      end
      listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = data.applicantList
      })
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  return wnd
end
