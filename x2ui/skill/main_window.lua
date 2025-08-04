local tabOrder = {
  "COMBAT_SKILL",
  "HEIR",
  "SPECIAL_ABIL",
  "NORMAL_SKILL",
  "EMOTION",
  "ACTABILIBY"
}
SKILL_WND_TAB = {
  COMBAT_SKILL = {
    index = 0,
    title = locale.common.combat,
    show = true
  },
  HEIR = {
    index = 0,
    title = GetCommonText("heir"),
    show = X2Player:GetFeatureSet().useHeirSkill
  },
  SPECIAL_ABIL = {
    index = 0,
    title = GetCommonText("special_abil"),
    show = IsTransformablePlayer()
  },
  NORMAL_SKILL = {
    index = 0,
    title = GetUIText(SKILL_TEXT, "tab_general"),
    show = true
  },
  EMOTION = {
    index = 0,
    title = GetUIText(SKILL_TEXT, "tab_emotion"),
    show = true
  },
  ACTABILIBY = {
    index = 0,
    title = GetUIText(SKILL_TEXT, "tab_actability"),
    show = true,
    enable = function()
      return UIParent:GetPermission(UIC_ACTABILITY)
    end
  }
}
local function MakeTableIndexes()
  local index = 1
  for _, key in ipairs(tabOrder) do
    if SKILL_WND_TAB[key].show == true then
      SKILL_WND_TAB[key].index = index
      index = index + 1
    end
  end
end
local function CreateSkillWnd(id, parent)
  MakeTableIndexes()
  local wnd = CreateWindow(id, parent)
  wnd:SetTitle(locale.skill.titleText)
  wnd:SetSounds("skill_book")
  wnd:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680), 700)
  local tabTexts = {}
  for _, key in ipairs(tabOrder) do
    if SKILL_WND_TAB[key].show == true then
      tabTexts[#tabTexts + 1] = SKILL_WND_TAB[key].title
    end
  end
  local tab = W_TAB.CreateTab("tab", wnd)
  tab:AddTabs(tabTexts)
  local combatSkillWnd = CreateCombatSkillWindow("combatTab", tab.window[SKILL_WND_TAB.COMBAT_SKILL.index])
  F_LAYOUT.AttachAnchor(combatSkillWnd, tab.window[SKILL_WND_TAB.COMBAT_SKILL.index])
  combatSkillWnd:Show(true)
  if SKILL_WND_TAB.HEIR.show then
    local heirTab = CreataeHeirWindow("HeirTab", tab.window[SKILL_WND_TAB.HEIR.index], tab)
    heirTab:Show(true)
    F_LAYOUT.AttachAnchor(heirTab, tab.window[SKILL_WND_TAB.HEIR.index])
  end
  local specialTab
  if IsTransformablePlayer() then
    specialTab = CreataeSpecialWindow("specialAbilityTab", tab.window[SKILL_WND_TAB.SPECIAL_ABIL.index])
    specialTab:Show(true)
    F_LAYOUT.AttachAnchor(specialTab, tab.window[SKILL_WND_TAB.SPECIAL_ABIL.index], 16, 19, -9)
  end
  local content = CreateGeneralSkillWindow("generalTab", tab.window[SKILL_WND_TAB.NORMAL_SKILL.index])
  content:Show(true)
  local content = CreateEmotionExpressSkillWindow("emotionTab", tab.window[SKILL_WND_TAB.EMOTION.index])
  content:Show(true)
  local actabilityTab = CreateActabilityPage(tab.window[SKILL_WND_TAB.ACTABILIBY.index])
  function tab:OnTabChangedProc(selected)
    tab.window[SKILL_WND_TAB.ACTABILIBY.index]:HideGradeInfo()
  end
  local function UpdatePermission()
    local tabIndex = 0
    local selectTab = tab:GetSelectedTab()
    for _, key in ipairs(tabOrder) do
      local tabButton = tab.unselectedButton[SKILL_WND_TAB[key].index]
      if tabButton ~= nil then
        tabIndex = tabIndex + 1
        if SKILL_WND_TAB[key].enable ~= nil then
          local enable = SKILL_WND_TAB[key].enable()
          tabButton:Enable(enable)
          if tabIndex == selectTab and enable == false then
            tab:SelectTab(1)
          end
        end
      end
    end
    if not SKILL_WND_TAB.ACTABILIBY.enable() then
      tab.window[SKILL_WND_TAB.ACTABILIBY.index]:HideGradeInfo()
    end
  end
  UIParent:SetEventHandler("UI_PERMISSION_UPDATE", UpdatePermission)
  function wnd:ShowProc()
    X2Ability:ResetAbilityView()
    actabilityTab:UpdateActabilityPoint()
    UpdatePermission()
    if specialTab then
      specialTab:Update()
    end
    combatSkillWnd:UpdateJobComboList()
  end
  function wnd:OnHide()
    if tab.window[SKILL_WND_TAB.ACTABILIBY.index]:IsVisible() then
      X2DialogManager:DeleteByOwnerWindow(tab.window[SKILL_WND_TAB.ACTABILIBY.index]:GetId())
    end
    tab.window[SKILL_WND_TAB.ACTABILIBY.index]:HideGradeInfo()
    X2DialogManager:Delete(DLG_TASK_RESET_SKILLS)
    X2DialogManager:Delete(DLG_TASK_LEARN_SKILL)
    X2DialogManager:Delete(DLG_TASK_LEARN_BUFF)
    X2DialogManager:Delete(DLG_TASK_UNLOCK_LEARN_SKILL)
  end
  wnd:SetHandler("OnHide", wnd.OnHide)
  return wnd
end
local skillWnd = CreateSkillWnd("skillWnd", "UIParent")
skillWnd:AddAnchor("CENTER", "UIParent", 0, 0)
skillWnd:Show(false)
skillWnd:SetCloseOnEscape(true)
local function ProcCombatSkillTabButton()
  local combatSkillTabBtn = skillWnd.tab.unselectedButton[SKILL_WND_TAB.COMBAT_SKILL.index]
  local heirSkillTabBtn = skillWnd.tab.unselectedButton[SKILL_WND_TAB.HEIR.index]
  combatSkillTabBtn:ReleaseHandler("OnEnter")
  function combatSkillTabBtn:OnEnter()
    SetTooltip(GetCommonText("tooltip_combat_skill_tab"), self)
  end
  local restrictCombatSkillTab = X2Unit:GetShortcutSkillCount() > 0
  if restrictCombatSkillTab then
    if IsTransformablePlayer() then
      skillWnd.tab:SelectTab(SKILL_WND_TAB.SPECIAL_ABIL.index)
    else
      skillWnd.tab:SelectTab(SKILL_WND_TAB.NORMAL_SKILL.index)
    end
    combatSkillTabBtn:SetHandler("OnEnter", combatSkillTabBtn.OnEnter)
  end
  combatSkillTabBtn:Enable(not restrictCombatSkillTab)
  if heirSkillTabBtn then
    heirSkillTabBtn:Enable(not restrictCombatSkillTab)
  end
end
local function ToggleSkill(isShow, datas)
  if isShow == nil then
    isShow = not skillWnd:IsVisible()
  end
  skillWnd:Show(isShow)
  ToggleSkillNotifyer(not isShow)
  if datas ~= nil and datas.selectIdx ~= nil and #skillWnd.tab.window >= datas.selectIdx and datas.selectIdx >= 1 then
    skillWnd.tab:SelectTab(datas.selectIdx)
  end
  ProcCombatSkillTabButton()
end
ADDON:RegisterContentTriggerFunc(UIC_SKILL, ToggleSkill)
