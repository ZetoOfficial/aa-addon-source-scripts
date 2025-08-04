local CofferInteractionStart = function()
  local DialogHandler = function(dialog)
    dialog:UseExpandWidth()
    dialog:SetTitle(X2Locale:LocalizeUiText(WINDOW_TITLE_TEXT, "coffer"))
    local headerTable = W_MODULE:Create("headerTable", dialog, W_MODULE.TYPES.HEADER_TABLE_B, {
      title = X2Locale:LocalizeUiText(COMMON_TEXT, "coffer_info_title"),
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = inventoryLocale.coffer_permission.leftPresetWidth
    })
    dialog:RegisterStack(headerTable)
    headerTable:AddRow("cofferInfo", {
      title = {
        string = X2Locale:LocalizeUiText(COMMON_TEXT, "name")
      },
      value = {
        string = X2Coffer:GetHouseCofferName()
      }
    })
    headerTable:AddRow("slotInfo", {
      title = {
        string = X2Locale:LocalizeUiText(COMMON_TEXT, "coffer_slot_title")
      },
      value = {
        string = GetCommonText("coffer_slot_size", tostring(X2Coffer:GetHouseCofferSlotSize()))
      }
    })
    local radioTitleBox = W_MODULE:Create("radioTitleBox", dialog, W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX, {
      titleInfo = {
        title = GetUIText(HOUSING_TEXT, "permissionTitle")
      }
    }, {
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_TYPE] = "grid",
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = locale.housing.permissions
    })
    dialog:RegisterStack(radioTitleBox)
    local permission, available = X2Coffer:GetHouseCofferPermission()
    if permission == nil then
      permission = 1
    end
    radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.SELECT_INDEX, radioTitleBox:GetIndexByValue(permission))
    radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_ENABLE, available)
    function dialog:OkProc()
      X2Coffer:SetHouseCofferPermission(radioTitleBox:GetCheckedData())
    end
    local events = {
      INTERACTION_END = function()
        dialog:OnClose()
      end
    }
    dialog:SetHandler("OnEvent", function(this, event, ...)
      events[event](...)
    end)
    RegistUIEvent(dialog, events)
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
UIParent:SetEventHandler("COFFER_INTERACTION_START", CofferInteractionStart)
