main_menu_bar = CreateMainMenuBar("main_menu_bar", "UIParent")
local life_alert_effect = main_menu_bar:CreateEffectDrawableByKey(TEXTURE_PATH.LIFE_ALERT, "life_alert_effect", "overlay")
life_alert_effect:AddAnchor("TOPLEFT", "UIParent", 0, 0)
life_alert_effect:SetRepeatCount(0)
life_alert_effect:SetEffectPriority(1, "alpha", 4603579539098121011, 4602678819172646912)
life_alert_effect:SetEffectInitialColor(1, 1, 1, 1, 1)
life_alert_effect:SetEffectFinalColor(1, 1, 1, 1, 0)
life_alert_effect:SetEffectPriority(2, "alpha", 4603579539098121011, 4602678819172646912)
life_alert_effect:SetEffectInitialColor(2, 1, 1, 1, 0)
life_alert_effect:SetEffectFinalColor(2, 1, 1, 1, 1)
main_menu_bar.life_alert_effect = life_alert_effect
local life_alert_effect_2 = main_menu_bar:CreateEffectDrawableByKey(TEXTURE_PATH.LIFE_ALERT, "life_alert_effect_reverse", "overlay")
life_alert_effect_2:AddAnchor("BOTTOMRIGHT", "UIParent", 0, 0)
life_alert_effect_2:SetRepeatCount(0)
life_alert_effect_2:SetEffectPriority(1, "alpha", 4603579539098121011, 4602678819172646912)
life_alert_effect_2:SetEffectInitialColor(1, 1, 1, 1, 1)
life_alert_effect_2:SetEffectFinalColor(1, 1, 1, 1, 0)
life_alert_effect_2:SetEffectPriority(2, "alpha", 4603579539098121011, 4602678819172646912)
life_alert_effect_2:SetEffectInitialColor(2, 1, 1, 1, 0)
life_alert_effect_2:SetEffectFinalColor(2, 1, 1, 1, 1)
main_menu_bar.life_alert_effect_2 = life_alert_effect_2
function LifeAlertEffect(curHp, maxHp)
  if main_menu_bar == nil then
    return
  end
  if X2Unit:IsLifeAlertEffect(curHp, maxHp) == true then
    if main_menu_bar.life_alert_effect:IsVisible() == false then
      main_menu_bar.life_alert_effect:SetStartEffect(true)
      main_menu_bar.life_alert_effect_2:SetStartEffect(true)
    end
  elseif curHp == "0" then
    main_menu_bar.life_alert_effect:SetVisible(true)
    main_menu_bar.life_alert_effect_2:SetVisible(true)
  else
    main_menu_bar.life_alert_effect:SetStartEffect(false)
    main_menu_bar.life_alert_effect_2:SetStartEffect(false)
  end
end
function main_menu_bar:OnScale()
  self:SetExtent(F_LAYOUT.CalcDontApplyUIScale(UIParent:GetScreenWidth()), 6)
  self.exp_bar_set:SetExtent(F_LAYOUT.CalcDontApplyUIScale(UIParent:GetScreenWidth()), 5)
  self.exp_bar_set.exp_bar:SetExtent(F_LAYOUT.CalcDontApplyUIScale(UIParent:GetScreenWidth()), 5)
  self.exp_bar_bg:SetExtent(F_LAYOUT.CalcDontApplyUIScale(UIParent:GetScreenWidth()), 8)
  life_alert_effect:AddAnchor("TOPLEFT", "UIParent", 0, 0)
  life_alert_effect_2:AddAnchor("BOTTOMRIGHT", "UIParent", 0, 0)
end
main_menu_bar:SetHandler("OnScale", main_menu_bar.OnScale)
main_menu_bar:OnScale()
