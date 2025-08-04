local BASIC_COLUMN_INFO = {
  rank = {
    [W_MODULE.ATTRIBUTE.WIDTH] = 60,
    [W_MODULE.ATTRIBUTE.TEXT] = locale.ranking.rank,
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
    [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, rowIndex, listCtrl, colIndex)
      local bg = CreateContentBackground(subItem, "TYPE11", "brown")
      bg:SetWidth(listCtrl:GetWidth())
      bg:AddAnchor("TOPLEFT", subItem, 0, 0)
      bg:AddAnchor("BOTTOM", subItem, 0, 0)
      subItem.bg = bg
      local icon = subItem:CreateImageDrawable(TEXTURE_PATH.RANKING_GRADE, "overlay")
      icon:AddAnchor("CENTER", subItem, 2, 0)
      subItem.icon = icon
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data ~= nil then
        subItem.bg:SetVisible(false)
        if data.tier > 0 then
          SetRankingGradeDataFunc(subItem.bg, subItem.icon, data.tier)
        end
        subItem.icon:SetVisible(data.tierLeader)
      else
        subItem.bg:SetVisible(false)
        if subItem.icon ~= nil then
          subItem.icon:SetVisible(false)
        end
      end
    end
  },
  placing = {
    [W_MODULE.ATTRIBUTE.WIDTH] = 55,
    [W_MODULE.ATTRIBUTE.TEXT] = locale.ranking.placing,
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data ~= nil then
        subItem:SetText(tostring(data.ranking))
        ChangeColorForPlayer(subItem, data.isMine)
      else
        subItem:SetText("")
      end
    end
  },
  character_name = function(text)
    return {
      [W_MODULE.ATTRIBUTE.WIDTH] = 180,
      [W_MODULE.ATTRIBUTE.TEXT] = text or locale.common.name,
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
      [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, rowIndex, listCtrl, colIndex)
        local inset = 5
        local abilityIconFrame = CreateCacheCharacterAbilityIcon("abilityIconFrame", subItem)
        abilityIconFrame:AddAnchor("LEFT", subItem, inset, 0)
        abilityIconFrame:Show(false)
        subItem.abilityIconFrame = abilityIconFrame
        local nameWidth = subItem:GetWidth() - abilityIconFrame:GetWidth() - inset * 3
        local name = CreateCacheCharacterNameLabel("name", subItem, false, 0)
        name:AddAnchor("RIGHT", subItem, -inset, 0)
        name:SetWidth(nameWidth)
      end,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem.name:SetValue(data.nameCacheQueryId, data.name)
          ChangeColorForPlayer(subItem.name, data.isMine)
          subItem.abilityIconFrame:SetValue(data.abilityCacheQueryId, data.ability)
          subItem.abilityIconFrame:Show(true)
          subItem:Show(true)
        else
          subItem.abilityIconFrame:ClearValue()
          subItem.abilityIconFrame:Show(false)
          subItem.name:ClearValue()
          subItem:Show(false)
        end
      end
    }
  end,
  expedition_name = {
    [W_MODULE.ATTRIBUTE.WIDTH] = 220,
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("expedition"),
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
    [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, rowIndex, listCtrl, colIndex)
      local inset = 5
      subItem.style:SetEllipsis(true)
      subItem:SetInset(inset, 0, inset, 0)
      F_TEXT.ApplyAutoEllipsisTooltipText(subItem, inset * 2)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data ~= nil then
        subItem:SetText(tostring(data.name))
        ChangeColorForPlayer(subItem, data.isMine)
      else
        subItem:SetText("")
      end
    end
  },
  expedition_level = {
    [W_MODULE.ATTRIBUTE.WIDTH] = 60,
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("level"),
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data ~= nil then
        subItem:SetText(tostring(data.level))
        ChangeColorForPlayer(subItem, data.isMine)
      else
        subItem:SetText("")
      end
    end
  },
  expedition_member = {
    [W_MODULE.ATTRIBUTE.WIDTH] = 90,
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("number_of_people"),
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data ~= nil then
        subItem:SetText(tostring(data.memberCount))
        ChangeColorForPlayer(subItem, data.isMine)
      else
        subItem:SetText("")
      end
    end
  },
  record_time = {
    [W_MODULE.ATTRIBUTE.WIDTH] = 140,
    [W_MODULE.ATTRIBUTE.TEXT] = locale.ranking.recordTime,
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data ~= nil then
        local str = rankLocale.timeFilter.record(data)
        subItem:SetText(str)
        ChangeColorForPlayer(subItem, data.isMine)
      else
        subItem:SetText("")
      end
    end
  },
  server_name = {
    [W_MODULE.ATTRIBUTE.WIDTH] = 120,
    [W_MODULE.ATTRIBUTE.TEXT] = "",
    [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
    [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, rowIndex, listCtrl, colIndex)
      local inset = 10
      subItem.style:SetEllipsis(true)
      subItem:SetInset(inset, 0, inset, 0)
      F_TEXT.ApplyAutoEllipsisTooltipText(subItem, inset * 2)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
      if data ~= nil then
        subItem:SetText(tostring(data.worldName))
        ChangeColorForPlayer(subItem, data.isMine)
      else
        subItem:SetText("")
      end
    end
  }
}
local COLUMN_INFO = {
  [RK_CHARACTER_GEAR_SCORE] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 160,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("gear_score"),
      [W_MODULE.ATTRIBUTE.COLUMN_TOOLTIP] = GetCommonText("ranking_tip_gear_score_value"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(tostring(data.score))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 160,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("detail_score"),
      [W_MODULE.ATTRIBUTE.COLUMN_TOOLTIP] = GetCommonText("ranking_tip_gear_score_detail_value"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          local score = tonumber(data.score)
          local bareScore = tonumber(data.bareScore)
          local extScore = score - bareScore
          local str = string.format("%d + %d", bareScore, extScore)
          subItem:SetText(str)
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.server_name
  },
  [RK_ITEM_SCORE] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(GetCommonText("owner")),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 180,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("equipment_name"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, rowIndex, listCtrl, colIndex)
        subItem.style:SetColorByKey("default")
        subItem:SetInset(10, 0, 10, 0)
        subItem.style:SetEllipsis(true)
        subItem.style:SetAlign(ALIGN_LEFT)
        F_TEXT.ApplyAutoEllipsisTooltipText(subItem)
      end,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(tostring(data.itemName or ""))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 140,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("gear_score"),
      [W_MODULE.ATTRIBUTE.COLUMN_TOOLTIP] = GetCommonText("ranking_tip_item_score_value"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          local score = tonumber(data.score)
          local bareScore = tonumber(data.bareScore)
          local extScore = score - bareScore
          local str = string.format("%d (%d + %d)", score, bareScore, extScore)
          subItem:SetText(str)
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.server_name
  },
  [RK_HEIR_LEVEL] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 160,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("heir_level"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(tostring(data.heirLevel))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 160,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ranking_exp_percent"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%.2f", string.sub(data.heirExpPercent, 1, 5)))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.server_name
  },
  [RK_INSTANCE_RATING] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 80,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ranking"),
      [W_MODULE.ATTRIBUTE.COLUMN_TOOLTIP] = GetCommonText("ranking_tip_battle_field_score"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(tostring(data.rating))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 80,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("win_ratio"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%.2f", string.sub(data.heirExpPercent, 1, 5)))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 80,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("kill_count"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%d", data.kill))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 80,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("death_count"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%d", data.death))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.server_name
  },
  [RK_EXPEDITION_GEAR_SCORE] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.expedition_level,
    BASIC_COLUMN_INFO.expedition_name,
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 130,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("gear_score"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          local str = F_TEXT.SetSlashFormat(data.totalGearScore, data.totalGearScore / data.memberCount)
          subItem:SetText(str)
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.expedition_member,
    BASIC_COLUMN_INFO.server_name
  },
  [RK_EXPEDITION_BATTLE_RECORD] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.expedition_level,
    BASIC_COLUMN_INFO.expedition_name,
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 130,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("expedition_rank_category_battle_record"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          local str = F_TEXT.SetSlashFormat(data.win, data.lose)
          subItem:SetText(str)
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.expedition_member,
    BASIC_COLUMN_INFO.server_name
  },
  [RK_EXPEDITION_INSTANCE_RATING] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.expedition_name,
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 140,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("score"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(tostring(data.rating))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 140,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("win_ratio"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%.1f%%", data.winRatio / 100))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.server_name
  },
  [RK_FISHING_SUM] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 180,
      [W_MODULE.ATTRIBUTE.TEXT] = rankLocale:GetStringBySpace(GetCommonText("weight_sum"), string.format("(%s)", GetCommonText("kilogram"))),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if setValue then
          subItem:SetText(string.format("%.2f", data.weight / 1000))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.record_time,
    BASIC_COLUMN_INFO.server_name
  },
  [RK_FISHING_TOP] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 180,
      [W_MODULE.ATTRIBUTE.TEXT] = rankLocale:GetStringBySpace(GetCommonText("most_length"), string.format("(%s)", GetCommonText("centimeter"))),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%.2f", data.length / 1000))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.record_time,
    BASIC_COLUMN_INFO.server_name
  },
  [RK_GOODS_VALUE] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 180,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("goods_value"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%s", data.value))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.record_time,
    BASIC_COLUMN_INFO.server_name
  },
  [RK_ZONE_SCORE_SUM_BY_QUEST_COMPLETE] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 320,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("cumulative_observation_score"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%s", data.value))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.server_name
  },
  [RK_GAME_POINTS] = {
    BASIC_COLUMN_INFO.rank,
    BASIC_COLUMN_INFO.placing,
    BASIC_COLUMN_INFO.character_name(),
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 320,
      [W_MODULE.ATTRIBUTE.TEXT] = "",
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data ~= nil then
          subItem:SetText(string.format("%s", data.value))
          ChangeColorForPlayer(subItem, data.isMine)
        else
          subItem:SetText("")
        end
      end
    },
    BASIC_COLUMN_INFO.server_name
  }
}
local function CreateSnapshot(rankKind, parent)
  local curRankType
  local frame = W_MODULE:Create(string.format("snapshot_%d", rankKind), parent, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 20,
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_LINE_INSET] = 60,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.ROW_CLICK_FUNC] = function(moduleFrame, item, arg, data)
      if arg == "RightButton" and X2Rank:IsRankerQueriable(curRankType) == true and data ~= nil and data.privacyStatus == 0 then
        ActivateRankerPopupMenu(item, data.worldId, data.charId)
      end
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = COLUMN_INFO[rankKind]
  })
  local columnCount = #COLUMN_INFO[rankKind]
  local worldCombo = W_CTRL.CreateComboBox("worldCombo", frame)
  worldCombo:SetWidth(frame.listCtrl.column[columnCount]:GetWidth() - 8)
  worldCombo:AddAnchor("TOPLEFT", frame.listCtrl.column[columnCount], "TOPLEFT", 4, 4)
  local worldInfos
  function frame:Init(rankType)
    curRankType = rankType
    worldInfos = X2Rank:GetRankDivisions(rankType)
    worldCombo:AppendItems(BuildWorldName(worldInfos), false)
    if rankKind == RK_INSTANCE_RATING then
      local instanceColumnWidth = {
        60,
        55,
        180,
        80,
        80,
        80,
        80,
        120
      }
      if X2Rank:IsRankRatingOnly(rankType) then
        instanceColumnWidth = {
          60,
          55,
          180,
          160,
          160,
          0,
          0,
          120
        }
      end
      for i = 1, #instanceColumnWidth do
        self.listCtrl:SetColumnWidth(i, instanceColumnWidth[i])
        self.listCtrl.column[i]:Show(instanceColumnWidth[i] > 0)
      end
    elseif rankKind == RK_GAME_POINTS then
      local detailKind, detailMethod = X2Rank:GetGamePointDetail(rankType)
      local columnText = {
        {
          GetCommonText("get_exp"),
          ""
        },
        {
          GetCommonText("get_honor_point"),
          GetCommonText("use_honor_point")
        },
        {
          GetCommonText("get_living_point"),
          GetCommonText("use_living_point")
        },
        {
          "",
          GetCommonText("use_labor_power")
        }
      }
      self.listCtrl.column[4]:SetText(columnText[detailKind + 1][detailMethod + 1])
    end
  end
  function frame:GetCurrentDivision()
    local idx = worldCombo:GetSelectedIndex()
    return worldInfos[idx].worldId
  end
  function frame:FillData(rankType)
    local divisionId = self:GetCurrentDivision()
    local rankDatas
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      rankDatas = X2Rank:GetSnapshot(rankType, divisionId)
    else
      rankDatas = X2Rank:GetRewardSnapshot(rankType, divisionId)
    end
    local checkTier = 0
    for i = 1, #rankDatas do
      if checkTier ~= rankDatas[i].tier then
        rankDatas[i].tierLeader = true
        checkTier = rankDatas[i].tier
      else
        rankDatas[i].tierLeader = false
      end
    end
    self:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = rankDatas
    })
  end
  frame.worldCombo = worldCombo
  return frame
end
function CreateSnapshotFrames(rankInfos, parent)
  local createdSnapshots = {}
  local snapshotSet = {}
  for i = 1, #rankInfos do
    local rankKind = rankInfos[i].rankKind
    if snapshotSet[rankKind] == nil then
      snapshotSet[rankKind] = CreateSnapshot(rankKind, parent)
    end
    createdSnapshots[i] = snapshotSet[rankKind]
  end
  return createdSnapshots
end
