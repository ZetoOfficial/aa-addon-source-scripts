local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local CreateRankingContents = function(parent, tabCodes)
  local contents = {}
  for i = 1, #tabCodes do
    local code = tabCodes[i]
    local content = CreateRankTab(parent, code, i)
    contents[i] = content
  end
  return contents
end
function SetViewOfRankWindow(id, parent)
  local frame = CreateWindow(id, parent)
  frame:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800), 742)
  frame:SetTitle(locale.ranking.title)
  frame:SetSounds("ranking")
  frame:SetCloseOnEscape(true, true)
  local tabInfos = {}
  local tabCodes = {}
  local allTabs = X2Rank:GetRankTabCodes()
  for i = 1, #allTabs do
    local tabInfo = allTabs[i]
    table.insert(tabCodes, tabInfo.tabCode)
    if tabInfo.tabIconKey == "" then
      table.insert(tabInfos, {
        tabName = GetUIText(COMMON_TEXT, tabInfo.tabCode),
        defaultTab = true
      })
    else
      table.insert(tabInfos, {
        buttonStyle = {
          drawableType = "drawable",
          path = TEXTURE_PATH.RANKING_TAB,
          coordsKey = tabInfo.tabIconKey
        },
        tooltip = GetUIText(COMMON_TEXT, tabInfo.tabCode)
      })
    end
  end
  local tab = W_TAB.CreateImageTab("tab", frame)
  tab:AddAnchor("TOPLEFT", frame, MARGIN.WINDOW_SIDE, MARGIN.WINDOW_TITLE)
  tab:AddAnchor("BOTTOMRIGHT", frame, -MARGIN.WINDOW_SIDE, -MARGIN.WINDOW_SIDE)
  tab:AddTabs(tabInfos)
  local contents = CreateRankingContents(frame, tabCodes)
  for i = 1, #contents do
    contents[i]:AddAnchor("TOPLEFT", frame, sideMargin, titleMargin + sideMargin * 4609434218613702656)
    contents[i]:AddAnchor("BOTTOMRIGHT", frame, -sideMargin, -sideMargin)
    contents[i]:Show(false)
  end
  local seasonButton = frame:CreateChildWidget("button", "seasonButton ", 0, false)
  seasonButton:SetText(locale.ranking.preseasonRank)
  seasonButton:AddAnchor("RIGHT", frame, 0, 0)
  seasonButton:SetStyle("text_default")
  seasonButton:AddAnchor("BOTTOMRIGHT", frame, -sideMargin, -16)
  frame.tab = tab
  frame.contents = contents
  frame.content = contents[1]
  frame.seasonButton = seasonButton
  return frame
end
