local skillAlertOptionWnd
local CreateSkillAlertOptionWnd = function(id, parent)
  local skillBlackList = {}
  local skillWhiteList = {}
  local frame = CreateWindow(id, "UIParent")
  frame:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430), 575)
  frame:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "skill_alert_option"))
  frame:AddAnchor("CENTER", "UIParent", 0, 0)
  local headerTable = W_MODULE:Create("headerTable", frame, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
  })
  local abilityRowKey = "ability"
  headerTable:AddRow(abilityRowKey, {
    title = {
      string = GetUIText(COMMON_TEXT, "ability")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local filterBtn = W_CTRL.CreateComboBox("filterBtn", rowFrame)
        filterBtn:SetWidth(valueMaxWidth)
        function filterBtn:SelectedProc()
          local info = self:GetSelectedInfo()
          if info == nil then
            return
          end
          frame:UpdateSkillAlertAbilitySkillList(info.value)
        end
        return filterBtn
      end
    }
  })
  frame:RegisterStack(headerTable)
  local titleBox = W_MODULE:Create("titleBox", frame, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("skill_list"),
    [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "skill_alert_option_popup_desc")
  }, {
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      15,
      5,
      10,
      10
    }
  })
  local columnWidth = 345
  local listCtrl
  listCtrl = titleBox:AddModule("listCtrl", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 7,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_middle",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_small",
    [W_MODULE.ATTRIBUTE.USE_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC] = function(checked, relatedData)
      local skillType = relatedData.skillType
      if checked == false then
        table.insert(skillBlackList, skillType)
      else
        table.insert(skillWhiteList, skillType)
      end
      relatedData.use = checked
      listCtrl:SetDataPartially(W_MODULE.ATTRIBUTE.DATA, {key = skillType, data = relatedData})
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = columnWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local xOffset = row:GetCheckboxWidth()
          local skillIcon = CreateIconButton("skillIcon", subItem)
          skillIcon:AddAnchor("LEFT", subItem, xOffset, 0)
          subItem.skillIcon = skillIcon
          local function OnEnter()
            local info = X2SkillAlert:GetTooltip(subItem.skillType)
            if info ~= nil then
              ShowTooltip(info, self)
            end
          end
          skillIcon:SetHandler("OnEnter", OnEnter)
          xOffset = xOffset + skillIcon:GetWidth() + 5
          subItem.style:SetFontSize(FONT_SIZE.MIDDLE)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem:SetInset(xOffset, 0, 0, 0)
          subItem.style:SetColorByKey("default")
          local existSlotBg = subItem:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg", "background")
          existSlotBg:SetTextureColor("green")
          existSlotBg:Show(false)
          existSlotBg:AddAnchor("TOPLEFT", subItem, 0, 0)
          existSlotBg:AddAnchor("BOTTOMRIGHT", subItem, 0, 0)
          subItem.existSlotBg = existSlotBg
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          local row = subItem:GetParent()
          if data then
            row:UpdateCheckbox({
              checkedInfo = {
                checked = data.use,
                trigger = false
              }
            })
            subItem.skillIcon:SetIconDirectly({
              icon = data.iconPath
            })
            if data.use then
              subItem.style:SetColorByKey("default")
            else
              subItem.style:SetColorByKey("off_gray")
            end
            subItem.skillType = data.skillType
            subItem:SetText(data.name)
            subItem.existSlotBg:SetVisible(data.existSlot)
          else
            subItem:SetText("")
            subItem.skillType = 0
            row:UpdateCheckbox({
              visible = false,
              enable = false,
              checkedInfo = {checked = false, trigger = false}
            })
          end
        end
      }
    }
  }, false)
  local emptyString = listCtrl:CreateChildWidget("textbox", "emptyString", 0, false)
  emptyString:AddAnchor("CENTER", listCtrl, -5, 0)
  emptyString:SetExtent(columnWidth, listCtrl:GetHeight())
  emptyString.style:SetFontSize(FONT_SIZE.LARGE)
  emptyString.style:SetColorByKey("default")
  emptyString:SetText(GetUIText(COMMON_TEXT, "not_exist_skill_alert"))
  emptyString:Show(false)
  frame:RegisterStack(titleBox)
  local buttonSet = W_MODULE:Create("buttonSet", frame, W_MODULE.TYPES.BUTTON_SET)
  frame:RegisterStack(buttonSet)
  buttonSet:AddButton("okButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      X2SkillAlert:SaveSkillBlackList(skillBlackList, skillWhiteList)
      frame:Show(false)
      AddMessageToSysMsgWindow(GetUIText(ERROR_MSG, "OPTION_SKILL_ALERT_SAVE_SUCCESS"))
    end
  })
  buttonSet:AddButton("cancelButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      frame:Show(false)
    end
  })
  frame:ApplyAutoHeightByStack()
  function frame:UpdateSkillAlertAbilitySkillList(ability)
    skillBlackList = {}
    skillWhiteList = {}
    local infoTable = X2SkillAlert:GetAbilitySkillList(ability)
    if infoTable ~= nil then
      local existData = false
      for k, v in pairs(infoTable) do
        existData = true
        break
      end
      emptyString:Show(existData ~= true)
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      data = infoTable
    })
  end
  function frame:Init()
    headerTable:UpdateRow(abilityRowKey, {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          local myAbilityInfo = X2Ability:GetActiveAbilityForSkillAlert()
          local datas = {}
          for i = 1, #myAbilityInfo do
            local data = {
              text = locale.common.abilityNameWithId(myAbilityInfo[i].type),
              value = myAbilityInfo[i].type
            }
            table.insert(datas, data)
          end
          valueWidget:AppendItems(datas)
        end
      }
    })
  end
  return frame
end
function ShowSkillAlertOptionWnd(show)
  if show then
    if skillAlertOptionWnd == nil then
      skillAlertOptionWnd = CreateSkillAlertOptionWnd("skillAlertOption")
    end
    skillAlertOptionWnd:Init()
    skillAlertOptionWnd:Show(true)
  elseif skillAlertOptionWnd ~= nil then
    skillAlertOptionWnd:Show(false)
  end
end
