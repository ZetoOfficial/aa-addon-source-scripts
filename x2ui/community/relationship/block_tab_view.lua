function SetViewOfBlockTabWindow(window)
  local tab = window:GetParent()
  local upperSection = CreatePeopleCountSection("upperSection", window, {useOfflineFilter = false})
  tab:RegisterStack(FRIEND_TAB.BLOCK, upperSection)
  local function CreateBlockList(id, parent)
    local blockList = W_MODULE:Create(id, parent, W_MODULE.TYPES.LISTCTRL, nil, {
      [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
      [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
      [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
      [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
      [W_MODULE.ATTRIBUTE.ROW_COUNT] = COMMUNITY_MEMBER_LIST_ROW_COUNT,
      [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
      [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
        local data = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
        if data == nil then
          return
        end
      end,
      [W_MODULE.ATTRIBUTE.ROW_CLICK_FUNC] = function(listCtrl, row, clickButton, data)
        if clickButton ~= "RightButton" then
          return
        end
        if data.unitName == nil then
          return
        end
        ActivateBlockMemberPopupMenu(window, data.unitName)
      end,
      [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 237,
          [W_MODULE.ATTRIBUTE.TEXT] = locale.faction.name,
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data == nil then
              return
            end
            subItem:SetText(data.name)
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
            [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
              return l[LISTCTRL_DATA_FORMAT.DATA].name < r[LISTCTRL_DATA_FORMAT.DATA].name
            end,
            [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
              return l[LISTCTRL_DATA_FORMAT.DATA].name > r[LISTCTRL_DATA_FORMAT.DATA].name
            end
          }
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 601,
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(SERVER_TEXT, "name"),
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data == nil then
              return
            end
            if data.worldName ~= nil then
              subItem:SetText(data.worldName)
            else
              subItem:SetText(GetCommonText("no_infomation"))
            end
          end,
          [W_MODULE.ATTRIBUTE.SORT_FUNC_INFO] = {
            [W_MODULE.ATTRIBUTE.SORT_FUNC_ASC] = function(l, r)
              return l[LISTCTRL_DATA_FORMAT.DATA].worldName < r[LISTCTRL_DATA_FORMAT.DATA].worldName
            end,
            [W_MODULE.ATTRIBUTE.SORT_FUNC_DESC] = function(l, r)
              return l[LISTCTRL_DATA_FORMAT.DATA].worldName > r[LISTCTRL_DATA_FORMAT.DATA].worldName
            end
          }
        }
      }
    })
    return blockList
  end
  local frame = CreateBlockList("blockList", window)
  tab:RegisterStack(FRIEND_TAB.BLOCK, frame, 0)
  window.frame = frame
  local max_world_name_len = 32
  local namePolicyInfo = X2Util:GetNamePolicyInfo(NRT_CHARACTER)
  local inputName = W_CTRL.CreateEdit("inputName", window)
  inputName:SetWidth(340)
  inputName:AddAnchor("BOTTOMLEFT", window, 0, 0)
  inputName:SetMaxTextLength(namePolicyInfo.max + max_world_name_len)
  inputName:CreateGuideText(locale.common.input_name_guide, ALIGN_LEFT, EDITBOX_GUIDE_INSET)
  local addBlockButton = window:CreateChildWidget("button", "addBlockButton", 0, true)
  addBlockButton:Enable(false)
  addBlockButton:SetText(locale.block.add)
  addBlockButton:AddAnchor("BOTTOMLEFT", inputName, "BOTTOMRIGHT", 4, 1)
  addBlockButton:SetStyle("text_default")
  local guide = W_ICON.CreateGuideIconWidget(window)
  guide:AddAnchor("LEFT", addBlockButton, "RIGHT", 3, 0)
  local OnEnter = function(self)
    SetTooltip(GetCommonText("block_guide"), self)
  end
  guide:SetHandler("OnEnter", OnEnter)
end
