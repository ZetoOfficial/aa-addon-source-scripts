CRAFT_REQUEST_WND_WIDTH = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800)
CRAFT_REQUEST_WND_HEIGHT = 674
PROCESS_DEFAULT_TYPE = "process"
PROCESS_INSTANT_TYPE = "process_instant"
function CreateCraftOrderBoardWindow(id, parent)
  local tabInfo = {
    {
      title = GetCommonText("craft_order_tab_search"),
      subWindowConstructor = CreateCraftOrderSearchTab,
      validationCheckFunc = function()
        return true
      end
    },
    {
      title = GetCommonText("craft_order_tab_mylist"),
      subWindowConstructor = CreateCraftOrderMyListTab,
      validationCheckFunc = function()
        return true
      end
    },
    {
      title = GetCommonText("craft_order_tab_restore"),
      subWindowConstructor = CreateCraftOrdeRestoreTab,
      validationCheckFunc = function()
        return true
      end
    }
  }
  local window = CreateWindow(id, parent, "craft_order", tabInfo)
  window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "craft_order"))
  window:SetExtent(CRAFT_REQUEST_WND_WIDTH, CRAFT_REQUEST_WND_HEIGHT)
  window:SetSounds("craft")
  local searchWnd = window.tab.window[1]
  local myListWnd = window.tab.window[2]
  local restoreWnd = window.tab.window[3]
  function window:ShowMainTab()
    window.tab:SelectTab(1)
    searchWnd:OnShow()
  end
  function window:ShowProc()
    X2Craft:ResetCraftOrder()
  end
  function window:OnHide()
    X2Craft:LeaveCraftOrderMode()
    X2Craft:ReleaseInteractionWithBoard()
    searchWnd:Clear()
  end
  window:SetHandler("OnHide", window.OnHide)
  function window:MakeOriginWindowPos()
    if window == nil then
      return
    end
    window:RemoveAllAnchors()
    window:SetExtent(CRAFT_REQUEST_WND_WIDTH, CRAFT_REQUEST_WND_HEIGHT)
    window:AddAnchor("CENTER", "UIParent", 0, 0)
  end
  local events = {
    OPEN_CRAFT_ORDER_BOARD = function(tabName)
      window:Show(true)
      if tabName == "post" then
        window.tab:SelectTab(2)
      end
    end,
    CANCEL_CRAFT_ORDER = function(result)
      if result then
        X2Chat:DispatchChatMessage(CMF_SYSTEM, GetCommonText("cancel_craft_order_msg"))
      end
    end,
    PROCESS_CRAFT_ORDER = function(result, processType)
      if result and processType == COPT_PC then
        X2Chat:DispatchChatMessage(CMF_SYSTEM, GetCommonText("process_craft_order_msg"))
      end
    end,
    COMPLETE_CRAFT_ORDER = function(info)
      local pInfo = X2Craft:GetCraftProductInfo(info.craftType)[1]
      local pItemInfo = X2Item:GetItemInfoByType(pInfo.itemType, info.craftGrade)
      X2Chat:DispatchChatMessage(CMF_SYSTEM, GetCommonText("complete_craft_order_msg", F_COLOR.SetHexFormatToGradeColor(pItemInfo.gradeColor), pInfo.item_name))
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
local craftOrderBoard = CreateCraftOrderBoardWindow("craftOrderBoard", "UIParent")
craftOrderBoard:AddAnchor("CENTER", "UIParent", 0, 0)
AddUISaveHandlerByKey("craftOrderBoard", craftOrderBoard)
craftOrderBoard:ApplyLastWindowOffset()
local function ToggleCraftOrderBoardWnd(show)
  if show == nil then
    show = not craftOrderBoard:IsVisible()
  end
  if show then
    craftOrderBoard:ShowMainTab()
  end
  craftOrderBoard:Show(show)
end
ADDON:RegisterContentTriggerFunc(UIC_CRAFT_ORDER, ToggleCraftOrderBoardWnd)
function GetCraftOrderBoard()
  return craftOrderBoard
end
