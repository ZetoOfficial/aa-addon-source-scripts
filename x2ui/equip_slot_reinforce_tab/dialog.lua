function ShowEquipSlotReinforceExpandDialog(parentId)
  local DialogHandler = function(wnd)
    local maxPageCount = X2EquipSlotReinforce:GetMaxPageCount()
    local curPageCount = X2EquipSlotReinforce:GetPageCount()
    wnd:SetTitle(GetUIText(COMMON_TEXT, "expand_slot_count"))
    local changeData = {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "add_slot_count")
      },
      left = {
        UpdateValueFunc = function(leftValueWidget)
          leftValueWidget:SetText(GetUIText(COMMON_TEXT, "amount", tostring(curPageCount)))
        end
      },
      right = {
        UpdateValueFunc = function(rightValueWidget)
          rightValueWidget:SetText(GetUIText(COMMON_TEXT, "amount", tostring(curPageCount + 1)))
        end
      }
    }
    wnd:RegisterStack(W_MODULE:Create("changeData", wnd, W_MODULE.TYPES.CHANGE_BOX_A, changeData))
    local itemType, requireItemInfo, hasCount, needCount = X2EquipSlotReinforce:GetExpandItemInfo()
    local itemData = {
      itemInfo = requireItemInfo,
      stack = {hasCount, needCount}
    }
    wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
    local textData = {
      type = "default",
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expandable_count", tostring(curPageCount), tostring(maxPageCount))
    }
    wnd:RegisterStack(W_MODULE:Create("textData", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    function wnd:OkProc()
      X2EquipSlotReinforce:ExpandPage()
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, parentId)
end
