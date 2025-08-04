local ML = GetTabViewOrderList()
local RP = GetRolePolicyList()
function SetViewOfExpeditionMemberList(id, parent)
  local tab = parent:GetParent()
  local upperSection = CreatePeopleCountSection("upperSection", parent)
  upperSection.viewOffMember:SetEnableCheckButton(true)
  tab:RegisterStack(EXPEDITION_TAB_MENU_IDX.MEMBERS, upperSection)
  EXPEDITION_MEMBER_COL = {
    NAME = 1,
    LV = 2,
    CLASS = 3,
    ROLE = 4,
    CONNECTION_STATUS = 5,
    MEMO = 6,
    ONLINE = 7,
    PARTY = 8,
    CONTRIBUTION = 9,
    HEIR_LV = 10,
    WEEKLY_CONTRIBUTION_POINT = 11,
    CHK = 12
  }
  local frame = W_MODULE:Create("frame", parent, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = COMMUNITY_MEMBER_LIST_ROW_COUNT,
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.USE_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.USE_ALL_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.USE_DEFAULT_SORT_WHEN_SET_DATA] = false,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.PAGE_CHANGED_PROC] = function(pageIndex, countPerPage)
      parent:RequestMemberInfo()
    end,
    [W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC] = function(checked, data)
      local count = parent.frame:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA_COUNT)
      parent.buttonSet:UpdateButton("inviteRaid", {
        [W_MODULE.ATTRIBUTE.ENABLE] = count > 0
      })
      parent.buttonSet:UpdateButton("summon", {
        [W_MODULE.ATTRIBUTE.ENABLE] = count > 0
      })
    end,
    [W_MODULE.ATTRIBUTE.ROW_CLICK_FUNC] = function(moduleFrame, item, arg, data)
      if arg == "RightButton" then
        parent:ActivateExpeditionMemberPopupMenu(item, data[EXPEDITION_MEMBER_COL.NAME], data[EXPEDITION_MEMBER_COL.PARTY], data[EXPEDITION_MEMBER_COL.ONLINE], data[EXPEDITION_MEMBER_COL.ROLE])
      end
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 210,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.faction.name,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.MANUAL_SORT_FUNC] = true,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function()
            parent:RequestMemberInfo(nil, EMSK_NAME, true)
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function()
            parent:RequestMemberInfo(nil, EMSK_NAME, false)
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, rowIndex, listCtrl, colIndex)
          local icon = W_ICON.CreatePartyIconWidget(subItem)
          icon:Show(false)
          icon:AddAnchor("RIGHT", subItem, 0, 0)
          local nameOffset = 0
          local nameMaxWidth = subItem:GetWidth() - nameOffset - icon:GetWidth() - 29
          local nameLabel = subItem:CreateChildWidget("label", "nameLabel", 0, true)
          nameLabel:Show(true)
          nameLabel:SetExtent(nameMaxWidth, subItem:GetHeight())
          nameLabel:AddAnchor("LEFT", subItem, 30 + nameOffset, 0)
          nameLabel.style:SetAlign(ALIGN_LEFT)
          nameLabel.style:SetColorByKey("default")
          F_TEXT.ApplyAutoEllipsisTooltipText(nameLabel)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem.nameLabel:SetText(data[EXPEDITION_MEMBER_COL.NAME])
            subItem.role = data[EXPEDITION_MEMBER_COL.ROLE]
            subItem.icon:Show(data[EXPEDITION_MEMBER_COL.PARTY])
            ChangeSubItemTextColorForOnline(subItem.nameLabel, data[EXPEDITION_MEMBER_COL.ONLINE])
          else
            subItem.nameLabel:SetText("")
            subItem.icon:Show(false)
            subItem.role = nil
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 80,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(RANKING_TEXT, "rank"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.MANUAL_SORT_FUNC] = true,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function()
            parent:RequestMemberInfo(nil, EMSK_ROLE, true)
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function()
            parent:RequestMemberInfo(nil, EMSK_ROLE, false)
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          CreateRoleIconDrawable(subItem, true)
          subItem.roleIcon:RemoveAllAnchors()
          subItem.roleIcon:AddAnchor("CENTER", subItem, 0, 0)
          subItem.roleIcon:SetExtent(27, 20)
          function subItem.roleIcon:OnClick(arg)
            if arg == "LeftButton" then
              local targetName = subItem.name
              local targetRole = subItem.role
              parent:ActivateExpeditionRolePopupMenu(self, targetRole, targetName)
            end
          end
          subItem.roleIcon:SetHandler("OnClick", subItem.roleIcon.OnClick)
          function subItem.roleIcon:OnEnter(arg)
            if subItem.role == nil then
              return
            end
            local index = 5
            if subItem.role ~= 255 then
              index = subItem.role + 1
            end
            local rolePolicy = GetRolePolicy("all")
            SetTooltip(rolePolicy[index][RP.NAME], self)
          end
          subItem.roleIcon:SetHandler("OnEnter", subItem.roleIcon.OnEnter)
          function subItem.roleIcon:OnLeave(arg)
            HideTooltip()
          end
          subItem.roleIcon:SetHandler("OnLeave", subItem.roleIcon.OnLeave)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem.roleIcon:SetRoleIcon(data[EXPEDITION_MEMBER_COL.ROLE])
            subItem.role = data[EXPEDITION_MEMBER_COL.ROLE]
            subItem.name = data[EXPEDITION_MEMBER_COL.NAME]
          else
            subItem:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 80,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.auction.level,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.MANUAL_SORT_FUNC] = true,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function()
            parent:RequestMemberInfo(nil, EMSK_LEVEL, true)
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function()
            parent:RequestMemberInfo(nil, EMSK_LEVEL, false)
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            local color = data[EXPEDITION_MEMBER_COL.ONLINE] and F_COLOR.GetColor("default", true) or F_COLOR.GetColor("gray", true)
            subItem:SetText(GetLevelToString(data[EXPEDITION_MEMBER_COL.LV] + data[EXPEDITION_MEMBER_COL.HEIR_LV], color, data[EXPEDITION_MEMBER_COL.ONLINE] == false))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 74,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.community.job,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem)
          subItem.ability = W_ICON.CreateAbilityIcon("ability", subItem, "list_ctrl_job")
          subItem.ability:RemoveAllAnchors()
          subItem.ability:AddAnchor("CENTER", subItem, 0, 0)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem.ability:SetAbility(data[EXPEDITION_MEMBER_COL.CLASS])
          else
            subItem.ability:SetAbility(nil)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 130,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expedition_member_contribution"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.MANUAL_SORT_FUNC] = true,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function()
            parent:RequestMemberInfo(nil, EMSK_CONTRIBUTION_POINT, true)
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function()
            parent:RequestMemberInfo(nil, EMSK_CONTRIBUTION_POINT, false)
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem)
          subItem:SetInset(5, 0, 5, 0)
          subItem.style:SetColorByKey("default")
          subItem:SetNumberOnly(true)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(string.format("%d", data[EXPEDITION_MEMBER_COL.CONTRIBUTION]))
            ChangeSubItemTextColorForOnline(subItem, data[EXPEDITION_MEMBER_COL.ONLINE])
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 130,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "weekly_contribution_point"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.MANUAL_SORT_FUNC] = true,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function()
            parent:RequestMemberInfo(nil, EMSK_WEEKLY_CONTRIBUTION_POINT, true)
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function()
            parent:RequestMemberInfo(nil, EMSK_WEEKLY_CONTRIBUTION_POINT, false)
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem)
          subItem:SetInset(5, 0, 5, 0)
          subItem.style:SetColorByKey("default")
          subItem:SetNumberOnly(true)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(string.format("%d", data[EXPEDITION_MEMBER_COL.WEEKLY_CONTRIBUTION_POINT]))
            ChangeSubItemTextColorForOnline(subItem, data[EXPEDITION_MEMBER_COL.ONLINE])
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 134,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "connection_status"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.MANUAL_SORT_FUNC] = true,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function()
            parent:RequestMemberInfo(nil, EMSK_ONLINE, true)
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function()
            parent:RequestMemberInfo(nil, EMSK_ONLINE, false)
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem)
          subItem:SetInset(10, 0, 10, 0)
          subItem.style:SetAlign(ALIGN_CENTER)
          subItem.style:SetColorByKey("default")
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 20)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            local posStr = GetConnetionStatusString(data[EXPEDITION_MEMBER_COL.ONLINE], data[EXPEDITION_MEMBER_COL.CONNECTION_STATUS])
            subItem:SetText(posStr)
            ChangeSubItemTextColorForOnline(subItem, data[EXPEDITION_MEMBER_COL.ONLINE])
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  tab:RegisterStack(EXPEDITION_TAB_MENU_IDX.MEMBERS, frame, 0)
  local buttonSet = W_MODULE:Create("buttonSet", parent, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  buttonSet:AddButton("inviteRaid", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.expedition.inviteRaid,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    [W_MODULE.ATTRIBUTE.ENABLE] = false
  })
  buttonSet:AddButton("summon", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("expedition_summon"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    [W_MODULE.ATTRIBUTE.ENABLE] = false,
    visible = X2Player:GetFeatureSet().expeditionSummon
  })
  local namePolicyInfo = X2Util:GetNamePolicyInfo(NRT_CHARACTER)
  local inputName = W_CTRL.CreateEdit("inputName", parent)
  inputName:SetWidth(325)
  inputName:AddAnchor("BOTTOMLEFT", parent, 0, -4)
  inputName:SetMaxTextLength(namePolicyInfo.max)
  inputName:CreateGuideText(locale.common.input_name_guide, ALIGN_LEFT, EDITBOX_GUIDE_INSET)
  local inviteExped = parent:CreateChildWidget("button", "inviteExped", 0, true)
  inviteExped:Enable(false)
  inviteExped:SetText(locale.expedition.invite)
  inviteExped:AddAnchor("LEFT", inputName, "RIGHT", 0, 0)
  inviteExped:SetStyle("text_default")
  local modalWindow = parent:CreateChildWidget("emptywidget", "modalWindow", 0, true)
  modalWindow:AddAnchor("TOPLEFT", parent, 0, 0)
  modalWindow:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  local bg = modalWindow:CreateDrawable(TEXTURE_PATH.DEFAULT, "modal_bg", "background")
  bg:SetTextureColor("expedition")
  bg:AddAnchor("TOPLEFT", modalWindow, -15, 3)
  bg:AddAnchor("BOTTOMRIGHT", modalWindow, 15, -3)
  local loading_effect = modalWindow:CreateEffectDrawableByKey("ui/tutorials/loading.dds", "loading", "background")
  loading_effect:AddAnchor("CENTER", modalWindow, 0, 0)
  loading_effect:SetRepeatCount(0)
  loading_effect:SetEffectPriority(1, "rotate", 4609434218613702656, 4609434218613702656)
  loading_effect:SetEffectRotate(1, 0, 360)
  parent.loading_effect = loading_effect
end
