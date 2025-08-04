local CreateTrialStatusWindow = function(id)
  local window = CreateEmptyWindow(id, "UIParent")
  window:Show(false)
  window:AddAnchor("TOP", "UIParent", 0, 90)
  local bg = window:CreateDrawable(TEXTURE_PATH.USER_TRIAL_STATUS, "background", "background")
  bg:AddAnchor("TOPLEFT", window, -50, 0)
  bg:AddAnchor("BOTTOMRIGHT", window, 50, 0)
  local iconKeys = {
    "opencourt",
    "charges",
    "pleas",
    "judge",
    "sentence"
  }
  local texts = {
    GetUIText(COMMON_TEXT, "trial_status_open"),
    GetUIText(COMMON_TEXT, "trial_status_charges"),
    GetUIText(COMMON_TEXT, "trial_status_plead"),
    GetUIText(COMMON_TEXT, "trial_status_judge"),
    GetUIText(COMMON_TEXT, "trial_status_sentence")
  }
  local height = 0
  local icons = {}
  local layoutSet = GetLayoutSetTrialStatus()
  local offset = 35
  local width = offset
  local gap = 40
  for i = 1, 5 do
    local iconFrame = window:CreateChildWidget("emptywidget", "iconFrame", i, true)
    iconFrame:AddAnchor("LEFT", window, width, -2)
    local icon = iconFrame:CreateDrawable(TEXTURE_PATH.USER_TRIAL_STATUS, iconKeys[i], "background")
    icon:AddAnchor("TOP", iconFrame, 0, 0)
    local text = iconFrame:CreateChildWidget("textbox", "text", i, true)
    if i == 1 and layoutSet.trialStatusFirstStepTextFixWidth ~= nil then
      text:SetExtent(layoutSet.trialStatusFirstStepTextFixWidth, FONT_SIZE.MIDDLE)
      text:SetAutoWordwrap(true)
    elseif i == 3 and layoutSet.trialStatusThirdStepTextFixWidth ~= nil then
      text:SetExtent(layoutSet.trialStatusThirdStepTextFixWidth, FONT_SIZE.MIDDLE)
      text:SetAutoWordwrap(true)
    else
      text:SetHeight(FONT_SIZE.MIDDLE)
      text:SetAutoWordwrap(false)
    end
    text:SetAutoResize(true)
    text.style:SetColorByKey("soft_yellow")
    text.style:SetShadow(true)
    text:SetText(texts[i])
    text:AddAnchor("CENTER", icon, "BOTTOM", 0, -10)
    local textWidth = text:GetWidth()
    local iconWidth = icon:GetWidth()
    local addtionalWidth = 0
    if textWidth > iconWidth then
      addtionalWidth = textWidth
    else
      addtionalWidth = iconWidth
    end
    width = width + addtionalWidth
    iconFrame:SetExtent(addtionalWidth, icon:GetHeight())
    if height == 0 then
      height = icon:GetHeight()
    end
    function iconFrame:Active(active)
      if active then
        icon:SetTextureColor("df")
        text:SetAlpha(1)
      else
        icon:SetTextureColor("dis")
        text:SetAlpha(4602678819172646912)
      end
    end
    if i ~= 5 then
      local arrowImage = window:CreateDrawable(BUTTON_TEXTURE_PATH.PAGE, "page_btn_big", "background")
      arrowImage:AddAnchor("LEFT", window.iconFrame[i], "RIGHT", gap / 2 - arrowImage:GetWidth() / 2, 0)
      arrowImage:SetTextureColor("normal")
      width = width + gap
    end
  end
  window:SetExtent(width + offset, height + 20)
  function window:SelectStep(index)
    self.iconFrame[index]:Active(true)
  end
  function window:ResetAllIcon()
    for i = 1, #self.iconFrame do
      self.iconFrame[i]:Active(false)
    end
  end
  return window
end
local trialStatusWnd = CreateTrialStatusWindow("trialStatusBar")
local function TrialStatus(state, cur, remainTime, maxWaitTime)
  trialStatusWnd:ResetAllIcon()
  if state > TRIAL_FREE and state < TRIAL_TESTIMONY then
    trialStatusWnd:SelectStep(1)
  end
  if state == TRIAL_TESTIMONY then
    trialStatusWnd:SelectStep(2)
  end
  if state == TRIAL_FINAL_STATEMENT then
    trialStatusWnd:SelectStep(3)
  end
  if state == TRIAL_SENTENCE then
    trialStatusWnd:SelectStep(4)
  end
  if state > TRIAL_SENTENCE then
    trialStatusWnd:SelectStep(5)
  end
  curJury = cur
  local maxWaitTimeStr = ""
  if maxWaitTime ~= nil and maxWaitTime > 0 then
    maxWaitTimeStr = locale.time.GetRemainDateToDateFormat(locale.time.GetDateFormatFromSec(maxWaitTime), FORMAT_FILTER.MINUTE + FORMAT_FILTER.SECOND)
  end
  if state > TRIAL_FREE then
    local stateString = locale.trial.stateMessage[state + 1](maxWaitTimeStr)
    X2Chat:DispatchChatMessage(CMF_SYSTEM, stateString)
    trialStatusWnd:Show(true)
  end
end
UIParent:SetEventHandler("TRIAL_STATUS", TrialStatus)
local function TrialClosed()
  trialStatusWnd:Show(false)
end
UIParent:SetEventHandler("TRIAL_CLOSED", TrialClosed)
local TrialCanceled = function()
  local stateString = locale.trial.canceled
  X2Chat:DispatchChatMessage(CMF_SYSTEM, stateString)
end
UIParent:SetEventHandler("TRIAL_CANCELED", TrialCanceled)
