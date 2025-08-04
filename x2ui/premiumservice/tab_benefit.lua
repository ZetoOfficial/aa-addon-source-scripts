function CreateBenefitTab(tabWindow)
  local benefitMenuCount = X2PremiumService:GetPremiumServiceBenefitMenuCount()
  if benefitMenuCount == 0 then
    return
  end
  local maxRow = 10
  local maxGrade = X2PremiumService:GetPremiumMaxGrade()
  local datas = {}
  for i = 1, benefitMenuCount do
    local modifierValue = X2PremiumService:GetPremiumServiceBenefitMenuData(i)
    local data = {}
    data.name = X2PremiumService:GetPremiumServiceBenefitMenuName(i)
    data.value = {}
    for j = PG_PREMIUM_0, maxGrade do
      table.insert(data.value, modifierValue[string.format("benefitValueName%d", j)])
    end
    table.insert(datas, data)
  end
  local gradeCount = maxGrade - PG_PREMIUM_0
  local hasGrade = maxGrade ~= PG_PREMIUM_1
  local valueColumnWidth = hasGrade and 60 or 180
  local maxWidth = tabWindow:GetWidth() - 45
  local columInfo = {
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = maxWidth - valueColumnWidth * gradeCount,
      [W_MODULE.ATTRIBUTE.TEXT] = locale.premium.benefit,
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          subItem:SetText(tostring(data.name))
        else
          subItem:SetText("")
        end
      end
    }
  }
  for i = PG_PREMIUM_1, maxGrade do
    table.insert(columInfo, {
      [W_MODULE.ATTRIBUTE.WIDTH] = valueColumnWidth,
      [W_MODULE.ATTRIBUTE.TEXT] = hasGrade and locale.premium.grade(tostring(i - 1)) or locale.premium.premium_apply_effect,
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          subItem:SetText(tostring(data.value[i - 1]))
        else
          subItem:SetText("")
        end
      end
    })
  end
  local listCtrl = W_MODULE:Create("listCtrl", tabWindow, W_MODULE.TYPES.LISTCTRL, {
    [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
    [W_MODULE.ATTRIBUTE.DATA] = datas
  }, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_2",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = maxRow,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = columInfo
  })
  local tab = tabWindow:GetParent()
  tab:AnchorContent(listCtrl)
  function tabWindow:GetContentHeight()
    return listCtrl:GetHeight()
  end
end
