local repairNotiferValues
local function InitRepairNotifierValues()
  repairNotiferValues = X2:GetCharacterUiData("repairNotiferValues")
  if repairNotiferValues == nil then
    repairNotiferValues = {}
  end
  if repairNotiferValues.confirm == nil then
    repairNotiferValues.confirm = false
  end
end
InitRepairNotifierValues()
local SetViewOfRepairNotifier = function(id, parent)
  local frame = CreateEmptyWindow("repairNotifier", "UIParent")
  frame:Show(false)
  local bg = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, "tooltip_slot", "background")
  bg:SetTextureColor("red")
  bg:AddAnchor("TOPLEFT", frame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  local closeButton = frame:CreateChildWidget("button", "closeButton", 0, true)
  closeButton:AddAnchor("TOPRIGHT", frame, -3, 3)
  closeButton:SetStyle("btn_close_mini")
  frame.iconBtns = {}
  local x = 8
  for i = 1, 5 do
    local button = CreateIconButton(string.format("icons[%d]", i), frame)
    button:Show(false)
    button:SetExtent(ICON_SIZE.APPELLAITON, ICON_SIZE.APPELLAITON)
    button:AddAnchor("LEFT", frame, x, 0)
    x = x + button:GetWidth() + 5
    frame.iconBtns[i] = button
  end
  local offset = 8
  frame:SetHeight(offset * 2 + frame.iconBtns[1]:GetHeight())
  return frame
end
local function CreateRepairNotifier(id, parent)
  local frame = SetViewOfRepairNotifier(id, parent)
  local function SaveRepairNotifierValues()
    X2:SetCharacterUiData("repairNotiferValues", repairNotiferValues)
  end
  local function Confirm()
    frame:Show(false)
    repairNotiferValues.confirm = true
    SaveRepairNotifierValues()
  end
  function frame:OnClick()
    Confirm()
    ADDON:ShowContent(UIC_CHARACTER_INFO, true)
  end
  frame:SetHandler("OnClick", frame.OnClick)
  local function CloseButtonLeftClickFunc()
    Confirm()
  end
  ButtonOnClickHandler(frame.closeButton, CloseButtonLeftClickFunc)
  local function Clear()
    for i = 1, #frame.iconBtns do
      frame.iconBtns[i]:Init()
      frame.iconBtns[i]:Show(false)
    end
  end
  local GetDurabilityInfo = function(slot, info)
    local info = {}
    local durability = X2Equipment:ItemDurability(slot, false)
    if durability == nil then
      info.durability = 1
      info.maxDurability = 1
    else
      info.durability = durability.current
      info.maxDurability = durability.max
    end
  end
  function frame:Update()
    local itemTypes, itemGrades, itemSlots = X2Equipment:DameagedItems(#self.iconBtns, false)
    if itemTypes == nil or #itemTypes == 0 then
      self:Show(false)
      return
    end
    Clear()
    local width = self.closeButton:GetWidth() + 8
    for i = 1, #itemTypes do
      local itemType = itemTypes[i]
      local itemGrade = itemGrades[i]
      self.iconBtns[i]:Show(true)
      local info = X2Equipment:GetEquippedItemTooltipInfo(itemSlots[i], false)
      GetDurabilityInfo(itemSlots[i], info)
      self.iconBtns[i]:SetInfo(info)
      self.iconBtns[i].equipSlot = itemSlots[i]
      width = width + self.iconBtns[i]:GetWidth() + 5
    end
    self:SetWidth(width)
    self:Show(true)
  end
  local AddDameagedEquipmentTooltipFunc = function(widget)
    function widget:OnEnter()
      if widget.equipSlot == nil then
        return
      end
      local info = X2Equipment:GetEquippedItemTooltipInfo(widget.equipSlot, false)
      if info == nil then
        return
      end
      ShowTooltip(info, widget, 1, true)
    end
    widget:SetHandler("OnEnter", widget.OnEnter)
    function widget:OnLeave()
      HideTooltip()
    end
    widget:SetHandler("OnLeave", widget.OnLeave)
  end
  for i = 1, #frame.iconBtns do
    AddDameagedEquipmentTooltipFunc(frame.iconBtns[i])
  end
  local durabilityEvents = {
    UPDATE_DURABILITY_STATUS = function(frame, added, removed)
      if repairNotiferValues.confirm == true and removed then
        return
      end
      if added then
        repairNotiferValues.confirm = false
        SaveRepairNotifierValues()
      end
      frame:Update(added, removed)
    end,
    UNIT_EQUIPMENT_CHANGED = function(frame)
      frame:Update()
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    durabilityEvents[event](this, ...)
  end)
  frame:RegisterEvent("UPDATE_DURABILITY_STATUS")
  frame:RegisterEvent("UNIT_EQUIPMENT_CHANGED")
  return frame
end
local notifier = CreateRepairNotifier("durabilityNotifier", "UIParent")
notifier:AddAnchor("BOTTOMRIGHT", GetRightIconMenuFrame(), "TOPRIGHT", 0, -5)
if repairNotiferValues.confirm == false then
  notifier:Update()
end
