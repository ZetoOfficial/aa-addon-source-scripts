function CreateAccountInfoWnd(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local premiumGrade = wnd:CreateChildWidget("label", "premiumGrade", 0, true)
  premiumGrade:SetHeight(FONT_SIZE.XLARGE)
  premiumGrade:SetAutoResize(true)
  premiumGrade.style:SetColorByKey("soft_yellow")
  premiumGrade.style:SetFontSize(FONT_SIZE.XLARGE)
  local bg = wnd:CreateDrawable(SELECT_TEXTURE, "grade_bg", "background")
  bg:AddAnchor("TOPLEFT", wnd, -50, -4)
  bg:AddAnchor("BOTTOMRIGHT", wnd, 50, 4)
  local bmMileage = wnd:CreateChildWidget("textbox", "bmMileage", 0, true)
  bmMileage:SetAutoResize(true)
  bmMileage:SetAutoWordwrap(false)
  bmMileage:SetHeight(FONT_SIZE.LARGE)
  bmMileage.style:SetColorByKey("soft_yellow")
  bmMileage.style:SetFontSize(FONT_SIZE.XLARGE)
  bmMileage.style:SetAlign(ALIGN_LEFT)
  local laborpower = wnd:CreateChildWidget("textbox", "laborpower", 0, true)
  laborpower:SetHeight(FONT_SIZE.LARGE)
  laborpower.style:SetColorByKey("soft_yellow")
  laborpower.style:SetFontSize(FONT_SIZE.XLARGE)
  laborpower.style:SetAlign(ALIGN_LEFT)
  laborpower:SetAutoWordwrap(false)
  laborpower:SetAutoResize(true)
  local featureSet = X2Player:GetFeatureSet()
  if featureSet.buyPremiuminSelChar then
    local buyPremiumServiceBtn = wnd:CreateChildWidget("button", "buyPremiumServiceBtn", 0, true)
    buyPremiumServiceBtn:AddAnchor("TOP", wnd, "BOTTOM", 0, MARGIN.WINDOW_SIDE / 2)
    buyPremiumServiceBtn:SetStyle("premium_buy_in_char_sel_page")
    local LeftButtonClickFunc = function()
      ADDON:ToggleContent(UIC_PREMIUM)
    end
    ButtonOnClickHandler(buyPremiumServiceBtn, LeftButtonClickFunc)
  end
  local sideOffset = 15
  local margin = FONT_SIZE.LARGE / 2
  function wnd:Update()
    local grade = 0
    local lp = 0
    local maxLp = 0
    local mileage = 0
    local isPremiumService = X2PremiumService:IsPremiumService()
    local charCount = X2LoginCharacter:GetNumLoginCharacters()
    if charCount ~= 0 then
      grade = X2LoginCharacter:GetLoginCharacterPremiumGrade(1)
      lp = X2LoginCharacter:GetLoginCharacterLaborPower(1)
      maxLp = X2LoginCharacter:GetLoginCharacterMaxLaborPower(1)
      mileage = X2LoginCharacter:GetLoginCharacterBmPoint(1)
    end
    if X2World:IsB2PService() == true or isPremiumService == false then
      premiumGrade:SetText("")
      premiumGrade:Show(false)
    else
      local useGrade = X2PremiumService:GetPremiumMaxGrade() > PG_PREMIUM_1
      if useGrade then
        premiumGrade:SetText(locale.premium.premium_grade_num(tostring(grade - 1)))
      else
        premiumGrade:SetText(GetUIText(PREMIUM_TEXT, "premium_service"))
      end
      premiumGrade:Show(true)
    end
    if premiumGrade:IsVisible() then
      premiumGrade:AddAnchor("TOP", wnd, 0, 2)
      bmMileage:AddAnchor("BOTTOMRIGHT", wnd, -sideOffset, -2)
      laborpower:AddAnchor("BOTTOMLEFT", wnd, sideOffset, -2)
    else
      bmMileage:AddAnchor("RIGHT", wnd, -sideOffset, 0)
      laborpower:AddAnchor("LEFT", wnd, sideOffset, 0)
    end
    if X2Player:GetFeatureSet().bm_mileage then
      bmMileage:Show(true)
      bmMileage:SetWidth(500)
      bmMileage:SetText(F_TEXT.SetColonFormat(locale.bmmileage.bmmileage, string.format("|bm%s;", tostring(mileage))))
      bmMileage:SetWidth(bmMileage:GetLongestLineWidth() + 20)
    else
      bmMileage:Show(false)
      bmMileage:SetWidth(0)
    end
    local laborText
    if X2Player:IsUsingLocalLaborPower() then
      local maxLocalLp = X2Player:GetMaxLocalLaborPower()
      local localLp = X2LoginCharacter:GetLoginCharacterLocalLaborPower(1) or 0
      if IS_TICK_RECOVER_LOCAL_LABOR_POWER then
        if not X2Player:IsUsingAccountLaborPower() then
          laborText = F_TEXT.SetColonFormat(locale.attribute("labor_power"), string.format("|,%d;", localLp))
        else
          laborText = F_TEXT.SetColonFormat(locale.attribute("labor_power"), string.format("|,%d; (|,%d; + %s|,%d;|r)", lp + localLp, localLp, F_COLOR.GetColor("labor_energy_offline", true), lp))
        end
      else
        laborText = F_TEXT.SetColonFormat(locale.attribute("labor_power"), string.format("|,%d; (|,%d; + %s|,%d;|r)", lp + localLp, lp, F_COLOR.GetColor("light_green", true), localLp))
      end
    else
      laborText = F_TEXT.SetColonFormat(locale.attribute("labor_power"), F_TEXT.SetSlashFormat(lp, maxLp))
    end
    laborpower:SetText(laborText)
    local width = math.max(premiumGrade:GetWidth(), bmMileage:GetWidth() + laborpower:GetWidth()) + margin
    local height = 22 + (premiumGrade:IsVisible() and premiumGrade:GetHeight() + 10 or 0)
    wnd:SetExtent(width, height)
  end
  local LaborpowerLabelOnEnter = function(self)
    local str = X2Locale:LocalizeUiText(CHARACTER_SELECT_TEXT, "labor_power_tip")
    SetTooltip(str, self)
  end
  wnd:SetHandler("OnEnter", LaborpowerLabelOnEnter)
  local BmMileageLabelOnEnter = function(self)
    local str = X2Locale:LocalizeUiText(CHARACTER_SELECT_TEXT, "bm_mileage_tip")
    SetTooltip(str, self)
  end
  bmMileage:SetHandler("OnEnter", BmMileageLabelOnEnter)
  return wnd
end
