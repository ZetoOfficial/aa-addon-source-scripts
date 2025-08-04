function ShowDialogCreateNameChatTab(tabId)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "create_name_chat_tab"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {action = "create", namePolicy = NRT_CHAT_TAB}))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Chat:AddNewChatTabByUser(tabId, inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
function ShowDialogChangeNameChatTab(tabId)
  local tabInfo = X2Chat:GetChatTabInfoTable(tabId)
  if tabInfo == nil then
    return
  end
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_chat_tab"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = tostring(tabInfo.name),
      namePolicy = NRT_CHAT_TAB
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Chat:RenameChatTabByUser(tabId, inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
function ShowDialogChangeFamilyAppellation(_, infoTable)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_family_title"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = infoTable[3],
      namePolicy = NRT_FAMILY_TITLE
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Family:ChangeTitle(infoTable[4], inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, infoTable[1]:GetId())
end
function ShowDialogChangeNameFamily(ownerWnd, originName)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_family"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = originName,
      namePolicy = NRT_FAMILY
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Family:ChangeName(inputed)
    end)
    local itemInfo = X2Family:GetChangeNameItem()
    dialog:RegisterStack(W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, {
      itemInfo = itemInfo,
      stack = {
        itemInfo.haveItemCount,
        itemInfo.useItemCount
      }
    }))
    local period = X2Family:GetRenameFamilyPeriod()
    if period ~= nil then
      dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
        type = "warning",
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "change_name_not_available_for_a_specific_days", tostring(period))
      }))
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogDelegateExpedition(ownerWnd)
  local DialogHandler = function(dialog)
    dialog:SetTitle(locale.expedition.delegate)
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {action = "delegate", namePolicy = NRT_CHARACTER}))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Faction:ChangeExpeditionOwner(inputed)
    end)
    dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition_delegate_dialog_warning")
    }))
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogChangeNameExpedition(byItem, triedName, ownerWnd)
  if not X2Player:GetFeatureSet().renameExpeditionByItem and byItem then
    return
  end
  local expeiditonId = X2Faction:GetMyExpeditionId()
  local dialogOwnerId = ownerWnd ~= nil and ownerWnd:GetId() or "UIParent"
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_expedition"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = triedName ~= nil and triedName or X2Faction:GetFactionName(expeiditonId, false),
      namePolicy = NRT_FACTION
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Faction:RenameExpedition(inputed, byItem)
    end)
    if byItem then
      local itemType, hasCount, needCount = X2Faction:GetRenameExpeditionItem()
      dialog:RegisterStack(W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, {
        itemInfo = X2Item:GetItemInfoByType(itemType),
        stack = {hasCount, needCount}
      }))
    end
    local period = X2Faction:GetRenameExpeditionPeriod()
    if period ~= nil then
      dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
        type = "warning",
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "change_name_not_available_for_a_specific_days", tostring(period))
      }))
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, dialogOwnerId)
end
UIParent:SetEventHandler("SHOW_RENAME_EXPEIDITON", ShowDialogChangeNameExpedition)
function ShowDialogCreateNameCustom(ownerWnd, systemAlertWindow)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "create_name_custom"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {action = "save", namePolicy = NRT_CHARACTER}))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      local result = X2Customizer:FindCustomSameNameFile(inputed)
      if result == CDR_INVALID_RESULT then
        local rlt, savePath = X2Customizer:SaveCustomData(inputed)
        if rlt == CDR_SAVE_SUCCESS then
          inputed = savePath
        end
        result = rlt
      end
      systemAlertWindow:HandleResult(result, inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogDeleteNameCharacter(ownerWnd, charIndex)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(LOGIN_DELETE_TEXT, "title"))
    dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "character_delete_dialog_content")
    }))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {action = "delete", namePolicy = NRT_CHARACTER}))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2LoginCharacter:DeleteCharacterCheckName(charIndex, inputed)
    end)
    dialog:RegisterStack(W_MODULE:Create("titleBox", dialog, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
      titleInfo = {type = "caution"},
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("character_delete_dialog_warning")
    }))
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
local lastCreateName
function ShowDialogCreateNameCharacter(ownerWnd)
  local isEdit = X2LoginCharacter:IsRecustomizing()
  local function DialogHandler(dialog)
    dialog:SetTitle(isEdit and GetUIText(CHARACTER_CREATE_TEXT, "confirmEditTitle") or GetUIText(CHARACTER_CREATE_TEXT, "confirmCreateTitle"))
    local editboxKey = "editboxFrame"
    local data = {namePolicy = NRT_CHARACTER}
    if isEdit then
      data.action = "change"
      data.name = lastCreateName ~= nil and lastCreateName or X2LoginCharacter:GetEditUnitName()
    else
      data.action = "create"
      data.name = lastCreateName ~= nil and lastCreateName or ""
    end
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, data))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      local info = {name = inputed}
      if isEdit then
        X2LoginCharacter:ApplyEditCharacter(info)
      else
        X2LoginCharacter:NewCharacter(info)
      end
      lastCreateName = inputed
    end)
    local preSelect = X2World:IsPreSelectCharacterPeriod()
    dialog:RegisterStack(W_MODULE:Create("warning", dialog, W_MODULE.TYPES.TEXTBOX, {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = preSelect and GetCommonText("pre_select_period_character_notice") or GetCommonText("cannot_change_character_name")
    }))
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogChangeNameCharacter(charIndex, name)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_common"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = name,
      namePolicy = NRT_CHARACTER
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2LoginCharacter:RenameCharacter(charIndex, inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
function ShowDialogChangeNameMate(target, ownerWnd)
  if target == "target" and X2Unit:GetTargetUnitId() == nil then
    return
  end
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_common"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = X2Unit:GetUnitNameById(X2Unit:GetUnitId(target)),
      namePolicy = NRT_SUMMONS
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Mate:SetMateName(X2Unit:GetUnitMateType(target), inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogChangeNameSlave(target, ownerWnd)
  if target == "target" and X2Unit:GetTargetUnitId() == nil then
    return
  end
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_common"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = X2Unit:GetUnitNameById(X2Unit:GetUnitId(target)),
      namePolicy = NRT_SUMMONS
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2SiegeWeapon:SetSiegeWeaponName(inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
function ShowDialogChangeNameHousing(ownerWnd)
  local DialogHandler = function(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_common"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = X2House:GetHouseName(),
      namePolicy = NRT_SUMMONS
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2House:SetHouseName(inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogChangeNameButler(ownerWnd, name)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_common"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = name,
      namePolicy = NRT_SUMMONS
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Butler:ChangeName(inputed)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogChangeNamePortal(ownerWnd, name, portalId)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_common"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = name,
      namePolicy = NRT_PORTAL
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Warp:RenamePortal(portalId, inputed, portal.itemTypeNumber)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogCreateNamePortal(ownerWnd)
  local DialogHandler = function(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "create_name_portal"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {action = "create", namePolicy = NRT_PORTAL}))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Warp:SavePortal(inputed, portal.itemTypeNumber)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogCreateNameExpeditionPortal(ownerWnd)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "create_name_portal"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {action = "create", namePolicy = NRT_PORTAL}))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Faction:SaveExpeditionPortal(inputed)
      ownerWnd:Init()
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogChangeNameExpeditionPortal(ownerWnd, name, portalId)
  local function DialogHandler(dialog)
    dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_common"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = name,
      namePolicy = NRT_PORTAL
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      X2Faction:RenameExpeditionPortal(portalId, inputed)
      ownerWnd:Init()
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
function ShowDialogChangeFactionRoleName(ownerWnd, policy)
  local function DialogHandler(dialog)
    local RP = GetRolePolicyList()
    dialog:SetTitle(GetUIText(EXPEDITION_TEXT, "change_name"))
    local editboxKey = "editboxFrame"
    dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
      action = "change",
      name = policy[RP.NAME],
      namePolicy = NRT_FACTION_ROLE
    }))
    dialog:RegisterModuleOkProc(editboxKey, function(inputed)
      policy[RP.NAME] = inputed
      X2Faction:ChangeExpeditionRolePolicy(policy)
    end)
  end
  X2DialogManager:RequestDialog(DialogHandler, ownerWnd:GetId())
end
