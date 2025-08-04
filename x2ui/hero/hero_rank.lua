local SetViewOfHeroRankTab = function(tabWindow)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local contentWidth = tabWindow:GetWidth()
  local factionCombobox = CreateHeroFactionCombobox("factionCombobox", tabWindow, X2Hero:GetRankFactions())
  local period = W_ETC.CreatePeriodWidget("period", tabWindow, "RIGHT")
  period:ShowStatusIcon(false)
  period:AddAnchor("TOPRIGHT", tabWindow, 0, 17)
  local myCurRecord = tabWindow:CreateChildWidget("label", "myCurRecord", 0, true)
  myCurRecord:SetHeight(FONT_SIZE.LARGE)
  myCurRecord:SetAutoResize(true)
  myCurRecord:AddAnchor("TOPRIGHT", period, "BOTTOMRIGHT", 0, MARGIN.WINDOW_SIDE / 2)
  myCurRecord.style:SetFontSize(FONT_SIZE.LARGE)
  myCurRecord.style:SetColorByKey("blue")
  local columnInfo = {
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 80,
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(RANKING_TEXT, "placing"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        local row = subItem:GetParent()
        if data then
          ChangeColorSubItemRelatedHero(subItem, data.isAbstention, data.myInfo)
          subItem:SetText(tostring(data.rank))
          local candidateCount = X2Hero:GetHeroCandidateCount()
          local colorKey = candidateCount >= data.rank and "brown_3" or "gray_30"
          row:ShowRowBackground(true)
          row:ChangeColorRowBackground(colorKey)
        else
          row:ShowRowBackground(false)
          subItem:SetText("")
        end
      end
    }
  }
  table.insert(columnInfo, GetNameColumnInfoRelatedHero(250))
  table.insert(columnInfo, GetLeadershipPointColumnInfoRelatedHero())
  table.insert(columnInfo, GetExpeidtionColumnInfoRelatedHero(250))
  local scrollListCtrl = W_MODULE:Create("listCtrl", tabWindow, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 20,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = columnInfo
  })
  scrollListCtrl:AddAnchor("TOPRIGHT", myCurRecord, "BOTTOMRIGHT", 0, MARGIN.WINDOW_SIDE / 2)
  tabWindow.scrollListCtrl = scrollListCtrl
  local message = tabWindow:CreateChildWidget("textbox", "message", 0, true)
  message:SetExtent(contentWidth, FONT_SIZE.MIDDLE)
  message:AddAnchor("TOP", scrollListCtrl, "BOTTOM", 0, 15)
  message.style:SetColorByKey("default")
  local modalLoadingWindow = CreateLoadingTextureSet(tabWindow)
  modalLoadingWindow:AddAnchor("TOPLEFT", scrollListCtrl, -sideMargin + 1, 0)
  modalLoadingWindow:AddAnchor("BOTTOMRIGHT", scrollListCtrl, sideMargin + -3, 0)
end
function CreateHeroRankTab(tabWindow)
  SetViewOfHeroRankTab(tabWindow)
  local comboBox = tabWindow.factionCombobox
  local myCurRecord = tabWindow.myCurRecord
  local OnEnter = function(self)
    local str = string.format([[
%s
%s]], F_TEXT.SetSlashFormat(GetUIText(COMMON_TEXT, "hero_rank_period_of_leadership_point"), GetUIText(COMMON_TEXT, "accumulated_leadership_point")), GetUIText(COMMON_TEXT, "hero_rank_my_cur_record_tooltip"))
    SetTooltip(str, self)
  end
  myCurRecord:SetHandler("OnEnter", OnEnter)
  local function GetComboboxSelFactionId(selIdx)
    return comboBox.factionId[selIdx]
  end
  function comboBox:SelectedProc()
    local selFactionId = self:GetSelFactionId()
    if selFactionId == nil and selFactionId == 0 then
      return
    end
    tabWindow:WaitPage(true)
    X2Hero:RequestRankData(selFactionId)
  end
  local function FillUpperSection()
    local schedule = X2Hero:GetScheduleInfo()
    local scoreTable = X2Hero:GetMyScore()
    myCurRecord:SetText(F_TEXT.SetColonFormat(GetUIText(RANKING_TEXT, "my_cur_record"), F_TEXT.SetSlashFormat(scoreTable.score, scoreTable.leadership)))
    if schedule == nil then
      return
    end
    local startFilter = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
    local endFilter = FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
    local str = F_TEXT.SetColonFormat(GetUIText(HERO_TEXT, "schedule"), locale.common.from_to(locale.time.GetDateToDateFormat(schedule._start, startFilter), locale.time.GetDateToDateFormat(schedule._end, endFilter)))
    tabWindow.period:SetPeriod(str, true, false)
  end
  FillUpperSection()
  function tabWindow:RankDataRetrieved(factionID)
    tabWindow:WaitPage(false)
    FillUpperSection()
    local datas = X2Hero:GetRankingData(factionID)
    ReplenishInfoRelatedHero(datas)
    tabWindow.scrollListCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
  end
  local function FillBottomSection()
    tabWindow.message:SetText("")
    local heroPeriod = X2Hero:GetActivedHeroPeriod(LEADERSHIP_RANK_SCHEDULE)
    if heroPeriod ~= nil then
      local candidateCount = X2Hero:GetHeroCandidateCount()
      local startFilter = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR
      local endFilter = FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR
      local str = string.format("%s", locale.common.from_to(locale.time.GetDateToDateFormat(heroPeriod.periodStart, startFilter), locale.time.GetDateToDateFormat(heroPeriod.periodEnd, endFilter)))
      tabWindow.message:SetText(GetUIText(HERO_TEXT, "hero_rule_desc", tostring(candidateCount), str))
      tabWindow.message:SetHeight(tabWindow.message:GetTextHeight())
    end
  end
  FillBottomSection()
  function tabWindow:SeasonUpdated()
    FillUpperSection()
    FillBottomSection()
  end
end
