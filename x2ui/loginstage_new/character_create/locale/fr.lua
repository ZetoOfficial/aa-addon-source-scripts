if X2Util:GetGameProvider() == KAKAONA and X2Locale:GetLocale() == "fr" then
  function characterCreateLocale:CreateAbilityButton(id, parent, index, abilityStr, buttonStyle)
    local abilityBtn = parent:CreateChildWidget("button", id, index, true)
    abilityBtn.style:SetAlign(ALIGN_BOTTOM)
    ApplyButtonSkin(abilityBtn, buttonStyle)
    local abilityBtnLabel = abilityBtn:CreateChildWidget("textbox", "abilityBtnLabel", 0, true)
    abilityBtnLabel:SetText(abilityStr)
    abilityBtnLabel:SetExtent(100, 100)
    abilityBtnLabel.style:SetColorByKey("white")
    abilityBtnLabel.style:SetFont(FONT_PATH.SUB, FONT_SIZE.XLARGE)
    abilityBtnLabel:AddAnchor("BOTTOM", abilityBtn, 0, 85)
    return abilityBtn
  end
end
