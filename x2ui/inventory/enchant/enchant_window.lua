local featureSet = X2Player:GetFeatureSet()
local ENCHANT_PAGE_KEY = {
  "grade",
  "socket",
  "gem",
  "evolving",
  "refurbishment",
  "smelting",
  "awaken"
}
local ENCHANT_PAGE_ACTIVE_STATUS = {
  [ENCHANT_PAGE_KEY[1]] = featureSet.itemGradeEnchant,
  [ENCHANT_PAGE_KEY[2]] = true,
  [ENCHANT_PAGE_KEY[3]] = true,
  [ENCHANT_PAGE_KEY[4]] = featureSet.itemEvolving,
  [ENCHANT_PAGE_KEY[5]] = featureSet.itemCapScale,
  [ENCHANT_PAGE_KEY[6]] = featureSet.itemSmelting,
  [ENCHANT_PAGE_KEY[7]] = featureSet.itemChangeMapping
}
local ENCHANT_PAGE_NUM = {}
for i, v in ipairs(ENCHANT_PAGE_KEY) do
  if ENCHANT_PAGE_ACTIVE_STATUS[v] then
    ENCHANT_PAGE_NUM[#ENCHANT_PAGE_NUM + 1] = v
  end
end
function GetEnchantTabIndex(key)
  for i, v in ipairs(ENCHANT_PAGE_NUM) do
    if v == key then
      return i
    end
  end
  return -1
end
local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local function CreateEnchantWindow(id, parent)
  local extent, anchor, text
  local window = CreateWindow(id, parent, "enchant")
  window:Show(false)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_510), inventoryLocale.enchantWindowHeight)
  window:AddAnchor("CENTER", parent, 0, 0)
  window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "enchant"))
  window:SetSounds("item_enchant")
  local OnHide = function()
    X2ItemEnchant:LeaveItemEnchantMode()
  end
  window:SetHandler("OnHide", OnHide)
  window:SetHandler("OnRestricted", OnHide)
  local tab = W_TAB.CreateImageTab("tab", window)
  tab:AddAnchor("TOPLEFT", window, sideMargin, titleMargin)
  tab:AddAnchor("BOTTOMRIGHT", window, -sideMargin, 0)
  local tabInfos = {
    grade = {
      tooltip = GetUIText(COMMON_TEXT, "grade_enchant"),
      buttonStyle = BUTTON_CONTENTS.ENCHANT_TAB_GRADE
    },
    socket = {
      tooltip = GetUIText(COMMON_TEXT, "socket"),
      buttonStyle = BUTTON_CONTENTS.ENCHANT_TAB_SOCKET
    },
    gem = {
      tooltip = GetUIText(COMMON_TEXT, "gem_enchant"),
      buttonStyle = BUTTON_CONTENTS.ENCHANT_TAB_GEM
    },
    evolving = {
      tooltip = GetUIText(COMMON_TEXT, "evolving"),
      buttonStyle = BUTTON_CONTENTS.ENCHANT_TAB_EVOLVING
    },
    refurbishment = {
      tooltip = GetUIText(COMMON_TEXT, "item_scale"),
      buttonStyle = BUTTON_CONTENTS.ENCHANT_TAB_SCALE
    },
    smelting = {
      tooltip = GetCommonText("smelting"),
      buttonStyle = BUTTON_CONTENTS.ENCHANT_TAB_SMELTING
    },
    awaken = {
      tooltip = GetCommonText("awaken"),
      buttonStyle = BUTTON_CONTENTS.ENCHANT_TAB_AWAKEN
    }
  }
  local acitveTabInfos = {}
  for i, v in ipairs(ENCHANT_PAGE_NUM) do
    if v then
      acitveTabInfos[#acitveTabInfos + 1] = tabInfos[v]
    end
  end
  tab:AddTabs(acitveTabInfos)
  if ENCHANT_PAGE_ACTIVE_STATUS.grade then
    CreateEnchantGradeWindow(window.tab.window[GetEnchantTabIndex("grade")])
  end
  CreateSocketEnchantWindow(window.tab.window[GetEnchantTabIndex("socket")])
  CreateGemEnchantWindow(window.tab.window[GetEnchantTabIndex("gem")])
  if ENCHANT_PAGE_ACTIVE_STATUS.evolving then
    CreateEvolvingEnchantWindow(window.tab.window[GetEnchantTabIndex("evolving")])
  end
  if ENCHANT_PAGE_ACTIVE_STATUS.refurbishment then
    CreateRefurbishmentWindow(window.tab.window[GetEnchantTabIndex("refurbishment")])
  end
  if ENCHANT_PAGE_ACTIVE_STATUS.smelting then
    CreateSmeltWindow(window.tab.window[GetEnchantTabIndex("smelting")])
  end
  if ENCHANT_PAGE_ACTIVE_STATUS.awaken then
    CreateAwakenWindow(window.tab.window[GetEnchantTabIndex("awaken")])
  end
  function tab:OnTabChangedProc(selected)
    if selected == GetEnchantTabIndex("grade") then
      X2ItemEnchant:SwitchItemEnchantGradeMode()
    elseif selected == GetEnchantTabIndex("socket") then
      if window.isEnterMode then
        window.isEnterMode = false
        return
      end
      X2ItemEnchant:SwitchItemEnchantSocketInsertMode()
    elseif selected == GetEnchantTabIndex("gem") then
      X2ItemEnchant:SwitchItemEnchantGemMode()
    elseif selected == GetEnchantTabIndex("evolving") then
      if window.isEnterMode then
        window.isEnterMode = false
        return
      end
      X2ItemEnchant:SwitchItemEnchantEvolvingMode()
    elseif selected == GetEnchantTabIndex("refurbishment") then
      X2ItemEnchant:SwitchItemRefurbishmentMode()
    elseif selected == GetEnchantTabIndex("smelting") then
      X2ItemEnchant:SwitchItemSmeltingMode()
    elseif selected == GetEnchantTabIndex("awaken") then
      X2ItemEnchant:SwitchItemAwakenMode()
    end
  end
  function window:SelectMode(mode)
    if mode == "grade" then
      window.tab.window[GetEnchantTabIndex("grade")]:SlotAllUpdate(false)
    elseif mode == "socket_insert" then
      window.tab.window[GetEnchantTabIndex("socket")].tabSubMenu.subMenuButtons[1]:OnClick()
      window.tab.window[GetEnchantTabIndex("socket")]:SlotAllUpdate(false)
    elseif mode == "socket_remove" then
      window.tab.window[GetEnchantTabIndex("socket")].tabSubMenu.subMenuButtons[2]:OnClick()
      window.tab.window[GetEnchantTabIndex("socket")]:SlotAllUpdate(false)
    elseif mode == "socket_extract" then
      window.tab.window[GetEnchantTabIndex("socket")].tabSubMenu.subMenuButtons[3]:OnClick()
      window.tab.window[GetEnchantTabIndex("socket")]:SlotAllUpdate(false)
    elseif mode == "socket_upgrade" then
      window.tab.window[GetEnchantTabIndex("socket")].tabSubMenu.subMenuButtons[4]:OnClick()
      window.tab.window[GetEnchantTabIndex("socket")]:SlotAllUpdate(false)
    elseif mode == "gem" then
      window.tab.window[GetEnchantTabIndex("gem")]:SlotAllUpdate(false)
    elseif mode == "evolving" then
      if ENCHANT_PAGE_ACTIVE_STATUS.evolving then
        window.tab.window[GetEnchantTabIndex("evolving")].tabSubMenu.subMenuButtons[1]:OnClick()
        window.tab.window[GetEnchantTabIndex("evolving")]:SlotAllUpdate(false)
      end
    elseif mode == "evolving_re_roll" then
      if ENCHANT_PAGE_ACTIVE_STATUS.evolving and featureSet.itemEvolvingReRoll then
        window.tab.window[GetEnchantTabIndex("evolving")].tabSubMenu.subMenuButtons[2]:OnClick()
        window.tab.window[GetEnchantTabIndex("evolving")]:SlotAllUpdate(false)
      end
    elseif mode == "element" then
      if ENCHANT_PAGE_ACTIVE_STATUS.evolving then
        window.tab.window[GetEnchantTabIndex("evolving")].tabSubMenu.subMenuButtons[3]:OnClick()
        window.tab.window[GetEnchantTabIndex("evolving")]:SlotAllUpdate(false)
      end
    elseif mode == "refurbishment" then
      if ENCHANT_PAGE_ACTIVE_STATUS.refurbishment then
        window.tab.window[GetEnchantTabIndex("refurbishment")]:SlotAllUpdate(false)
      end
    elseif mode == "smelting" then
      if ENCHANT_PAGE_ACTIVE_STATUS.smelting then
        window.tab.window[GetEnchantTabIndex("smelting")]:SlotAllUpdate(false)
        if window.tab.window[GetEnchantTabIndex("smelting")].spinnerWnd ~= nil then
          window.tab.window[GetEnchantTabIndex("smelting")].spinnerWnd:SetValue(1)
        end
      end
    elseif mode == "awaken" and ENCHANT_PAGE_ACTIVE_STATUS.awaken then
      window.tab.window[GetEnchantTabIndex("awaken")]:SlotAllUpdate(false)
    end
  end
  local function UnlockAllTab()
    for i = 1, #window.tab.window do
      window.tab:EnableTab(i, true)
    end
  end
  local function SelectTab(mode)
    if mode == "grade" then
      window.tab:SelectTab(GetEnchantTabIndex("grade"))
    elseif mode == "socket_insert" or mode == "socket_remove" or mode == "socket_extract" or mode == "socket_upgrade" then
      if mode == "socket_extract" and not featureSet.socketExtract then
        return false
      end
      if mode == "socket_upgrade" and not featureSet.socketChange then
        return false
      end
      window.isEnterMode = true
      window.tab:SelectTab(GetEnchantTabIndex("socket"))
    elseif mode == "gem" then
      window.tab:SelectTab(GetEnchantTabIndex("gem"))
    elseif mode == "evolving" then
      if not ENCHANT_PAGE_ACTIVE_STATUS.evolving then
        return false
      end
      window.tab:SelectTab(GetEnchantTabIndex("evolving"))
    elseif mode == "evolving_re_roll" then
      if not ENCHANT_PAGE_ACTIVE_STATUS.evolving or not featureSet.itemEvolvingReRoll then
        return false
      end
      window.isEnterMode = true
      window.tab:SelectTab(GetEnchantTabIndex("evolving"))
    elseif mode == "refurbishment" then
      if not ENCHANT_PAGE_ACTIVE_STATUS.refurbishment then
        return false
      end
      window.tab:SelectTab(GetEnchantTabIndex("refurbishment"))
    elseif mode == "smelting" then
      if not ENCHANT_PAGE_ACTIVE_STATUS.smelting then
        return false
      end
      window.tab:SelectTab(GetEnchantTabIndex("smelting"))
    elseif mode == "awaken" then
      window.tab:SelectTab(GetEnchantTabIndex("awaken"))
    end
    return true
  end
  local events = {
    LEFT_LOADING = function()
      window:Show(false)
    end,
    ENTER_ENCHANT_ITEM_MODE = function(mode)
      local success = SelectTab(mode)
      if not success then
        UIParent:DevLog(string.format("failed select tab, mode: %s", mode))
        window:Show(false)
        return
      end
      window:SelectMode(mode)
    end,
    SWITCH_ENCHANT_ITEM_MODE = function(mode)
      window:SelectMode(mode)
    end,
    LEAVE_ENCHANT_ITEM_MODE = function()
      for i = 1, #window.tab.window do
        window.tab.window[i]:SlotAllUpdate(false)
      end
      window.tab.window[GetEnchantTabIndex("socket")]:UnlockSubMenu()
      UnlockAllTab()
      window:Show(false)
    end,
    UPDATE_ENCHANT_ITEM_MODE = function(isExcutable, isLock)
      local function GetVisibleTabWindow()
        for i = 1, #window.tab.window do
          if window.tab.window[i]:IsVisible() then
            return window.tab.window[i]
          end
        end
      end
      GetVisibleTabWindow():SlotAllUpdate(isExcutable, isLock)
      if not isLock then
        window.tab.window[GetEnchantTabIndex("socket")]:UnlockSubMenu()
        UnlockAllTab()
      end
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
local enchantWnd = CreateEnchantWindow("enchantWnd", "UIParent")
local function ToggleEnchantWindow(show, datas)
  if show == nil then
    show = not enchantWnd:IsVisible()
  end
  enchantWnd:Show(show)
  if enchantWnd:IsVisible() and datas ~= nil and datas.openByLeftClicked == true then
    X2ItemEnchant:EnterItemEnchantMode()
  end
end
ADDON:RegisterContentTriggerFunc(UIC_ENCHANT, ToggleEnchantWindow)
function GetEnchantSelectedTab()
  return enchantWnd.tab:GetSelectedTab()
end
function AttachEnchantWindow(widget, from, to, offsetX, offsetY)
  widget:AddAnchor(from, enchantWnd, to, offsetX, offsetY)
end
function LockUnvisibleTab()
  if enchantWnd == nil then
    return
  end
  for i = 1, #enchantWnd.tab.window do
    if not enchantWnd.tab.window[i]:IsVisible() then
      enchantWnd.tab:EnableTab(i, false)
    end
  end
end
