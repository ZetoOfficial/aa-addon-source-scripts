local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
function CreateQuestList(id, parent)
  local window = CreateWindow(id, parent)
  function window:MakeOriginWindowPos()
    if window == nil then
      return
    end
    window:RemoveAllAnchors()
    window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680), 515)
    window:AddAnchor("CENTER", parent, 0, 0)
  end
  window:MakeOriginWindowPos()
  window:SetTitle(locale.questContext.list)
  window:SetSounds("quest_context_list")
  AddUISaveHandlerByKey("questList", window)
  local tab = W_TAB.CreateTab("tab", window)
  tab:RemoveAllAnchors()
  tab:SetWidth(260)
  tab:AddAnchor("TOPLEFT", window, sideMargin, titleMargin)
  tab:AddAnchor("BOTTOMLEFT", window, sideMargin, -sideMargin)
  local tabTexts = {}
  for i = 1, #locale.questContext.tabText do
    tabTexts[#tabTexts + 1] = locale.questContext.tabText[i]
  end
  tab:AddTabs(tabTexts)
  CreateProgressTabWindow(tab.window[1])
  CreateMainQuestTabWindow(tab.window[2])
  local icon = window:CreateDrawable(TEXTURE_PATH.HUD_TEXT, "everyday_n_small", "overlay")
  icon:AddAnchor("TOPRIGHT", tab.selectedButton[2], 0, 0)
  icon:SetVisible(false)
  window.alarmIcon = icon
  maintabshow = tab.window[2]
  function maintabshow:OnShow()
    if window.alarmIcon:IsVisible() then
      window.alarmIcon:Show(false)
    end
  end
  maintabshow:SetHandler("OnShow", maintabshow.OnShow)
  return window
end
questContext.contextListBack = CreateQuestList("questContext.contextListBack", "UIParent")
