function SetViewOfFriendTabWindow(window)
  local tab = window:GetParent()
  local upperSection = CreatePeopleCountSection("upperSection", window)
  tab:RegisterStack(FRIEND_TAB.FRIEND, upperSection)
  FRIEND_COL = {
    NAME = 1,
    LV = 2,
    CLASS = 3,
    POS = 4,
    RACE = 5,
    ONLINE = 6,
    PARTY = 7,
    HEIR_LV = 8,
    FACTION = 9,
    CHK = 10
  }
  local GetConvertingPosString = function(isOnline, posInfo)
    local posStr = ""
    if isOnline then
      posStr = tostring(table.concat(posInfo, " < "))
    else
      posStr = GetWorldLeaveTime(posInfo)
    end
    return posStr
  end
  local function CreateFriendList(id, parent)
    local friendList = W_MODULE:Create(id, parent, W_MODULE.TYPES.LISTCTRL, nil, {
      [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
      [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
      [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
      [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
      [W_MODULE.ATTRIBUTE.ROW_COUNT] = COMMUNITY_MEMBER_LIST_ROW_COUNT,
      [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
      [W_MODULE.ATTRIBUTE.USE_CHECKBOX] = true,
      [W_MODULE.ATTRIBUTE.USE_ALL_CHECKBOX] = true,
      [W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC] = function()
        local data = parent.frame:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
        if data == nil then
          parent.invitePartyButton:Enable(false)
          return
        end
        parent.invitePartyButton:Enable(true)
      end,
      [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
        local data = parent.frame:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
        if data == nil then
          return
        end
      end,
      [W_MODULE.ATTRIBUTE.ROW_CLICK_FUNC] = function(listCtrl, row, clickButton, data)
        if clickButton ~= "RightButton" then
          return
        end
        if data[FRIEND_COL.NAME] == nil then
          return
        end
        ActivateFriendMemberPopupMenu(window, data[FRIEND_COL.NAME], data[FRIEND_COL.PARTY], data[FRIEND_COL.ONLINE])
      end,
      [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 237,
          [W_MODULE.ATTRIBUTE.TEXT] = locale.faction.name,
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            local leftInset = row:GetCheckboxWidth()
            local offset = 2
            local icon = W_ICON.CreatePartyIconWidget(subItem)
            icon:Show(true)
            icon:AddAnchor("RIGHT", subItem, -offset, 0)
            local rightInset = icon:GetWidth() + offset + 5
            subItem:Show(true)
            subItem:SetInset(leftInset, 0, rightInset, 0)
            subItem.style:SetAlign(ALIGN_LEFT)
            F_TEXT.ApplyAutoEllipsisTooltipText(subItem, leftInset + rightInset)
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data == nil then
              subItem:SetText("")
              subItem.icon:Show(false)
              return
            end
            subItem:SetText(data[FRIEND_COL.NAME])
            subItem.icon:Show(data[FRIEND_COL.PARTY])
            ChangeSubItemTextColorForOnline(subItem, data[FRIEND_COL.ONLINE])
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
            [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
              return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] < r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
            end,
            [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
              return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] > r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
            end
          }
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 80,
          [W_MODULE.ATTRIBUTE.TEXT] = relationshipLocale:GetLevelText(),
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data == nil then
              subItem:SetText("")
              return
            end
            local color = data[FRIEND_COL.ONLINE] and F_COLOR.GetColor("default", true) or F_COLOR.GetColor("gray", true)
            subItem:SetText(GetLevelToString(data[FRIEND_COL.LV] + data[FRIEND_COL.HEIR_LV], color, data[FRIEND_COL.ONLINE] == false))
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
            [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
              local lLevel = l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.LV] + l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.HEIR_LV]
              local rLevel = r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.LV] + r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.HEIR_LV]
              if lLevel == rLevel then
                return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] < r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
              end
              return lLevel < rLevel
            end,
            [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
              local lLevel = l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.LV] + l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.HEIR_LV]
              local rLevel = r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.LV] + r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.HEIR_LV]
              if lLevel == rLevel then
                return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] > r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
              end
              return lLevel > rLevel
            end
          }
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 130,
          [W_MODULE.ATTRIBUTE.TEXT] = locale.community.faction,
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data == nil then
              subItem:SetText("")
              return
            end
            subItem:SetText(X2Unit:GetTopLevelFactionNameById(data[FRIEND_COL.FACTION]))
            ChangeSubItemTextColorForOnline(subItem, data[FRIEND_COL.ONLINE])
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
            [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
              local lFaction = X2Unit:GetTopLevelFactionNameById(l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.FACTION])
              local rFaction = X2Unit:GetTopLevelFactionNameById(r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.FACTION])
              if lFaction == rFaction then
                return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] < r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
              end
              return lFaction < rFaction
            end,
            [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
              local lFaction = X2Unit:GetTopLevelFactionNameById(l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.FACTION])
              local rFaction = X2Unit:GetTopLevelFactionNameById(r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.FACTION])
              if lFaction == rFaction then
                return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] > r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
              end
              return lFaction > rFaction
            end
          }
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 130,
          [W_MODULE.ATTRIBUTE.TEXT] = locale.community.job,
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data == nil then
              subItem:SetText("")
              return
            end
            subItem:SetText(F_UNIT.GetCombinedAbilityName(data[FRIEND_COL.CLASS][1], data[FRIEND_COL.CLASS][2], data[FRIEND_COL.CLASS][3]))
            ChangeSubItemTextColorForOnline(subItem, data[FRIEND_COL.ONLINE])
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
            [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
              local lClass = F_UNIT.GetCombinedAbilityName(l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][1], l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][2], l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][3])
              local rClass = F_UNIT.GetCombinedAbilityName(r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][1], r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][2], r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][3])
              if lClass == rClass then
                return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] < r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
              end
              return lClass < rClass
            end,
            [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
              local lClass = F_UNIT.GetCombinedAbilityName(l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][1], l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][2], l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][3])
              local rClass = F_UNIT.GetCombinedAbilityName(r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][1], r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][2], r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.CLASS][3])
              if lClass == rClass then
                return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] > r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
              end
              return lClass > rClass
            end
          }
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 261,
          [W_MODULE.ATTRIBUTE.TEXT] = locale.community.position,
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            local offset = 10
            subItem:SetInset(offset, 0, offset, 0)
            subItem.style:SetAlign(ALIGN_LEFT)
            subItem.style:SetColorByKey("default")
            F_TEXT.ApplyAutoEllipsisTooltipText(subItem, offset * 2)
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data == nil then
              subItem:SetText("")
              return
            end
            local posStr = GetConvertingPosString(data[FRIEND_COL.ONLINE], data[FRIEND_COL.POS])
            subItem:SetText(posStr)
            ChangeSubItemTextColorForOnline(subItem, data[FRIEND_COL.ONLINE])
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
            [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
              local lPos = GetConvertingPosString(l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.ONLINE], l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.POS])
              local rPos = GetConvertingPosString(r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.ONLINE], r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.POS])
              if lPos == rPos then
                return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] < r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
              end
              return lPos < rPos
            end,
            [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
              local lPos = GetConvertingPosString(l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.ONLINE], l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.POS])
              local rPos = GetConvertingPosString(r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.ONLINE], r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.POS])
              if lPos == rPos then
                return l[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME] > r[LISTCTRL_DATA_FORMAT.DATA][FRIEND_COL.NAME]
              end
              return lPos > rPos
            end
          }
        }
      }
    })
    return friendList
  end
  local friendList = CreateFriendList("friendList", window)
  tab:RegisterStack(FRIEND_TAB.FRIEND, friendList)
  window.frame = friendList
  function friendList:IsAllChecked()
    for i = 1, friendList:GetDataCount() do
      local data = friendList:GetDataByDataIndex(i, 1)
      if data[FRIEND_COL.ONLINE] and not data[FRIEND_COL.CHK] then
        return false
      end
    end
    return true
  end
  local invitePartyButton = window:CreateChildWidget("button", "invitePartyButton", 0, true)
  invitePartyButton:Enable(false)
  invitePartyButton:SetText(locale.expedition.inviteParty)
  invitePartyButton:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  invitePartyButton:SetStyle("text_default")
  window.invitePartyButton = invitePartyButton
  local modalLoadingWindow = CreateLoadingTextureSet(window)
  modalLoadingWindow:AddAnchor("TOPLEFT", friendList, 0, 0)
  modalLoadingWindow:AddAnchor("BOTTOMRIGHT", friendList, 0, 0)
end
