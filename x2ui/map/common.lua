WMS_WORLD = 1
WMS_CONTINENT = 2
WMS_ZONE = 3
WMS_CITY = 4
WORLDMAP_VISIBLE_WIDTH = 928
WORLDMAP_VISIBLE_HEIGHT = 556
local M_ICON_PATH = TEXTURE_PATH.MAP_ICON
M_ICON_EXTENT = 24
M_TOOLTIP_OFFSET_X = 18
M_TOOLTIP_OFFSET_Y = 0
M_TOOLTIP_OFFSET_REVERSE_X = 0
M_TOOLTIP_OFFSET_REVERSE_Y = 15
PING_TYPE_PING = 1
PING_TYPE_ENEMY = 2
PING_TYPE_ATTACK = 3
PING_TYPE_LINE = 4
PING_TYPE_ERASER = 5
pingPushed = {
  [PING_TYPE_PING] = false,
  [PING_TYPE_ENEMY] = false,
  [PING_TYPE_ATTACK] = false,
  [PING_TYPE_LINE] = false,
  [PING_TYPE_ERASER] = false
}
X2Map:SetShipCoords(M_ICON_PATH, {
  "ship_01",
  "ship_02",
  "ship_03",
  "ship_04"
})
X2Map:SetNotifyCoords(M_ICON_PATH, {
  "quest_dingbat_main",
  "quest_dingbat_1",
  "quest_dingbat_2",
  "quest_dingbat_3",
  "quest_dingbat_4",
  "quest_dingbat_5",
  "quest_dingbat_6",
  "quest_dingbat_7",
  "quest_dingbat_8",
  "quest_dingbat_9",
  "quest_dingbat_star",
  "chronicle"
})
X2Map:SetNotifyAreaCoords(M_ICON_PATH, {
  "quest_dingbat_main",
  "quest_area_1",
  "quest_area_2",
  "quest_area_3",
  "quest_area_4",
  "quest_area_5",
  "quest_area_6",
  "quest_area_7",
  "quest_area_8",
  "quest_area_9",
  "quest_dingbat_star",
  "chronicle"
})
AREA_COLOR_ALPHA = 4602678819172646912
local notifyAreaColors = {
  {
    40,
    148,
    63,
    AREA_COLOR_ALPHA
  },
  {
    194,
    96,
    107,
    AREA_COLOR_ALPHA
  },
  {
    211,
    163,
    60,
    AREA_COLOR_ALPHA
  },
  {
    138,
    166,
    40,
    AREA_COLOR_ALPHA
  },
  {
    210,
    106,
    29,
    AREA_COLOR_ALPHA
  },
  {
    40,
    148,
    63,
    AREA_COLOR_ALPHA
  },
  {
    55,
    95,
    223,
    AREA_COLOR_ALPHA
  },
  {
    73,
    167,
    211,
    AREA_COLOR_ALPHA
  },
  {
    225,
    150,
    219,
    AREA_COLOR_ALPHA
  },
  {
    142,
    76,
    203,
    AREA_COLOR_ALPHA
  },
  {
    255,
    227,
    98,
    AREA_COLOR_ALPHA
  }
}
X2Map:SetNotifyAreaColors(#notifyAreaColors, notifyAreaColors)
local safeAreaTextureSettings = {
  {
    "ui/map/sircle_small.dds",
    "sircle_small",
    "sky",
    "orange"
  },
  {
    "ui/map/sircle_medium.dds",
    "sircle_medium",
    "sky",
    "orange"
  },
  {
    "ui/map/sircle_big.dds",
    "sircle_big",
    "sky",
    "orange"
  }
}
X2Map:SetSafeAreaTextureSettings(#safeAreaTextureSettings, safeAreaTextureSettings)
function StartNotifyQuestEffect(questType, start)
  local decalIndex = GetNotifierDecal(questType)
  if decalIndex ~= nil then
    if X2Quest:IsSagaQuest(questType) then
      decalIndex = SAGA_QUEST_NOTIFIER_MARK
    end
    worldmap:StartNotifyQuestEffect(decalIndex, questType, start)
    roadmap:StartNotifyQuestEffect(decalIndex, questType, start)
  end
end
function CreateEffect(parent, anchor, type)
  local path = "ui/effect/map.dds"
  local effect = {}
  local key
  local extent = {}
  if type == "portal" then
    key = "portal"
    extent = {14, 8}
  else
    key = "default"
    extent = {14, 14}
  end
  effect[1] = parent:CreateEffectDrawableByKey(path, key, "artwork")
  effect[1]:SetExtent(extent[1], extent[2])
  effect[1]:SetRepeatCount(5)
  effect[1]:SetEffectPriority(1, "alpha", 4602678819172646912, 4600877379321698714)
  effect[1]:SetEffectScale(1, 1, 4609434218613702656, 1, 4609434218613702656)
  effect[1]:SetEffectInitialColor(1, 1, 1, 1, 4596373779694328218)
  effect[1]:SetEffectFinalColor(1, 1, 1, 1, 4605380978949069210)
  effect[1]:SetEffectPriority(2, "alpha", 4602678819172646912, 4599075939470750515)
  effect[1]:SetEffectScale(2, 4609434218613702656, 4611235658464650854, 4609434218613702656, 4611235658464650854)
  effect[1]:SetEffectInitialColor(2, 1, 1, 1, 4605380978949069210)
  effect[1]:SetEffectFinalColor(2, 1, 1, 1, 0)
  effect[1]:AddAnchor("CENTER", anchor, 0, 0)
  if type == "portal" then
    key = "portal"
    extent = {22, 14}
  else
    key = "default"
    extent = {23, 13}
  end
  effect[2] = parent:CreateEffectDrawableByKey(path, key, "artwork")
  effect[1]:SetExtent(extent[1], extent[2])
  effect[2]:SetRepeatCount(5)
  effect[2]:SetEffectPriority(1, "alpha", 4602678819172646912, 4600877379321698714)
  effect[2]:SetEffectScale(1, 4604480259023595110, 4609434218613702656, 4604480259023595110, 4609434218613702656)
  effect[2]:SetEffectInitialColor(1, 1, 1, 1, 4596373779694328218)
  effect[2]:SetEffectFinalColor(1, 1, 1, 1, 4605380978949069210)
  effect[2]:SetEffectPriority(2, "alpha", 4602678819172646912, 4600877379321698714)
  effect[2]:SetEffectScale(2, 4609434218613702656, 4611235658464650854, 4609434218613702656, 4611235658464650854)
  effect[2]:SetEffectInitialColor(2, 1, 1, 1, 4605380978949069210)
  effect[2]:SetEffectFinalColor(2, 1, 1, 1, 0)
  effect[2]:AddAnchor("CENTER", anchor, 0, 0)
  function effect:SetStartEffect(isShow)
    effect[1]:SetStartEffect(isShow)
    effect[2]:SetStartEffect(isShow)
  end
  function effect:SetVisible(isShow)
    effect[1]:SetVisible(isShow)
    effect[2]:SetVisible(isShow)
  end
  function effect:SetRepeatCount(count)
    effect[1]:SetRepeatCount(count)
    effect[2]:SetRepeatCount(count)
  end
  local textureInfo = UIParent:GetTextureData(path, "default")
  function effect:SetEffectColor(key)
    if textureInfo == nil then
      return
    end
    if textureInfo.colors == nil then
      return
    end
    local color = textureInfo.colors[key]
    if color == nil then
      return
    end
    effect[1]:SetEffectInitialColor(1, color[1], color[2], color[3], 4596373779694328218)
    effect[1]:SetEffectFinalColor(1, color[1], color[2], color[3], 4605380978949069210)
    effect[1]:SetEffectInitialColor(2, color[1], color[2], color[3], 4605380978949069210)
    effect[1]:SetEffectFinalColor(2, color[1], color[2], color[3], 0)
    effect[2]:SetEffectInitialColor(1, color[1], color[2], color[3], 4596373779694328218)
    effect[2]:SetEffectFinalColor(1, color[1], color[2], color[3], 4605380978949069210)
    effect[2]:SetEffectInitialColor(2, color[1], color[2], color[3], 4605380978949069210)
    effect[2]:SetEffectFinalColor(2, color[1], color[2], color[3], 0)
  end
  if type == "portal" then
  elseif type == "ping" then
    effect:SetEffectColor("yellow")
  else
    effect:SetEffectColor("blue")
  end
  return effect
end
