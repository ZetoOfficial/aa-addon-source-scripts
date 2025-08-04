local defendantWaitWnd
local function CreateDefendantWaitWindow(id)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local frame = CreateWindow(id, "UIParent")
  frame:Show(false)
  frame:SetCloseOnEscape(false)
  frame:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350), 190)
  frame:AddAnchor("CENTER", "UIParent", 0, 0)
  frame:SetTitle(locale.trial.waitTrialTitle)
  frame:EnableHidingIsRemove(true)
  local content = frame:CreateChildWidget("textbox", "content", 0, true)
  content:SetExtent(DEFAULT_SIZE.DIALOG_CONTENT_WIDTH, 60)
  content:AddAnchor("TOP", frame, 0, titleMargin)
  content.style:SetColorByKey("default")
  local recognitionBtn = frame:CreateChildWidget("button", "recognitionBtn", 0, true)
  recognitionBtn:AddAnchor("BOTTOM", frame, 0, BUTTON_COMMON_INSET.MESSAGEBOX_BOTTOM)
  recognitionBtn:SetText(locale.trial.waitCancelTrial)
  recognitionBtn:SetStyle("text_default")
  local function RecognitionBtnLeftClickFunc()
    X2Trial:CancelTrial()
    frame:Show(false)
  end
  ButtonOnClickHandler(recognitionBtn, RecognitionBtnLeftClickFunc)
  function frame:OnDeleted()
    defendantWaitWnd = nil
  end
  frame:SetDeletedHandler(frame.OnDeleted)
  local events = {
    SHOW_CRIME_RECORDS = function()
      frame:Show(false)
    end,
    RULING_CLOSED = function()
      frame:Show(false)
    end,
    TRIAL_CLOSED = function()
      frame:Show(false)
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(frame, events)
  function frame:SetFrameHeight()
    local height = titleMargin + self.recognitionBtn:GetHeight() + self.content:GetHeight() + sideMargin * 2
    self:SetHeight(height)
  end
  return frame
end
local function ShowDependantWaitJury(count, total, sentenceTime)
  local waitTime = sentenceTime / 60000
  local function FillData()
    if defendantWaitWnd == nil then
      return
    end
    local str = locale.trial.waitJury(waitTime, count, total)
    defendantWaitWnd.content:SetText(str)
    defendantWaitWnd.content:SetHeight(defendantWaitWnd.content:GetTextHeight())
    defendantWaitWnd.recognitionBtn:Enable(count == 0)
    defendantWaitWnd:SetFrameHeight()
  end
  if defendantWaitWnd == nil then
    defendantWaitWnd = CreateDefendantWaitWindow("defendantWaitWnd")
    FillData()
    defendantWaitWnd:Show(true)
  else
    FillData()
    defendantWaitWnd:Show(true)
  end
end
UIParent:SetEventHandler("SHOW_DEPENDANT_WAIT_JURY", ShowDependantWaitJury)
local function ShowDependantWaitTrial(order, sentenceTime)
  local waitTime = sentenceTime / 60000
  local function FillData()
    if defendantWaitWnd == nil then
      return
    end
    local str = locale.trial.waitTrial(waitTime, order)
    defendantWaitWnd.content:SetText(str)
    defendantWaitWnd.content:SetHeight(defendantWaitWnd.content:GetTextHeight())
    defendantWaitWnd.recognitionBtn:Enable(true)
    defendantWaitWnd:SetFrameHeight()
  end
  if defendantWaitWnd == nil then
    defendantWaitWnd = CreateDefendantWaitWindow("defendantWaitWnd")
    FillData()
    defendantWaitWnd:Show(true)
  else
    FillData()
    defendantWaitWnd:Show(true)
  end
end
UIParent:SetEventHandler("SHOW_DEPENDANT_WAIT_TRIAL", ShowDependantWaitTrial)
