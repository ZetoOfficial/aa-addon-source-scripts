local CreatePremiumServiceFrame = function(id, parent)
  local wnd = SetViewOfPremiumServiceFrame(id, parent)
  local firstTab = wnd.tab.window[2]
  wnd.tab:HideTab(2)
  function wnd:InitGoods()
    firstTab:Init()
  end
  local premiumServiceEvents = {
    PREMIUM_POINT_CHANGE = function()
      if wnd.progressbar == nil then
        return
      end
      wnd.progressbar:SetProgressValue(X2PremiumService:GetPremiumPoint())
    end,
    PREMIUM_GRADE_CHANGE = function(prevGrade, curGrade)
      if wnd.progressbar == nil then
        return
      end
      if not UIParent:GetPermission(UIC_PREMIUM) then
        return
      end
      ShowPremiumGradeChangeDialog(prevGrade, curGrade)
    end,
    UPDATE_INGAME_SHOP = function(arg1, arg2, arg3, arg4)
      if arg1 == "checkTime" then
        X2PremiumService:Initialize()
        wnd:InitGoods()
      end
    end,
    CHANGE_PAY_INFO = function()
      wnd.endtimelabel:OnUpdate()
    end,
    VIEW_CASH_BUY_WINDOW = function(sellType)
      if sellType ~= 0 then
        return
      end
      ShowCashChargeDialog(wnd)
    end,
    PREMIUM_SERVICE_LIST_UPDATED = function()
      PremiumResultWaitPage(false)
      wnd:InitGoods()
      firstTab:UpdateCash()
    end,
    PREMIUM_FIRST_BUY_BONUS = function()
      ShowFirstPremiumBuyBonusDialog(wnd)
    end,
    PREMIUM_SERVICE_BUY_RESULT = function(err)
      ShowPremiumServiceBuyResult(err)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    premiumServiceEvents[event](...)
  end)
  RegistUIEvent(wnd, premiumServiceEvents)
  return wnd
end
local premiumServiceFrame = CreatePremiumServiceFrame("premiumServiceFrame", "UIParent")
premiumServiceFrame:Show(false)
function PremiumResultWaitPage(isShow)
  if isShow == false then
    if not X2PremiumService:IsPremiumSeviceListRequested() then
      premiumServiceFrame:WaitPage(isShow)
      premiumServiceFrame:SetCloseOnEscape(true)
    end
  else
    premiumServiceFrame:WaitPage(isShow)
    premiumServiceFrame:SetCloseOnEscape(false)
  end
end
local function TogglePremiumService(show)
  if show == nil then
    show = not premiumServiceFrame:IsVisible()
  end
  if show then
    local screenState = X2Player:GetUIScreenState()
    if screenState ~= SCREEN_CHARACTER_SELECT and screenState ~= SCREEN_WORLD then
      return false
    end
    X2Player:RequestRefreshCash()
    PremiumResultWaitPage(true)
    if X2PremiumService:RequestPremiumServiceList() == false then
      PremiumResultWaitPage(false)
      premiumServiceFrame:InitGoods()
      ShowFirstPremiumBuyBonusDialog(premiumServiceFrame)
    end
    premiumServiceFrame:SetHeight(premiumServiceFrame:GetContentHeight())
  end
  premiumServiceFrame:Show(show)
end
ADDON:RegisterContentTriggerFunc(UIC_PREMIUM, TogglePremiumService)
