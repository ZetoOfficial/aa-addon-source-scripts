local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
function CreateChronicleBook(id, parent)
  local window = CreateWindow(id, parent)
  function window:MakeOriginWindowPos()
    if window == nil then
      return
    end
    window:RemoveAllAnchors()
    window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900), 684)
    window:AddAnchor("CENTER", parent, 0, 0)
  end
  window:MakeOriginWindowPos()
  window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_book_title"))
  window:SetSounds("quest_context_list")
  AddUISaveHandlerByKey("sagaBook", window)
  local tab = W_TAB.CreateTab("tab", window)
  tab:AddAnchor("TOPLEFT", window, sideMargin, titleMargin + 5)
  tab:AddAnchor("BOTTOMLEFT", window, sideMargin, -sideMargin)
  local tabs = {
    X2Locale:LocalizeUiText(COMMON_TEXT, "chronicle_book_tab_story")
  }
  tab:AddTabs(tabs)
  window.chronicleTab, window.journalFrame = CreateChronicleStoryTabWindow(tab.window[1])
  if window.journalFrame ~= nil then
    window.journalFrame:AddAnchor("TOPLEFT", tab.window[1], 435, 15)
  end
  function UpdateJournalView(category, qtype, reset)
    if window.journalFrame ~= nil and window.journalFrame.journal ~= nil then
      window.journalFrame.journal:UpdateJournalInfo(category, qtype, reset)
    end
  end
  window.chronicleTab:SetUpdateJournalFunc(UpdateJournalView)
  function window:OpenChronicleTabList(mainKey, depth, key)
    self.chronicleTab:OpenList(mainKey, depth, key)
  end
  window.journalFrame.journal:InitJournal()
  return window
end
