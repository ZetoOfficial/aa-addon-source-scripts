function CreateStoreGuildBankWnd(parent)
  local wnd = CreateWindow("storeGuildBankWnd", parent)
  wnd:AddAnchor("CENTER", "UIParent", 0, 0)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  wnd:SetTitle(locale.inven.paying_drawing)
  wnd:EnableHidingIsRemove(true)
  wnd:SetCloseOnEscape(true)
  wnd:RegisterStack(W_MODULE:Create("desc", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.inven.inputAmount
  }))
  local editSection = wnd:CreateChildWidget("emptywidget", "editSection", 0, false)
  local moneyEditsWindow, moneyGuide
  local height = 0
  local xOffset = 0
  local bankCurrency = X2GuildBank:GetCurrency()
  if bankCurrency == CURRENCY_GOLD then
    moneyEditsWindow = W_MONEY.CreateMoneyEditsWindow("moneyEditsWindow", wnd)
    moneyGuide = W_ICON.CreateGuideIconWidget(wnd, "moneyGuide", locale.moneyTooltip.money)
    height = height + moneyEditsWindow:GetHeight()
    moneyEditsWindow:AddAnchor("TOP", editSection, xOffset, 0)
    if moneyGuide ~= nil then
      moneyGuide:AddAnchor("LEFT", moneyEditsWindow, "RIGHT", 5, 0)
    end
  end
  editSection:SetExtent(wnd:GetWidth(), height)
  wnd:RegisterStack(editSection, 10)
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("deposit", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.inven.deposit,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local money = "0"
      if moneyEditsWindow ~= nil then
        money = moneyEditsWindow:GetAmountStr()
      end
      X2GuildBank:Deposit(money)
    end
  })
  buttonSet:AddButton("widhdraw", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.inven.withdraw,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local money = "0"
      if moneyEditsWindow ~= nil then
        money = moneyEditsWindow:GetAmountStr()
      end
      X2GuildBank:Withdraw(money)
    end
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.questContext.cancel,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      wnd:Show(false)
    end
  })
  wnd:RegisterStack(buttonSet, wnd:FooterStackGap())
  wnd:ApplyAutoHeightByStack()
  return wnd
end
