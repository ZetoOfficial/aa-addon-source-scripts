function SetViewOfTradeWindow()
  local SetViewOfTradeItemSlot = function(parent, x, y, gapX, gapY, isMine)
    parent.item = {}
    for k = 1, x do
      for j = 1, y do
        local index = y * k - y + j
        parent.item[index] = CreateIconButton(string.format("item[%d]", index), parent)
        parent.item[index]:AddAnchor("TOPLEFT", parent, (j - 1) * gapX, (k - 1) * gapY)
        parent.item[index]:Show(true)
      end
    end
  end
  local function CreateTradePanel(parentWnd, id, isMine)
    local tradeModule = W_MODULE:Create(id, parentWnd, W_MODULE.TYPES.TITLE_BOX, {title = ""}, {
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 390
    })
    function tradeModule:SetName(name)
      self:SetData({title = name})
    end
    local tradeBox = tradeModule:CreateChildWidget("emptywidget", "tradeBox", 0, false)
    tradeBox:SetExtent(350, 123)
    tradeModule:AddBody(tradeBox, false)
    local tradeFixer = tradeBox:CreateDrawable(TEXTURE_PATH.HUD, "actionbar_effect", "overlay")
    tradeFixer:SetTextureColor("trade_green")
    tradeFixer:SetExtent(256, 136)
    tradeFixer:AddAnchor("LEFT", tradeBox, -7, 0)
    local tradeSlot = tradeBox:CreateChildWidget("emptywidget", "tradeSlot", 0, false)
    tradeSlot:SetExtent(242, 90)
    tradeSlot:AddAnchor("TOPLEFT", tradeBox, 0, 0)
    local gap = F_PREFIX_SIZE:GetDefaultIconGap()
    SetViewOfTradeItemSlot(tradeSlot, 2, gap, gap + F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_42), 48)
    tradeModule.tradeSlot = tradeSlot
    if isMine then
      do
        local moneyEditor
        if X2Trade:GetCurrencyForUserTrade() == CURRENCY_AA_POINT then
          moneyEditor = W_MONEY.CreateAAPointEditsWindow("moneyEditor", tradeBox)
        else
          moneyEditor = W_MONEY.CreateMoneyEditsWindow("moneyEditor", tradeBox)
        end
        moneyEditor:AddAnchor("TOPLEFT", tradeSlot, "BOTTOMLEFT", 0, 7)
        moneyEditor:SetExtent(244, 26)
        moneyEditor.goldEdit:SetWidth(132)
        moneyEditor.silverEdit:SetWidth(52)
        moneyEditor.copperEdit:SetWidth(52)
        tradeModule.moneyEditor = moneyEditor
        local tradeDecision = tradeBox:CreateChildWidget("button", "tradeDecision", 0, false)
        tradeDecision:AddAnchor("RIGHT", tradeBox, -6, 0)
        tradeDecision:SetStyle("trade_check_yellow")
        tradeModule.tradeDecision = tradeDecision
        function tradeModule:SetChecked(isChecked)
          if isChecked == true then
            tradeDecision:SetStyle("trade_check_green")
          else
            tradeDecision:SetStyle("trade_check_yellow")
          end
          tradeFixer:Show(isChecked)
        end
        tradeModule:SetName(locale.trade.myStuff)
      end
    else
      do
        local moneyModule = W_MODULE:Create("moneyModule", tradeBox, W_MODULE.TYPES.VALUE_BOX, nil, {
          [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false,
          [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false,
          [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_RIGHT
        })
        moneyModule:SetExtent(242, 24)
        moneyModule:AddAnchor("TOPLEFT", tradeSlot, "BOTTOMLEFT", 0, 7)
        tradeModule.moneyModule = moneyModule
        local moneyModuleSetting = {
          [W_MODULE.ATTRIBUTE.TYPE] = "cost",
          [W_MODULE.ATTRIBUTE.CURRENCY] = X2Trade:GetCurrencyForUserTrade() == CURRENCY_AA_POINT and CURRENCY_AA_POINT or CURRENCY_GOLD,
          [W_MODULE.ATTRIBUTE.VALUE] = 0
        }
        function moneyModule:SetMoney(money)
          moneyModuleSetting[W_MODULE.ATTRIBUTE.VALUE] = money
          self:SetData(moneyModuleSetting)
        end
        moneyModule:SetMoney(0)
        local tradeDecision = tradeBox:CreateDrawable(TEXTURE_PATH.TRADE_YELLOW, "trade_yellow", "artwork")
        tradeDecision:AddAnchor("RIGHT", tradeBox, -13, 0)
        tradeModule.tradeDecision = tradeDecision
        function tradeModule:SetChecked(isChecked)
          if isChecked == true then
            tradeDecision:SetTexture(TEXTURE_PATH.TRADE_GREEN)
            tradeDecision:SetTextureInfo("trade_green")
          else
            tradeDecision:SetTexture(TEXTURE_PATH.TRADE_YELLOW)
            tradeDecision:SetTextureInfo("trade_yellow")
          end
          tradeFixer:Show(isChecked)
        end
      end
    end
    tradeModule:SetChecked(false)
    return tradeModule
  end
  local window = CreateWindow("tradeWnd", "UIParent", "trade")
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430))
  window:AddAnchor("LEFT", "UIParent", 5, 0)
  window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "trade"))
  window:SetSounds("trade")
  window:SetCloseOnEscape(true)
  local targetPanel = CreateTradePanel(window, "targetPanel", false)
  window:RegisterStack(targetPanel)
  window.targetPanel = targetPanel
  local myPanel = CreateTradePanel(window, "myPanel", true)
  window:RegisterStack(myPanel, 30)
  window.myPanel = myPanel
  local arrow1 = window:CreateDrawable(TEXTURE_PATH.STEP_ARROW, "step_arrow", "artwork")
  local arrow2 = window:CreateDrawable(TEXTURE_PATH.STEP_ARROW, "step_arrow_reversal", "artwork")
  arrow1:SetTextureColor("default")
  arrow2:SetTextureColor("default")
  arrow1:AddAnchor("TOPRIGHT", targetPanel, "BOTTOM", -2, 9)
  arrow2:AddAnchor("TOPLEFT", targetPanel, "BOTTOM", 2, 9)
  local currencyExchangeFee = X2Util:GetCurrencyExchangeFee()
  if currencyExchangeFee > 0 then
    do
      local exchangeFeeModule = W_MODULE:Create("exchangeFeeModule", myPanel, W_MODULE.TYPES.VALUE_BOX, nil, {
        [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "currency_exchange_fee_tooltip", tostring(currencyExchangeFee)),
        [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_RIGHT,
        [W_MODULE.ATTRIBUTE.USE_ENOUGH] = true,
        [W_MODULE.ATTRIBUTE.ENOUGH_FUNC] = function(dataType, currency, convertedValue)
          local gold = myPanel.moneyEditor.goldEdit:GetText()
          local silver = myPanel.moneyEditor.silverEdit:GetText()
          local copper = myPanel.moneyEditor.copperEdit:GetText()
          local moneyStr = X2Util:MakeMoneyString(gold, silver, copper)
          return X2Trade:HasEnoughExchangeFee(moneyStr, convertedValue)
        end
      })
      window:RegisterStack(exchangeFeeModule)
      window.exchangeFeeModule = exchangeFeeModule
      local feeModuleSetting = {
        [W_MODULE.ATTRIBUTE.CURRENCY] = X2Trade:GetCurrencyForUserTrade(),
        [W_MODULE.ATTRIBUTE.TYPE] = "exchange_fee",
        [W_MODULE.ATTRIBUTE.VALUE] = 0
      }
      function exchangeFeeModule:SetMoney(money)
        feeModuleSetting[W_MODULE.ATTRIBUTE.VALUE] = money
        self:SetData(feeModuleSetting)
      end
      exchangeFeeModule:SetMoney(0)
    end
  end
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("trade", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  return window
end
