local poppedUp = false
function ShowRegisterHousingSaleDialog(parent, sellInfos)
  if poppedUp then
    return
  end
  poppedUp = true
  local function DialogHandler(dialog)
    local function OnEndFadeOut()
      poppedUp = false
    end
    dialog:SetHandler("OnEndFadeOut", OnEndFadeOut)
    dialog:RemoveAllAnchors()
    dialog:AddAnchor("TOPLEFT", parent, "TOPRIGHT", 0)
    dialog:SetTitle(GetUIText(HOUSING_TEXT, "sell_register"))
    dialog:SetWindowModal(false)
    local registeredSell = sellInfos ~= nil and sellInfos.onSale
    local tradeTax = X2House:GetHouseSaleTaxInfo()
    local titleboxData = {
      title = GetUIText(COMMON_TEXT, "set_amount")
    }
    local valueboxData = {}
    if tradeTax > 0 then
      valueboxData[W_MODULE.ATTRIBUTE.TYPE] = "housing_trade_tax"
      valueboxData[W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.houseSale
      valueboxData[W_MODULE.ATTRIBUTE.VALUE] = 0
      titleboxData[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "housing_sale_cost_tip", tostring(tradeTax))
    end
    local setMoneyTitleBox = W_MODULE:Create("setMoneyTitleBox", dialog, W_MODULE.TYPES.TITLE_BOX, titleboxData)
    dialog:RegisterStack(setMoneyTitleBox)
    local moneyEditsWindow
    if F_MONEY.currency.houseSale == CURRENCY_AA_POINT then
      moneyEditsWindow = W_MONEY.CreateAAPointEditsWindow("moneyEditsWindow", setMoneyTitleBox)
    else
      moneyEditsWindow = W_MONEY.CreateMoneyEditsWindow("moneyEditsWindow", setMoneyTitleBox)
    end
    moneyEditsWindow.goldEdit:SetWidth(170)
    setMoneyTitleBox:AddBody(moneyEditsWindow)
    local valueBox
    if tradeTax > 0 then
      valueBox = setMoneyTitleBox:AddModule("valueBox", W_MODULE.TYPES.VALUE_BOX, valueboxData, {
        [W_MODULE.ATTRIBUTE.USE_ENOUGH] = false
      })
    end
    function setMoneyTitleBox:Satisfy()
      return moneyEditsWindow.GetAmountStr() ~= "0"
    end
    local targetTitleBox = W_MODULE:Create("targetTitleBox", dialog, W_MODULE.TYPES.TITLE_BOX, {
      title = GetUIText(COMMON_TEXT, "set_target_and_register"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(HOUSING_TEXT, "guidereghouse")
    })
    dialog:RegisterStack(targetTitleBox)
    local SELL_TARGET_TYPE = {ALL = 1, SPEICAL = 2}
    local radioGroup = targetTitleBox:AddModule("radioGroup", W_MODULE.TYPES.RADIO_GROUP, nil, {
      width = targetTitleBox:GetContentWidth(),
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_TYPE] = "grid",
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {
        {
          text = X2Locale:LocalizeUiText(COMMON_TEXT, "all"),
          value = SELL_TARGET_TYPE.ALL
        },
        {
          text = X2Locale:LocalizeUiText(HOUSING_TEXT, "target_designate"),
          value = SELL_TARGET_TYPE.SPEICAL
        }
      }
    })
    targetTitleBox:AddLine()
    local editboxFrame = targetTitleBox:AddModule("editboxFrame", W_MODULE.TYPES.EDITBOX, {action = "input", namePolicy = NRT_CHARACTER}, {
      dialog = dialog,
      width = targetTitleBox:GetContentWidth()
    })
    editboxFrame:SetEnableModule(false)
    local function OnRadioChangedFunc(value)
      editboxFrame:SetEnableModule(value == SELL_TARGET_TYPE.SPEICAL)
    end
    radioGroup:SetData({
      [W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = function(radioGroup, index, value)
        OnRadioChangedFunc(value)
        dialog:ApplyOkButtonEnablement()
      end
    })
    function targetTitleBox:Satisfy()
      local data = radioGroup:GetCheckedData()
      if data == SELL_TARGET_TYPE.SPEICAL and editboxFrame:GetModuleOkProcData() == "" then
        return false
      end
      return true
    end
    dialog:RegisterStack(W_MODULE:Create("scrollTitleBox", dialog, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
      titleInfo = {type = "caution"},
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "warning_belong_furniture")
    }))
    local itemIcondata = {}
    local needItemInfos = X2House:GetHouseSaleItemInfo("0", "0", "0")
    if needItemInfos ~= nil then
      itemIcondata.itemInfo = X2Item:GetItemInfoByType(needItemInfos.itemType)
      itemIcondata.stack = {
        needItemInfos.hasCount,
        needItemInfos.needCount
      }
    end
    local itemIcon = W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, itemIcondata)
    dialog:RegisterStack(itemIcon)
    function moneyEditsWindow:MoneyEditProc()
      local gold = self.goldEdit:GetText()
      local silver = self.silverEdit:GetText()
      local copper = self.copperEdit:GetText()
      local needItemInfos = X2House:GetHouseSaleItemInfo(gold, silver, copper)
      if needItemInfos ~= nil then
        itemIcondata.itemInfo = X2Item:GetItemInfoByType(needItemInfos.itemType)
        itemIcondata.stack = {
          needItemInfos.hasCount,
          needItemInfos.needCount
        }
        itemIcon:SetData(itemIcondata)
      end
      if valueBox ~= nil then
        local data = valueBox:GetData()
        data[W_MODULE.ATTRIBUTE.VALUE] = math.floor(tonumber(self:GetAmountStr()) * tradeTax / 100)
        valueBox:SetData(data)
      end
      dialog:ApplyOkButtonEnablement()
    end
    function dialog:OkProc()
      local moneyStr = moneyEditsWindow:GetAmountStr()
      local name = ""
      local data = radioGroup:GetCheckedData()
      if data == SELL_TARGET_TYPE.SPEICAL then
        name = editboxFrame:GetModuleOkProcData()
      end
      X2House:SetHouseForSale(moneyStr, name, data == SELL_TARGET_TYPE.ALL)
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
end
function ShowCancelHousingSaleRegistrationDialog(parent, sellInfos)
  local function DialogHandler(wnd)
    wnd:UseExpandWidth()
    wnd:SetTitle(GetUIText(HOUSING_TEXT, "sell_cancel"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "sellconfirm")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local headerTable = W_MODULE:Create("headerTable", wnd, W_MODULE.TYPES.HEADER_TABLE_B, {
      title = GetUIText(COMMON_TEXT, "housing_sale_info"),
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
    })
    wnd:RegisterStack(headerTable)
    headerTable:AddRow("target", {
      title = {
        string = GetUIText(CHAT_FILTERING, "chat_combat_group2_target")
      },
      value = {
        string = sellInfos.targetName == nil and GetUIText(COMMON_TEXT, "all") or sellInfos.targetName
      }
    })
    headerTable:AddRow("cost", {
      title = {
        string = GetUIText(COMMON_TEXT, "amount_of_money")
      },
      value = {
        string = F_MONEY:GetCostStringByCurrency(F_MONEY.currency.houseSale, sellInfos.price)
      }
    })
    function wnd:OkProc()
      X2House:CancelHouseForSale()
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
end
