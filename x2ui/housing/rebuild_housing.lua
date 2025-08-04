local MAX_MATERIAL = 6
local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local function SetViewOfRebuildHousingWnd(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(GetLayoutSetMaterial().rebuildWndWidth, 700)
  window:AddAnchor("RIGHT", "UIParent", -sideMargin, 0)
  window:EnableHidingIsRemove(true)
  window:Show(false)
  window:SetTitle(GetUIText(COMMON_TEXT, "rebuild_housing"))
  local width = window:GetWidth() - sideMargin * 2
  local height = window:GetHeight() - titleMargin - sideMargin
  local rightContentWidth = width * 4603579539098121011
  local rightSection = window:CreateChildWidget("emptywidget", "rightSection", 0, true)
  rightSection:Show(true)
  rightSection:SetExtent(rightContentWidth, height)
  rightSection:AddAnchor("TOPRIGHT", window, -sideMargin, titleMargin)
  local baseInfoModule = W_MODULE:Create("baseInfoModule", rightSection, W_MODULE.TYPES.TITLE_BOX, {
    title = X2Locale:LocalizeUiText(COMMON_TEXT, "rebuild_housing_plan_info")
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = rightContentWidth
  })
  baseInfoModule:AddAnchor("TOPRIGHT", window, -sideMargin, titleMargin)
  local infoGuideIcon = baseInfoModule:CreateChildWidget("emptywidget", "infoGuideIcon", 0, true)
  infoGuideIcon:Show(false)
  infoGuideIcon:AddAnchor("TOPRIGHT", baseInfoModule, -10, 8)
  local arrowIcon = infoGuideIcon:CreateDrawable("ui/housing/change_tooltip.dds", "tooltip_icon", "background")
  arrowIcon:AddAnchor("CENTER", infoGuideIcon, 0, 0)
  infoGuideIcon:SetExtent(arrowIcon:GetExtent())
  local OnEnterArrow = function(self)
    if self.tooltip == nil or self.tooltip == "" then
      return
    end
    SetTooltip(self.tooltip, self)
  end
  infoGuideIcon:SetHandler("OnEnter", OnEnterArrow)
  local emptyBaseInfo = baseInfoModule:CreateChildWidget("emptywidget", "emptyBaseInfo", 0, true)
  emptyBaseInfo:SetExtent(baseInfoModule:GetWidth(), F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_42))
  emptyBaseInfo:Show(true)
  baseInfoModule:AddBody(emptyBaseInfo)
  local housingItemIcon = CreateIconButton("housingItemIcon", baseInfoModule)
  housingItemIcon:AddAnchor("LEFT", emptyBaseInfo, 0, 0)
  baseInfoModule.housingItemIcon = housingItemIcon
  local housingItemName = baseInfoModule:CreateChildWidget("label", "housingItemName", 0, false)
  housingItemName.style:SetFontSize(FONT_SIZE.LARGE)
  housingItemName.style:SetAlign(ALIGN_LEFT)
  housingItemName.style:SetEllipsis(true)
  housingItemName.style:SetColorByKey("middle_title")
  housingItemName:SetText("")
  housingItemName:AddAnchor("LEFT", housingItemIcon, "RIGHT", 5, 0)
  housingItemName:AddAnchor("RIGHT", emptyBaseInfo, "RIGHT", 5, 0)
  baseInfoModule.housingItemName = housingItemName
  F_TEXT.ApplyAutoEllipsisTooltipText(housingItemName)
  baseInfoModule:AddLine({
    {
      myAnchor = "TOP",
      targetAnchor = "BOTTOM",
      x = 0,
      y = 8
    }
  })
  local materialText = baseInfoModule:CreateChildWidget("label", "materialText", 0, false)
  materialText:SetExtent(baseInfoModule:GetWidth(), FONT_SIZE.MIDDLE)
  materialText:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "rebuild_housing_material_item"))
  materialText.style:SetFontSize(FONT_SIZE.MIDDLE)
  materialText.style:SetAlign(ALIGN_LEFT)
  materialText.style:SetColorByKey("middle_title")
  baseInfoModule:AddBody(materialText, true, {
    {
      myAnchor = "TOP",
      targetAnchor = "BOTTOM",
      x = 0,
      y = 5
    }
  })
  local materialSlots = W_MODULE:Create("materialSlots", baseInfoModule, W_MODULE.TYPES.ICON_GROUP, {emptyIconShow = true, maxIconCount = MAX_MATERIAL})
  baseInfoModule:AddBody(materialSlots, false, {
    {
      myAnchor = "TOP",
      targetAnchor = "BOTTOM",
      x = 0,
      y = 5
    }
  })
  local taxInfoModule = W_MODULE:Create("taxInfoModule", rightSection, W_MODULE.TYPES.HEADER_TABLE_C, {
    title = GetUIText(COMMON_TEXT, "tax_change_info")
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = rightContentWidth
  })
  taxInfoModule:AddAnchor("TOP", baseInfoModule, "BOTTOM", 0, 0)
  taxInfoModule:AddRow("deposit", {
    [W_MODULE.ATTRIBUTE.TITLE] = {
      string = GetUIText(COMMON_TEXT, "deposit")
    },
    [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
  })
  taxInfoModule:AddRow("baseTax", {
    [W_MODULE.ATTRIBUTE.TITLE] = {
      string = GetUIText(COMMON_TEXT, "base_tax")
    },
    [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
  })
  taxInfoModule:AddRow("housingCount", {
    [W_MODULE.ATTRIBUTE.TITLE] = {
      string = GetUIText(COMMON_TEXT, "housing_possession_count")
    },
    [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
  })
  taxInfoModule:AddRow("lineRow", {
    [W_MODULE.ATTRIBUTE.LINE_ROW] = true
  })
  taxInfoModule:AddRow("totalTax", {
    [W_MODULE.ATTRIBUTE.TITLE] = {
      string = GetUIText(HOUSING_TEXT, "build_heavyTax")
    },
    [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
  })
  local function SetTaxInfo(curHousingInfo, targetHousingInfo)
    if curHousingInfo == nil then
      taxInfoModule:UpdateRow("deposit", {
        [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
      })
      taxInfoModule:UpdateRow("baseTax", {
        [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
      })
      taxInfoModule:UpdateRow("housingCount", {
        [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
      })
      taxInfoModule:UpdateRow("totalTax", {
        [W_MODULE.ATTRIBUTE.VALUE] = {string = ""}
      })
      return
    end
    local taxType1 = curHousingInfo.tax_type
    local taxType2 = targetHousingInfo.tax_type
    local SetDiffText = function(value1, taxType1, value2, taxType2)
      if value1 == nil then
        value1 = 0
      end
      if value2 == nil then
        value2 = 0
      end
      if value1 ~= value2 then
        return GetUIText(COMMON_TEXT, "change_value", string.format("%s%s", F_MONEY:GetTaxString(value1, taxType1), F_COLOR.GetColor("blue", true)), string.format("%s|r", F_MONEY:GetTaxString(value2, taxType2)))
      else
        return F_MONEY:GetTaxString(value2, taxType2)
      end
    end
    taxInfoModule:UpdateRow("deposit", {
      [W_MODULE.ATTRIBUTE.VALUE] = {
        string = SetDiffText(curHousingInfo.deposit, taxType1, targetHousingInfo.deposit, taxType2)
      }
    })
    taxInfoModule:UpdateRow("baseTax", {
      [W_MODULE.ATTRIBUTE.VALUE] = {
        string = SetDiffText(curHousingInfo.base_tax, taxType1, targetHousingInfo.base_tax, taxType2)
      }
    })
    taxInfoModule:UpdateRow("housingCount", {
      [W_MODULE.ATTRIBUTE.VALUE] = {
        string = tostring(curHousingInfo.count)
      }
    })
    taxInfoModule:UpdateRow("totalTax", {
      [W_MODULE.ATTRIBUTE.VALUE] = {
        string = SetDiffText(curHousingInfo.total_tax, taxType1, targetHousingInfo.total_tax, taxType2)
      }
    })
  end
  local progressStepModule = W_MODULE:Create("progressStepModule", rightSection, W_MODULE.TYPES.TITLE_BOX, {
    title = GetUIText(HOUSING_TEXT, "build_materialLabel")
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = rightContentWidth
  })
  progressStepModule.steps = nil
  progressStepModule.materialIcon = nil
  progressStepModule:AddAnchor("TOP", taxInfoModule, "BOTTOM", 0, 0)
  CreateStepItemIconFrame(progressStepModule, nil)
  local taxItemModule = W_MODULE:Create("taxItemModule", rightSection, W_MODULE.TYPES.ICON_VERTICAL, {
    itemInfo = nil,
    stack = {0, 0}
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = rightContentWidth
  })
  taxItemModule:AddAnchor("TOP", progressStepModule, "BOTTOM", 0, 2)
  local descModule = W_MODULE:Create("desc", rightSection, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "rebuiling_start_message")
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = rightContentWidth
  })
  descModule:AddAnchor("TOP", taxItemModule, "BOTTOM", 0, 10)
  function rightSection:ModuleInit()
    housingItemIcon:Init()
    housingItemName:Show(false)
    infoGuideIcon:Show(false)
    materialSlots:Clear()
    SetTaxInfo()
    taxItemModule:SetData({
      itemInfo = nil,
      stack = {0, 0}
    })
    descModule:SetData({
      [W_MODULE.ATTRIBUTE.TEXT] = ""
    })
  end
  function rightSection:SetTaxInfos(curHousingInfo, targetHousingInfo)
    SetTaxInfo(curHousingInfo, targetHousingInfo)
    taxItemModule:SetData({
      itemInfo = nil,
      stack = {0, 0}
    })
    if targetHousingInfo == nil or targetHousingInfo.total_tax == 0 then
      descModule:SetData({
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "rebuiling_dominion_start_message")
      })
      return
    end
    descModule:SetData({
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "rebuiling_start_message")
    })
  end
  local buttonSet = W_MODULE:Create("buttonSet", rightSection, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  buttonSet:AddAnchor("BOTTOM", rightSection, "BOTTOM", 0, 0)
  local leftSection = window:CreateChildWidget("emptywidget", "leftSection", 0, false)
  leftSection:Show(true)
  leftSection:SetExtent(width - rightContentWidth - sideMargin / 4609434218613702656, height)
  leftSection:AddAnchor("TOPLEFT", window, sideMargin, titleMargin)
  local bg = CreateContentBackground(leftSection, "TYPE3", "brown")
  bg:AddAnchor("TOPLEFT", leftSection, -sideMargin, -sideMargin)
  bg:AddAnchor("BOTTOMRIGHT", leftSection, sideMargin, sideMargin)
  local previewBtn = window:CreateChildWidget("button", "previewBtn", 0, true)
  previewBtn:Enable(false)
  previewBtn:SetText(GetUIText(STORE_TEXT, "preview"))
  previewBtn:SetStyle("text_default")
  previewBtn:AddAnchor("TOPLEFT", leftSection, 0, 5)
  local resetBtn = window:CreateChildWidget("button", "resetBtn", 0, true)
  resetBtn:Enable(false)
  ApplyButtonSkin(resetBtn, BUTTON_BASIC.RESET)
  resetBtn:AddAnchor("TOPRIGHT", leftSection, 0, 8)
  local OnEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "cancel_preview"), self)
  end
  resetBtn:SetHandler("OnEnter", OnEnter)
  local itemList = W_CTRL.CreateScrollListBox("itemList", window, window)
  itemList.bg:SetVisible(false)
  itemList.content.itemStyle:SetFontSize(FONT_SIZE.MIDDLE)
  itemList.content:ShowTooltip(true)
  itemList:AddAnchor("TOPLEFT", previewBtn, "BOTTOMLEFT", 0, 0)
  itemList:AddAnchor("BOTTOMRIGHT", leftSection, "BOTTOMRIGHT", 0, 0)
  CreateLoadingTextureSet(window)
  window.modalLoadingWindow:AddAnchor("TOPLEFT", window, 2, titleMargin)
  window.modalLoadingWindow:AddAnchor("BOTTOMRIGHT", window, -3, 0)
  return window
end
function CreateRebuildHousingWnd(id, parent)
  local window = SetViewOfRebuildHousingWnd(id, parent)
  local rebuildHousingItemInfo, rebuildHousingType, previewHousingType, curHousingInfo
  function window:HideProc()
    X2House:CancelRebuild()
    previewHousingType = nil
  end
  ButtonOnClickHandler(window.resetBtn, window.HideProc)
  local function InitRightSection()
    window.rightSection:ModuleInit()
    rebuildHousingItemInfo = nil
    rebuildHousingType = nil
    window.previewBtn:Enable(false)
  end
  local function TryPreview()
    if previewHousingType == nil or previewHousingType ~= rebuildHousingType then
      X2House:RequestLookAheadMode()
      X2House:LookAheadRebuildHouse(rebuildHousingType)
      previewHousingType = rebuildHousingType
    end
  end
  local function PreivewBtnLeftClickFunc()
    local value = window.itemList:GetSelectedValue()
    if value == 0 then
      return
    end
    TryPreview()
  end
  ButtonOnClickHandler(window.previewBtn, PreivewBtnLeftClickFunc)
  function window:SetHousingList()
    self.itemList:ClearItem()
    local info = X2House:GetHousingRebuildingPackInfo()
    if info == nil then
      return
    end
    for i = 1, #info do
      self.itemList:AppendItem(info[i].name, info[i].type)
    end
  end
  function window:ShowProc()
    if X2House:IsCastle() then
      self:WaitPage(false)
    else
      self:WaitPage(true)
    end
    self:SetHousingList()
  end
  local function FillRightSection(rebuildingType)
    InitRightSection()
    local baseInfo = X2House:GetHousingRebuildingBaseInfo(rebuildingType)
    local baseInfoModule = window.rightSection.baseInfoModule
    if baseInfo == nil or baseInfoModule == nil then
      return
    end
    if baseInfo.change_point_desc ~= nil and baseInfo.change_point_desc ~= "" then
      baseInfoModule.infoGuideIcon:Show(true)
      baseInfoModule.infoGuideIcon.tooltip = string.format([[
%s%s
%s%s]], F_COLOR.GetColor("soft_yellow", true), GetUIText(COMMON_TEXT, "housing_rebuilding_after_change_point"), F_COLOR.GetColor("soft_brown", true), baseInfo.change_point_desc)
    end
    rebuildHousingType = baseInfo.rebuilding_housing_type
    rebuildHousingItemInfo = X2Item:GetItemInfoByType(baseInfo.housing_item_type)
    if rebuildHousingItemInfo then
      baseInfoModule.housingItemIcon:SetInfo(rebuildHousingItemInfo)
      baseInfoModule.housingItemName:Show(true)
      baseInfoModule.housingItemName:SetText(rebuildHousingItemInfo.name or "nil")
    end
    local infos = {}
    local materialInfo = X2House:GetHousingRebuildingMaterialInfo(rebuildingType)
    for i = 1, #materialInfo do
      local data = {
        info = X2Item:GetItemInfoByType(materialInfo[i].item_type),
        stack = {
          materialInfo[i].count,
          materialInfo[i].amount
        }
      }
      table.insert(infos, data)
    end
    local iconGroupData = baseInfoModule.materialSlots:GetData()
    iconGroupData.iconInfo = infos
    baseInfoModule.materialSlots:SetData(iconGroupData)
    local targetHousingInfo = X2House:GetHousingRebuildingTaxInfo(rebuildingType)
    window.rightSection:SetTaxInfos(curHousingInfo, targetHousingInfo)
    CreateStepItemIconFrame(window.rightSection.progressStepModule, X2House:GetHousingModelConstructionInfo(rebuildHousingType), true)
    if window.rightSection.taxItemModule ~= nil then
      local targetCount = targetHousingInfo.total_tax
      if targetCount > 0 then
        window.rightSection.taxItemModule:SetData({
          itemInfo = X2House:GetTaxItem(),
          stack = {
            X2House:CountTaxItemInBag(),
            X2House:CountTaxItemForTax(tostring(targetCount), tonumber(targetHousingInfo.tax_type))
          }
        })
      end
    end
    window.rightSection.buttonSet:UpdateButton("ok", {
      enable = X2House:CanRebuild(rebuildHousingType)
    })
  end
  function window.itemList:OnSelChanged()
    local index = self:GetSelectedIndex()
    if index < 0 then
      return
    end
    local value = self:GetSelectedValue()
    if value == 0 then
      return
    end
    FillRightSection(value)
    window.previewBtn:Enable(true)
    window.resetBtn:Enable(true)
  end
  local function LeftButtonLeftClickFunc()
    local function DialogHandler(wnd, infoTable)
      wnd:UseExpandWidth()
      wnd:SetTitle(GetUIText(COMMON_TEXT, "check_rebuilding_housing"))
      local curHousingItemType = X2House:GetCurrentHousingItemType()
      local data = {
        left = {
          type = "item",
          infos = {
            {
              itemInfo = X2Item:GetItemInfoByType(curHousingItemType),
              stack = 1
            }
          }
        },
        right = {
          type = "item",
          infos = {
            {itemInfo = rebuildHousingItemInfo, stack = 1}
          }
        }
      }
      wnd:RegisterStack(W_MODULE:Create("changeBoxB", wnd, W_MODULE.TYPES.DOUBLE_TITLE_BOX, data))
      local data = {
        titleInfo = {type = "caution"},
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "check_rebuilding_housing_body")
      }
      wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, data))
      TryPreview()
      function wnd:OkProc()
        if rebuildHousingType == nil then
          return
        end
        X2House:StartRebuild(rebuildHousingType)
        window:Show(false)
      end
      function wnd:CancelProc()
        window:HideProc()
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, window:GetId())
  end
  window.rightSection.buttonSet:UpdateButton("ok", {clickFunc = LeftButtonLeftClickFunc})
  local events = {
    HOUSE_REBUILD_TAX_INFO = function()
      window:WaitPage(false)
      curHousingInfo = X2House:GetCurrentHousingTaxInfo()
    end,
    ENTERED_WORLD = function()
      window:Show(false)
    end,
    HOUSE_INTERACTION_START = function()
      window:Show(false)
    end,
    HOUSE_INTERACTION_END = function()
      window:Show(false)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
