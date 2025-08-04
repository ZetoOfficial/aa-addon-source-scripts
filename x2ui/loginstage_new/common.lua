if connectLocale ~= nil then
  X2LoginCharacter:SetUsingHealthNoticeStage(connectLocale.gameHealthNoticeShow)
  X2LoginCharacter:SetUsingGradeRatingStage(connectLocale.gameRatingShow)
end
layoutSet = GetLayoutSetMaxCharacterCount()
MAX_CHARACTER_COUNT = layoutSet.maxcharactercount
function GetRemainCreatableCharacterCount()
  local currentWorldCharacterCount = X2LoginCharacter:GetNumLoginCharacters()
  local currentWorldCharacterCount2 = X2World:GetCharactersCountPerWorld(X2:GetCurrentWorldId())
  if currentWorldCharacterCount ~= currentWorldCharacterCount2 then
    UIParent:DevLog(string.format("[ERROR] char count mismatch!! world (%d), auth (%d)", currentWorldCharacterCount, currentWorldCharacterCount2))
    return 0
  end
  local worldLimit = X2World:GetCharactersDefaultLimitPerWorld()
  local expandedRemain = X2World:GetExpandedCharacterRemainCount()
  local tmpMaxCharSlot = X2World:GetTmpMaxCharSlot() or 0
  if tmpMaxCharSlot > 0 then
    worldLimit = math.min(tmpMaxCharSlot, worldLimit)
    expandedRemain = 0
  end
  local remainByAccount = X2World:GetRemainChracterCountPerAccout()
  local reaminByWorld = math.max(worldLimit - currentWorldCharacterCount, 0) + expandedRemain
  return math.max(math.min(remainByAccount, reaminByWorld), 0)
end
function CreateInfoTooltip(id, parent)
  local tooltip = parent:CreateChildWidget("gametooltip", id, 0, true)
  tooltip:Show(false)
  tooltip:EnablePick(false, true)
  DefaultTooltipSetting(tooltip)
  tooltip:SetInset(7, 7, 7, 7)
  tooltip.style:SetColorByKey("tooltip_default")
  tooltip.bg = tooltip:CreateDrawable(TEXTURE_PATH.DEFAULT_NEW, "tooltip", "background")
  tooltip.bg:AddAnchor("TOPLEFT", tooltip, 0, 0)
  tooltip.bg:AddAnchor("BOTTOMRIGHT", tooltip, 0, 0)
  return tooltip
end
local rootWnd = CreateEmptyWindow("loginStageTooltipRootWnd", "UIParent")
rootWnd:Show(true)
rootWnd:EnablePick(false, true)
rootWnd:SetExtent(5, 5)
rootWnd:AddAnchor("TOPLEFT", "UIParent", -100, 0)
rootWnd:SetUILayer("tooltip")
local tooltip = CreateInfoTooltip("tooltip", rootWnd)
function SetLoingStageTargetAnchorTooltip(tooltipText, myAnchor, target, targetAnchor, offsetX, offsetY)
  if tooltipText == nil then
    tooltip:Show(false)
    return
  end
  if offsetX == nil then
    offsetX = 0
  end
  if offsetY == nil then
    offsetY = 0
  end
  local strWidth = tooltip.style:GetTextWidth(tooltipText)
  if strWidth > DEFAULT_SIZE.TOOLTIP_MAX_WIDTH then
    tooltip:SetWidth(DEFAULT_SIZE.TOOLTIP_MAX_WIDTH)
    tooltip:SetAutoWordwrap(true)
  else
    tooltip:SetAutoWordwrap(false)
  end
  tooltip:ClearLines()
  tooltip:SetInset(10, 10, 10, 10)
  tooltip:AddLine(tooltipText, "", FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
  tooltip:RemoveAllAnchors()
  tooltip:AddAnchor(myAnchor, target, targetAnchor, offsetX, offsetY)
  tooltip:Show(true)
  if not target:HasHandler("OnLeave") then
    local function OnLeave()
      tooltip:Show(false)
    end
    target:SetHandler("OnLeave", OnLeave)
  end
end
function CreateWorldTooltip(id, parent)
  local tooltip = UIParent:CreateWidget("gametooltip", id, parent)
  tooltip:SetExtent(250, 20)
  tooltip:EnablePick(false, true)
  local bg = tooltip:CreateDrawable(TEXTURE_PATH.DEFAULT_NEW, "tooltip", "background")
  bg:AddAnchor("TOPLEFT", tooltip, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", tooltip, 0, 0)
  local worldName = tooltip:CreateChildWidget("textbox", "worldName", 0, true)
  worldName:AddAnchor("TOPLEFT", tooltip, 10, 10)
  worldName:AddAnchor("BOTTOMRIGHT", tooltip, "TOPRIGHT", -10, 5 + FONT_SIZE.LARGE)
  worldName.style:SetAlign(ALIGN_LEFT)
  worldName.style:SetFontSize(FONT_SIZE.LARGE)
  worldName:SetHeight(FONT_SIZE.LARGE)
  worldName.style:SetColorByKey("lime")
  local worldDescription = tooltip:CreateChildWidget("textbox", "worldDescription", 0, true)
  worldDescription:AddAnchor("TOPLEFT", worldName, "BOTTOMLEFT", 0, 20)
  worldDescription:AddAnchor("TOPRIGHT", worldName, "BOTTOMRIGHT", 0, 20)
  worldDescription.style:SetAlign(ALIGN_LEFT)
  worldDescription:SetAutoResize(true)
  worldDescription.style:SetColorByKey("tooltip_default")
  function tooltip:SetInfo(name, description)
    tooltip:SetExtent(1000, 10)
    worldName:SetText(name)
    worldDescription:SetText(description)
    local width = math.max(worldDescription:GetLongestLineWidth(), worldName:GetLongestLineWidth()) + 32
    local height = worldName:GetHeight() + worldDescription:GetHeight() + 40
    tooltip:SetExtent(width, height)
    tooltip:Show(true)
  end
  return tooltip
end
function GetEnableCreateCharacter_worldSelect()
  if X2World:GetRemainChracterCountPerAccout() > 0 then
    return true
  else
    return false
  end
end
