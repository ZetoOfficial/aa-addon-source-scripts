local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local softYellowHexColor = F_COLOR.GetColor("soft_yellow", true)
local blueHexColor = F_COLOR.GetColor("blue", true)
local redHexColor = F_COLOR.GetColor("red", true)
function ShowHousingMainTainWindow(wantShow)
  if wantShow and housing.maintainWindow == nil then
    housing.maintainWindow = SetViewOfMaintainHousingFrame("housing.maintainWindow", "UIParent")
    housing.maintainWindow:Show(true)
    housing.maintainWindow:SetCloseOnEscape(true)
    housing.maintainWindow.id = X2House:GetHouseId()
  else
    if housing.maintainWindow ~= nil then
      housing.maintainWindow.id = nil
      housing.maintainWindow:Show(wantShow)
    end
    return
  end
  local OnHide = function(self)
    local furniture = self.furniture
    if self.isMyHouse and furniture ~= nil then
      local found = furniture:GetData("furnitureLock")
      local data = false
      if found ~= nil then
        data = found[W_MODULE.ATTRIBUTE.CHECKED]
      end
      X2House:SetHouseAllowRecover(not data)
    end
    housing.maintainWindow.taxInfo = nil
    housing.maintainWindow = nil
  end
  housing.maintainWindow:SetHandler("OnHide", OnHide)
end
function GetHouseTaxString(taxInfo)
  if taxInfo.taxString ~= nil then
    local str = string.format("%s", F_MONEY:GetTaxString(taxInfo.taxString, taxInfo.taxType))
    if not taxInfo.isHeavyTaxHouse then
      str = string.format("%s %s(%s)|r", str, blueHexColor, locale.housing.maintainWindow.heavyTaxExemption)
    end
    return str
  end
  return nil
end
function GetHousePaidString(taxInfo)
  if taxInfo.isAlreadyPaid ~= nil then
    local str = ""
    if taxInfo.isAlreadyPaid then
      if taxInfo.weeksPrepay == nil or taxInfo.weeksPrepay < 1 then
        str = string.format("%s[%s]|r", blueHexColor, locale.housing.payState.full)
      else
        str = string.format("%s[%s %s]|r", blueHexColor, GetUIText(COMMON_TEXT, "prepay_2"), F_TEXT.SetSlashFormat(taxInfo.weeksPrepay, MAX_PREPAID_WEEKS))
      end
    elseif taxInfo.weeksWithoutPay ~= nil and taxInfo.weeksWithoutPay == 1 then
      str = string.format("%s[%s]|r", redHexColor, locale.housing.payState.overdue)
    else
      str = string.format("%s[%s]|r", redHexColor, locale.housing.payState.unpaid)
    end
    return str
  end
  return nil
end
function GetHouseDueString(taxInfo)
  if taxInfo.dueTime ~= nil then
    local dueStr = locale.time.GetDateToDateFormat(taxInfo.dueTime)
    local dueDateName = ""
    local dueDate = ""
    if taxInfo.weeksWithoutPay ~= nil and taxInfo.weeksWithoutPay == 1 then
      dueDateName = locale.housing.demolishDate
      dueDate = string.format("%s%s%s|r", redHexColor, dueStr, locale.housing.untilTerm)
    else
      dueDateName = locale.housing.dueDateForPayment
      dueDate = string.format("%s%s", dueStr, locale.housing.untilTerm)
    end
    return dueDateName, dueDate
  end
  return nil, nil
end
function UpdateFurnitureCount()
  local curCnt, maxCnt, curRCnt, maxRCnt = X2House:GetHouseDecoCount()
  if curCnt == nil or housing.maintainWindow == nil or X2House:IsCastle() then
    return
  end
  local buildedFunitureInfo = housing.maintainWindow.buildedFunitureInfo
  buildedFunitureInfo:UpdateRow("buildedFunitures", {
    value = {
      string = F_TEXT.SetSlashFormat(curCnt, maxCnt)
    }
  })
  buildedFunitureInfo:UpdateRow("limitedFunitures", {
    value = {
      string = F_TEXT.SetSlashFormat(curRCnt, maxRCnt)
    }
  })
end
local UpdateSaleInfo = function(window)
  local saleHeaderTable = window.saleHeaderTable
  if saleHeaderTable == nil then
    return
  end
  local sellInfos = X2House:GetHouseSaleInfo()
  if sellInfos == nil or not sellInfos.onSale then
    saleHeaderTable:Activate(false)
    return
  end
  saleHeaderTable:UpdateRow("target", {
    value = {
      string = sellInfos.targetName == nil and GetUIText(COMMON_TEXT, "all") or sellInfos.targetName
    }
  })
  saleHeaderTable:UpdateRow("cost", {
    value = {
      [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
        local data = valueWidget:GetData()
        data[W_MODULE.ATTRIBUTE.VALUE] = sellInfos.price
        valueWidget:SetData(data)
      end
    }
  })
  saleHeaderTable:Activate(true)
end
local function UpdatePrepayButton(window)
  local prepay = window.prepay
  if prepay == nil then
    return
  end
  prepay:UpdateButton("prepay", {enable = false})
  local sellInfos = X2House:GetHouseSaleInfo()
  if sellInfos.onSale then
    prepay:UpdateButton("prepay", {
      tooltip = GetUIText(ERROR_MSG, "HOUSE_CANNOT_PREPAY_FOR_SALE")
    })
    return
  end
  if window.isMyHouse and window.taxInfo ~= nil and window.taxInfo.isAlreadyPaid ~= nil then
    if window.taxInfo.isAlreadyPaid then
      prepay:UpdateButton("prepay", {
        enable = window.taxInfo.weeksPrepay < MAX_PREPAID_WEEKS,
        tooltip = GetUIText(COMMON_TEXT, "prepay_btn_tooltip", softYellowHexColor, softYellowHexColor, tostring(window.taxInfo.weeksPrepay))
      })
    else
      prepay:UpdateButton("prepay", {
        tooltip = GetUIText(COMMON_TEXT, "unable_prepay_for_housing_unpaid_or_overdue")
      })
    end
  end
end
function UpdateHouseDefaultInfo()
  local window = housing.maintainWindow
  if window == nil then
    return
  end
  if window.isMyHouse ~= X2House:IsMyHouse() then
    window:Show(false)
    return
  end
  local houseType = X2House:GetHouseType()
  local houseTypeName = X2House:GetHousingModelName(houseType) or ""
  window:UpdateTitle(houseTypeName)
  local packInfo = X2House:GetHousingRebuildingPackInfo()
  local functionButtons = window.functionButtons
  if functionButtons then
    functionButtons:UpdateButton("changeName", {
      enable = not X2Player:GetFeatureSet().blockRename,
      visible = not X2Player:GetFeatureSet().blockRename
    })
    functionButtons:UpdateButton("rotate", {
      enable = X2House:IsHouseRotatable()
    })
    functionButtons:UpdateButton("ucc", {
      enable = X2House:CanUseHousingUcc()
    })
    functionButtons:UpdateButton("rebuilding", {
      enable = packInfo ~= nil
    })
    functionButtons:UpdateButton("packageDemolish", {
      enable = not X2House:IsCastle()
    })
    if X2House:IsCastle() then
      functionButtons:UpdateButton("demolish", {
        enable = not X2House:IsSiegePeriod() and not X2House:IsWarmUpPeriod()
      })
    end
  end
  local housingInfo = window.housingInfo
  housingInfo:UpdateRow("owner", {
    value = {
      string = X2House:GetHouseOwnerName() or ""
    }
  })
  housingInfo:UpdateRow("housingName", {
    value = {
      string = X2House:GetHouseName() or ""
    }
  })
  if not window.isMyHouse then
    local checkButtonTexts = locale.housing.permissions
    local housePermission, _ = X2House:GetHousePermission()
    local str = ""
    for i = 1, #checkButtonTexts do
      if checkButtonTexts[i].value == housePermission then
        str = checkButtonTexts[i].text
        if housePermission == HOUSE_ALLOW_EXPEDITION and X2House:IsCastle() then
          str = X2Locale:LocalizeUiText(CHARACTER_SUBTITLE_TEXT, "faction")
        end
      end
    end
    housingInfo:UpdateRow("permission", {
      value = {string = str}
    })
  end
  local taxInfo = window.taxInfoModule
  if taxInfo then
    taxInfo:UpdateRow("faction", {
      value = {
        string = X2House:GetHouseZoneName() or ""
      }
    })
  end
  UpdateFurnitureCount()
  UpdateSaleInfo(window)
  UpdatePrepayButton(window)
  if window.isMyHouse then
    local furniture = window.furniture
    if furniture then
      local found = furniture:GetButton("furnitureLock")
      if found ~= nil then
        found:SetChecked(not X2House:GetHouseAllowRecover())
      end
    end
  end
  if X2House:IsCastle() then
    if functionButtons then
      functionButtons:UpdateButton("sale", {enable = false})
    end
    local buyButtons = window.buyButtons
    if buyButtons then
      buyButtons:UpdateButton("buy", {enable = false})
    end
  end
  window:ApplyAutoHeightByStack()
  if window.taxInfo ~= nil then
    UpdateHouseTaxInfo()
  end
end
function UpdateHouseTaxInfo()
  local window = housing.maintainWindow
  if window == nil or window.taxInfo == nil then
    return
  end
  if window.isMyHouse ~= X2House:IsMyHouse() then
    window:Show(false)
    return
  end
  local taxInfo = window.taxInfoModule
  local functionButtons = window.functionButtons
  taxInfo:UpdateRow("territory", {
    value = {
      string = window.taxInfo.taxRate ~= nil and string.format("%s%%", tostring(window.taxInfo.taxRate)) or "-"
    }
  })
  taxInfo:UpdateRow("hostileNation", {
    value = {
      string = window.taxInfo.hostileTaxRate ~= nil and string.format("%d%%", window.taxInfo.hostileTaxRate) or "-"
    }
  })
  taxInfo:UpdateRow("monopolyTaxRate", {
    value = {
      string = window.taxInfo.monopolyTaxRate ~= nil and string.format("%d%%", window.taxInfo.monopolyTaxRate) or "-"
    }
  })
  if window.isMyHouse then
    if window.taxInfo.depositString ~= nil then
      if window.taxInfo.taxType == HOUSING_TAX_SEAL then
        local itemInfo = X2House:GetTaxItem()
        if itemInfo ~= nil then
          taxInfo:SetDataPartially(W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP, X2Locale:LocalizeUiText(COMMON_TEXT, "guide_icon_tooltip_housing_tax_info", itemInfo.name, itemInfo.name, tostring(X2House:CountTaxItemForTax(window.taxInfo.depositString, window.taxInfo.taxType))))
        end
      elseif window.taxInfo.taxType == HOUSING_TAX_CONTRIBUTION then
        taxInfo:SetDataPartially(W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP, X2Locale:LocalizeUiText(COMMON_TEXT, "guide_icon_tooltip_housing_tax_info_expedtion", tostring(X2House:CountTaxItemForTax(window.taxInfo.depositString, window.taxInfo.taxType))))
      end
    end
    local str = GetHouseTaxString(window.taxInfo)
    if str ~= nil then
      taxInfo:UpdateRow("paymentTax", {
        value = {string = str}
      })
    end
  end
  local paidStr = GetHousePaidString(window.taxInfo)
  if window.isMyHouse and paidStr ~= nil then
    taxInfo:UpdateRow("checkPayment", {
      value = {string = paidStr}
    })
  end
  UpdatePrepayButton(window)
  local dueDateName, dueDate = GetHouseDueString(window.taxInfo)
  if dueDateName ~= nil then
    taxInfo:UpdateRow("dueDate", {
      title = {string = dueDateName},
      value = {string = dueDate}
    })
  end
  local sellInfos = X2House:GetHouseSaleInfo()
  if functionButtons then
    functionButtons:UpdateButton("sale", {
      enable = sellInfos.canSell and window.taxInfo.weeksWithoutPay < 1 and not X2House:IsCastle()
    })
  end
  local buyButtons = window.buyButtons
  if buyButtons then
    buyButtons:UpdateButton("buy", {
      enable = sellInfos.canBuy and not X2House:IsCastle() and window.saleHeaderTable:Satisfy() == true
    })
  end
  if functionButtons then
    functionButtons:UpdateButton("demolish", {enable = true})
    functionButtons:UpdateButton("packageDemolish", {
      enable = X2House:CanPackageDemolish()
    })
    if not X2House:IsCastle() and window.taxInfo.weeksWithoutPay ~= nil and window.taxInfo.weeksWithoutPay > 0 then
      functionButtons:UpdateButton("demolish", {enable = false})
      functionButtons:UpdateButton("packageDemolish", {enable = false})
    end
  end
  UpdateSaleInfo(window)
  local packInfo = X2House:GetHousingRebuildingPackInfo()
  if functionButtons then
    functionButtons:UpdateButton("rotate", {
      enable = not sellInfos.onSale and X2House:IsHouseRotatable() and window.taxInfo.weeksWithoutPay ~= nil and window.taxInfo.weeksWithoutPay < 1
    })
    functionButtons:UpdateButton("ucc", {
      enable = not sellInfos.onSale and X2House:CanUseHousingUcc() and window.taxInfo.weeksWithoutPay ~= nil and window.taxInfo.weeksWithoutPay < 1
    })
    functionButtons:UpdateButton("rebuilding", {
      enable = not sellInfos.onSale and not X2House:IsSiegePeriod() and not X2House:IsWarmUpPeriod() and window.taxInfo.weeksWithoutPay ~= nil and window.taxInfo.weeksWithoutPay < 1 and packInfo ~= nil
    })
  end
  window:ApplyAutoHeightByStack()
end
