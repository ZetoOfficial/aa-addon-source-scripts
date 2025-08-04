function CreatePremiumPurchaseTab(tabWindow, premiumWnd, usePcbangTab)
  local nameColumnWidth = tabWindow:GetWidth() - 45
  local periodWidth = 62
  local bonusWidth = 68
  local priceWidth = 93
  local buyWidth = 90
  nameColumnWidth = nameColumnWidth - periodWidth - bonusWidth - priceWidth - buyWidth
  local maxRow = 4
  local listCtrl = W_MODULE:Create("listCtrl", tabWindow, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = maxRow,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_large",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = periodWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.premium.premium_kind,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if data.time ~= nil then
              subItem:SetText(locale.time.day(tostring(data.time / 24)))
            else
              subItem:SetText("")
            end
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = nameColumnWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.premium.goods,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.name or "")
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = bonusWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.premium.bonus,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if data.itemType == nil or data.itemGrade == nil or data.itemCount == nil then
              subItem.slot:Show(false)
              subItem.slot.itemType = nil
            else
              subItem.slot:SetInfo(X2Item:GetItemInfoByType(data.itemType, data.itemGrade))
              subItem.slot:SetStack(data.itemCount)
              subItem.slot:Show(true)
              subItem.slot.itemType = data.itemType
            end
          else
            subItem.slot:Show(false)
          end
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local slot = CreateIconButton("slot", subItem, "constant")
          slot:AddAnchor("CENTER", subItem, 0, 0)
          slot:SetExtent(ICON_SIZE.XLARGE, ICON_SIZE.XLARGE)
          subItem.slot = slot
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = priceWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "price"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if data.disprice ~= nil and data.disprice ~= "" then
              local color = F_COLOR.GetColor("blue")
              subItem.price:SetLineColor(color[1], color[2], color[3], color[4])
              subItem.price:SetStrikeThrough(true)
              subItem.price:AddAnchor("CENTER", subItem, 0, -10)
              subItem.disPrice:AddAnchor("CENTER", subItem, 0, 10)
              subItem.disPrice:SetText(F_MONEY:SettingPriceText(data.disprice, data.priceType, "blue"))
              subItem.disPrice:Show(true)
            else
              subItem.disPrice:Show(false)
              subItem.price:SetStrikeThrough(false)
              subItem.price:AddAnchor("CENTER", subItem, 0, 0)
            end
            subItem.price:SetText(F_MONEY:SettingPriceText(data.price, data.priceType, "default"))
            subItem.price:Show(true)
          end
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local price = subItem:CreateChildWidget("textbox", "price", 0, true)
          price:SetExtent(subItem:GetWidth() - 10, FONT_SIZE.MIDDLE)
          price.style:SetColorByKey("default")
          local disPrice = subItem:CreateChildWidget("textbox", "disPrice", 0, true)
          disPrice:SetExtent(subItem:GetWidth() - 10, FONT_SIZE.MIDDLE)
          disPrice.style:SetColorByKey("blue")
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = buyWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_BUTTON,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.index = data.index
            subItem.itemType = data.itemType
            subItem.name = data.name
            subItem.button:Show(true)
            local cnt = X2PremiumService:GetPremiumServiceBuyCount(data.index)
            subItem.button:Enable(cnt ~= 0)
          else
            subItem.index = nil
            subItem.itemType = nil
            subItem.name = ""
            subItem.button:Show(false)
          end
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local button = subItem:CreateChildWidget("button", "button", 0, true)
          button:SetText(locale.common.buy)
          button:AddAnchor("CENTER", subItem, 0, 0)
          button:SetStyle("text_default")
          local function OnClick(self)
            local index = subItem.index
            if index == nil then
              return
            end
            if X2PremiumService:IsPremiumNativeSite(index) then
              RequestCashUrl(subItem.name, index)
              return
            end
            local data = X2PremiumService:GetPremiumServiceBuyData(index)
            local uiState = X2Player:GetUIScreenState()
            if uiState == SCREEN_CHARACTER_SELECT then
              if X2LoginCharacter:GetNumLoginCharacters() == 0 then
                ShowRepresentCharacterMsg(GetUIText(COMMON_TEXT, "premium_service_buy_fail_not_have_character"), true)
              elseif X2Player:GetPremiumItemReceiveCharacterName() == nil then
                ShowRepresentCharacterMsg(GetUIText(COMMON_TEXT, "premium_service_buy_fail_not_represent_character"), true)
              elseif subItem.itemType ~= nil then
                ShowPremiumServiceBuyCharacterCheck(index)
              else
                ShowPremiumServiceBuy(index)
              end
            elseif subItem.itemType ~= nil then
              ShowPremiumServiceBuyCharacterCheck(index)
            else
              ShowPremiumServiceBuy(index)
            end
          end
          subItem.button:SetHandler("OnClick", OnClick)
        end
      }
    }
  })
  function CreateInspectionWindow(parent)
    local inspectionWindow = parent:CreateChildWidget("emptywidget", "inspectionWindow", 0, true)
    inspectionWindow:AddAnchor("TOPLEFT", parent, -5, 0)
    inspectionWindow:AddAnchor("BOTTOMRIGHT", parent, 5, 0)
    local bg = inspectionWindow:CreateDrawable(TEXTURE_PATH.DEFAULT, "modal_bg", "overlay")
    bg:SetTextureColor("default")
    bg:AddAnchor("TOPLEFT", parent, -18, 0)
    bg:AddAnchor("BOTTOMRIGHT", parent, 16, 0)
    local inspectionLabel = inspectionWindow:CreateChildWidget("label", "inspectionLabel", 0, true)
    inspectionLabel:SetHeight(30)
    inspectionLabel:SetAutoResize(true)
    inspectionLabel:AddAnchor("CENTER", bg, 0, 0)
    inspectionLabel:SetText(locale.inGameShop.nowCheckTime)
    inspectionLabel.style:SetColorByKey("black")
    return inspectionWindow
  end
  local inspectionWindow = CreateInspectionWindow(tabWindow)
  local function CreateServiceBuyMoneyView()
    local moneyView = tabWindow:CreateChildWidget("emptywidget", "moneyView", 0, true)
    moneyView:Show(true)
    local cashBuyBtn = moneyView:CreateChildWidget("button", "cashBuyBtn", 0, true)
    cashBuyBtn:AddAnchor("BOTTOMRIGHT", moneyView, 0, 0)
    cashBuyBtn:SetText(locale.premium.cash_buy)
    cashBuyBtn:SetStyle("text_default")
    local cashModule = W_MODULE:CreateFundInHand("cash", moneyView, {
      [W_MODULE.ATTRIBUTE.PRICE_INFO] = {
        [W_MODULE.ATTRIBUTE.PRICE_TYPE] = PRICE_TYPE_AA_CASH
      }
    })
    cashModule:AddAnchor("RIGHT", cashBuyBtn, "LEFT", -10, 0)
    moneyView:SetExtent(tabWindow:GetWidth(), cashBuyBtn:GetHeight())
    function moneyView:SetCashMoney()
      cashModule:Update()
    end
    local function OnClick()
      ShowCashChargeDialog(premiumWnd)
    end
    cashBuyBtn:SetHandler("OnClick", OnClick)
    return moneyView
  end
  local moneyView = CreateServiceBuyMoneyView()
  moneyView:AddAnchor("TOPRIGHT", listCtrl, "BOTTOMRIGHT", 0, MARGIN.WINDOW_SIDE / 2)
  function tabWindow:Init()
    local premiumCount = X2PremiumService:GetPremiumBuyMax()
    if premiumCount == 0 then
      inspectionWindow:Show(true)
      return
    end
    inspectionWindow:Show(false)
    local datas = {}
    for i = 1, premiumCount do
      local data = X2PremiumService:GetPremiumServiceBuyData(i)
      data.index = i
      table.insert(datas, data)
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
  end
  function tabWindow:UpdateCash()
    moneyView:SetCashMoney()
  end
  local tab = tabWindow:GetParent()
  tab:AnchorContent(listCtrl)
  function tabWindow:GetContentHeight()
    local _, y = F_LAYOUT.GetExtentWidgets(listCtrl, moneyView)
    return y
  end
end
