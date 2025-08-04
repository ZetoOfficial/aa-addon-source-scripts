local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
NATION_TAB = {
  RELATION = 1,
  DOMINION = 2,
  SIEGE_INFO = 3,
  SIEGE_RAID_TEAM = 4
}
RelationWeekDay = {
  GetCommonText("sunday"),
  GetCommonText("monday"),
  GetCommonText("tuesday"),
  GetCommonText("wednesday"),
  GetCommonText("thursday"),
  GetCommonText("friday"),
  GetCommonText("saturday")
}
IMMGRATION_STATE = {REQUEST = 1, CANCEL = 2}
HERO_GRADE_ICON = {
  "levle_01_size_90",
  "level_02",
  "level_02",
  "level_03",
  "level_03",
  "level_03"
}
local CUR_FACTION_ID
friendlyReqWnd = nil
hostileReqWnd = nil
dominionGuideWnd = nil
relationHistory = nil
relationRequest = nil
local CreateSampleWidget = function(id, parent, sampleText, color, vertical)
  local label = UIParent:CreateWidget("label", id, parent)
  label.style:SetAlign(ALIGN_LEFT)
  label:SetText(sampleText)
  label.style:SetColorByKey("default")
  local sampleIcon = CreateContentBackground(label, "TYPE1", color)
  sampleIcon:SetExtent(16, 16)
  sampleIcon:AddAnchor("LEFT", label, 0, 0)
  label:SetInset(20, 0, 0, 0)
  label:SetExtent(vertical and parent:GetWidth() or parent:GetWidth() / 2, FONT_SIZE.MIDDLE)
  return label
end
function NationRemarkList(id, parent, isMyNation, remarkOrder, vertical)
  local widget = parent:CreateChildWidget("emptywidget", id, 0, true)
  if isMyNation then
    widget:SetExtent(parent:GetWidth() - sideMargin, 59)
    local bg = CreateContentBackground(widget, "TYPE2", "brown")
    bg:AddAnchor("TOPLEFT", widget, 0, 0)
    bg:AddAnchor("BOTTOMRIGHT", widget, 0, 0)
  elseif vertical then
    widget:SetExtent(200, 100)
  else
    widget:SetExtent(parent:GetWidth(), 40)
  end
  local remarkInfo = {
    {
      color = "nation_map_native",
      text = locale.nationMgr.nativeDominion
    },
    {
      color = "nation_map_friendly",
      text = locale.nationMgr.friendlyNation
    },
    {
      color = "nation_map_none_owner",
      text = locale.nationMgr.noOwner
    },
    {
      color = "nation_map_hostile",
      text = locale.nationMgr.hostileNation
    },
    {
      color = "nation_map_select",
      text = locale.nationMgr.selectedDominion
    }
  }
  local colorSamples = {}
  local xOffSet = 0
  local yOffSet = 0
  local xPos = 0
  local yPos = 5
  if isMyNation then
    xPos = MARGIN.WINDOW_SIDE / 4609434218613702656
    yPos = 13
  end
  for i = 1, #remarkOrder do
    local colorSample = CreateSampleWidget(string.format("colorSample[%d]", i), widget, remarkInfo[remarkOrder[i]].text, remarkInfo[remarkOrder[i]].color, vertical)
    if i % 2 == 1 or vertical then
      colorSample:AddAnchor("TOPLEFT", widget, xPos, yPos + yOffSet)
      yOffSet = yOffSet + 20
    else
      colorSample:AddAnchor("TOPLEFT", colorSamples[i - 1], "TOPRIGHT", 0, 0)
    end
    colorSamples[i] = colorSample
  end
end
function CreateNationInfos(id, window, isMyNation)
  local width = window:GetWidth() * 4603759683083215831
  local leftInset = 15
  local frame = UIParent:CreateWidget("emptywidget", id, window)
  local nationName = frame:CreateChildWidget("label", "nationName", 0, true)
  nationName:AddAnchor("TOPLEFT", frame, leftInset, 5)
  nationName:SetAutoResize(true)
  nationName.style:SetAlign(ALIGN_LEFT)
  nationName.style:SetColorByKey("high_title")
  local inset = 11
  local nationOwner = frame:CreateChildWidget("label", "nationOwner", 0, true)
  nationOwner:AddAnchor("TOPLEFT", nationName, "BOTTOMLEFT", 0, inset + 7)
  nationOwner:SetHeight(FONT_SIZE.MIDDLE)
  nationOwner:SetAutoResize(true)
  nationOwner.style:SetColorByKey("default")
  local powerGrade = frame:CreateChildWidget("label", "powerGrade", 0, true)
  powerGrade:AddAnchor("TOPLEFT", nationOwner, "BOTTOMLEFT", 0, 13)
  powerGrade:SetHeight(FONT_SIZE.MIDDLE)
  powerGrade:SetAutoResize(true)
  powerGrade:SetText(GetCommonText("faction_power_grade"))
  powerGrade.style:SetColorByKey("default")
  local powerGradeBg = frame:CreateChildWidget("emptywidget", "powerGradeBg", 0, true)
  powerGradeBg:AddAnchor("LEFT", powerGrade, "RIGHT", 3, 0)
  powerGradeBg.lower = {}
  powerGradeBg.lower.images = {}
  powerGradeBg.lower.maxCount = 0
  powerGradeBg.higher = {}
  powerGradeBg.higher.images = {}
  powerGradeBg.higher.maxCount = 0
  local powerGuide = W_ICON.CreateGuideIconWidget(powerGrade)
  powerGuide:AddAnchor("LEFT", powerGradeBg, "RIGHT", 3, 0)
  frame.powerGuide = powerGuide
  local OnPowerEnter = function(self)
    SetTooltip(GetCommonText("faction_power_grade_tooltip"), self)
  end
  frame.powerGuide:SetHandler("OnEnter", OnPowerEnter)
  function powerGradeBg:FillData(count, tooltip, score)
    local target, imagePath
    if count > 5 then
      target = self.higher
      target.count = count - 5
      if self.lower.count ~= nil then
        for i = 1, self.lower.count do
          self.lower.images[i]:Show(false)
        end
      end
      imageCoord = "icon_badge_2"
    else
      target = self.lower
      target.count = count
      if self.higher.count ~= nil then
        for i = 1, self.higher.count do
          self.higher.images[i]:Show(false)
        end
      end
      imageCoord = "icon_badge"
    end
    if target.maxCount < target.count then
      for i = target.maxCount + 1, target.count do
        local iconImage = self:CreateDrawable("ui/nation/icon_peace.dds", imageCoord, "overlay")
        if i == 1 then
          iconImage:AddAnchor("LEFT", self, 0, 0)
        else
          iconImage:AddAnchor("LEFT", target.images[i - 1], "RIGHT", 1, 0)
        end
        target.images[i] = iconImage
      end
    end
    for i = 1, target.count do
      target.images[i]:Show(true)
    end
    if target.count < target.maxCount then
      for i = target.count + 1, target.maxCount do
        target.images[i]:Show(false)
      end
    end
    if target.count > 0 then
      self:SetExtent(target.images[1]:GetWidth() * target.count + (target.count - 1), target.images[1]:GetHeight())
    end
    self:ReleaseHandler("OnEnter")
    local function OnBgEnter(self)
      SetTooltip(X2Locale:LocalizeNonUiText(tooltip, tostring(score)), self)
    end
    self:SetHandler("OnEnter", OnBgEnter)
    target.maxCount = math.max(target.maxCount, target.count)
  end
  local anchorTarget
  local featureSet = X2Player:GetFeatureSet()
  if featureSet.factionMigrateLimit then
    local immigrateInfo = frame:CreateChildWidget("textbox", "immigrateInfo", 0, true)
    immigrateInfo:AddAnchor("TOPLEFT", powerGrade, "BOTTOMLEFT", 0, 13)
    immigrateInfo:SetExtent(width - leftInset * 2, FONT_SIZE.MIDDLE)
    immigrateInfo:SetAutoResize(false)
    immigrateInfo:SetAutoWordwrap(false)
    immigrateInfo.style:SetColorByKey("default")
    immigrateInfo.style:SetAlign(ALIGN_LEFT)
    function immigrateInfo:FillData(possible, totalCount)
      local text = GetUIText(COMMON_TEXT, "impossible")
      local colorKey = "red"
      if possible > 0 and totalCount > 0 then
        text = GetUIText(COMMON_TEXT, "possible")
        colorKey = "green"
      end
      local hex = F_COLOR.GetColor(colorKey, true)
      self:SetText(string.format("%s%s%s", GetUIText(COMMON_TEXT, "faction_immigrate_possible"), hex, text))
    end
    local immigrateLimit = frame:CreateChildWidget("textbox", "immigrateLimit", 0, true)
    immigrateLimit:AddAnchor("TOPLEFT", immigrateInfo, "BOTTOMLEFT", 0, 13)
    immigrateLimit:SetAutoWordwrap(false)
    immigrateLimit:SetAutoResize(true)
    immigrateLimit.style:SetAlign(ALIGN_LEFT)
    immigrateLimit.style:SetFontSize(FONT_SIZE.MIDDLE)
    immigrateLimit.style:SetColorByKey("default")
    anchorTarget = immigrateLimit
  else
    anchorTarget = powerGrade
  end
  local dominionCnt = frame:CreateChildWidget("label", "dominionCnt", 0, true)
  dominionCnt:AddAnchor("TOPLEFT", anchorTarget, "BOTTOMLEFT", 0, 13)
  dominionCnt:SetHeight(FONT_SIZE.MIDDLE)
  dominionCnt:SetAutoResize(true)
  dominionCnt.style:SetColorByKey("default")
  local dominionGuide = W_ICON.CreateGuideIconWidget(dominionCnt)
  dominionGuide:AddAnchor("LEFT", dominionCnt, "RIGHT", 3, 0)
  frame.dominionGuide = dominionGuide
  local OnDominionEnter = function(self)
    if self.tip == nil then
      return
    end
    SetTooltip(self.tip, self)
  end
  frame.dominionGuide:SetHandler("OnEnter", OnDominionEnter)
  local height = isMyNation and 268 or 210
  frame:SetExtent(width, height)
  if isMyNation then
    nationName:SetHeight(FONT_SIZE.XLARGE)
    nationName.style:SetFontSize(FONT_SIZE.XLARGE)
  else
    nationName:SetHeight(FONT_SIZE.LARGE)
    nationName.style:SetFontSize(FONT_SIZE.LARGE)
  end
  local remarkOrder = {
    1,
    2,
    3,
    4
  }
  NationRemarkList("remarkList", frame, isMyNation, remarkOrder, false)
  frame.remarkList:AddAnchor("TOPLEFT", dominionCnt, "BOTTOMLEFT", 0, inset)
  function frame:Init(info, factionId)
    local myName = X2Unit:UnitName("player")
    CUR_FACTION_ID = factionId
    if info.name ~= nil then
      self.nationName:SetText(info.name)
    end
    local tip = ""
    local list = X2Nation:GetDominionList(factionId)
    local fixed = 0
    local owner = ""
    if factionId == NUIA_FACTION_ID then
      owner = X2Locale:LocalizeUiText(NATION_TEXT, "king_west")
      tip = X2Locale:LocalizeUiText(COMMUNITY_TEXT, "west")
      fixed = 1
    elseif factionId == HARIHARA_FACTION_ID then
      owner = X2Locale:LocalizeUiText(NATION_TEXT, "king_east")
      tip = X2Locale:LocalizeUiText(COMMUNITY_TEXT, "east")
      fixed = 1
    elseif factionId == OUTLAW_FACTION_ID then
      owner = X2Locale:LocalizeUiText(NATION_TEXT, "king_pirate")
      tip = X2Locale:LocalizeUiText(COMMUNITY_TEXT, "isle_pirate")
      fixed = 1
    end
    local featureSet = X2Player:GetFeatureSet()
    if featureSet.factionMigrateLimit then
      local migratePossible, migrateLimit = X2Nation:GetNationImmigrateInfo(factionId)
      local totalCount = 0
      local migrateInfoText = ""
      if migratePossible ~= nil and migratePossible > 0 then
        migrateInfoText = GetUIText(COMMON_TEXT, "faction_immigrate_limit_count2", migrateLimit[1].factionName, tostring(migrateLimit[1].leftCount))
        totalCount = migrateLimit[1].leftCount
        for idx = 2, #migrateLimit do
          migrateInfoText = string.format("%s, %s", migrateInfoText, GetUIText(COMMON_TEXT, "faction_immigrate_limit_count2", migrateLimit[idx].factionName, tostring(migrateLimit[idx].leftCount)))
          totalCount = totalCount + migrateLimit[idx].leftCount
        end
        migrateInfoText = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "faction_immigrate_limit_count1"), migrateInfoText)
      end
      self.immigrateInfo:FillData(migratePossible, totalCount)
      self.immigrateLimit:SetText(migrateInfoText)
    end
    self.nationOwner:SetText(F_TEXT.SetColonFormat(locale.nationMgr.king, owner))
    self.dominionCnt:SetText(F_TEXT.SetColonFormat(locale.nationMgr.dominionList, 1))
    local powerGrade = X2Nation:GetPowerGrade(factionId)
    if powerGrade ~= nil then
      self.powerGradeBg:FillData(powerGrade.grade, powerGrade.tooltip, powerGrade.score)
    end
    if fixed == 0 and (list == nil or #list == 0) then
      self.dominionCnt:SetText(F_TEXT.SetColonFormat(locale.nationMgr.dominionList, locale.nationMgr.noDominionList))
      self.dominionCnt.style:SetColorByKey("red")
      self.dominionGuide:Show(false)
    else
      self.dominionCnt:SetText(F_TEXT.SetColonFormat(locale.nationMgr.dominionList, tostring(#list + fixed)))
      self.dominionCnt.style:SetColorByKey("default")
      self.dominionGuide:Show(true)
    end
    for i = 1, #list do
      if i + fixed == 1 then
        tip = X2Dominion:GetZoneGroupName(list[i])
      elseif (i + fixed) % 2 == 0 then
        tip = string.format("%s, %s\n", tip, X2Dominion:GetZoneGroupName(list[i]))
      else
        tip = string.format("%s%s", tip, X2Dominion:GetZoneGroupName(list[i]))
      end
    end
    self.dominionGuide.tip = tip
  end
  return frame
end
local GetMapColor = function(name)
  local data = UIParent:GetTextureData(TEXTURE_PATH.NATION_MAP_COLOR, name)
  if data == nil then
    return {
      255,
      255,
      255
    }
  end
  return data.colorKey
end
local GetFillColor = function(name)
  local packColor = GetColorFromTexture(TEXTURE_PATH.DEFAULT, "type_01", name)
  local convColor = {
    packColor[1] * 255,
    packColor[2] * 255,
    packColor[3] * 255,
    packColor[4] * 255
  }
  return convColor
end
function CreateNationMap(id, parent, isMyNation)
  local dominionRegion = parent:CreateChildWidget("emptywidget", id, 0, true)
  dominionRegion.isMyNation = isMyNation
  local bg = dominionRegion:CreateImageDrawable(TEXTURE_PATH.NATION_MAP_BG, "background")
  bg:SetCoords(0, 0, 0, 0)
  bg:AddAnchor("TOPLEFT", dominionRegion, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", dominionRegion, 0, 0)
  local over = dominionRegion:CreateImageDrawable(TEXTURE_PATH.NATION_MAP_COLOR, "overlay")
  over:AddAnchor("TOPLEFT", dominionRegion, 0, 0)
  over:AddAnchor("BOTTOMRIGHT", dominionRegion, 0, 0)
  over:Show(false)
  local zoneColor = {
    {
      zoneGroup = 33,
      color = GetMapColor("o_salpimari")
    },
    {
      zoneGroup = 34,
      color = GetMapColor("o_nuimari")
    },
    {
      zoneGroup = 43,
      color = GetMapColor("o_seonyeokmari")
    },
    {
      zoneGroup = 44,
      color = GetMapColor("o_rest_land")
    }
  }
  X2Nation:SetDominionColors(zoneColor)
  local relationColor = {
    {
      relation = NR_INVALID,
      color = GetFillColor("nation_map_none_owner")
    },
    {
      relation = NR_WAR,
      color = {
        206,
        167,
        213,
        255
      }
    },
    {
      relation = NR_HOSTILE,
      color = GetFillColor("nation_map_hostile")
    },
    {
      relation = NR_FRIENDLY,
      color = GetFillColor("nation_map_friendly")
    },
    {
      relation = NR_NATIVE,
      color = GetFillColor("nation_map_native")
    },
    {
      relation = NR_LIGEANCE,
      color = {
        82,
        125,
        69,
        255
      }
    }
  }
  X2Nation:SetNationRelationColors(relationColor)
  local selectedColor = GetFillColor("nation_map_select")
  local width = parent:GetWidth() * 4600517091351509074
  local height = isMyNation and 282 or 210
  dominionRegion:SetExtent(width, height)
  function dominionRegion:FillMapInfo(factionId, selectedZoneGroup)
    X2Nation:SetDominionCustomColor(0, {})
    if selectedZoneGroup ~= nil then
      X2Nation:SetDominionCustomColor(selectedZoneGroup, selectedColor)
    end
    X2Nation:AdjustDomionRelation(over, TEXTURE_PATH.NATION_MAP_COLOR, factionId)
    over:SetCoords(0, 0, 0, 0)
    over:SetExtent(width, height)
    over:Show(true)
    over:AddAnchor("TOP", dominionRegion, 0, 0)
  end
end
