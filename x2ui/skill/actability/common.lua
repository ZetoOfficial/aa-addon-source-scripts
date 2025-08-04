ACTABILITY_EXPERT = {
  GRADE = {NEWBIE = 0, PROBATION = 1}
}
ACTABILITY_EXPERT.COMMON_COLOR = F_COLOR.GetHexColorForString(X2Ability:GetGradeInfo(ACTABILITY_EXPERT.GRADE.NEWBIE).colorString)
function CreateActabilityExpertCountLabel(id, parent, type)
  local countLabel = parent:CreateChildWidget("label", id, 0, false)
  countLabel.style:SetColorByKey("default")
  countLabel:SetHeight(FONT_SIZE.MIDDLE)
  countLabel.style:SetAlign(ALIGN_LEFT)
  countLabel.style:SetFontSize(FONT_SIZE.MIDDLE)
  countLabel:SetAutoResize(true)
  function countLabel:Update()
    local str = ""
    if type == "intensified" then
      local info = X2Ability:GetIntensifiedExpertCount()
      local temps = ""
      for k, v in ipairs(info) do
        if v.total > 0 then
          local temp = string.format("%s %s", v.name, F_TEXT.SetSlashFormat(v.current, v.total))
          if temps == "" then
            temps = temp
          else
            temps = string.format("%s, %s", temps, temp)
          end
        end
      end
      str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "intensified_actability_able_count"), temps)
    else
      str = GetUIText(COMMON_TEXT, "actability_guide_tooltip", tostring(X2Ability:GetExpertCount()), tostring(X2Ability:GetExpertMaxCount()))
    end
    countLabel:SetText(str)
  end
  return countLabel
end
