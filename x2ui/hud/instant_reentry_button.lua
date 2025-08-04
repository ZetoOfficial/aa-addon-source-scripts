local instantReentryBtn
local zoneNameInformer = GetIndicators().zoneNameInformer
local function SetViewReentryButton(countDownTime, zoneName)
  local reentryBtn = UIParent:CreateWidget("button", "instantReentryBtn", alertManager)
  reentryBtn:SetStyle("instance_reentry")
  reentryBtn:EnableHidingIsRemove(true)
  reentryBtn:Show(true)
  reentryBtn.countDownTime = countDownTime
  reentryBtn.zoneName = zoneName
  reentryBtn.checkTime = countDownTime
  local function OnUpdate(self, dt)
    if instantReentryBtn == nil or instantReentryBtn:IsVisible() == false then
      return
    end
    self.checkTime = math.min(self.checkTime, self.checkTime - dt)
    if self.checkTime > 0 then
      return
    end
    local DialogHandler = function(wnd)
      wnd:SetTitle(X2Locale:LocalizeUiText(MSG_BOX_TITLE_TEXT, "notice_battle_field"))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("reentry_notify_end")
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    end
    X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId(), {buttonType = DBT_OK})
    self.countDownTime = 0
    self:Show(false)
  end
  reentryBtn:SetHandler("OnUpdate", OnUpdate)
  local function OnHide()
    instantReentryBtn = nil
    zoneNameInformer:Detach()
  end
  reentryBtn:SetHandler("OnHide", OnHide)
  local function LeftClickFunc()
    local function DialogHandler(wnd)
      wnd:SetTitle(GetCommonText("reentry"))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("reentry_instant_content", string.format("%s", zoneName))
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("reentry_instant_content_left_time", 0, 0)
      }
      wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
        [W_MODULE.ATTRIBUTE.LIMIT] = reentryBtn.countDownTime,
        [W_MODULE.ATTRIBUTE.TIME] = reentryBtn.checkTime
      }))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("reentry_instant_remain_time_warning")
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      function wnd:OkProc()
        reentryBtn:Show(false)
        X2BattleField:RequestTryReentry()
      end
      function wnd:TimeOutProc()
        X2BattleField:RequestCancelReentry()
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
  end
  ButtonOnClickHandler(reentryBtn, LeftClickFunc)
  local OnEnter = function(self)
    SetTooltip(GetCommonText("reentry_notify_tooltip"), self)
  end
  reentryBtn:SetHandler("OnEnter", OnEnter)
  return reentryBtn
end
local function ShowReentryButton(param)
  if param[1] == false or X2Indun:IsEntranceIndunMatch() then
    if instantReentryBtn ~= nil then
      instantReentryBtn:Show(false)
    end
    return
  end
  local instantName = ""
  if param[3] ~= nil then
    instantName = param[3]
  end
  if instantReentryBtn ~= nil and instantReentryBtn:IsVisible() then
    return
  end
  instantReentryBtn = SetViewReentryButton(param[2], instantName)
  instantReentryBtn.ancherOffset = {0, 5}
  zoneNameInformer:Attach(instantReentryBtn)
end
UIParent:SetEventHandler("REENTRY_NOTIFY_ENABLE", ShowReentryButton)
local function ReentryCheck()
  if instantReentryBtn == nil then
    X2BattleField:RequestTryReentryCheck()
  end
end
UIParent:SetEventHandler("LEFT_LOADING", ReentryCheck)
UIParent:SetEventHandler("ENTERED_WORLD", ReentryCheck)
local function HideReentryButton()
  if instantReentryBtn ~= nil then
    instantReentryBtn:Show(false)
  end
end
UIParent:SetEventHandler("ENTERED_LOADING", HideReentryButton)
UIParent:SetEventHandler("REENTRY_NOTIFY_DISABLE", HideReentryButton)
