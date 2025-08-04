function SetViewOfWebbrowserWindow(id, parent, width, height, offset, heightOffset)
  if heightOffset == nil then
    heightOffset = 0
  end
  local window = CreateWindow(id, parent)
  window:ApplyUIScale(false)
  window:SetExtent(width + 6, height + heightOffset + 5)
  window:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
  window:Show(false)
  local webBrowser = window:CreateChildWidget(baselibLocale.webWidgetName, "webbrowser", 0, true)
  webBrowser:SetExtent(width, height)
  webBrowser:AddAnchor("TOP", window, 0, 3)
  webBrowser:SetEscEvent(true)
  webBrowser:Show(false)
  window.webBrowser = webBrowser
  if offset == nil then
    offset = 0
  end
  local titleBar = CreateTitleBar(".titleBar", window)
  titleBar:AddAnchor("TOPLEFT", window, offset, 0)
  window.titleBar = titleBar
  if baselibLocale.webWidgetName == "webbrowser" then
    local defaultDrawable = webBrowser:CreateColorDrawableByKey("web_browser_background", "background")
    defaultDrawable:AddAnchor("TOPLEFT", webBrowser, 0, 0)
    defaultDrawable:AddAnchor("BOTTOMRIGHT", webBrowser, 0, 0)
    defaultDrawable:SetVisible(false)
    webBrowser:SetDefaultDrawable(defaultDrawable)
  end
  function window:SetFocusHandler()
    function webBrowser:OnEnter()
      webBrowser:SetFocus()
    end
    webBrowser:SetHandler("OnEnter", webBrowser.OnEnter)
    function webBrowser:OnLeave()
      webBrowser:ClearFocus()
    end
    webBrowser:SetHandler("OnLeave", webBrowser.OnLeave)
  end
  function window:ShowProc()
    webBrowser:Show(true)
  end
  function window:OnWheelUp(delta)
    webBrowser:WheelUp()
  end
  window:SetHandler("OnWheelUp", window.OnWheelUp)
  function window:OnWheelDown(delta)
    webBrowser:WheelDown()
  end
  window:SetHandler("OnWheelDown", window.OnWheelDown)
  function window:OnHide()
    webBrowser:Show(false)
    if window.clearProc ~= nil then
      window.clearProc()
    end
  end
  window:SetHandler("OnHide", window.OnHide)
  local browserEvent = {
    WEB_BROWSER_ESC_EVENT = function(browser)
      if browser == webBrowser then
        window:Show(false)
      end
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    browserEvent[event](...)
  end)
  window:RegisterEvent("WEB_BROWSER_ESC_EVENT")
  window:SetCloseOnEscape(true)
  window:EnableHidingIsRemove(true)
  webBrowser:ClearFocus()
  return window
end
