function SetViewOfWriteMailWindow(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430), 545)
  window:SetTitle(GetUIText(MAIL_TEXT, "write_mail"))
  local upperFrame = W_MODULE:Create("upperSection", window, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small",
    [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = 3
  })
  window:RegisterStack(upperFrame)
  local firstLineKey = "receiver"
  local secondLineKey = "title"
  local CreateEdit = function(id, parent, width, maxLength)
    local editbox = W_CTRL.CreateEdit(id, parent)
    editbox:SetWidth(width)
    editbox:SetMaxTextLength(maxLength)
    return editbox
  end
  local roleEdit, titleEdit
  upperFrame:AddRow(firstLineKey, {
    title = {
      string = locale.mail.receiver
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local namePolicyInfo = X2Util:GetNamePolicyInfo(NRT_CHARACTER)
        local editbox = CreateEdit("roleEdit", window, valueMaxWidth, namePolicyInfo.max)
        editbox:AddAnchor("LEFT", rowFrame, 0, 0)
        roleEdit = editbox
        rowFrame:GetHeight(FONT_SIZE.MIDDLE)
        return editbox
      end
    }
  })
  upperFrame:AddRow(secondLineKey, {
    title = {
      string = locale.mail.title
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local editbox = CreateEdit("titleEdit", window, valueMaxWidth, WRITE_MAIL_TITLE_MAX_LENGTH)
        editbox:AddAnchor("LEFT", rowFrame, 0, 0)
        titleEdit = editbox
        rowFrame:GetHeight(FONT_SIZE.MIDDLE)
        return editbox
      end
    }
  })
  function window:FillUpper(sender, title, isGroupMail)
    upperFrame:UpdateRow(firstLineKey, {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          valueWidget:SetText(sender)
          valueWidget:Enable(not isGroupMail)
        end
      }
    })
    if not isGroupMail then
      upperFrame:UpdateRow(secondLineKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            valueWidget:SetText(title)
          end
        }
      })
    end
  end
  local contentFrame = CreateMailBackgoundFrame("contentSection", window, false)
  window:RegisterStack(contentFrame, 5)
  local content = W_CTRL.CreateMultiLineEdit("content", window)
  content:AddAnchor("TOPLEFT", contentFrame, 0, 0)
  content:AddAnchor("BOTTOMRIGHT", contentFrame, 0, 0)
  content:SetMaxTextLength(300)
  local bottomSection = window:CreateChildWidget("emptywidget", "bottomSection", 0, true)
  bottomSection:Show(true)
  local iconGroup = W_MODULE:Create("iconGroup", bottomSection, W_MODULE.TYPES.ICON_GROUP, {
    emptyIconShow = true,
    maxIconCount = MAIL_ATTACHMENT_MAX_COUNT,
    newLineCount = 5,
    [W_MODULE.ATTRIBUTE.ICON_GAP] = 2,
    [W_MODULE.ATTRIBUTE.ICON_SIZE] = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_40),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    [W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] = function(arg, index, iconInfo)
      if arg == "LeftButton" then
        if X2Mail:PlaceMailItem(index) then
          F_SOUND.PlayUISound("event_trade_item_putup", true)
        end
      elseif X2Mail:ClearMailItem(index) then
        F_SOUND.PlayUISound("event_trade_item_recv", true)
      end
    end,
    [W_MODULE.ATTRIBUTE.DRAG_RECEIVE] = function(index)
      if X2Mail:PlaceMailItem(index) then
        F_SOUND.PlayUISound("event_trade_item_putup", true)
      end
    end
  })
  iconGroup:AddAnchor("TOPLEFT", bottomSection, -2, 0)
  iconGroup:RegisterForClick("RightButton")
  local moneyEditsWindow
  if X2Mail:GetCurrencyForAttachment() == CURRENCY_AA_POINT then
    moneyEditsWindow = W_MONEY.CreateAAPointEditsWindow("moneyEditsWindow", bottomSection)
  else
    moneyEditsWindow = W_MONEY.CreateMoneyEditsWindow("moneyEditsWindow", bottomSection)
  end
  moneyEditsWindow:AddAnchor("TOPRIGHT", bottomSection, 1, 40)
  window.moneyEditsWindow = moneyEditsWindow
  local commonWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local titleLabel = bottomSection:CreateChildWidget("label", "titleLabel", 0, false)
  titleLabel:SetExtent(60, FONT_SIZE.LARGE)
  titleLabel.style:SetFontSize(FONT_SIZE.LARGE)
  titleLabel.style:SetColorByKey("title")
  titleLabel:SetAutoResize(true)
  titleLabel:SetText(locale.mail.attachment)
  local currencyExchangeFee = X2Util:GetCurrencyExchangeFee()
  local exchangeFeeModule
  if currencyExchangeFee > 0 then
    exchangeFeeModule = W_MODULE:Create("exchangeFeeModule", bottomSection, W_MODULE.TYPES.VALUE_BOX, {
      [W_MODULE.ATTRIBUTE.TYPE] = "exchange_fee",
      [W_MODULE.ATTRIBUTE.CURRENCY] = X2Mail:GetCurrencyForAttachment(),
      [W_MODULE.ATTRIBUTE.VALUE] = 0
    })
    exchangeFeeModule:AddAnchor("BOTTOM", bottomSection, 0, 0)
    local offset = 3
    local guide = W_ICON.CreateGuideIconWidget(titleLabel)
    guide:AddAnchor("LEFT", titleLabel, "RIGHT", offset, 0)
    local function OnEnter(self)
      SetTooltip(GetUIText(COMMON_TEXT, "currency_exchange_fee_tooltip", tostring(currencyExchangeFee)), self)
    end
    guide:SetHandler("OnEnter", OnEnter)
    bottomSection:SetExtent(commonWidth, 125)
    titleLabel:AddAnchor("BOTTOM", moneyEditsWindow, "TOP", -(guide:GetWidth() / 2), -MARGIN.WINDOW_SIDE / 2)
  else
    bottomSection:SetExtent(commonWidth, 85)
    titleLabel:AddAnchor("BOTTOM", moneyEditsWindow, "TOP", 0, -MARGIN.WINDOW_SIDE / 2)
  end
  window:RegisterStack(bottomSection, 10)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  window:RegisterStack(buttonSet)
  buttonSet:AddButton("sendButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.mail.send,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT
  })
  buttonSet:AddButton("showRosterMemberBtn", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "roster_list_load_button"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT
  })
  local radioGroup = W_MODULE:Create("radioGroup", window, W_MODULE.TYPES.RADIO_GROUP, nil, {
    width = commonWidth - buttonSet:GetButton("showRosterMemberBtn"):GetWidth() * 2 - MARGIN.WINDOW_SIDE,
    [W_MODULE.ATTRIBUTE.RADIO_GROUP_TYPE] = "vertical",
    [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = {
      {text = "", value = MAIL_EXPRESS},
      {text = "", value = MAIL_NORMAL}
    }
  })
  radioGroup:AddAnchor("BOTTOMLEFT", buttonSet, 0, 0)
  window.radioGroup = radioGroup
  window:ApplyAutoHeightByStack()
  function window:ClearItems()
    local data = iconGroup:GetData()
    data.iconInfo = nil
    iconGroup:SetData(data)
    for i = 1, MAIL_ATTACHMENT_MAX_COUNT do
      X2Mail:ClearMailItem(i)
    end
  end
  function window:EnableItems(enable)
    iconGroup:Enable(enable, true)
  end
  function window:UpdateItem(index)
    local data = iconGroup:GetData()
    if data.iconInfo == nil then
      data.iconInfo = {}
    end
    local mailItemInfo = X2Mail:GetMailItem(index)
    data.iconInfo[index] = {
      info = mailItemInfo,
      stack = mailItemInfo == nil and 0 or GetItemStackCount(mailItemInfo)
    }
    iconGroup:SetData(data)
  end
  function window:ShowExchangeFee(visible)
    if exchangeFeeModule == nil then
      return
    end
    exchangeFeeModule:Show(IsVisible)
  end
  function window:UpdateExchangeFee(fee)
    if exchangeFeeModule == nil then
      return
    end
    local data = exchangeFeeModule:GetData()
    data[W_MODULE.ATTRIBUTE.VALUE] = fee
    exchangeFeeModule:SetData(data)
  end
  function window:ClearUpper()
    upperFrame:UpdateRow(firstLineKey, {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          valueWidget:SetText("")
          valueWidget:SetFocus()
          if not valueWidget:IsEnabled() then
            valueWidget:Enable(true)
          end
        end
      }
    })
    upperFrame:UpdateRow(secondLineKey, {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          valueWidget:SetText("")
        end
      }
    })
    content:SetText("")
    moneyEditsWindow:Clear()
    self:ClearItems()
    self:UpdateExchangeFee(0)
  end
  function window:GetInfo()
    return roleEdit:GetText(), titleEdit:GetText(), content:GetText(), moneyEditsWindow:GetAmountStr()
  end
  return window
end
