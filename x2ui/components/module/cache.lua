function CreateCacheCharacterNameLabel(id, parent, useAutoResize, inset)
  if useAutoResize == nil then
    useAutoResize = false
  end
  if inset == nil then
    inset = 10
  end
  local widget = parent:CreateChildWidget("label", id, 0, true)
  widget:SetInset(inset, 0, inset, 0)
  widget.style:SetAlign(ALIGN_LEFT)
  widget:SetHeight(FONT_SIZE.MIDDLE)
  widget.style:SetColorByKey("default")
  if not useAutoResize then
    F_TEXT.ApplyAutoEllipsisTooltipText(widget, inset * 2)
  else
    widget:SetAutoResize(true)
  end
  widget:SetCharacterCacheDataHandler(function(self, data)
    if data.cacheType ~= CT_NAME and data.cacheType ~= CT_EXPEDITION_NAME then
      return
    end
    widget:SetText(data.name)
  end)
  function widget:SetValue(nameCacheQueryId, name)
    if nameCacheQueryId == nil and name == nil then
      UIParent:Warning(string.format("[CreateCacheCharacterNameLabel] Invalid Data, widget name: %s", widget:GetName()))
      self:SetText("")
      return
    end
    if nameCacheQueryId ~= nil then
      self:SetText(string.format("name_cache_%s", nameCacheQueryId))
      self:RequestCharacterCacheData(nameCacheQueryId)
    else
      self:SetText(name or "")
    end
  end
  function widget:ClearValue()
    self:CancelRequestCharacterCacheData()
    self:SetText("")
  end
  return widget
end
function CreateCacheCharacterAbilityIcon(id, parent)
  local widget = W_ICON.CreateAbilityIcon(id, parent, "list_ctrl_job")
  widget:SetCharacterCacheDataHandler(function(self, data)
    if data.cacheType ~= CT_ABILITY then
      return
    end
    widget:SetAbility(data.ability)
    widget:Show(true)
  end)
  function widget:SetValue(abilityCacheQueryId, abilityTable)
    if abilityCacheQueryId == nil and abilityTable == nil then
      UIParent:Warning(string.format("[CreateCacheCharacterAbilityIcon] Invalid Data, widget name: %s", widget:GetName()))
      self:SetAbility(nil)
      return
    end
    if abilityCacheQueryId ~= nil then
      self:SetAbility(nil)
      self:RequestCharacterCacheData(abilityCacheQueryId)
    else
      self:SetAbility(abilityTable)
    end
  end
  function widget:ClearValue()
    self:SetAbility(nil)
    self:CancelRequestCharacterCacheData()
  end
  return widget
end
