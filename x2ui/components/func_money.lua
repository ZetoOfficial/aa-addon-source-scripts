local featureSet = X2Player:GetFeatureSet()
F_MONEY = {}
F_MONEY.currency = {
  houseTax = X2House:GetCurrencyForTax(),
  auctionBid = X2Auction:GetCurrencyForBid(),
  auctionFee = X2Auction:GetCurrencyForFee(),
  houseSale = X2House:GetCurrencyForHouseSale(),
  abilityChange = X2Ability:GetCurrencyForAbilityChange(),
  skillsReset = X2Ability:GetCurrencyForSkillsReset(),
  siegeAuctionBid = X2Faction:GetSiegeAuctionBidCurrency(),
  heirSkillsReset = X2HeirSkill:GetCurrencyForHeirSkillsReset(),
  abilitySetChange = X2Ability:GetCurrencyForAbilitySetChange()
}
local currencyPipeString = {
  [CURRENCY_GOLD] = "|m%s;",
  [CURRENCY_GOLD_WITH_AA_POINT] = "|m%s;",
  [CURRENCY_AA_POINT] = "|p%s;",
  [CURRENCY_HONOR_POINT] = "|h%s;",
  [CURRENCY_LIVING_POINT] = "|l%s;",
  [CURRENCY_CONTRIBUTION_POINT] = "|w%s;"
}
function F_MONEY:GetCostStringByCurrency(currency, value)
  if type(value) == "number" then
    value = string.format("%.f", value)
  end
  return string.format(currencyPipeString[currency], value)
end
function F_MONEY:GetTaxString(taxStr, taxType)
  local count = tostring(X2House:CountTaxItemForTax(tostring(taxStr), tonumber(taxType)))
  return tonumber(taxType) == HOUSING_TAX_SEAL and string.format("|x%s;", count) or string.format("|w%s;", count)
end
local ByteToNumber = function(ch)
  return ch - 48
end
function F_MONEY:RemoveHeadZero(strNum)
  local limit = string.len(strNum)
  local byte, char
  local startIndex = 1
  local strFinalNum = ""
  for i = 1, limit do
    byte = string.byte(strNum, i)
    if ByteToNumber(byte) ~= 0 then
      startIndex = i
      break
    end
  end
  for i = startIndex, limit do
    byte = string.byte(strNum, i)
    strFinalNum = string.format("%s%s", strFinalNum, string.char(byte))
  end
  return strFinalNum
end
local layoutSet = GetLayoutSetComponents()
function F_MONEY:GetPriceTextColorKey(priceType, itemType)
  if priceType == PRICE_TYPE_AA_CASH then
    return layoutSet.aaCashColor
  elseif priceType == PRICE_TYPE_AA_POINT then
    return "default"
  elseif priceType == PRICE_TYPE_BM_MILEAGE then
    return "deep_orange"
  elseif priceType == PRICE_TYPE_GOLD then
    return "default"
  elseif priceType == PRICE_TYPE_ITEM then
    if itemType == ISMI_DELPI then
      return "money_item_delpi"
    elseif itemType == ISMI_STAR then
      return "money_item_star"
    elseif itemType == ISMI_KEY then
      return "money_item_key"
    elseif itemType == ISMI_NETCAFE then
      return "money_item_netcafe"
    elseif itemType == ISMI_LORDCOIN then
      return "deep_orange"
    elseif itemType == ISMI_PALOS then
      return "login_stage_blue"
    elseif itemType == ISMI_GARNET or itemType == ISMI_SEASON_GARNET then
      return "red"
    elseif itemType == ISMI_LUCKYCOIN then
      return "money_item_key"
    end
  elseif priceType == PRICE_TYPE_AA_BONUS_CASH then
    return "rose_pink"
  elseif priceType == PRICE_TYPE_AA_CASH_AND_BONUS_CASH then
    return layoutSet.aaCashColor
  end
  return "blue"
end
local GetPriceText = function(priceType, itemType, amount)
  if type(amount) == "number" then
    amount = tostring(amount)
  end
  if priceType == PRICE_TYPE_AA_CASH then
    return string.format("|j%s;", amount)
  elseif priceType == PRICE_TYPE_AA_POINT then
    return string.format("|p%s;", amount)
  elseif priceType == PRICE_TYPE_BM_MILEAGE then
    return string.format("|bm%s;", amount)
  elseif priceType == PRICE_TYPE_GOLD then
    return string.format("|m%s;", amount)
  elseif priceType == PRICE_TYPE_ITEM then
    if itemType == ISMI_DELPI then
      return string.format("|se%s;", amount)
    elseif itemType == ISMI_STAR then
      return string.format("|ss%s;", amount)
    elseif itemType == ISMI_KEY then
      return string.format("|sy%s;", amount)
    elseif itemType == ISMI_NETCAFE then
      return string.format("|sf%s;", amount)
    elseif itemType == ISMI_LORDCOIN then
      return string.format("|sl%s;", amount)
    elseif itemType == ISMI_ARCHE_PASS_COIN then
      return string.format("|sa%s;", amount)
    elseif itemType == ISMI_PALOS then
      return string.format("|sp%s;", amount)
    elseif itemType == ISMI_GARNET or itemType == ISMI_SEASON_GARNET then
      return string.format("|sg%s;", amount)
    elseif itemType == ISMI_LUCKYCOIN then
      return string.format("|sc%s;", amount)
    else
      return string.format("%s;", amount)
    end
  elseif priceType == PRICE_TYPE_AA_BONUS_CASH then
    return string.format("|zi%s;", amount)
  elseif priceType == PRICE_TYPE_AA_CASH_AND_BONUS_CASH then
    return string.format("|zl%s;", amount)
  elseif priceType == PRICE_TYPE_REAL_MONEY then
    return locale.premium.real_money(string.format("|,%s;", amount))
  else
    return string.format("|m%s;", amount)
  end
end
function F_MONEY:SettingPriceText(priceText, priceType, colorKey, itemType)
  local strColor
  if colorKey ~= nil then
    strColor = F_COLOR.GetColor(colorKey, true)
  else
    strColor = F_COLOR.GetColor(F_MONEY:GetPriceTextColorKey(priceType, itemType), true)
  end
  return string.format("%s%s", strColor, GetPriceText(priceType, itemType, priceText))
end
function F_MONEY:IsPrintableCostFormat(itemType)
  return itemType == ISMI_DELPI or itemType == ISMI_STAR or itemType == ISMI_KEY or itemType == ISMI_NETCAFE or itemType == ISMI_LORDCOIN or itemType == ISMI_ARCHE_PASS_COIN or itemType == ISMI_PALOS or itemType == ISMI_GARNET or itemType == ISMI_SEASON_GARNET
end
function F_MONEY:SetMoneyTooltip(goldWidget, aapointWidget)
  if featureSet.aaPoint then
    local OnEnterGold = function(self)
      SetTooltip(locale.moneyTooltip.money, self)
    end
    local OnEnterAAPoint = function(self)
      SetTooltip(locale.moneyTooltip.aapoint, self)
    end
    if goldWidget ~= nil then
      goldWidget:SetHandler("OnEnter", OnEnterGold)
    end
    if aapointWidget ~= nil then
      aapointWidget:SetHandler("OnEnter", OnEnterAAPoint)
    end
  end
end
