WRITE_MAIL_TITLE_MAX_LENGTH = 24
local GetMailTypeIcon = function(mailType)
  if mailType == MAIL_AUC_OFF_CANCEL or mailType == MAIL_AUC_OFF_SUCCESS or mailType == MAIL_AUC_OFF_FAIL or mailType == MAIL_AUC_BID_WIN or mailType == MAIL_AUC_BID_FAIL or mailType == MAIL_SYS_SELL_BACKPACK then
    return "trade"
  end
  if mailType == MAIL_HOUSING_SALE or mailType == MAIL_BILLING or mailType == MAIL_TAXRATE_CHANGED or mailType == MAIL_HOUSING_REBUILD or mailType == MAIL_DEMOLISH_WITH_PENALTY or mailType == MAIL_DEMOLISH or mailType == MAIL_TAX_IN_KIND_RECEIPT then
    return "housing"
  end
  if mailType == MAIL_ADMIN or mailType == MAIL_SYS_EXPRESS or mailType == MAIL_MOBILIZATION_GIVE_ITEM or mailType == MAIL_HERO_CANDIDATE_ALARM or mailType == MAIL_HERO_ELECTION_ITEM then
    return "archeage"
  end
  if mailType == MAIL_RESIDENT_BALANCE or mailType == MAIL_BALANCE_RECEIPT then
    return "resident"
  end
  if mailType == MAIL_CRAFT_ORDER then
    return "craftOrder"
  end
  if mailType == MAIL_FROM_BUTLER then
    return "butler"
  end
end
function IsCanCheckMail(mailType, hasError)
  if hasError then
    return false
  end
  if mailType == MAIL_BALANCE_RECEIPT or mailType == MAIL_BILLING then
    return false
  end
  return true
end
function CreateMailTypeIconWidget(id, widget)
  local icon = widget:CreateChildWidget("emptywidget", id, 0, true)
  local texture = icon:CreateDrawable(TEXTURE_PATH.MAIL, "icon_house", "background")
  texture:AddAnchor("CENTER", icon, 0, 0)
  function icon:SetType(mailType)
    icon:Show(false)
    icon:SetExtent(0, 0)
    local type = GetMailTypeIcon(mailType)
    if type == nil or type == "" then
      return
    end
    local coordsKey = {
      housing = "icon_house",
      trade = "icon_trade",
      archeage = "icon_aa",
      resident = "icon_resident",
      craftOrder = "icon_craft_request",
      butler = "icon_craft_request"
    }
    local key = coordsKey[type]
    if key == nil then
      return
    end
    texture:SetTextureInfo(key)
    icon:SetExtent(texture:GetExtent())
    icon:Show(true)
  end
  function icon:SetIconColor(color)
    F_COLOR.ApplyTextureColor(texture, F_COLOR.GetColor(color))
  end
  return icon
end
function ChangeColorInMailTitle(textTarget, iconTarget, isRead, isError, mailType)
  local colorKey = "default"
  if isRead then
    colorKey = "gray"
  elseif isError or mailType == MAIL_ADMIN then
    colorKey = "red"
  elseif GetMailTypeIcon(mailType) ~= nil then
    colorKey = "green"
  end
  textTarget.style:SetColorByKey(colorKey)
  if iconTarget ~= nil then
    iconTarget:SetIconColor(colorKey)
  end
end
