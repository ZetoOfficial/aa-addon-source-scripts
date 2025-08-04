local GetLaborPowerTexts = function()
  local payMethod = X2Player:GetPayMethod()
  local payLocation = X2Player:GetPayLocation()
  local featureSet = X2Player:GetFeatureSet()
  local str
  local lp = X2Player:GetGlobalLaborPower()
  local maxLp = X2Player:GetMaxLaborPower()
  local maxLocalLp = X2Player:GetMaxLocalLaborPower()
  local onlineLpUp = X2Player:GetOnlineLaborPowerChargeAmount()
  local offlineLpUp = X2Player:GetOfflineLaborPowerChargeAmount()
  if X2Player:IsUsingLocalLaborPower() then
    if IS_TICK_RECOVER_LOCAL_LABOR_POWER then
      local font_color = F_COLOR.GetColor("labor_energy_offline", true)
      local localLp = X2Player:GetLocalLaborPower()
      str = F_TEXT.SetColonFormat(locale.attribute("labor_power"), F_TEXT.SetSlashFormat(string.format("%s(%s + %s%s|r)", F_TEXT.SetCommaFormat(lp + localLp), F_TEXT.SetCommaFormat(localLp), font_color, F_TEXT.SetCommaFormat(lp)), string.format("%s(%s + %s%s|r)", F_TEXT.SetCommaFormat(maxLp + maxLocalLp), F_TEXT.SetCommaFormat(maxLocalLp), font_color, F_TEXT.SetCommaFormat(maxLp))))
      if onlineLpUp > 0 then
        str = string.format([[
%s
%s]], str, GetUIText(INFOBAR_MENU_TIP_TEXT, "local_labor_power_update_tip_with_online", tostring(onlineLpUp)))
      end
      str = string.format([[
%s
%s%s|r]], str, font_color, GetUIText(INFOBAR_MENU_TIP_TEXT, "labor_power_update_tip_with_offline"))
    else
      local font_color = F_COLOR.GetColor("light_green", true)
      local localLp = X2Player:GetLocalLaborPower()
      str = F_TEXT.SetColonFormat(locale.attribute("labor_power"), F_TEXT.SetSlashFormat(string.format("%s(%s + %s%s|r)", F_TEXT.SetCommaFormat(lp + localLp), F_TEXT.SetCommaFormat(lp), font_color, F_TEXT.SetCommaFormat(localLp)), string.format("%s(%s + %s%s|r)", F_TEXT.SetCommaFormat(maxLp + maxLocalLp), F_TEXT.SetCommaFormat(maxLp), font_color, F_TEXT.SetCommaFormat(maxLocalLp))))
      if onlineLpUp > 0 then
        if offlineLpUp > 0 then
          str = string.format([[
%s
%s]], str, GetUIText(INFOBAR_MENU_TIP_TEXT, "labor_power_update_tip_with_online_and_offline", tostring(onlineLpUp), tostring(offlineLpUp)))
        else
          str = string.format([[
%s
%s]], str, GetUIText(INFOBAR_MENU_TIP_TEXT, "labor_power_update_tip_with_online", tostring(onlineLpUp)))
        end
      end
      str = string.format([[
%s
%s%s|r]], str, font_color, GetUIText(INFOBAR_MENU_TIP_TEXT, "local_labor_power_tip"))
    end
  else
    str = F_TEXT.SetColonFormat(locale.attribute("labor_power"), F_TEXT.SetSlashFormat(F_TEXT.SetCommaFormat(lp), F_TEXT.SetCommaFormat(maxLp)))
    if onlineLpUp > 0 then
      if offlineLpUp > 0 then
        str = string.format([[
%s
%s]], str, GetUIText(INFOBAR_MENU_TIP_TEXT, "labor_power_update_tip_with_online_and_offline", tostring(onlineLpUp), tostring(offlineLpUp)))
      else
        str = string.format([[
%s
%s]], str, GetUIText(INFOBAR_MENU_TIP_TEXT, "labor_power_update_tip_with_online", tostring(onlineLpUp)))
      end
    end
  end
  return str
end
local CreateMileageTextbox = function(id, parent)
  local textbox = parent:CreateChildWidget("textbox", id, 0, true)
  textbox.style:SetAlign(ALIGN_LEFT)
  textbox:SetHeight(FONT_SIZE.MIDDLE)
  textbox.style:SetShadow(true)
  textbox:SetAutoWordwrap(false)
  textbox:SetAutoResize(true)
  textbox.style:SetColorByKey("mileage")
  function textbox:SetMileage()
    local str = string.format("%s |bm%s;", locale.bmmileage.bmmileage, X2Player:GetBmPoint())
    textbox:SetWidth(800)
    textbox:SetText(str)
    textbox:SetWidth(textbox:GetLongestLineWidth() + 10)
  end
  textbox:SetMileage()
  local OnEnter = function(self)
    SetTargetAnchorTooltip(GetUIText(INFOBAR_MENU_TIP_TEXT, "bmmileage_tip"), "BOTTOMLEFT", self, "TOPRIGHT", -10, 0)
  end
  textbox:SetHandler("OnEnter", OnEnter)
  return textbox
end
local CreateLaborPowerTextbox = function(id, parent)
  local textbox = parent:CreateChildWidget("textbox", id, 0, false)
  textbox:SetHeight(FONT_SIZE.MIDDLE)
  textbox.style:SetAlign(ALIGN_LEFT)
  textbox.style:SetShadow(true)
  textbox:SetAutoWordwrap(false)
  textbox:SetAutoResize(true)
  textbox.style:SetColorByKey("labor_power_account")
  function textbox:SetLaborPower()
    local str = ""
    local lp = X2Player:GetGlobalLaborPower()
    local maxLocalLp = X2Player:GetMaxLocalLaborPower()
    local info = X2Player:GetRechargedLaborPowerInfo()
    if IS_TICK_RECOVER_LOCAL_LABOR_POWER then
      local localLp = X2Player:GetLocalLaborPower()
      str = string.format("%s |,%d; (|,%d; + %s|,%d;|r)", locale.attribute("labor_power"), lp + localLp, localLp, F_COLOR.GetColor("labor_energy_offline", true), lp)
    elseif maxLocalLp > 0 then
      local localLp = X2Player:GetLocalLaborPower()
      str = string.format("%s |,%d; (|,%d; + %s|,%d;|r)", locale.attribute("labor_power"), lp + localLp, lp, F_COLOR.GetColor("light_green", true), localLp)
    else
      str = string.format("%s |,%d;", locale.attribute("labor_power"), lp)
    end
    textbox:SetText(str)
  end
  textbox:SetLaborPower()
  return textbox
end
function SetViewOfLaborPowerBarFrame(id, parent)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, false)
  local bg = frame:CreateDrawable(TEXTURE_PATH.HUD, "default_guage", "background")
  bg:SetTextureColor("black")
  local startTarget, endTarget
  local laborPowerText = CreateLaborPowerTextbox("laborPowerText", frame)
  laborPowerText:AddAnchor("TOPLEFT", frame, 0, 0)
  frame.laborPowerText = laborPowerText
  local function OnEnterLabor()
    SetTargetAnchorTooltip(GetLaborPowerTexts(), "BOTTOMLEFT", laborPowerText, "TOPRIGHT", -35, 0)
  end
  laborPowerText:SetHandler("OnEnter", OnEnterLabor)
  local OnLeaveLabor = function()
    HideTooltip()
  end
  local bmMileageText = CreateMileageTextbox("bmMileageText", frame)
  bmMileageText:AddAnchor("LEFT", frame.laborPowerText, "RIGHT", 0, 0)
  frame.bmMileageText = bmMileageText
  local accountLaborPowerBar
  if X2Player:IsUsingAccountLaborPower() then
    accountLaborPowerBar = W_BAR.CreateLaborPowerBar("accountLaborPowerBar", frame)
    accountLaborPowerBar.statusBar:SetBarColorByKey("labor_power_bar")
    accountLaborPowerBar.bg:SetTextureColor("labor_power_bar_bar_bg")
    function frame:UpdateAccountLaborPower(current, max)
      accountLaborPowerBar:SetMinMaxValues(0, max)
      accountLaborPowerBar:SetValue(current)
    end
    accountLaborPowerBar:SetHandler("OnEnter", OnEnterLabor)
    accountLaborPowerBar:SetHandler("OnLeave", OnLeaveLabor)
  end
  local localLaborPowerBar
  if X2Player:IsUsingLocalLaborPower() then
    localLaborPowerBar = W_BAR.CreateLaborPowerBar("localLaborPowerBar", frame)
    localLaborPowerBar.statusBar:SetBarColorByKey("local_labor_power_bar")
    localLaborPowerBar.bg:SetTextureColor("local_labor_power_bar_bg")
    function frame:UpdateLocalLaborPower(current, max)
      localLaborPowerBar:SetMinMaxValues(0, max)
      localLaborPowerBar:SetValue(current)
    end
    localLaborPowerBar:SetHandler("OnEnter", OnEnterLabor)
    localLaborPowerBar:SetHandler("OnLeave", OnLeaveLabor)
  end
  local anchorOrder = {}
  if IS_TICK_RECOVER_LOCAL_LABOR_POWER then
    if localLaborPowerBar ~= nil then
      table.insert(anchorOrder, localLaborPowerBar)
    end
    if accountLaborPowerBar ~= nil then
      table.insert(anchorOrder, accountLaborPowerBar)
    end
  else
    if accountLaborPowerBar ~= nil then
      table.insert(anchorOrder, accountLaborPowerBar)
    end
    if localLaborPowerBar ~= nil then
      table.insert(anchorOrder, localLaborPowerBar)
    end
  end
  for i, v in ipairs(anchorOrder) do
    if endTarget ~= nil then
      bg:AddAnchor("TOPLEFT", endTarget, 0, -1)
      v:AddAnchor("TOPLEFT", endTarget, "BOTTOMLEFT", 0, 1)
    else
      bg:AddAnchor("TOPLEFT", v, 0, -1)
      v:AddAnchor("TOPLEFT", laborPowerText, "BOTTOMLEFT", 0, 3)
    end
    endTarget = v
  end
  if endTarget == nil then
    endTarget = laborPowerText
  end
  bg:AddAnchor("BOTTOMRIGHT", endTarget, 0, 1)
  startTarget = laborPowerText
  local _, h = F_LAYOUT.GetExtentWidgets(startTarget, endTarget)
  frame:SetExtent(endTarget:GetWidth(), h)
  return frame
end
function CreateLaborPowerBarSet(id, parent)
  local frame = SetViewOfLaborPowerBarFrame(id, parent)
  local function UpdateLaborPower()
    frame.laborPowerText:SetLaborPower()
    local lp = X2Player:GetGlobalLaborPower()
    local lpMax = X2Player:GetMaxLaborPower()
    if lp > lpMax then
      lpMax = lp
    end
    if frame.UpdateAccountLaborPower ~= nil then
      frame:UpdateAccountLaborPower(lp, lpMax)
    end
    if frame.UpdateLocalLaborPower ~= nil then
      frame:UpdateLocalLaborPower(X2Player:GetLocalLaborPower(), X2Player:GetMaxLocalLaborPower())
    end
  end
  UpdateLaborPower()
  local events = {
    LABORPOWER_CHANGED = function()
      UpdateLaborPower()
    end,
    LEFT_LOADING = function()
      UpdateLaborPower()
    end,
    PLAYER_BM_POINT = function(oldBmPoint)
      local nowBmPoint = X2Player:GetBmPoint()
      local subtract = tonumber(X2Util:StrNumericSub(nowBmPoint, oldBmPoint))
      if subtract > 0 then
        X2Chat:DispatchChatMessage(CMF_SYSTEM, locale.chatSystem.GetGainBmMileage(subtract, nowBmPoint))
      elseif subtract < 0 then
        X2Chat:DispatchChatMessage(CMF_SYSTEM, locale.chatSystem.GetUseBmMileage(subtract * -1, nowBmPoint))
      end
      if frame.bmMileageText ~= nil then
        frame.bmMileageText:SetMileage()
      end
    end,
    PREMIUM_GRADE_CHANGE = function(prevPremiumGrade, presentPremiumGrade)
      UpdateLaborPower()
    end,
    CHANGE_PAY_INFO = function(oldPayMethod, newPayMethod, oldPayLocation, newPayLocation)
      UpdateLaborPower()
      if not X2Player:GetFeatureSet().nexonPcRoom and oldPayLocation ~= newPayLocation and string.find(newPayLocation, "pcbang") == nil then
        local DialogHandler = function(wnd)
          wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "error_message"))
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "pcbang_advantage_off")
          }
          wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        end
        X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId(), {buttonType = DBT_OK})
      end
    end
  }
  frame:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(frame, events)
  return frame
end
