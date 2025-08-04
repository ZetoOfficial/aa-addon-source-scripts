local SetViewOfHeroMissionTab = function(tabWindow)
  local factionCombobox = CreateHeroFactionCombobox("factionCombobox", tabWindow, X2Hero:GetRankFactions())
  local guide = W_ICON.CreateGuideIconWidget(tabWindow)
  guide:AddAnchor("TOPRIGHT", tabWindow, 0, 13)
  local OnEnter = function(self)
    SetTargetAnchorTooltip(GetUIText(COMMON_TEXT, "hero_mission_tooltip"), "TOPRIGHT", self, "TOPLEFT", 0, 0)
  end
  guide:SetHandler("OnEnter", OnEnter)
  local period = W_ETC.CreatePeriodWidget("period", tabWindow, "RIGHT")
  period:ShowStatusIcon(false)
  period:AddAnchor("TOPRIGHT", guide, "TOPLEFT", -2, 4)
  local blueColor = F_COLOR.GetColor("blue", true)
  local CommonLayoutFunc = function(subItem, row, listCtrl)
    subItem.style:SetColorByKey("default")
  end
  local scrollListCtrl = W_MODULE:Create("scrollListCtrl", tabWindow, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 4,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 130,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 230,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "hero_rank"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local gradeIcon = subItem:CreateDrawable("ui/hero/condition_icon.dds", "level_01", "background")
          gradeIcon:AddAnchor("TOP", subItem, 0, 15)
          subItem.gradeIcon = gradeIcon
          local badge = W_ICON.CreateHeroGradeTextBadge("badge", subItem)
          badge:AddAnchor("BOTTOM", gradeIcon, 0, 3)
          subItem.badge = badge
          local width = subItem:GetWidth()
          local offset = 5
          local name = CreateCacheCharacterNameLabel("name", subItem)
          name:SetExtent(width, FONT_SIZE.LARGE)
          name.style:SetAlign(ALIGN_CENTER)
          name.style:SetFontSize(FONT_SIZE.LARGE)
          name.style:SetColorByKey("middle_title")
          name:AddAnchor("TOP", gradeIcon, "BOTTOM", 0, 10)
          subItem.name = name
          local expedition = subItem:CreateChildWidget("textbox", "expedition", 0, true)
          expedition:SetAutoResize(true)
          expedition:SetExtent(width, FONT_SIZE.MIDDLE)
          expedition:AddAnchor("TOP", name, "BOTTOM", 0, 5)
          expedition.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.name:SetValue(data.nameCacheQueryId, data.name)
            subItem.expedition:SetText(data.expedition or "")
            local grade = 5 - data.grade
            subItem.gradeIcon:SetVisible(true)
            subItem.gradeIcon:SetTextureInfo(string.format("level_0%d", grade))
            subItem.badge:Show(true)
            subItem.badge:Set(string.format("grade_0%d", grade))
          else
            subItem.name:ClearValue()
            subItem.expedition:SetText("")
            subItem.gradeIcon:SetVisible(false)
            subItem.badge:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 320,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "hero_mission_quest_status"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = CommonLayoutFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local str = ""
            if data.todayQuests ~= nil then
              for i, v in ipairs(data.todayQuests) do
                str = F_TEXT.SetEnterString(str, string.format("%s %s(%s)|r", v.name, blueColor, F_TEXT.SetSlashFormat(v.curValue, v.targetCount)))
              end
            end
            subItem:SetText(str)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 190,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "hero_mission_activity_status"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = CommonLayoutFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local score = data.score or 0
            local maxScore = data.maxScore or 0
            local str = GetUIText(COMMON_TEXT, "hero_bonus_leadership_condition", tostring(maxScore))
            str = F_TEXT.SetEnterString(str, string.format("%s(%s)|r", blueColor, F_TEXT.SetSlashFormat(score, maxScore)))
            local orderCount = data.mobilizationOrderCount or 0
            local maxOrderCount = data.maxMobilizationOrderCount or 0
            str = F_TEXT.SetEnterString(str, GetUIText(COMMON_TEXT, "hero_bonus_mobilization_order_condition", tostring(maxOrderCount)))
            str = F_TEXT.SetEnterString(str, string.format("%s(%s)|r", blueColor, F_TEXT.SetSlashFormat(orderCount, maxOrderCount)))
            subItem:SetText(str)
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  scrollListCtrl:AddAnchor("TOPLEFT", factionCombobox, "BOTTOMLEFT", 0, 15)
  local modalLoadingWindow = CreateLoadingTextureSet(tabWindow)
  modalLoadingWindow:AddAnchor("TOPLEFT", scrollListCtrl, -MARGIN.WINDOW_SIDE, 0)
  modalLoadingWindow:AddAnchor("BOTTOMRIGHT", scrollListCtrl, MARGIN.WINDOW_SIDE, 0)
end
function CreateHeroMissionTab(tabWindow)
  SetViewOfHeroMissionTab(tabWindow)
  local comboBox = tabWindow.factionCombobox
  function comboBox:SelectedProc()
    local selFactionId = self:GetSelFactionId()
    if selFactionId == nil or selFactionId == 0 then
      tabWindow:ScoreUpdated(0)
      return
    end
    tabWindow:WaitPage(true)
    X2Hero:RequestFactionScores(selFactionId)
  end
  function tabWindow:FillPeriod()
    local periodInfo = X2Hero:GetActivedHeroPeriod(HERO_PERIOD_SCHEDULE)
    if periodInfo ~= nil then
      local periodStr = locale.common.from_to(locale.time.GetDateToDateFormat(periodInfo.periodStart, startFilter), locale.time.GetDateToDateFormat(periodInfo.periodEnd, endFilter))
      local str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "activity_period"), periodStr)
      tabWindow.period:SetPeriod(str, true)
    end
  end
  function tabWindow:ScoreUpdated(factionID)
    tabWindow:WaitPage(false)
    local scrollListCtrl = tabWindow.scrollListCtrl
    local scores = X2Hero:GetFactionScores(factionID)
    if scores == nil then
      scrollListCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
    end
    table.sort(scores, function(left, right)
      return left.ranking < right.ranking
    end)
    scrollListCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = scores
    })
  end
end
