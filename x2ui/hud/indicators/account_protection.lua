local SENSITIVE_OPERATION_OFFSET_X = -265
local SENSITIVE_OPERATION_OFFSET_Y = 3
function CreateAccountProtectionAlert(id, parent, anchorTarget)
  local featureSet = X2Player:GetFeatureSet()
  if not featureSet.sensitiveOpeartion then
    return
  end
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, false)
  local icon = wnd:CreateDrawable("ui/hud/shield.dds", "shield", "background")
  icon:AddAnchor("CENTER", wnd, 0, 0)
  wnd:SetExtent(icon:GetExtent())
  wnd:AddAnchor("RIGHT", anchorTarget, "LEFT", -5, 3)
  local sensitiveOperationTime = X2Player:GetSensitiveOperationTime()
  local prevSensitiveOperationTime = X2Player:GetSensitiveOperationTime()
  local viewToolTip = false
  if sensitiveOperationTime > 0 then
    wnd:Show(true)
  end
  function SetSensitiveOperationTime(maxTime)
    sensitiveOperationTime = maxTime
    if sensitiveOperationTime > 0 then
      wnd:Show(true)
    end
  end
  function SetPrevSensitiveOperationTime(preTime)
    prevSensitiveOperationTime = preTime
  end
  function wnd:OnUpdate(dt)
    sensitiveOperationTime = sensitiveOperationTime - dt
    X2Player:SetSensitiveOperationTime(sensitiveOperationTime)
    if sensitiveOperationTime < 0 then
      SetSensitiveOperationTime(0)
      HideTooltip()
      wnd:Show(false)
      X2Player:SetSensitiveOperationTime(0)
    end
    if viewToolTip and prevSensitiveOperationTime - sensitiveOperationTime >= 1000 then
      SetPrevSensitiveOperationTime(sensitiveOperationTime)
      SetTooltip(locale.sensitiveOperation.remain_time(string.format("%d", sensitiveOperationTime / 1000)), wnd)
    end
  end
  wnd:SetHandler("OnUpdate", wnd.OnUpdate)
  local function OnEnter()
    if sensitiveOperationTime > 0 then
      viewToolTip = true
    end
  end
  wnd:SetHandler("OnEnter", OnEnter)
  local function OnLeave()
    viewToolTip = false
    HideTooltip()
  end
  wnd:SetHandler("OnLeave", OnLeave)
  local function OnScale(self)
    self:RemoveAllAnchors()
    self:AddAnchor("TOPRIGHT", "UIParent", SENSITIVE_OPERATION_OFFSET_X, SENSITIVE_OPERATION_OFFSET_Y)
  end
  wnd:SetHandler("OnScale", OnScale)
  local events = {
    START_SENSITIVE_OPERATION = function(remainTime)
      SetSensitiveOperationTime(remainTime)
      SetPrevSensitiveOperationTime(remainTime + 1)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  return wnd
end
