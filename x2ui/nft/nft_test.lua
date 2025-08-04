local NFTWindow
function createNFTWindow()
  local width = 800
  local height = 600
  local offset = 38
  local window = CreateEmptyWindow("nftWindow", "UIParent")
  window:ApplyUIScale(false)
  window:SetExtent(width, height + offset)
  window:AddAnchor("CENTER", "UIParent", "CENTER", 0, 0)
  window:Clickable(true)
  window:Show(false)
  function window:SettingWindowSkin()
    local path = TEXTURE_PATH.DEFAULT
    local width = math.floor(self:GetWidth() + 4602678819172646912)
    local anchorValue
    if width == F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_300) then
      anchorValue = 10
    elseif width == 394 then
      anchorValue = 13
    elseif width == 434 then
      anchorValue = 13
    elseif width == 604 then
      anchorValue = 11
    else
      anchorValue = -20
      X2Util:RaiseLuaCallStack(string.format("invalid width - %d", width))
    end
    local upperCoordsKey, lowerCoords_l_Key, lowerCoords_r_Key
    if width <= 476 then
      upperCoordsKey = "bg_top_small"
      lowerCoords_l_Key = "bg_bottom_small_left"
      lowerCoords_r_Key = "bg_bottom_small_right"
    else
      upperCoordsKey = "bg_top_big"
      lowerCoords_l_Key = "bg_bottom_big_left"
      lowerCoords_r_Key = "bg_bottom_big_right"
    end
    if self.upperTexture == nil then
      self.upperTexture = self:CreateDrawable(path, upperCoordsKey, "background")
      self.upperTexture:AddAnchor("TOPLEFT", self, -anchorValue, -12)
      self.upperTexture:AddAnchor("TOPRIGHT", self, anchorValue, -12)
    end
    if self.lowerTexture_left == nil then
      self.lowerTexture_left = self:CreateDrawable(path, lowerCoords_l_Key, "background")
      self.lowerTexture_left:SetWidth(width / 2 + anchorValue)
      self.lowerTexture_left:AddAnchor("BOTTOMLEFT", self, -anchorValue, 12)
    end
    if self.lowerTexture_right == nil then
      self.lowerTexture_right = self:CreateDrawable(path, lowerCoords_r_Key, "background")
      self.lowerTexture_right:SetWidth(width / 2 + anchorValue)
      self.lowerTexture_right:AddAnchor("BOTTOMRIGHT", self, anchorValue, 12)
    end
    if self.colorTexture == nil then
      self.colorTexture = self:CreateDrawable(path, "modal_bg", "background")
      self.colorTexture:AddAnchor("TOPLEFT", self, -2, 0)
      self.colorTexture:AddAnchor("BOTTOMRIGHT", self, -2, 0)
    end
  end
  local webBrowser = window:CreateChildWidget(baselibLocale.webWidgetName, "webbrowser", 0, true)
  webBrowser:SetExtent(width, height)
  if webBrowserAnchor == nil then
    webBrowserAnchor = "TOP"
  end
  webBrowser:AddAnchor(webBrowserAnchor, window, 0, 0)
  webBrowser:SetEscEvent(true)
  webBrowser:Show(false)
  window.webBrowser = webBrowser
  local titleBar = CreateTitleBar(".titleBar", window)
  titleBar:AddAnchor("TOPLEFT", window, offset, 0)
  window.titleBar = titleBar
  window.titleBar.closeButton:RemoveAllAnchors()
  window.titleBar.closeButton:AddAnchor("TOPRIGHT", window.titleBar, 2, -1)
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
  function window:OnShow()
    self:SettingWindowSkin()
    webBrowser:Show(true)
    if self.ShowProc ~= nil then
      self:ShowProc()
    end
  end
  window:SetHandler("OnShow", window.OnShow)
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
function ClearNFT()
  NFTWindow = nil
end
function OnToggleTestWindow()
  if NFTWindow == nil then
    NFTWindow = createNFTWindow()
    NFTWindow.clearProc = ClearNFT
  end
  NFTWindow.webBrowser:RequestTest("https://mask-test-vmuhc.run.goorm.io/connecting_to_metamask")
  NFTWindow:Show(true)
end
function OnToggleTestWindowToUrl(url)
  if NFTWindow == nil then
    NFTWindow = createNFTWindow()
    NFTWindow.clearProc = ClearNFT
  end
  NFTWindow.webBrowser:RequestTest(url)
  NFTWindow:Show(true)
end
