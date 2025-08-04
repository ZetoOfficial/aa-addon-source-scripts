local SetViewOfHeroElectionWindow = function(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = CreateWindow(id, parent)
  window:SetTitle(GetUIText(COMMON_TEXT, "hero_vote"))
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800), 745)
  window:EnableHidingIsRemove(true)
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  local contentWidth = window:GetWidth() - sideMargin * 2
  local upperSection = window:CreateChildWidget("emptywidget", "upperSection", 0, true)
  upperSection:SetExtent(contentWidth, 65)
  window:RegisterStack(upperSection)
  local serverName = upperSection:CreateChildWidget("label", "serverName", 0, true)
  serverName:SetExtent(contentWidth, FONT_SIZE.LARGE)
  serverName:AddAnchor("TOPLEFT", upperSection, 0, 0)
  serverName.style:SetAlign(ALIGN_LEFT)
  serverName.style:SetColorByKey("default")
  local offset = 17
  local factionName = upperSection:CreateChildWidget("label", "factionName", 0, true)
  factionName:SetAutoResize(true)
  factionName:SetHeight(FONT_SIZE.LARGE)
  factionName:AddAnchor("BOTTOMLEFT", upperSection, 0, -offset)
  factionName.style:SetFontSize(FONT_SIZE.LARGE)
  factionName.style:SetColorByKey("blue")
  local iconKeys = {inProgress = "ongoing", ended = "waiting"}
  local period = W_ETC.CreatePeriodWidget("period", upperSection, "RIGHT", iconKeys)
  period:AddAnchor("BOTTOMRIGHT", upperSection, 0, -offset)
  upperSection.period = period
  local bg = CreateContentBackground(upperSection, "TYPE5", "brown")
  bg:AddAnchor("TOPLEFT", factionName, 0, -offset)
  bg:AddAnchor("BOTTOMRIGHT", upperSection, 0, 0)
  local REPUTATION_STATUS_ICONS = {
    nil,
    "icon_notgood",
    "icon_normal",
    "icon_good"
  }
  local REPUTATION_GRADE = {
    NO_INFO = 0,
    BAD = 1,
    NORMAL = 2,
    GOOD = 3
  }
  local checkCount = 0
  local columnInfo = {
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 80,
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(RANKING_TEXT, "placing"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          local row = subItem:GetParent()
          row:UpdateCheckbox({
            visible = not X2Hero:IsAlreadyVoted() and X2Hero:IsVoter(),
            enable = not data.isAbstention
          })
          ChangeColorSubItemRelatedHero(subItem, data.isAbstention, data.myInfo)
          subItem:SetText(tostring(data.rank))
        else
          subItem:SetText("")
        end
      end
    }
  }
  table.insert(columnInfo, GetNameColumnInfoRelatedHero(210))
  table.insert(columnInfo, GetLeadershipPointColumnInfoRelatedHero())
  table.insert(columnInfo, {
    [W_MODULE.ATTRIBUTE.WIDTH] = 80,
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "reputation"),
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
    [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
      local icon = subItem:CreateDrawable(TEXTURE_PATH.REPUTATION_STATUS, "icon_notgood", "overlay")
      icon:AddAnchor("CENTER", subItem, 0, 1)
      subItem.icon = icon
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data then
        subItem.icon:SetVisible(false)
        if data.isAbstention then
          return
        end
        local value = data.reputation
        if value == nil or valud == REPUTATION_GRADE.NO_INFO then
          return
        end
        local key = REPUTATION_STATUS_ICONS[value + 1]
        if key == nil then
          return
        end
        subItem.icon:SetVisible(true)
        subItem.icon:SetTextureInfo(key)
      else
        subItem.icon:SetVisible(false)
      end
    end
  })
  table.insert(columnInfo, GetExpeidtionColumnInfoRelatedHero(210))
  local scrollListCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 20,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.USE_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.USE_ALL_CHECKBOX] = false,
    [W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC] = function()
      local count = window.scrollListCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA_COUNT)
      window.buttonSet:UpdateButton("ok", {
        enable = not X2Hero:IsAlreadyVoted() and X2Hero:IsVoter() and count > 0 and count <= 2
      })
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = columnInfo
  })
  window:RegisterStack(scrollListCtrl)
  window.scrollListCtrl = scrollListCtrl
  local message = window:CreateChildWidget("textbox", "message", 0, true)
  message:SetExtent(contentWidth, FONT_SIZE.LARGE)
  message:SetAutoResize(true)
  message.style:SetFontSize(FONT_SIZE.LARGE)
  message.style:SetColorByKey("blue")
  window:RegisterStack(message, MARGIN.WINDOW_SIDE / 2)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  return window
end
local function CreateHeroElectionWindow(id, parent)
  local window = SetViewOfHeroElectionWindow(id, parent)
  local upperSection = window.upperSection
  local startFilter = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
  local endFilter = FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
  local function FillUpperSection()
    upperSection.serverName:SetText(X2World:GetCurrentWorldName())
    upperSection.factionName:SetText(X2Unit:GetTopLevelFactionName("player"))
    local periodInfo = X2Hero:GetElectionPeriod()
    if periodInfo == nil then
      return
    end
    local str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "election_period"), locale.common.from_to(locale.time.GetDateToDateFormat(periodInfo.periodStart, startFilter), locale.time.GetDateToDateFormat(periodInfo.periodEnd, endFilter)))
    upperSection.period:SetPeriod(str, X2Hero:IsElectionPeriod(), false)
  end
  local function FillLowerSection(activatedCount)
    if X2Hero:IsElectionPeriod() then
      local periodInfo = X2Hero:GetActivedHeroPeriod(HERO_VOTING_SCHEDULE)
      if periodInfo ~= nil then
        local periodStr = locale.common.from_to(locale.time.GetDateToDateFormat(periodInfo.periodStart, startFilter), locale.time.GetDateToDateFormat(periodInfo.periodEnd, endFilter))
        local str = GetUIText(COMMON_TEXT, "hero_election_rule", periodStr)
        window.message:SetText(str)
      end
      window.buttonSet:UpdateButton("ok", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "election"),
        enable = false,
        clickFunc = function()
          local function DialogHandler(wnd)
            local selected = {}
            local names = ""
            local checkedDatas = window.scrollListCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
            for i, v in ipairs(checkedDatas) do
              table.insert(selected, v.rank)
            end
            local rowCount = window.scrollListCtrl:GetRowCount()
            for i = 1, rowCount do
              local row = window.scrollListCtrl:GetRow(i)
              if row:GetChecked() then
                names = F_TEXT.SetEnterString(names, row.subItems[2].name:GetText())
              end
            end
            wnd:SetTitle(GetUIText(COMMON_TEXT, "vote_check"))
            local textData = {
              [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "hero_vote_dialog_content")
            }
            wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
            local titleBox = W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.TITLE_BOX, {
              title = GetCommonText("hero_list")
            })
            local nameModuel = titleBox:AddModule("names", W_MODULE.TYPES.TEXTBOX, {
              [W_MODULE.ATTRIBUTE.TEXT] = names
            })
            nameModuel.style:SetAlign(ALIGN_LEFT)
            wnd:RegisterStack(titleBox)
            function wnd:OkProc()
              X2Hero:RequestElection(selected)
            end
          end
          X2DialogManager:RequestDialog(DialogHandler, window:GetId())
        end
      })
    else
      local periodInfo = X2Hero:GetAbstainPeriod()
      if periodInfo ~= nil then
        local periodStr = locale.common.from_to(locale.time.GetDateToDateFormat(periodInfo.periodStart, startFilter), locale.time.GetDateToDateFormat(periodInfo.periodEnd, endFilter))
        local str = GetUIText(COMMON_TEXT, "hero_candidate_abstain_explain")
        str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "here_abstain_period"), periodStr))
        window.message:SetText(str)
      end
      local enable = X2Hero:IsCandidate()
      local tooltip = ""
      if activatedCount <= 2 then
        enable = false
        tooltip = GetUIText(COMMON_TEXT, "hero_candidate_abstain_rejected")
      end
      window.buttonSet:UpdateButton("ok", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "abstention"),
        enable = enable,
        tooltip = tooltip,
        clickFunc = function()
          local DialogHandler = function(wnd)
            wnd:SetTitle(GetUIText(COMMON_TEXT, "candidate_abstention"))
            local textData = {
              [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "here_abstain_dialog_content", X2Unit:GetTopLevelFactionName("player"))
            }
            wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
            function wnd:OkProc()
              X2Hero:RequestAbstain()
            end
          end
          X2DialogManager:RequestDialog(DialogHandler, window:GetId())
        end
      })
    end
  end
  function window:FillInfo(cadidateLists, activatedCount)
    FillUpperSection()
    window.scrollListCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = cadidateLists
    })
    FillLowerSection(activatedCount)
    window:ApplyAutoHeightByStack()
  end
  return window
end
local heroElectionWnd
local function ShowHeroElectionWnd(show)
  if not X2Player:GetFeatureSet().hero then
    return
  end
  if show == nil then
    show = heroElectionWnd == nil and true or not heroElectionWnd:IsVisible()
  end
  if heroElectionWnd == nil then
    heroElectionWnd = CreateHeroElectionWindow("heroElectionWnd", "UIParent")
    local function OnHide()
      heroElectionWnd = nil
    end
    heroElectionWnd:SetHandler("OnHide", OnHide)
  end
  if show then
    if X2Hero:IsAlreadyVoted() then
      local msg = X2Locale:LocalizeUiText(COMMON_TEXT, "hero_already_vote_noti")
      AddMessageToSysMsgWindow(msg)
    end
    local datas = X2Hero:GetCandidateList()
    local activatedCount = ReplenishInfoRelatedHero(datas)
    heroElectionWnd:FillInfo(datas, activatedCount)
  end
  heroElectionWnd:Show(show)
end
UIParent:SetEventHandler("HERO_ELECTION", ShowHeroElectionWnd)
local function EndInteraction()
  ShowHeroElectionWnd(false)
end
UIParent:SetEventHandler("INTERACTION_END", EndInteraction)
