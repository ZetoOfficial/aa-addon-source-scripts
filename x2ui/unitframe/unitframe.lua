local HP_BAR_STYLES = {
  hostile = {
    short = STATUSBAR_STYLE.S_HP_HOSTILE,
    long = STATUSBAR_STYLE.L_HP_HOSTILE
  },
  neutral = {
    short = STATUSBAR_STYLE.S_HP_NEUTRAL,
    long = STATUSBAR_STYLE.L_HP_NEUTRAL
  },
  friendly = {
    short = STATUSBAR_STYLE.S_HP_FRIENDLY,
    long = STATUSBAR_STYLE.L_HP_FRIENDLY
  },
  team = {
    long = STATUSBAR_STYLE.HP_PARTY
  },
  preemtive_strike = {
    short = STATUSBAR_STYLE.S_HP_PREEMTIVE_STRIKE,
    long = STATUSBAR_STYLE.L_HP_PREEMTIVE_STRIKE
  }
}
local MP_BAR_STYLES = {
  short = STATUSBAR_STYLE.S_MP,
  long = STATUSBAR_STYLE.L_MP
}
local HP_BAR_NAME_COLOR = {
  hostile = "target_frame_name_hostile",
  neutral = "target_frame_name_neutral",
  friendly = "target_frame_name_friendly"
}
local GetSlashAndPercentFormat = function(first, second, percent)
  return string.format("%s (%s%%)", F_TEXT.SetSlashFormat(first, second), percent)
end
function CreateUnitFrame(id, parent, frameType)
  parent = parent or "UIParent"
  local w = SetViewOfUnitFrame(id, parent, frameType)
  local event = w.eventWindow
  local dist = false
  local hpBar = w.hpBar
  local mpBar = w.mpBar
  hpBar.statusBar:SetMinMaxValues(0, 1000)
  mpBar.statusBar:SetMinMaxValues(0, 1000)
  w.frameType = frameType
  w.target = nil
  w.party = false
  w.unableGageAni = true
  w.barStyleKey = nil
  w.barSizeKey = nil
  w.drag = false
  w.hpBar.stackUpdate = true
  w.hpBar.maxStackCount = 0
  w.hpBar.curStackCount = 0
  function w:UpdateAll()
    self:UpdateLevel()
    self:UpdateName()
    self:UpdateHpMp()
    self:UpdateBuffDebuff()
    self:UpdateTooltip()
    self:UpdateLeaderMark()
    self:UpdateMarker()
    self:UpdateLootIcon()
    self:UpdatePVPIcon()
    self:UpdateCombatIcon()
    self:UpdateStyle()
  end
  function w:UpdateStyle()
    self:UpdateFrameStyle()
    self:UpdateBarStyle()
    if self.UpdateStyle_Post then
      self:UpdateStyle_Post()
    end
    self:UpdateExtent()
    self:UpdateNameWidth()
  end
  function w:SetTarget(target)
    self.target = target
    self:UpdateAll()
    self:SetHandler("OnUpdate", self.OnUpdate)
  end
  function w:SetVisibleHealthText(visible)
    self.hpBar.hpLabel:Show(visible)
    self.hpBar.hpStackLabel:Show(visible)
  end
  function w:SetVisibleBuffDebuffText(visible)
    self.buffWindow:ShowLifeTime(visible)
    self.debuffWindow:ShowLifeTime(visible)
  end
  function w:SetLevel(level, heirLevel)
    self.level:ChangedLevel(level, heirLevel)
    self:ShowHeirIcon(heirLevel)
  end
  function w:SetHp(curHp, maxHp, percentHp)
    curHp = curHp or "0"
    maxHp = maxHp or "0"
    local statusBarAni = false
    local aniTime = 0
    self.hpBar.statusBar:SetMinMaxValuesForString("0", maxHp)
    if self.hpBar.statusBar:IsChangeAfterImageColor(curHp) == true then
      statusBarAni = true
      aniTime = 4596373779694328218
    end
    if self.unableGageAni or self.target ~= "player" and self.target ~= "target" then
      statusBarAni = false
    end
    local hpSplitCount = X2Unit:UnitHealthBarSplit(self.target)
    local oneStackHp = maxHp
    local preHpStack = 0
    local curHpStack = 0
    local curHpBar = curHp
    local stackUpdate = false
    if w.frameType == UNIT_FRAME_TYPE.TARGET and hpSplitCount > 0 then
      oneStackHp = math.floor(tonumber(maxHp) / hpSplitCount)
      curHpStack = math.floor(tonumber(curHp) / oneStackHp)
      if curHpStack == hpSplitCount then
        curHpStack = curHpStack - 1
      end
      curHpBar = tonumber(curHp) - oneStackHp * curHpStack
      if self.hpBar.stackBar ~= nil then
        preHpStack = self.hpBar.curStackCount or curHpStack
        self.hpBar.stackBar:SetMinMaxValues(0, 1)
        if curHpStack > 0 then
          self.hpBar.stackBar:SetValue(1, false, 0)
        else
          self.hpBar.stackBar:SetValue(0)
        end
      end
      if curHpStack ~= preHpStack then
        statusBarAni = false
        aniTime = 0
        stackUpdate = true
      end
      self.hpBar.statusBar:SetMinMaxValues(0, oneStackHp)
      self.hpBar.statusBar:SetValue(curHpBar or 0, statusBarAni, aniTime)
      statusBarAni = false
      aniTime = 0
      self.hpBar.statusBarAfterImage:SetMinMaxValues(0, oneStackHp)
      if self.hpBar.statusBarAfterImage:GetValue() > tostring(curHpBar) then
        statusBarAni = true
        aniTime = 4599075939470750515
      end
      if self.unableGageAni or self.target ~= "player" and self.target ~= "target" then
        statusBarAni = false
      end
      if curHpStack ~= preHpStack then
        statusBarAni = false
      end
      self.hpBar.statusBarAfterImage:SetValue(curHpBar or 0, statusBarAni, aniTime)
    else
      self.hpBar.statusBar:SetValueForString(curHp or "0", statusBarAni, aniTime)
      statusBarAni = false
      aniTime = 0
      self.hpBar.statusBarAfterImage:SetMinMaxValuesForString("0", maxHp)
      if curHp < self.hpBar.statusBarAfterImage:GetValue() then
        statusBarAni = true
        aniTime = 4599075939470750515
      end
      if self.unableGageAni or self.target ~= "player" and self.target ~= "target" then
        statusBarAni = false
      end
      self.hpBar.statusBarAfterImage:SetValueForString(curHp or "0", statusBarAni, aniTime)
    end
    self.hpBar.maxStackCount = hpSplitCount
    self.hpBar.curStackCount = curHpStack
    self.hpBar.stackUpdate = stackUpdate
    self.unableGageAni = false
    local show = GetOptionItemValue(OIT_SHOWHEATLTHNUMBER) == 1
    self.hpBar.hpLabel:Show(show)
    local hpStr = string.format("%s", curHp)
    if percentHp ~= nil then
      hpStr = string.format("%s (%s%%)", hpStr, percentHp)
    end
    self.hpBar.hpLabel:SetText(hpStr)
    self.hpBar.hpStackLabel:Show(w.frameType == UNIT_FRAME_TYPE.TARGET and hpSplitCount > 0 and 0 < tonumber(curHp))
    local hpStackStr = string.format("x%d", curHpStack + 1)
    self.hpBar.hpStackLabel:SetText(hpStackStr)
  end
  function w:SetMp(curMp, maxMp, percentMp)
    curMp = curMp or "0"
    maxMp = maxMp or "0"
    self.mpBar.statusBar:SetMinMaxValuesForString("0", maxMp)
    self.mpBar.statusBar:SetValueForString(curMp)
    local show = GetOptionItemValue(OIT_SHOWMAGICPOINTNUMBER) == 1
    self.mpBar.mpLabel:Show(show)
    local mpStr = string.format("%s", curMp)
    if percentMp ~= nil then
      mpStr = string.format("%s (%s%%)", mpStr, percentMp)
    end
    self.mpBar.mpLabel:SetText(mpStr)
  end
  function w:ShowLeaderMark(show)
    show = show or false
    self.leaderMark:Show(show)
  end
  function w:ShowPVPIcon(stringId, on)
    local stringUnitId = X2Unit:GetUnitId(self.target)
    if stringUnitId == nil then
      return
    end
    if stringUnitId ~= stringId then
      return
    end
    self.pvpIcon:Show(on)
  end
  function w:ShowLootIcon(show)
    show = show or false
    self.lootIcon:Show(show)
  end
  function w:ShowCombatIcon(show)
    show = show or false
    self.combatIcon:SetVisible(show)
  end
  function w:UpdateLevel()
    local level = X2Unit:UnitLevel(self.target) or 0
    local heirLevel = X2Unit:UnitHeirLevel(self.target) or 0
    self:SetLevel(level, heirLevel)
  end
  function w:UpdateName()
    local name = X2Unit:UnitName(self.target) or ""
    self.name:SetText(name)
  end
  function w:UpdateHpMp()
    local curHp, maxHp, percentHp = X2Unit:UnitHealthInfo(self.target)
    if self.target == "player" then
      LifeAlertEffect(curHp, maxHp)
      if PlayerFrameLifeAlertEffect ~= nil then
        PlayerFrameLifeAlertEffect(curHp, maxHp)
      end
    end
    if curHp ~= nil and maxHp ~= nil then
      self:SetHp(curHp, maxHp, percentHp)
    end
    local curMp, maxMp, percentMp = X2Unit:UnitManaInfo(self.target)
    self:SetMp(curMp, maxMp, percentMp)
  end
  function w:UpdateBuffDebuff()
    w.buffWindow:BuffUpdate(self.target)
    w.debuffWindow:BuffUpdate(self.target)
    if w.hiddenWindow then
      w.hiddenWindow:BuffUpdate(self.target)
    end
  end
  local brightGreenColor = F_COLOR.GetColor("bright_green", true)
  function w:UpdateTooltip()
    self.tooltipText = ""
    self.gradeText = ""
    if X2Unit:UnitIsOffline(self.target) == true then
      return
    end
    local unit_type = X2Unit:GetUnitType(self.target)
    if unit_type == "transfer" then
      self.tooltipText = string.format([[
%s
%s]], locale.unitFrame.transfer, UFT_NAME)
    elseif unit_type == "npc" then
      local str = ""
      local npcTypeString = X2Unit:GetNpcInfo(self.target)
      if npcTypeString ~= nil then
        str = npcTypeString
      else
        local kind = X2Unit:GetTargetKindType(self.target)
        if kind ~= nil then
          str = locale.kindName[kind]
        end
      end
      local grade = GetUnitGrade(self.target)
      if grade ~= nil then
        local gradeHexColor = F_COLOR.GetUnitGradeColorHexFormat(tostring(grade))
        if unitframeLocale.tooltipForceLeft then
          if str ~= "" then
            str = string.format([[
%s
%s%s|r]], str, gradeHexColor, X2Locale:LocalizeUiText(UNIT_GRADE_TEXT, grade))
          else
            str = string.format("%s%s", gradeHexColor, X2Locale:LocalizeUiText(UNIT_GRADE_TEXT, grade))
          end
        else
          self.gradeText = string.format("%s%s", gradeHexColor, X2Locale:LocalizeUiText(UNIT_GRADE_TEXT, grade))
        end
      end
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.tooltip.hp, GetSlashAndPercentFormat(UFT_CURHP, UFT_MAXHP, UFT_PERHP)))
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.tooltip.mp, GetSlashAndPercentFormat(UFT_CURMP, UFT_MAXMP, UFT_PERMP)))
      self.tooltipText = str
    elseif unit_type == "housing" or unit_type == "slave" or unit_type == "shipyard" then
      local unitId = X2Unit:GetUnitId(self.target)
      local unitInfo = X2Unit:GetUnitInfoById(unitId)
      local str = ""
      if unitInfo.owner_name ~= nil then
        local ownerText = unitInfo.house_category == "expedition_house" and GetUIText(COMMON_TEXT, "owner_expedition") or locale.tooltip.owner
        str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(ownerText, unitInfo.owner_name))
      end
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.tooltip.hp, GetSlashAndPercentFormat(UFT_CURHP, UFT_MAXHP, UFT_PERHP)))
      self.tooltipText = str
    elseif unit_type == "mate" then
      local unitId = X2Unit:GetUnitId(self.target)
      local unitInfo = X2Unit:GetUnitInfoById(unitId)
      local str = ""
      if unitInfo.owner_name ~= nil then
        str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.tooltip.owner, unitInfo.owner_name))
      end
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.tooltip.hp, GetSlashAndPercentFormat(UFT_CURHP, UFT_MAXHP, UFT_PERHP)))
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.tooltip.mp, GetSlashAndPercentFormat(UFT_CURMP, UFT_MAXMP, UFT_PERMP)))
      self.tooltipText = str
    elseif unit_type == "portal" then
      self.tooltipText = locale.unitFrame.portal
    else
      local templates = X2Unit:GetTargetAbilityTemplates(self.target)
      if templates == nil then
        return
      end
      local abilityNames = ""
      local abilityIndex = {}
      for index = 1, #templates do
        local ability = templates[index]
        abilityIndex[index] = ability.index
        if ability.name ~= "invalid ability" then
          if abilityNames == "" then
            abilityNames = locale.common.abilityNameWithStr(ability.name)
          else
            abilityNames = string.format("%s, %s", abilityNames, locale.common.abilityNameWithStr(ability.name))
          end
        end
      end
      local featureSet = X2Player:GetFeatureSet()
      local str = ""
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.community.job, string.format("%s (%s)", F_UNIT.GetCombinedAbilityName(abilityIndex[1], abilityIndex[2], abilityIndex[3]), abilityNames)))
      str = F_TEXT.SetEnterString(str, string.format("%s%s|r", brightGreenColor, F_TEXT.SetColonFormat(locale.tooltip.hp, GetSlashAndPercentFormat(UFT_CURHP, UFT_MAXHP, UFT_PERHP))))
      str = F_TEXT.SetEnterString(str, string.format("%s%s|r", brightGreenColor, F_TEXT.SetColonFormat(locale.tooltip.mp, GetSlashAndPercentFormat(UFT_CURMP, UFT_MAXMP, UFT_PERMP))))
      str = F_TEXT.SetEnterString(str, string.format("%s%s|r", F_COLOR.GetColor("bright_blue", true), F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "gear_score"), UFT_GEARSCORE)))
      if featureSet.hero and not X2BattleField:IsInGlobalField() and not X2Indun:IsEntranceIndunMatch() then
        str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.tooltip.leadership, UFT_PERIOD_LEADERSHIP))
      end
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.unitFrame.pvp_honor_point, UFT_PVPHONOR))
      str = F_TEXT.SetEnterString(str, F_TEXT.SetColonFormat(locale.unitFrame.pvp_kill_point, UFT_PVPKILL))
      local unitVisualRace = X2Unit:UnitVisualRace(self.target)
      if unitVisualRace ~= nil and X2Unit:UnitRace(self.target) ~= unitVisualRace then
        str = F_TEXT.SetEnterString(str, locale.unitFrame.visualRaceState)
      end
      self.tooltipText = str
    end
  end
  function w:UpdateLeaderMark()
    local authority = X2Unit:UnitTeamAuthority(self.target)
    if authority ~= nil then
      self:ShowLeaderMark(true)
      self.leaderMark:SetMark(authority, true)
    else
      self:ShowLeaderMark(false)
    end
  end
  function w:UpdateLootIcon()
    local targetName = X2Unit:UnitName(self.target)
    local name = X2Team:GetTeamDistributorName()
    if name == targetName then
      self:ShowLootIcon(true)
    else
      self:ShowLootIcon(false)
    end
  end
  function w:UpdatePVPIcon()
    local stringId = X2Unit:GetUnitId(self.target)
    local forceAttack = X2Unit:UnitIsForceAttack(self.target)
    self:ShowPVPIcon(stringId, forceAttack)
  end
  function w:UpdateCombatIcon()
    if self:IsVisible() ~= true then
      return
    end
    local isCombatState = X2Unit:UnitCombatState(self.target)
    if self.combatIcon:IsVisible() == isCombatState then
      return
    end
    self:ShowCombatIcon(isCombatState)
  end
  function w:UpdateMarker()
    self.marker:SetVisible(self.marker:SetMarker(X2Unit:GetOverHeadMarker(self.target)))
    self:UpdateMarkerAnchor()
  end
  function w:UpdateMarkerAnchor()
    if self.marker == nil then
      return
    end
    self.marker:RemoveAllAnchors()
    if self.leaderMark:IsVisible() then
      self.marker:AddAnchor("LEFT", self.leaderMark, "RIGHT", -1, -1)
    else
      self.marker:AddAnchor("LEFT", self.name, "RIGHT", 0, 0)
    end
  end
  function w:IsPreemtiveStrike()
    local unitType, detailType = F_UNIT.GetUnitType(self.target)
    local isPreemtiveStrike = detailType == "npc" and X2Unit:UnitCombatState(self.target) and X2Unit:IsFirstHitByMeOrMyTeam(self.target) == false
    return isPreemtiveStrike
  end
  function w:GetBarStyleKey()
    if self:IsPreemtiveStrike() then
      return "preemtive_strike"
    end
    if self.frameType == UNIT_FRAME_TYPE.PARTY then
      return "team"
    end
    return self:GetCombatRelationship()
  end
  function w:GetCombatRelationship()
    local faction = X2Unit:GetCombatRelationshipStr(self.target)
    if faction == nil then
      return "neutral"
    end
    return faction
  end
  function w:GetBarSizeKey()
    local grade = GetUnitGrade(self.target)
    if grade == "weak" then
      return "short"
    else
      return "long"
    end
  end
  function w:UpdateBarSize(styleKey, sizeKey)
    local coordsKey
    if styleKey == "team" then
      coordsKey = "hp_party"
      self.hpBar.statusBar:SetBarTextureByKey(coordsKey)
      if self.hpBar.stackBar ~= nil then
        self.hpBar.stackBar:SetBarTextureByKey(coordsKey)
      end
      if self.hpBar.statusBarAfterImage ~= nil then
        coordsKey = sizeKey ~= "short" and "hp_white" or "hp_white_short"
        self.hpBar.statusBarAfterImage:SetBarTextureByKey(coordsKey)
      end
      coordsKey = sizeKey ~= "short" and "mp_party" or "mp_party_short"
      self.mpBar.statusBar:SetBarTextureByKey(coordsKey)
    else
      coordsKey = sizeKey ~= "short" and "hp" or "hp_short"
      self.hpBar.statusBar:SetBarTextureByKey(coordsKey)
      if self.hpBar.stackBar ~= nil then
        self.hpBar.stackBar:SetBarTextureByKey(coordsKey)
      end
      if self.hpBar.statusBarAfterImage ~= nil then
        coordsKey = sizeKey ~= "short" and "hp_white" or "hp_white_short"
        self.hpBar.statusBarAfterImage:SetBarTextureByKey(coordsKey)
      end
      coordsKey = sizeKey ~= "short" and "mp" or "mp_short"
      self.mpBar.statusBar:SetBarTextureByKey(coordsKey)
    end
  end
  function w:UpdateBarStyle()
    if X2Unit:GetUnitId(self.target) == nil then
      return
    end
    local styleKey = self:GetBarStyleKey()
    local sizeKey = self:GetBarSizeKey()
    local hpBarStyleKey = self.hpBarStyleKey
    if styleKey == nil or sizeKey == nil then
      return
    end
    if self.barStyleKey ~= styleKey or self.barSizeKey ~= sizeKey then
      self:UpdateBarSize(styleKey, sizeKey)
    end
    local maxSplitCount = self.hpBar.maxStackCount or 0
    local curSplitCount = self.hpBar.curStackCount or 0
    if self.frameType == UNIT_FRAME_TYPE.TARGET and maxSplitCount > 0 then
      local relationShip = X2Unit:GetCombatRelationshipStr(self.target)
      self.name.style:SetColorByKey(HP_BAR_NAME_COLOR[relationShip] or "white")
      local splitColorKeys = self.hpBar.statusBarSplitColors
      local splitColorCount = #self.hpBar.statusBarSplitColors
      local colorIndex, color
      local suffix_color = styleKey == "preemtive_strike" and "_dark" or ""
      if self.hpBar.stackUpdate == true or self.barStyleKey ~= styleKey then
        local colorKey = ""
        if curSplitCount > 0 then
          colorIndex = (maxSplitCount - curSplitCount + 1) % splitColorCount + 1
          colorKey = string.format("%s%s", splitColorKeys[colorIndex], suffix_color)
          self.hpBar.stackBar:SetBarColorByKey(colorKey)
        end
        colorIndex = (maxSplitCount - curSplitCount) % splitColorCount + 1
        colorKey = string.format("%s%s", splitColorKeys[colorIndex], suffix_color)
        self.hpBar.statusBar:SetBarColorByKey(colorKey)
        self.hpBar.statusBarAfterImage:SetBarColorByKey(colorKey)
      end
      hpBarStyleKey = "split"
    else
      self.name.style:SetColorByKey("white")
      if hpBarStyleKey ~= "default" or self.barStyleKey ~= styleKey then
        if self.hpBar.stackBar ~= nil then
          self.hpBar.stackBar:SetValue(0)
        end
        self.hpBar:ApplyBarColor(HP_BAR_STYLES[styleKey][sizeKey])
        hpBarStyleKey = "default"
      end
    end
    self.mpBar:ApplyBarColor(MP_BAR_STYLES[sizeKey])
    self.barStyleKey = styleKey
    self.barSizeKey = sizeKey
    self.hpBarStyleKey = hpBarStyleKey
  end
  function w:SetFrameStyle_Player()
    self.level:Show(true)
    self.name:RemoveAllAnchors()
    self.name:AddAnchor("BOTTOMLEFT", self.level, "BOTTOMRIGHT", 2, -1)
    self.mpBar:Show(true)
    self.combatIcon:RemoveAllAnchors()
    self.combatIcon:AddAnchor("TOPLEFT", self.hpBar, -UNIT_FRAME_COMBAT_ICON_OFFSET, -UNIT_FRAME_COMBAT_ICON_OFFSET)
    self.combatIcon:AddAnchor("BOTTOMRIGHT", self.mpBar, UNIT_FRAME_COMBAT_ICON_OFFSET, UNIT_FRAME_COMBAT_ICON_OFFSET)
    self.buffWindow:RemoveAllAnchors()
    self.buffWindow:AddAnchor("TOPLEFT", self.mpBar, "BOTTOMLEFT", 2, 4)
  end
  function w:SetFrameStyle_ETC()
    self.level:Show(false)
    self.name:RemoveAllAnchors()
    self.name:AddAnchor("TOPLEFT", self, 0, 9)
    self.pvpIcon:Show(false)
    self.lootIcon:Show(false)
    self.leaderMark:Show(false)
    self.mpBar:Show(false)
    self.buffWindow:RemoveAllAnchors()
    self.buffWindow:AddAnchor("TOPLEFT", self.hpBar, "BOTTOMLEFT", 2, 4)
    self.combatIcon:RemoveAllAnchors()
    self.combatIcon:AddAnchor("TOPLEFT", self.hpBar, -UNIT_FRAME_COMBAT_ICON_OFFSET, -UNIT_FRAME_COMBAT_ICON_OFFSET)
    self.combatIcon:AddAnchor("BOTTOMRIGHT", self.hpBar, UNIT_FRAME_COMBAT_ICON_OFFSET, UNIT_FRAME_COMBAT_ICON_OFFSET)
  end
  function w:UpdateFrameStyle()
    local _, detailType = F_UNIT.GetUnitType(self.target)
    if detailType == nil then
      return
    end
    if detailType == "slave" or detailType == "housing" or detailType == "transfer" or detailType == "shipyard" then
      self:SetFrameStyle_ETC()
    else
      self:SetFrameStyle_Player()
    end
  end
  local timeCheck = 0
  function w:OnUpdate(dt)
    timeCheck = timeCheck + dt
    if timeCheck < 100 then
      return
    end
    timeCheck = dt
    if w.Update ~= nil and w:Update(dt) == false then
      return
    end
    if w.frameType == UNIT_FRAME_TYPE.TARGET and X2Unit:GetTargetUnitId() == nil then
      w:Show(false)
      return
    end
    if X2Unit:UnitIsOffline(self.target) == true then
      return
    end
    self:UpdateBuffDebuff()
    self:UpdateCombatIcon()
    self:UpdateHpMp()
    self:UpdateBarStyle()
    self:UpdateMarker()
  end
  function event:OnClick(arg)
    RaiseUnitFrameTooltip()
    if w.Click ~= nil and w:Click(arg) ~= nil then
      return
    end
    if arg == "LeftButton" then
      X2Unit:TargetUnit(w.target)
    end
  end
  event:SetHandler("OnClick", event.OnClick)
  function event:OnEnter()
    if w.Enter ~= nil and w:Enter() ~= nil then
      return
    end
    w.tooltipText = w.tooltipText or ""
    w.gradeText = w.gradeText or ""
    if w.tooltipText ~= "" then
      ShowUnitFrameTooltip(w.target, w.tooltipText, w.gradeText, w.eventWindow, w.hpBar)
    end
  end
  event:SetHandler("OnEnter", event.OnEnter)
  function event:OnLeave()
    if w.Leave ~= nil and w:Leave() ~= nil then
      return
    end
    HideUnitFrameTooltip()
  end
  event:SetHandler("OnLeave", event.OnLeave)
  local OnDragStart = function(delegator, callbacker)
    HideTooltip()
    local shift = X2Input:IsShiftKeyDown()
    if delegator.DragStart ~= nil then
      local result = delegator:DragStart(arg, shift)
      if result ~= nil then
        return
      end
    end
    delegator:StartMoving()
    delegator.drag = true
  end
  event:SetDelegator("OnDragStart", w, OnDragStart)
  local OnDragStop = function(delegator, callbacker)
    if delegator.DragStop ~= nil then
      local result = delegator:DragStop()
      if result ~= nil then
        return
      end
    end
    delegator.drag = false
    delegator:StopMovingOrSizing()
  end
  event:SetDelegator("OnDragStop", w, OnDragStop)
  local events = {
    SET_OVERHEAD_MARK = function(this, unitId, index, visible)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:UpdateMarker()
      this:UpdateNameWidth()
    end,
    UNIT_COMBAT_STATE_CHANGED = function(this, bool, unitId)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:ShowCombatIcon(bool)
    end,
    TEAM_MEMBERS_CHANGED = function(this, reason, value)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateLootIcon()
      this:UpdateLeaderMark()
      this:UpdateMarker()
      this:UpdateNameWidth()
      if (X2BattleField:IsInGlobalField() or X2Indun:IsEntranceIndunMatch()) and reason ~= "refresh" and reason ~= "moved" then
        X2BattleField:RequestLeaveUserList()
      end
    end,
    UNIT_NAME_CHANGED = function(this, unitId)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:UpdateName()
      this:UpdateNameWidth()
    end,
    TEAM_JOINTED = function(this)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateLeaderMark()
      this:UpdateMarkerAnchor()
    end,
    TEAM_JOINT_BROKEN = function(this)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateLeaderMark()
      this:UpdateMarkerAnchor()
    end,
    LOOTING_RULE_MASTER_CHANGED = function(this)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateLootIcon()
    end,
    LOOTING_RULE_METHOD_CHANGED = function(this)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateLootIcon()
    end,
    FORCE_ATTACK_CHANGED = function(this, unitId, on)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:ShowPVPIcon(unitId, on)
    end,
    LEVEL_CHANGED = function(this, _, unitId)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:UpdateLevel()
    end,
    HEIR_LEVEL_UP = function(this, _, unitId)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:UpdateLevel()
    end,
    UNITFRAME_ABILITY_UPDATE = function(this, unitId)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:UpdateTooltip()
    end,
    STARTED_DUEL = function(this)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateBarStyle()
    end,
    ENDED_DUEL = function(this)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateBarStyle()
    end,
    UI_PERMISSION_UPDATE = function(this)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateTooltip()
    end,
    LEAVED_INSTANT_GAME_ZONE = function(this)
      if this:IsVisible() ~= true then
        return
      end
      this:UpdateTooltip()
    end,
    DOMINION_GUARD_TOWER_UPDATE_TOOLTIP = function(this, unitId)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:UpdateTooltip()
    end,
    UPDATE_HOUSING_TOOLTIP = function(this, unitId)
      if this:IsVisible() ~= true then
        return
      end
      if unitId ~= X2Unit:GetUnitId(this.target) then
        return
      end
      this:UpdateTooltip()
    end,
    PLAYER_VISUAL_RACE = function(this)
      this:UpdateTooltip()
    end
  }
  w.events = events
  w:SetHandler("OnEvent", function(this, event, ...)
    w.events[event](this, ...)
  end)
  RegistUIEvent(w, w.events)
  function w:AddOnEvent(key, func)
    self.events[key] = func
  end
  function w:AddOnEvents(events)
    for key, func in pairs(events) do
      self:AddOnEvent(key, func)
    end
    RegistUIEvent(self, events)
  end
  return w
end
