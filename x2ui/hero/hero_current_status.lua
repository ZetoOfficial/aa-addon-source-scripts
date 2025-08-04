local CreateHeroElectionRuleWindow = function(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900), 560)
  window:SetTitle(GetUIText(COMMON_TEXT, "hero_election"))
  local offset = 5
  local function CreateMethodSection(id, parent)
    local section = window:CreateChildWidget("emptywidget", id, 0, false)
    section:SetExtent(window:GetWidth() - MARGIN.WINDOW_SIDE * 2, 50)
    local title = section:CreateChildWidget("label", "title", 0, false)
    title:SetExtent(section:GetWidth(), FONT_SIZE.LARGE)
    title.style:SetFontSize(FONT_SIZE.LARGE)
    title.style:SetAlign(ALIGN_LEFT)
    title:SetText(GetUIText(COMMON_TEXT, "hero_election_method"))
    title:AddAnchor("TOPLEFT", section, 0, 0)
    title.style:SetColorByKey("middle_title")
    local img = section:CreateDrawable(TEXTURE_PATH.HERO_ELECTION_RULE, "graph", "background")
    img:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, offset)
    local desc = section:CreateChildWidget("textbox", "desc", 0, false)
    desc:SetExtent(section:GetWidth(), FONT_SIZE.MIDDLE)
    desc:SetAutoResize(true)
    desc.style:SetAlign(ALIGN_LEFT)
    desc:AddAnchor("TOPLEFT", img, "BOTTOMLEFT", 0, offset)
    desc.style:SetColorByKey("default")
    desc:SetText(GetUIText(COMMON_TEXT, "hero_election_method_description"))
    local _, height = F_LAYOUT.GetExtentWidgets(title, desc)
    section:SetHeight(height)
    return section
  end
  local methodSection = CreateMethodSection("methodSection", window)
  window:RegisterStack(methodSection)
  local function CreateSection(id, titleStr, contentStr)
    local section = window:CreateChildWidget("emptywidget", id, 0, false)
    section:SetExtent(window:GetWidth() - sideMargin * 2, 50)
    local title = section:CreateChildWidget("label", "title", 0, false)
    title:SetExtent(section:GetWidth(), FONT_SIZE.LARGE)
    title.style:SetFontSize(FONT_SIZE.LARGE)
    title.style:SetAlign(ALIGN_LEFT)
    title:SetText(titleStr)
    title:AddAnchor("TOPLEFT", section, 0, 0)
    title.style:SetColorByKey("middle_title")
    local content = section:CreateChildWidget("textbox", "content", 0, false)
    content:SetExtent(section:GetWidth(), 30)
    content:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, offset)
    content:SetAutoResize(true)
    content.style:SetAlign(ALIGN_LEFT)
    content:SetText(contentStr)
    content.style:SetColorByKey("default")
    local _, height = F_LAYOUT.GetExtentWidgets(title, content)
    section:SetHeight(height)
    return section
  end
  local heroEquipmentSection = CreateSection("heroEquipmentSection", GetUIText(COMMON_TEXT, "hero_equipment_provision"), GetUIText(COMMON_TEXT, "hero_equipment_provision_content"))
  window:RegisterStack(heroEquipmentSection, MARGIN.WINDOW_SIDE)
  local mobilizationOrderSection = CreateSection("mobilizationOrderSection", GetUIText(COMMON_TEXT, "issuance_of_mobilization_order"), GetUIText(COMMON_TEXT, "issuance_of_mobilization_order_detail_info"))
  window:RegisterStack(mobilizationOrderSection, MARGIN.WINDOW_SIDE)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  window:RegisterStack(buttonSet)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:ApplyAutoHeightByStack()
  return window
end
local SetViewOfHeroCurrentStatus = function(tabWindow)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local factionCombobox = CreateHeroFactionCombobox("factionCombobox", tabWindow, X2Hero:GetHeroFactions())
  local heroElectionRule = tabWindow:CreateChildWidget("button", "heroElectionRule", 0, true)
  heroElectionRule:AddAnchor("TOPRIGHT", tabWindow, 0, 9)
  heroElectionRule:SetText(GetUIText(COMMON_TEXT, "hero_election_method"))
  heroElectionRule:SetStyle("text_default")
  local period = W_ETC.CreatePeriodWidget("period", tabWindow, "RIGHT")
  period:ShowStatusIcon(false)
  period:AddAnchor("TOPRIGHT", heroElectionRule, "BOTTOMRIGHT", 7, 9)
  tabWindow.period = period
  local kingName = tabWindow:CreateChildWidget("label", "kingName", 0, true)
  kingName:SetAutoResize(true)
  kingName:AddAnchor("TOPLEFT", factionCombobox, "BOTTOMLEFT", 0, 14)
  kingName:SetHeight(FONT_SIZE.LARGE)
  kingName.style:SetColorByKey("blue")
  kingName.style:SetFontSize(FONT_SIZE.LARGE)
  local emptyHeroListStr = tabWindow:CreateChildWidget("label", "emptyHeroListStr", 0, true)
  emptyHeroListStr:SetAutoResize(true)
  emptyHeroListStr:AddAnchor("CENTER", tabWindow, "TOP", 0, 320)
  emptyHeroListStr:SetHeight(FONT_SIZE.LARGE)
  emptyHeroListStr.style:SetColorByKey("blue")
  emptyHeroListStr.style:SetFontSize(FONT_SIZE.LARGE)
  emptyHeroListStr:SetText(GetUIText(COMMON_TEXT, "empty_hero_list"))
  local decoTexture = tabWindow:CreateDrawable(TEXTURE_PATH.HERO_CURRENT_STATUS_TEXT, "text", "background")
  decoTexture:AddAnchor("TOP", tabWindow, 0, 35)
  tabWindow.item = {}
  local function CreateItem(grade)
    local textureInfos = {
      {
        enablekey = "level_01",
        disableKey = "disable_01",
        anchor = "TOP"
      },
      {
        enablekey = "level_02",
        disableKey = "disable_01",
        anchor = "TOPRIGHT"
      },
      {
        enablekey = "level_03",
        disableKey = "disable_01",
        anchor = "TOPLEFT"
      },
      {
        enablekey = "level_04",
        disableKey = "disable_02",
        anchor = "TOP"
      },
      {
        enablekey = "level_05",
        disableKey = "disable_02",
        anchor = "TOP"
      },
      {
        enablekey = "level_06",
        disableKey = "disable_02",
        anchor = "TOP"
      }
    }
    local itemWidth = {
      262,
      285,
      285,
      250,
      250,
      250
    }
    local itemHeight = {
      129,
      106,
      106,
      105,
      105,
      105
    }
    local item = tabWindow:CreateChildWidget("emptywidget", "item", grade, true)
    item:SetWidth(itemWidth[grade])
    item.grade = grade
    local heroEmblem = W_ICON.CreateHeroGradeEmblem(item, grade, true)
    local leadershipPoint = item:CreateChildWidget("textbox", "leadershipPoint", 0, false)
    leadershipPoint:SetAutoResize(true)
    leadershipPoint:SetExtent(itemWidth[grade], FONT_SIZE.MIDDLE)
    leadershipPoint.style:SetColorByKey("default")
    local OnEnter = function(self)
      SetTooltip(F_TEXT.SetSlashFormat(GetUIText(COMMON_TEXT, "leadership_point"), GetUIText(COMMON_TEXT, "accumulated_leadership_point")), self)
    end
    leadershipPoint:SetHandler("OnEnter", OnEnter)
    local expedition = item:CreateChildWidget("label", "expedition", 0, true)
    expedition:SetHeight(FONT_SIZE.MIDDLE)
    expedition.style:SetColorByKey("default")
    item:SetHeight(itemHeight[grade] + 51)
    leadershipPoint:AddAnchor("TOP", item, 0, itemHeight[grade] + FONT_SIZE.LARGE)
    heroEmblem:AddAnchor("BOTTOM", leadershipPoint, "TOP", 0, -5)
    heroEmblem:SetExtent(item:GetWidth(), FONT_SIZE.LARGE)
    heroEmblem:SetInfo()
    expedition:AddAnchor("TOP", leadershipPoint, "BOTTOM", 0, 3)
    expedition:SetWidth(item:GetWidth())
    expedition.style:SetEllipsis(true)
    local OnEnter = function(self)
      if self.style:GetTextWidth(self:GetText()) < self:GetWidth() then
        return
      end
      if self.name == "" then
        return
      end
      SetTooltip(self.name, self)
    end
    expedition:SetHandler("OnEnter", OnEnter)
    function item:SetInfo(info)
      leadershipPoint:Show(false)
      expedition:Show(false)
      if info == nil or info.name == nil and info.nameCacheQueryId == nil then
        heroEmblem:SetInfo()
        return
      end
      heroEmblem:SetInfo(info.name, info.nameCacheQueryId)
      leadershipPoint:Show(true)
      leadershipPoint:SetWidth(itemWidth[grade])
      leadershipPoint:SetText(F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "leadership_point"), F_TEXT.SetSlashFormat(string.format("|,%d;", info.score), string.format("|sd%d;", info.leadership))))
      leadershipPoint:SetWidth(leadershipPoint:GetLongestLineWidth() + 5)
      if info.expedition == nil then
        expedition:Show(false)
        expedition.name = ""
      else
        expedition:Show(true)
        expedition.name = info.expedition
        expedition:SetText(F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "expedition"), info.expedition))
      end
    end
    return item
  end
  local function GetAnchorInfo(grade)
    local info = {
      {anchor = "TOP", offsetX = 0},
      {
        anchor = "TOP",
        offsetX = -(tabWindow.item[grade]:GetWidth() / 2)
      },
      {
        anchor = "TOP",
        offsetX = tabWindow.item[grade]:GetWidth() / 2
      },
      {
        anchor = "TOP",
        offsetX = -(tabWindow.item[grade]:GetWidth() + 5)
      },
      {anchor = "TOP", offsetX = 0},
      {
        anchor = "TOP",
        offsetX = tabWindow.item[grade]:GetWidth() + 5
      }
    }
    return info[grade]
  end
  local NeedEnter = function(grade)
    if grade == 1 then
      return true, 0
    elseif grade == 3 then
      return true, 18
    end
    return false
  end
  local offsetY = 150
  for i = 1, MAX_HERO do
    local item = CreateItem(i)
    local info = GetAnchorInfo(i)
    item:AddAnchor(info.anchor, tabWindow, info.offsetX, offsetY)
    local needEnter, inset = NeedEnter(i)
    if needEnter then
      offsetY = offsetY + item:GetHeight() + inset
    end
  end
end
function CreateHeroCurrentStatus(tabWindow)
  SetViewOfHeroCurrentStatus(tabWindow)
  local heroElectionRuleWnd
  local heroElectionRule = tabWindow.heroElectionRule
  local function HeroElectionRuleFunc()
    if heroElectionRuleWnd == nil then
      heroElectionRuleWnd = CreateHeroElectionRuleWindow("heroElectionRuleWnd", "UIParent")
      heroElectionRuleWnd:Show(true)
      heroElectionRuleWnd:EnableHidingIsRemove(true)
      heroElectionRuleWnd:AddAnchor("CENTER", "UIParent", 0, 0)
      tabWindow.heroElectionRuleWnd = heroElectionRuleWnd
      local function OnHide()
        heroElectionRuleWnd = nil
        tabWindow.heroElectionRuleWnd = nil
      end
      heroElectionRuleWnd:SetHandler("OnHide", OnHide)
    else
      heroElectionRuleWnd:Show(not heroElectionRuleWnd:IsVisible())
    end
  end
  ButtonOnClickHandler(heroElectionRule, HeroElectionRuleFunc)
  local comboBox = tabWindow.factionCombobox
  local function FillPeriod()
    local periodInfo = X2Hero:GetActivedHeroPeriod(HERO_PERIOD_SCHEDULE)
    if periodInfo ~= nil then
      local periodStr = locale.common.from_to(locale.time.GetDateToDateFormat(periodInfo.periodStart, startFilter), locale.time.GetDateToDateFormat(periodInfo.periodEnd, endFilter))
      local str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "activity_period"), periodStr)
      tabWindow.period:SetPeriod(str, true)
    end
  end
  local function FillKingName()
    local selFactionId = comboBox:GetSelFactionId()
    if selFactionId == nil or selFactionId == 0 then
      return
    end
    local ownerName = ""
    if selFactionId == OUTLAW_FACTION_ID then
      ownerName = GetUIText(COMMON_TEXT, "outlaw_union_king_name")
    elseif selFactionId == NUIA_FACTION_ID then
      ownerName = GetUIText(COMMON_TEXT, "nuia_union_king_name")
    elseif selFactionId == HARIHARA_FACTION_ID then
      ownerName = GetUIText(COMMON_TEXT, "harihara_union_king_name")
    end
    tabWindow.kingName:SetText(F_TEXT.SetColonFormat(GetUIText(NATION_TEXT, "king"), ownerName))
  end
  local function FillHeroList()
    for i = 1, MAX_HERO do
      tabWindow.item[i]:SetInfo(nil)
    end
    local selFactionId = comboBox:GetSelFactionId()
    if selFactionId == nil or selFactionId == 0 then
      tabWindow.emptyHeroListStr:Show(true)
      return
    else
      tabWindow.emptyHeroListStr:Show(false)
    end
    local heroList = X2Hero:GetHeroList(selFactionId)
    if heroList == nil then
      return
    end
    for i = 1, MAX_HERO do
      local info = heroList[i] or nil
      tabWindow.item[i]:SetInfo(info)
    end
  end
  local function FillPage()
    FillPeriod()
    FillKingName()
    FillHeroList()
  end
  FillPage()
  function comboBox:SelectedProc()
    FillPage()
  end
end
