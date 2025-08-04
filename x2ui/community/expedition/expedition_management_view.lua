function CreateExpdMgmtTab(id, parent)
  local tab = W_TAB.CreateTab(id, parent)
  tab:AddAnchor("TOPLEFT", parent, 0, 0)
  tab:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  local tabTexts = {}
  for i = 1, #EXPEDITION_TAB_MENU_TABLE do
    local tabMenu = EXPEDITION_TAB_MENU_TABLE[i]
    table.insert(tabTexts, tabMenu.text)
  end
  tab:AddTabs(tabTexts)
  parent.tab = tab
end
function CreateWebBrowser(id, wnd)
  local webBrowser = UIParent:CreateWidget(baselibLocale.webWidgetName, id, wnd)
  webBrowser:AddAnchor("TOP", wnd, 0, 5)
  webBrowser:SetExtent(890, 617)
  webBrowser:SetEscEvent(true)
  function webBrowser:OnWheelUp(delta)
    webBrowser:WheelUp()
  end
  webBrowser:SetHandler("OnWheelUp", webBrowser.OnWheelUp)
  function webBrowser:OnWheelDown(delta)
    webBrowser:WheelDown()
  end
  webBrowser:SetHandler("OnWheelDown", webBrowser.OnWheelDown)
  wnd.webBrowser = webBrowser
end
