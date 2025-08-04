local MakeExpeditionInstanceMemberTooltip = function(members)
  local name = ""
  local str = ""
  local tooltip = ""
  for i = 1, #members do
    if members[i].name ~= nil then
      name = F_TEXT.SetColonFormat(string.format("%s %d", X2Locale:LocalizeUiText(EXPEDITION_TEXT, "expedition_member"), i), members[i].name)
    else
      name = F_TEXT.SetColonFormat(string.format("%s %d", X2Locale:LocalizeUiText(EXPEDITION_TEXT, "expedition_member"), i), GetCommonText("invalid_sextant"))
    end
    if members[i].status ~= EIMS_END then
      name = string.format("%s%s|r", F_COLOR.GetColor("red", true), name)
    end
    if i == 1 then
      tooltip = name
    else
      tooltip = F_TEXT.SetEnterString(tooltip, name)
    end
  end
  return tooltip
end
function CreateExpeditionHistoryWindow(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800), 556)
  window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_history"))
  window:AddAnchor("CENTER", parent, 0, 0)
  local tab = W_TAB.CreateTab("tab", window)
  tab:AddTabs({
    GetUIText(COMMON_TEXT, "management"),
    GetUIText(WINDOW_TITLE_TEXT, "store"),
    locale.common.combat,
    GetUIText(COMMON_TEXT, "instance_entrance_title")
  })
  tab:RemoveAllAnchors()
  tab:SetWidth(window:GetWidth() - MARGIN.WINDOW_SIDE * 2)
  local guide = W_ICON.CreateGuideIconWidget(tab, "guide", GetUIText(COMMON_TEXT, "expedition_history_max_count_tip"))
  guide:AddAnchor("TOPRIGHT", tab, 0, 6)
  local rowCount = 10
  local managementListctrl = W_MODULE:Create("listCtrl", tab.window[EHP_MANAGEMENT], W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = rowCount,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 173,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "common_target"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          subItem.style:SetEllipsis(true)
          subItem:SetInset(5, 0, 5, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            if data.managementType == EMT_RANK_REWARD then
              subItem:SetText(GetUIText(COMMON_TEXT, "expedition_system_manager"))
            else
              subItem:SetText(data.memberName)
            end
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 176,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "list_entry"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            local texts = {
              [EMT_BUFF] = GetUIText(COMMON_TEXT, "expedition_buff"),
              [EMT_QUEST] = GetUIText(COMMON_TEXT, "expedition_today_quest")
            }
            if data.managementType == EMT_RANK_REWARD then
              local rewardInfo = data.rewardInfo
              if rewardInfo ~= nil then
                subItem:SetText(rewardInfo.name or "")
              else
                subItem:SetText("")
              end
            else
              subItem:SetText(texts[data.managementType] or "")
            end
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 186,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "detail_info"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            if data.managementType == EMT_BUFF then
              local buffInfo = data.buffInfo
              if buffInfo ~= nil then
                subItem:SetText(string.format("%s, %s", buffInfo.name, GetUIText(TOOLTIP_TEXT, "skill_level", tostring(buffInfo.grade))))
              end
            elseif data.managementType == EMT_QUEST then
              subItem:SetText(GetUIText(COMMON_TEXT, "today_assignment_reset_title"))
            elseif data.managementType == EMT_RANK_REWARD then
              local rewardInfo = data.rewardInfo
              if rewardInfo ~= nil then
                subItem:SetText(GetUIText(COMMON_TEXT, "rank_reward", rewardInfo.tier))
              else
                subItem:SetText("")
              end
            end
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 110,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "contribution_title"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            if data.managementType == EMT_RANK_REWARD then
              subItem:SetText(F_TEXT.SetSignFormat(true, F_TEXT.SetCommaFormat(data.consumed_contribution_point, true)))
            else
              subItem:SetText(F_TEXT.SetSignFormat(false, F_TEXT.SetCommaFormat(data.consumed_contribution_point, true)))
            end
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 100,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "date"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(string.format("%d. %d. %d", data.usedTime.year, data.usedTime.month, data.usedTime.day))
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  tab:RegisterStack(EHP_MANAGEMENT, managementListctrl)
  local storeListctrl = W_MODULE:Create("listCtrl", tab.window[EHP_STORE], W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = rowCount,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 173,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(EXPEDITION_TEXT, "expedition_member"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          subItem.style:SetEllipsis(true)
          subItem:SetInset(5, 0, 5, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(data.memberName)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 245,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "used_place"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(data.itemName)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 110,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "the_number_of"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(tostring(data.stack))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 117,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "consumed_contribution_point"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(F_TEXT.SetCommaFormat(data.consumed_contribution_point, true))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 100,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "date"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(string.format("%d. %d. %d", data.purchaseTime.year, data.purchaseTime.month, data.purchaseTime.day))
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  tab:RegisterStack(EHP_STORE, storeListctrl)
  local combatListctrl = W_MODULE:Create("listCtrl", tab.window[EHP_WAR], W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = rowCount,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 425,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(NATION_TEXT, "expedition"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          subItem.style:SetEllipsis(true)
          subItem:SetInset(5, 0, 5, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(data.name)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 160,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_war_result"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            if data.result == "win" then
              subItem.style:SetColorByKey("blue")
            elseif data.result == "lose" then
              subItem.style:SetColorByKey("red")
            else
              subItem.style:SetColorByKey("default")
            end
            subItem:SetText(GetUIText(COMMON_TEXT, data.result))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 160,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "date"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            if data.today then
              subItem:SetText(string.format("%02d:%02d", data.hour, data.min))
            else
              subItem:SetText(string.format("%d. %d. %d", data.year, data.month, data.day))
            end
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  tab:RegisterStack(EHP_WAR, combatListctrl)
  local instanceListctrl = W_MODULE:Create("listCtrl", tab.window[EHP_INSTANCE], W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = rowCount,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 239,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "instance_entrance_title"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          subItem.style:SetEllipsis(true)
          subItem:SetInset(5, 0, 5, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(data.instanceName)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 200,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(EXPEDITION_TEXT, "instance_participants"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local memberIcon = subItem:CreateDrawable(TEXTURE_PATH.PEOPLE, "people", "overlay")
          memberIcon:AddAnchor("CENTER", subItem, -memberIcon:GetWidth() / 2, 0)
          subItem.memberIcon = memberIcon
          local memberCount = subItem:CreateChildWidget("label", "memberCount", 0, true)
          memberCount:AddAnchor("LEFT", memberIcon, "RIGHT", 5, 0)
          memberCount.style:SetAlign(ALIGN_LEFT)
          memberCount.style:SetColorByKey("default")
          memberCount:SetAutoResize(true)
          memberCount:SetHeight(FONT_SIZE.MIDDLE)
          subItem.memberCount = memberCount
          local function OnEnter(self)
            if self.tip == nil or self.tip == "" then
              return
            end
            if self.tipNameCache == true and self.historyId ~= nil then
              local infos = X2Faction:GetExpeditionInstanceHistoryMemberInfos(self.historyId)
              if infos ~= nil and infos.members ~= nil then
                self.tip = MakeExpeditionInstanceMemberTooltip(infos.members)
                self.tipNameCache = infos.activeNameCache
              end
            end
            SetTooltip(self.tip, self)
          end
          subItem.memberCount:SetHandler("OnEnter", OnEnter)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            local members = data.members
            if members ~= nil then
              local tooltip = MakeExpeditionInstanceMemberTooltip(members)
              subItem.memberCount.tip = tooltip
              subItem.memberCount.tipNameCache = data.activeNameCache
              subItem.memberCount:SetText(tostring(#members))
            end
            subItem.memberCount.historyId = data.historyId
            subItem.memberIcon:Show(true)
          else
            subItem.memberIcon:Show(false)
            subItem.memberCount:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 200,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_war_result"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            local scoreText = F_TEXT.SetCommaFormat(data.score, true)
            if data.score >= 0 then
              scoreText = F_TEXT.SetSignFormat(true, scoreText)
            end
            if data.playResult == VS_WIN then
              subItem.style:SetColorByKey("blue")
              subItem:SetText(string.format("%s (%s)", GetCommonText("win"), scoreText))
            elseif data.playResult == VS_LOSE then
              subItem.style:SetColorByKey("red")
              subItem:SetText(string.format("%s (%s)", GetCommonText("lose"), scoreText))
            else
              subItem.style:SetColorByKey("dark_gray")
              subItem:SetText(string.format("%s (%s)", GetCommonText("draw"), scoreText))
            end
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 106,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "date"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            if data.today then
              subItem:SetText(string.format("%02d:%02d", data.hour, data.min))
            else
              subItem:SetText(string.format("%d.%d.%d", data.year, data.month, data.day))
            end
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  tab:RegisterStack(EHP_INSTANCE, instanceListctrl)
  tab:ApplyAutoHeightByStack()
  window:RegisterStack(tab)
  window:ApplyAutoHeightByStack()
  function tab:OnTabChangedProc(selected)
    X2Faction:RequestExpeditionHistory(selected)
  end
  function window:ShowProc()
    X2Faction:RequestExpeditionHistory(tab:GetSelectedTab())
  end
  local function FillResult(type, result)
    local target
    if type == EHP_MANAGEMENT then
      target = managementListctrl
    elseif type == EHP_STORE then
      target = storeListctrl
    elseif type == EHP_WAR then
      target = combatListctrl
    elseif type == EHP_INSTANCE then
      target = instanceListctrl
    end
    if target == nil then
      return
    end
    target:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = result
    })
  end
  local events = {
    EXPEDITION_HISTORY = function(type)
      if not window:IsVisible() then
        return
      end
      local historyData = X2Faction:GetExpeditionHistory(type)
      FillResult(type, historyData)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
