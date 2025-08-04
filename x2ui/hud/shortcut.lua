local shortcut = {hero = nil, zonePermission = nil}
local function CheckShortcutAnchor()
  local offsetX = 0
  local offsetY = UIParent:GetScreenHeight() / 2 - 105
  if shortcut.hero ~= nil then
    if shortcut.hero.timer:IsVisible() then
      offsetX = -245
    else
      offsetX = -6
    end
    shortcut.hero:RemoveAllAnchors()
    shortcut.hero:AddAnchor("BOTTOMRIGHT", "UIParent", "TOPRIGHT", offsetX, offsetY)
    offsetY = offsetY + -(shortcut.hero:GetHeight() + 10)
  end
end
local function CreateHeroShortcut(id, parent)
  local frame = UIParent:CreateWidget("emptywidget", id, parent)
  frame:SetExtent(60, 65)
  local ButtonFontColor = function()
    local color = {}
    color.normal = F_COLOR.GetColor("soft_yellow")
    color.highlight = F_COLOR.GetColor("yellow_ocher")
    color.pushed = F_COLOR.GetColor("yellow_ocher")
    color.disabled = F_COLOR.GetColor("gray")
    return color
  end
  local shortcutButton = frame:CreateChildWidget("button", "shortcutButton", 0, true)
  shortcutButton:Show(false)
  shortcutButton:SetExtent(100, 30)
  shortcutButton:SetInset(62, 0, 0, 0)
  shortcutButton:SetText(GetUIText(COMMON_TEXT, "show_hero_window"))
  shortcutButton.style:SetAlign(ALIGN_LEFT)
  shortcutButton.style:SetFontSize(FONT_SIZE.LARGE)
  SetButtonFontColor(shortcutButton, ButtonFontColor())
  local function LeftClickFunc()
    ADDON:ShowContent(UIC_HERO, true)
    frame:Show(false)
  end
  ButtonOnClickHandler(shortcutButton, LeftClickFunc)
  local textBg = shortcutButton:CreateDrawable(TEXTURE_PATH.HERO_SHORTCUT, "bg_text", "background")
  textBg:AddAnchor("LEFT", shortcutButton, -20, 0)
  shortcutButton:SetExtent(textBg:GetExtent())
  local shortcutLight = shortcutButton:CreateEffectDrawableByKey(TEXTURE_PATH.HERO_SHORTCUT, "light", "background")
  shortcutLight:SetVisible(false)
  shortcutLight:SetRepeatCount(1)
  shortcutLight:SetEffectPriority(1, "alpha", 4604480259023595110, 4604480259023595110)
  shortcutLight:SetEffectInitialColor(1, 1, 1, 1, 0)
  shortcutLight:SetEffectFinalColor(1, 1, 1, 1, 4600697235336603894)
  shortcutLight:SetEffectScale(1, 1, 1, 1, 1)
  shortcutLight:SetEffectPriority(2, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight:SetEffectInitialColor(2, 1, 1, 1, 4600697235336603894)
  shortcutLight:SetEffectFinalColor(2, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectRotate(2, 0, -15)
  shortcutLight:SetEffectScale(2, 1, 1, 1, 1)
  shortcutLight:SetEffectPriority(3, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight:SetEffectInitialColor(3, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectFinalColor(3, 1, 1, 1, 4593851763903000740)
  shortcutLight:SetEffectRotate(3, -15, 0)
  shortcutLight:SetEffectScale(3, 1, 1, 4605741266919258849, 1)
  shortcutLight:SetEffectPriority(4, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight:SetEffectInitialColor(4, 1, 1, 1, 4593851763903000740)
  shortcutLight:SetEffectFinalColor(4, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectRotate(4, 0, 15)
  shortcutLight:SetEffectScale(4, 4605741266919258849, 1, 1, 1)
  shortcutLight:SetEffectPriority(5, "rotate", 4600877379321698714, 4600877379321698714)
  shortcutLight:SetEffectInitialColor(5, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectFinalColor(5, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectRotate(5, 15, -15)
  shortcutLight:SetEffectScale(5, 1, 1, 1, 1)
  shortcutLight:SetEffectPriority(6, "alpha", 4602678819172646912, 4602678819172646912)
  shortcutLight:SetEffectInitialColor(6, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectFinalColor(6, 1, 1, 1, 4593851763903000740)
  shortcutLight:SetEffectRotate(6, -15, 0)
  shortcutLight:SetEffectScale(6, 1, 1, 4605741266919258849, 1)
  shortcutLight:SetEffectPriority(7, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight:SetEffectInitialColor(7, 1, 1, 1, 4593851763903000740)
  shortcutLight:SetEffectFinalColor(7, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectRotate(7, 0, -15)
  shortcutLight:SetEffectScale(7, 4605741266919258849, 1, 1, 1)
  shortcutLight:SetEffectPriority(8, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight:SetEffectInitialColor(8, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectFinalColor(8, 1, 1, 1, 4593851763903000740)
  shortcutLight:SetEffectRotate(8, -15, 0)
  shortcutLight:SetEffectScale(8, 1, 1, 4605741266919258849, 1)
  shortcutLight:SetEffectPriority(9, "alpha", 4602678819172646912, 4602678819172646912)
  shortcutLight:SetEffectInitialColor(9, 1, 1, 1, 4593851763903000740)
  shortcutLight:SetEffectFinalColor(9, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectRotate(9, 0, -15)
  shortcutLight:SetEffectScale(9, 4605741266919258849, 1, 1, 1)
  shortcutLight:SetEffectPriority(10, "alpha", 4602678819172646912, 4602678819172646912)
  shortcutLight:SetEffectInitialColor(10, 1, 1, 1, 4599075939470750515)
  shortcutLight:SetEffectFinalColor(10, 1, 1, 1, 4593851763903000740)
  shortcutLight:SetEffectRotate(10, -15, 0)
  shortcutLight:SetEffectScale(10, 1, 1, 4605741266919258849, 1)
  shortcutLight:SetEffectPriority(11, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight:SetEffectInitialColor(11, 1, 1, 1, 4593851763903000740)
  shortcutLight:SetEffectFinalColor(11, 1, 1, 1, 0)
  shortcutLight:SetEffectRotate(11, 0, 0)
  shortcutLight:SetEffectScale(11, 4605741266919258849, 1, 4605741266919258849, 1)
  local shortcutLight2 = shortcutButton:CreateEffectDrawableByKey(TEXTURE_PATH.HERO_SHORTCUT, "light", "background")
  shortcutLight2:SetVisible(false)
  shortcutLight2:SetRepeatCount(1)
  shortcutLight2:SetEffectPriority(1, "alpha", 4607632778762754458, 4607632778762754458)
  shortcutLight2:SetEffectInitialColor(1, 1, 1, 1, 0)
  shortcutLight2:SetEffectFinalColor(1, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectRotate(1, 0, 15)
  shortcutLight2:SetEffectScale(1, 4606732058837280358, 4606732058837280358, 4607632778762754458, 4607632778762754458)
  shortcutLight2:SetEffectPriority(2, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight2:SetEffectInitialColor(2, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectFinalColor(2, 1, 1, 1, 4602949035150289142)
  shortcutLight2:SetEffectRotate(2, 15, 0)
  shortcutLight2:SetEffectScale(2, 4607632778762754458, 4607632778762754458, 4606912202822375178, 4607632778762754458)
  shortcutLight2:SetEffectPriority(3, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight2:SetEffectInitialColor(3, 1, 1, 1, 4602949035150289142)
  shortcutLight2:SetEffectFinalColor(3, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectRotate(3, 0, -15)
  shortcutLight2:SetEffectScale(3, 4606912202822375178, 4607632778762754458, 4607632778762754458, 4607632778762754458)
  shortcutLight2:SetEffectPriority(4, "rotate", 4600877379321698714, 4600877379321698714)
  shortcutLight2:SetEffectInitialColor(4, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectFinalColor(4, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectRotate(4, -15, 15)
  shortcutLight2:SetEffectScale(4, 4606912202822375178, 4607632778762754458, 4607632778762754458, 4607632778762754458)
  shortcutLight2:SetEffectPriority(5, "alpha", 4602678819172646912, 4602678819172646912)
  shortcutLight2:SetEffectInitialColor(5, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectFinalColor(5, 1, 1, 1, 4602949035150289142)
  shortcutLight2:SetEffectRotate(5, 15, 0)
  shortcutLight2:SetEffectScale(5, 4607632778762754458, 4607632778762754458, 4606912202822375178, 4607632778762754458)
  shortcutLight2:SetEffectPriority(6, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight2:SetEffectInitialColor(6, 1, 1, 1, 4602949035150289142)
  shortcutLight2:SetEffectFinalColor(6, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectRotate(6, 0, 15)
  shortcutLight2:SetEffectScale(6, 4606912202822375178, 4607632778762754458, 1, 1)
  shortcutLight2:SetEffectPriority(7, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight2:SetEffectInitialColor(7, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectFinalColor(7, 1, 1, 1, 4602949035150289142)
  shortcutLight2:SetEffectRotate(7, 15, 0)
  shortcutLight2:SetEffectScale(7, 1, 1, 4606912202822375178, 4607632778762754458)
  shortcutLight2:SetEffectPriority(8, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight2:SetEffectInitialColor(8, 1, 1, 1, 4602949035150289142)
  shortcutLight2:SetEffectFinalColor(8, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectRotate(8, 0, 15)
  shortcutLight2:SetEffectScale(8, 4606912202822375178, 4607632778762754458, 4607632778762754458, 4607632778762754458)
  shortcutLight2:SetEffectPriority(9, "alpha", 4602678819172646912, 4602678819172646912)
  shortcutLight2:SetEffectInitialColor(9, 1, 1, 1, 4600877379321698714)
  shortcutLight2:SetEffectFinalColor(9, 1, 1, 1, 4602949035150289142)
  shortcutLight2:SetEffectRotate(9, 15, 0)
  shortcutLight2:SetEffectScale(9, 4607632778762754458, 4607632778762754458, 4606912202822375178, 4607632778762754458)
  shortcutLight2:SetEffectPriority(10, "alpha", 4600877379321698714, 4600877379321698714)
  shortcutLight2:SetEffectInitialColor(10, 1, 1, 1, 4602949035150289142)
  shortcutLight2:SetEffectFinalColor(10, 1, 1, 1, 0)
  shortcutLight2:SetEffectRotate(10, 0, 0)
  shortcutLight2:SetEffectScale(10, 4606912202822375178, 4607632778762754458, 4606912202822375178, 4607632778762754458)
  local shortcutShield = shortcutButton:CreateEffectDrawableByKey(TEXTURE_PATH.HERO_SHORTCUT, "shield_light", "background")
  shortcutShield:SetVisible(false)
  shortcutShield:SetRepeatCount(1)
  shortcutShield:SetEffectPriority(1, "alpha", 4604480259023595110, 4604480259023595110)
  shortcutShield:SetEffectInitialColor(1, 1, 1, 1, 0)
  shortcutShield:SetEffectFinalColor(1, 1, 1, 1, 4602678819172646912)
  shortcutShield:SetEffectScale(1, 1, 1, 4608083138725491507, 4608083138725491507)
  shortcutShield:SetEffectPriority(2, "alpha", 4603579539098121011, 4603579539098121011)
  shortcutShield:SetEffectInitialColor(2, 1, 1, 1, 4602678819172646912)
  shortcutShield:SetEffectFinalColor(2, 1, 1, 1, 0)
  shortcutShield:SetEffectScale(2, 4608083138725491507, 4608083138725491507, 1, 1)
  function shortcutButton:StartEffect()
    shortcutLight:SetVisible(true)
    shortcutLight2:SetVisible(true)
    shortcutShield:SetVisible(true)
    shortcutLight:SetStartEffect(true)
    shortcutLight2:SetStartEffect(true)
    shortcutShield:SetStartEffect(true)
  end
  local timer = frame:CreateChildWidget("emptywidget", "timer", 0, true)
  timer:Show(true)
  timer:AddAnchor("TOPLEFT", frame, 0, 0)
  timer:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  local function OnEnter(self)
    if shortcutButton:IsVisible() then
      return
    end
    SetTooltip(GetUIText(COMMON_TEXT, "aggregate_hero_election_result"), self)
  end
  timer:SetHandler("OnEnter", OnEnter)
  local light = timer:CreateEffectDrawableByKey(TEXTURE_PATH.HERO_SHORTCUT, "light", "background")
  light:SetVisible(false)
  light:SetRepeatCount(1)
  light:SetEffectPriority(1, "alpha", 4600877379321698714, 4600877379321698714)
  light:SetEffectInitialColor(1, 1, 1, 1, 4599075939470750515)
  light:SetEffectFinalColor(1, 1, 1, 1, 4591870180066957722)
  light:SetEffectRotate(1, 15, 0)
  light:SetEffectScale(1, 1, 4605741266919258849, 1, 1)
  light:SetEffectPriority(2, "alpha", 4600877379321698714, 4600877379321698714)
  light:SetEffectInitialColor(2, 1, 1, 1, 4593851763903000740)
  light:SetEffectFinalColor(2, 1, 1, 1, 4599075939470750515)
  light:SetEffectRotate(2, 0, 15)
  light:SetEffectScale(2, 4605741266919258849, 1, 1, 1)
  light:SetEffectPriority(3, "alpha", 4602678819172646912, 4602678819172646912)
  light:SetEffectInitialColor(3, 1, 1, 1, 4599075939470750515)
  light:SetEffectFinalColor(3, 1, 1, 1, 4599075939470750515)
  light:SetEffectRotate(3, 15, -15)
  light:SetEffectScale(3, 1, 1, 1, 1)
  light:SetEffectPriority(4, "alpha", 4600877379321698714, 4600877379321698714)
  light:SetEffectInitialColor(4, 1, 1, 1, 4599075939470750515)
  light:SetEffectFinalColor(4, 1, 1, 1, 0)
  light:SetEffectRotate(4, -15, 0)
  light:SetEffectScale(4, 1, 1, 4605741266919258849, 1)
  local light2 = timer:CreateEffectDrawableByKey(TEXTURE_PATH.HERO_SHORTCUT, "light", "background")
  light2:SetVisible(false)
  light2:SetRepeatCount(1)
  light2:SetEffectPriority(1, "alpha", 4600877379321698714, 4600877379321698714)
  light2:SetEffectInitialColor(1, 1, 1, 1, 4600877379321698714)
  light2:SetEffectFinalColor(1, 1, 1, 1, 4602678819172646912)
  light2:SetEffectRotate(1, 15, 0)
  light2:SetEffectScale(1, 4607632778762754458, 4607632778762754458, 4606912202822375178, 4607632778762754458)
  light2:SetEffectPriority(2, "alpha", 4600877379321698714, 4600877379321698714)
  light2:SetEffectInitialColor(2, 1, 1, 1, 4602949035150289142)
  light2:SetEffectFinalColor(2, 1, 1, 1, 4600877379321698714)
  light2:SetEffectRotate(2, 0, -15)
  light2:SetEffectScale(2, 4606912202822375178, 4607632778762754458, 4607632778762754458, 4607632778762754458)
  light2:SetEffectPriority(3, "alpha", 4602678819172646912, 4602678819172646912)
  light2:SetEffectInitialColor(3, 1, 1, 1, 4600877379321698714)
  light2:SetEffectFinalColor(3, 1, 1, 1, 4600877379321698714)
  light2:SetEffectRotate(3, -15, 15)
  light2:SetEffectScale(1, 4607632778762754458, 4607632778762754458, 4607632778762754458, 4607632778762754458)
  light2:SetEffectPriority(4, "alpha", 4600877379321698714, 4600877379321698714)
  light2:SetEffectInitialColor(4, 1, 1, 1, 4602949035150289142)
  light2:SetEffectFinalColor(4, 1, 1, 1, 0)
  light2:SetEffectRotate(4, 15, 0)
  light2:SetEffectScale(1, 4606912202822375178, 4607632778762754458, 4606912202822375178, 4607632778762754458)
  local shieldLight = timer:CreateEffectDrawableByKey(TEXTURE_PATH.HERO_SHORTCUT, "shield_light", "background")
  shieldLight:SetVisible(false)
  shieldLight:SetRepeatCount(1)
  shieldLight:SetEffectPriority(1, "alpha", 4600877379321698714, 4600877379321698714)
  shieldLight:SetEffectInitialColor(1, 1, 1, 1, 0)
  shieldLight:SetEffectFinalColor(1, 1, 1, 1, 1)
  shieldLight:SetEffectPriority(2, "alpha", 4600877379321698714, 4600877379321698714)
  shieldLight:SetEffectInitialColor(2, 1, 1, 1, 1)
  shieldLight:SetEffectFinalColor(2, 1, 1, 1, 0)
  local shieldLight2 = timer:CreateEffectDrawableByKey(TEXTURE_PATH.HERO_SHORTCUT, "shield_light", "background")
  shieldLight2:SetVisible(false)
  shieldLight2:SetRepeatCount(1)
  shieldLight2:SetEffectPriority(1, "alpha", 4603579539098121011, 4603579539098121011)
  shieldLight2:SetEffectInitialColor(1, 1, 1, 1, 0)
  shieldLight2:SetEffectFinalColor(1, 1, 1, 1, 4601958243232267633)
  shieldLight2:SetEffectScale(1, 1, 1, 4608533498688228557, 4608533498688228557)
  shieldLight2:SetEffectPriority(2, "alpha", 4602678819172646912, 4602678819172646912)
  shieldLight2:SetEffectInitialColor(2, 1, 1, 1, 4601958243232267633)
  shieldLight2:SetEffectFinalColor(2, 1, 1, 1, 0)
  shieldLight2:SetEffectScale(2, 4608533498688228557, 4608533498688228557, 4609434218613702656, 4609434218613702656)
  function timer:StartEffect()
    light:SetVisible(true)
    light2:SetVisible(true)
    shieldLight:SetVisible(true)
    shieldLight2:SetVisible(true)
    light:SetStartEffect(true)
    light2:SetStartEffect(true)
    shieldLight:SetStartEffect(true)
    shieldLight2:SetStartEffect(true)
  end
  local bg = timer:CreateDrawable(TEXTURE_PATH.HERO_SHORTCUT, "shield", "background")
  bg:AddAnchor("CENTER", timer, 0, 0)
  light:AddAnchor("CENTER", bg, 0, 0)
  light2:AddAnchor("CENTER", bg, 0, 0)
  shieldLight:AddAnchor("CENTER", bg, 1, 0)
  shieldLight2:AddAnchor("CENTER", bg, 1, 0)
  local timeStrInset = -7
  local timeBg = timer:CreateDrawable(TEXTURE_PATH.HERO_SHORTCUT, "bg_timer", "background")
  timeBg:AddAnchor("BOTTOM", bg, 0, timeStrInset)
  timer.timeBg = timeBg
  local timeStr = timer:CreateChildWidget("label", "timeStr", 0, true)
  timeStr:SetAutoResize(true)
  timeStr:SetHeight(FONT_SIZE.MIDDLE)
  timeStr:AddAnchor("CENTER", timeBg, 2, 1)
  timeStr.style:SetShadow(true)
  local shortcutInset = -50
  shortcutButton:AddAnchor("LEFT", bg, "RIGHT", shortcutInset, 5)
  shortcutLight:AddAnchor("CENTER", bg, 0, 0)
  shortcutLight2:AddAnchor("CENTER", bg, 0, 0)
  shortcutShield:AddAnchor("CENTER", bg, 1, 0)
  function frame:ShowTimer()
    if self:IsVisible() then
      return
    end
    self:Show(true)
    self.timer:Show(true)
  end
  local prevTime = 0
  function frame:StartTimerAnim(remainTime, firstSignal)
    self.timer.timeStr:SetText(GetUIText(TIME, "minute", tostring(remainTime)))
    if not firstSignal and prevTime == 0 then
      prevTime = remainTime
      return
    end
    if not firstSignal and prevTime == remainTime then
      return
    end
    self.shortcutButton:Show(false)
    self.timer.timeStr:Show(true)
    timeBg:SetVisible(true)
    self.timer:StartEffect()
    local count = 0
    local curAlpha = 1
    local fadeValue = -4636005456415188582
    local function OnUpdate(self)
      if curAlpha <= 0 then
        count = count + 1
        fadeValue = 4587366580439587226
      elseif curAlpha >= 1 then
        count = count + 1
        fadeValue = -4636005456415188582
      end
      curAlpha = curAlpha + fadeValue
      self:SetAlpha(curAlpha)
      if count > 5 then
        self:ReleaseHandler("OnUpdate")
        self:SetAlpha(1)
        return
      end
    end
    self.timer.timeStr:SetHandler("OnUpdate", OnUpdate)
    prevTime = remainTime
  end
  function frame:ShowShortcut()
    self:Show(true)
    self.timer.timeStr:Show(false, 400)
    timeBg:SetVisible(false, 400)
    self.shortcutButton:Show(true, 300)
    self.shortcutButton:StartEffect()
  end
  local function OnHide()
    shortcut.hero = nil
  end
  frame:SetHandler("OnHide", OnHide)
  return frame
end
local function ShowHeroTimer(remainTime, isStartTime)
  if shortcut.hero == nil then
    shortcut.hero = CreateHeroShortcut("shortcut.hero", "UIParent")
    shortcut.hero:EnableHidingIsRemove(true)
    CheckShortcutAnchor()
  end
  shortcut.hero:ShowTimer()
  shortcut.hero:StartTimerAnim(remainTime + 1, isStartTime)
end
UIParent:SetEventHandler("HERO_ANNOUNCE_REMAIN_TIME", ShowHeroTimer)
local function ShowHeroShortcut()
  if shortcut.hero == nil then
    shortcut.hero = CreateHeroShortcut("shortcut.hero", "UIParent")
    shortcut.hero:EnableHidingIsRemove(true)
  end
  shortcut.hero:ShowShortcut()
  CheckShortcutAnchor()
end
UIParent:SetEventHandler("HERO_ELECTION_RESULT", ShowHeroShortcut)
UIParent:SetEventHandler("HERO_NOTI", ShowHeroShortcut)
local function CreateZonePermissionShortcut(id, parent)
  local frame = UIParent:CreateWidget("emptywidget", id, parent)
  frame:SetExtent(60, 65)
  local textBg = frame:CreateDrawable(TEXTURE_PATH.ZONE_PERMISSION_OUT, "bg_btn", "background")
  textBg:AddAnchor("CENTER", frame, 12, 0)
  local shortcutButton = frame:CreateChildWidget("button", "shortcutButton", 0, true)
  shortcutButton:Show(true)
  shortcutButton:AddAnchor("LEFT", frame, 0, 0)
  shortcutButton:SetStyle("zone_permission_out")
  local LeftClickFunc = function()
    X2Player:OpenZonePermissionOutWindow()
  end
  ButtonOnClickHandler(shortcutButton, LeftClickFunc)
  local title = frame:CreateChildWidget("label", "title", 0, true)
  title:SetAutoResize(true)
  title:SetHeight(FONT_SIZE.MIDDLE)
  title:SetText(GetUIText(COMMON_TEXT, "zp_out_time"))
  title:AddAnchor("LEFT", shortcutButton, "RIGHT", 3, -title:GetHeight() / 2 - 4)
  title.style:SetShadow(true)
  local timer = frame:CreateChildWidget("label", "timer", 0, true)
  timer:SetAutoResize(true)
  timer:SetHeight(FONT_SIZE.LARGE)
  timer:SetText("0")
  timer:AddAnchor("LEFT", shortcutButton, "RIGHT", 3, timer:GetHeight() / 2 - 1)
  timer.style:SetShadow(true)
  timer.style:SetFontSize(FONT_SIZE.LARGE)
  timer.style:SetColorByKey("soft_yellow")
  local widthA = F_LAYOUT.GetExtentWidgets(shortcutButton, title)
  frame:SetWidth(widthA)
  local noti = GetNotifierWnd()
  if noti ~= nil then
    frame:AddAnchor("TOPRIGHT", noti, "TOPLEFT", -55, 20)
  else
    frame:AddAnchor("TOPRIGHT", "UIParent", "TOPRIGHT", -400, UIParent:GetScreenHeight() / 2 - 82)
  end
  local delay = 500
  local function OnUpdate(self, dt)
    delay = delay + dt
    if delay > 500 then
      local condition = X2Player:GetZonePermissionCondition()
      timer:SetText(string.format("%d%s", condition.waitTime, GetUIText(CHARACTER_SUBTITLE_INFO_TOOLTIP_TEXT, "sec")))
      if condition.permission == 0 then
        shortcut.zonePermission:Show(false)
      end
      delay = 0
    end
  end
  frame:SetHandler("OnUpdate", OnUpdate)
  return frame
end
local function UpdateZonePermission()
  if shortcut.zonePermission == nil then
    shortcut.zonePermission = CreateZonePermissionShortcut("shortcut.zonePermission", "UIParent")
  end
  local condition = X2Player:GetZonePermissionCondition()
  if (condition.permission == 1 or condition.permission == 4) and condition.waitTime > 0 and condition.inZone == true then
    shortcut.zonePermission:Show(true)
  elseif shortcut.zonePermission ~= nil then
    shortcut.zonePermission:Show(false)
  end
end
UIParent:SetEventHandler("UPDATE_ZONE_PERMISSION", UpdateZonePermission)
UIParent:SetEventHandler("LEFT_LOADING", UpdateZonePermission)
local function OnEnteredWorld()
  local remainTime = X2Hero:GetRemainTimeToAnnounceHero()
  if remainTime > -1 then
    ShowHeroTimer(remainTime, false)
  end
  UpdateZonePermission()
end
UIParent:SetEventHandler("ENTERED_WORLD", OnEnteredWorld)
