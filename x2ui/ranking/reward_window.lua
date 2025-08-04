local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
function CreateRewardWindow(id, parent)
  local window = CreateWindow(id, parent)
  window:Show(false)
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  window:SetCloseOnEscape(true)
  window:SetSounds("ranking_reward")
  window:SetTitle(locale.ranking.reward)
  local divisionWidget = UIParent:CreateWidget("emptyWidget", "divisions", window)
  divisionWidget:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350) - sideMargin * 2, 28)
  local divisionLabel = divisionWidget:CreateChildWidget("label", "divisionLabel", 0, true)
  divisionLabel:SetExtent(70, divisionWidget:GetHeight())
  divisionLabel:AddAnchor("TOPLEFT", divisionWidget, 0, 0)
  divisionLabel.style:SetColorByKey("default")
  divisionLabel:SetText(GetUIText(COMMON_TEXT, "ranking_reward_division"))
  local divisionCombo = W_CTRL.CreateComboBox("divisionCombo", divisionWidget)
  divisionCombo:SetWidth(divisionWidget:GetWidth() - divisionLabel:GetWidth() - sideMargin)
  divisionCombo:AddAnchor("LEFT", divisionLabel, "RIGHT", 0, 0)
  function divisionCombo:SetComboItem(rankType)
    local divisions = X2Rank:GetRankRewardDivisions(rankType)
    if divisions == nil or #divisions <= 0 then
      return
    end
    self.divisions = {}
    local datas = {}
    for i = 1, #divisions do
      local data = {
        text = X2World:IsDivision(divisions[i].division) and GetUIText(COMMON_TEXT, "ranking_division_global") or X2World:GetCurrentWorldName(),
        value = i
      }
      table.insert(datas, data)
      self.divisions[i] = divisions[i].division
    end
    self:AppendItems(datas, false)
  end
  function divisionCombo:SelectedProc(index)
    local rewards = X2Rank:GetRankRewards(curRankType, self.divisions[index])
    window:FillRewardInfo(rewards)
  end
  window:RegisterStack(divisionWidget)
  local scrollList = W_MODULE:Create("scrollList", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 4,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_middle",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_middle",
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 112,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.ranking.rank,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local icon = subItem:CreateImageDrawable(TEXTURE_PATH.RANKING_GRADE, "overlay")
          icon:AddAnchor("CENTER", subItem, 0, -10)
          subItem.icon = icon
          local gradeText = subItem:CreateChildWidget("textbox", "gradeText", 0, true)
          gradeText:SetWidth(subItem:GetWidth() - 10)
          gradeText:AddAnchor("TOP", subItem.icon, "BOTTOM", 0, 5)
          gradeText.style:SetFontSize(FONT_SIZE.SMALL)
          gradeText.style:SetColorByKey("gray")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data then
            row:ChangeColorRowBackground(string.format("grade_%d", 12 - (data.grade - 1)))
            row:ShowRowBackground(true)
            SetRankingGradeDataFunc(nil, subItem.icon, data.grade)
            local str = string.format("%s %s", locale.common.from_to(data._begin, data._end), locale.ranking.placing)
            subItem.gradeText:SetText(str)
            subItem.gradeText:SetHeight(subItem.gradeText:GetTextHeight())
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 158,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.ranking.reward,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local itemIcon = CreateIconButton("itemIcon", subItem, "constant")
          itemIcon:AddAnchor("CENTER", subItem, 0, 0)
          subItem.itemIcon = itemIcon
          local pointText = subItem:CreateChildWidget("textbox", "pointText", 0, true)
          pointText:SetWidth(subItem:GetWidth() - 10)
          pointText:AddAnchor("RIGHT", subItem, -40, 0)
          pointText.style:SetAlign(ALIGN_RIGHT)
          pointText.style:SetFontSize(FONT_SIZE.LARGE)
          pointText.style:SetColorByKey("default")
          pointText:SetText("")
          subItem.pointText = pointText
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if data.rankKind == RK_EXPEDITION_INSTANCE_RATING then
              subItem.pointText:SetText(F_MONEY:GetCostStringByCurrency(data.rewardCurrency, data.rewardCurrencyAmount))
              subItem.pointText:Show(true)
              subItem.itemIcon:Show(false)
            else
              local itemInfo = X2Item:GetItemInfoByType(data.rewardItem, data.itemGrade)
              subItem.itemIcon:SetInfo(itemInfo)
              subItem.itemIcon:SetStack(data.count)
              subItem.itemIcon:Show(true)
              subItem.pointText:Show(false)
            end
          else
            subItem.itemIcon:Show(false)
            subItem.pointText:Show(false)
          end
        end
      }
    }
  })
  function window:FillRewardInfo(rewardInfo)
    local rewards = {}
    for i = 1, #rewardInfo do
      table.insert(rewards, rewardInfo[i])
    end
    scrollList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = rewards
    })
  end
  window:RegisterStack(scrollList, 10)
  local provisionDay = W_MODULE:Create("provisionDay", window, W_MODULE.TYPES.TEXTBOX, nil)
  window:RegisterStack(provisionDay)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("okButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.common.ok,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  function window:SetReward(rankType)
    curRankType = rankType
    divisionCombo:SetComboItem(rankType)
    divisionCombo:Select(1)
    local rankKind = X2Rank:GetRankKind(rankType)
    local seasonoffDate = X2Rank:GetRankSeasonOffDate(rankType)
    local filter = rankLocale.timeFilter.reward
    local str = locale.time.GetDateToDateFormat(seasonoffDate, filter)
    self.provisionDay:SetData({
      [W_MODULE.ATTRIBUTE.TEXT] = locale.ranking.rewardProvisionDay(str, rankKind)
    })
  end
  return window
end
