local CreateEmptyWnd = function(id, parent, key, bgColor)
  local emptyWnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local bg = emptyWnd:CreateDrawable(TEXTURE_PATH.DEFAULT, key, "background")
  bg:SetTextureColor(bgColor)
  bg:AddAnchor("TOPLEFT", emptyWnd, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", emptyWnd, 0, 0)
  return emptyWnd
end
function SetViewOfCommanderAppointWnd(parent, info)
  local wnd = CreateWindow("CommanderAppointWnd", parent)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_510))
  wnd:AddAnchor("CENTER", parent, 0, 0)
  wnd:SetTitle(locale.siegeRaid.appointWindowTitle)
  wnd:SetCloseOnEscape(true)
  wnd:EnableHidingIsRemove(true)
  local desc = ""
  if info then
    local factionName = ""
    local commnaderName = ""
    if info.factionId then
      factionName = X2Faction:GetFactionName(info.factionId, false)
    end
    if info.defender then
      commnaderName = X2Locale:LocalizeUiText(COMMON_TEXT, "siege_raid_defender_commander")
    else
      commnaderName = X2Locale:LocalizeUiText(COMMON_TEXT, "siege_raid_attacker_commander")
    end
    desc = X2Locale:LocalizeUiText(COMMON_TEXT, "siege_raid_appoint_window_desc", factionName, commnaderName)
  end
  wnd:RegisterStack(W_MODULE:Create("desc", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = desc
  }))
  local data = {type = "caution"}
  local alertTitle = W_MODULE:Create("alertTitle", wnd, W_MODULE.TYPES.TITLE_BOX, data)
  alertTitle:AddModule("desc", W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "siege_raid_team_suggestions_desc", tostring(X2Player:GetForceAttackLimitLevel())),
    [W_MODULE.ATTRIBUTE.TYPE] = "warning",
    [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT
  })
  wnd:RegisterStack(alertTitle)
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      wnd:Show(false)
    end
  })
  wnd:RegisterStack(buttonSet)
  wnd:ApplyAutoHeightByStack()
  return wnd
end
