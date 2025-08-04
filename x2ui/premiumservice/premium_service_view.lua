function SetViewOfPremiumServiceFrame(id, parent)
  local maxGrade = X2PremiumService:GetPremiumMaxGrade()
  local showPointBar = maxGrade > PG_PREMIUM_1
  local showPcbangBenefit = X2PremiumService:UsePcbangBuff()
  local windowWidth = 0
  if maxGrade > PG_PREMIUM_5 then
    windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900)
  else
    windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680)
  end
  local window = CreateWindow(id, parent, "premium_service")
  window:SetCloseOnEscape(true, true)
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "premium_service"))
  window:SetWidth(windowWidth)
  local tab
  local tabButtonHeight = 0
  local progressOffset = 42
  if showPcbangBenefit then
    local textTable = {
      GetUIText(PREMIUM_TEXT, "premium_service"),
      GetUIText(COMMON_TEXT, "pcbang")
    }
    local outsideTab = W_TAB.CreateTab("outsideTab", window)
    outsideTab:AddTabs(textTable)
    tabButtonHeight = outsideTab.selectedButton[1]:GetHeight()
    tab = outsideTab.window[1]:CreateChildWidget("tab", "tab", 0, false)
    tab:AddAnchor("TOPLEFT", outsideTab, 0, tabButtonHeight + MARGIN.WINDOW_SIDE)
    tab:AddAnchor("BOTTOMRIGHT", outsideTab, 0, 0)
    window.tab = tab
    tab:AddSimpleTab(locale.common.buy)
    tab:AddSimpleTab(locale.premium.benefit)
    local bg = CreateContentBackground(tab, "TYPE2", "brown")
    bg:SetExtent(tab:GetWidth(), 40)
    bg:AddAnchor("TOPLEFT", outsideTab, 0, tabButtonHeight + MARGIN.WINDOW_SIDE / 2)
    tab.bg = bg
    local tabCount = 2
    for i = 1, tabCount do
      ApplyButtonSkin(tab.selectedButton[i], BUTTON_CONTENTS.INGAMESHOP_SUB_MENU_SELECTED)
      tab.selectedButton[i]:SetAutoResize(true)
      ApplyButtonSkin(tab.unselectedButton[i], BUTTON_CONTENTS.INGAMESHOP_SUB_MENU_UNSELECTED)
      tab.unselectedButton[i]:SetAutoResize(true)
    end
    tab:SetGap(25)
    tab:SetOffset(15)
    for j = 1, tabCount - 1 do
      local seperateLabel = tab:CreateChildWidget("label", "seperateLabel", j, false)
      seperateLabel:SetWidth(20)
      seperateLabel:SetText("|")
      seperateLabel:SetHeight(FONT_SIZE.MIDDLE)
      seperateLabel:AddAnchor("LEFT", tab.selectedButton[j], "RIGHT", 0, 0)
      seperateLabel.style:SetColorByKey("middle_title")
    end
    if X2Player:GetUIScreenState() ~= SCREEN_CHARACTER_SELECT and showPointBar then
      local progressbar = CreatePremiumPointStatusBar("progressbar", outsideTab.window[1], bg)
      progressbar:AddAnchor("TOP", bg, "BOTTOM", 0, 7)
      window.progressbar = progressbar
    end
    function tab:AnchorContent(content)
      local offsetY = tab.bg:GetHeight() + MARGIN.WINDOW_SIDE
      local anchorTarget = window.outsideTab.window[1]
      if window.progressbar ~= nil then
        anchorTarget = window.progressbar
        offsetY = window.progressbar:GetHeight() + progressOffset
      end
      content:AddAnchor("TOP", anchorTarget, 0, offsetY)
    end
    CreatePremiumPurchaseTab(tab.window[1], window)
    CreateBenefitTab(tab.window[2])
    CreatePremiumPcbangTab(outsideTab.window[2])
  else
    local textTable = {
      locale.premium.benefit,
      locale.common.buy
    }
    tab = W_TAB.CreateTab("tab", window)
    tab:AddTabs(textTable)
    tabButtonHeight = tab.selectedButton[1]:GetHeight()
    if X2Player:GetUIScreenState() ~= SCREEN_CHARACTER_SELECT and showPointBar then
      local progressbar = CreatePremiumPointStatusBar("progressbar", window)
      progressbar:AddAnchor("TOP", tab, 0, tabButtonHeight + MARGIN.WINDOW_SIDE)
      window.progressbar = progressbar
    end
    function tab:AnchorContent(content)
      local offsetY = MARGIN.WINDOW_SIDE
      local anchorTarget = content:GetParent()
      if window.progressbar ~= nil then
        anchorTarget = window.progressbar
        offsetY = window.progressbar:GetHeight() + progressOffset
      end
      content:AddAnchor("TOP", anchorTarget, 0, offsetY)
    end
    CreatePremiumPurchaseTab(tab.window[2], window)
    CreateBenefitTab(tab.window[1])
  end
  local label = window:CreateChildWidget("label", "endtimelabel", 0, true)
  label:SetHeight(FONT_SIZE.LARGE)
  label:SetAutoResize(true)
  label.style:SetFontSize(FONT_SIZE.LARGE)
  label.style:SetColorByKey("red")
  label:AddAnchor("TOPRIGHT", window, -MARGIN.WINDOW_SIDE, 58)
  function label:OnUpdate()
    local premiumService = X2PremiumService:IsPremiumService()
    local endTime = X2PremiumService:GetPremiumSeviceEndTime()
    if not premiumService or endTime == nil then
      return
    end
    label:SetText(premiumServiceLocale.GetDateToPremiumServiceFormat(endTime.payEnd))
  end
  label:OnUpdate()
  local modalLoadingWindow = CreateLoadingTextureSet(window)
  modalLoadingWindow:AddAnchor("TOPLEFT", window, -1, MARGIN.WINDOW_TITLE)
  modalLoadingWindow:AddAnchor("BOTTOMRIGHT", window, 1, 0)
  function window:GetContentHeight()
    local height = MARGIN.WINDOW_TITLE + tabButtonHeight + 30
    if showPcbangBenefit then
      height = height + tab.bg:GetHeight() + 7
    else
      height = height + 10
    end
    local tabHeight = 0
    for i = 1, #tab.window do
      if tabHeight < tab.window[i]:GetContentHeight() then
        tabHeight = tab.window[i]:GetContentHeight()
      end
    end
    if window.progressbar ~= nil then
      height = height + window.progressbar:GetHeight() + progressOffset
    end
    return height + tabHeight
  end
  return window
end
