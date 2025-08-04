function CreateStoreWnd(parent)
  local wnd = CreateWindow("storeWnd", parent)
  wnd:AddAnchor("CENTER", "UIParent", 0, 0)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  wnd:SetTitle(locale.inven.paying_drawing)
  wnd:EnableHidingIsRemove(true)
  wnd:SetCloseOnEscape(true)
  wnd:RegisterStack(W_MODULE:Create("desc", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.inven.inputAmount
  }))
  local editSection = wnd:CreateChildWidget("emptywidget", "editSection", 0, false)
  local aaPointEditsWindow, moneyEditsWindow, aaPointGuide, moneyGuide
  local height = 0
  local xOffset = 0
  local bankCurrency = X2Bank:GetCurrency()
  if bankCurrency == CURRENCY_GOLD_WITH_AA_POINT then
    aaPointGuide = W_ICON.CreateGuideIconWidget(wnd, "aaPointGuide", locale.moneyTooltip.aapoint)
    moneyGuide = W_ICON.CreateGuideIconWidget(wnd, "moneyGuide", locale.moneyTooltip.money)
    xOffset = -(moneyGuide:GetWidth() / 2)
    yOffset = 3
  end
  if bankCurrency == CURRENCY_GOLD_WITH_AA_POINT or bankCurrency == CURRENCY_AA_POINT then
    aaPointEditsWindow = W_MONEY.CreateAAPointEditsWindow("aaPointEditsWindow", wnd)
    aaPointEditsWindow:AddAnchor("TOP", editSection, xOffset, 0)
    height = height + aaPointEditsWindow:GetHeight()
  end
  if bankCurrency == CURRENCY_GOLD or bankCurrency == CURRENCY_GOLD_WITH_AA_POINT then
    moneyEditsWindow = W_MONEY.CreateMoneyEditsWindow("moneyEditsWindow", wnd)
    height = height + moneyEditsWindow:GetHeight()
    if aaPointEditsWindow ~= nil then
      local yOffset = 5
      moneyEditsWindow:AddAnchor("TOP", aaPointEditsWindow, "BOTTOM", 0, yOffset)
      aaPointGuide:AddAnchor("LEFT", aaPointEditsWindow, "RIGHT", 5, 0)
      height = height + yOffset
    else
      moneyEditsWindow:AddAnchor("TOP", editSection, xOffset, 0)
    end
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
      local aaPoint = "0"
      if aaPointEditsWindow ~= nil then
        aaPoint = aaPointEditsWindow:GetAmountStr()
      end
      local money = "0"
      if moneyEditsWindow ~= nil then
        money = moneyEditsWindow:GetAmountStr()
      end
      X2Bank:Deposit(money, aaPoint)
    end
  })
  buttonSet:AddButton("widhdraw", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.inven.withdraw,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local aaPoint = "0"
      if aaPointEditsWindow ~= nil then
        aaPoint = aaPointEditsWindow:GetAmountStr()
      end
      local money = "0"
      if moneyEditsWindow ~= nil then
        money = moneyEditsWindow:GetAmountStr()
      end
      X2Bank:Withdraw(money, aaPoint)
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
