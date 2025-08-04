function AssignGuildFunctionsHandler(wnd)
  function wnd:ShowProc()
    local infoGB = X2Faction:GetGuildFunctionStatus(EGFT_BANK)
    local expedlevel = X2Faction:GetMyExpeditionLevel()
    local fstatus
    if infoGB.remaintime > 0 then
      fstatus = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_active")
    else
      fstatus = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_inactive")
    end
    wnd.gfBankStatus:SetText(string.format(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_status"), fstatus, tostring(infoGB.level), tostring(MakeTimeString(infoGB.remaintime))))
    local infoBF = X2Faction:GetGuildFunctionStatus(EGFT_BUFF)
    if infoBF.remaintime > 0 then
      fstatus = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_active")
    else
      fstatus = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_inactive")
    end
    wnd.gfBuffStatus:SetText(string.format(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_status"), fstatus, tostring(infoBF.level), tostring(MakeTimeString(infoBF.remaintime))))
    local infoGS = X2Faction:GetGuildFunctionStatus(EGFT_SHOP)
    if infoGS.remaintime > 0 then
      fstatus = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_active")
    else
      fstatus = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_inactive")
    end
    wnd.gfShopStatus:SetText(string.format(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_status"), fstatus, tostring(infoGS.level), tostring(MakeTimeString(infoGS.remaintime))))
    local infoGQ = X2Faction:GetGuildFunctionStatus(EGFT_QUEST)
    if infoGQ.remaintime > 0 then
      fstatus = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_active")
    else
      fstatus = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_inactive")
    end
    wnd.gfQuestStatus:SetText(string.format(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_status"), fstatus, tostring(infoGQ.level), tostring(MakeTimeString(infoGQ.remaintime))))
    local policy = GetRolePolicy("my")
    local managerGF = policy[GetRolePolicyList().MANAGER_GF]
    wnd.levelListBankCombo:SetEnable(managerGF)
    wnd.gfBankAPCButton:Enable(managerGF)
    wnd.levelListBuffCombo:SetEnable(managerGF)
    wnd.gfBuffAPCButton:Enable(managerGF)
    wnd.levelListShopCombo:SetEnable(managerGF)
    wnd.gfShopAPCButton:Enable(managerGF)
    wnd.levelListQuestCombo:SetEnable(managerGF)
    wnd.gfQuestAPCButton:Enable(managerGF)
    wnd.levelListGFCombo:SetEnable(managerGF)
    wnd.amountListGFCombo:SetEnable(managerGF)
    wnd.gfBuyButton:Enable(managerGF)
    wnd.scrollWnd:UpdateLeveListBankCombo(infoGB.level)
    wnd.scrollWnd:UpdateLeveListBuffCombo(infoBF.level)
    wnd.scrollWnd:UpdateLeveListShopCombo(infoGS.level)
    wnd.scrollWnd:UpdateLeveListQuestCombo(infoGQ.level)
    wnd.scrollWnd:UpdateLeveListBuyCombo(expedlevel)
  end
  function wnd.okButton:OnClick()
    wnd:Show(false)
  end
  wnd.okButton:SetHandler("OnClick", wnd.okButton.OnClick)
  function wnd.levelListBankCombo:SelectedProc(selIndex)
    selectedIndex = selIndex
    local info = X2Faction:GetGuildFunctionStatus(EGFT_BANK)
    if info.remaintime == 0 then
      wnd.gfBankAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_btn"))
    elseif selIndex == info.level then
      wnd.gfBankAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_prolong_btn"))
    else
      wnd.gfBankAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_change_btn"))
    end
  end
  function wnd.levelListBuffCombo:SelectedProc(selIndex)
    selectedIndex = selIndex
    local info = X2Faction:GetGuildFunctionStatus(EGFT_BUFF)
    if info.remaintime == 0 then
      wnd.gfBuffAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_btn"))
    elseif selIndex == info.level then
      wnd.gfBuffAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_prolong_btn"))
    else
      wnd.gfBuffAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_change_btn"))
    end
  end
  function wnd.levelListShopCombo:SelectedProc(selIndex)
    selectedIndex = selIndex
    local info = X2Faction:GetGuildFunctionStatus(EGFT_SHOP)
    if info.remaintime == 0 then
      wnd.gfShopAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_btn"))
    elseif selIndex == info.level then
      wnd.gfShopAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_prolong_btn"))
    else
      wnd.gfShopAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_change_btn"))
    end
  end
  function wnd.levelListQuestCombo:SelectedProc(selIndex)
    selectedIndex = selIndex
    local info = X2Faction:GetGuildFunctionStatus(EGFT_QUEST)
    if info.remaintime == 0 then
      wnd.gfQuestAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_btn"))
    elseif selIndex == info.level then
      wnd.gfQuestAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_prolong_btn"))
    else
      wnd.gfQuestAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_change_btn"))
    end
  end
  function wnd.levelListGFCombo:SelectedProc(selIndex)
    selectedIndex = selIndex
    local expedlevel = X2Faction:GetMyExpeditionLevel()
    local policy = GetRolePolicy("my")
    local managerGF = policy[GetRolePolicyList().MANAGER_GF]
    wnd.gfBuyButton:Enable(managerGF and selIndex <= expedlevel)
  end
  local ProcActivateProlongChange = function(functype, functext, selectedLevel)
    local function DialogHandler(window)
      local info = X2Faction:GetGuildFunctionStatus(functype)
      local priceInfo = X2Faction:GetGuildFunctionPrice(functype, selectedLevel)
      local wintitle, contentstr
      if info.remaintime == 0 then
        wintitle = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_title", X2Locale:LocalizeUiText(COMMON_TEXT, functext))
        contentstr = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_content", X2Locale:LocalizeUiText(COMMON_TEXT, functext))
      elseif selectedLevel == info.level then
        wintitle = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_prolong_title", X2Locale:LocalizeUiText(COMMON_TEXT, functext))
        contentstr = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_prolong_content", X2Locale:LocalizeUiText(COMMON_TEXT, functext))
      else
        wintitle = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_change_title", X2Locale:LocalizeUiText(COMMON_TEXT, functext))
        contentstr = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_change_content", X2Locale:LocalizeUiText(COMMON_TEXT, functext))
      end
      local itemCount = X2Item:CountInBag(priceInfo.itemType)
      window:SetTitle(wintitle)
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = contentstr
      }
      window:RegisterStack(W_MODULE:Create("textbox", window, W_MODULE.TYPES.TEXTBOX, textData))
      local itemData = {
        itemInfo = X2Item:GetItemInfoByType(priceInfo.itemType),
        stack = {
          itemCount,
          priceInfo.itemCount
        }
      }
      window:RegisterStack(W_MODULE:Create("itemIcon", window, W_MODULE.TYPES.ICON_VERTICAL, itemData))
      function window:OkProc()
        X2Faction:RequestGuildFunctionACP(functype, selectedLevel)
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
  end
  local function ProcBankActivateProlongChange(functype, functext)
    ProcActivateProlongChange(EGFT_BANK, "expedition_func_bank_title", wnd.levelListBankCombo:GetSelectedIndex())
  end
  wnd.gfBankAPCButton:SetHandler("OnClick", ProcBankActivateProlongChange)
  local function ProcBuffActivateProlongChange(functype, functext)
    ProcActivateProlongChange(EGFT_BUFF, "expedition_func_buff_title", wnd.levelListBuffCombo:GetSelectedIndex())
  end
  wnd.gfBuffAPCButton:SetHandler("OnClick", ProcBuffActivateProlongChange)
  local function ProcShopActivateProlongChange(functype, functext)
    ProcActivateProlongChange(EGFT_SHOP, "expedition_func_shop_title", wnd.levelListShopCombo:GetSelectedIndex())
  end
  wnd.gfShopAPCButton:SetHandler("OnClick", ProcShopActivateProlongChange)
  local function ProcQuestActivateProlongChange(functype, functext)
    ProcActivateProlongChange(EGFT_QUEST, "expedition_func_quest_title", wnd.levelListQuestCombo:GetSelectedIndex())
  end
  wnd.gfQuestAPCButton:SetHandler("OnClick", ProcQuestActivateProlongChange)
  local function ProcGFBuy()
    local function DialogHandler(window)
      local selectedLevel = wnd.levelListGFCombo:GetSelectedIndex()
      local selectedAmount = wnd.amountListGFCombo:GetSelectedInfo().value
      local priceInfo = X2Faction:GetGuildFunctionCertificatePrice(selectedLevel)
      local wintitle = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buy_title")
      local contentstr = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buy_content")
      local price = priceInfo.exp * selectedAmount
      window:SetTitle(wintitle)
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = contentstr
      }
      window:RegisterStack(W_MODULE:Create("textbox", window, W_MODULE.TYPES.TEXTBOX, textData))
      local data = {
        [W_MODULE.ATTRIBUTE.TYPE] = "guildexp",
        [W_MODULE.ATTRIBUTE.VALUE] = price
      }
      window:RegisterStack(W_MODULE:Create("exp", window, W_MODULE.TYPES.VALUE_BOX_DIALOG, data, {
        [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false
      }))
      function window:OkProc()
        X2Faction:RequestGuildFunctionCertificateBuy(selectedLevel, selectedAmount)
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
  end
  wnd.gfBuyButton:SetHandler("OnClick", ProcGFBuy)
  function wnd.guildEffectInfoButton:OnClick()
    wnd.guildBuffWindow:Show(not wnd.guildBuffWindow:IsVisible())
  end
  wnd.guildEffectInfoButton:SetHandler("OnClick", wnd.guildEffectInfoButton.OnClick)
  function wnd.guildBankInfoButton:OnClick()
    local DialogHandler = function(window)
      window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_bank_title"))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_bank_info")
      }
      window:RegisterStack(W_MODULE:Create("textbox", window, W_MODULE.TYPES.TEXTBOX, textData))
    end
    X2DialogManager:RequestDialog(DialogHandler, wnd:GetId(), DBT_OK)
  end
  wnd.guildBankInfoButton:SetHandler("OnClick", wnd.guildBankInfoButton.OnClick)
  function wnd.guildShopInfoButton:OnClick()
    local DialogHandler = function(window)
      window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_shop_title"))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_shop_info")
      }
      window:RegisterStack(W_MODULE:Create("textbox", window, W_MODULE.TYPES.TEXTBOX, textData))
    end
    X2DialogManager:RequestDialog(DialogHandler, wnd:GetId(), DBT_OK)
  end
  wnd.guildShopInfoButton:SetHandler("OnClick", wnd.guildShopInfoButton.OnClick)
  function wnd.guildQuestInfoButton:OnClick()
    local DialogHandler = function(window)
      window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_quest_title"))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_quest_info")
      }
      window:RegisterStack(W_MODULE:Create("textbox", window, W_MODULE.TYPES.TEXTBOX, textData))
    end
    X2DialogManager:RequestDialog(DialogHandler, wnd:GetId(), DBT_OK)
  end
  wnd.guildQuestInfoButton:SetHandler("OnClick", wnd.guildQuestInfoButton.OnClick)
  local events = {
    EXPEDITION_MANAGEMENT_GUILD_FUNCTION_CHANGED = function()
      if X2Faction:GetMyExpeditionId() == 0 then
        return
      end
      if wnd:IsVisible() then
        wnd:ShowProc()
      end
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
end
local guildFunctionBuffChangeFrame = CreateGuildFunctionBuffWindow("guildFunctionBuffChangeFrame", "UIParent")
guildFunctionBuffChangeFrame:AddAnchor("CENTER", "UIParent", 0, 0)
ADDON:RegisterContentWidget(UIC_EXPEDITION_GUILD_FUNCTION_CHANGE_BUFF, guildFunctionBuffChangeFrame)
local guildFunctionBuffChangeEvents = {
  TARGET_CHANGED = function()
    guildFunctionBuffChangeFrame:Show(false)
  end,
  ENTERED_WORLD = function()
    guildFunctionBuffChangeFrame:Show(false)
  end
}
guildFunctionBuffChangeFrame:SetHandler("OnEvent", function(this, event, ...)
  guildFunctionBuffChangeEvents[event](...)
end)
RegistUIEvent(guildFunctionBuffChangeFrame, guildFunctionBuffChangeEvents)
