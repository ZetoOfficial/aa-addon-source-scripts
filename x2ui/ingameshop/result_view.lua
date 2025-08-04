BUY_RESULT_LIST_HEIGHT = 305
BUY_RESULT_OPEN_TYPE_BUY = 1
BUY_RESULT_OPEN_TYPE_PRESENT = 2
BUY_RESULT_OPEN_TYPE_CART = 3
BUY_RESULT_BUTTON_OFFSET = 80
local CreateResultList = function(parent, contentWidth)
  local CreateResultView = function(subItem, row, listCtrl)
    row:ChangeColorRowBackground("soft_red")
    local fontSize = FONT_SIZE.MIDDLE
    local goodsName = subItem:CreateChildWidget("label", "goodsName", 0, true)
    goodsName:SetExtent(290, fontSize)
    goodsName.style:SetFontSize(fontSize)
    goodsName.style:SetColorByKey("default")
    goodsName.style:SetAlign(ALIGN_LEFT)
    F_TEXT.ApplyAutoEllipsisTooltipText(goodsName)
    local insetY = 4
    local resultText = W_MODULE:Create("resultText", subItem, W_MODULE.TYPES.TEXTBOX)
    resultText:SetExtent(290, fontSize)
    resultText.style:SetAlign(ALIGN_TOP_LEFT)
    local slot = CreateIconButton("slot", subItem)
    slot:AddAnchor("TOPLEFT", subItem, "TOPLEFT", 9, 9)
    subItem.slot = slot
    goodsName:AddAnchor("TOPLEFT", slot, "TOPRIGHT", 10, -2)
    resultText:AddAnchor("TOPLEFT", goodsName, "BOTTOMLEFT", 0, insetY)
  end
  local SetResultInfo = function(subItem, data)
    if data == nil then
      subItem:Show(false)
      return
    end
    subItem:Show(true)
    local resultTextColor = "default"
    local resultText = ""
    local buyFailed = false
    if data.reason == BFR_NONE then
      resultTextColor = "blue"
      if data.present == true then
        resultText = locale.inGameShop.successPresent
      else
        resultText = locale.inGameShop.successBuy
      end
    elseif data.eachReason ~= BFR_NONE then
      resultTextColor = "red"
      if data.present == true then
        resultText = locale.inGameShop.failPresent
      else
        resultText = locale.inGameShop.failBuy
      end
      buyFailed = true
    end
    local buyCountText = GetLimitedRestrictionText(data.limitType, data.remainBuyCount, data.buyCount)
    if buyCountText ~= "" then
      if resultText == "" then
        resultText = buyCountText
      else
        resultText = F_TEXT.SetColonFormat(resultText, buyCountText)
      end
    end
    local row = subItem:GetParent()
    row:ShowRowBackground(buyFailed)
    local itemInfo = X2Item:GetItemInfoByType(data.itemType)
    subItem.slot:SetInfo(itemInfo)
    subItem.slot:SetStack(data.count)
    subItem.goodsName:SetText(data.name)
    subItem.resultText.style:SetColorByKey(resultTextColor)
    subItem.resultText:SetText(resultText)
  end
  local resultList = W_MODULE:Create("resultList", parent, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 60,
    [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = contentWidth - 30,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = CreateResultView,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = SetResultInfo
      }
    }
  })
  local bg = CreateContentBackground(resultList, "TYPE2", "brown")
  bg:AddAnchor("TOPLEFT", resultList, -5, -5)
  bg:AddAnchor("BOTTOMRIGHT", resultList, 5, 5)
  function resultList:Update(infos, present, reason)
    for i = 1, #infos do
      infos[i].present = present
      infos[i].reason = reason
    end
    self:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = infos
    })
  end
  return resultList
end
function SetViewOfResultFrame(id, parent)
  local frameWindow = CreateEmptyWindow(id, parent)
  frameWindow:Show(false)
  frameWindow:SetCloseOnEscape(true)
  frameWindow:AddAnchor("TOPLEFT", parent, 0, 0)
  frameWindow:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  local bg = frameWindow:CreateDrawable(TEXTURE_PATH.DEFAULT, "aa_point_bg", "background")
  bg:SetTextureColor("default")
  bg:AddAnchor("TOPLEFT", frameWindow, -1, 1)
  bg:AddAnchor("BOTTOMRIGHT", frameWindow, -1, -1)
  local window = CreateWindow("resultWndow", frameWindow)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_510), 500)
  window:AddAnchor("CENTER", frameWindow, 0, 0)
  frameWindow.window = window
  local contentWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local message = W_MODULE:Create("message", window, W_MODULE.TYPES.TEXTBOX)
  window:RegisterStack(message)
  local resultList = CreateResultList(window, contentWidth)
  window:RegisterStack(resultList, 20)
  local moneyListCtrl = CreateIngameShopCostDetail("moneyListCtrl", window, contentWidth)
  window:RegisterStack(moneyListCtrl, 5)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      frameWindow:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  function frameWindow:ShowResultWithoutDetail(title, message, openType, reason, useCancelButton)
    self:Show(true)
    self:Raise()
    window:Show(false)
    local function DialogHandler(dialog)
      dialog:SetTitle(title)
      dialog:SetWindowModal(false)
      local textbox = W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
        [W_MODULE.ATTRIBUTE.TEXT] = message
      })
      dialog:RegisterStack(textbox)
      function dialog:OkProc()
        if openType == BUY_RESULT_OPEN_TYPE_CART then
          if reason == CFR_FULL then
            inGameShopFrame.cartFrame:ApplyCartInfos(CRAT_OPEN_TYPE_BUY)
          end
        elseif reason == BFR_CASH then
          ShowCashChargeDialog(inGameShopFrame)
        elseif reason == BFR_AA_POINT and useCancelButton and inGameShopFrame.aapointBuyFrame ~= nil then
          inGameShopFrame.aapointBuyFrame.ShowAAPointBuyFrame(inGameShopFrame)
        end
        frameWindow:Show(false)
      end
      if useCancelButton then
        function dialog:CancelProc()
          frameWindow:Show(false)
        end
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, frameWindow:GetId(), useCancelButton and {buttonType = DBT_OK_CANCEL} or {buttonType = DBT_OK})
  end
  return frameWindow
end
