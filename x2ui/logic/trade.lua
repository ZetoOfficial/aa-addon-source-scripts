function PutupTradeItem(bagItemIdx, amount)
  local tradeWindow = GetTradeWindow()
  if tradeWindow ~= nil and tradeWindow:IsVisible() and X2Trade:IsTradeLocked() == false then
    if amount ~= nil then
      X2Trade:PutupTradeItem(bagItemIdx, amount)
    else
      X2Trade:PutupTradeItem(bagItemIdx, 0)
    end
    return true
  end
  return false
end
