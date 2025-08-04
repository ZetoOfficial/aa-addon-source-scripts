function CreateAuthMessageWindow(parent)
  local window = CreateEmptyWindow("auth_message_window", parent)
  window:Show(false)
  window:SetWidth(300)
  window:AddAnchor("TOPLEFT", "UIParent", 0, 550)
  local authMessage = window:CreateChildWidget("textbox", "authMessage", 0, true)
  authMessage:Show(true)
  authMessage:AddAnchor("TOPLEFT", window, 0, 0)
  authMessage:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  authMessage:SetInset(15, 0, 0, 0)
  authMessage.style:SetFontSize(FONT_SIZE.LARGE)
  authMessage.style:SetAlign(ALIGN_LEFT)
  authMessage.style:SetColorByKey("notice_orange")
  local bg = authMessage:CreateDrawable(TEXTURE_PATH.DEFAULT, "auth_message", "background")
  bg:SetTextureColor("default")
  bg:AddAnchor("TOPLEFT", authMessage, 0, -10)
  bg:AddAnchor("BOTTOMRIGHT", authMessage, 60, 10)
  local fadeInTime = 1000
  local fadeOutTime = 1000
  function window:SetMessage(msg, remainTime)
    self.authMessage:SetText(msg)
    window:SetHeight(self.authMessage:GetTextHeight() + 10)
    if remainTime > 0 then
      window:Show(true, fadeInTime)
      window:Raise()
    else
      window:Show(false, fadeOutTime)
    end
  end
  local evnets = {
    NOTIFY_AUTH_FATIGUE_MESSAGE = function(msg, remainTime)
      window:SetMessage(msg, remainTime)
    end,
    NOTIFY_AUTH_BILLING_MESSAGE = function(msg, remainTime)
      window:SetMessage(msg, remainTime)
    end,
    NOTIFY_AUTH_ADVERTISING_MESSAGE = function(msg, remainTime)
      window:SetMessage(msg, remainTime)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    evnets[event](...)
  end)
  RegistUIEvent(window, evnets)
  return window
end
local auth_message = CreateAuthMessageWindow("UIParent")
auth_message:SetUILayer("system")
ADDON:RegisterContentWidget(UIC_AUTH_MSG_WND, auth_message)
function CreateAuthTCFatigueMessageWindow(parent)
  local window = CreateWindow("tcFatigue", parent)
  window:SetUILayer("system")
  window:AddAnchor("CENTER", parent, 0, 0)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350), 200)
  window:SetCloseOnEscape(false)
  window.titleBar:HideCloseButton()
  window:CreateChildWidget("textbox", "fatigueMessage", 0, true)
  window.fatigueMessage:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
  window.fatigueMessage:AddAnchor("TOPLEFT", window, "TOPLEFT", 10, window.titleBar:GetHeight())
  window.fatigueMessage:AddAnchor("BOTTOMRIGHT", window, "BOTTOMRIGHT", -10, -10)
  window.fatigueMessage:SetHeight(200)
  window.fatigueMessage.style:SetFontSize(FONT_SIZE.LARGE)
  window.fatigueMessage.style:SetColorByKey("pure_black")
  window.fatigueMessage.style:SetAlign(ALIGN_TOP)
  function window:SetMessage(msg, remainTime)
    self.fatigueMessage:SetText(msg)
    if remainTime > 0 then
      self:Show(true)
      self:Raise()
    else
      self:Show(false)
    end
  end
  local events = {
    NOTIFY_AUTH_TC_FATIGUE_MESSAGE = function(msg, remainTime)
      window:SetMessage(msg, remainTime)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
CreateAuthTCFatigueMessageWindow("UIParent")
