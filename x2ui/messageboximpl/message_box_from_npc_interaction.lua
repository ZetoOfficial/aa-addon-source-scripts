local w = CreateEmptyWindow("message_box_from_npc_interaction", "UIParent")
local function CreateNpcInteractionMessageBoxHandleWindow(id)
  local wnd = w:CreateChildWidget("window", id, 0, true)
  wnd:Show(false)
  return wnd
end
local wnd = CreateNpcInteractionMessageBoxHandleWindow("stabler")
ADDON:RegisterContentWidget(UIC_STABLER, wnd)
function wnd:OnShow()
  local cost = X2:GetTotalRepairsForPetItems()
  if cost == 0 then
    AddMessageToSysMsgWindow(locale.stabler.needPet)
    X2Chat:DispatchChatMessage(CMF_SYSTEM, locale.stabler.needPet)
    wnd:Show(false)
    return
  end
  local function DialogHandler(dlgWnd)
    dlgWnd:SetTitle(locale.stabler.title)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(STABLER_TEXT, "confirmRevivePet")
    }
    dlgWnd:RegisterStack(W_MODULE:Create("textbox", dlgWnd, W_MODULE.TYPES.TEXTBOX, textData))
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.VALUE] = cost
    }
    dlgWnd:RegisterStack(W_MODULE:Create("cost", dlgWnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
    function dlgWnd:OkProc()
      X2:RepairPetItems()
      wnd:Show(false)
    end
    function dlgWnd:CancelProc()
      wnd:Show(false)
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, self:GetId())
end
wnd:SetHandler("OnShow", wnd.OnShow)
w.stabler = wnd
local wnd = CreateNpcInteractionMessageBoxHandleWindow("createExpedition")
ADDON:RegisterContentWidget(UIC_CREATE_EXPEDITION, wnd)
function wnd:OnShow()
  if X2Faction:GetMyExpeditionId() ~= 0 then
    local function DialogHandler(dlgWnd)
      dlgWnd:SetTitle(locale.expedition.creationFailTitle)
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = locale.expedition.creationFailMsg
      }
      dlgWnd:RegisterStack(W_MODULE:Create("textbox", dlgWnd, W_MODULE.TYPES.TEXTBOX, textData))
      function dlgWnd:OkProc()
        wnd:Show(false)
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, self:GetId(), {buttonType = DBT_OK})
    return
  end
  local sponsors = X2Faction:GetSponsorFaction()
  if sponsors == nil or #sponsors == 0 then
    return
  end
  local function DialogHandler(dlgWnd)
    dlgWnd:UseExpandWidth()
    dlgWnd:SetTitle(GetUIText(COMMON_TEXT, "create_expedition"))
    dlgWnd:RegisterStack(W_MODULE:Create("textbox", dlgWnd, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition_creation_desc")
    }))
    local processedIconData = {}
    for i, v in ipairs(sponsors) do
      v.previewPath = v.iconPath
      v.showTooltip = true
      v.tipType = "preview"
      local data = {info = v}
      table.insert(processedIconData, data)
    end
    local iconGroup = W_MODULE:Create("iconGroup", dlgWnd, W_MODULE.TYPES.ICON_GROUP_TITLE_BOX, {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "support_faction")
      },
      iconGroupInfo = {
        newLineCount = 8,
        maxIconCount = #sponsors,
        iconType = "faction",
        iconInfo = processedIconData,
        [W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON] = {use = true}
      }
    })
    dlgWnd:RegisterStack(iconGroup)
    local scrollTitleBox = W_MODULE:Create("scrollTitleBox", dlgWnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "support_faction_desc")
      }
    })
    dlgWnd:RegisterStack(scrollTitleBox)
    local selectedFactionId
    iconGroup:SetDataPartially(W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC, function(arg, index, info)
      if arg ~= "LeftButton" then
        return
      end
      local sponsorInfo = sponsors[index]
      if sponsorInfo == nil then
        return
      end
      selectedFactionId = sponsorInfo.factionId
      scrollTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.TEXT, sponsorInfo.desc)
    end)
    iconGroup:SetDataPartially(W_MODULE.ATTRIBUTE.HIGHLIGHTED_ICON_SELECTED_IDX, 1)
    local editboxKey = "editboxTitlebox"
    dlgWnd:RegisterStack(W_MODULE:Create(editboxKey, dlgWnd, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {action = "create", namePolicy = NRT_FACTION}))
    dlgWnd:RegisterModuleOkProc(editboxKey, function(inputed)
      if selectedFactionId == nil then
        return
      end
      X2Faction:CreateExpedition(inputed, selectedFactionId)
    end)
    dlgWnd:RegisterStack(W_MODULE:Create("cost", dlgWnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.VALUE] = EXPEDITION_CREATE_COST
    }))
    function dlgWnd:OkProc()
      wnd:Show(false)
    end
    function dlgWnd:CancelProc()
      wnd:Show(false)
    end
    function dlgWnd:GetOkSound()
      return "message_box_create_expedtion"
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, self:GetId())
end
wnd:SetHandler("OnShow", wnd.OnShow)
w.createExpedition = wnd
local wnd = CreateNpcInteractionMessageBoxHandleWindow("changeExpeditionName")
ADDON:RegisterContentWidget(UIC_RENAME_EXPEDITION, wnd)
function wnd:OnShow()
  if X2Faction:GetMyExpeditionId() ~= 0 then
    ShowDialogChangeNameExpedition(true, nil, wnd)
  end
end
wnd:SetHandler("OnShow", wnd.OnShow)
local events = {
  NPC_INTERACTION_END = function()
    if w.stabler:IsVisible() == true then
      w.stabler:Show(false)
    end
    if w.createExpedition:IsVisible() == true then
      w.createExpedition:Show(false)
    end
  end
}
w:SetHandler("OnEvent", function(this, event, ...)
  events[event](...)
end)
RegistUIEvent(w, events)
