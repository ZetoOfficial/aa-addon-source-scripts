local impls = X2ItemGuide:GetImpls()
local implTabTexts = {}
for i, v in ipairs(impls) do
  table.insert(implTabTexts, v.name)
end
local categories = X2ItemGuide:GetCategories()
local categoryTable = {}
local categoryInfos = {}
for i, v in ipairs(categories) do
  local implTable = {}
  local cateInfo = {}
  for ia, aValue in ipairs(v) do
    local aInfo = {}
    if aValue.bInfos == nil then
      aInfo.value = aValue.aType
      local info = {
        type = "a",
        value = aInfo.value
      }
      table.insert(cateInfo, info)
    else
      aInfo.opened = true
      local childTable = {}
      for ib, bValue in ipairs(aValue.bInfos) do
        local bInfo = {
          text = bValue.name,
          value = bValue.bType
        }
        table.insert(childTable, bInfo)
        local info = {
          parentA = aValue.aType,
          type = "b",
          value = bInfo.value
        }
        table.insert(cateInfo, info)
      end
      aInfo.child = childTable
    end
    aInfo.text = aValue.name
    table.insert(implTable, aInfo)
  end
  table.insert(categoryInfos, cateInfo)
  table.insert(categoryTable, implTable)
end
local lootCategories = {
  {
    IGLMC_CRAFT,
    IGLMC_OTHER_CRAFT,
    IGLMC_INDUN,
    IGLMC_BOSS,
    IGLMC_ETC
  },
  {
    IGLMC_CRAFT,
    IGLMC_ETC,
    IGLMC_SHOP,
    IGLMC_EVENT,
    IGLMC_INGAME_SHOP
  },
  {
    IGLMC_CRAFT,
    IGLMC_ETC,
    IGLMC_SHOP,
    IGLMC_EVENT,
    IGLMC_INGAME_SHOP
  },
  {
    IGLMC_CRAFT,
    IGLMC_ETC,
    IGLMC_SHOP,
    IGLMC_EVENT,
    IGLMC_INGAME_SHOP,
    IGLMC_REBUILDING
  },
  {
    IGLMC_CRAFT,
    IGLMC_ETC,
    IGLMC_SHOP,
    IGLMC_INGAME_SHOP,
    IGLMC_INDUN,
    IGLMC_BOSS,
    IGLMC_SOCKET_CHANGE
  },
  {
    IGLMC_CRAFT,
    IGLMC_INDUN,
    IGLMC_BOSS,
    IGLMC_ETC
  }
}
ITEM_GUIDE = {}
function ITEM_GUIDE.GetImplTabTexts()
  return implTabTexts
end
function ITEM_GUIDE.IsItemImpl(index)
  return impls[index].type == 1
end
function ITEM_GUIDE.GetCategories(key)
  return categoryTable[key]
end
function ITEM_GUIDE.GetCategory(impl, value)
  for i, v in pairs(categoryInfos[impl]) do
    if v.value == value then
      if v.type == "a" then
        return v.value, 0
      else
        return v.parentA, v.value
      end
    end
  end
  return 0, 0
end
function ITEM_GUIDE.GetLootCategoryInfo(index)
  return lootCategories[index]
end
