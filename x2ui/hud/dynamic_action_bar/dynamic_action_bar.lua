local CreateDynamicActionBar = function(id, parent)
  local w = SetViewOfDynamicActionBar(id, parent)
  local function GetBindingButton(index)
    if index > #w.button then
      return
    end
    return w.button[index]
  end
  for i = 1, MAX_DYNAMIC_ACTION_COUNT do
    local button = GetBindingButton(i)
    local OnEnter = function(self)
      if self.name ~= nil and self.name ~= "" and self.desc ~= nil and self.desc ~= "" then
        SetExpTooltip(string.format([[
%s
%s]], self.name, self.desc), self, false)
      elseif self.desc ~= nil and self.desc ~= "" then
        SetExpTooltip(string.format("%s", self.desc), self, false)
      end
    end
    button:SetHandler("OnEnter", OnEnter)
    local OnLeave = function()
      HideTooltip()
    end
    button:SetHandler("OnLeave", OnLeave)
    local OnClick = function(self, arg)
      HideTooltip()
      if arg ~= "LeftButton" then
        return
      end
      X2:ExecuteDynamicAction(self.index)
    end
    button:SetHandler("OnClick", OnClick)
  end
  local function ResetButtonAnimations()
    for i = 1, MAX_DYNAMIC_ACTION_COUNT do
      local button = GetBindingButton(i)
      button.showingTime = 0
    end
  end
  local function AlignWindow(buttonCount)
    local barWidth = buttonCount * ACTION_BUTTON_EXTENT + (buttonCount - 1) * ACTION_BUTTON_GAP
    w:SetExtent(barWidth, ACTION_BUTTON_EXTENT)
    local posX = (UIParent:GetScreenWidth() - barWidth * UIParent:GetUIScale()) / 2
    local posY = UIParent:GetScreenHeight() / 4 * 4613374868287651840
    w:AddAnchor("TOPLEFT", "UIParent", "TOPLEFT", F_LAYOUT.CalcDontApplyUIScale(posX), F_LAYOUT.CalcDontApplyUIScale(posY))
  end
  local SetButtonTextures = function(isToggled, button, skillType)
    local iconPath = X2Interaction:GetInteractionSkillIconPath(skillType)
    local normalPath, highlightPath, pushedPath, disablePath
    if iconPath == nil then
      normalPath = INVALID_ICON_PATH
      highlightPath = INVALID_ICON_PATH
      pushedPath = INVALID_ICON_PATH
      disablePath = INVALID_ICON_PATH
      ChatLog(string.format("[UI Asset Error] can't find intercation skill icon, skill type: %d", skillType))
      UIParent:DevLog(string.format("[UI Asset Error] can't find intercation skill icon, skill type: %d", skillType))
    else
      normalPath = iconPath
      highlightPath = string.sub(iconPath, 1, string.len(iconPath) - 4)
      highlightPath = string.format("%s%s", highlightPath, "_o.dds")
      local isValid = X2:IsExistFileInAFS(highlightPath)
      if not isValid then
        highlightPath = normalPath
      end
      pushedPath = string.sub(iconPath, 1, string.len(iconPath) - 4)
      pushedPath = string.format("%s%s", pushedPath, "_c.dds")
      local isValid = X2:IsExistFileInAFS(pushedPath)
      if not isValid then
        pushedPath = normalPath
      end
      disablePath = string.sub(iconPath, 1, string.len(iconPath) - 4)
      disablePath = string.format("%s%s", disablePath, "_d.dds")
      local isValid = X2:IsExistFileInAFS(disablePath)
      if not isValid then
        disablePath = normalPath
      end
    end
    if isToggled then
      button:SetBackgroundTexture(BUTTON_STATE.NORMAL, pushedPath)
      button:SetBackgroundTexture(BUTTON_STATE.PUSHED, pushedPath)
      button:SetBackgroundTexture(BUTTON_STATE.HIGHLIGHTED, pushedPath)
      button:SetBackgroundTexture(BUTTON_STATE.DISABLED, disablePath)
    else
      button:SetBackgroundTexture(BUTTON_STATE.NORMAL, normalPath)
      button:SetBackgroundTexture(BUTTON_STATE.HIGHLIGHTED, highlightPath)
      button:SetBackgroundTexture(BUTTON_STATE.PUSHED, pushedPath)
      button:SetBackgroundTexture(BUTTON_STATE.DISABLED, disablePath)
    end
  end
  local function ShowDynamicActionBar()
    local count = X2:GetDynamicActionCount()
    if count == 0 then
      w:Show(false)
    end
    AlignWindow(count)
    for i = 1, MAX_DYNAMIC_ACTION_COUNT do
      local button = GetBindingButton(i)
      local bindingLabel = button.keyBindingLabel
      if i <= count then
        local skillType = X2:GetDynamicActionSkill(i)
        if skillType ~= nil then
          button:Show(true)
          bindingLabel:Show(true)
          SetButtonTextures(X2:IsDynamicActionSkillToggled(i), button, skillType)
          local tip = X2Skill:GetSkillTooltip(skillType, 0, SIK_DESCRIPTION)
          button.desc = tip.description
          button.index = i
        else
          button:Show(false)
          button.index = 0
        end
      else
        button:Show(false)
        button.index = 0
      end
    end
    w:Show(true)
  end
  local function InitTip()
    for i = 1, MAX_DYNAMIC_ACTION_COUNT do
      local btn = GetBindingButton(i)
      btn.name = nil
      btn.desc = nil
    end
  end
  local function OnUpdateDynamicActionBar(self, dt)
    local count = X2:GetDynamicActionCount()
    AlignWindow(count)
  end
  w:SetHandler("OnUpdate", OnUpdateDynamicActionBar)
  local function ClearDynamicActionBar()
    for i = 1, #w.button do
      local button = w.button[i]
      button.index = 0
    end
    w:Show(false)
  end
  local function UpdateBindingText()
    for i = 1, MAX_DYNAMIC_ACTION_COUNT do
      local bindingText = F_TEXT.ConvertAbbreviatedBindingText(X2Hotkey:GetBinding(string.format("do_interaction_%d", i), 1) or "")
      bindingText = string.upper(bindingText)
      w.button[i].keyBindingLabel:SetText(bindingText)
    end
  end
  local events = {
    DYNAMIC_ACTION_BAR_SHOW = function(dynamicActionType)
      if X2Quest:IsQuestDirectingMode() == true then
        return
      end
      ResetButtonAnimations()
      InitTip()
      ShowDynamicActionBar()
    end,
    DYNAMIC_ACTION_BAR_HIDE = function()
      ClearDynamicActionBar()
    end,
    UPDATE_BINDINGS = function()
      UpdateBindingText()
    end
  }
  w:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(w, events)
  return w
end
dynamicActionBar = CreateDynamicActionBar("dynamicActionBar", "UIParent")
ADDON:RegisterContentWidget(UIC_DYNAMIC_ACTIONBAR, dynamicActionBar)
