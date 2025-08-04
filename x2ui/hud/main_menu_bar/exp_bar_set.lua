function SetViewOfExpBarSet(id, parent)
  local frame = UIParent:CreateWidget("emptywidget", id, parent)
  frame:Show(true)
  local exp_percent = frame:CreateChildWidget("label", "exp_percent", 0, true)
  exp_percent:AddAnchor("BOTTOMLEFT", frame, "TOPLEFT", 5, -5)
  exp_percent:SetAutoResize(true)
  exp_percent:SetHeight(FONT_SIZE.XXLARGE)
  exp_percent.style:SetFontSize(FONT_SIZE.XXLARGE)
  exp_percent.style:SetAlign(ALIGN_LEFT)
  exp_percent.style:SetColorByKey("level_normal")
  local exp_bar = W_BAR.CreateExpBar("exp_bar", frame)
  exp_bar:AddAnchor("TOPLEFT", frame, 0, 0)
  frame.exp_bar = exp_bar
  local recoverable_exp = exp_bar:CreateDrawable(TEXTURE_PATH.HUD, "recover_exp_bg", "background")
  recoverable_exp:SetTextureColor("default")
  recoverable_exp:SetHeight(4)
  recoverable_exp:AddAnchor("LEFT", exp_bar, 0, 0)
  recoverable_exp:SetVisible(true)
  exp_bar.recoverable_exp = recoverable_exp
  local exp_bar_left_round_deco = exp_bar:CreateDrawable(TEXTURE_PATH.HUD, "bar_left_round_deco", "overlay")
  exp_bar_left_round_deco:AddAnchor("LEFT", exp_bar, 0, 0)
  local exp_bar_right_round_deco = exp_bar:CreateDrawable(TEXTURE_PATH.HUD, "bar_right_round_deco", "overlay")
  exp_bar_right_round_deco:AddAnchor("RIGHT", exp_bar, 0, 0)
  local timerEventWnd = CreateTimerEventWnd("timerEventWnd", frame)
  timerEventWnd:Show(true)
  timerEventWnd:SetHeight(80)
  timerEventWnd:AddAnchor("BOTTOMLEFT", exp_percent, "TOPLEFT", 0, -5)
  timerEventWnd:FillData()
  frame.timerEventWnd = timerEventWnd
  local returnUserRewardWnd
  if X2Player:GetFeatureSet().returnAccount and (X2Player:IsReturnAccount() or X2Player:GetReturnAccountStatus() == 1) then
    returnUserRewardWnd = CreateReturnUserRewardWnd("returnUserRewardWnd", frame)
    returnUserRewardWnd:Show(true)
    returnUserRewardWnd:SetHeight(80)
    returnUserRewardWnd:UpdateAnchor(timerEventWnd)
    returnUserRewardWnd:FillData()
    frame.returnUserRewardWnd = returnUserRewardWnd
    returnUserRewardWnd:UpdateStatus(X2Player:GetReturnAccountStatus())
  end
  return frame
end
function CreateExpBarSet(id, parent)
  local frame = SetViewOfExpBarSet(id, parent)
  function frame:SettingExpTooltip(widget)
    function widget:OnEnter()
      local expPercent, currentLevelExpStr, forLevelupExpStr = X2Player:GetExpInfo()
      if expPercent == nil then
        return
      end
      local heirExpInfo = X2Player:GetHeirExpInfo()
      if X2Player:IsEnabledHeirLevel() and X2Player:GetMinHeirLevel() == X2Unit:UnitLevel("player") then
        expPercent = string.sub(heirExpInfo.percent, 1, 5)
        currentLevelExpStr = heirExpInfo.exp
        forLevelupExpStr = heirExpInfo.totalExp
      end
      local tooltip = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "exp"), F_TEXT.SetSlashFormat(F_TEXT.SetCommaFormat(currentLevelExpStr), string.format("%s (%.2f%%)", F_TEXT.SetCommaFormat(forLevelupExpStr), expPercent)))
      SetExpTooltip(tooltip, frame.exp_bar)
    end
    widget:SetHandler("OnEnter", widget.OnEnter)
    function widget:OnLeave()
      HideTooltip()
    end
    widget:SetHandler("OnLeave", widget.OnLeave)
  end
  frame:SettingExpTooltip(frame.exp_bar)
  frame:SettingExpTooltip(frame.exp_percent)
  function frame:UpdateExpSet()
    local expPercent = X2Player:GetExpInfo()
    if expPercent == nil then
      return
    end
    local exp_str
    self.exp_bar:ChangeStatusBarDefaultColor()
    local heirExpInfo = X2Player:GetHeirExpInfo()
    if X2Player:IsEnabledHeirLevel() and X2Player:GetMinHeirLevel() == X2Unit:UnitLevel("player") then
      expPercent = string.sub(heirExpInfo.percent, 1, 5)
      exp_str = string.format("%.2f%%", expPercent)
      if exp_str == "100.00%" then
        exp_str = "100%"
      end
      if heirExpInfo.level > 0 then
        self.exp_percent.style:SetColorByKey("level_successor")
        self.exp_bar:ChangeStatusBarColor("exp_status_bar_successor_bg")
      end
    else
      exp_str = string.format("%.2f%%", expPercent)
      if exp_str == "100.00%" then
        exp_str = "99.99%"
      end
    end
    self.exp_percent:SetText(exp_str)
    local _, recoverableExpPercent = X2Player:GetRecoverableExp()
    if recoverableExpPercent ~= nil then
      local exp_barWidth = self.exp_bar:GetWidth()
      local width = (expPercent + recoverableExpPercent) * 4576918229304087675 * exp_barWidth
      self.exp_bar.recoverable_exp:SetWidth(width)
    end
    self.exp_bar:SetMinMaxValues(0, 10000)
    self.exp_bar:SetValue(expPercent * 100)
  end
  function frame:UpdatePermission()
    frame.timerEventWnd:Show(UIParent:GetPermission(UIC_SCHEDULE_ITEM))
    if frame.returnUserRewardWnd ~= nil then
      frame.returnUserRewardWnd:Show(UIParent:GetPermission(UIC_RETURN_ACCOUNT_REWARD_WND) and (X2Player:IsReturnAccount() or X2Player:GetReturnAccountStatus() == 1))
    end
  end
  frame:UpdateExpSet()
  frame:UpdatePermission()
  local exp_set_event = {
    EXP_CHANGED = function(stringId, expNum, expStr)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      frame:UpdateExpSet()
    end,
    LEVEL_CHANGED = function(_, stringId)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      frame:UpdateExpSet()
    end,
    HEIR_LEVEL_UP = function()
      frame:UpdateExpSet()
    end,
    RECOVERABLE_EXP = function(stringId, expNum)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      frame:UpdateExpSet()
    end,
    RECOVERED_EXP = function(stringId, expNum)
      if not W_UNIT.IsMyUnitId(stringId) then
        return
      end
      local message = locale.util.GetRecoveredExpString(tostring(expNum))
      X2Chat:DispatchChatMessage(CMF_SYSTEM, message)
    end,
    LEFT_LOADING = function()
      frame.timerEventWnd:FillData()
      frame:UpdateExpSet()
    end,
    SCHEDULE_ITEM_UPDATED = function()
      frame.timerEventWnd:FillData()
      if frame.returnUserRewardWnd ~= nil then
        frame.returnUserRewardWnd:UpdateAnchor(frame.timerEventWnd)
      end
    end,
    SCHEDULE_ITEM_SENT = function()
      frame.timerEventWnd:FillData()
    end,
    UPDATE_RETURN_ACCOUNT_STATUS = function(status)
      if frame.returnUserRewardWnd ~= nil then
        frame.returnUserRewardWnd:UpdateStatus(status)
      end
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    exp_set_event[event](...)
  end)
  RegistUIEvent(frame, exp_set_event)
  UIParent:SetEventHandler("UI_PERMISSION_UPDATE", frame.UpdatePermission)
  return frame
end
