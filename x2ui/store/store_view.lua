local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local function CreateSearchFrame(window)
  local frame = window:CreateChildWidget("emptywidget", "searchFrame", 0, true)
  frame:AddAnchor("TOP", window, 0, titleMargin)
  local leaveSearchButton = frame:CreateChildWidget("button", "leaveSearchButton", 0, true)
  ApplyButtonSkin(leaveSearchButton, BUTTON_STYLE.RESET_BIG)
  leaveSearchButton:AddAnchor("RIGHT", frame, 0, 0)
  frame:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600) - sideMargin * 2, leaveSearchButton:GetHeight())
  local matchWordCheckBox = CreateCheckButton("matchWordCheckBox", frame, {
    textData = {
      text = locale.auction.matchWord
    }
  })
  matchWordCheckBox:AddAnchor("LEFT", frame, 0, 0)
  frame.matchWordCheckBox = matchWordCheckBox
  local searchButton = frame:CreateChildWidget("button", "searchButton", 0, true)
  searchButton:SetText(GetUIText(COMMON_TEXT, "search"))
  searchButton:SetStyle("text_default")
  searchButton:AddAnchor("RIGHT", leaveSearchButton, "LEFT", -2, 0)
  local editbox = W_CTRL.CreateAutocomplete("editbox", frame)
  editbox:SetAutocomplete("store", "")
  editbox:AddAnchor("LEFT", matchWordCheckBox.textButton, "RIGHT", 15, 0)
  editbox:AddAnchor("RIGHT", searchButton, "LEFT", -4, 0)
  editbox:CreateGuideText(locale.auction.guideText, ALIGN_LEFT, EDITBOX_GUIDE_INSET)
  function frame:Init()
    editbox.selector:SetText("")
    matchWordCheckBox:SetChecked(false)
  end
  function frame:EnableChagened(enable)
    leaveSearchButton:Enable(enable)
    matchWordCheckBox:SetEnableCheckButton(enable)
    matchWordCheckBox.textButton:Enable(enable)
    searchButton:Enable(enable)
    editbox:Enable(enable, true)
  end
  return frame
end
function SetViewOfStoreFrame(id, parent)
  local window = CreateWindow(id, parent, "store")
  window:AddAnchor("LEFT", "UIParent", 10, 0)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600), 720)
  window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "store"))
  window:SetSounds("store")
  local cmdWindow = CreateCMDWindow("cmdWindow", window)
  window.cmdWindow = cmdWindow
  local searchFrame = CreateSearchFrame(window)
  window.searchFrame = searchFrame
  searchFrame:EnableChagened(true)
  local tabTexts = {
    locale.common.buy,
    locale.store.sellAll,
    locale.store.reBuyList
  }
  local tab = W_TAB.CreateTab("tab", window)
  tab:RemoveAllAnchors()
  tab:AddAnchor("TOPLEFT", window, sideMargin, titleMargin + searchFrame:GetHeight() + 2)
  tab:AddAnchor("BOTTOMRIGHT", cmdWindow, "TOPRIGHT", 0, -sideMargin / 2)
  tab:AddTabs(tabTexts)
  CreateStoreBuyFrame(tab.window[1], cmdWindow, searchFrame)
  CreateStoreSellFrame(tab.window[2], cmdWindow)
  CreateStoreRebuyFrame(tab.window[3], cmdWindow)
  return window
end
