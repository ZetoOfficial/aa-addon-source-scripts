function CreateCMDWindow(id, parent)
  local window = SetViewOfCMDWindow(id, parent)
  local submitButton = window.submitButton
  local cancelButton = window.cancelButton
  local drainButton = window.drainButton
  local function WarningEmptyCart(selectedTab)
    local buyFrame = parent.tab.window[STORE_MODE.BUY]
    local sellFrame = parent.tab.window[STORE_MODE.SELL]
    local rebuyFrame = parent.tab.window[STORE_MODE.REBUY]
    if selectedTab == STORE_MODE.BUY then
      if GetCartEmptySlotCount(buyFrame.cartBag) == 10 then
        AddMessageToSysMsgWindow(locale.store.emptyCartListMsg)
        return
      end
    elseif selectedTab == STORE_MODE.SELL then
      if GetSellEmptySlotNumber(sellFrame.sellList) == 1 then
        AddMessageToSysMsgWindow(locale.store.emptySellListMsg)
        return
      end
    elseif selectedTab == STORE_MODE.REBUY and GetCartEmptySlotCount(rebuyFrame.cartBag) == 10 then
      AddMessageToSysMsgWindow(locale.store.emptyCartListMsg)
      return
    end
  end
  function window:Init(selected)
    if selected == STORE_MODE.BUY then
      submitButton:CHANGE_BUY_EVENT()
    elseif selected == STORE_MODE.SELL then
      submitButton:CHANGE_SELL_EVENT()
    elseif selected == STORE_MODE.REBUY then
      submitButton:CHANGE_REBUY_EVENT()
    end
    window:UpdateCostDetail()
  end
  function window:ItemPrice(tip)
    local price = tip.cost
    if price == nil or price == 0 then
      if STORE_CURRENCY == CURRENCY_HONOR_POINT then
        price = tip.honorPrice
      elseif STORE_CURRENCY == CURRENCY_LIVING_POINT then
        price = tip.livingPointPrice
      elseif STORE_CURRENCY == CURRENCY_CONTRIBUTION_POINT then
        price = tip.contributionPointPrice
      end
    end
    return price
  end
  function window:CheckBundlePriceOverLimit(info, count, msg)
    local price
    if type(info) == "number" or type(info) == "string" then
      price = info
    else
      price = window:ItemPrice(info)
    end
    if F_CALC.MulNum(price, count) == nil then
      X2Chat:DispatchChatMessage(CMF_TRADE_STORE_MSG, msg)
      AddMessageToSysMsgWindow(msg)
      return false
    end
    return true
  end
  function window:UpdateCostDetail()
    local total = 0
    local aaPointTotal = 0
    local curTab = parent.tab:GetSelectedTab()
    if curTab == STORE_MODE.BUY then
      local buyFrame = parent.tab.window[STORE_MODE.BUY]
      for i = 1, #buyFrame.cartBag do
        local bag = buyFrame.cartBag[i]
        if bag[1] ~= nil then
          local tip = bag[1]
          local stackCount = bag[2]
          local price = window:ItemPrice(tip)
          local bundle = F_CALC.MulNum(price, stackCount)
          if STORE_CURRENCY == CURRENCY_CONTRIBUTION_POINT then
            local discount = X2Faction:GetGuildFunctionShopDiscount()
            if discount > 0 then
              bundle = bundle - math.floor(bundle * discount / 100)
            end
          end
          if bundle ~= nil then
            total = F_CALC.AddNum(total, bundle)
          end
        end
      end
      local datas = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          total = GetUIText(COMMON_TEXT, "purchase_cost"),
          after = GetUIText(COMMON_TEXT, "balance_after_purchase")
        }
      }
      datas[W_MODULE.ATTRIBUTE.VALUE] = {}
      local finalRemain = 0
      if STORE_CURRENCY == CURRENCY_HONOR_POINT then
        finalRemain = F_CALC.SubNum(X2Player:GetGamePoints().honorPointStr, total)
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "honor_point",
          [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_HONOR_POINT,
          total = total,
          after = finalRemain
        })
      elseif STORE_CURRENCY == CURRENCY_LIVING_POINT then
        finalRemain = F_CALC.SubNum(X2Player:GetGamePoints().livingPointStr, total)
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "living_point",
          [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_LIVING_POINT,
          total = total,
          after = finalRemain
        })
      elseif STORE_CURRENCY == CURRENCY_CONTRIBUTION_POINT then
        finalRemain = F_CALC.SubNum(X2Faction:GetMyExpeditionContributionPoint(), total)
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "contribution",
          [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_CONTRIBUTION_POINT,
          total = total,
          after = finalRemain
        })
      elseif STORE_CURRENCY == CURRENCY_ITEM_POINT then
        local coinCount = X2Item:Count(STORE_COIN_ITEM)
        finalRemain = F_CALC.SubNum(coinCount, total)
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "item_point",
          [W_MODULE.ATTRIBUTE.ITEM_POINT_INFO] = {
            [W_MODULE.ATTRIBUTE.ITEM_POINT_PATH] = STORE_COIN_ICON,
            [W_MODULE.ATTRIBUTE.ITEM_POINT_KEY] = STORE_COIN_ICON_KEY
          },
          total = total,
          after = finalRemain
        })
      else
        local gold, aaPoint
        if STORE_CURRENCY == CURRENCY_AA_POINT then
          aaPointTotal = total
          total = 0
          aaPoint = F_CALC.SubNum(X2Util:GetMyAAPointString(), aaPointTotal)
          gold = X2Util:GetMyMoneyString()
          finalRemain = aaPoint
          table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
            [W_MODULE.ATTRIBUTE.TYPE] = "aa_point",
            [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT,
            total = aaPointTotal,
            after = aaPoint
          })
        elseif STORE_CURRENCY == CURRENCY_GOLD_WITH_AA_POINT then
          gold = F_CALC.SubNum(X2Util:GetMyMoneyString(), total)
          aaPoint = X2Util:GetMyAAPointString()
          if 0 > tonumber(gold) then
            aaPointTotal = F_CALC.SubNum(0, gold)
            aaPoint = F_CALC.SubNum(aaPoint, aaPointTotal)
            gold = 0
            total = X2Util:GetMyMoneyString()
          end
          finalRemain = aaPoint
          table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
            [W_MODULE.ATTRIBUTE.TYPE] = "aa_point",
            [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT,
            total = aaPointTotal,
            after = aaPoint
          })
        else
          gold = F_CALC.SubNum(X2Util:GetMyMoneyString(), total)
          finalRemain = gold
        end
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "cost",
          [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
          total = total,
          after = gold
        })
      end
      self.costDetail:SetData(datas)
      self.submitButton:Enable(0 <= tonumber(finalRemain))
    elseif curTab == STORE_MODE.SELL then
      if STORE_CURRENCY ~= CURRENCY_GOLD and STORE_CURRENCY ~= CURRENCY_AA_POINT and STORE_CURRENCY ~= CURRENCY_GOLD_WITH_AA_POINT then
        return
      end
      local sellFrame = parent.tab.window[STORE_MODE.SELL]
      for i = 1, #sellFrame.sellList do
        local item = sellFrame.sellList[i]
        if item.slotNumber ~= nil then
          local info = X2Bag:GetBagItemInfo(1, item.slotNumber, IIK_SELL + IIK_STACK)
          if info ~= nil then
            local base = F_CALC.MulNum(info.stack or 1, info.refund)
            total = F_CALC.AddNum(total, base)
          else
            total = "0"
          end
        end
      end
      local datas = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          total = locale.store.sellTotalMoney,
          after = locale.store.sell_left_money
        }
      }
      datas[W_MODULE.ATTRIBUTE.VALUE] = {}
      if STORE_CURRENCY ~= CURRENCY_GOLD then
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "aa_point",
          [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT,
          total = aaPointTotal,
          after = X2Util:GetMyAAPointString()
        })
      end
      table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
        [W_MODULE.ATTRIBUTE.TYPE] = "cost",
        [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
        total = total,
        after = F_CALC.AddNum(X2Util:GetMyMoneyString(), total)
      })
      self.costDetail:SetData(datas)
      self.submitButton:Enable(true)
    elseif curTab == STORE_MODE.REBUY then
      if STORE_CURRENCY ~= CURRENCY_GOLD and STORE_CURRENCY ~= CURRENCY_AA_POINT and STORE_CURRENCY ~= CURRENCY_GOLD_WITH_AA_POINT then
        return
      end
      local rebuyFrame = parent.tab.window[STORE_MODE.REBUY]
      for i = 1, #rebuyFrame.cartBag do
        local bag = rebuyFrame.cartBag[i]
        if bag[1] ~= nil then
          local tip = bag[1]
          local stackCount = bag[2]
          local price = window:ItemPrice(tip)
          local bundle = F_CALC.MulNum(price, stackCount)
          if bundle ~= nil then
            total = F_CALC.AddNum(total, bundle)
          end
        end
      end
      local datas = {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          total = GetUIText(COMMON_TEXT, "purchase_cost"),
          after = GetUIText(COMMON_TEXT, "balance_after_purchase")
        }
      }
      datas[W_MODULE.ATTRIBUTE.VALUE] = {}
      if STORE_CURRENCY ~= CURRENCY_GOLD then
        table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
          [W_MODULE.ATTRIBUTE.TYPE] = "aa_point",
          [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT,
          total = aaPointTotal,
          after = X2Util:GetMyAAPointString()
        })
      end
      table.insert(datas[W_MODULE.ATTRIBUTE.VALUE], {
        [W_MODULE.ATTRIBUTE.TYPE] = "cost",
        [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
        total = total,
        after = F_CALC.SubNum(X2Util:GetMyMoneyString(), total)
      })
      self.costDetail:SetData(datas)
      self.submitButton:Enable(true)
    end
  end
  function submitButton:CHANGE_BUY_EVENT()
    local buyFrame = parent.tab.window[1]
    submitButton:SetText(locale.common.buy)
    function self:OnClick(arg)
      if arg == "LeftButton" then
        X2Store:ClearCursorOnStoreClose()
        WarningEmptyCart(1)
        local stack = {}
        local goodIndex = {}
        local currencies = {}
        local valuedIndex = 1
        local totalCost = 0
        for i = 1, #buyFrame.cartList do
          local buyItem = buyFrame.cartBag[i]
          if buyItem[1] ~= nil then
            goodIndex[valuedIndex] = buyItem[1].goodIndex
            currencies[valuedIndex] = buyItem[1].currency
            stack[valuedIndex] = tonumber(buyItem[2])
            buyFrame.cartBag[i] = {}
            valuedIndex = valuedIndex + 1
            local price = buyItem[1].cost
            if price == nil or price == 0 then
              if STORE_CURRENCY == CURRENCY_HONOR_POINT then
                price = buyItem[1].honorPrice
              elseif STORE_CURRENCY == CURRENCY_LIVING_POINT then
                price = buyItem[1].livingPointPrice
              elseif STORE_CURRENCY == CURRENCY_CONTRIBUTION_POINT then
                price = buyItem[1].contributionPointPrice
              end
            end
            totalCost = totalCost + price * buyItem[2]
          end
        end
        if X2Store:BuyStoreItemWithStack(goodIndex, stack, currencies) == false then
          window:UpdateCostDetail()
        end
        buyFrame.cartList:Init()
      end
    end
    self:SetHandler("OnClick", self.OnClick)
  end
  function submitButton:CHANGE_SELL_EVENT()
    local sellFrame = parent.tab.window[2]
    submitButton:SetText(locale.store.sellAll)
    function self:OnClick(arg)
      local items = {}
      local count = 0
      if arg == "LeftButton" then
        X2Store:ClearCursorOnStoreClose()
        for i = 1, #sellFrame.sellList do
          local item = sellFrame.sellList[i]
          if item.slotNumber ~= nil then
            count = count + 1
            items[count] = item.slotNumber
          end
        end
        X2Store:SellStoreItem(items, count, false)
        sellFrame:Init()
        InitLockToBagSlot()
      end
    end
    self:SetHandler("OnClick", self.OnClick)
  end
  function submitButton:CHANGE_REBUY_EVENT()
    local rebuyFrame = parent.tab.window[STORE_MODE.REBUY]
    submitButton:SetText(locale.store.reBuyList)
    function self:OnClick(arg)
      if arg == "LeftButton" then
        X2Store:ClearCursorOnStoreClose()
        WarningEmptyCart(STORE_MODE.REBUY)
        for i = 1, #rebuyFrame.cartList do
          local rebuyItem = rebuyFrame.cartBag[i]
          if rebuyItem[1] ~= nil then
            local bagIndex = rebuyItem[1].goodIndex
            X2Store:AddBuyBackItemList(bagIndex)
          end
        end
        X2Store:BuyBackItem()
        window:UpdateCostDetail()
        rebuyFrame.cartList:Init()
      end
    end
    self:SetHandler("OnClick", self.OnClick)
  end
  return window
end
