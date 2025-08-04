function SetViewOfResidentInfomation(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local frame = parent:CreateChildWidget("emptywidget", "frame", 0, true)
  frame:Show(true)
  frame:SetExtent(parent:GetWidth(), parent:GetHeight())
  frame:AddAnchor("TOP", parent, 0, 0)
  local nameBg = frame:CreateDrawable(TEXTURE_PATH.COMMUNITY_COMMON, "text_bg", "background")
  nameBg:AddAnchor("TOP", frame, 0, 0)
  local nameLabel = frame:CreateChildWidget("label", "nameLabel", 0, true)
  nameLabel:SetAutoResize(true)
  nameLabel:SetHeight(FONT_SIZE.XXLARGE)
  nameLabel.style:SetFont(FONT_PATH.SUB, FONT_SIZE.XXLARGE)
  nameLabel:AddAnchor("CENTER", nameBg, "CENTER", 0, 0)
  nameLabel.style:SetColorByKey("default")
  local iconPlate = frame:CreateDrawable(TEXTURE_PATH.RESIDENT_BG, "picture", "overlay")
  iconPlate:AddAnchor("LEFT", frame, 5, 5)
  iconPlate:AddAnchor("TOP", nameBg, "BOTTOM", 0, 0)
  frame.iconPlate = iconPlate
  local factionIcon = frame:CreateIconDrawable("overlay")
  factionIcon:AddAnchor("CENTER", iconPlate, 0, 0)
  factionIcon:SetExtent(128, 128)
  factionIcon:SetVisible(false)
  frame.factionIcon = factionIcon
  local midWin = parent:CreateChildWidget("emptywidget", "midWin", 0, true)
  midWin:SetExtent(parent:GetWidth() - iconPlate:GetWidth() - sideMargin, parent:GetHeight() - nameBg:GetHeight() + bottomMargin)
  midWin:AddAnchor("TOPLEFT", iconPlate, "TOPRIGHT", 16, 0)
  midWin:Show(true)
  parent.midWin = midWin
  local localEffect = midWin:CreateChildWidget("label", "localEffect", 0, true)
  localEffect:SetAutoResize(true)
  localEffect:SetHeight(FONT_SIZE.LARGE)
  localEffect.style:SetFontSize(FONT_SIZE.LARGE)
  localEffect:AddAnchor("TOPLEFT", midWin, 0, 0)
  localEffect.style:SetAlign(ALIGN_LEFT)
  localEffect.style:SetColorByKey("default")
  local localFaction = midWin:CreateChildWidget("label", "localFaction", 0, true)
  localFaction:SetAutoResize(true)
  localFaction:SetHeight(FONT_SIZE.LARGE)
  localFaction.style:SetFontSize(FONT_SIZE.LARGE)
  localFaction:AddAnchor("TOPLEFT", localEffect, "BOTTOMLEFT", 0, 15)
  localFaction.style:SetAlign(ALIGN_LEFT)
  localFaction.style:SetColorByKey("default")
  local residentCond = midWin:CreateChildWidget("textbox", "residentCond", 0, false)
  residentCond:SetAutoResize(true)
  residentCond:SetAutoWordwrap(false)
  residentCond:SetHeight(FONT_SIZE.LARGE)
  residentCond.style:SetFontSize(FONT_SIZE.LARGE)
  residentCond:AddAnchor("TOPLEFT", localFaction, "BOTTOMLEFT", 0, 15)
  residentCond.style:SetAlign(ALIGN_LEFT)
  residentCond.style:SetColorByKey("default")
  frame.residentCond = residentCond
  function residentCond:FillData(isResident)
    local text = GetUIText(COMMON_TEXT, "outsider")
    local colorKey = "red"
    if isResident then
      text = GetUIText(COMMON_TEXT, "resident_townhall_tab_members")
      colorKey = "green"
    end
    local hex = F_COLOR.GetColor(colorKey, true)
    self:SetText(F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "resident_townhall_area_status"), string.format("%s%s", hex, text)))
  end
  local servicePoint = midWin:CreateChildWidget("textbox", "servicePoint", 0, true)
  servicePoint:SetExtent(180, FONT_SIZE.LARGE)
  servicePoint.style:SetFontSize(FONT_SIZE.LARGE)
  servicePoint:AddAnchor("TOPLEFT", residentCond, "BOTTOMLEFT", 0, 15)
  servicePoint.style:SetAlign(ALIGN_LEFT)
  servicePoint.style:SetColorByKey("default")
  local OnEnter = function(self)
    SetTooltip(GetCommonText("resident_townhall_tooltip_service_point"), self)
  end
  servicePoint:SetHandler("OnEnter", OnEnter)
  local memberCount = midWin:CreateChildWidget("textbox", "memberCount", 0, true)
  memberCount:SetExtent(180, FONT_SIZE.LARGE)
  memberCount.style:SetFontSize(FONT_SIZE.LARGE)
  memberCount:AddAnchor("TOPLEFT", servicePoint, "BOTTOMLEFT", 0, 15)
  memberCount.style:SetAlign(ALIGN_LEFT)
  memberCount.style:SetColorByKey("default")
  local localCharge = midWin:CreateChildWidget("label", "localCharge", 0, true)
  localCharge:SetExtent(180, FONT_SIZE.LARGE)
  localCharge.style:SetFontSize(FONT_SIZE.LARGE)
  localCharge:AddAnchor("TOPLEFT", memberCount, "BOTTOMLEFT", 0, 15)
  localCharge.style:SetAlign(ALIGN_LEFT)
  localCharge.style:SetColorByKey("default")
  local localChargeRight = midWin:CreateChildWidget("textbox", "localChargeRight", 0, true)
  localChargeRight:SetExtent(midWin:GetWidth() - 180, FONT_SIZE.LARGE)
  localChargeRight.style:SetFontSize(FONT_SIZE.LARGE)
  localChargeRight:AddAnchor("LEFT", localCharge, "RIGHT", 0, 0)
  localChargeRight.style:SetAlign(ALIGN_RIGHT)
  localChargeRight.style:SetColorByKey("default")
  local guideButton = midWin:CreateChildWidget("button", "guideButton", 0, true)
  guideButton:SetStyle("question_mark")
  guideButton:AddAnchor("TOPRIGHT", midWin, 0, 55)
  local rewardInfoButton = midWin:CreateChildWidget("button", "rewardInfoButton", 0, true)
  rewardInfoButton:SetText(GetUIText(COMMON_TEXT, "service_point_reward"))
  rewardInfoButton:AddAnchor("TOPRIGHT", guideButton, "BOTTOMRIGHT", 0, 6)
  rewardInfoButton:SetStyle("text_default")
  function rewardInfoButton:OnClick(arg)
    local zoneGroup = X2Unit:GetCurrentZoneGroup()
    local rewards = X2Resident:GetContributionRankReward(zoneGroup)
    local function DialogHandler(dialog)
      dialog:SetTitle(GetUIText(COMMON_TEXT, "service_point_reward"))
      dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "service_point_reward_explain")
      }))
      dialog:RegisterStack(W_MODULE:Create("listCtrl", dialog, W_MODULE.TYPES.LISTCTRL, {
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
        [W_MODULE.ATTRIBUTE.DATA] = rewards
      }, {
        [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
        [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
        [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
        [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
        [W_MODULE.ATTRIBUTE.ROW_COUNT] = 3,
        [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
        [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_middle",
        [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_middle",
        [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
          {
            [W_MODULE.ATTRIBUTE.WIDTH] = 112,
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(RANKING_TEXT, "placing"),
            [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
            [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
              if data then
                subItem:SetText(data.title)
              else
                subItem:SetText("")
              end
            end
          },
          {
            [W_MODULE.ATTRIBUTE.WIDTH] = 158,
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(RANKING_TEXT, "reward"),
            [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
            [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
              local itemIcon = CreateIconButton("itemIcon", subItem, "constant")
              itemIcon:AddAnchor("CENTER", subItem, 0, 0)
              subItem.itemIcon = itemIcon
            end,
            [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
              if data then
                local itemInfo = X2Item:GetItemInfoByType(data.itemType, data.itemGrade)
                subItem.itemIcon:SetInfo(itemInfo)
                subItem.itemIcon:SetStack(data.count)
                subItem.itemIcon:Show(true)
              else
                subItem.itemIcon:Show(false)
              end
            end
          }
        }
      }))
    end
    if rewards ~= nil then
      X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId(), {buttonType = DBT_OK})
    end
  end
  rewardInfoButton:SetHandler("OnClick", rewardInfoButton.OnClick)
  return frame
end
function CreateResidentInfomation(id, parent)
  local frame = SetViewOfResidentInfomation(id, parent)
  local midWin = parent.midWin
  RESIDENT_WINDOW = {
    {
      title = "resident_townhall_guide_title_1",
      content = "resident_townhall_guide_content_1"
    },
    {
      title = "resident_townhall_guide_title_2",
      content = "resident_townhall_guide_content_2"
    },
    {
      title = "resident_townhall_guide_title_3",
      content = "resident_townhall_guide_content_3"
    }
  }
  local guideWindow = CreateInfomationGuideWindow(id, residentTownhall, "resident_townhall_guide", RESIDENT_WINDOW)
  frame.guideWindow = guideWindow
  guideWindow:Show(false)
  guideWindow:AddAnchor("TOPRIGHT", parent, 0, 10)
  function midWin.guideButton:OnClick()
    if guideWindow:IsVisible() then
      guideWindow:Show(false)
    else
      guideWindow:Show(true)
    end
  end
  midWin.guideButton:SetHandler("OnClick", midWin.guideButton.OnClick)
  function parent:RefreshTab()
    local zoneGroup = X2Unit:GetCurrentZoneGroup()
    X2Resident:GetResidentDesc(zoneGroup)
  end
  local blueHexColor = F_COLOR.GetColor("blue", true)
  function parent:OnFillData(info)
    local data = ""
    frame.nameLabel:SetText(info.name)
    if info.localEffect ~= nil then
      data = info.localEffect
    else
      data = ""
    end
    midWin.localEffect:SetText(F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "resident_townhall_area_effect"), data))
    if info.localFaction ~= nil then
      data = info.localFaction
    else
      data = ""
    end
    midWin.localFaction:SetText(F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "resident_townhall_area_faction"), data))
    if info.localFactionIcon ~= nil then
      frame.factionIcon:ClearAllTextures()
      frame.factionIcon:AddTexture(info.localFactionIcon)
      frame.factionIcon:SetVisible(true)
    else
      frame.factionIcon:SetVisible(false)
    end
    if info.isResident ~= nil then
      local checkResident = info.isResident
      if checkResident == true then
        residentTownhall.tab.window[RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.MEMBERS)].isResident = true
      else
        residentTownhall.tab.window[RESIDENT_TAB_I2V(RESIDENT_TAB_IDX.MEMBERS)].isResident = false
      end
      frame.residentCond:FillData(checkResident)
      frame.residentCond:Show(true)
    else
      frame.residentCond:Show(false)
    end
    if info.servicePoint ~= nil then
      data = string.format("%s%s", blueHexColor, tostring(info.servicePoint))
    else
      data = ""
    end
    midWin.servicePoint:SetText(F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "resident_townhall_area_my_service_point"), data))
    if info.memberCount ~= nil then
      data = string.format("%s%s", blueHexColor, tostring(info.memberCount))
    else
      data = ""
    end
    midWin.memberCount:SetText(F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "resident_townhall_area_member_count"), data))
    if info.localCharge ~= nil then
      data = F_MONEY:GetCostStringByCurrency(CURRENCY_GOLD, tostring(info.localCharge))
    else
      data = ""
    end
    midWin.localChargeRight:SetText(data)
    midWin.localCharge:ReleaseHandler("OnEnter")
    midWin.localCharge:ReleaseHandler("OnLeave")
    midWin.localChargeRight:ReleaseHandler("OnEnter")
    midWin.localChargeRight:ReleaseHandler("OnLeave")
    function ChargeOnEnter(self)
      if info.huntingCharge ~= nil and tonumber(info.huntingCharge) > 0 then
        SetTooltip(GetCommonText("resident_townhall_tooltip_charge_hunt"), self)
      else
        SetTooltip(GetCommonText("resident_townhall_tooltip_charge"), self)
      end
    end
    midWin.localCharge:SetHandler("OnEnter", ChargeOnEnter)
    midWin.localChargeRight:SetHandler("OnEnter", ChargeOnEnter)
    local zoneGroup = X2Unit:GetCurrentZoneGroup()
    if X2Resident:GetContributionRankReward(zoneGroup) == nil then
      midWin.rewardInfoButton:Enable(false)
      function RewardOnEnter(self)
        SetTooltip(GetCommonText("service_point_reward_not_exist"), self)
      end
      midWin.rewardInfoButton:SetHandler("OnEnter", RewardOnEnter)
    else
      midWin.rewardInfoButton:Enable(true)
      midWin.rewardInfoButton:ReleaseHandler("OnEnter")
      midWin.rewardInfoButton:ReleaseHandler("OnLeave")
    end
  end
  function parent:HideWindow()
    guideWindow:Show(false)
  end
end
