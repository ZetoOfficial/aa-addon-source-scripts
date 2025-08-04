function CallUnlockTodayQuestDialog(title, todayQuestType, info)
  local function DialogUnlockTodayQuestHandler(dlg)
    dlg:SetTitle(title)
    if info.requireItem ~= nil and info.requireItem ~= 0 and 0 < info.requireItemCount then
      local itemInfo = X2Item:GetItemInfoByType(info.requireItem)
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "unlock_today_quest_use_item", info.title)
      }
      dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
      local data = {
        itemInfo = itemInfo,
        stack = info.requireItemCount
      }
      dlg:RegisterStack(W_MODULE:Create("itemIcon", dlg, W_MODULE.TYPES.ICON_VERTICAL, data))
    else
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "unlock_today_quest", info.title)
      }
      dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
    end
    function dlg:OkProc()
      X2Achievement:HandleClickTodayAssignment(todayQuestType, info.realStep)
    end
  end
  X2DialogManager:RequestDialog(DialogUnlockTodayQuestHandler, UIParent:GetId())
end
function ShowCancelProtectionDialog()
  local DialogHandler = function(wnd, infoTable)
    function wnd:OkProc()
      X2Faction:RequestCancelProtection()
    end
    wnd:SetTitle(GetCommonText("expedition_my_disable_protect"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ask_cancel_protection_for_expedition_dialog_content")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
function ShowPremiumServiceBuyCharacterCheck(index)
  local function PremiumServiceBuyCharacterCheck(wnd, infoTable)
    function wnd:OkProc()
      ShowPremiumServiceBuy(index)
    end
    wnd:SetTitle(locale.premium.premium_buy)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "premium_service_character_check", X2Player:GetPremiumItemReceiveCharacterName())
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(PremiumServiceBuyCharacterCheck, UIParent:GetId())
end
function ShowPremiumServiceBuy(index)
  local function PremiumServiceBuy(wnd, infoTable)
    function wnd:OkProc()
      local result = X2PremiumService:BuyPremiumService(index)
      PremiumResultWaitPage(true)
      if result ~= PSBFR_NONE then
        ShowPremiumServiceBuyResult(result)
      end
    end
    wnd:SetTitle(locale.premium.premium_buy)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(PREMIUM_TEXT, "premium_buy_explan")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    if premiumServiceLocale.warringMsg then
      local textData = {
        type = "underline",
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(PREMIUM_TEXT, "premium_warring_site_open"),
        clickFunc = function()
          X2PremiumService:OpenPremiumWarringSite(index)
        end
      }
      wnd:RegisterStack(W_MODULE:Create("underline", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      local checkData = {
        text = GetUIText(PREMIUM_TEXT, "premium_warring_check"),
        mustCheck = true
      }
      wnd:RegisterStack(W_MODULE:Create("checkbox", wnd, W_MODULE.TYPES.CHECKBOX, checkData))
    end
  end
  X2DialogManager:RequestDialog(PremiumServiceBuy, UIParent:GetId())
end
function ShowCashChargeDialog(caller)
  if X2Player:UseSteam() then
    X2Player:RequestCashCharge()
    return
  end
  local DecorateCashChargeNotifyFunc = function(wnd)
    function wnd:OkProc()
      X2Player:RequestCashCharge()
    end
    wnd:SetTitle(GetUIText(INGAMESHOP_TEXT, "chargeCash"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(INGAMESHOP_TEXT, "noticeForCashCharge")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(DecorateCashChargeNotifyFunc, caller:GetId())
end
function RequestCashUrl(name, index)
  function DecorateCashChargeNotifyFunc(wnd, infoTable)
    function wnd:OkProc()
      X2PremiumService:OpenPremiumWarringSite(index)
    end
    wnd:SetTitle(name)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("notice_for_cash_url", name)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(DecorateCashChargeNotifyFunc, UIParent:GetId())
end
local SetRepresentCharacter = function(charIndex)
  local function SetRepresentCharacter(wnd, infoTable)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "set_represent_character_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "set_represent_character_content", X2LoginCharacter:GetLoginCharacterName(charIndex))
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    function wnd:OkProc()
      X2LoginCharacter:SetRepresentCharacter(charIndex)
    end
  end
  X2DialogManager:RequestDialog(SetRepresentCharacter, UIParent:GetId())
end
local DeleteRepresentCharacter = function(charIndex)
  local function DeleteRepresentCharacter(wnd, infoTable)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "delete_represent_character_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "delete_represent_character_content", X2LoginCharacter:GetLoginCharacterName(charIndex))
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    function wnd:OkProc()
      X2LoginCharacter:DeleteRepresentCharacter(charIndex)
    end
  end
  X2DialogManager:RequestDialog(DeleteRepresentCharacter, UIParent:GetId())
end
local ChangeRepresentCharacter = function(charIndex)
  local function ChangeRepresentCharacter(wnd, infoTable)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "change_represent_character_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "change_represent_character_content", X2LoginCharacter:GetLoginCharacterName(charIndex))
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    function wnd:OkProc()
      X2LoginCharacter:SetRepresentCharacter(charIndex)
    end
  end
  X2DialogManager:RequestDialog(ChangeRepresentCharacter, UIParent:GetId())
end
function ShowRepresentCharacter(charIndex)
  local repreCharIndex = X2LoginCharacter:GetRepresentCharacterIndex()
  if repreCharIndex == 0 then
    SetRepresentCharacter(charIndex)
  elseif repreCharIndex == charIndex then
    DeleteRepresentCharacter(charIndex)
  else
    ChangeRepresentCharacter(charIndex)
  end
end
function ShowRepresentCharacterMsg(msg, isError)
  local function RepresentCharacterResult(wnd, infoTable)
    if isError then
      wnd:SetTitle(GetUIText(COMMON_TEXT, "represent_character_error_title"))
    else
      wnd:SetTitle(GetUIText(COMMON_TEXT, "represent_character_title"))
    end
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = msg
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(RepresentCharacterResult, UIParent:GetId(), {buttonType = DBT_OK})
end
