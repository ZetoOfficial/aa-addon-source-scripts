if characterCreateLocale == nil then
  characterCreateLocale = {}
end
function characterCreateLocale:CreateAbilityButton(id, parent, index, abilityStr, buttonStyle)
  local abilityBtn = parent:CreateChildWidget("button", id, index, true)
  abilityBtn.style:SetAlign(ALIGN_BOTTOM)
  abilityBtn:SetText(abilityStr)
  ApplyButtonSkin(abilityBtn, buttonStyle)
  return abilityBtn
end
