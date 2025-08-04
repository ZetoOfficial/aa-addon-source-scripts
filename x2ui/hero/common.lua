LEADERSHIP_RANK_SCHEDULE = 1
HERO_ABSTAIN_SHCEDULE = 2
HERO_VOTING_SCHEDULE = 3
HERO_PERIOD_SCHEDULE = 4
function ChangeColorSubItemRelatedHero(subItem, abstention, myInfo)
  if abstention then
    subItem.style:SetColorByKey("gray")
  elseif myInfo then
    subItem.style:SetColorByKey("blue")
  else
    subItem.style:SetColorByKey("default")
  end
end
function ReplenishInfoRelatedHero(info)
  if info == nil then
    return
  end
  local activatedCount = 0
  for k, v in pairs(info) do
    if v.name == "abstainer_player" then
      v.isAbstention = true
      v.myInfo = false
    else
      v.isAbstention = false
      v.myInfo = v.name == X2Unit:UnitName("player")
      activatedCount = activatedCount + 1
    end
  end
  return activatedCount
end
function GetNameColumnInfoRelatedHero(width)
  return {
    [W_MODULE.ATTRIBUTE.WIDTH] = width,
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "name"),
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
    [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
      local name = CreateCacheCharacterNameLabel("name", subItem)
      name:SetWidth(subItem:GetWidth())
      name:AddAnchor("CENTER", subItem, 0, 0)
      subItem.name = name
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data then
        if data.isAbstention then
          subItem.name:SetText(GetUIText(COMMON_TEXT, "abstention"))
        else
          subItem.name:SetValue(data.nameCacheQueryId, data.name)
        end
        ChangeColorSubItemRelatedHero(subItem.name, data.isAbstention, data.myInfo)
      else
        subItem.name:ClearValue()
      end
    end
  }
end
function GetLeadershipPointColumnInfoRelatedHero()
  return {
    [W_MODULE.ATTRIBUTE.WIDTH] = 155,
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "leadership_point"),
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
    [W_MODULE.ATTRIBUTE.COLUMN_TOOLTIP] = F_TEXT.SetSlashFormat(GetUIText(COMMON_TEXT, "hero_rank_period_of_leadership_point"), GetUIText(COMMON_TEXT, "accumulated_leadership_point")),
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data then
        if data.isAbstention then
          subItem:SetText("")
        else
          subItem:SetText(F_TEXT.SetSlashFormat(data.score, data.leadership))
          ChangeColorSubItemRelatedHero(subItem, data.isAbstention, data.myInfo)
        end
      else
        subItem:SetText("")
      end
    end
  }
end
function GetExpeidtionColumnInfoRelatedHero(width)
  return {
    [W_MODULE.ATTRIBUTE.WIDTH] = width,
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition"),
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data then
        local expedition = ""
        if not data.isAbstention then
          expedition = data.expedition or ""
        end
        ChangeColorSubItemRelatedHero(subItem, data.isAbstention, data.myInfo)
        subItem:SetText(expedition)
      else
        subItem:SetText("")
      end
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
      subItem.style:SetAlign(ALIGN_LEFT)
      subItem:SetInset(10, 0, 10, 0)
      subItem.style:SetEllipsis(true)
      subItem.style:SetColorByKey("default")
      local function OnEnter(self)
        local str = self:GetText()
        if subItem.style:GetTextWidth(str) < subItem:GetWidth() then
          return
        end
        SetTooltip(str, self)
      end
      subItem:SetHandler("OnEnter", OnEnter)
    end
  }
end
function CreateHeroFactionCombobox(id, parent, topFactionList)
  local combobox = W_CTRL.CreateComboBox(id, parent)
  combobox:SetWidth(220)
  combobox:AddAnchor("TOPLEFT", parent, 0, MARGIN.WINDOW_SIDE / 2)
  function combobox:RefreshFactionId(topFactionList)
    local factionList = topFactionList
    local selIdx = 0
    local datas = {}
    for i = 1, #factionList do
      local data = {
        text = factionList[i].name,
        value = factionList[i].id
      }
      table.insert(datas, data)
      if factionList[i].id == X2Hero:GetClientFactionID() then
        selIdx = i
      end
    end
    if selIdx == 0 then
      selIdx = 1
    end
    combobox:SetVisibleItemCount(10)
    combobox:AppendItems(datas, false)
    combobox:Select(selIdx)
  end
  combobox:RefreshFactionId(topFactionList)
  function combobox:GetSelFactionId()
    local info = self:GetSelectedInfo()
    if info == nil then
      return 0
    end
    return info.value
  end
  return combobox
end
