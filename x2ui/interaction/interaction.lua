interactionWindow = CreateEmptyWindow("interactionWindow", "UIParent")
local simDoodadCode = "none"
local GetPermissionText = function(index)
  local strTable = {
    X2Locale:LocalizeUiText(HOUSING_PERMISSIONS_TEXT, "house_permissions_0"),
    X2Locale:LocalizeUiText(COMMUNITY_TEXT, "expedition"),
    X2Locale:LocalizeUiText(HOUSING_PERMISSIONS_TEXT, "house_permissions_2"),
    X2Locale:LocalizeUiText(COMMON_TEXT, "family"),
    X2Locale:LocalizeUiText(HOUSING_PERMISSIONS_TEXT, "house_permissions_4")
  }
  return strTable[index]
end
local grayHexColor = F_COLOR.GetColor("default_gray", true)
local interactionEvents = {
  DRAW_DOODAD_SIGN_TAG = function(tooltip)
    if tooltip == nil then
      HideFixedTooltip()
    else
      local texts = {}
      texts[1] = tooltip
      ClearFixedTooltip()
      FillFixedTooltipLine(texts, fixedTooltip, nil)
      ShowFixedTooltip("doodad")
    end
  end,
  DRAW_DOODAD_TOOLTIP = function(info)
    HideFixedTooltip()
    ClearFixedTooltip()
    local text, lastLineIndex
    local color = F_COLOR.GetColor("soft_brown", true)
    local align = ALIGN_CENTER
    if info.alignLeft ~= nil and info.alignLeft then
      align = ALIGN_LEFT
    end
    if info.name ~= nil then
      lastLineIndex = fixedTooltip:AddLine(string.format("%s%s", color, info.name), "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.explain ~= nil then
      lastLineIndex = fixedTooltip:AddLine(string.format("%s%s", color, info.explain), "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.goodsValue ~= nil and info.length ~= nil and info.weight ~= nil then
      local str = string.format("%s%s", grayHexColor, GetUIText(COMMON_TEXT, "tooltip_ranking_doodod"))
      lastLineIndex = fixedTooltip:AddLine(str, "", FONT_SIZE.MIDDLE, "left", align, 0)
      local goodsValue = string.format("%s%s:|r %s%d", grayHexColor, GetUIText(COMMON_TEXT, "tooltip_goods_value"), F_COLOR.GetColor("sinergy", true), info.goodsValue)
      lastLineIndex = fixedTooltip:AddLine(goodsValue, "", FONT_SIZE.MIDDLE, "left", align, 0)
      local length = string.format("%s%.2f", F_COLOR.GetColor("original_dark_orange", true), info.length / 100)
      local weight = string.format("%s%.2f", F_COLOR.GetColor("original_dark_orange", true), info.weight / 100)
      lastLineIndex = fixedTooltip:AddLine(locale.tooltip.length(length), "", FONT_SIZE.MIDDLE, "left", align, 0)
      lastLineIndex = fixedTooltip:AddLine(locale.tooltip.weight(weight), "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.length ~= nil and info.weight ~= nil and info.catched ~= nil then
      local length = string.format("%s%s", F_COLOR.GetColor("original_dark_orange", true), math.floor(info.length))
      local weight = string.format("%s%s", F_COLOR.GetColor("original_dark_orange", true), math.floor(info.weight))
      local catched = string.format("%s%s", F_COLOR.GetColor("original_dark_orange", true), locale.time.GetDateToDateFormat(info.catched))
      local fishStr = string.format("%s%s", grayHexColor, locale.tooltip.length(string.format("%.2f", tonumber(info.length))))
      fishStr = string.format([[
%s
%s%s]], fishStr, grayHexColor, locale.tooltip.weight(string.format("%.2f", tonumber(info.weight))))
      fishStr = string.format([[
%s
%s%s]], fishStr, grayHexColor, locale.tooltip.catchedDate(catched))
      lastLineIndex = fixedTooltip:AddLine(fishStr, "", FONT_SIZE.MIDDLE, "left", align, 0)
      fixedTooltip:AttachUpperSpaceLine(lastLineIndex, 3)
      fixedTooltip:AttachLowerSpaceLine(lastLineIndex, 3)
    end
    if info.owner ~= nil then
      local ownerText = info.expeditionOwn ~= nil and GetUIText(COMMON_TEXT, "owner_expedition") or locale.tooltip.owner
      local ownerStr = F_TEXT.SetColonFormat(ownerText, info.owner)
      if info.dtype ~= nil and info.id ~= nil and info.ptype ~= nil then
        ownerStr = string.format("%s(%s)", ownerStr, F_TEXT.SetSlashFormat(info.dtype, info.id, info.ptype))
      end
      lastLineIndex = fixedTooltip:AddLine(string.format("%s%s", color, ownerStr), "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.permission ~= nil then
      local str = F_TEXT.SetColonFormat(X2Locale:LocalizeUiText(HOUSING_TEXT, "permission"), GetPermissionText(info.permission))
      lastLineIndex = fixedTooltip:AddLine(string.format("%s%s", color, str), "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.progress ~= nil then
      local str = F_TEXT.SetColonFormat(locale.tooltip.progressCount, F_TEXT.SetSlashFormat(info.progress.curCount, info.progress.maxCount))
      lastLineIndex = fixedTooltip:AddLine(str, "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.loadedItemName ~= nil then
      local str = string.format("%s%s", F_COLOR.GetColor("medium_yellow", true), info.loadedItemName)
      lastLineIndex = fixedTooltip:AddLine(str, "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.freshnessRemainTime ~= nil then
      local remainTime = string.format("%s", locale.time.GetRemainDateToDateFormat(info.freshnessRemainTime, DATE_FORMAT_FILTER1))
      str = string.format("%s%s", F_COLOR.GetColor("medium_yellow", true), X2Locale:LocalizeUiText(COMMON_TEXT, "freshness_remain_time", remainTime), tooltip)
      lastLineIndex = fixedTooltip:AddLine(str, "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.freshnessTooltip ~= nil then
      local str = string.format("%s%s", F_COLOR.GetColor("medium_yellow", true), info.freshnessTooltip)
      lastLineIndex = fixedTooltip:AddLine(str, "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.chillRemainTime ~= nil then
      local remainTime = string.format("%s", locale.time.GetRemainDateToDateFormat(info.chillRemainTime, DATE_FORMAT_FILTER1))
      str = string.format("%s%s", F_COLOR.GetColor("medium_yellow", true), X2Locale:LocalizeUiText(COMMON_TEXT, "chill_remain_time", remainTime, tostring(info.chillingPercent)), tooltip)
      lastLineIndex = fixedTooltip:AddLine(str, "", FONT_SIZE.MIDDLE, "left", align, 0)
    elseif info.chillingRate == 100 then
      str = string.format("%s%s", F_COLOR.GetColor("medium_yellow", true), X2Locale:LocalizeUiText(COMMON_TEXT, "chill_inf_time"), tooltip)
      lastLineIndex = fixedTooltip:AddLine(str, "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.displayTime ~= nil and 0 < info.displayTime then
      local labelStr = info.timeLabel or GetUIText(TOOLTIP_TEXT, "left_time")
      local growingStr = string.format("%s %s", labelStr, MakeTimeString(info.displayTime))
      lastLineIndex = fixedTooltip:AddLine(string.format("%s%s", color, growingStr), "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.isFree ~= nil and info.isFree == true then
      lastLineIndex = fixedTooltip:AddLine(string.format("%s%s", color, locale.tooltip.freeLooting), "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if info.crafterName ~= nil then
      local str = F_TEXT.SetColonFormat(locale.tooltip.crafter, info.crafterName)
      lastLineIndex = fixedTooltip:AddLine(string.format("%s%s", F_COLOR.GetColor("medium_yellow", true), str), "", FONT_SIZE.MIDDLE, "left", align, 0)
    end
    if lastLineIndex ~= nil then
      ShowFixedTooltip("doodad")
    end
  end,
  SIM_DOODAD_MSG = function(code)
    if code == nil then
      HideTooltip()
      simDoodadCode = "none"
    elseif simDoodadCode ~= code then
      SetTooltip(code)
      simDoodadCode = code
    end
  end
}
interactionWindow:SetHandler("OnEvent", function(this, event, ...)
  interactionEvents[event](...)
end)
interactionWindow:RegisterEvent("DRAW_DOODAD_SIGN_TAG")
interactionWindow:RegisterEvent("DRAW_DOODAD_TOOLTIP")
interactionWindow:RegisterEvent("SIM_DOODAD_MSG")
interactionWindow:Show(false)
