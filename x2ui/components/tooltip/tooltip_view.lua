local UI_SCALE_STEP_OFFSET = 10
function CreateSection(id, parent, useSeparate)
  if id == nil or parent == nil then
    UIParent:DevLog("CreateTooltipSection Error")
    return
  end
  if useSeparate == nil then
    useSeparate = true
  end
  local section = parent:CreateChildWidget("emptywidget", id, 0, true)
  section:Show(false)
  section:AddAnchor("TOPLEFT", parent, 30, 0)
  section:SetWidth(parent:GetWidth())
  section.useSeparate = useSeparate
  local upLine = CreateLine(section, "TYPE1")
  upLine:SetVisible(true)
  upLine:AddAnchor("TOPLEFT", section, 0, -5)
  section.upLine = upLine
  function section:SetSectionWidth(width)
    self:BindWidth(width)
    self.upLine:SetWidth(width)
  end
  return section
end
local BLUE_TOOLTIP_DEFAULT_DELAY_TIME = 200
ONLY_BASE = 1
FIRST_COMPARE = 2
SECOND_COMPARE = 3
BASE_NO_ANCHOR_OFFSET = 4
BASE_WITH_COMPARE_EXTENT = 5
ITEM_COMPARE = 1
ITEM_LINK_COMPARE = 2
SKILL_COMPARE = 3
local function CreateBlueTooltip(id, kind, compareType)
  local needCreateWindow = kind == TOOLTIP_KIND.ITEM_LINK or kind == TOOLTIP_KIND.QUEST_LINK
  local blueTooltip
  if needCreateWindow then
    blueTooltip = CreateWindow(id, "UIParent")
    if compareType == nil then
      blueTooltip.titleBar:SetHeight(20)
      blueTooltip.titleBar.closeButton:RemoveAllAnchors()
      blueTooltip.titleBar.closeButton:AddAnchor("TOPRIGHT", blueTooltip.titleBar, -4, 4)
      blueTooltip.titleBar.closeButton:SetStyle("btn_close_mini")
    else
      blueTooltip.titleBar:Show(false)
      blueTooltip:EnablePick(false, true)
    end
  else
    blueTooltip = CreateEmptyWindow(id, "UIParent")
    blueTooltip:SetUILayer("tooltip")
    blueTooltip:EnablePick(false, true)
  end
  if kind == TOOLTIP_KIND.ITEM_LINK and compareType == nil then
    function blueTooltip:HideCompareTooltip()
      local group = tooltipGroups[TOOLTIP_KIND.ITEM_LINK]
      for i = 1, #group do
        if tooltip.tooltipWindows[group[i]] ~= nil and tooltip.tooltipWindows[group[i]].compareType == ITEM_LINK_COMPARE then
          tooltip.tooltipWindows[group[i]]:ShowTooltip(false)
        end
      end
    end
    function blueTooltip:OnHide()
      self:HideCompareTooltip()
    end
    blueTooltip:SetHandler("OnHide", blueTooltip.OnHide)
  end
  blueTooltip.compareType = compareType
  blueTooltip:Show(false)
  blueTooltip:SetExtent(260, 100)
  blueTooltip:AddAnchor("CENTER", "UIParent", 0, 0)
  CreateTooltipDrawable(blueTooltip)
  blueTooltip.delayTime = BLUE_TOOLTIP_DEFAULT_DELAY_TIME
  blueTooltip.fadeTime = 50
  blueTooltip.currentSections = {}
  blueTooltip.minWindowWidth = 250
  function blueTooltip:ClearSection()
    if self.currentSections == nil then
      return
    end
    for i = 1, #self.currentSections do
      self.currentSections[i]:Show(false)
    end
    self.currentSections = nil
  end
  function blueTooltip:OnShow()
    self:ResetSetctions()
  end
  blueTooltip:SetHandler("OnShow", blueTooltip.OnShow)
  function blueTooltip:GetTotalSectionHeight()
    if self.currentSections == nil then
      return
    end
    local totalHeight = 1
    for i = 1, #self.currentSections do
      local section = self.currentSections[i]
      local emptySection = false
      local height = section:GetHeight()
      totalHeight = totalHeight + height + section.anchorY
    end
    return totalHeight
  end
  function blueTooltip:ResetSetctions()
    if self.currentSections == nil then
      return
    end
    local firstSection = false
    for i = 1, #self.currentSections do
      local section = self.currentSections[i]
      local emptySection = false
      local height = section:GetHeight()
      if height == 0 then
        section:Show(false)
        emptySection = true
      end
      section.upLine:SetVisible(false)
      section:Show(false)
      if not emptySection then
        if firstSection == false then
          firstSection = true
          section:AddAnchor("TOPLEFT", self, 17, 17)
          section.anchorY = 17
          section.upLine:SetVisible(false)
        else
          section:AddAnchor("TOPLEFT", self.currentSections[#self.currentSections - 1], "BOTTOMLEFT", 0, 10)
          section.upLine:SetVisible(section.useSeparate)
          section.anchorY = 10
        end
        section:Show(true)
      end
    end
  end
  function blueTooltip:PushSection(section)
    if section == nil or section.SetInfo == nil then
      return
    end
    if self.currentSections == nil then
      self.currentSections = {}
    end
    self.currentSections[#self.currentSections + 1] = section
    if #self.currentSections == 1 then
      self:BindWidth(self.minWindowWidth)
      section:AddAnchor("TOPLEFT", self, 17, 17, false)
      section.anchorY = 17
      section:SetSectionWidth(self.minWindowWidth - 34)
      section.upLine:SetVisible(false)
    else
      section:AddAnchor("TOPLEFT", self.currentSections[#self.currentSections - 1], "BOTTOMLEFT", 0, 10, false)
      section.anchorY = 10
      section:SetSectionWidth(self.currentSections[#self.currentSections - 1]:GetWidth())
      section.upLine:SetVisible(true)
    end
    section:Show(true)
  end
  function blueTooltip:SetInfo(tipInfo, equiped)
    if self.currentSections == nil then
      return
    end
    self:ApplyUIScale(true)
    self:SetScale(UIParent:GetUIScale())
    self.tooltipItemAndSkill:ClearLines()
    for i = 1, #self.currentSections do
      if self.currentSections[i].SetInfo ~= nil then
        self.currentSections[i]:SetInfo(self.tooltipItemAndSkill, tipInfo, equiped)
      end
    end
    local count = #self.currentSections
    local _, baseY = self:GetOffset()
    local _, y = self.currentSections[1]:GetOffset()
    local _, cy = self.currentSections[count]:GetOffset()
    local _, height = self.currentSections[count]:GetExtent()
    local windowHeight = cy + height - y + (y - baseY) * 2
    self.adjustUIScale = UIParent:GetUIScale()
    while windowHeight * self.adjustUIScale > UIParent:GetScreenHeight() do
      self.adjustUIScale = F_LAYOUT.GetUIScaleValueByOptionWindowValue(F_LAYOUT.GetUIScaleValueByRealValue(self.adjustUIScale) - UI_SCALE_STEP_OFFSET)
    end
    if self.adjustUIScale ~= UIParent:GetUIScale() then
      local temp = 100 - F_LAYOUT.GetUIScaleValueByRealValue(self.adjustUIScale)
      local percent = (100 + temp) / 100
      self.minWindowWidth = self.minWindowWidth * percent
      self:SetScale(self.adjustUIScale)
      self:BindWidth(self.minWindowWidth)
      self.tooltipItemAndSkill:ClearLines()
      for i = 1, #self.currentSections do
        if self.currentSections[i].SetInfo ~= nil then
          self.currentSections[i]:SetInfo(self.tooltipItemAndSkill, tipInfo, equiped)
          self.currentSections[i]:SetSectionWidth(self.minWindowWidth - 34)
        end
      end
    end
    self:ApplyUIScale(false)
  end
  function blueTooltip:GetSize()
    local windowHeight = 5
    local windowWidth = self.minWindowWidth
    for i = 1, #self.currentSections do
      windowHeight = windowHeight + self.currentSections[i]:GetHeight() + self.currentSections[i].anchorY
      if windowWidth < self.currentSections[i]:GetWidth() then
        windowWidth = self.currentSections[i]:GetWidth()
      end
    end
    return windowWidth, windowHeight
  end
  local LeftRightlocationToAnchorSet = {
    {
      "LEFT",
      "RIGHT",
      10,
      "LEFT"
    },
    {
      "RIGHT",
      "LEFT",
      -10,
      "RIGHT"
    },
    {
      "LEFT",
      "LEFT",
      10,
      "LEFT"
    },
    {
      "RIGHT",
      "RIGHT",
      -10,
      "RIGHT"
    }
  }
  local TryLeftRightLocateTooltip = function(location, stickFrom, stickTo, windowWidth, adjustUIScale)
    local screenWidth = UIParent:GetScreenWidth()
    local tX, _ = stickTo:GetEffectiveOffset()
    local tWidth, _ = stickTo:GetEffectiveExtent()
    local fWidth, _ = stickFrom:GetEffectiveExtent()
    local emptyWidth
    if location == 1 then
      emptyWidth = tX
    elseif location == 2 then
      emptyWidth = screenWidth - (tX + tWidth)
    elseif location == 3 then
      emptyWidth = tX + fWidth
    elseif location == 4 then
      return true
    else
      return false
    end
    if windowWidth > F_LAYOUT.CalcDontApplyUIScale(emptyWidth, adjustUIScale) then
      return false
    end
    return true
  end
  local defaultTooltipAnchor = 10
  local TopBottomlocationToAnchorSet = {
    {
      "BOTTOM",
      "TOP",
      -defaultTooltipAnchor,
      "TOP"
    },
    {
      "TOP",
      "BOTTOM",
      defaultTooltipAnchor,
      "TOP"
    }
  }
  local function TryTopBottomLocateTooltip(location, stickFrom, stickTo, windowHeight, adjustUIScale)
    local screenHeight = UIParent:GetScreenHeight()
    local _, tY = stickTo:GetEffectiveOffset()
    local _, tHeight = stickTo:GetEffectiveExtent()
    local _, fHeight = stickFrom:GetEffectiveExtent()
    local emptyHeight
    if location == 1 then
      emptyHeight = screenHeight - (tY + tHeight)
    elseif location == 2 then
      emptyHeight = tY
    else
      return defaultTooltipAnchor
    end
    if windowHeight > F_LAYOUT.CalcDontApplyUIScale(emptyHeight, adjustUIScale) then
      if location == 2 then
        return F_LAYOUT.CalcDontApplyUIScale(fHeight - tY, adjustUIScale)
      else
        return 0
      end
    end
    if location == 1 then
      return -defaultTooltipAnchor
    end
    return defaultTooltipAnchor
  end
  function blueTooltip:MakeAnchorText(stickTo, windowWidth, windowHeight)
    local leftOrRight = 1
    for i = 1, #LeftRightlocationToAnchorSet do
      if TryLeftRightLocateTooltip(i, self, stickTo, windowWidth, self.adjustUIScale) then
        leftOrRight = i
        break
      end
    end
    local topOrBottom = 1
    local topBottomAnchor = defaultTooltipAnchor
    for i = 1, #TopBottomlocationToAnchorSet do
      topBottomAnchor = TryTopBottomLocateTooltip(i, self, stickTo, windowHeight, self.adjustUIScale)
      if topBottomAnchor ~= 0 then
        topOrBottom = i
        break
      end
    end
    local arrV = TopBottomlocationToAnchorSet[topOrBottom][1]
    local arrH = LeftRightlocationToAnchorSet[leftOrRight][1]
    local srrV = TopBottomlocationToAnchorSet[topOrBottom][2]
    local srrH = LeftRightlocationToAnchorSet[leftOrRight][2]
    local insetY = topBottomAnchor
    local insetX = LeftRightlocationToAnchorSet[leftOrRight][3]
    local stickMeV = TopBottomlocationToAnchorSet[topOrBottom][4]
    local stickMeH = LeftRightlocationToAnchorSet[leftOrRight][4]
    if stickType == FIRST_COMPARE then
      arrV = ""
      srrV = ""
      stickMeV, stickMeH = nil, nil
    elseif stickType == SECOND_COMPARE then
      arrH = ""
      srrH = ""
      stickMeV, stickMeH = nil, nil
    end
    local ach = string.format("%s%s", arrV, arrH)
    local sch = string.format("%s%s", srrV, srrH)
    self.stickMeV = stickMeV
    self.stickMeH = stickMeH
    return sch, ach, insetX, insetY
  end
  function blueTooltip:MakeAnchorCombinedTipText(stickTo, combinedExtent)
    local windowWidth, windowHeight = combinedExtent.width, combinedExtent.height
    return self:MakeAnchorText(stickTo, windowWidth, windowHeight)
  end
  function blueTooltip:MakeAnchorTextSingle(stickTo)
    local windowWidth, windowHeight = self:GetSize()
    return self:MakeAnchorText(stickTo, windowWidth, windowHeight)
  end
  function blueTooltip:SetDelayTime(ms)
    self.delayTime = ms
  end
  function blueTooltip:SetFadeingTime(ms)
    self.fadeTime = ms
  end
  function blueTooltip:ShowTooltip(wantShow, stickTo, stickType, combinedExtent)
    if wantShow == false then
      self.delayTime = BLUE_TOOLTIP_DEFAULT_DELAY_TIME
      self:Show(false)
      self.tooltipItemAndSkill:ClearLines()
      return
    end
    self.needShow = true
    self.delayDurationTime = self.delayTime
    self.fadeDurationTime = self.fadeTime
    self.delayDone = false
    self.fadeDone = false
    self:Show(true)
    local windowWidth = self.minWindowWidth
    for i = 1, #self.currentSections do
      if windowWidth < self.currentSections[i]:GetWidth() then
        windowWidth = self.currentSections[i]:GetWidth()
      end
    end
    local count = #self.currentSections
    local _, baseY = self:GetOffset()
    local _, y = self.currentSections[1]:GetOffset()
    local _, cy = self.currentSections[count]:GetOffset()
    local _, height = self.currentSections[count]:GetExtent()
    local windowHeight = cy + height - y + (y - baseY) + (y - baseY)
    self:SetExtent(self.minWindowWidth, windowHeight)
    if stickTo == nil then
      return
    end
    local posX, posY = UIParent:GetCursorPosition()
    local screenWidth = UIParent:GetScreenWidth()
    local screenHeight = UIParent:GetScreenHeight()
    local myAnchor, targetAnchor
    local insetX, insetY = 0, 0
    stickType = stickType or ONLY_BASE
    if stickType == FIRST_COMPARE then
      local stickMeV = stickTo.stickMeV
      local stickMeH = stickTo.stickMeH
      if stickMeV == nil then
        stickMeV = "TOP"
      end
      if stickMeH == nil then
        stickMeH = "LEFT"
      end
      targetAnchor = string.format("%s%s", stickMeV, stickMeH)
      if stickMeH == "LEFT" then
        myAnchor = string.format("%sRIGHT", stickMeV)
      else
        myAnchor = string.format("%sLEFT", stickMeV)
      end
      self.stickMeV = stickMeV
      self.stickMeH = stickMeH
    elseif stickType == SECOND_COMPARE then
      targetAnchor = string.format("%s%s", stickTo.stickMeV, stickTo.stickMeH)
      if stickTo.stickMeH == "LEFT" then
        myAnchor = string.format("%sRIGHT", stickTo.stickMeV)
      else
        myAnchor = string.format("%sLEFT", stickTo.stickMeV)
      end
    elseif stickType == BASE_NO_ANCHOR_OFFSET then
      if posY > screenHeight / 2 then
        myAnchor = "BOTTOM"
        targetAnchor = "TOP"
      else
        myAnchor = "TOP"
        targetAnchor = "BOTTOM"
      end
      if posX > screenWidth / 2 then
        myAnchor = string.format("%sRIGHT", myAnchor)
        targetAnchor = string.format("%sRIGHT", targetAnchor)
      else
        myAnchor = string.format("%sLEFT", myAnchor)
        targetAnchor = string.format("%sLEFT", targetAnchor)
      end
    elseif stickType == BASE_WITH_COMPARE_EXTENT and combinedExtent ~= nil then
      myAnchor, targetAnchor, insetX, insetY = self:MakeAnchorCombinedTipText(stickTo, combinedExtent)
    else
      myAnchor, targetAnchor, insetX, insetY = self:MakeAnchorTextSingle(stickTo)
    end
    self:RemoveAllAnchors()
    if stickTo == nil then
      self:AddAnchor("LEFT", "UIParent", 0, 0)
    else
      self:AddAnchor(myAnchor, stickTo, targetAnchor, insetX, insetY)
    end
    self:Raise()
  end
  function blueTooltip:OnUpdate(dt)
    if self.delayDurationTime == nil then
      return
    end
    if self.needShow == true then
      self:SetAlpha(0)
    end
    self.delayDurationTime = self.delayDurationTime - dt
    if self.delayDurationTime < 0 then
      self.delayDurationTime = 0
    end
    if self.delayDurationTime <= 0 and self.needShow then
      self.delayDone = true
      self.needShow = false
    end
    if self.delayDone ~= true then
      return
    end
    self.fadeDurationTime = self.fadeDurationTime - dt
    if 0 > self.fadeDurationTime then
      self.fadeDurationTime = 0
      self.fadeDone = true
    end
    local progress = self.fadeTime - self.fadeDurationTime
    self:SetAlpha(progress / self.fadeTime)
    if self.tipType ~= nil and X2Unit:GetUnitId("player") ~= nil then
      local buffInfo, skillInfo
      if self.tipType == "buff" then
        if self.bufTarget.target ~= nil and self.bufTarget.index ~= nil then
          buffInfo = X2Unit:UnitBuffTooltip(self.bufTarget.target, self.bufTarget.index, BIK_RUNTIME_TIMELEFT)
        end
      elseif self.tipType == "debuff" then
        if self.bufTarget.target ~= nil and self.bufTarget.index ~= nil then
          buffInfo = X2Unit:UnitDeBuffTooltip(self.bufTarget.target, self.bufTarget.index, BIK_RUNTIME_TIMELEFT)
        end
      elseif self.tipType == "skill" and self.skillInfo ~= nil then
        skillInfo = X2Skill:GetSkillTooltip(self.skillInfo.type, 0, SIK_DESCRIPTION)
      end
      if buffInfo ~= nil then
        self.buffInfo.timeLeft = buffInfo.timeLeft
        self.buffInfo.timeUnit = buffInfo.timeUnit
        self:SetInfo(self.buffInfo)
      end
      if skillInfo ~= nil then
        self.skillInfo.description = skillInfo.description
        self:SetInfo(self.skillInfo)
      end
    end
  end
  blueTooltip:SetHandler("OnUpdate", blueTooltip.OnUpdate)
  return blueTooltip
end
function ChangeTooltipTexture(widget, kind)
  kind = kind == nil and "origin" or kind
  if kind == "origin" then
    widget.bg:SetTextureInfo("tooltip_origin_bg")
  elseif kind == "compare" then
    widget.bg:SetTextureInfo("tooltip_bg")
  elseif kind == "linked" then
    widget.bg:SetTextureInfo("tooltip_bg_blue")
  end
end
function DefaultTooltipSetting(widget)
  widget.style:SetColorByKey("soft_brown")
  widget:SetInset(10, 10, 10, 10)
  widget.style:SetSnap(true)
end
tooltip = {}
tooltip.rootWnd = CreateEmptyWindow("tooltipRootWnd", "UIParent")
tooltip.rootWnd:EnablePick(false, true)
tooltip.rootWnd:SetExtent(5, 5)
tooltip.rootWnd:AddAnchor("TOPLEFT", "UIParent", -100, 0)
tooltip.rootWnd:SetUILayer("tooltip")
ADDON:RegisterContentWidget(UIC_GAME_TOOLTIP_WND, tooltip.rootWnd)
tooltip.rootWnd:Show(true)
tooltip.window = tooltip.rootWnd:CreateChildWidget("gametooltip", "tooltip.window", 0, true)
tooltip.window:EnablePick(false, true)
tooltip.window:SetExtent(250, 20)
tooltip.window:AddAnchor("TOPLEFT", "UIParent", 100, 100)
tooltip.window:Show(false)
DefaultTooltipSetting(tooltip.window)
CreateTooltipDrawable(tooltip.window)
tooltip.num = 10
tooltip.tooltipWindows = {}
tooltip.itemTitles = {}
tooltip.securityState = {}
tooltip.userMusicInfos = {}
tooltip.treasureInfos = {}
tooltip.locationInfos = {}
tooltip.itemLookState = {}
tooltip.itemTimeInfos = {}
tooltip.itemEvolvingExpInfos = {}
tooltip.itemEvolvingGainExp = {}
tooltip.itemInfos = {}
tooltip.specialty = {}
tooltip.attrInfos = {}
tooltip.itemSocketInfos = {}
tooltip.gearScore = {}
tooltip.itemInfosEx = {}
tooltip.descriptions = {}
tooltip.effectDescriptions = {}
tooltip.setItemsInfo = {}
tooltip.etcItemsInfo = {}
tooltip.crafterInfo = {}
tooltip.priceLimitInfo = {}
tooltip.sellables = {}
tooltip.options = {}
tooltip.portalInfos = {}
tooltip.crimeInfo = {}
tooltip.mountInfo = {}
tooltip.uccViewer = {}
tooltip.preview = {}
tooltip.skillTitles = {}
tooltip.skillSimpleInfo = {}
tooltip.skillTimeInfo = {}
tooltip.skillEffectInfo = {}
tooltip.skillDescs = {}
tooltip.skillSynergyInfos = {}
tooltip.skillBodys = {}
tooltip.buffInfos = {}
tooltip.questBody = {}
tooltip.craftOrderInfo = {}
local CreateSynergyIcons = function(parent, isLeftAnchor)
  local synergyIcon1 = parent:CreateIconDrawable("artwork")
  if isLeftAnchor then
    synergyIcon1:AddAnchor("TOPLEFT", parent, 0, 0)
  else
    synergyIcon1:AddAnchor("TOPRIGHT", parent, 0, 0)
  end
  synergyIcon1:SetExtent(30, 30)
  parent.synergyIcon1 = synergyIcon1
  local bg = parent:CreateDrawable(TEXTURE_PATH.HUD, "buff_back", "background")
  bg:AddAnchor("TOPLEFT", synergyIcon1, -2, -2)
  bg:AddAnchor("BOTTOMRIGHT", synergyIcon1, 2, 2)
  synergyIcon1.bg = bg
  local deco = parent:CreateDrawable(TEXTURE_PATH.HUD, "debuff_deco", "overlay")
  deco:AddAnchor("TOP", synergyIcon1, 0, -2)
  synergyIcon1.deco = deco
  local synergyIcon2 = parent:CreateIconDrawable("artwork")
  synergyIcon2:AddAnchor("TOPRIGHT", synergyIcon1, "TOPLEFT", 0, 0)
  synergyIcon2:SetExtent(30, 30)
  parent.synergyIcon2 = synergyIcon2
  local bg = parent:CreateDrawable(TEXTURE_PATH.HUD, "buff_back", "background")
  bg:AddAnchor("TOPLEFT", synergyIcon2, -2, -2)
  bg:AddAnchor("BOTTOMRIGHT", synergyIcon2, 2, 2)
  synergyIcon2.bg = bg
  local deco = parent:CreateDrawable(TEXTURE_PATH.HUD, "debuff_deco", "overlay")
  deco:AddAnchor("TOP", synergyIcon2, 0, -2)
  synergyIcon2.deco = deco
end
local function MakeTooltip(i, kind, compareType)
  tooltip.tooltipWindows[i] = CreateBlueTooltip(string.format("tooltipWindows[%d]", i), kind, compareType)
  tooltip.tooltipWindows[i].tooltipItemAndSkill = tooltip.tooltipWindows[i]:CreateChildWidget("gametooltip", "tooltipItemAndSkill", 0, true)
  tooltip.tooltipWindows[i].tooltipItemAndSkill:Show(true)
  tooltip.tooltipWindows[i].tooltipItemAndSkill:AddAnchor("TOPLEFT", tooltip.tooltipWindows[i], 10, 10)
  tooltip.tooltipWindows[i].tooltipItemAndSkill:AddAnchor("TOPRIGHT", tooltip.tooltipWindows[i], -10, 10)
  tooltip.tooltipWindows[i].tooltipItemAndSkill:SetAutoWordwrap(true)
  DefaultTooltipSetting(tooltip.tooltipWindows[i].tooltipItemAndSkill)
  tooltip.tooltipWindows[i].tooltipItemAndSkill.style:SetSnap(true)
  if kind == TOOLTIP_KIND.ITEM or kind == TOOLTIP_KIND.ITEM_LINK or kind == TOOLTIP_KIND.BUFF then
    tooltip.itemTitles[i] = CreateSection(string.format("itemTitles[%d]", i), tooltip.tooltipWindows[i])
    tooltip.itemInfosEx[i] = CreateSection(string.format("itemInfosEx[%d]", i), tooltip.tooltipWindows[i])
    tooltip.specialty[i] = CreateSection(string.format("specialty[%d]", i), tooltip.tooltipWindows[i])
    tooltip.itemInfos[i] = CreateSection(string.format("itemInfos[%d]", i), tooltip.tooltipWindows[i])
    tooltip.descriptions[i] = CreateSection(string.format("descriptions[%d]", i), tooltip.tooltipWindows[i])
    tooltip.effectDescriptions[i] = CreateSection(string.format("effectDescriptions[%d]", i), tooltip.tooltipWindows[i])
    local iconFrame = tooltip.itemTitles[i]:CreateChildWidget("emptywidget", "iconFrame", 0, true)
    iconFrame:SetExtent(ICON_SIZE.DEFAULT, ICON_SIZE.DEFAULT)
    iconFrame:AddAnchor("TOPLEFT", tooltip.itemTitles[i], 0, 0)
    local slotBackground = iconFrame:CreateDrawable(TEXTURE_PATH.HUD, "slot_bg", "background")
    slotBackground:AddAnchor("TOPLEFT", iconFrame, 0, 0)
    slotBackground:AddAnchor("BOTTOMRIGHT", iconFrame, 0, 0)
    local icon = iconFrame:CreateIconDrawable("artwork")
    icon:AddAnchor("TOPLEFT", iconFrame, 1, 1)
    icon:AddAnchor("BOTTOMRIGHT", iconFrame, -1, -1)
    iconFrame.icon = icon
    if kind == TOOLTIP_KIND.BUFF then
      tooltip.buffInfos[i] = CreateSection(string.format("buffInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.skillBodys[i] = CreateSection(string.format("skillBodys[%d]", i), tooltip.tooltipWindows[i])
    else
      local equipIcon = iconFrame:CreateDrawable(TEXTURE_PATH.TOOLTIP, "equip", "overlay")
      equipIcon:AddAnchor("BOTTOM", iconFrame, 0, 0)
      iconFrame.equipIcon = equipIcon
      W_ICON.CreatePackIcon(iconFrame)
      W_ICON.CreateDyeingIcon(iconFrame)
      local blackImage = iconFrame:CreateColorDrawableByKey("common_black_bg", "overlay")
      blackImage:SetVisible(false)
      blackImage:SetExtent(ICON_SIZE.DEFAULT - 2, ICON_SIZE.DEFAULT - 2)
      blackImage:AddAnchor("CENTER", icon, 0, 0)
      iconFrame.blackImage = blackImage
      W_ICON.CreateDisableEnchantItemIcon(iconFrame, "artwork")
      W_ICON.CreateLockIcon(iconFrame)
      W_ICON.CreateLookIcon(iconFrame, "artwork")
      W_ICON.CreateLifeTimeIcon(iconFrame, "artwork")
      W_ICON.CreateOpenPaperItemIcon(iconFrame, "artwork")
      if baselibLocale.itemSideEffect == true then
        W_ICON.DrawItemSideEffectBackground(iconFrame)
      end
      tooltip.itemTimeInfos[i] = CreateSection(string.format("itemTimeInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.itemLookState[i] = CreateSection(string.format("itemLookState[%d]", i), tooltip.tooltipWindows[i])
      tooltip.securityState[i] = CreateSection(string.format("securityState[%d]", i), tooltip.tooltipWindows[i])
      tooltip.userMusicInfos[i] = CreateSection(string.format("userMusicInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.treasureInfos[i] = CreateSection(string.format("treasureInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.locationInfos[i] = CreateSection(string.format("locationInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.itemEvolvingExpInfos[i] = CreateSection(string.format("itemEvolvingExpInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.itemEvolvingGainExp[i] = CreateSection(string.format("itemEvolvingGainExp[%d]", i), tooltip.tooltipWindows[i])
      tooltip.attrInfos[i] = CreateSection(string.format("attrInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.itemSocketInfos[i] = CreateSection(string.format("itemSocketInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.itemSocketInfos[i].socket = {}
      for index = 1, MAX_ITEM_SOCKETS do
        local btn = CreateIconButton(string.format("socket[%d]", index), tooltip.itemSocketInfos[i])
        btn:Show(false)
        btn:SetExtent(ICON_SIZE.SOCKET, ICON_SIZE.SOCKET)
        local target = index == 1 and tooltip.itemSocketInfos[i] or tooltip.itemSocketInfos[i].socket[index - 1]
        btn:AddAnchor("TOPLEFT", target, "BOTTOMLEFT", 0, 1)
        F_SLOT.ApplySlotSkin(btn, btn.back, SLOT_STYLE.SOCKET)
        tooltip.itemSocketInfos[i].socket[index] = btn
      end
      tooltip.gearScore[i] = CreateSection(string.format("gearScore[%d]", i), tooltip.tooltipWindows[i])
      tooltip.setItemsInfo[i] = CreateSection(string.format("setItemsInfo[%d]", i), tooltip.tooltipWindows[i])
      tooltip.setItemsInfo[i].setItem = {}
      for index = 1, MAX_SET_ITEMS do
        local btn = CreateIconButton(string.format("setItem[%d]", index), tooltip.setItemsInfo[i])
        btn:Show(false)
        btn:SetExtent(ICON_SIZE.SET_ITEM, ICON_SIZE.SET_ITEM)
        F_SLOT.ApplySlotSkin(btn, btn.back, SLOT_STYLE.SOCKET)
        if index == 1 then
          btn:AddAnchor("TOPLEFT", tooltip.setItemsInfo[i], 0, 0)
        elseif index == MAX_SET_ITEMS / 2 + 1 then
          btn:AddAnchor("TOPLEFT", tooltip.setItemsInfo[i].setItem[1], "BOTTOMLEFT", 0, 3)
        else
          btn:AddAnchor("LEFT", tooltip.setItemsInfo[i].setItem[index - 1], "RIGHT", 3, 0)
        end
        tooltip.setItemsInfo[i].setItem[index] = btn
        local itemBg = btn:CreateDrawable(TEXTURE_PATH.TOOLTIP, "icon_frame", "overlay")
        itemBg:SetVisible(false)
        itemBg:AddAnchor("TOPLEFT", btn, 0, 0)
        itemBg:AddAnchor("BOTTOMRIGHT", btn, 0, 0)
        btn.itemBg = itemBg
      end
      tooltip.etcItemsInfo[i] = CreateSection(string.format("etcItemsInfo[%d]", i), tooltip.tooltipWindows[i])
      tooltip.options[i] = CreateSection(string.format("options[%d]", i), tooltip.tooltipWindows[i])
      tooltip.portalInfos[i] = CreateSection(string.format("portalInfos[%d]", i), tooltip.tooltipWindows[i])
      tooltip.crimeInfo[i] = CreateSection(string.format("crimeInfo[%d]", i), tooltip.tooltipWindows[i])
      tooltip.crafterInfo[i] = CreateSection(string.format("crafterInfo[%d]", i), tooltip.tooltipWindows[i])
      tooltip.priceLimitInfo[i] = CreateSection(string.format("priceLimitInfo[%d]", i), tooltip.tooltipWindows[i])
      tooltip.sellables[i] = CreateSection(string.format("sellables[%d]", i), tooltip.tooltipWindows[i])
      tooltip.sellables[i].kindImg = W_ICON.CreateTextBadge("sellKindBadge", tooltip.sellables[i], {
        info = {
          auction = {
            text = GetUIText(COMMON_TEXT, "registered_auction"),
            colorKey = "sky"
          },
          coffer = {
            text = GetUIText(COMMON_TEXT, "registered_coffer"),
            colorKey = "purple"
          }
        }
      })
      tooltip.sellables[i].kindImg:AddAnchor("LEFT", tooltip.sellables[i], 0, 5)
      tooltip.sellables[i].kindImg:Show(false)
      tooltip.mountInfo[i] = CreateSection(string.format("mountInfo[%d]", i), tooltip.tooltipWindows[i])
      tooltip.craftOrderInfo[i] = CreateSection(string.format("craftOrderInfo[%d]", i), tooltip.tooltipWindows[i])
      local uccWidth = 215
      local drawableAnchorOffset = 9
      tooltip.uccViewer[i] = CreateSection(string.format("uccViewer[%d]", i), tooltip.tooltipWindows[i])
      tooltip.uccViewer[i].uccWidth = uccWidth
      local group = tooltip.uccViewer[i]:CreateChildWidget("emptywidget", "group", 0, true)
      group:AddAnchor("TOP", tooltip.uccViewer[i], "TOP", 0, 0)
      group:SetExtent(uccWidth, uccWidth)
      group.uccBack = group:CreateImageDrawable(INVALID_ICON_PATH, "background")
      group.uccBack:AddAnchor("TOPLEFT", group, 0, 0)
      group.uccBack:SetExtent(uccWidth, uccWidth)
      group.uccFront = group:CreateImageDrawable(INVALID_ICON_PATH, "overlay")
      group.uccFront:AddAnchor("CENTER", group.uccBack, 0, 0)
      group.uccFront:SetExtent(uccWidth / 2, uccWidth / 2)
      group:Show(false)
      tooltip.uccViewer[i]:SetHeight(group:GetHeight())
    end
  elseif kind == TOOLTIP_KIND.SKILL then
    tooltip.skillTitles[i] = CreateSection(string.format("skillTitles[%d]", i), tooltip.tooltipWindows[i])
    tooltip.skillTitles[i]:SetHeight(15)
    local slotBackground = tooltip.skillTitles[i]:CreateDrawable(TEXTURE_PATH.HUD, "slot_bg", "background")
    slotBackground:AddAnchor("TOPLEFT", tooltip.skillTitles[i], "TOPLEFT", 0, 0)
    slotBackground:SetExtent(ICON_SIZE.DEFAULT, ICON_SIZE.DEFAULT)
    tooltip.skillTitles[i].slotBackground = slotBackground
    local icon = tooltip.skillTitles[i]:CreateIconDrawable("artwork")
    icon:AddAnchor("TOPLEFT", slotBackground, 1, 1)
    icon:AddAnchor("BOTTOMRIGHT", slotBackground, -1, -1)
    tooltip.skillTitles[i].icon = icon
    tooltip.skillSimpleInfo[i] = CreateSection(string.format("skillSimpleInfo[%d]", i), tooltip.tooltipWindows[i])
    tooltip.skillSimpleInfo[i]:SetHeight(80)
    if not tooltipLocale.forclyUseLeftSection then
      CreateSynergyIcons(tooltip.skillSimpleInfo[i], false)
    end
    tooltip.skillTimeInfo[i] = CreateSection(string.format("skillTimeInfo[%d]", i), tooltip.tooltipWindows[i])
    tooltip.skillTimeInfo[i]:SetHeight(80)
    tooltip.skillEffectInfo[i] = CreateSection(string.format("skillEffectInfo[%d]", i), tooltip.tooltipWindows[i])
    tooltip.skillEffectInfo[i]:SetHeight(80)
    if tooltipLocale.forclyUseLeftSection then
      CreateSynergyIcons(tooltip.skillEffectInfo[i], true)
    end
    tooltip.skillDescs[i] = CreateSection(string.format("skillDescs[%d]", i), tooltip.tooltipWindows[i])
    tooltip.skillDescs[i]:SetHeight(80)
    tooltip.skillSynergyInfos[i] = {}
    tooltip.skillBodys[i] = CreateSection(string.format("skillBodys[%d]", i), tooltip.tooltipWindows[i])
    tooltip.skillBodys[i]:SetHeight(35)
  elseif kind == TOOLTIP_KIND.QUEST_LINK then
    tooltip.questBody[i] = CreateSection(string.format("questBody[%d]", i), tooltip.tooltipWindows[i])
  elseif kind == TOOLTIP_KIND.PREVIEW then
    tooltip.preview[i] = CreateSection(string.format("uccViewer[%d]", i), tooltip.tooltipWindows[i])
    tooltip.preview[i].img = tooltip.preview[i]:CreateImageDrawable(INVALID_ICON_PATH, "background")
    tooltip.preview[i].img:AddAnchor("TOP", tooltip.preview[i], 0, 0)
    tooltip.preview[i].img:SetExtent(128, 128)
    tooltip.preview[i]:SetHeight(128)
  end
end
TOOLTIP_KIND = {
  ITEM = "item",
  ITEM_LINK = "itemlink",
  SKILL = "skill",
  BUFF = "buff",
  QUEST_LINK = "questlink",
  PREVIEW = "preview"
}
tooltipGroups = {}
MakeTooltip(1, TOOLTIP_KIND.ITEM, nil)
MakeTooltip(2, TOOLTIP_KIND.ITEM, ITEM_COMPARE)
MakeTooltip(3, TOOLTIP_KIND.ITEM, ITEM_COMPARE)
tooltipGroups[TOOLTIP_KIND.ITEM] = {
  1,
  2,
  3
}
MakeTooltip(4, TOOLTIP_KIND.ITEM_LINK, nil)
tooltip.tooltipWindows[4]:RemoveAllAnchors()
tooltip.tooltipWindows[4]:AddAnchor("BOTTOM", "UIParent", 0, -110)
tooltip.tooltipWindows[4].titleBar:Raise()
MakeTooltip(9, TOOLTIP_KIND.ITEM_LINK, ITEM_LINK_COMPARE)
tooltipGroups[TOOLTIP_KIND.ITEM_LINK] = {4, 9}
MakeTooltip(8, TOOLTIP_KIND.QUEST_LINK, nil)
tooltip.tooltipWindows[8]:RemoveAllAnchors()
tooltip.tooltipWindows[8]:AddAnchor("BOTTOM", "UIParent", 0, -110)
tooltip.tooltipWindows[8].titleBar:Raise()
tooltipGroups[TOOLTIP_KIND.QUEST_LINK] = {8}
MakeTooltip(5, TOOLTIP_KIND.SKILL, nil)
MakeTooltip(6, TOOLTIP_KIND.SKILL, SKILL_COMPARE)
tooltipGroups[TOOLTIP_KIND.SKILL] = {5, 6}
MakeTooltip(7, TOOLTIP_KIND.BUFF, nil)
tooltipGroups[TOOLTIP_KIND.BUFF] = {7}
MakeTooltip(10, TOOLTIP_KIND.PREVIEW, nil)
tooltipGroups[TOOLTIP_KIND.PREVIEW] = {10}
fixedTooltip = UIParent:CreateWidget("gametooltip", "fixedTooltip", "UIParent")
fixedTooltip:AddAnchor("TOPLEFT", "UIParent", 100, 100)
fixedTooltip:SetExtent(250, 20)
fixedTooltip:EnablePick(false, true)
DefaultTooltipSetting(fixedTooltip)
CreateTooltipDrawable(fixedTooltip)
local UpdateFixedTooltipAnchor = function()
  fixedTooltip:RemoveAllAnchors()
  fixedTooltip:AddAnchor("BOTTOMRIGHT", "UIParent", -20, -40)
end
local UpdateFixedTooltipDynamicAnchor = function()
  local mouseX, mouseY = X2Input:GetMousePos()
  local screenWidth = UIParent:GetScreenWidth()
  local screenHeight = UIParent:GetScreenHeight()
  local width, height = fixedTooltip:GetEffectiveExtent()
  local vertOver = screenHeight <= mouseY + height
  local horzOver = screenWidth <= mouseX + width
  mouseX = F_LAYOUT.CalcDontApplyUIScale(mouseX)
  mouseY = F_LAYOUT.CalcDontApplyUIScale(mouseY)
  fixedTooltip:RemoveAllAnchors()
  if vertOver and horzOver then
    fixedTooltip:AddAnchor("BOTTOMRIGHT", "UIParent", "TOPLEFT", mouseX, mouseY)
  elseif horzOver then
    fixedTooltip:AddAnchor("TOPRIGHT", "UIParent", "TOPLEFT", mouseX, mouseY + 20)
  elseif vertOver then
    fixedTooltip:AddAnchor("BOTTOMLEFT", "UIParent", "TOPLEFT", mouseX, mouseY)
  else
    fixedTooltip:AddAnchor("TOPLEFT", "UIParent", mouseX + 30, mouseY + 20)
  end
end
function fixedTooltip:SetDoodadAnchorFunc(nearCursor)
  if nearCursor then
    fixedTooltip.DoodadAnchorFunc = UpdateFixedTooltipDynamicAnchor
  else
    fixedTooltip.DoodadAnchorFunc = UpdateFixedTooltipAnchor
  end
end
fixedTooltip:SetDoodadAnchorFunc(X2Option:GetOptionItemValue(OIT_FIXEDTOOLTIPPOSITION) == 1)
function ShowFixedTooltip(unitType)
  if unitType == "doodad" then
    fixedTooltip:DoodadAnchorFunc()
  else
    UpdateFixedTooltipAnchor()
  end
  fixedTooltip:Show(true)
end
function ColorFromFactionAndSocial_Npc(faction, social)
  if faction == "hostile" then
    return F_COLOR.GetColor("red", true)
  else
    return F_COLOR.GetColor("faction_friendly_npc", true)
  end
end
function ColorFromFactionAndSocial_Pc(faction, social)
  if faction == "hostile" then
    return F_COLOR.GetColor("red", true)
  elseif social == "party" then
    return F_COLOR.GetColor("faction_party", true)
  elseif social == "raid" then
    return F_COLOR.GetColor("faction_raid", true)
  else
    return F_COLOR.GetColor("faction_friendly_pc", true)
  end
end
summaryTooltip = UIParent:CreateWidget("gametooltip", "summaryTooltip", "UIParent")
summaryTooltip:SetExtent(200, 10)
summaryTooltip:SetAutoWordwrap(true)
summaryTooltip:AddAnchor("TOPLEFT", "UIParent", 100, 100)
summaryTooltip.style:SetAlign(ALIGN_TOP_LEFT)
DefaultTooltipSetting(summaryTooltip)
CreateTooltipDrawable(summaryTooltip)
hotKeyOverrideTooltip = {}
hotKeyOverrideTooltip.width = 200
hotKeyOverrideTooltip.anchorOffsetRight = {-3, 0}
hotKeyOverrideTooltip.anchorOffsetLeft = {-3, 0}
hotKeyOverrideTooltip.window = CreateBlueTooltip("hotKeyOverrideTooltip.window", nil, nil)
hotKeyOverrideTooltip.window:SetExtent(hotKeyOverrideTooltip.width, 20)
hotKeyOverrideTooltip.window:SetUILayer("tooltip")
hotKeyOverrideTooltip.window:EnablePick(false, true)
hotKeyOverrideTooltip.window:Show(false)
hotKeyOverrideTooltip.text = UIParent:CreateWidget("gametooltip", "hotKeyOverrideTooltip.text", hotKeyOverrideTooltip.window)
hotKeyOverrideTooltip.text:Show(true)
hotKeyOverrideTooltip.text:SetAutoWordwrap(true)
hotKeyOverrideTooltip.text:AddAnchor("TOPLEFT", hotKeyOverrideTooltip.window, 11, 5)
hotKeyOverrideTooltip.text:AddAnchor("TOPRIGHT", hotKeyOverrideTooltip.window, -11, 5)
hotKeyOverrideTooltip.text.style:SetAlign(ALIGN_TOP_LEFT)
DefaultTooltipSetting(hotKeyOverrideTooltip.text)
unitFrameTooltip = UIParent:CreateWidget("unitframetooltip", "unitFrameTooltip", "UIParent")
unitFrameTooltip:EnablePick(false, true)
unitFrameTooltip:SetExtent(250, 20)
unitFrameTooltip:AddAnchor("TOPLEFT", "UIParent", 100, 100)
DefaultTooltipSetting(unitFrameTooltip)
CreateTooltipDrawable(unitFrameTooltip)
function CreateWorldInfoTooltip()
  local tooltip = UIParent:CreateWidget("gametooltip", "worldTooltip", "UIParent")
  tooltip:SetExtent(250, 20)
  tooltip:EnablePick(false, true)
  DefaultTooltipSetting(tooltip)
  CreateTooltipDrawable(tooltip)
  local worldName = tooltip:CreateChildWidget("textbox", "worldName", 0, true)
  worldName:AddAnchor("TOPLEFT", tooltip, 15, 10)
  worldName:AddAnchor("BOTTOMRIGHT", tooltip, "TOPRIGHT", -15, 10 + FONT_SIZE.LARGE)
  worldName.style:SetAlign(ALIGN_LEFT)
  worldName.style:SetFontSize(FONT_SIZE.LARGE)
  worldName:SetHeight(FONT_SIZE.LARGE)
  local line = CreateLine(tooltip, "TYPE1")
  line:SetVisible(true)
  line:AddAnchor("TOPLEFT", worldName, "BOTTOMLEFT", 0, 5)
  line:AddAnchor("TOPRIGHT", worldName, "BOTTOMRIGHT", 0, 5)
  local worldDescription = tooltip:CreateChildWidget("textbox", "worldDescription", 0, true)
  worldDescription:AddAnchor("TOPLEFT", line, "BOTTOMLEFT", 0, 5)
  worldDescription:AddAnchor("TOPRIGHT", line, "BOTTOMRIGHT", 0, 5)
  worldDescription.style:SetAlign(ALIGN_LEFT)
  worldDescription:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
  worldDescription:SetAutoResize(true)
  function tooltip:SetInfo(name, description)
    tooltip:SetExtent(1000, 10)
    worldName:SetText(name)
    worldDescription:SetText(description)
    local width = math.max(worldDescription:GetLongestLineWidth(), worldName:GetLongestLineWidth()) + 32
    local height = worldName:GetHeight() + worldDescription:GetHeight() + 35
    tooltip:SetExtent(width, height)
    tooltip:Show(true)
  end
  return tooltip
end
mapTooltip = UIParent:CreateWidget("gametooltip", "mapTooltip", tooltip.rootWnd)
mapTooltip:Show(false)
mapTooltip:AddAnchor("TOPLEFT", "UIParent", 100, 100)
mapTooltip:SetExtent(250, 20)
mapTooltip:EnablePick(false, true)
DefaultTooltipSetting(mapTooltip)
CreateTooltipDrawable(mapTooltip)
mapTooltip.line = CreateLine(mapTooltip, "TYPE1")
mapTooltip.line:SetVisible(false)
mapTooltip.line:AddAnchor("TOPLEFT", mapTooltip, 10, 28)
mapTooltip.line:AddAnchor("TOPRIGHT", mapTooltip, -10, 28)
mapTooltip.hpBar = mapTooltip:CreateChildWidget("window", "hpBar", 0, true)
mapTooltip.hpBar:AddAnchor("TOPLEFT", mapTooltip, "BOTTOMLEFT", 10, -25)
mapTooltip.hpBar:AddAnchor("BOTTOMRIGHT", mapTooltip, "BOTTOMRIGHT", -10, -10)
mapTooltip.hpBar:Show(false)
mapTooltip.hpBarBg = mapTooltip.hpBar:CreateColorDrawableByKey("map_hp_bar_bg", "background")
mapTooltip.hpBarBg:AddAnchor("TOPLEFT", mapTooltip.hpBar, 0, 0)
mapTooltip.hpBarBg:AddAnchor("BOTTOMRIGHT", mapTooltip.hpBar, 0, 0)
mapTooltip.hp = mapTooltip.hpBar:CreateColorDrawableByKey("map_hp_bar", "background")
mapTooltip.hp:AddAnchor("TOPLEFT", mapTooltip.hpBar, 0, 0)
mapTooltip.hp:AddAnchor("BOTTOMRIGHT", mapTooltip.hpBar, 0, 0)
mapTooltip.hpLabel = mapTooltip.hpBar:CreateChildWidget("label", "hpLabel", 0, true)
mapTooltip.hpLabel:AddAnchor("TOPLEFT", mapTooltip.hpBar, 0, 0)
mapTooltip.hpLabel:AddAnchor("BOTTOMRIGHT", mapTooltip.hpBar, 0, 0)
mapTooltip.hpLabel.style:SetFontSize(FONT_SIZE.SMALL)
