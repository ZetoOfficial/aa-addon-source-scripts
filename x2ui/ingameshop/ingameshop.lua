local info = {mainTabId = nil, subTabId = nil}
local featureSet = X2Player:GetFeatureSet()
local function SelectMainTab(mainTabId, subTabId, needInitTab)
  if mainTabId == nil then
    info.mainTabId = X2InGameShop:GetFirstMainTab()
    info.subTabId = X2InGameShop:GetFirstSubTab(info.mainTabId)
  else
    info.mainTabId = mainTabId
    info.subTabId = subTabId
  end
  if needInitTab == true then
    inGameShopFrame:InitMainMenuTab(info.mainTabId)
  end
  X2InGameShop:SelectMainTab(info.mainTabId, info.subTabId)
end
function SetCartInfoSectionFunc(cartInfoSection)
  function cartInfoSection.buyCart:OnClick()
    inGameShopFrame.cartFrame:ApplyCartInfos(CRAT_OPEN_TYPE_BUY)
  end
  cartInfoSection.buyCart:SetHandler("OnClick", cartInfoSection.buyCart.OnClick)
  function cartInfoSection.presentCart:OnClick()
    inGameShopFrame.cartFrame:ApplyCartInfos(CRAT_OPEN_TYPE_PRESENT)
  end
  cartInfoSection.presentCart:SetHandler("OnClick", cartInfoSection.presentCart.OnClick)
end
function SetCashInfoFunc(frame)
  function frame.chargeCash:OnClick()
    ShowCashChargeDialog(frame)
  end
  frame.chargeCash:SetHandler("OnClick", frame.chargeCash.OnClick)
  if frame.chargeAAPoint ~= nil then
    function frame.chargeAAPoint:OnClick()
      if inGameShopFrame.aapointBuyFrame ~= nil then
        inGameShopFrame.aapointBuyFrame.ShowAAPointBuyFrame(inGameShopFrame)
      end
    end
    frame.chargeAAPoint:SetHandler("OnClick", frame.chargeAAPoint.OnClick)
  end
end
function SetModelViewFunc(modelView)
  function modelView:Reset()
    modelView:StopAnimation()
    modelView:ClearModel()
    modelView:Init("player", true)
    modelView:PlayAnimation(RELAX_ANIMATION_NAME, true)
    modelView:Show(true)
    modelView:GetParent().modelViewNotice:Show(false)
  end
  if modelView.beautyshop ~= nil then
    function modelView.beautyshop:OnEnter()
      HideTooltip()
      SetTooltip(self.tooltip, self)
    end
    modelView.beautyshop:SetHandler("OnEnter", modelView.beautyshop.OnEnter)
    function modelView.beautyshop:OnClick()
      X2InGameShop:EnterBeautyShop()
    end
    modelView.beautyshop:SetHandler("OnClick", modelView.beautyshop.OnClick)
  end
  if modelView.genderTransfer ~= nil then
    function modelView.genderTransfer:OnEnter()
      HideTooltip()
      SetTooltip(self.tooltip, self)
    end
    modelView.genderTransfer:SetHandler("OnEnter", modelView.genderTransfer.OnEnter)
    function modelView.genderTransfer:OnClick()
      X2InGameShop:GenderTransfer()
    end
    modelView.genderTransfer:SetHandler("OnClick", modelView.genderTransfer.OnClick)
  end
end
function CreateInGameShopFrame(id, parent)
  local frame = SetViewOfInGameShopFrame(id, parent)
  if X2Debug ~= nil and X2Debug:GetDevMode() then
    do
      local showItemEditbox = frame.showItemEditbox
      local function ShowItemFunc(self)
        local text = showItemEditbox.selector:GetText()
        showItemEditbox:HideDropdown()
        local l, r = string.find(text, ":", 1)
        if l == nil then
          return
        end
        local itemType = string.sub(text, 1, l - 1)
        local itemInfo = X2Item:GetItemInfoByType(tonumber(itemType))
        frame:ShowItem(itemInfo.itemType, itemInfo.item_impl)
      end
      showItemEditbox.selector:SetHandler("OnEnterPressed", ShowItemFunc)
    end
  end
  local function SearchFunc(self)
    local searchKeyword = frame.searchFrame.editbox.selector:GetText()
    if string.gsub(searchKeyword, "%s", "") == "" then
      AddMessageToSysMsgWindow(GetUIText(AUCTION_TEXT, "first_search_guide"))
      return
    end
    local matchWord = frame.searchFrame.matchWordCheckBox:GetChecked()
    X2InGameShop:Search(searchKeyword, matchWord)
    frame.searchFrame.editbox:HideDropdown()
  end
  frame.searchFrame.editbox.selector:SetHandler("OnEnterPressed", SearchFunc)
  frame.searchFrame.searchButton:SetHandler("OnClick", SearchFunc)
  local LeaveSearchFunc = function(self)
    X2InGameShop:LeaveSearch()
  end
  frame.searchFrame.leaveSearchButton:SetHandler("OnClick", LeaveSearchFunc)
  function frame.subMenuFrame:OnSelChanged()
    info.subTabId = self:GetSelectedValue()
    X2InGameShop:SelectSubTab(info.subTabId)
  end
  SetModelViewFunc(frame.modelView)
  if frame.reset ~= nil then
    frame.reset:SetHandler("OnClick", frame.modelView.Reset)
  end
  SetCartInfoSectionFunc(frame.cartInfoSection)
  SetCashInfoFunc(frame)
  function frame:EnterSearchMode()
    for i = 1, #self.mainMenuTab.window do
      self.mainMenuTab:EnableTab(i, false)
    end
    self:InitSubMenuFrame(info.mainTabId, info.subTabId, false)
  end
  function frame:LeaveSearchMode()
    for i = 1, #self.mainMenuTab.window do
      self.mainMenuTab:EnableTab(i, true)
    end
    self:InitSubMenuFrame(info.mainTabId, info.subTabId, true)
    frame.searchFrame.editbox.selector:SetText("")
  end
  function frame:InitSubMenuFrame(mainTabId, subTabId, enable)
    if mainTabId == nil then
      return
    end
    local tabs = X2InGameShop:GetSubTabs()
    if tabs == nil then
      return
    end
    self.subMenuFrame:ClearItem()
    for i = 1, #tabs do
      local name = locale.inGameShop.GetSubMenuName(mainTabId, tabs[i])
      local info = {
        text = name,
        value = tabs[i],
        enable = enable
      }
      self.subMenuFrame.list:AppendItemByTable(info)
    end
    if enable == true then
      self.subMenuFrame.list:SelectWithValue(subTabId, false)
    else
      self.subMenuFrame.list:ClearAllSelected()
    end
  end
  function frame:InitMainMenuTab(mainTabId)
    self.mainMenuTab:ReleaseHandler("OnTabChanged")
    local tabs = X2InGameShop:GetMainTabs()
    if tabs == nil then
      self.mainMenuTab:Show(false)
      return
    end
    self.mainMenuTab:SetActivateTabCount(#tabs)
    local usingTabCount = math.min(#tabs, #self.mainMenuTab.window)
    for i = 1, #self.mainMenuTab.window do
      local selBtn = self.mainMenuTab.selectedButton[i]
      local unselBtn = self.mainMenuTab.unselectedButton[i]
      if i <= usingTabCount then
        local menuName = locale.inGameShop.GetMainMenuName(tabs[i])
        selBtn:SetText(menuName)
        unselBtn:SetText(menuName)
        selBtn.tabId = tabs[i]
        if mainTabId == tabs[i] then
          self.mainMenuTab:SelectTab(i)
        end
      else
        selBtn:SetText("")
        unselBtn:SetText("")
        selBtn.tabId = nil
      end
    end
    self.mainMenuTab:UpdateTabButtonWidth()
    function self.mainMenuTab:OnTabChanged(tabId)
      ReAnhorTabLine(self, tabId)
      local tabId = self.selectedButton[tabId].tabId
      if tabId ~= nil then
        SelectMainTab(tabId, X2InGameShop:GetFirstSubTab(tabId), false)
      end
    end
    self.mainMenuTab:SetHandler("OnTabChanged", self.mainMenuTab.OnTabChanged)
    self:InitSubMenuFrame(mainTabId, X2InGameShop:GetFirstSubTab(mainTabId), true)
    self.mainMenuTab:Show(true)
  end
  function frame:UpdateSelectedGoods(confirmType)
    local isPresent = confirmType == CONFIRM_TYPE_PRESENT
    local selectedgoodsInfo = X2InGameShop:GetSelectedGoods(isPresent)
    self.confirmFrame:SetLayout(confirmType, selectedgoodsInfo)
    self.confirmFrame:Raise()
  end
  function frame:UpdateCartPreview()
    local cartInfos = X2InGameShop:GetCartInfos(false)
    local infos = cartInfos.infos
    local count = #infos
    local color = count == MAX_INGAME_SHOP_UPDATE and F_COLOR.GetColor("red", true) or F_COLOR.GetColor("blue", true)
    local titleStr = string.format("%s %s", GetUIText(INGAMESHOP_TEXT, "cart"), F_TEXT.SetSlashFormat(string.format("%s%d|r", color, count), MAX_INGAME_SHOP_UPDATE))
    self.cartInfoSection.title:SetText(titleStr)
    local cartGoods = self.cartInfoSection.cartGoods
    local data = cartGoods:GetData()
    data.iconInfo = {}
    for i = 1, #infos do
      local goodsInfo = infos[i]
      data.iconInfo[i] = {
        info = X2Item:GetItemInfoByType(goodsInfo.itemType),
        stack = goodsInfo.count
      }
      data.iconInfo[i].info.cartIndex = goodsInfo.index
    end
    cartGoods:SetData(data)
    self.cartInfoSection.buyCart:Enable(count ~= 0)
    self.cartInfoSection.presentCart:Enable(count ~= 0)
  end
  function frame:UpdateMoneyView()
    self.moneyView:Update()
  end
  function frame:UpdateExchangeRatio()
    if self.chargeAAPoint ~= nil then
      self.chargeAAPoint:Enable(X2Player:GetExchangeRatio() > 0)
    end
  end
  function frame:ShowItem(itemType, itemImplement)
    if itemImplement == "misc" and X2Item:IsBundle(itemType) == true then
      inGameShopFrame.modelViewNotice:Show(true)
      inGameShopFrame.modelView:Show(false)
      return
    end
    inGameShopFrame.modelViewNotice:Show(false)
    inGameShopFrame.modelView:Show(true)
    self.modelView:StopAnimation()
    local success, initModel = self.modelView:ShowItem(itemType)
    if success == false then
      success = true
      initModel = true
      self.modelView:ClearModel()
      self.modelView:Init("player", true)
    end
    if itemImplement == "weapon" then
      self.modelView:PlayAnimation(ONEHAND_WEAPON_ANIMATION_NAME, true)
    else
      self.modelView:PlayAnimation(RELAX_ANIMATION_NAME, true)
    end
    if success and initModel then
      local adjust
      if itemImplement ~= "summon_mate" then
        adjust = GetAdjustCamera(X2Unit:UnitVisualRace("player"), X2Unit:UnitGender("player"))
      end
      if adjust ~= nil then
        inGameShopFrame.modelView:SetIngameShopMode(true)
        inGameShopFrame.modelView:AdjustCameraPos(adjust.center, adjust.zoom, adjust.height)
      end
    end
  end
  function frame:Waiting(use)
    if self.waiting == nil then
      return
    end
    self:SetCloseOnEscape(not use, not use)
    self.confirmFrame:Lock(use)
    self.waiting:Show(use)
    self.waiting.waiting_effect:SetStartEffect(use)
    if use == true then
      self.confirmFrame:Raise()
    end
  end
  local OnHide = function(self)
    self.modelView:StopAnimation()
    self.modelView:ClearModel()
    if self.cartFrame ~= nil then
      self.cartFrame:Show(false)
    end
    if self.confirmFrame ~= nil then
      self.confirmFrame:Show(false)
    end
    if self.buyResultFrame ~= nil then
      self.buyResultFrame:Show(false)
    end
  end
  frame:SetHandler("OnHide", OnHide)
  function frame:InitModelView()
    self.modelView:Init("player", true)
    self.modelView:SetIngameShopMode(true)
    local adjust = GetAdjustCamera(X2Unit:UnitVisualRace("player"), X2Unit:UnitGender("player"))
    if adjust ~= nil then
      self.modelView:AdjustCameraPos(adjust.center, adjust.zoom, adjust.height)
    end
    self.modelView:PlayAnimation(RELAX_ANIMATION_NAME, true)
  end
  function frame:ResetModelView()
    self.modelView:ClearModel()
    self:InitModelView()
    X2InGameShop:SelectPage(frame.goodsList:GetDataPartially(W_MODULE.ATTRIBUTE.CURRENT_PAGE) or 1)
  end
  function frame.sortCombo:SelectedProc(selIndex)
    local info = self:GetSelectedInfo()
    if info == nil then
      return
    end
    if info.value == 0 then
      X2InGameShop:LeaveSort()
    else
      X2InGameShop:Sort(info.value)
    end
  end
  function frame:InitSortComboBox()
    local dropdowns = {}
    local firstData = {
      text = GetCommonText("no_sort"),
      value = 0,
      color = F_COLOR.GetColor("default"),
      disableColor = F_COLOR.GetColor("gray"),
      useColor = true,
      enable = true
    }
    table.insert(dropdowns, firstData)
    local data = X2InGameShop:GetSortFilter()
    for i = 1, #data do
      local item = {
        text = data[i].name,
        value = data[i].type
      }
      table.insert(dropdowns, item)
    end
    local sortCombo = frame.sortCombo
    sortCombo:SetVisibleItemCount(10)
    sortCombo:AppendItems(dropdowns)
  end
  function frame:UpdateBeautyShopStatus()
    local status = X2Customizer:CanEnterBeautyShop()
    if status == BSS_GENDER_TRANSFERED then
      self.modelView.beautyshop:Enable(false)
      self.modelView.genderTransfer:Enable(false)
      self.modelView.beautyshop.tooltip = X2Locale:LocalizeUiText(COMMON_TEXT, "already_gender_transfered")
      self.modelView.genderTransfer.tooltip = X2Locale:LocalizeUiText(COMMON_TEXT, "already_gender_transfered")
    elseif status == BSS_INVALID_PLACE then
      self.modelView.beautyshop:Enable(false)
      self.modelView.genderTransfer:Enable(true)
      self.modelView.beautyshop.tooltip = X2Locale:LocalizeUiText(COMMON_TEXT, "can_not_enter_beautyshop")
      self.modelView.genderTransfer.tooltip = locale.inGameShop.genderTransfer
    elseif status == BSS_POSSIBLE then
      self.modelView.beautyshop:Enable(true)
      self.modelView.genderTransfer:Enable(true)
      self.modelView.beautyshop.tooltip = locale.inGameShop.enterBeautyShop
      self.modelView.genderTransfer.tooltip = locale.inGameShop.genderTransfer
    else
      self.modelView.beautyshop:Enable(false)
      self.modelView.genderTransfer:Enable(false)
      self.modelView.beautyshop.tooltip = nil
      self.modelView.genderTransfer.tooltip = nil
    end
  end
  function frame:ShowProc()
    self:UpdateMoneyView()
    self:UpdateExchangeRatio()
    self:InitModelView()
    self:UpdateBeautyShopStatus()
    self:InitSortComboBox()
  end
  frame:Show(false)
  return frame
end
function CreateWaiting(id, parent)
  local widget = SetViewOfWaiting(id, parent)
  function widget:OnShow()
    self:Raise()
  end
  widget:SetHandler("OnShow", widget.OnShow)
  widget:Show(false)
  return widget
end
inGameShopFrame = CreateInGameShopFrame("inGameShopFrame", "UIParent")
inGameShopFrame:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
inGameShopFrame.cartFrame = CreateCartFrame("inGameShopFrame.cartFrame", inGameShopFrame)
if featureSet.aaPoint then
  inGameShopFrame.aapointBuyFrame = GetAAPointBuyFrame()
end
inGameShopFrame.confirmFrame = CreateConfirmFrame("inGameShopFrame.confirmFrame", inGameShopFrame)
inGameShopFrame.resultFrame = CreateResultFrame("inGameShopFrame.buyResult", inGameShopFrame)
inGameShopFrame.waiting = CreateWaiting("waiting", inGameShopFrame)
local cashStoreEvents = {
  UPDATE_INGAME_SHOP = function(arg1, arg2, arg3)
    if arg1 == "maintab" then
      SelectMainTab(info.mainTabId, info.subTabId, true)
    elseif arg1 == "subtab" then
      inGameShopFrame:InitSubMenuFrame(info.mainTabId, info.subTabId, true)
    elseif arg1 == "goods" then
      if inGameShopFrame:IsVisible() == false then
        return
      end
      inGameShopFrame.goodsList:Update(arg2, arg3)
      X2Security:RecommendUsingSecondPassword()
    elseif arg1 == "selected_goods" then
      if inGameShopFrame:IsVisible() == false then
        return
      end
      inGameShopFrame:UpdateSelectedGoods()
    elseif arg1 == "cart" then
      inGameShopFrame.cartFrame:ApplyCartInfos()
      inGameShopFrame:UpdateCartPreview()
    elseif arg1 == "checkTime" then
      if inGameShopFrame:IsVisible() == false then
        return
      end
      local DecorateNotifyFunc = function(wnd, infoTable)
        function wnd:OkProc()
          inGameShopFrame:Show(false)
        end
        wnd:SetTitle(locale.inGameShop.nowCheckTimeTitle)
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = locale.inGameShop.nowCheckTime
        }
        wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      end
      X2DialogManager:RequestDialog(DecorateNotifyFunc, UIParent:GetId(), {buttonType = DBT_OK})
    elseif arg1 == "exchange_ratio" then
      inGameShopFrame:UpdateExchangeRatio()
    end
  end,
  UPDATE_INGAME_SHOP_VIEW = function(arg1, arg2)
    if arg1 == "enter_mode" then
      if arg2 == MODE_SEARCH then
        inGameShopFrame:EnterSearchMode()
      end
    elseif arg1 == "leave_mode" then
      if arg2 == MODE_SEARCH then
        inGameShopFrame:LeaveSearchMode()
      end
    elseif arg1 == "leave_sort" then
      inGameShopFrame.sortCombo:Select(1, false)
    end
  end,
  INGAME_SHOP_BUY_RESULT = function()
    if inGameShopFrame.resultFrame:ShowBuyResultInfo() then
      inGameShopFrame.cartFrame:Show(false)
      inGameShopFrame.confirmFrame:Show(false)
    end
  end,
  WAIT_REPLY_FROM_SERVER = function(arg)
    if inGameShopFrame:IsVisible() == false then
      return
    end
    inGameShopFrame:Waiting(arg)
  end,
  RESET_INGAME_SHOP_MODELVIEW = function()
    if inGameShopFrame:IsVisible() then
      inGameShopFrame:ResetModelView()
    end
  end,
  GENDER_TRANSFERED = function()
    if inGameShopFrame:IsVisible() then
      inGameShopFrame:UpdateBeautyShopStatus()
    end
  end,
  UPDATE_INGAME_BEAUTYSHOP_STATUS = function()
    if inGameShopFrame:IsVisible() then
      inGameShopFrame:UpdateBeautyShopStatus()
    end
  end,
  LEAVED_INSTANT_GAME_ZONE = function()
    if inGameShopFrame:IsVisible() then
      inGameShopFrame:UpdateBeautyShopStatus()
    end
  end,
  ENTERED_INSTANT_GAME_ZONE = function()
    if inGameShopFrame:IsVisible() then
      inGameShopFrame:UpdateBeautyShopStatus()
    end
  end
}
inGameShopFrame:SetHandler("OnEvent", function(this, event, ...)
  cashStoreEvents[event](...)
end)
RegistUIEvent(inGameShopFrame, cashStoreEvents)
local function ToggleInGameShop(show, data)
  local mainTabId, subTabId
  if data ~= nil then
    if data.mainTabId ~= nil and type(data.mainTabId) == "number" then
      mainTabId = data.mainTabId
    end
    if data.subTabId ~= nil and type(data.subTabId) == "number" then
      subTabId = data.subTabId
    end
  end
  if show == nil then
    show = not inGameShopFrame:IsVisible()
  end
  if X2InGameShop:IsSearchMode() == true then
    X2InGameShop:LeaveSearch()
  end
  inGameShopFrame:Show(show)
  if show == true then
    X2Player:RequestRefreshCash()
    if X2InGameShop:CheckReady() == true then
      SelectMainTab(mainTabId, subTabId, true)
      inGameShopFrame:UpdateCartPreview()
    end
  end
  X2InGameShop:CheckWaitingServer()
end
ADDON:RegisterContentTriggerFunc(UIC_INGAME_SHOP, ToggleInGameShop)
