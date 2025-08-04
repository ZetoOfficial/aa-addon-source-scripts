function ShowHousingBuildWindowDlg(hType, bTax, hTax, heavyTaxHouseCount, normalTaxHouseCount, isHeavyTaxHouse, hostileTaxRate, monopolyTaxRate, depositString, taxType, completion)
  if hType == nil then
    return
  end
  local function DialogHandler(dialog)
    dialog:UseExpandWidth()
    dialog:SetWindowModal(false)
    dialog:SetTitle(locale.housing.buildWindow.title)
    local buildNotice = W_MODULE:Create("buildNotice", dialog, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "build_buildInfo", X2House:GetHousingModelName(hType))
    })
    dialog:RegisterStack(buildNotice)
    local guideStr = ""
    if depositString ~= nil and taxType == HOUSING_TAX_SEAL then
      local itemInfo = X2House:GetTaxItem()
      guideStr = X2Locale:LocalizeUiText(COMMON_TEXT, "guide_icon_tooltip_housing_tax_info", itemInfo.name, itemInfo.name, tostring(X2House:CountTaxItemForTax(depositString, taxType)))
    end
    local taxInfo = W_MODULE:Create("taxInfo", dialog, W_MODULE.TYPES.HEADER_TABLE_C, {
      title = GetCommonText("tax_info"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = guideStr
    })
    dialog:RegisterStack(taxInfo)
    if depositString ~= nil then
      taxInfo:AddRow("depositTax", {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("deposit")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = F_MONEY:GetTaxString(depositString, taxType)
        }
      })
    end
    taxInfo:AddRow("baseTax", {
      [W_MODULE.ATTRIBUTE.TITLE] = {
        string = GetCommonText("base_tax")
      },
      [W_MODULE.ATTRIBUTE.VALUE] = {
        string = F_MONEY:GetTaxString(bTax, taxType)
      }
    })
    if isHeavyTaxHouse == true then
      taxInfo:AddRow("heavyTax", {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("housing_possession_count")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = tostring(heavyTaxHouseCount)
        }
      })
    end
    if hostileTaxRate > 0 then
      taxInfo:AddRow("factionTax", {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("housing_hostile_faction_tax")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = string.format("%d%%", hostileTaxRate)
        }
      })
    end
    if monopolyTaxRate > 0 then
      taxInfo:AddRow("monopolyTax", {
        [W_MODULE.ATTRIBUTE.TITLE] = {
          string = GetCommonText("monopoly_tax_rate")
        },
        [W_MODULE.ATTRIBUTE.VALUE] = {
          string = string.format("%d%%", monopolyTaxRate)
        }
      })
    end
    taxInfo:AddRow("lineRow", {
      [W_MODULE.ATTRIBUTE.LINE_ROW] = true
    })
    local totalTaxText = F_MONEY:GetTaxString(hTax, taxType)
    if isHeavyTaxHouse == false then
      totalTaxText = string.format("%s %s(%s)", totalTaxText, F_COLOR.GetColor("blue", true), locale.housing.maintainWindow.heavyTaxExemption)
    end
    taxInfo:AddRow("totalTax", {
      [W_MODULE.ATTRIBUTE.TITLE] = {
        string = locale.housing.buildWindow.heavyTax
      },
      [W_MODULE.ATTRIBUTE.VALUE] = {string = totalTaxText}
    })
    local constructionStep = X2House:GetHousingModelConstructionInfo(hType)
    if #constructionStep ~= 0 and not completion then
      local buildStep = W_MODULE:Create("buildStep", dialog, W_MODULE.TYPES.TITLE_BOX, {
        title = locale.housing.buildWindow.materialLabel
      })
      dialog:RegisterStack(buildStep)
      CreateStepItemIconFrame(buildStep, constructionStep)
    end
    if taxType == HOUSING_TAX_SEAL then
      local curCnt = X2House:CountTaxItemInBag()
      local needCnt = X2House:CountTaxItemForTax(tostring(hTax), taxType)
      local itemIcon = W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, {
        itemInfo = X2House:GetTaxItem(),
        stack = {curCnt, needCnt}
      })
      dialog:RegisterStack(itemIcon)
    end
    local warning = W_MODULE:Create("warning", dialog, W_MODULE.TYPES.TEXTBOX, {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = locale.housing.buildWindow.taxPaymentDesc
    })
    dialog:RegisterStack(warning)
    function dialog:OkProc()
      X2House:NextStepFromBuildCheck()
    end
    function dialog:CancelProc()
      X2House:PrevStepFromBuildCheck()
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
