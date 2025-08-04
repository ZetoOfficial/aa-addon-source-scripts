local CreateEquipSlotReinforceTabWindow = function(id, parent)
  local window = SetViewOfEquipSlotReinforceTabWindow(id, parent)
  local function UpdateTab()
    local activatedPageNum = X2EquipSlotReinforce:GetActivatedPageNumber()
    local selectedTab = window.tab:GetSelectedTab()
    local pageCount = X2EquipSlotReinforce:GetPageCount()
    local maxPageCount = X2EquipSlotReinforce:GetMaxPageCount()
    for i = 1, maxPageCount do
      if i <= pageCount then
        window.tab:ShowTab(i)
      else
        window.tab:HideTab(i)
      end
    end
    if pageCount < maxPageCount then
      window.expandBtn:Show(true)
      window.expandBtn:AddAnchor("BOTTOMLEFT", window.tab.selectedButton[pageCount], "BOTTOMRIGHT", 0, 0)
    else
      window.expandBtn:Show(false)
    end
    window:UpdateTab(selectedTab, activatedPageNum)
  end
  local function UpdateBottomButtons()
    local tabNum = window.tab:GetSelectedTab()
    local activatedPageNum = X2EquipSlotReinforce:GetActivatedPageNumber()
    window.buttonSet:UpdateButton("activate", {
      enable = tabNum ~= activatedPageNum
    })
  end
  window.buttonSet:UpdateButton("activate", {
    clickFunc = function()
      local function DialogHandler(wnd, infoTable)
        local activatedPageNum = X2EquipSlotReinforce:GetActivatedPageNumber()
        local selectCost = X2EquipSlotReinforce:GetSelectCost()
        wnd:SetTitle(GetCommonText("bless_uthstin_acitvation_popup_title"))
        local costValue = W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, {
          [W_MODULE.ATTRIBUTE.TYPE] = "cost",
          [W_MODULE.ATTRIBUTE.VALUE] = tonumber(selectCost)
        })
        wnd:RegisterStack(costValue)
        function wnd:OkProc()
          local tabNum = window.tab:GetSelectedTab()
          X2EquipSlotReinforce:SelectPage(tabNum)
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, window:GetId())
    end
  })
  function window.tab:OnTabChangedProc(idx)
    window:Update()
  end
  local Events = {
    EQUIP_SLOT_REINFORCE_UPDATE = function()
      window:Update()
    end,
    EQUIP_SLOT_REINFORCE_EXPAND_PAGE = function()
      window:Update()
    end,
    EQUIP_SLOT_REINFORCE_SELECT_PAGE = function()
      window:Update()
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    Events[event](...)
  end)
  RegistUIEvent(window, Events)
  function window:Update()
    self.tab:Update()
    UpdateTab()
    UpdateBottomButtons()
  end
  local OnHide = function()
  end
  window:SetHandler("OnHide", OnHide)
  function window:ShowProc()
    self.tab:SelectTab(X2EquipSlotReinforce:GetActivatedPageNumber())
    self:Update()
  end
  return window
end
local equipSlotReinforceTabWindow = CreateEquipSlotReinforceTabWindow("equipSlotReinforceTabWindow", "UIParent")
ADDON:RegisterContentWidget(UIC_EQUIP_SLOT_REINFORCE_TAB, equipSlotReinforceTabWindow)
