FAMILY_MEMBER_PER_COUNT = 16
function SetViewOfFamilyMember(tabWnd)
  local tab = tabWnd:GetParent()
  local upperSection = CreatePeopleCountSection("upperSection", tabWnd)
  tab:RegisterStack(FAMILY_TAB.MEMBER, upperSection)
  local frame = W_MODULE:Create("frame", tabWnd, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = FAMILY_MEMBER_PER_COUNT,
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.USE_DEFAULT_SORT_WHEN_SET_DATA] = false,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      local data = tabWnd.frame:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        return
      end
    end,
    [W_MODULE.ATTRIBUTE.ROW_CLICK_FUNC] = function(listCtrl, row, clickButton, data)
      if clickButton ~= "RightButton" then
        return
      end
      if data.name == nil then
        return
      end
      ActivateFamilyMemberPopupMenu(tabWnd, data.charId, data.name, data.title, data.online)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 299,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("name"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].name < r[LISTCTRL_DATA_FORMAT.DATA].name
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].name > r[LISTCTRL_DATA_FORMAT.DATA].name
          end
        },
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem.charId = data.charId
            subItem.name = data.name
            subItem.title = data.title
            subItem.online = data.online
            subItem:SetText(data.name)
            ChangeSubItemTextColorForOnline(subItem, data.online)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 80,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("level"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            local color = data.online and F_COLOR.GetColor("default", true) or F_COLOR.GetColor("gray", true)
            subItem:SetText(GetLevelToString(data.level + data.heirLevel, color, data.online == false))
          end
        end,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].level + l[LISTCTRL_DATA_FORMAT.DATA].heirLevel < r[LISTCTRL_DATA_FORMAT.DATA].level + r[LISTCTRL_DATA_FORMAT.DATA].heirLevel
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].level + l[LISTCTRL_DATA_FORMAT.DATA].heirLevel > r[LISTCTRL_DATA_FORMAT.DATA].level + r[LISTCTRL_DATA_FORMAT.DATA].heirLevel
          end
        }
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 224,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("family_title"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(data.title)
            ChangeSubItemTextColorForOnline(subItem, data.online)
          end
        end,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].title < r[LISTCTRL_DATA_FORMAT.DATA].title
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].title > r[LISTCTRL_DATA_FORMAT.DATA].title
          end
        }
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 257,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("role"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil then
            subItem:SetText(data.role)
            ChangeSubItemTextColorForOnline(subItem, data.online)
          end
        end,
        [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
          [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].role < r[LISTCTRL_DATA_FORMAT.DATA].role
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
            return l[LISTCTRL_DATA_FORMAT.DATA].role > r[LISTCTRL_DATA_FORMAT.DATA].role
          end
        }
      }
    }
  })
  tab:RegisterStack(FAMILY_TAB.MEMBER, frame)
  local emptyFrame = tabWnd:CreateChildWidget("emptywidget", "emptywidget", 0, true)
  local bottomButtons = W_MODULE:Create("bottomButtons", emptyFrame, W_MODULE.TYPES.BUTTON_SET)
  local inputName = W_MODULE:Create("inputName", emptyFrame, W_MODULE.TYPES.EDITBOX, {action = "input", namePolicy = NRT_CHARACTER}, {
    width = 280,
    [W_MODULE.ATTRIBUTE.SHOW_EDITBOX_RULE] = false,
    [W_MODULE.ATTRIBUTE.EDIT_TEXT_CHANGED_PROC] = function(text)
      if string.len(text) >= 1 then
        bottomButtons:UpdateButton("joinButton", {enable = true})
      else
        bottomButtons:UpdateButton("joinButton", {enable = false})
      end
    end
  })
  bottomButtons:AddButton("joinButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    text = GetCommonText("family_join"),
    enable = false,
    clickFunc = function()
      X2Family:OpenJoin(inputName:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT))
      inputName:SetDataPartially(W_MODULE.ATTRIBUTE.TEXT, "")
    end,
    tooltip = function(self)
      if X2Family:IsOwner() == true then
        if X2Family:IsMaxFamily() == true then
          SetTooltip(GetUIText(COMMON_TEXT, "family_max"), self)
        end
        return
      end
      SetTooltip(GetUIText(TOOLTIP_TEXT, "family_permission_deny"), self)
    end
  })
  bottomButtons:AddButton("extendButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    text = GetCommonText("family_extend"),
    enable = true,
    clickFunc = function()
      X2Family:OpenIncreaseMember()
    end,
    tooltip = function(self)
      if X2Family:IsOwner() == true then
        if X2Family:IsLimitFamily() == true then
          SetTooltip(GetUIText(COMMON_TEXT, "family_limit"), self)
        end
        return
      end
      SetTooltip(GetUIText(TOOLTIP_TEXT, "family_permission_deny"), self)
    end
  })
  bottomButtons:AddButton("leaveButton", {
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    text = GetCommonText("family_leave"),
    enable = true,
    clickFunc = function()
      X2Family:OpenLeave()
    end
  })
  local margin = 5
  emptyFrame:SetExtent(tabWnd:GetWidth(), bottomButtons:GetHeight())
  emptyFrame:AddAnchor("BOTTOMRIGHT", tabWnd, 0, 0)
  inputName:AddAnchor("LEFT", emptyFrame, 0, 0)
  bottomButtons:SetExtent(tabWnd:GetWidth() - inputName:GetWidth() - margin, inputName:GetHeight())
  bottomButtons:AddAnchor("LEFT", inputName, "RIGHT", margin, 0)
  tabWnd.bottomButtons = bottomButtons
  tabWnd.inputName = inputName
end
