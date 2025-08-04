function ShowPremiumGradeChangeDialog(prevGrade, curGrade)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(PREMIUM_TEXT, "premium_grade"))
    dialog:SetWindowModal(false)
    dialog:RegisterStack(W_MODULE:Create("changebox", dialog, W_MODULE.TYPES.CHANGE_BOX_A, {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "changes")
      },
      left = {
        UpdateValueFunc = function(leftValueWidget)
          leftValueWidget:SetText(locale.premium.grade(tostring(prevGrade - 1)))
        end
      },
      right = {
        UpdateValueFunc = function(rightValueWidget)
          rightValueWidget:SetText(locale.premium.grade(tostring(curGrade - 1)))
        end
      }
    }))
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId(), {buttonType = DBT_OK})
end
function ShowFirstPremiumBuyBonusDialog(target)
  local itemInfo = X2PremiumService:GetPremiumServiceBuyItemInfo()
  if itemInfo == nil then
    return
  end
  local function firstPremiumBuyBonus(wnd)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "first_buy_bonus"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "first_buy_bonus_description")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local data = {
      itemInfo = itemInfo,
      stack = itemInfo.itemCount
    }
    wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
  end
  X2DialogManager:RequestDialog(firstPremiumBuyBonus, target:GetId(), {buttonType = DBT_OK})
end
function ShowPremiumServiceBuyResult(err)
  PremiumResultWaitPage(false)
  local erroeMsg, isNotice, priceType
  if err == PSBFR_NONE then
    erroeMsg = GetUIText(ERROR_MSG, "PREMIUM_SERVICE_BUY_SUCCESS")
    isNotice = true
    priceType = 0
  elseif err == PSBFR_NORMAL then
    erroeMsg = GetUIText(ERROR_MSG, "PREMIUM_SERVICE_BUY_FAIL")
    isNotice = true
    priceType = 0
  elseif err == PSBFR_CASH then
    erroeMsg = GetUIText(ERROR_MSG, "PREMIUM_SERVICE_NOT_ENOUGH_AA_CASH")
    isNotice = true
    priceType = 0
  elseif err == PSBFR_AA_POINT then
    isNotice = 0 >= X2Player:GetExchangeRatio()
    if isNotice then
      erroeMsg = GetUIText(ERROR_MSG, "NOT_ENOUGH_AA_POINT")
    else
      erroeMsg = GetUIText(ERROR_MSG, "PREMIUM_SERVICE_NOT_ENOUGH_AA_POINT")
    end
    priceType = 1
  end
  local function PremiumServiceBuyResult(wnd, infoTable)
    function wnd:OkProc()
      if isNotice == false then
        X2PremiumService:ViewBuyCashWindow(priceType)
      end
    end
    wnd:SetTitle("")
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = erroeMsg
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(PremiumServiceBuyResult, UIParent:GetId(), isNotice and {buttonType = DBT_OK} or {buttonType = DBT_OK_CANCEL})
end
