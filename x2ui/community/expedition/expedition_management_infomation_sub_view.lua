function SetViewOfExpeditionBuffGuide(id, parent)
  EXPEDITION_WINDOW = {
    {
      title = "expedition_buff_guide_title_1",
      content = "expedition_buff_guide_content_1"
    },
    {
      title = "expedition_buff_guide_title_2",
      content = "expedition_buff_guide_content_2"
    }
  }
  return CreateInfomationGuideWindow(id, parent, "expedition_buff_guide_title", EXPEDITION_WINDOW, F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450), 302)
end
function SetViewOfExpeditionBuff(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin("popup")
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_600), 461 + titleMargin - bottomMargin)
  window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_buff_guide_title"))
  window:AddAnchor("CENTER", parent, 0, 0)
  local bodyWidget = window:CreateChildWidget("emptywidget", "bodyWidget", 0, true)
  bodyWidget:AddAnchor("TOPLEFT", window, sideMargin, titleMargin)
  bodyWidget:AddAnchor("BOTTOMRIGHT", window, -sideMargin, bottomMargin)
  local bodyBg = bodyWidget:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new", "background")
  bodyBg:SetTextureColor("default")
  bodyBg:AddAnchor("TOPLEFT", bodyWidget, 0, 0)
  bodyBg:AddAnchor("BOTTOMRIGHT", bodyWidget, 0, 0)
  local titleBg = bodyWidget:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new_half", "background")
  titleBg:SetTextureColor("default")
  titleBg:AddAnchor("TOPLEFT", bodyWidget, 0, 0)
  titleBg:SetExtent(560, FONT_SIZE.LARGE + 17)
  local leftTitle = window:CreateChildWidget("label", "leftTitle", 0, false)
  leftTitle.style:SetFontSize(FONT_SIZE.LARGE)
  leftTitle:SetExtent(129, FONT_SIZE.LARGE)
  leftTitle.style:SetColorByKey("title")
  leftTitle.style:SetEllipsis(true)
  leftTitle:SetText(GetCommonText("buff_effect"))
  leftTitle:AddAnchor("TOPLEFT", window, sideMargin, titleMargin + 10)
  local rightTitle = window:CreateChildWidget("label", "rightTitle", 0, false)
  rightTitle.style:SetFontSize(FONT_SIZE.LARGE)
  rightTitle:SetExtent(331, FONT_SIZE.LARGE)
  rightTitle.style:SetColorByKey("title")
  rightTitle.style:SetEllipsis(true)
  rightTitle:SetText(GetCommonText("expedition_buff_grade_info"))
  rightTitle:AddAnchor("TOPRIGHT", window, -sideMargin - 45, titleMargin + 10)
  local infoButton = bodyWidget:CreateChildWidget("button", "infoButton", 0, true)
  infoButton:SetStyle("question_mark")
  infoButton:AddAnchor("TOPRIGHT", bodyWidget, -10, 6)
  window.infoButton = infoButton
  local leftBg = bodyWidget:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new_half_crop", "background")
  leftBg:AddAnchor("TOPLEFT", bodyWidget, 0, 32)
  leftBg:AddAnchor("BOTTOMLEFT", bodyWidget, 0, 0)
  leftBg:SetTextureColor("default")
  leftBg:SetWidth(129)
  window.iconCache = {}
  local leftList = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 80,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 69,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local icon = CreateIconButton("icon", subItem, "textureWithCoords")
          icon:SetExtent(58, 58)
          icon:AddAnchor("TOPLEFT", subItem, 0, 0)
          icon:SetHandler("OnClick", function(arg)
            window:SetRightList(icon.buffType, icon.name)
          end)
          local overImage = icon:CreateDrawable(TEXTURE_PATH.HUD, "ability_icon_frame_01", "overlay")
          overImage:SetTextureInfo("ability_icon_frame_01", "expedition_ov")
          overImage:AddAnchor("TOPLEFT", icon, -3, -3)
          overImage:AddAnchor("BOTTOMRIGHT", icon, 3, 3)
          icon:SetHighlightBackground(overImage)
          local selectImage = icon:CreateDrawable(TEXTURE_PATH.DEFAULT, "icon_selected", "overlay")
          selectImage:AddAnchor("TOPLEFT", icon, -5, -5)
          selectImage:AddAnchor("BOTTOMRIGHT", icon, 5, 5)
          selectImage:Show(false)
          icon.selectImage = selectImage
          local count = subItem:CreateChildWidget("textbox", "count", 0, false)
          count:AddAnchor("TOP", icon, "BOTTOM", 0, 3)
          count:SetAutoResize(true)
          count:SetWidth(58)
          count.style:SetColorByKey("default")
          subItem.icon = icon
          subItem.count = count
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if window.rightList.buffType ~= nil and window.rightList.buffType == data.buffType then
              subItem.icon.selectImage:Show(true)
            else
              subItem.icon.selectImage:Show(false)
            end
            window.iconCache[data.buffType] = subItem
            subItem.icon:SetInfo(data)
            subItem.icon.buffType = data.buffType
            subItem.icon.name = data.name
            subItem.count:SetText(F_TEXT.SetSlashFormat(tostring(data.grade), tostring(data.maxGrade)))
            subItem:Show(true)
          else
            subItem:Show(false)
          end
        end
      }
    }
  })
  leftList:AddAnchor("TOPLEFT", bodyWidget, 27, 45)
  window.leftList = leftList
  local upButton = bodyWidget:CreateChildWidget("button", "upButton", 0, true)
  upButton:AddAnchor("TOPRIGHT", bodyWidget, -10, 46)
  upButton:SetText(GetCommonText("expedition_buff_up"))
  upButton:SetStyle("text_default")
  window.upButton = upButton
  local nameText = bodyWidget:CreateChildWidget("textbox", "nameText", 0, true)
  nameText:AddAnchor("RIGHT", upButton, -137, 0)
  nameText:SetWidth(265)
  nameText:SetAutoResize(true)
  nameText.style:SetColorByKey("default")
  nameText.style:SetAlign(ALIGN_LEFT)
  window.nameText = nameText
  local line = bodyWidget:CreateDrawable(TEXTURE_PATH.DEFAULT, "line_01", "background")
  line:SetTextureColor("default")
  line:SetWidth(411)
  line:AddAnchor("TOPRIGHT", upButton, "BOTTOMRIGHT", 0, 14)
  local rightList = W_MODULE:Create("rightList", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 10,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 34,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 394,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem:SetWidth(row:GetWidth() - 20)
          subItem.style:SetColorByKey("default")
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.bg = row:CreateDrawable(TEXTURE_PATH.DEFAULT, "type02_new", "background")
          subItem.bg:SetTextureColor("default")
          subItem.bg:AddAnchor("TOPLEFT", row, 0, 0)
          subItem.bg:AddAnchor("BOTTOMRIGHT", row, 0, 0)
          subItem.bg:Show(false)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if window.rightList.learnedGrade < data.grade then
              subItem.bg:SetTextureColor("grey_2")
              subItem.style:SetColorByKey("gray")
              upButton:Enable(true)
              function OnEnterRightListElem()
                tooltipText = GetCommonText("expedition_buff_get_condition_tooltip", tostring(data.grade))
                if data.housing then
                  tooltipText = F_TEXT.SetEnterString(tooltipText, GetCommonText("expedition_buff_get_condition_tooltip_housing"))
                end
                if data.gradeReqLevel > 0 then
                  tooltipText = F_TEXT.SetEnterString(tooltipText, GetCommonText("expedition_buff_get_condition_tooltip_level", tostring(data.gradeReqLevel)))
                end
                if 0 < data.contribution then
                  tooltipText = F_TEXT.SetEnterString(tooltipText, GetCommonText("expedition_buff_get_condition_tooltip_contribution", tostring(data.contribution)))
                end
                if 0 < data.needItemCount then
                  tooltipText = F_TEXT.SetEnterString(tooltipText, GetCommonText("expedition_buff_get_condition_tooltip_item", tostring(data.needItemName), tostring(data.needItemCount)))
                end
                SetTooltip(tooltipText, subItem)
              end
              subItem:SetHandler("OnEnter", OnEnterRightListElem)
            elseif window.rightList.grade == data.grade then
              subItem.bg:SetTextureColor("blue_4")
              subItem.style:SetColorByKey("blue")
              upButton.grade = data.grade
              upButton:Enable(false)
              subItem:ReleaseHandler("OnEnter")
            else
              subItem.bg:SetTextureColor("default")
              subItem.style:SetColorByKey("default")
              subItem:ReleaseHandler("OnEnter")
            end
            subItem:SetText(GetCommonText("expedition_buff_step_template", data.grade, data.desc))
            subItem:Show(true)
            subItem.bg:Show(true)
          else
            subItem:Show(false)
            subItem.bg:Show(false)
          end
        end
      }
    }
  })
  rightList:AddAnchor("TOPLEFT", line, "BOTTOMLEFT", -10, 6)
  window.rightList = rightList
  return window
end
function SetViewOfExpeditionPortal(id, parent)
  local COUNT_PER_PAGE = 10
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = CreateWindow(id, "UIParent")
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800), 487)
  window:AddAnchor("CENTER", "UIParent", 0, 0)
  window:SetTitle(GetCommonText("expedition_portal_title"))
  window:SetSounds("portal")
  local spawnButton = window:CreateChildWidget("button", "spawnButton", 0, true)
  spawnButton:Enable(false)
  spawnButton:AddAnchor("BOTTOMRIGHT", window, -sideMargin, -sideMargin)
  spawnButton:SetStyle("portal_spawn")
  SetButtonTooltip(spawnButton, locale.icon_shape_button_tooltip.portal_spawn)
  window.spawnButton = spawnButton
  local deleteButton = window:CreateChildWidget("button", "deleteButton", 0, true)
  deleteButton:Enable(false)
  deleteButton:AddAnchor("BOTTOMLEFT", window, sideMargin, -sideMargin)
  deleteButton:SetStyle("wastebasket_shape")
  SetButtonTooltip(deleteButton, locale.icon_shape_button_tooltip.portal_delete)
  local renameButton = window:CreateChildWidget("button", "renameButton", 0, true)
  renameButton:Enable(false)
  renameButton:AddAnchor("LEFT", deleteButton, "RIGHT", 5, 0)
  renameButton:SetStyle("portal_rename")
  SetButtonTooltip(renameButton, GetUIText(COMMON_TEXT, "change_name_common"))
  window.renameButton = renameButton
  local maxReturnTextBox = window:CreateChildWidget("textbox", "maxReturnTextBox", 0, true)
  maxReturnTextBox:AddAnchor("LEFT", renameButton, "RIGHT", 15, 0)
  maxReturnTextBox:SetWidth(519)
  maxReturnTextBox:SetAutoResize(true)
  maxReturnTextBox.style:SetColorByKey("default")
  maxReturnTextBox.style:SetAlign(ALIGN_LEFT)
  window.maxReturnTextBox = maxReturnTextBox
  local listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 11,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      window.renameButton:Enable(window.expeditionOwner)
      window.deleteButton:Enable(window.expeditionOwner)
      window.spawnButton:Enable(window.interactionDoodad)
      window.spawnButton:Show(window.interactionDoodad)
      window.spawnButton:Enable(window.interactionDoodad)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 243,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.portal.location_name,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          subItem:SetInset(10, 0, 10, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.name)
            subItem:Show(true)
          else
            subItem:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 261,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.portal.zone_name,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          subItem:SetInset(10, 0, 10, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, 10)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.zone_name)
            subItem:Show(true)
          else
            subItem:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 164,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.portal.world_name,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.world_name)
            subItem:Show(true)
          else
            subItem:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 68,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.portal.map_location,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_BUTTON,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem:Show(false)
          subItem:Enable(true)
          subItem:SetStyle("location")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:Show(true)
            function ShowPortal()
              worldmap:ToggleMapWithLocation(data.zone_id, data.x, data.y, data.z)
            end
            subItem:SetHandler("OnClick", ShowPortal)
          else
            subItem:Show(false)
          end
        end
      }
    }
  })
  listCtrl:AddAnchor("TOPLEFT", window, sideMargin, MARGIN.WINDOW_TITLE + 10)
  listCtrl:AddAnchor("BOTTOMRIGHT", window, -sideMargin, bottomMargin - 30)
  window.listCtrl = listCtrl
  SetExpeditionPortalEventFunction(window)
  return window
end
function SetViewOfExpeditionMemo(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local max_width = 900 - sideMargin * 2
  local expedMgrWnd = parent:GetParent():GetParent()
  local window = CreateWindow(id, expedMgrWnd)
  window:AddAnchor("CENTER", parent, 0, 0)
  window:SetExtent(900, 500)
  window:SetTitle(GetUIText(COMMON_TEXT, "expedition_my_memo"))
  local memoContent = CreateEditScroll(window, "memoContent", 0)
  memoContent:AddAnchor("TOPLEFT", window, 10, 40)
  memoContent:SetExtent(885, 400)
  memoContent.editbox:SetExtent(memoContent.content:GetWidth() - 10, 2400)
  memoContent.editbox.textLength = 3000
  memoContent.editbox:SetMaxTextLength(memoContent.editbox.textLength)
  memoContent.editbox:SetCursorColor(0, 0, 0, 1)
  memoContent.editbox:SetInset(8, 8, 20, 8)
  memoContent.editbox.bg:SetVisible(false)
  memoContent.editbox.bg:Show(false)
  memoContent.editbox:Enable(false)
  memoContent.editbox:SetReadOnly(true)
  local okButton = window:CreateChildWidget("button", "okButton", 0, false)
  okButton:SetText(GetUIText(COMMON_TEXT, "ok"))
  okButton:SetStyle("text_default")
  okButton:AddAnchor("BOTTOM", window, 0, -10)
  window.okButton = okButton
  local writeButton = window:CreateChildWidget("button", "writeButton", 0, true)
  writeButton:SetStyle("write")
  writeButton:Show(true)
  writeButton:AddAnchor("BOTTOMRIGHT", window, -10, -10)
  local memoContentLabel = window:CreateChildWidget("textbox", "memoContentLabel", 0, true)
  memoContentLabel:SetExtent(80, 20)
  memoContentLabel:SetHeight(FONT_SIZE.LARGE)
  memoContentLabel.style:SetFontSize(FONT_SIZE.LARGE)
  memoContentLabel:AddAnchor("BOTTOMRIGHT", writeButton, "BOTTOMLEFT", -15, -10)
  memoContentLabel.style:SetAlign(ALIGN_RIGHT)
  memoContentLabel.style:SetColorByKey("default")
  memoContentLabel:Show(false)
  return window
end
