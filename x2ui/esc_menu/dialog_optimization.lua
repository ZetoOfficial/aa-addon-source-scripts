local ShowDialogToggleOptimization = function()
  local windowTitle = ""
  local windowContentText = ""
  local curVal = X2Option:GetOptionItemValue(OIT_OPTION_OPTIMIZATION_ENABLE)
  if curVal == 0 then
    windowTitle = "optimization_button_on"
    windowContentText = "optimization_enable_text"
  else
    windowTitle = "optimization_button_off"
    windowContentText = "optimization_disable_text"
  end
  local function Update()
    X2Option:OptimizationEnable(curVal == 0)
  end
  local savedStamp = UI:GetUIStamp("enable_optimization")
  if savedStamp ~= nil and savedStamp == "ignore" then
    Update()
    return
  end
  local function DialogHandler(wnd)
    wnd:SetTitle(GetUIText(WINDOW_TITLE_TEXT, windowTitle))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, windowContentText)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local checkData = {
      text = GetUIText(COMMON_TEXT, "dont_show_popup"),
      stamp = {key = stampKey, subKey = "ignore"}
    }
    wnd:RegisterStack(W_MODULE:Create("checkBox", wnd, W_MODULE.TYPES.CHECKBOX, checkData))
    function wnd:OkProc()
      Update()
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
ADDON:RegisterContentTriggerFunc(UIC_OPTIMIZATION, ShowDialogToggleOptimization)
