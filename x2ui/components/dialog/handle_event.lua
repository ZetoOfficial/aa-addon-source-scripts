local alreadyShowRequestBuyLaborPowerDialog = false
local function AskBuyLaborPower()
  if alreadyShowRequestBuyLaborPowerDialog then
    return
  end
  local timeStampKey = "request_buy_labor_power_one_day_hide"
  local localData = X2Time:GetLocalDate()
  local stamp = string.format("%s-%s-%s", localData.year, localData.month, localData.day)
  local savedStamp = UI:GetUIStamp(timeStampKey)
  if savedStamp == stamp then
    return
  end
  local function DecorateBuyLaborPowerNotifyFunc(wnd, infoTable)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "not_enough_labor_power"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "lack_laborpower")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local checkData = {
      text = GetUIText(COMMON_TEXT, "hide_window"),
      stamp = {key = timeStampKey, subKey = stamp}
    }
    wnd:RegisterStack(W_MODULE:Create("checkbox", wnd, W_MODULE.TYPES.CHECKBOX, checkData))
    function wnd:ShowProc()
      alreadyShowRequestBuyLaborPowerDialog = true
    end
    function wnd:OkProc()
      ADDON:ToggleContent(UIC_INGAME_SHOP)
      alreadyShowRequestBuyLaborPowerDialog = false
    end
    function wnd:CancelProc()
      alreadyShowRequestBuyLaborPowerDialog = false
    end
  end
  X2DialogManager:RequestDialog(DecorateBuyLaborPowerNotifyFunc, UIParent:GetId())
end
UIParent:SetEventHandler("ASK_BUY_LABOR_POWER_POTION", AskBuyLaborPower)
local isVisibleForceAttack = false
local function DialogToggleForceAttack(forceAttackLevel)
  local timeStampKey = "request_force_attack_hide"
  local localData = X2Time:GetLocalDate()
  local stamp = string.format("%s-%s-%s", localData.year, localData.month, localData.day)
  local savedStamp = UI:GetUIStamp(timeStampKey)
  if savedStamp == stamp or X2Option:GetOptionItemValue(OIT_OPTION_HIDE_BLOODLUST_MODE) == 1 then
    X2Player:ToggleForceAttack()
    return
  end
  if isVisibleForceAttack == true then
    return
  end
  local function AskForceAttack(wnd, infoTable)
    isVisibleForceAttack = true
    wnd:SetTitle(GetUIText(COMMON_TEXT, "force_attack"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "force_attack_warring_msg", tostring(forceAttackLevel + 1))
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local checkData = {
      text = GetUIText(COMMON_TEXT, "hide_window"),
      stamp = {key = timeStampKey, subKey = stamp}
    }
    wnd:RegisterStack(W_MODULE:Create("checkBox", wnd, W_MODULE.TYPES.CHECKBOX, checkData))
    function wnd:OkProc()
      X2Player:ToggleForceAttack()
      isVisibleForceAttack = false
    end
    function wnd:CancelProc()
      isVisibleForceAttack = false
    end
  end
  X2DialogManager:RequestDialog(AskForceAttack, UIParent:GetId())
end
UIParent:SetEventHandler("ASK_FORCE_ATTACK", DialogToggleForceAttack)
function ShowResultBuyAAPoint(result, moneyString)
  local function ResultBuyAAPoint(wnd, infoTable)
    wnd:SetTitle(locale.inGameShop.chargeAAPoint)
    local str = ""
    if result then
      str = GetUIText(INGAMESHOP_TEXT, "buy_success_aa_point")
    else
      str = GetUIText(ERROR_MSG, "INGAME_SHOP_BUY_FAIL_AA_POINT")
    end
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = str
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT,
      [W_MODULE.ATTRIBUTE.VALUE] = moneyString
    }, {
      [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false
    }))
  end
  X2DialogManager:RequestDialog(ResultBuyAAPoint, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("BUY_RESULT_AA_POINT", ShowResultBuyAAPoint)
local ShowAntibotPunishMessage = function(message)
  local function AntibotPunishMessage(wnd, infoTable)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = message
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(AntibotPunishMessage, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("ANTIBOT_PUNISH", ShowAntibotPunishMessage)
local ShowUnfinishedBuildHouse = function(message)
  local function UnfinishedBuildHouse(wnd, infoTable)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "diglog_title_of_unifinished_build_house"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = message
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(UnfinishedBuildHouse, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("UNFINISHED_BUILD_HOUSE", ShowUnfinishedBuildHouse)
local ShowBuildCondition = function(param)
  local function DialogHandler(dialog)
    dialog:SetTitle(param.title)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = string.format([[
%s[%s]|r
%s]], F_COLOR.GetColor("blue", true), param.name, param.buildExplanation)
    }
    dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, textData))
    dialog:RegisterStack(W_MODULE:Create("titleBox", dialog, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
      titleInfo = {
        title = param.effectDesc,
        [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = param.tooltip
      },
      [W_MODULE.ATTRIBUTE.TEXT] = param.buildEffect
    }))
    if param.isLastStep == false and param.itemType ~= 0 then
      dialog:RegisterStack(W_MODULE:Create("iconTitleBox", dialog, W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX, {
        itemIconInfo = {
          itemInfo = X2Item:GetItemInfoByType(param.itemType),
          stack = param.itemCount,
          enable = true
        },
        titleInfo = {
          title = GetCommonText("build_condition_progress")
        }
      }))
      dialog:RegisterStack(W_MODULE:Create("textBox", dialog, W_MODULE.TYPES.TEXTBOX, {
        type = "default",
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("next_step_needed", param.reqItemCount - param.devoteItemCount)
      }))
    end
    local events = {
      INTERACTION_END = function()
        X2DialogManager:OnCancel(dialog:GetId())
      end
    }
    dialog:SetHandler("OnEvent", function(this, event, ...)
      events[event](...)
    end)
    RegistUIEvent(dialog, events)
    dialog:SetWindowModal(false)
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("BUILD_CONDITION", ShowBuildCondition)
function DialogReloadCash(money)
  local function reloadCash(wnd)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "reload_cash_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "reload_cash_content", money)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(reloadCash, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("RELOAD_CASH", DialogReloadCash)
function ShowSensitiveOperationVerify(seqNum, url)
  local function SensitiveOperationCertiVerify(wnd, infoTable)
    function wnd:OkProc()
      OnToggleSensitiveOperationVerify(url)
    end
    function wnd:CancelProc()
      X2Player:CancelSensitiveOperationVerify(seqNum)
    end
    wnd:SetTitle(locale.sensitiveOperation.title)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = locale.sensitiveOperation.content
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(SensitiveOperationCertiVerify, UIParent:GetId())
end
UIParent:SetEventHandler("SENSITIVE_OPERATION_VERIFY", ShowSensitiveOperationVerify)
function ShowSensitiveOperationVerifySuccess()
  local SensitiveOperationCertiVerifySuccess = function(wnd)
    wnd:SetTitle(locale.sensitiveOperation.title)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = locale.sensitiveOperation.successContent
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(SensitiveOperationCertiVerifySuccess, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("SENSITIVE_OPERATION_VERIFY_SUCCESS", ShowSensitiveOperationVerifySuccess)
local ShowAccountRestrictNoticeMessage = function()
  local code, month, day = X2Player:GetAccountRestrictInfo()
  if code == ACCOUNT_RESTRICT_CODE_NONE then
    return
  end
  local function AccountRestrictNoticeMessage(wnd)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "warring"))
    local msgBody = ""
    if code == ACCOUNT_RESTRICT_CODE_NEXON then
      msgBody = X2Locale:LocalizeUiText(COMMON_TEXT, "account_restrict_by_nexon", F_TEXT.SetSlashFormat(month, day))
    else
      msgBody = X2Locale:LocalizeUiText(COMMON_TEXT, "account_restrict_by_xl")
    end
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = string.format([[
%s

%s]], X2Locale:LocalizeUiText(ERROR_MSG, "ACCOUNT_RESTRICT_STATE"), msgBody)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(AccountRestrictNoticeMessage, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("ACCOUNT_RESTRICT_NOTICE", ShowAccountRestrictNoticeMessage)
local ShowLockupAndImprisonNoticeMessage = function()
  local LockupAndImprisionNoticeMessage = function(wnd)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "warring"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "lockup_and_imprison_notice")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(LockupAndImprisionNoticeMessage, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("LOCKUP_AND_IMPRISON_NOTICE", ShowLockupAndImprisonNoticeMessage)
