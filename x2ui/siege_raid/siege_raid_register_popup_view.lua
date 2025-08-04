local CreateEmptyWnd = function(id, parent, key, bgColor)
  local emptyWnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local bg = emptyWnd:CreateDrawable(TEXTURE_PATH.DEFAULT, key, "background")
  bg:SetTextureColor(bgColor)
  bg:AddAnchor("TOPLEFT", emptyWnd, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", emptyWnd, 0, 0)
  return emptyWnd
end
local CreateScrollListBox = function(id, parent, topWnd)
  local ctrlWnd = W_CTRL.CreateScrollListBox(id, parent, topWnd)
  ctrlWnd.content.itemStyle:SetFontSize(FONT_SIZE.LARGE)
  ctrlWnd.content.itemStyle:SetAlign(ALIGN_LEFT)
  ctrlWnd.content.itemStyleSub:SetFontSize(FONT_SIZE.MIDDLE)
  ctrlWnd.content:SetHeight(FONT_SIZE.MIDDLE)
  ctrlWnd.content:ShowTooltip(false)
  ctrlWnd.content:SetTreeTypeIndent(true, 20, 10)
  ctrlWnd.content:SetSubTextOffset(20, 0, false)
  return ctrlWnd
end
local function CreateDominionInfoWnd(parent)
  local infoWnd = W_MODULE:Create("dominionInfoWnd", parent, W_MODULE.TYPES.TITLE_BOX, {
    title = locale.siegeRaid.dominionsTitle
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 270,
    [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT,
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      3,
      0,
      7,
      0
    }
  })
  local dominionList = CreateScrollListBox("dominionList", infoWnd, parent)
  dominionList:SetExtent(260, 382)
  dominionList.bg:SetVisible(false)
  infoWnd:AddBody(dominionList)
  return infoWnd
end
local CreateRegisterInfoWnd = function(parent)
  local infoWnd = W_MODULE:Create("registerInfoWnd", parent, W_MODULE.TYPES.TITLE_BOX, {
    title = locale.siegeRaid.registersTitle
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 485,
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      10,
      0,
      10,
      10
    }
  })
  local registerlistCtrl = infoWnd:AddModule("registerlistCtrl", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 6,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_large",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 115,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.siegeRaid.reserveState,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetEllipsis(true)
          subItem.style:SetColorByKey("default")
          local icon = subItem:CreateDrawable(TEXTURE_PATH.SIEGE_RAID, "icon_commander", "background")
          icon:AddAnchor("CENTER", subItem, 0, 0)
          subItem.icon = icon
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data ~= nil and data.commander ~= nil then
            if data.commander == false then
              subItem.icon:SetVisible(false)
              subItem:SetText(locale.siegeRaid.registerReserve)
            else
              subItem.icon:SetVisible(true)
              subItem:SetText("")
            end
          else
            subItem.icon:SetVisible(false)
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 145,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.siegeRaid.heroGrade,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local gradeIcon = W_ICON.CreateHeroGradeTextBadge("gradeIcon", subItem)
          gradeIcon:AddAnchor("CENTER", subItem, 2, 0)
          subItem.gradeIcon = gradeIcon
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data and data.ranking then
            local gradeKey
            if data.ranking == 1 then
              gradeKey = "grade_01"
            elseif data.ranking == 2 or data.ranking == 3 then
              gradeKey = "grade_02"
            elseif data.ranking >= 4 and data.ranking <= 6 then
              gradeKey = "grade_03"
            end
            if gradeKey == nil then
              subItem.gradeIcon:Show(false)
            else
              subItem.gradeIcon:Show(true)
              subItem.gradeIcon:Set(gradeKey)
            end
          else
            subItem.gradeIcon:Show(true)
            subItem.gradeIcon:Set("grade_01")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 205,
        [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "name"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(tostring(data.name))
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  local emptyText = infoWnd:CreateChildWidget("label", "emptyRegisterList", 0, true)
  emptyText:SetExtent(485, FONT_SIZE.LARGE)
  emptyText:AddAnchor("TOP", registerlistCtrl, 0, 95)
  emptyText.style:SetFontSize(FONT_SIZE.LARGE)
  emptyText.style:SetColorByKey("middle_title")
  emptyText:SetText(locale.siegeRaid.registersEmptyDesc)
  emptyText:Show(false)
  infoWnd:AddLine()
  local infoTextScrollWnd = CreateScrollWindow(infoWnd, "infoTextScrollWnd", 0)
  infoTextScrollWnd:SetExtent(462, 121)
  local infoTextBox = infoTextScrollWnd.content:CreateChildWidget("textbox", "infoTextBox", 0, true)
  infoTextBox:SetExtent(420, FONT_SIZE.MIDDLE)
  infoTextBox:AddAnchor("TOPLEFT", infoTextScrollWnd.content, 12, 0)
  infoTextBox.style:SetFontSize(FONT_SIZE.MIDDLE)
  infoTextBox.style:SetAlign(ALIGN_LEFT)
  infoTextBox:SetLineSpace(TEXTBOX_LINE_SPACE.MIDDLE)
  infoTextBox:SetAutoResize(true)
  infoTextBox.style:SetColorByKey("default")
  infoTextBox:SetText(locale.siegeRaid.suggestionsDesc)
  infoTextScrollWnd:ResetScroll(infoTextBox:GetHeight() + 5)
  local anchorInfo = {
    {
      myAnchor = "TOPLEFT",
      targetAnchor = "BOTTOMLEFT",
      x = 0,
      y = 8
    },
    {
      myAnchor = "TOPRIGHT",
      targetAnchor = "BOTTOMRIGHT",
      x = 0,
      y = 8
    }
  }
  infoWnd:AddBody(infoTextScrollWnd, false, anchorInfo)
  return infoWnd
end
function SetViewOfSiegeRaidRegisterWnd(parent)
  local wnd = CreateWindow("siegeRaidRegisterWnd", parent)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800))
  wnd:AddAnchor("CENTER", parent, 0, 0)
  wnd:SetTitle(locale.siegeRaid.registerWindowTitle)
  local subTitle = W_MODULE:Create("subTitle", wnd, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.siegeRaid.notVolunteerPeriod
  })
  wnd:RegisterStack(subTitle)
  local contentWidth = wnd:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local middleSection = wnd:CreateChildWidget("emptywidget", "middleSection", 0, false)
  local dominionInfoWnd = CreateDominionInfoWnd(wnd, subTitle)
  dominionInfoWnd:AddAnchor("LEFT", middleSection, 0, 0)
  local registerInfoWnd = CreateRegisterInfoWnd(wnd, subTitle)
  registerInfoWnd:AddAnchor("RIGHT", middleSection, 0, 0)
  middleSection:SetExtent(contentWidth, registerInfoWnd:GetHeight())
  wnd:RegisterStack(middleSection, 15)
  local bottomSection = wnd:CreateChildWidget("emptywidget", "bottomSection", 0, false)
  local registerBtn = wnd:CreateChildWidget("button", "registerBtn", 0, true)
  registerBtn:SetText(locale.siegeRaid.registerBtn)
  registerBtn:AddAnchor("RIGHT", bottomSection, 0, 0)
  registerBtn:Enable(false)
  registerBtn:SetStyle("text_default")
  local unregisterBtn = wnd:CreateChildWidget("button", "unregisterBtn", 0, true)
  unregisterBtn:SetText(locale.siegeRaid.unregisterBtn)
  unregisterBtn:AddAnchor("RIGHT", bottomSection, 0, 0)
  unregisterBtn:Enable(false)
  unregisterBtn:Show(false)
  unregisterBtn:SetStyle("text_default")
  local remainTimeMsg = wnd:CreateChildWidget("textbox", "remainTimeMsg", 0, true)
  remainTimeMsg:SetExtent(340, FONT_SIZE.MIDDLE)
  remainTimeMsg:AddAnchor("RIGHT", registerBtn, "LEFT", -10, 0)
  remainTimeMsg.style:SetFontSize(FONT_SIZE.MIDDLE)
  remainTimeMsg.style:SetAlign(ALIGN_RIGHT)
  remainTimeMsg.style:SetColorByKey("red")
  remainTimeMsg:Show(false)
  wnd.remainTimeMsg = remainTimeMsg
  local tooltipIcon = W_ICON.CreateGuideIconWidget(wnd)
  tooltipIcon:AddAnchor("LEFT", bottomSection, 0, 0)
  local OnEnter = function(self)
    SetTooltip(locale.siegeRaid.scheduleTooltip, self)
  end
  tooltipIcon:SetHandler("OnEnter", OnEnter)
  local tooltipText = wnd:CreateChildWidget("label", "tooltipText", 0, true)
  tooltipText:SetAutoResize(true)
  tooltipText:SetHeight(FONT_SIZE.MIDDLE)
  tooltipText.style:SetAlign(ALIGN_LEFT)
  tooltipText.style:SetFontSize(FONT_SIZE.MIDDLE)
  tooltipText:AddAnchor("LEFT", tooltipIcon, "RIGHT", 5, 0)
  tooltipText:SetText(locale.siegeRaid.scheduleText)
  tooltipText.style:SetColorByKey("default")
  bottomSection:SetExtent(contentWidth, unregisterBtn:GetHeight())
  wnd:RegisterStack(bottomSection, 10)
  return wnd
end
