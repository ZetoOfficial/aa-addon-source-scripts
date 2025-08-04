local CreateSpecialtyInfoWindow = function(id, parent)
  local layoutSet = GetLayoutSetSpecialty()
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(layoutSet.windowWidth), 495)
  window:SetTitle(GetCommonText("specialty_info_title"))
  local contentWidth = window:GetWidth() - 40
  local upperFrame = window:CreateChildWidget("emptywidget", "upperFrame", 0, true)
  upperFrame:SetExtent(contentWidth, 140)
  window:RegisterStack(upperFrame)
  local bg = upperFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "type_10", "background")
  bg:AddAnchor("TOPLEFT", upperFrame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", upperFrame, 0, 0)
  bg:SetTextureColor("brown")
  local productionArea = window:CreateChildWidget("label", "productionArea", 0, true)
  productionArea:SetHeight(FONT_SIZE.MIDDLE)
  productionArea:AddAnchor("TOPLEFT", upperFrame, 15, MARGIN.WINDOW_SIDE)
  productionArea.style:SetAlign(ALIGN_LEFT)
  productionArea.style:SetColorByKey("default")
  productionArea:SetText(GetCommonText("specialty_info_production_area"))
  local destinationArea = window:CreateChildWidget("label", "destinationArea", 0, true)
  destinationArea:SetHeight(FONT_SIZE.MIDDLE)
  destinationArea:AddAnchor("TOPLEFT", productionArea, "BOTTOMLEFT", 0, MARGIN.WINDOW_SIDE)
  destinationArea.style:SetAlign(ALIGN_LEFT)
  destinationArea.style:SetColorByKey("default")
  destinationArea:SetText(GetCommonText("specialty_info_destination_area"))
  F_LAYOUT.AdjustTextWidth({productionArea, destinationArea})
  local offset = 7
  local itemCount = 10
  local comboBoxWidth = contentWidth - productionArea:GetWidth() - 35
  local productionFilter = W_CTRL.CreateComboBox("productionFilter", window)
  productionFilter:SetWidth(comboBoxWidth)
  productionFilter:SetEllipsis(true)
  productionFilter:ShowDropdownTooltip(true)
  productionFilter:AddAnchor("LEFT", productionArea, "RIGHT", offset, 0)
  productionFilter:SetVisibleItemCount(itemCount)
  local destinationFilter = W_CTRL.CreateComboBox("destinationFilter", window)
  destinationFilter:SetWidth(comboBoxWidth)
  destinationFilter:SetEllipsis(true)
  destinationFilter:ShowDropdownTooltip(true)
  destinationFilter:AddAnchor("LEFT", destinationArea, "RIGHT", offset, 0)
  destinationFilter:SetVisibleItemCount(itemCount)
  local searchButton = window:CreateChildWidget("button", "searchButton", 0, true)
  searchButton:SetText(GetCommonText("search"))
  searchButton:AddAnchor("BOTTOM", upperFrame, 0, -MARGIN.WINDOW_SIDE)
  searchButton:SetStyle("text_default")
  local ClearCombobox = function(combo)
    combo:Clear()
  end
  local GetTableSort = function(targetTable)
    local Sort = function(a, b)
      if a.continentName == b.continentName then
        return a.zoneGroupName < b.zoneGroupName and true or false
      else
        return a.continentName < b.continentName and true or false
      end
    end
    table.sort(targetTable, Sort)
    return targetTable
  end
  function productionFilter:SelectedProc(index)
    local info = self:GetSelectedInfo()
    local selZoneGroup = info.value
    local destinationZones = X2Store:GetSellableZoneGroups(selZoneGroup)
    destinationZones = GetTableSort(destinationZones)
    ClearCombobox(destinationFilter)
    if #destinationZones == 0 then
      window.listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
      return
    end
    local destinationZoneNames = {}
    for i = 1, #destinationZones do
      local data = {
        text = string.format("%s - %s", destinationZones[i].continentName, destinationZones[i].zoneGroupName),
        value = destinationZones[i].id
      }
      table.insert(destinationZoneNames, data)
    end
    destinationFilter:AppendItems(destinationZoneNames)
    searchButton:Enable(true)
  end
  local function SearchButtonOnUpdate(self, dt)
    if self.cooldownTime <= 0 then
      searchButton:Enable(true)
      searchButton:ReleaseHandler("OnUpdate")
      return
    end
    self.cooldownTime = self.cooldownTime - dt
  end
  local function SearchButtonLeftClickFunc(self)
    local productionSelected = productionFilter:GetSelectedInfo()
    local destinationSelected = destinationFilter:GetSelectedInfo()
    if productionSelected == nil or destinationSelected == nil then
      return
    end
    local productionSelKey = productionSelected.value
    local destinationSelKey = destinationSelected.value
    if productionSelKey == nil or destinationSelKey == nil or productionSelKey == 0 or destinationSelKey == 0 then
      return
    end
    local cooldownTime = X2Store:GetSpecialtyRatioBetween(productionSelKey, destinationSelKey)
    searchButton:Enable(false)
    self.cooldownTime = cooldownTime
    self.tip = GetCommonText("specialty_info_search_wait")
    if not self:HasHandler("OnUpdate") then
      self:SetHandler("OnUpdate", SearchButtonOnUpdate)
    end
  end
  ButtonOnClickHandler(searchButton, SearchButtonLeftClickFunc)
  local OnEnter = function(self)
    if self.tip == nil or self.tip == "" then
      return
    end
    if self:IsEnabled() then
      return
    end
    SetTooltip(self.tip, self)
  end
  searchButton:SetHandler("OnEnter", OnEnter)
  local listCtrlWidth = contentWidth - 25
  local listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_large",
    [W_MODULE.ATTRIBUTE.USE_DEFAULT_SORT_WHEN_SET_DATA] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = listCtrlWidth * 4604930618986332160,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("goods_name"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].itemInfo.name < r[LISTCTRL_DATA_FORMAT.DATA].itemInfo.name
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].itemInfo.name > r[LISTCTRL_DATA_FORMAT.DATA].itemInfo.name
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local slot = CreateIconButton("slot", subItem, "constant")
          slot:AddAnchor("LEFT", subItem, 0, 0)
          slot:Show(false)
          subItem.slot = slot
          subItem:SetInset(slot:GetWidth() + 5, 0, 0, 0)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetEllipsis(true)
          subItem.style:SetColorByKey("default")
          local function OnEnter(self)
            local text = self:GetText()
            if subItem:GetWidth() > self.style:GetTextWidth(text) then
              return
            end
            SetTooltip(text, self)
          end
          subItem:SetHandler("OnEnter", OnEnter)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if data.itemInfo ~= nil then
              subItem.slot:Show(true)
              subItem.slot:SetInfo(data.itemInfo)
              subItem:SetText(data.itemInfo.name)
            else
              subItem.slot:Show(false)
              subItem:SetText("")
            end
          else
            subItem.slot:Show(false)
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = listCtrlWidth * 4598175219545276416,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.store_specialty.prices,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].ratio < r[LISTCTRL_DATA_FORMAT.DATA].ratio
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].ratio > r[LISTCTRL_DATA_FORMAT.DATA].ratio
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:Show(true)
            subItem:SetText(string.format("%d%%", data.ratio or 0))
          else
            subItem:Show(false)
          end
        end
      }
    }
  })
  window:RegisterStack(listCtrl, 5)
  window:ApplyAutoHeightByStack()
  local function ClearListCtrl()
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = nil
    })
  end
  function window:ShowProc()
    productionFilter:Select(1)
    ClearListCtrl()
  end
  local productionZones = X2Store:GetProductionZoneGroups()
  productionZones = GetTableSort(productionZones)
  local productionZoneNames = {}
  for i = 1, #productionZones do
    local data = {
      text = string.format("%s - %s", productionZones[i].continentName, productionZones[i].zoneGroupName),
      value = productionZones[i].id
    }
    table.insert(productionZoneNames, data)
  end
  ClearCombobox(productionFilter)
  if #productionZones == 0 then
    ClearListCtrl()
  else
    productionFilter:AppendItems(productionZoneNames)
  end
  local function FillRatioInfo(specialtyRatioTable)
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = specialtyRatioTable
    })
  end
  local events = {
    SPECIALTY_RATIO_BETWEEN_INFO = function(specialtyRatioTable)
      FillRatioInfo(specialtyRatioTable)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
local specialtyInfoWnd = CreateSpecialtyInfoWindow("specialtyInfoWnd", "UIParent")
specialtyInfoWnd:AddAnchor("CENTER", "UIParent", 0, 0)
local function ToggleSpecialtyInfo(show)
  if show == nil then
    show = not specialtyInfoWnd:IsVisible()
  end
  if X2Player:GetFeatureSet().specialty_trade_info_ui then
    specialtyInfoWnd:Show(show)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_SPECIALTY_INFO, ToggleSpecialtyInfo)
