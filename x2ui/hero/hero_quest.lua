local CreateHeroBonusDescWindow = function(id, parent, myBonusInfo)
  local window = CreateWindow(id, parent)
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600))
  window:SetTitle(GetUIText(COMMON_TEXT, "hero_bonus_desc"))
  window:EnableHidingIsRemove(true)
  local guide = W_ICON.CreateGuideIconWidget(window)
  guide:AddAnchor("TOPRIGHT", window, -50, 5)
  local function OnEnterGuide()
    SetTooltip(GetCommonText("hero_bonus_tooltip"), guide)
  end
  guide:SetHandler("OnEnter", OnEnterGuide)
  local CommonLayoutFunc = function(subItem, row, listCtrl)
    subItem.style:SetFontSize(FONT_SIZE.SMALL)
    subItem.style:SetColorByKey("default")
    subItem:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
  end
  local scrollListCtrl = W_MODULE:Create("scrollListCtrl", window, W_MODULE.TYPES.LISTCTRL, {
    [W_MODULE.ATTRIBUTE.DATA] = X2Hero:GetHeroBonus()
  }, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 3,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 95,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 95,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "achievement_reward"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local itemIcon = CreateIconButton("itemIcon", subItem, "constant")
          itemIcon:AddAnchor("CENTER", subItem, 0, 0)
          subItem.itemIcon = itemIcon
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data then
            local deliveredInfo = data.item
            row:ChangeColorRowBackground(string.format("grade_%d", deliveredInfo.grade))
            row:ShowRowBackground(true)
            if deliveredInfo ~= nil then
              local itemInfo = X2Item:GetItemInfoByType(deliveredInfo.type, deliveredInfo.grade)
              subItem.itemIcon:Show(true)
              subItem.itemIcon:SetInfo(itemInfo)
              subItem.itemIcon:SetStack(deliveredInfo.count)
            else
              subItem.itemIcon:Show(false)
            end
          else
            row:ShowRowBackground(false)
            subItem.itemIcon:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 240,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "hero_bonus_quest_conditon"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = CommonLayoutFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local str = ""
            if data.todayQuests ~= nil then
              for i, v in ipairs(data.todayQuests) do
                str = F_TEXT.SetEnterString(str, string.format("%s %s(%s)|r", v.name, F_COLOR.GetColor("blue", true), F_TEXT.SetSlashFormat(v.curValue, v.targetCount)))
              end
            end
            subItem:SetText(str)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 200,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "hero_bonus_conditon"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = CommonLayoutFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local str = GetUIText(COMMON_TEXT, "hero_bonus_leadership_condition", tostring(data.leadershipPoint))
            str = F_TEXT.SetEnterString(str, GetUIText(COMMON_TEXT, "hero_bonus_mobilization_order_condition", tostring(data.mobilizationOrderCount)))
            subItem:SetText(str)
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  window:RegisterStack(scrollListCtrl)
  local layoutSet = GetLayoutSetHero()
  local headerTable = W_MODULE:Create("headerTable", window, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = layoutSet.questRewardLeftPresetWidth
  })
  window:RegisterStack(headerTable)
  headerTable:AddRow("leadershipPoint", {
    title = {
      string = GetUIText(COMMON_TEXT, "hero_bonus_cur_leadership_point"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "hero_bonus_cur_leadership_point_tip")
    },
    value = {
      string = string.format("|sd%s;", myBonusInfo.leadershipPoint)
    }
  })
  headerTable:AddRow("orderCount", {
    title = {
      string = GetUIText(COMMON_TEXT, "hero_bonus_cur_mobilization_order_count")
    },
    value = {
      string = myBonusInfo.mobilizationOrderCount
    }
  })
  local heroBonusExplain = W_MODULE:Create("textbox", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("hero_bonus_explain")
  })
  window:RegisterStack(heroBonusExplain)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  return window
end
function CreateHeroQuestTab(parent)
  local heroBonusDescWnd
  local topSection = W_MODULE:Create("topSection", parent, W_MODULE.TYPES.TITLE_BOX, {
    title = GetUIText(COMMON_TEXT, "activity_period")
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 760
  })
  local bodyFrame = topSection:CreateChildWidget("emptywidget", "bodyFrame", 0, false)
  local period = W_ETC.CreatePeriodWidget("period", parent, "RIGHT")
  period:ShowStatusIcon(false)
  period:AddAnchor("LEFT", bodyFrame, 0, 0)
  parent.period = period
  local heroBonusDescBtn = parent:CreateChildWidget("button", "heroBonusDescBtn", 0, true)
  heroBonusDescBtn:SetText(GetUIText(COMMON_TEXT, "hero_bonus_desc"))
  heroBonusDescBtn:SetStyle("text_default")
  heroBonusDescBtn:AddAnchor("RIGHT", bodyFrame, 0, 0)
  bodyFrame:SetExtent(720, heroBonusDescBtn:GetHeight())
  topSection:AddBody(bodyFrame)
  topSection:AddAnchor("TOP", parent, 0, 8)
  if not X2Player:GetFeatureSet().heroBonus then
    heroBonusDescBtn:Show(false)
  end
  local function heroBonusDescBtnFunc()
    local myBonusInfo = X2Hero:GetMyHeroBonusInfo()
    if myBonusInfo == nil then
      return
    end
    if heroBonusDescWnd == nil then
      heroBonusDescWnd = CreateHeroBonusDescWindow("heroBonusDescWnd", "UIParent", myBonusInfo)
      heroBonusDescWnd:Show(true)
      heroBonusDescWnd:AddAnchor("CENTER", "UIParent", 0, 0)
      parent.heroBonusDescWnd = heroBonusDescWnd
      local function OnHide()
        heroBonusDescWnd = nil
        parent.heroBonusDescWnd = nil
      end
      heroBonusDescWnd:SetHandler("OnHide", OnHide)
    else
      heroBonusDescWnd:Show(not heroBonusDescWnd:IsVisible())
    end
  end
  ButtonOnClickHandler(heroBonusDescBtn, heroBonusDescBtnFunc)
  local assignDesc = CreateTodayAssignDescWnd("assignDesc", parent, TADT_HERO)
  assignDesc:AddAnchor("TOPLEFT", topSection, "BOTTOMLEFT", 0, 8)
  local assignList = CreateCommonTodayAssignmentListWnd("assignList", parent, assignDesc, TADT_HERO)
  local function UpdateBottomFunc(todayType)
    local updateInfo = {autoAcceptBtnState = false}
    updateInfo.autoAcceptBtnState = X2Achievement:IsPossibleTodayAssignmentAllAccept(todayType)
    assignList:UpdateBottomInfo(updateInfo)
  end
  assignList.listWnd:RegistBottomUpdateFunc(UpdateBottomFunc)
  function parent:ToggleWithQuest(qType)
    assignList:ToggleWithQuest(qType, TADT_HERO)
  end
  function parent:Update(force)
    if force == true or parent:IsVisible() == true then
      assignList:Update()
      local periodInfo = X2Hero:GetActivedHeroPeriod(HERO_PERIOD_SCHEDULE)
      if periodInfo ~= nil then
        local periodStr = locale.common.from_to(locale.time.GetDateToDateFormat(periodInfo.periodStart, startFilter), locale.time.GetDateToDateFormat(periodInfo.periodEnd, endFilter))
        parent.period:SetPeriod(periodStr, true)
      end
    end
  end
  function parent:RefreshTab()
    parent:Update(true)
  end
  local todayAssignmentEvents = {
    UPDATE_TODAY_ASSIGNMENT = function()
      parent:Update(false)
    end,
    LEVEL_CHANGED = function(_, stringId)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      parent:Update(false)
    end,
    QUEST_CONTEXT_UPDATED = function(qType, status)
      if X2Achievement:IsTodayAssignmentQuest(TADT_HERO, qType) == true and status == "updated" then
        parent:Update(false)
      end
    end,
    ADDED_ITEM = function()
      parent:Update(false)
    end,
    REMOVED_ITEM = function()
      parent:Update(false)
    end
  }
  parent:SetHandler("OnEvent", function(this, event, ...)
    todayAssignmentEvents[event](...)
  end)
  RegistUIEvent(parent, todayAssignmentEvents)
end
