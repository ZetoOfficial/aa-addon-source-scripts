worldmapSkillMapEffect = {}
roadmapSkillMapEffect = {}
function CreateSkillMapEffect(id, parentMap, texture, textureKey, index)
  local frame = parentMap:CreateChildWidget("emptywidget", id, 0, true)
  frame:SetExtent(M_ICON_EXTENT, M_ICON_EXTENT)
  frame:Show(false)
  local bg = parentMap:CreateDrawable(texture, textureKey, "overlay")
  bg:AddAnchor("CENTER", frame, 0, 0)
  bg:SetVisible(false)
  frame.bg = bg
  frame.effect = CreateEffect(frame, bg, "")
  frame.effect:SetRepeatCount(20)
  parentMap:SetSkillEffectWidget(frame, frame.bg, index)
  function frame:SetBgColor(color)
    frame.bg:SetColor(color[1], color[2], color[3], 1)
  end
  function frame:SetTexture(texture, textureKey)
    frame.bg:SetTexture(texture)
    frame.bg:SetTextureInfo(textureKey)
  end
  function frame:OnShow()
    frame.bg:SetVisible(true)
    if frame.useEffect then
      frame.effect:SetVisible(true)
      frame.effect:SetStartEffect(true)
      frame.effect:SetStartEffect(true)
    end
  end
  frame:SetHandler("OnShow", frame.OnShow)
  function frame:OnHide()
    frame.bg:SetVisible(false)
    if frame.useEffect then
      frame.effect:SetVisible(false)
    end
  end
  frame:SetHandler("OnHide", frame.OnHide)
  return frame
end
function OnSkillMapEffect(info)
  if worldmapSkillMapEffect[info.index] == nil then
    worldmapSkillMapEffect[info.index] = CreateSkillMapEffect(string.format("worlmapSkillEffect[%d]", info.index), worldmap, info.texturePath, info.textureKey, info.index)
  else
    worldmapSkillMapEffect[info.index]:SetTexture(info.texturePath, info.textureKey)
  end
  if roadmapSkillMapEffect[info.index] == nil then
    roadmapSkillMapEffect[info.index] = CreateSkillMapEffect(string.format("roadmapSkillEffect[%d]", info.index), roadmap, info.texturePath, info.textureKey, info.index)
  else
    roadmapSkillMapEffect[info.index]:SetTexture(info.texturePath, info.textureKey)
  end
  local index = info.index
  worldmapSkillMapEffect[index].useEffect = info.useEffect
  roadmapSkillMapEffect[index].useEffect = info.useEffect
  local color = {
    info.r,
    info.g,
    info.b,
    info.a
  }
  worldmap:ShowSkillMapEffect(info.x, info.y, info.z, info.radius, index)
  roadmap:ShowSkillMapEffect(info.x, info.y, info.z, info.radius, index)
  worldmapSkillMapEffect[index]:SetBgColor(color)
  roadmapSkillMapEffect[index]:SetBgColor(color)
  if info.useEffect then
    worldmapSkillMapEffect[index].effect:SetEffectColor(color)
    roadmapSkillMapEffect[index].effect:SetEffectColor(color)
    worldmapSkillMapEffect[index].effect:SetRepeatCount(info.time / 1000 + 1)
    roadmapSkillMapEffect[index].effect:SetRepeatCount(info.time / 1000 + 1)
  end
end
UIParent:SetEventHandler("SKILL_MAP_EFFECT", OnSkillMapEffect)
function OnHideMapEffect(index)
  if worldmapSkillMapEffect[index] ~= nil then
    worldmapSkillMapEffect[index]:Show(false)
    if worldmapSkillMapEffect[index].useEffect then
      worldmapSkillMapEffect[index].effect:SetStartEffect(false)
    end
  end
  if roadmapSkillMapEffect[index] ~= nil then
    roadmapSkillMapEffect[index]:Show(false)
    if roadmapSkillMapEffect[index].useEffect then
      roadmapSkillMapEffect[index].effect:SetStartEffect(false)
    end
  end
end
UIParent:SetEventHandler("HIDE_SKILL_MAP_EFFECT", OnHideMapEffect)
