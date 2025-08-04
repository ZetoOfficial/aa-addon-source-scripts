housing = {}
housing.eventListener = UIParent:CreateWidget("emptywidget", "housing.eventListener", "UIParent")
housing.eventListener:Show(false)
housing.materialWindow = nil
housing.maintainWindow = nil
housing.buildWindow = nil
housing.rebuilingWnd = nil
housing.uccRegisterWindow = nil
HOUSING_UCC_TAB = {APPLY_UCC = 1, REVERT_UCC = 2}
HOUSING_UCC_POSITION = {
  [HOUSING_UCC_POS_WALL] = {
    text = GetUIText(HOUSING_TEXT, "housing_ucc_wall")
  },
  [HOUSING_UCC_POS_FLOOR] = {
    text = GetUIText(HOUSING_TEXT, "housing_ucc_floor")
  },
  [HOUSING_UCC_POS_TOP] = {
    text = GetUIText(HOUSING_TEXT, "housing_ucc_top")
  },
  [HOUSING_UCC_POS_WALL_OUTDOOR] = {
    text = GetUIText(HOUSING_TEXT, "housing_ucc_outdoor")
  },
  [HOUSING_UCC_POS_ROOF] = {
    text = GetUIText(HOUSING_TEXT, "housing_ucc_roof")
  }
}
local housingInteractionEvents = {
  HOUSE_INTERACTION_START = function(structureType, viewType)
    if structureType == "housing" then
      if X2House:IsHouseUnderConstruction() then
        ShowCommonMaterialWindow(true, true)
        if X2House:IsCastle() == true and housing.materialWindow then
          housing.materialWindow:UpdateInfoForHousing()
        end
      else
        ShowHousingMainTainWindow(true)
        if housing.uccRegisterWindow ~= nil and housing.uccRegisterWindow:IsVisible() then
          housing.uccRegisterWindow:Show(not housing.uccRegisterWindow:IsVisible())
        end
        housing.maintainWindow.taxInfo = nil
        UpdateHouseDefaultInfo()
      end
    else
      ShowCommonMaterialWindow(true, false)
      if housing.materialWindow then
        housing.materialWindow:UpdateInfoForShipyard()
      end
    end
  end,
  HOUSE_INTERACTION_END = function()
    ShowHousingMainTainWindow(false)
    ShowCommonMaterialWindow(false)
    if housing.uccRegisterWindow ~= nil and housing.uccRegisterWindow:IsVisible() then
      housing.uccRegisterWindow:Show(not housing.uccRegisterWindow:IsVisible())
    end
  end,
  HOUSE_TAX_INFO = function(dominionTaxRate, hostileTaxRate, taxString, dueTime, prepayTime, weeksWithoutPay, weeksPrepay, isAlreadyPaid, isHeavyTaxHouse, monopolyTaxRate, depositString, taxType, id)
    if X2House:IsHouseUnderConstruction() == false then
      if housing.maintainWindow ~= nil and housing.maintainWindow.id == id then
        housing.maintainWindow.taxInfo = {}
        housing.maintainWindow.taxInfo.taxRate = dominionTaxRate
        housing.maintainWindow.taxInfo.hostileTaxRate = hostileTaxRate
        housing.maintainWindow.taxInfo.taxString = taxString
        housing.maintainWindow.taxInfo.dueTime = dueTime
        housing.maintainWindow.taxInfo.prepayTime = prepayTime
        housing.maintainWindow.taxInfo.weeksWithoutPay = weeksWithoutPay
        housing.maintainWindow.taxInfo.weeksPrepay = weeksPrepay
        housing.maintainWindow.taxInfo.isAlreadyPaid = isAlreadyPaid
        housing.maintainWindow.taxInfo.isHeavyTaxHouse = isHeavyTaxHouse
        housing.maintainWindow.taxInfo.depositString = depositString
        housing.maintainWindow.taxInfo.taxType = taxType
        housing.maintainWindow.taxInfo.monopolyTaxRate = monopolyTaxRate
        UpdateHouseTaxInfo()
      end
    elseif housing.materialWindow ~= nil and housing.materialWindow.id == id then
      housing.materialWindow:UpdateInfoForHousing(taxString, dueTime, weeksWithoutPay, isAlreadyPaid, depositString, taxType)
    end
  end,
  UNIT_NAME_CHANGED = function()
    if housing.maintainWindow then
      if housing.maintainWindow ~= nil then
        UpdateHouseDefaultInfo()
      end
      X2Chat:DispatchChatMessage(CMF_SYSTEM, locale.housing.msg_house_change_name)
    end
  end,
  HOUSE_STEP_INFO_UPDATED = function(structureType)
    if housing.materialWindow ~= nil then
      housing.materialWindow:UpdateStepInfo(structureType)
    end
  end,
  HOUSE_BUILD_INFO = function(hType, bTax, hTax, heavyTaxHouseCount, normalTaxHouseCount, isHeavyTaxHouse, hostileTaxRate, monopolyTaxRate, depositString, taxType, completion)
    ShowHousingBuildWindowDlg(hType, bTax, hTax, heavyTaxHouseCount, normalTaxHouseCount, isHeavyTaxHouse, hostileTaxRate, monopolyTaxRate, depositString, taxType, completion)
  end,
  CHANGE_ACTABILITY_DECO_NUM = function()
    if housing.maintainWindow == nil then
      return
    end
  end,
  HOUSE_DECO_UPDATED = function()
    if housing.maintainWindow == nil then
      return
    end
    if not housing.maintainWindow:IsVisible() then
      return
    end
    UpdateFurnitureCount()
  end,
  HOUSE_PERMISSION_UPDATED = function()
    if housing.maintainWindow == nil then
      return
    end
    if not housing.maintainWindow:IsVisible() then
      return
    end
    if X2House:IsMyHouse() then
      return
    end
    UpdateHouseDefaultInfo()
  end,
  HOUSE_SET_SELL_SUCCESS = function()
    if housing.maintainWindow == nil then
      return
    end
    if not housing.maintainWindow:IsVisible() then
      return
    end
    if housing.maintainWindow.sellRegisterWindow == nil then
      return
    end
    if not housing.maintainWindow.sellRegisterWindow:IsVisible() then
      return
    end
    housing.maintainWindow.sellRegisterWindow:Show(false)
  end,
  HOUSE_CANCEL_SELL_SUCCESS = function()
    if housing.maintainWindow == nil then
      return
    end
    if not housing.maintainWindow:IsVisible() then
      return
    end
    if housing.maintainWindow.sellRegisterWindow == nil then
      return
    end
    if not housing.maintainWindow.sellRegisterWindow:IsVisible() then
      return
    end
    housing.maintainWindow.sellRegisterWindow:Show(false)
  end,
  HOUSE_SET_SELL_FAIL = function()
    if housing.maintainWindow == nil then
      return
    end
    if not housing.maintainWindow:IsVisible() then
      return
    end
    if housing.maintainWindow.sellRegisterWindow == nil then
      return
    end
    if not housing.maintainWindow.sellRegisterWindow:IsVisible() then
      return
    end
    if housing.maintainWindow.sellRegisterWindow.nameEditbox:IsEnabled() then
      housing.maintainWindow.sellRegisterWindow.nameEditbox:SetText("")
    end
  end,
  HOUSE_BUY_SUCCESS = function()
    if housing.maintainWindow == nil then
      return
    end
    if not housing.maintainWindow:IsVisible() then
      return
    end
    UpdateHouseDefaultInfo()
  end,
  HOUSE_SALE_SUCCESS = function(houseName)
    if housing.maintainWindow == nil then
      return
    end
    if not housing.maintainWindow:IsVisible() then
      return
    end
    if housing.maintainWindow.sellRegisterWindow == nil then
      return
    end
    if not housing.maintainWindow.sellRegisterWindow:IsVisible() then
      return
    end
    housing.maintainWindow.sellRegisterWindow:Show(false)
  end,
  HOUSE_INFO_UPDATED = function()
    if housing.maintainWindow == nil then
      return
    end
    if not housing.maintainWindow:IsVisible() then
      return
    end
    UpdateHouseDefaultInfo()
  end,
  DOMINION_SIEGE_PERIOD_CHANGED = function()
    if not X2House:IsMyHouse() or not X2House:IsCastle() then
      return
    end
    if housing.materialWindow and housing.materialWindow:IsVisible() then
      housing.materialWindow:UpdateInfoForHousing()
    end
    if housing.maintainWindow and housing.maintainWindow:IsVisible() then
      UpdateHouseDefaultInfo()
    end
  end,
  HOUSE_ROTATE_CONFIRM = function()
    local info, count, total = X2House:GetRequireItemInfoForRotate()
    if info == nil then
      return
    end
    local function DialogHandler(wnd)
      wnd:SetTitle(GetUIText(HOUSING_TEXT, "housing_rotate_title"))
      local data = {
        itemInfo = info,
        stack = {count, total}
      }
      wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, data))
      function wnd:OkProc()
        X2House:RotateHouse()
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
  end
}
housing.eventListener:SetHandler("OnEvent", function(this, event, ...)
  housingInteractionEvents[event](...)
end)
RegistUIEvent(housing.eventListener, housingInteractionEvents)
