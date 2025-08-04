local SafeNumToStr = function(a)
  if type(a) == "number" then
    return X2Util:NumberToString(a)
  end
  return a
end
local function SubNum(left, right)
  left = SafeNumToStr(left)
  right = SafeNumToStr(right)
  return X2Util:StrNumericSub(left, right)
end
local repairWindow
local SetViewOfRepairWindow = function()
  local window = CreateWindow("repairWindow", "UIParent", "item_repair")
  window:RemoveAllAnchors()
  window:EnableHidingIsRemove(true)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_300), 400)
  window:SetTitle(GetUIText(REPAIR_TEXT, "ui_title"))
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  local function CreatePart(id, titleStr, buttonStr, imageKey, imageOffset)
    local contentWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
    local partFrame = window:CreateChildWidget("emptywidget", id, 0, true)
    partFrame:SetWidth(contentWidth)
    local title = partFrame:CreateChildWidget("label", "title", 0, true)
    title:SetAutoResize(true)
    title:SetHeight(FONT_SIZE.LARGE)
    title.style:SetFontSize(FONT_SIZE.LARGE)
    title.style:SetColorByKey("title")
    title:AddAnchor("TOPLEFT", partFrame, 0, 0)
    title:SetText(titleStr)
    local decoImg = partFrame:CreateDrawable(TEXTURE_PATH.REPAIR, imageKey, "background")
    decoImg:AddAnchor("RIGHT", partFrame, imageOffset, 0)
    local button = partFrame:CreateChildWidget("button", "button", 0, true)
    button:SetText(buttonStr)
    button:AddAnchor("BOTTOM", partFrame, 0, 0)
    button:SetStyle("text_default")
    return partFrame
  end
  local str = GetUIText(REPAIR_TEXT, "single_repair")
  local selectionRepairFrame = CreatePart("selectionRepairFrame", str, str, "part_repair", 0)
  selectionRepairFrame:AddAnchor("TOP", window, 0, MARGIN.WINDOW_TITLE)
  local offset = 10
  local width = 150
  local desc = selectionRepairFrame:CreateChildWidget("textbox", "desc", 0, true)
  desc:SetWidth(width)
  desc:SetText(GetUIText(REPAIR_TEXT, "part_repair_desc"))
  desc:SetAutoResize(true)
  desc.style:SetAlign(ALIGN_LEFT)
  desc:AddAnchor("TOPLEFT", selectionRepairFrame.title, "BOTTOMLEFT", 0, offset)
  desc.style:SetColorByKey("default")
  local _, h = F_LAYOUT.GetExtentWidgets(selectionRepairFrame.title, desc)
  selectionRepairFrame:SetHeight(h + selectionRepairFrame.button:GetHeight() + MARGIN.WINDOW_SIDE)
  local line = CreateLine(selectionRepairFrame, "TYPE1")
  line:AddAnchor("TOPLEFT", selectionRepairFrame, "BOTTOMLEFT", 0, offset)
  line:AddAnchor("TOPRIGHT", selectionRepairFrame, "BOTTOMRIGHT", 0, offset)
  local totalRepairFrame = CreatePart("totalRepairFrame", GetUIText(REPAIR_TEXT, "equipment_all_repair"), GetUIText(REPAIR_TEXT, "equipment_repair"), "all_repair", 35)
  totalRepairFrame:AddAnchor("TOPLEFT", line, "BOTTOMLEFT", 0, offset)
  local repairCostTitle = totalRepairFrame:CreateChildWidget("label", "repairCostTitle", 0, true)
  repairCostTitle:SetExtent(width, FONT_SIZE.MIDDLE)
  repairCostTitle.style:SetAlign(ALIGN_LEFT)
  repairCostTitle.style:SetColorByKey("title")
  repairCostTitle:SetText(GetUIText(REPAIR_TEXT, "repair_cost"))
  repairCostTitle:AddAnchor("TOPLEFT", totalRepairFrame.title, "BOTTOMLEFT", 0, offset)
  local valueboxWidth = 165
  local repairCost = W_MODULE:Create("repairCost", totalRepairFrame, W_MODULE.TYPES.VALUE_BOX, {
    [W_MODULE.ATTRIBUTE.TYPE] = "cost",
    [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
    [W_MODULE.ATTRIBUTE.VALUE] = 0
  }, {
    [W_MODULE.ATTRIBUTE.WIDTH] = valueboxWidth,
    [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false
  })
  repairCost:AddAnchor("TOPLEFT", repairCostTitle, "BOTTOMLEFT", 0, 4)
  totalRepairFrame.repairCost = repairCost
  local leftMoneyTitle = totalRepairFrame:CreateChildWidget("label", "leftMoneyTitle", 0, true)
  leftMoneyTitle:SetExtent(width, FONT_SIZE.MIDDLE)
  leftMoneyTitle.style:SetAlign(ALIGN_LEFT)
  leftMoneyTitle.style:SetColorByKey("title")
  leftMoneyTitle:SetText(GetUIText(REPAIR_TEXT, "left_money"))
  leftMoneyTitle:AddAnchor("TOPLEFT", repairCost, "BOTTOMLEFT", 0, offset)
  local leftMoney = W_MODULE:Create("leftMoney", totalRepairFrame, W_MODULE.TYPES.VALUE_BOX, {
    [W_MODULE.ATTRIBUTE.TYPE] = "cost",
    [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
    [W_MODULE.ATTRIBUTE.VALUE] = 0
  }, {
    [W_MODULE.ATTRIBUTE.WIDTH] = valueboxWidth,
    [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false
  })
  leftMoney:AddAnchor("TOPLEFT", leftMoneyTitle, "BOTTOMLEFT", 0, 5)
  totalRepairFrame.leftMoney = leftMoney
  local _, h = F_LAYOUT.GetExtentWidgets(totalRepairFrame.title, leftMoney)
  totalRepairFrame:SetHeight(h + totalRepairFrame.button:GetHeight() + MARGIN.WINDOW_SIDE)
  local buttonTable = {
    selectionRepairFrame.button,
    totalRepairFrame.button
  }
  AdjustBtnLongestTextWidth(buttonTable)
  local _, h = F_LAYOUT.GetExtentWidgets(window.titleBar, totalRepairFrame)
  window:SetHeight(h + MARGIN.WINDOW_SIDE)
  return window
end
local function CreateRepairWindow()
  local window = SetViewOfRepairWindow()
  function window:Update()
    local moneyData = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
      [W_MODULE.ATTRIBUTE.VALUE] = X2Item:RepairAllCost()
    }
    self.totalRepairFrame.repairCost:SetData(moneyData)
    local leftMoneyData = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
      [W_MODULE.ATTRIBUTE.VALUE] = SubNum(X2Util:GetMyMoneyString(), X2Item:RepairAllCost())
    }
    self.totalRepairFrame.leftMoney:SetData(leftMoneyData)
  end
  function window:ShowProc()
    self:Update()
  end
  local function OnHide()
    X2Item:LeaveRepairMode()
    repairWindow = nil
  end
  window:SetHandler("OnHide", OnHide)
  local SelectionRepairBtnLeftClickFunc = function()
    if X2Item:IsInRepairMode() then
      X2Item:LeaveRepairMode()
    else
      X2Item:EnterRepairMode()
    end
  end
  ButtonOnClickHandler(window.selectionRepairFrame.button, SelectionRepairBtnLeftClickFunc)
  local AllRepairBtnLeftClickFunc = function()
    X2Item:RepairAll()
    X2Item:LeaveRepairMode()
  end
  ButtonOnClickHandler(window.totalRepairFrame.button, AllRepairBtnLeftClickFunc)
  local npcInteractionEvents = {
    BAG_UPDATE = function(widget)
      widget:Update()
    end,
    UNIT_EQUIPMENT_CHANGED = function(widget)
      widget:Update()
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    npcInteractionEvents[event](this, ...)
  end)
  RegistUIEvent(window, npcInteractionEvents)
  return window
end
function ToggleRepairWindow(isShow)
  if isShow == nil then
    isShow = repairWindow == nil and true or not repairWindow:IsVisible()
  end
  if isShow and repairWindow == nil then
    repairWindow = CreateRepairWindow()
  end
  if repairWindow ~= nil then
    repairWindow:Show(isShow)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_ITEM_REPAIR, ToggleRepairWindow)
