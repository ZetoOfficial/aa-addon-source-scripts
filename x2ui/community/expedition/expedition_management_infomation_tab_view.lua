function SetViewOfExpeditionInfomation(id, tabWindow)
  local parent = tabWindow
  local tab = tabWindow:GetParent()
  local info = {
    guideWindow = {
      title = "expedition_guide_title",
      body = {
        {
          title = "expedition_guide_title_1",
          content = "expedition_guide_content_1"
        },
        {
          line = true,
          title = "expedition_guide_title_2",
          content = "expedition_guide_content_2",
          subcontent = "expedition_guide_content_2a"
        },
        {
          title = "expedition_guide_title_3",
          content = "expedition_guide_content_3"
        },
        {
          title = "expedition_guide_title_4",
          content = "expedition_guide_content_4"
        },
        {
          title = "expedition_guide_title_5",
          content = "expedition_guide_content_5"
        },
        {
          line = true,
          title = "expedition_guide_title_6",
          content = "expedition_guide_content_6"
        }
      }
    },
    editButton = {
      updateFunc = function()
        return X2Faction:IsMyRoleExpeditionOwner()
      end,
      editWindow = {
        title = GetCommonText("expedition_motd_title"),
        getter = function()
          local exped = X2Faction:GetMyExpeditionInfo()
          return exped == nil and "" or exped.notice
        end,
        okFunc = function(text)
          X2Faction:SetExpeditionNotice(text)
        end
      }
    }
  }
  local noticeSection = CreateCommunityNoticeSection("noticeSection", tabWindow, GetExpeiditonTabIdx(EXPEDITION_TAB_MENU_IDX.INFORMATION), info)
  tab:RegisterStack(EXPEDITION_TAB_MENU_IDX.INFORMATION, noticeSection)
  local featureSet = X2Player:GetFeatureSet()
  local waiting = false
  local waitingTime = 0
  local TIME_OUT = 2000
  local infoSection = CreateCommunityInfoSection("infoSection", tabWindow, {
    levelCreater = featureSet.expeditionLevel and function(id, parent)
      return W_UNIT.CreateLevelLabel(id, parent, LEVEL_LAYOUT_TYPES.HAS_BACKGROUND)
    end or nil,
    levelUpdater = featureSet.expeditionLevel and function(levelWidget, data)
      levelWidget:ChangedLevel(X2Faction:GetMyExpeditionLevel(), 0)
    end or nil,
    nameCreater = function(id, parent)
      local nameWidget = parent:CreateChildWidget("label", id, 0, false)
      nameWidget:SetHeight(FONT_SIZE.XLARGE)
      nameWidget.style:SetColorByKey("default")
      nameWidget.style:SetFontSize(FONT_SIZE.XLARGE)
      nameWidget:SetAutoResize(true)
      return nameWidget
    end,
    nameUpdater = function(nameWidget, data)
      nameWidget:SetText(X2Faction:GetFactionName(X2Faction:GetMyExpeditionId(), false))
    end,
    expBarCreater = featureSet.expeditionLevel and function(id, parent)
      local dailyBar = W_BAR.CreateStatusBar(id, parent, "item_evolving_material")
      dailyBar:SetBarColorByKey("expedition_exp_daily")
      local expBarWidget = W_BAR.CreateStatusBar("expBar", parent, "item_evolving_target")
      expBarWidget:SetBarColorByKey("expedition_exp_status")
      expBarWidget:AddAnchor("TOPLEFT", dailyBar, 0, 0)
      expBarWidget:AddAnchor("BOTTOMRIGHT", dailyBar, 0, 0)
      expBarWidget:EnablePick(false, true)
      function dailyBar:SetExp(cur, max, dailyCur, dailyMax)
        expBarWidget:SetMinMaxValues(0, max)
        expBarWidget:SetValue(cur)
        dailyBar:SetMinMaxValues(0, dailyMax)
        dailyBar:SetValue(dailyCur)
      end
      return dailyBar
    end or nil,
    expBarUpdater = featureSet.expeditionLevel and function(expBarWidget, data, expBarSideButton)
      local cur = data.curExp
      local total = data.totalExp
      local daily = data.curDaily
      local dailyMax = data.maxDaily
      local prevWeeklyExp = data.prevWeeklyExp
      local curWeeklyExp = data.curWeeklyExp
      local level = X2Faction:GetMyExpeditionLevel()
      expBarWidget:SetExp(cur, total, data.dailyDiff, total)
      local tooltip = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "current_exp"), F_TEXT.SetSlashFormat(cur, total))
      if dailyMax > 0 then
        tooltip = F_TEXT.SetEnterString(tooltip, F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "expedition_my_exp_tooltip_today"), F_TEXT.SetSlashFormat(daily, dailyMax)))
        if daily == dailyMax then
          tooltip = F_TEXT.SetEnterString(tooltip, GetUIText(COMMON_TEXT, "expedition_my_exp_tooltip_warning"))
        end
        local weeklyMax = level * 500
        tooltip = tooltip .. "\r\n" .. string.format(GetUIText(COMMON_TEXT, "expedition_my_exp_tooltip_previous_week"), prevWeeklyExp)
        tooltip = tooltip .. "\r\n" .. string.format(GetUIText(COMMON_TEXT, "expedition_my_exp_tooltip_cur_week"), weeklyMax, curWeeklyExp + daily)
      end
      expBarWidget.tooltipStr = tooltip
      expBarSideButton:Show(X2Faction:IsMyRoleExpeditionOwner())
      expBarSideButton:Enable(cur >= total)
    end or nil,
    expBarSideButtonStyle = "up_arrow",
    expBarSideButtonClickFunc = featureSet.expeditionLevel and function(button)
      local DialogHandler = function(dialog)
        dialog:SetTitle(GetUIText(COMMON_TEXT, "expedition_levelup_title"))
        local level = X2Faction:GetMyExpeditionLevel()
        local nextLevelInfo = X2Faction:GetExpeditionLevelInfo(level + 1)
        local data = {
          titleInfo = {
            title = GetUIText(COMMON_TEXT, "expedition_levelup_info_title")
          },
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition_levelup_info")
        }
        dialog:RegisterStack(W_MODULE:Create("titleBox", dialog, W_MODULE.TYPES.SCROLL_TITLE_BOX, data))
        local item = nextLevelInfo.item
        if item ~= nil then
          local data = {
            itemInfo = item.itemInfo,
            stack = {
              item.hasCount,
              item.needCount
            }
          }
          dialog:RegisterStack(W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, data))
        end
        function dialog:OkProc()
          X2Faction:SetExpeditionLevelUp()
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, tabWindow:GetId())
    end or nil
  })
  tab:RegisterStack(FAMILY_TAB.INFO, infoSection)
  local noticeHeight = noticeSection:GetHeight() + infoSection:GetHeight()
  local frame = parent:CreateChildWidget("emptywidget", "frame", 0, true)
  frame:SetExtent(parent:GetWidth(), parent:GetHeight() - noticeHeight)
  frame:AddAnchor("TOPLEFT", tabWindow, 0, noticeHeight)
  local infomationWin = W_MODULE:Create("infomationWin", frame, W_MODULE.TYPES.HEADER_TABLE_B, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "extra_large",
    title = GetUIText(COMMON_TEXT, "expedition_infomation_title"),
    [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = 15,
    valueAnchor = "LEFT"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 453,
    [W_MODULE.ATTRIBUTE.FIXED_HEIGHT] = 229
  })
  infomationWin:AddAnchor("TOPLEFT", infoSection, "BOTTOMLEFT", 0, 0)
  infomationWin:AddRow("myBoss", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_my_boss")
    }
  })
  infomationWin:AddRow("myMembers", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_my_members"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "expedition_my_members_tooltip")
    }
  })
  infomationWin:AddRow("belongedFaction", {
    title = {
      string = GetUIText(COMMON_TEXT, "belonged_to_faction")
    }
  })
  infomationWin:AddRow("interest", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_my_interest")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local value = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, true)
        value:SetExtent(valueMaxWidth, rowFrame:GetHeight())
        frame.interestWidget = value
        local controlButton = frame.infomationWin:CreateChildWidget("button", "controlButton", 0, true)
        controlButton:SetStyle("button_common_option")
        controlButton:AddAnchor("RIGHT", rowFrame, 0, 0)
        frame.controlButton = controlButton
        return value
      end
    }
  })
  infomationWin:AddRow("contribution", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_my_contribution"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "expedition_contribution_tooltip")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local shopButton = frame.infomationWin:CreateChildWidget("button", "shopButton", 0, true)
        shopButton:SetStyle("character_info_btn_shop")
        shopButton:AddAnchor("RIGHT", rowFrame, 0, 0)
        frame.shopButton = shopButton
        local value = rowFrame:CreateChildWidget("textbox", valueWidgetName, 0, true)
        value:SetWidth(valueMaxWidth - shopButton:GetWidth())
        value:SetAutoResize(true)
        value.style:SetColorByKey("default")
        value.style:SetAlign(ALIGN_LEFT)
        frame.contributionLabel = value
        return value
      end
    }
  })
  infomationWin:AddRow("dailyContribution", {
    title = {
      string = GetUIText(COMMON_TEXT, "daily_contribution_point"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "expedition_daily_contribution_tooltip")
    }
  })
  frame.infomationWin = infomationWin
  frame.interestIcon = {}
  local IR = GetInterestList()
  for i = 1, #IR do
    local icon = frame.infomationWin:CreateChildWidget("emptywidget", "icon", i, true)
    icon:Raise()
    local iconTexture = icon:CreateDrawable(TEXTURE_PATH.RAID_RECRUIT, string.format("icon_%s", IR[i]), "background")
    icon:SetExtent(iconTexture:GetWidth(), iconTexture:GetHeight())
    iconTexture:AddAnchor("TOPLEFT", icon, 0, 0)
    iconTexture:AddAnchor("BOTTOMRIGHT", icon, 0, 0)
    icon:Show(false)
    frame.interestIcon[i] = icon
  end
  local housingWin = W_MODULE:Create("housingWin", frame, W_MODULE.TYPES.HEADER_TABLE_B, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "extra_large",
    title = GetUIText(COMMON_TEXT, "expedition_house"),
    [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = 15,
    valueAnchor = "LEFT"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 453,
    [W_MODULE.ATTRIBUTE.FIXED_HEIGHT] = 199
  })
  housingWin:AddAnchor("TOPLEFT", infomationWin, "BOTTOMLEFT", 0, 0)
  housingWin:AddRow("name", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_house_name")
    }
  })
  housingWin:AddRow("location", {
    title = {
      string = GetUIText(COMMON_TEXT, "expedition_house_location")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local mapButton = housingWin:CreateChildWidget("button", "mapButton", 0, true)
        mapButton:AddAnchor("RIGHT", rowFrame, 0, 0)
        mapButton:SetStyle("location")
        housingWin.mapButton = mapButton
        local value = rowFrame:CreateChildWidget("textbox", valueWidgetName, 0, true)
        value:SetWidth(valueMaxWidth - mapButton:GetWidth())
        value:SetAutoResize(true)
        value.style:SetColorByKey("default")
        value.style:SetAlign(ALIGN_LEFT)
        housingWin.locationLabel = value
        return value
      end
    }
  })
  housingWin:AddRow("paymentTax", {
    title = {
      string = GetUIText(HOUSING_TEXT, "payment_tax")
    }
  })
  housingWin:AddRow("checkPayment", {
    title = {
      string = GetUIText(HOUSING_TEXT, "check_payment")
    }
  })
  housingWin:AddRow("dueDate", {
    title = {
      string = GetUIText(HOUSING_TEXT, "due_date")
    }
  })
  housingWin:Show(false)
  local emptyHousingWin = W_MODULE:Create("emptyHousingWin", frame, W_MODULE.TYPES.TITLE_BOX, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "large",
    title = GetUIText(COMMON_TEXT, "expedition_house"),
    [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = 15,
    valueAnchor = "LEFT"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 453,
    [W_MODULE.ATTRIBUTE.FIXED_HEIGHT] = 199
  })
  emptyHousingWin:AddAnchor("TOPLEFT", infomationWin, "BOTTOMLEFT", 0, 0)
  local emptyHousingWarning = emptyHousingWin:AddModule("emptyHousingWarning", W_MODULE.TYPES.TEXTBOX, {
    type = "period",
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "no_expedition_house_description")
  }, nil, false, {
    {
      myAnchor = "CENTER",
      targetAnchor = "CENTER",
      x = 0,
      y = 95
    }
  })
  emptyHousingWarning.style:SetFontSize(FONT_SIZE.LARGE)
  emptyHousingWarning.style:SetAlign(ALIGN_CENTER)
  emptyHousingWarning:SetAutoWordwrap(true)
  emptyHousingWarning:SetHeight(129)
  emptyHousingWin:Show(false)
  local buffWin = W_MODULE:Create("buffWin", frame, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, {
    titleInfo = {
      title = GetUIText(COMMON_TEXT, "expedition_buff_title")
    }
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 403,
    [W_MODULE.ATTRIBUTE.FIXED_HEIGHT] = 340,
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.CONTENT_HEIGHT] = 264,
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      24,
      22,
      10,
      22
    }
  })
  buffWin:AddAnchor("TOPLEFT", infomationWin, "TOPRIGHT", 0, 0)
  frame.buffWin = buffWin
  local expeditionWar = W_MODULE:Create("expeditionWar", frame, W_MODULE.TYPES.TITLE_BOX, {
    title = GetUIText(COMMON_TEXT, "expedition_my_battle_score")
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 403,
    [W_MODULE.ATTRIBUTE.FIXED_HEIGHT] = 87,
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      20,
      14,
      20,
      19
    }
  })
  expeditionWar:AddAnchor("TOPLEFT", buffWin, "BOTTOMLEFT", 0, 0)
  frame.expeditionWar = expeditionWar
  local expeditionWarBody = expeditionWar:CreateChildWidget("emptywidget", "body", 0, true)
  expeditionWarBody:SetExtent(363, 21)
  expeditionWar:AddBody(expeditionWarBody)
  local battleLabel = expeditionWar:CreateChildWidget("label", "battleLabel", 0, true)
  battleLabel:SetAutoResize(true)
  battleLabel:AddAnchor("LEFT", expeditionWarBody, 0, 0)
  battleLabel.style:SetAlign(ALIGN_LEFT)
  battleLabel.style:SetColorByKey("default")
  frame.battleLabel = battleLabel
  local battleCond = W_ICON.CreateTextBadge("badge", frame, {
    info = {
      possible = {
        text = GetUIText(COMMON_TEXT, "possible_expedition_battle"),
        colorKey = "blue"
      },
      doing = {
        text = GetUIText(COMMON_TEXT, "doing_expedition_battle"),
        colorKey = "red"
      },
      protecting = {
        text = GetUIText(COMMON_TEXT, "protecting_expedition_battle"),
        colorKey = "green"
      }
    }
  })
  battleCond:Set("possible")
  battleCond:AddAnchor("RIGHT", expeditionWarBody, 0, 0)
  frame.battleCond = battleCond
  local battleRemain = expeditionWar:CreateChildWidget("label", "battleRemain", 0, true)
  battleRemain:SetAutoResize(true)
  battleRemain:AddAnchor("RIGHT", battleCond, "LEFT", 0, 0)
  battleRemain.style:SetAlign(ALIGN_LEFT)
  battleRemain.style:SetColorByKey("blue")
  frame.battleRemain = battleRemain
  local bottomButtons = W_MODULE:Create("bottomButtons", frame, W_MODULE.TYPES.BUTTON_SET)
  bottomButtons:AddButton("expeditionBuffButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    text = GetCommonText("expedition_buff"),
    enable = true
  })
  bottomButtons:AddButton("historyButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    text = GetCommonText("expedition_history"),
    enable = true
  })
  bottomButtons:AddButton("disableProtectButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    text = GetCommonText("expedition_my_disable_protect"),
    enable = true
  })
  bottomButtons:AddButton("expeditionPortalButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    text = GetCommonText("expedition_portal_button"),
    enable = true
  })
  bottomButtons:AddButton("guildFunctionsButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    text = GetCommonText("expedition_func_title"),
    enable = true
  })
  bottomButtons:AddButton("memoButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    text = GetCommonText("expedition_my_memo"),
    enable = true
  })
  bottomButtons:SetWidth(parent:GetWidth())
  bottomButtons:AddAnchor("BOTTOM", parent, 0, 0)
  frame.bottomButtons = bottomButtons
  frame.expeditionBuffButton = bottomButtons:GetButton("expeditionBuffButton")
  frame.historyButton = bottomButtons:GetButton("historyButton")
  frame.disableProtectButton = bottomButtons:GetButton("disableProtectButton")
  frame.disableProtectButton:Show(false)
  frame.memoButton = bottomButtons:GetButton("memoButton")
  frame.guildFunctionsButton = bottomButtons:GetButton("guildFunctionsButton")
  frame.expeditionPortalButton = bottomButtons:GetButton("expeditionPortalButton")
end
