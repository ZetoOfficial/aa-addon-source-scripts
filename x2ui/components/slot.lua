F_SLOT = {}
function F_SLOT.ApplySlotSkin(slot, slotTexture, skinInfo)
  if slot == nil then
    return
  end
  local inset = skinInfo.inset
  if inset == nil then
    inset = {
      0,
      0,
      0,
      0
    }
  end
  local color = skinInfo.color
  if color == nil then
    color = {
      1,
      1,
      1,
      1
    }
  end
  local anchorInfo_top = skinInfo.anchorInfo_top
  local anchorInfo_bottom = skinInfo.anchorInfo_bottom
  if skinInfo.path ~= nil then
    slotTexture:SetTexture(skinInfo.path)
  end
  slotTexture:SetInset(inset[1], inset[2], inset[3], inset[4])
  if skinInfo.coordsKey then
    if skinInfo.colorKey ~= nil then
      slotTexture:SetTextureInfo(skinInfo.coordsKey, skinInfo.colorKey)
    else
      slotTexture:SetTextureInfo(skinInfo.coordsKey)
    end
  else
    UIParent:Warning(string.format("[Lua Error] failed apply slot skin - invalid coords info~!!"))
  end
  slotTexture:RemoveAllAnchors()
  if skinInfo.anchorInfo_top ~= nil then
    slotTexture:AddAnchor("TOPLEFT", slot, skinInfo.anchorInfo_top.x, skinInfo.anchorInfo_top.y)
  else
    slotTexture:AddAnchor("TOPLEFT", slot, 0, 0)
  end
  if skinInfo.anchorInfo_bottom ~= nil then
    slotTexture:AddAnchor("BOTTOMRIGHT", slot, skinInfo.anchorInfo_bottom.x, skinInfo.anchorInfo_bottom.y)
  else
    slotTexture:AddAnchor("BOTTOMRIGHT", slot, 0, 0)
  end
end
