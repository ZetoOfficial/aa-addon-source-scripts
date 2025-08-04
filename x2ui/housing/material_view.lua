local materialLocale = GetLayoutSetMaterial()
local function CreateCommonMaterialWindow(windowId, parent, isHousing)
  local window = CreateWindow(windowId, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450), 100)
  window:AddAnchor("TOP", parent, 0, 100)
  window:SetCloseOnEscape(true)
  window:EnableHidingIsRemove(true)
  window:SetTitle(GetCommonText("building"))
  local baseInfoData = {}
  if isHousing == false then
    baseInfoData = {
      title = GetCommonText("material_shipyard_info"),
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = materialLocale.commonMaterialInfoLeftPresetWidth,
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = ""
    }
  else
    baseInfoData = {
      title = GetCommonText("material_housing_info"),
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = materialLocale.commonMaterialInfoLeftPresetWidth
    }
  end
  local baseInfoModule = W_MODULE:Create("baseInfoModule", window, W_MODULE.TYPES.HEADER_TABLE_B, baseInfoData)
  window:RegisterStack(baseInfoModule)
  baseInfoModule:AddRow("desc", {
    title = {
      string = GetUIText(TOOLTIP_TEXT, "owner")
    },
    value = {string = ""}
  })
  local taxInfoModule
  if isHousing ~= false then
    taxInfoModule = W_MODULE:Create("taxInfoModule", window, W_MODULE.TYPES.HEADER_TABLE_C, {
      title = GetCommonText("tax_info"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = ""
    })
    window:RegisterStack(taxInfoModule)
    taxInfoModule:AddRow("faction", {
      [W_MODULE.ATTRIBUTE.TITLE] = {
        string = locale.housing.faction
      },
      [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
    })
    taxInfoModule:AddRow("lineRow", {
      [W_MODULE.ATTRIBUTE.LINE_ROW] = true
    })
    taxInfoModule:AddRow("taxPayment", {
      [W_MODULE.ATTRIBUTE.TITLE] = {
        string = locale.housing.paymentTax
      },
      [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
    })
    taxInfoModule:AddRow("checkPayment", {
      [W_MODULE.ATTRIBUTE.TITLE] = {
        string = locale.housing.checkPayment
      },
      [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
    })
    taxInfoModule:AddRow("dueDatePayment", {
      [W_MODULE.ATTRIBUTE.TITLE] = {
        string = locale.housing.dueDateForPayment
      },
      [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
    })
  end
  local progressStepModule = W_MODULE:Create("progressStepModule", window, W_MODULE.TYPES.TITLE_BOX, {
    title = locale.housing.constructionWindow.progressStep
  })
  progressStepModule.steps = nil
  progressStepModule.materialIcon = nil
  window:RegisterStack(progressStepModule)
  local protectPeriodModule
  if isHousing == false then
    local msec = X2House:GetShipyardProtectionPeriod()
    if msec == 0 then
      protectPeriodModule = W_MODULE:Create("protectTime", window, W_MODULE.TYPES.TEXTBOX, {
        [W_MODULE.ATTRIBUTE.TEXT] = locale.housing.informationWindow.demolishDuration
      })
    else
      protectPeriodModule = W_MODULE:Create("protectTime", window, W_MODULE.TYPES.TEXTBOX, {
        type = "period",
        [W_MODULE.ATTRIBUTE.TEXT] = F_TEXT.SetColonFormat(locale.housing.informationWindow.invicibleDuration, FormatTime(msec))
      })
    end
    window:RegisterStack(protectPeriodModule)
  end
  local warningModule = W_MODULE:Create("warning", window, W_MODULE.TYPES.TEXTBOX, {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = isHousing == false and GetCommonText("warning_material_shipyard") or locale.housing.incompleted_warning
  })
  window:RegisterStack(warningModule, protectPeriodModule == nil and 0 or 5)
  local saleHeaderTable = W_MODULE:Create("saleHeaderTable", window, W_MODULE.TYPES.HEADER_TABLE_B, {
    title = GetUIText(COMMON_TEXT, "housing_sale_info"),
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
  })
  saleHeaderTable:AddRow("target", {
    title = {
      string = GetUIText(CHAT_FILTERING, "chat_combat_group2_target")
    }
  })
  saleHeaderTable:AddRow("cost", {
    title = {
      string = GetUIText(COMMON_TEXT, "amount_of_money")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local value = W_MODULE:Create(valueWidgetName, rowFrame, W_MODULE.TYPES.VALUE_BOX, {
          [W_MODULE.ATTRIBUTE.TYPE] = "cost",
          [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.houseSale,
          [W_MODULE.ATTRIBUTE.VALUE] = 0
        }, {
          [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false,
          [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
          [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT
        })
        value:SetExtent(valueMaxWidth, rowFrame:GetHeight())
        function saleHeaderTable:Satisfy()
          if window.isMyHouse then
            return true
          else
            return value:Satisfy()
          end
        end
        return value
      end
    }
  })
  window:RegisterStack(saleHeaderTable)
  saleHeaderTable:Activate(false)
  local buttonSetModule = W_MODULE:Create("buttonSetModule", window, W_MODULE.TYPES.BUTTON_SET)
  window:RegisterStack(buttonSetModule)
  if X2House:IsMyHouse() == true then
    buttonSetModule:AddButton("demolishButton", {
      [W_MODULE.ATTRIBUTE.TEXT] = "",
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
      skin = "housing_remove",
      tooltip = function(self)
        if self:IsEnabled() then
          SetTooltip(GetUIText(HOUSING_TEXT, "destroy"), self)
          return
        end
        if X2House:IsCastle() then
          SetTooltip(GetUIText(ERROR_MSG, "NO_PERM"), self)
        else
          SetTooltip(GetUIText(HOUSING_TEXT, "undemolishable_house_overdue"), self)
        end
      end,
      clickFunc = function()
        local function DialogHandler(dlg)
          dlg:SetTitle(locale.housing.demolish.title)
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "demolish_description")
          }
          dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
          local data = {
            titleInfo = {type = "caution"},
            [W_MODULE.ATTRIBUTE.TEXT] = X2House:IsExpeditionHouse() and X2Locale:LocalizeUiText(HOUSING_TEXT, "demolish_caution_description_expedition") or X2Locale:LocalizeUiText(HOUSING_TEXT, "demolish_caution_description")
          }
          dlg:RegisterStack(W_MODULE:Create("titleBox", dlg, W_MODULE.TYPES.SCROLL_TITLE_BOX, data))
          function dlg:OkProc()
            window:Show(false)
            X2House:Demolish(false, 0)
          end
        end
        X2DialogManager:RequestDialog(DialogHandler, window:GetId())
      end
    })
    buttonSetModule:AddButton("sale", {
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
      skin = BUTTON_BASIC.HOUSING_SALE,
      tooltip = function(self)
        local sellInfos = X2House:GetHouseSaleInfo()
        local registeredSell = sellInfos ~= nil and sellInfos.onSale
        if self:IsEnabled() then
          local tip = GetUIText(HOUSING_TEXT, "sell_register")
          if registeredSell then
            tip = GetUIText(HOUSING_TEXT, "sell_cancel")
          end
          SetTooltip(tip, self)
          return
        end
        if not sellInfos.canSell then
          SetTooltip(GetUIText(HOUSING_TEXT, "unsaleable_house"), self)
        else
          SetTooltip(GetUIText(HOUSING_TEXT, "unsaleable_house_overdue"), self)
        end
      end,
      clickFunc = function(self)
        local sellInfos = X2House:GetHouseSaleInfo()
        local registeredSell = sellInfos ~= nil and sellInfos.onSale
        if registeredSell then
          ShowCancelHousingSaleRegistrationDialog(window, sellInfos)
        else
          ShowRegisterHousingSaleDialog(window, sellInfos)
        end
      end
    })
  else
    buttonSetModule:AddButton("buy", {
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "buy"),
      clickFunc = function(self)
        local DialogHandler = function(wnd, infoTable)
          local houseType = X2House:GetHouseType()
          local houseTypeName = X2House:GetHousingModelName(houseType) or ""
          wnd:SetTitle(X2Locale:LocalizeUiText(HOUSING_TEXT, "buy_house"))
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(HOUSING_TEXT, "buy_house_content", X2House:GetHouseOwnerName(), houseTypeName)
          }
          wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
          local sellInfos = X2House:GetHouseSaleInfo()
          local data = {
            [W_MODULE.ATTRIBUTE.TYPE] = "cost",
            [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.houseSale,
            [W_MODULE.ATTRIBUTE.VALUE] = sellInfos.price
          }
          wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
          function wnd:OkProc()
            X2House:BuyHouse()
          end
        end
        X2DialogManager:RequestDialog(DialogHandler, window:GetId())
      end
    })
  end
  buttonSetModule:AddButton("okButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      if window:IsVisible() then
        window:Show(false)
      end
    end
  })
  local GetProgressStepInfo = function(isHousing)
    local totalActions, remainActions
    if isHousing == true then
      remainActions = X2House:GetHouseRemainProgress()
      totalActions = X2House:GetHouseBaseProgress()
    else
      remainActions = X2House:GetShipyardRemainProgress()
      totalActions = X2House:GetShipyardBaseProgress()
    end
    return totalActions, remainActions
  end
  local function UpdateProgressStepText(presentStep, AllStep, leftStep)
    if progressStepModule ~= nil then
      progressStepModule:SetData({
        title = string.format("%s (%s)", locale.housing.constructionWindow.progressStep, F_TEXT.SetSlashFormat(presentStep, AllStep))
      })
    end
  end
  local function UpdateIconStepLabel(nowActions, constructionStep)
    if progressStepModule == nil or progressStepModule.materialIcon == nil then
      return
    end
    for i = 1, #constructionStep do
      local itemInfo = constructionStep[i]
      local stepItemIcon = progressStepModule.materialIcon[itemInfo.step]
      local firstNum = nowActions
      local secondNum = itemInfo.needActions
      if firstNum > secondNum then
        firstNum = secondNum
      end
      if stepItemIcon and stepItemIcon.stepLabel then
        stepItemIcon.stepLabel:SetText(F_TEXT.SetSlashFormat(firstNum, secondNum))
      end
      nowActions = nowActions - secondNum
      if nowActions < 0 then
        nowActions = 0
      end
    end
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
  function window:UpdateInfoForHousing(taxString, remainTable, defaultCount, payment, depositString, taxType)
    self:SetTitle(GetCommonText("building"))
    if baseInfoModule then
      baseInfoModule:UpdateRow("desc", {
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = X2House:GetHouseOwnerName()
        }
      })
    end
    if taxInfoModule then
      local strTitle = ""
      local strValue = ""
      if depositString ~= nil then
        local itemInfo = X2House:GetTaxItem()
        taxInfoModule:SetData({
          title = GetCommonText("tax_info"),
          [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = X2Locale:LocalizeUiText(COMMON_TEXT, "guide_icon_tooltip_housing_tax_info", itemInfo.name, itemInfo.name, tostring(X2House:CountTaxItemForTax(depositString, taxType)))
        })
      end
      taxInfoModule:UpdateRow("faction", {
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = X2House:GetHouseZoneName()
        }
      })
      if not X2House:IsCastle() and taxString ~= nil then
        strValue = F_MONEY:GetTaxString(taxString, taxType)
      else
        strValue = ""
      end
      taxInfoModule:UpdateRow("taxPayment", {
        [W_MODULE.ATTRIBUTE.VALUE] = {string = strValue}
      })
      strValue = ""
      if payment == true then
        strValue = string.format("%s[%s]", F_COLOR.GetColor("blue", true), locale.housing.payState.full)
      elseif payment == false then
        if defaultCount ~= nil and defaultCount > 0 then
          strValue = string.format("%s[%s]", F_COLOR.GetColor("red", true), locale.housing.payState.overdue)
        else
          strValue = string.format("%s[%s]", F_COLOR.GetColor("red", true), locale.housing.payState.unpaid)
        end
      end
      taxInfoModule:UpdateRow("checkPayment", {
        [W_MODULE.ATTRIBUTE.VALUE] = {string = strValue}
      })
      strTitle = locale.housing.dueDateForPayment
      strValue = ""
      if remainTable ~= nil then
        local dueStr = locale.time.GetDateToDateFormat(remainTable)
        if defaultCount ~= nil and defaultCount > 0 then
          strTitle = locale.housing.demolishDate
          strValue = string.format("%s%s%s", F_COLOR.GetColor("red", true), dueStr, locale.housing.untilTerm)
        else
          strValue = string.format("%s%s", dueStr, locale.housing.untilTerm)
        end
      end
      taxInfoModule:UpdateRow("dueDatePayment", {
        [W_MODULE.ATTRIBUTE.TITLE] = {string = strTitle},
        [W_MODULE.ATTRIBUTE.VALUE] = {string = strValue}
      })
    end
    if progressStepModule then
      CreateStepItemIconFrame(progressStepModule, X2House:GetHouseConstructionStepInfo())
      local totalActions, remainActions = GetProgressStepInfo(true)
      UpdateProgressStepText(totalActions - remainActions, totalActions, remainActions)
      UpdateIconStepLabel(totalActions - remainActions, X2House:GetHouseConstructionStepInfo())
    end
    if demolishButton then
      demolishButton:Show(X2House:IsMyHouse())
      if defaultCount ~= nil and defaultCount > 0 then
        demolishButton:Enable(false)
      elseif X2House:IsCastle() then
        if X2House:IsSiegePeriod() or X2House:IsWarmUpPeriod() then
          demolishButton:Enable(false)
        else
          demolishButton:Enable(true)
        end
      end
    end
    UpdateSaleInfo(window)
    local sellInfos = X2House:GetHouseSaleInfo()
    local curHousingItemType = X2House:GetCurrentHousingItemType()
    if buttonSetModule then
      if X2House:IsMyHouse() == true then
        buttonSetModule:UpdateButton("sale", {
          enable = sellInfos.canSell and not X2House:IsCastle() and curHousingItemType == DEMOLISH_EMPTY_ITEM_TYPE
        })
      else
        buttonSetModule:UpdateButton("buy", {
          enable = sellInfos.canBuy and not X2House:IsCastle() and window.saleHeaderTable:Satisfy() == true and curHousingItemType == DEMOLISH_EMPTY_ITEM_TYPE
        })
      end
    end
    if X2House:IsCastle() then
      if X2House:IsMyHouse() == true then
        buttonSetModule:UpdateButton("sale", {enable = false})
      else
        buttonSetModule:UpdateButton("buy", {enable = false})
      end
    end
    self:ApplyAutoHeightByStack()
    self:Show(true)
  end
  function window:UpdateInfoForShipyard()
    self:SetTitle(locale.housing.materialWindow.shipyard)
    if baseInfoModule then
      baseInfoModule:SetData({
        title = GetCommonText("material_shipyard_info"),
        [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = locale.housing.informationWindow.demolishDurationTooltip
      })
      baseInfoModule:UpdateRow("desc", {
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = X2House:GetShipyardOwnerName()
        }
      })
    end
    if progressStepModule then
      CreateStepItemIconFrame(progressStepModule, X2House:GetShipyardConstructionStepInfo())
      local totalActions, remainActions = GetProgressStepInfo(false)
      UpdateProgressStepText(totalActions - remainActions, totalActions, remainActions)
      UpdateIconStepLabel(totalActions - remainActions, X2House:GetShipyardConstructionStepInfo())
    end
    if protectPeriodModule then
      local msec = X2House:GetShipyardProtectionPeriod()
      if msec == 0 then
        protectPeriodModule:SetData({
          [W_MODULE.ATTRIBUTE.TEXT] = locale.housing.informationWindow.demolishDuration
        })
      else
        protectPeriodModule:SetData({
          type = "period",
          [W_MODULE.ATTRIBUTE.TEXT] = F_TEXT.SetColonFormat(locale.housing.informationWindow.invicibleDuration, FormatTime(msec))
        })
      end
    end
    self:ApplyAutoHeightByStack()
    self:Show(true)
  end
  function window:UpdateStepInfo(structureType)
    local nowActions, totalActions, remainActions, constructionStep
    if structureType == "housing" then
      totalActions, remainActions = GetProgressStepInfo(true)
      constructionStep = X2House:GetHouseConstructionStepInfo()
    else
      totalActions, remainActions = GetProgressStepInfo(false)
      constructionStep = X2House:GetShipyardConstructionStepInfo()
    end
    UpdateProgressStepText(totalActions - remainActions, totalActions, remainActions)
    UpdateIconStepLabel(totalActions - remainActions, constructionStep)
  end
  window:ApplyAutoHeightByStack()
  return window
end
function ShowCommonMaterialWindow(show, isHousing)
  if show == true and housing.materialWindow == nil then
    housing.materialWindow = CreateCommonMaterialWindow("housing.materialWindow", "UIParent", isHousing)
    housing.materialWindow:Show(false)
    housing.materialWindow:SetCloseOnEscape(true)
    housing.materialWindow.id = X2House:GetHouseId()
  else
    if housing.materialWindow ~= nil then
      housing.materialWindow.id = nil
      housing.materialWindow:Show(false)
    end
    return
  end
  function housing.materialWindow:OnHide()
    housing.materialWindow = nil
  end
  housing.materialWindow:SetHandler("OnHide", housing.materialWindow.OnHide)
end
