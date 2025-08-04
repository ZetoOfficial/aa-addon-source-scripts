funcNamespaceTable = {}
widgetNamespaceTable = {}
function GetFuncInfo(nameSpaceTable, name)
  if nameSpaceTable == nil or nameSpaceTable.funcInfos == nil then
    UIParent:Warning(string.format("[Lua Error] nameSpaceTable func info is nil~!"))
    return
  end
  for idx, val in ipairs(nameSpaceTable.funcInfos) do
    if val.name == name then
      return val
    end
  end
  return nil
end
function RegistWidgetFuncInfo(nameSpaceTable, name, func, paramTable, desc)
  if name == nil or func == nil then
    UIParent:Warning(string.format("[Lua Error] can't regist function info. invalid arguments"))
    return
  end
  local funcInfo = GetFuncInfo(nameSpaceTable, name)
  if funcInfo then
    UIParent:Warning(string.format("[Lua Error] can't regist function info. already exist"))
    return
  end
  funcInfo = {}
  funcInfo.name = name
  funcInfo.func = func
  funcInfo.paramTable = paramTable or {"@widget"}
  funcInfo.desc = desc
  table.insert(nameSpaceTable.funcInfos, funcInfo)
end
local TableToFuncObject = function(nameSpaceTable)
  nameSpaceTable.funcInfos = {}
  for key, func in pairs(nameSpaceTable) do
    if type(func) == "function" then
      RegistWidgetFuncInfo(nameSpaceTable, key, func)
    end
  end
end
local function RegistNamesapceTable(namespaceTables)
  for key, tables in pairs(namespaceTables) do
    TableToFuncObject(tables)
  end
end
funcNamespaceTable.F_TEXT = F_TEXT
funcNamespaceTable.F_ANIMATION = F_ANIMATION
funcNamespaceTable.F_LAYOUT = F_LAYOUT
funcNamespaceTable.F_MONEY = F_MONEY
funcNamespaceTable.F_SOUND = F_SOUND
funcNamespaceTable.F_TEXTURE = F_TEXTURE
funcNamespaceTable.F_UNIT = F_UNIT
funcNamespaceTable.F_ETC = F_ETC
widgetNamespaceTable.W_ICON = W_ICON
widgetNamespaceTable.W_MONEY = W_MONEY
widgetNamespaceTable.W_UNIT = W_UNIT
widgetNamespaceTable.W_CTRL = W_CTRL
widgetNamespaceTable.W_BAR = W_BAR
widgetNamespaceTable.W_ETC = W_ETC
widgetNamespaceTable.W_TAB = W_TAB
RegistNamesapceTable(widgetNamespaceTable)
