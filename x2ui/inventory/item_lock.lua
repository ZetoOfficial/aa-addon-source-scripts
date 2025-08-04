local lockWnd
function CreateItemLockWnd(id, parent)
  local isShowEquipItemLock = X2Item:IsShowEquipItemLockUI()
  local wnd = CreateWindow(id, parent, "item_lock")
  wnd:AddAnchor("CENTER", "UIParent", 0, 0)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  wnd:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "item_lock"))
  wnd:EnableHidingIsRemove(true)
  wnd:SetCloseOnEscape(true)
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "explan_item_secure")
  }))
  local innerWidth = wnd:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local function CreateItem(id, styleKey, lock, titleText, descText)
    local section = wnd:CreateChildWidget("emptywidget", id, 0, false)
    section:SetWidth(innerWidth)
    local button = section:CreateChildWidget("button", "button", 0, true)
    button:SetStyle(styleKey)
    button:AddAnchor("TOPLEFT", section, 0, 0)
    local offset = 5
    local textWidth = innerWidth - button:GetWidth() - offset
    local textSection = section:CreateChildWidget("emptywidget", "textSection", 0, false)
    textSection:SetWidth(textWidth)
    textSection:AddAnchor("LEFT", button, "RIGHT", offset, 0)
    local titleColor = lock and "lock_item_or_equip_item" or "unlock_item_or_equip_item"
    local title = textSection:CreateChildWidget("label", "title", 0, true)
    title:SetAutoResize(true)
    title:SetHeight(FONT_SIZE.LARGE)
    title.style:SetFontSize(FONT_SIZE.LARGE)
    title.style:SetColorByKey(titleColor)
    title:SetText(titleText)
    title:AddAnchor("TOPLEFT", textSection, 0, 0)
    local desc = textSection:CreateChildWidget("textbox", "desc", 0, true)
    desc:SetExtent(textWidth, FONT_SIZE.MIDDLE)
    desc.style:SetColorByKey("default")
    desc.style:SetAlign(ALIGN_LEFT)
    desc:SetAutoResize(true)
    desc:SetText(descText)
    desc:AddAnchor("TOPLEFT", title, "BOTTOMLEFT", 0, 5)
    local _, textHeight = F_LAYOUT.GetExtentWidgets(title, desc)
    textSection:SetHeight(textHeight)
    local buttonHeight = button:GetHeight()
    local height = textHeight < buttonHeight and buttonHeight or textHeight
    section:SetHeight(height)
    return section
  end
  local function ShowDialog(lock)
    local key = lock and "lock_equip" or "unlock_equip"
    local function DialogHandler(wnd)
      wnd:SetTitle(GetUIText(INVEN_TEXT, key))
      local delayMin = X2Item:GetSecurityUnlockDelayTime()
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, key, F_COLOR.GetColor("red"), tostring(delayMin / 60))
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      function wnd:OkProc()
        if lock then
          X2Equipment:SecurityLock()
        else
          X2Equipment:SecurityUnlock()
        end
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, wnd:GetId())
  end
  local offset = 5
  local lockItemSection = CreateItem("lockItemSection", "lock_item", true, GetUIText(WINDOW_TITLE_TEXT, "item_lock"), GetUIText(INVEN_TEXT, "lock_item_desc"))
  wnd:RegisterStack(lockItemSection, 20)
  local LockItemLeftClickFunc = function()
    X2Item:EnterSecurityLockMode()
  end
  ButtonOnClickHandler(lockItemSection.button, LockItemLeftClickFunc)
  if isShowEquipItemLock == true then
    local lockEquipItemSection = CreateItem("lockEquipItemSection", "lock_equip_item", true, GetUIText(COMMON_TEXT, "inventory_lock_equip_item"), GetUIText(INVEN_TEXT, "lock_equip_desc"))
    wnd:RegisterStack(lockEquipItemSection, 3)
    local function LockEquipItemLeftClickFunc()
      ShowDialog(true)
    end
    ButtonOnClickHandler(lockEquipItemSection.button, LockEquipItemLeftClickFunc)
  end
  local unlockItemSection = CreateItem("unlockItemSection", "unlock_item", false, GetUIText(INVEN_TEXT, "unlock_item"), GetUIText(INVEN_TEXT, "unlock_item_desc"))
  wnd:RegisterStack(unlockItemSection, isShowEquipItemLock and 25 or 15)
  local UnlockItemLeftClickFunc = function()
    X2Item:EnterSecurityUnlockMode()
  end
  ButtonOnClickHandler(unlockItemSection.button, UnlockItemLeftClickFunc)
  if isShowEquipItemLock == true then
    local unlockEquipItemSection = CreateItem("unlockEquipItemSection", "unlock_equip_item", false, GetUIText(INVEN_TEXT, "unlock_equip"), GetUIText(INVEN_TEXT, "unlock_equip_desc"))
    wnd:RegisterStack(unlockEquipItemSection, 3)
    local function UnlockEquipItemLeftClickFunc()
      ShowDialog(false)
    end
    ButtonOnClickHandler(unlockEquipItemSection.button, UnlockEquipItemLeftClickFunc)
  end
  local function OnHide()
    if X2Item:IsInSecurityLockMode() then
      X2Item:LeaveSecurityLockMode()
    elseif X2Item:IsInSecurityUnlockMode() then
      X2Item:LeaveSecurityUnlockMode()
    end
    lockWnd = nil
  end
  wnd:SetHandler("OnHide", OnHide)
  wnd:ApplyAutoHeightByStack()
  return wnd
end
function ToggleItemLockWindow(isShow)
  if isShow == nil then
    isShow = lockWnd == nil and true or not lockWnd:IsVisible()
  end
  if lockWnd == nil then
    lockWnd = CreateItemLockWnd("itemLockWnd", "UIParent")
  end
  lockWnd:Show(isShow)
end
ADDON:RegisterContentTriggerFunc(UIC_ITEM_LOCK, ToggleItemLockWindow)
