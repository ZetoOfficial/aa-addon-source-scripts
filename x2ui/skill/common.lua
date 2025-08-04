function GetAbilityTooltip(ability)
  local abilityName = X2Ability:GetAbilityStr(ability)
  local tooltipKey = string.format("ability_%s_difficulty_level", abilityName)
  return GetCommonText(tooltipKey)
end
MAX_ABILITY_COUNT = 3
MAX_ABILITY_TYPE = COMBAT_ABILITY_MAX - 1
MAX_ACTIVE_SKILL = 15
local isTransformablePlayer = false
function IsTransformablePlayer()
  return isTransformablePlayer
end
local function CheckTransformablePlayer()
  local playerRace = X2Unit:UnitRace("player")
  if playerRace == "dwarf" or playerRace == "warborn" then
    isTransformablePlayer = true
  end
end
CheckTransformablePlayer()
function GetAbilityName(ability)
  local abilityName = X2Ability:GetAbilityStr(ability)
  return locale.common.abilityNameWithStr(abilityName) or abilityName
end
function GetAbilityLevelExpPersent(ability)
  local info = X2Ability:GetAbilityInfo(ability)
  return info.level, info.levelPercent, info.exp, info.nextLevelTotalExp
end
function GetSelectableAbilities()
  local ConvertInfoToList = function(infoT)
    local ret = {}
    if infoT == nil then
      return ret
    end
    for _, v in ipairs(infoT) do
      table.insert(ret, v.type)
    end
    return ret
  end
  local MergeSortedTable = function(sortedTable1, sortedTable2)
    local i = 1
    local j = 1
    local ret = {}
    while i <= #sortedTable1 and j <= #sortedTable2 do
      if sortedTable1[i] == sortedTable2[j] then
        table.insert(ret, sortedTable1[i])
        i = i + 1
        j = j + 1
      elseif sortedTable1[i] < sortedTable2[j] then
        table.insert(ret, sortedTable1[i])
        i = i + 1
      elseif sortedTable1[i] > sortedTable2[j] then
        table.insert(ret, sortedTable2[j])
        j = j + 1
      end
    end
    if i > #sortedTable1 then
      for j = j, #sortedTable2 do
        table.insert(ret, sortedTable2[j])
      end
    elseif j > #sortedTable2 then
      for i = i, #sortedTable1 do
        table.insert(ret, sortedTable1[i])
      end
    end
    return ret
  end
  local ExcludeSortedTable = function(sortedInputTable, sortedRemoveTable)
    local i = 1
    local j = 1
    local ret = sortedInputTable
    local indices = {}
    while i <= #sortedInputTable and j <= #sortedRemoveTable do
      if sortedInputTable[i] == sortedRemoveTable[j] then
        table.insert(indices, i)
        j = j + 1
        i = i + 1
      elseif sortedInputTable[i] < sortedRemoveTable[j] then
        i = i + 1
      elseif sortedInputTable[i] > sortedRemoveTable[j] then
        j = j + 1
      end
    end
    for k = #indices, 1, -1 do
      table.remove(ret, indices[k])
    end
    return ret
  end
  local active = ConvertInfoToList(X2Ability:GetActiveAbility())
  local all = ConvertInfoToList(X2Ability:GetAllCombatAbility())
  local category = #active == 1 and RAC_FIRST or RAC_SECOND
  local recommend = ConvertInfoToList(X2Ability:GetRecommendAbility(active[1], category))
  table.sort(active)
  table.sort(all)
  table.sort(recommend)
  local exclude = MergeSortedTable(active, recommend)
  local retAbil = ExcludeSortedTable(all, exclude)
  local retRecommend = ExcludeSortedTable(recommend, active)
  return retAbil, retRecommend
end
function CreateActabilityGradeIconWidget(id, parent, fontSize)
  local iconWidget = UIParent:CreateWidget("emptywidget", id, parent)
  iconWidget:SetHeight(17)
  local icon = iconWidget:CreateImageDrawable(TEXTURE_PATH.SKILL, "background")
  icon:AddAnchor("LEFT", iconWidget, 0, 0)
  iconWidget.icon = icon
  if fontSize == nil then
    fontSize = FONT_SIZE.MIDDLE
  end
  local label = iconWidget:CreateChildWidget("textbox", "label", 0, true)
  label:SetHeight(fontSize)
  label:AddAnchor("RIGHT", iconWidget, 0, 0)
  label.style:SetFontSize(fontSize)
  label.style:SetAlign(ALIGN_LEFT)
  label:SetAutoWordwrap(false)
  label:SetAutoResize(true)
  function iconWidget:SetGradeInfo(grade, text, colorString)
    self.icon:SetVisible(true)
    self.label:SetText("")
    if grade == nil then
      return
    end
    self.icon:SetTextureInfo(string.format("grade_%d", grade))
    if text ~= nil then
      self.label:SetText(text)
      local color = F_COLOR.Hex2Dec(colorString)
      F_COLOR.ApplyTextColor(self.label, color)
    end
    local width = 0
    if self.icon:IsVisible() then
      width = width + self.icon:GetWidth() + 2
    end
    width = width + self.label:GetWidth()
    self:SetWidth(width)
  end
  return iconWidget
end
function CreateGuidePart(parent, str, tooltip)
  local helpText = parent:CreateChildWidget("label", "helpText", 0, true)
  helpText:SetExtent(parent:GetWidth(), 16)
  helpText:SetAutoResize(true)
  helpText:AddAnchor("TOPRIGHT", parent, "TOPRIGHT", -10, 4)
  helpText.style:SetAlign(ALIGN_RIGHT)
  helpText.style:SetColorByKey("title")
  helpText:SetText(GetCommonText(str))
  local guide = W_ICON.CreateGuideIconWidget(parent)
  guide:AddAnchor("RIGHT", helpText, "LEFT", 0, 0)
  parent.guide = guide
  local function OnEnter(self)
    SetTooltip(GetCommonText(tooltip), self)
  end
  guide:SetHandler("OnEnter", OnEnter)
  return helpText
end
function DrawSkillCommonBackground(parent, titleStr)
  local bg = parent:CreateDrawable(TEXTURE_PATH.DEFAULT, "my_score_back_nine", "artwork")
  bg:SetTextureColor("bg_01")
  bg:AddAnchor("TOPLEFT", parent, -15, 0)
  bg:AddAnchor("BOTTOMRIGHT", parent, 15, 0)
  local titleBg = parent:CreateDrawable(TEXTURE_PATH.DEFAULT, "type_05", "artwork")
  titleBg:SetTextureColor("brown")
  titleBg:SetExtent(bg:GetWidth(), 40)
  titleBg:AddAnchor("TOP", bg, 0, 0)
  parent.titleBg = titleBg
  local offset = 20
  local leftDeco = parent:CreateDrawable(TEXTURE_PATH.SKILL_ABILITY, "select_bg_deco_left", "artwork")
  leftDeco:AddAnchor("LEFT", titleBg, offset, 0)
  local rightDeco = parent:CreateDrawable(TEXTURE_PATH.SKILL_ABILITY, "select_bg_deco_right", "artwork")
  rightDeco:AddAnchor("RIGHT", titleBg, -offset, 0)
  local title = parent:CreateChildWidget("label", "title", 0, false)
  title.style:SetColorByKey("middle_title")
  title.style:SetFontSize(FONT_SIZE.LARGE)
  title:SetText(titleStr)
  title:AddAnchor("CENTER", titleBg, 0, 0)
  function parent:ShowBackgroundAndTitle(visible)
    bg:SetVisible(visible)
    titleBg:SetVisible(visible)
    leftDeco:SetVisible(visible)
    rightDeco:SetVisible(visible)
    title:Show(visible)
  end
  function parent:ChangeTitle(str)
    title:SetText(str)
  end
  function parent:GetTitleBg()
    return titleBg:GetHeight()
  end
end
