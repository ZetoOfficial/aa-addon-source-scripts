PAGE_PER_MAIL_MAX_COUNT = 14
MAIL_ATTACHMENT_MAX_COUNT = 10
function GetMailIdx(pageCurrentIdx, pagePerCount, idx)
  return (pageCurrentIdx - 1) * pagePerCount + idx
end
function GetMailText(sender, text)
  if sender == ".scheduleItemNew" then
    sender = ".scheduleItem"
  end
  if string.byte(sender, 1) ~= 46 then
    if text == "sender" then
      return sender
    else
      return text
    end
  end
  local code = "return locale.mail" .. sender .. "." .. text
  local f = loadstring(code)
  if f == nil then
    if sender == ".questMail" and string.find(text, "\r\n") then
      text = string.gsub(text, "body%(%'", "")
      text = string.gsub(text, "%'%)", "")
    elseif sender == ".scheduleItem" and (string.find(text, "\r") or string.find(text, "\n")) then
      text = string.gsub(text, "\r", "")
      text = string.gsub(text, "\n", "\\n")
      f = loadstring("return locale.mail" .. sender .. "." .. text)
    end
    if f == nil then
      return text
    end
  end
  local found
  pcall(function()
    found = f()
  end)
  if found == nil then
    return text
  end
  if type(found) == "function" then
    found = found()
  end
  return found
end
function CreateCommercialMailTypeTextBadge(parent)
  local mailTypeBadge = W_ICON.CreateTextBadge("badge", parent, {
    info = {
      purchase = {
        text = locale.common.buy,
        colorKey = "orange"
      },
      event = {
        text = GetUIText(COMMON_TEXT, "event"),
        colorKey = "blue"
      },
      gift = {
        text = locale.common.present,
        colorKey = "pink"
      }
    },
    fontSize = GetLayoutMailbox().badgeFontSize
  })
  function mailTypeBadge:SetMailType(mailType, isGift)
    local mailTypeKey
    if mailType == MAIL_CHARGED then
      mailTypeKey = isGift and "gift" or "purchase"
    elseif mailType == MAIL_PROMOTION then
      mailTypeKey = "event"
    end
    mailTypeBadge:Set(mailTypeKey)
  end
  return mailTypeBadge
end
local contentDefaultHeight = 235
function CreateMailBackgoundFrame(id, parent, createBg)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
  frame:Show(true)
  frame:SetExtent(parent:GetWidth() - MARGIN.WINDOW_SIDE * 2, contentDefaultHeight)
  if createBg then
    local bg = frame:CreateDrawable(TEXTURE_PATH.PAPER_DECO, "type_13", "background")
    bg:AddAnchor("TOPLEFT", frame, 0, 0)
    bg:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  end
  return frame
end
function CreateUpperSectionOfReadMail(parent, isCommercialMail)
  local frame = W_MODULE:Create("upperSection", parent, W_MODULE.TYPES.HEADER_TABLE_A, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
  })
  parent:RegisterStack(frame)
  local firstLineKey = "sender"
  local secondLineKey = "title"
  local thirdLineKey = "date"
  local senderWidget, titleWidget
  frame:AddRow(firstLineKey, {
    title = {
      string = locale.mail.sender
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
        frame:Show(true)
        frame:SetExtent(valueMaxWidth, rowFrame:GetHeight())
        local title = frame:CreateChildWidget("label", "title", 0, true)
        title:SetExtent(valueMaxWidth, FONT_SIZE.MIDDLE)
        title:AddAnchor("LEFT", frame, 0, 0)
        title.style:SetAlign(ALIGN_LEFT)
        title.style:SetColorByKey("default")
        F_TEXT.ApplyAutoEllipsisTooltipText(title)
        senderWidget = title
        return frame
      end
    }
  })
  if isCommercialMail then
    frame:AddRow(secondLineKey, {
      title = {
        string = locale.mail.title
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
          frame:Show(true)
          frame:SetExtent(valueMaxWidth, rowFrame:GetHeight())
          local mailTypeBadge = CreateCommercialMailTypeTextBadge(frame)
          mailTypeBadge:AddAnchor("LEFT", frame, -3, 0)
          frame.mailTypeBadge = mailTypeBadge
          local offset = 3
          local title = frame:CreateChildWidget("label", "title", 0, true)
          title:SetExtent(valueMaxWidth - mailTypeBadge:GetWidth() - offset, FONT_SIZE.MIDDLE)
          title:AddAnchor("LEFT", mailTypeBadge, "RIGHT", offset, 0)
          title.style:SetAlign(ALIGN_LEFT)
          title.style:SetColorByKey("default")
          F_TEXT.ApplyAutoEllipsisTooltipText(title)
          return frame
        end
      }
    })
    function frame:FillCommercialMail(sender, title, date, mailType, isGift)
      frame:UpdateRow(firstLineKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            valueWidget.title:SetText(sender)
          end
        }
      })
      frame:UpdateRow(secondLineKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            valueWidget.mailTypeBadge:SetMailType(mailType, isGift)
            valueWidget.title:SetText(title)
          end
        }
      })
      frame:UpdateRow(thirdLineKey, {
        value = {string = date}
      })
    end
  else
    frame:AddRow(secondLineKey, {
      title = {
        string = locale.mail.title
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
          frame:Show(true)
          frame:SetExtent(valueMaxWidth, rowFrame:GetHeight())
          local mailTypeIcon = CreateMailTypeIconWidget("mailTypeIcon", frame)
          mailTypeIcon:Show(false)
          mailTypeIcon:AddAnchor("LEFT", frame, 0, 0)
          frame.mailTypeIcon = mailTypeIcon
          local offset = 3
          local title = frame:CreateChildWidget("label", "title", 0, true)
          title:SetExtent(valueMaxWidth, FONT_SIZE.MIDDLE)
          title:AddAnchor("LEFT", frame, 0, 0)
          title.style:SetAlign(ALIGN_LEFT)
          title.style:SetColorByKey("default")
          titleWidget = title
          return frame
        end
      }
    })
    function frame:FillMail(sender, title, date, mailType, isReceivedMail)
      frame:UpdateRow(firstLineKey, {
        title = {
          string = isReceivedMail and locale.mail.sender or locale.mail.receiver
        },
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            valueWidget.title:SetText(sender or "")
            ChangeColorInMailTitle(valueWidget.title, nil, false, false, mailType)
          end
        }
      })
      frame:UpdateRow(secondLineKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            valueWidget.mailTypeIcon:SetType(mailType)
            ChangeColorInMailTitle(valueWidget.title, valueWidget.mailTypeIcon, false, false, mailType)
            valueWidget.title:SetText(title or "")
            local inset = 0
            if valueWidget.mailTypeIcon:IsVisible() then
              inset = inset + valueWidget.mailTypeIcon:GetWidth() + 2
            end
            valueWidget.title:SetInset(inset, 0, 10, 0)
            F_TEXT.ApplyAutoEllipsisTooltipText(valueWidget.title, inset + 10)
          end
        }
      })
      frame:UpdateRow(thirdLineKey, {
        value = {string = date}
      })
    end
    function frame:GetSender()
      return senderWidget:GetText()
    end
    function frame:GetTitle()
      return titleWidget:GetText()
    end
  end
  frame:AddRow(thirdLineKey, {
    title = {
      string = X2Locale:LocalizeUiText(COMMON_TEXT, "date")
    }
  })
  return frame
end
function CreateContentSectionOfReadMail(parent, isCommercialMail)
  local frame = CreateMailBackgoundFrame("contentSection", parent, true)
  parent:RegisterStack(frame, 3)
  local width, height = frame:GetExtent()
  local defaultScrollWidth = width - MARGIN.WINDOW_SIDE * 2
  local scrollWindow = CreateScrollWindow(frame, "scrollWnd", 0)
  scrollWindow:SetExtent(defaultScrollWidth, height - MARGIN.WINDOW_SIDE * 2)
  scrollWindow:AddAnchor("TOP", frame, 0, MARGIN.WINDOW_SIDE)
  if isCommercialMail then
    do
      local upperText = scrollWindow.content:CreateChildWidget("textbox", "upperText", 0, false)
      upperText:SetWidth(scrollWindow.content:GetWidth())
      upperText:SetAutoResize(true)
      upperText.style:SetColorByKey("black")
      upperText:AddAnchor("TOP", scrollWindow.content, 0, 0)
      function frame:FillContent(str)
        upperText:SetText(str)
        scrollWindow:ResetScroll(upperText:GetHeight())
      end
      if baselibLocale.visibleRefundInfo then
        do
          local refundMessage = scrollWindow.content:CreateChildWidget("textbox", "refundMessage", 0, false)
          refundMessage:SetWidth(scrollWindow.content:GetWidth())
          refundMessage:SetAutoResize(true)
          refundMessage:AddAnchor("TOP", upperText, "BOTTOM", 0, MARGIN.WINDOW_SIDE / 2)
          refundMessage.style:SetColorByKey("red")
          local linkMessage = scrollWindow.content:CreateChildWidget("textbox", "linkMessage", 0, false)
          linkMessage:SetExtent(scrollWindow.content:GetWidth(), FONT_SIZE.MIDDLE)
          linkMessage:SetAutoResize(true)
          linkMessage:SetAutoWordwrap(false)
          linkMessage:AddAnchor("TOP", refundMessage, "BOTTOM", 0, MARGIN.WINDOW_SIDE / 2)
          linkMessage.style:SetColorByKey("default")
          linkMessage:SetText(GetUIText(COMMON_TEXT, "goods_mail_warring_msg"))
          local color = F_COLOR.GetColor("default")
          linkMessage:SetLineColor(color[1], color[2], color[3], color[4])
          linkMessage:SetUnderLine(baselibLocale.useRefundWebLink)
          if baselibLocale.useRefundWebLink == true then
            local linkButton = linkMessage:CreateChildWidget("button", "linkButton", 0, false)
            linkButton:AddAnchor("TOPLEFT", linkMessage, 0, 0)
            linkButton:AddAnchor("BOTTOMRIGHT", linkMessage, 0, 0)
            local RefreshButtonLeftButtonClickFunc = function()
              X2GoodsMail:OpenGoodMailWarringSite()
            end
            ButtonOnClickHandler(linkButton, RefreshButtonLeftButtonClickFunc)
          end
          function frame:SetRefundInfo(enableRefund, msg)
            refundMessage:SetText(msg)
            linkMessage:Show(msg ~= "" and baselibLocale.useRefundWebLink)
            local _, height = F_LAYOUT.GetExtentWidgets(upperText, linkMessage)
            scrollWindow:ResetScroll(height)
          end
        end
      end
    end
  else
    do
      local defaultText = scrollWindow.content:CreateChildWidget("gametooltip", "defaultText", 0, true)
      defaultText:AddAnchor("TOP", scrollWindow.content, 0, 0)
      defaultText:SetAutoWordwrap(true)
      defaultText.style:SetColorByKey("black")
      local iconModule = W_MODULE:Create("iconModule", scrollWindow.content, W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX, nil, {
        [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = scrollWindow.content:GetWidth() + 2
      })
      iconModule:Show(false)
      local guideIcon = W_ICON.CreateGuideIconWidget(scrollWindow.content)
      guideIcon:Show(false)
      local guideIconOffset = guideIcon:GetWidth() + 3
      local guideTooltip
      local function OnEnter(self)
        if guideTooltip == nil then
          return
        end
        SetTooltip(guideTooltip, self)
      end
      guideIcon:SetHandler("OnEnter", OnEnter)
      local function SetGuideTooltip(string)
        guideTooltip = string
      end
      local function AddAnchorGuideIcon(offset)
        local _, space = defaultText:GetHeightToLastLine()
        guideIcon:AddAnchor("TOPLEFT", defaultText, 0, space + offset)
        guideIcon:Show(true)
      end
      local function AddAnchorOfIconModule(index)
        local _, space = defaultText:GetHeightToLastLine()
        local offset = 17
        iconModule:AddAnchor("TOP", defaultText, 0, space + offset)
        iconModule:Show(true)
        defaultText:AttachLowerSpaceLine(index, iconModule:GetHeight() + offset * 4609434218613702656)
      end
      frame.drawablePool = {}
      local firstValueKey = "use"
      local secondValueKey = "drawable"
      local drawableInfo = {
        background = {key = "type02_new", color = "blue"},
        line = {key = "line_01", color = "default"}
      }
      local backgroundOffset = 15
      local function CreateDrawable(type)
        local refer = drawableInfo[type]
        if refer == nil then
          return
        end
        local drawable = defaultText:CreateDrawable(TEXTURE_PATH.DEFAULT, refer.key, "background")
        if refer.color ~= nil then
          drawable:SetTextureColor(refer.color)
        end
        table.insert(frame.drawablePool[type], drawable)
        if type == "background" then
          function drawable:SetStartPoint(index)
            defaultText:AttachLowerSpaceLine(index, 15)
            local _, startPoint = defaultText:GetHeightToLastLine()
            self:AddAnchor("TOP", defaultText, 0, startPoint - 7)
            drawable.startPoint = startPoint
          end
          function drawable:SetEndPoint(offset)
            if offset == nil then
              offset = MARGIN.WINDOW_SIDE
            end
            local _, endPoint = defaultText:GetHeightToLastLine()
            self:SetExtent(scrollWindow.content:GetWidth() + 5, endPoint - self.startPoint + offset)
          end
        elseif type == "line" then
          drawable:SetWidth(defaultText:GetWidth())
          function drawable:SetAnchor(index)
            local _, startPoint = defaultText:GetHeightToLastLine()
            self:AddAnchor("TOP", defaultText, 0, startPoint + 7)
            defaultText:AttachLowerSpaceLine(index, 10)
          end
        end
        return drawable
      end
      function frame:GetDrawable(type)
        if frame.drawablePool[type] == nil then
          frame.drawablePool[type] = {}
          return CreateDrawable(type)
        else
          for i, v in ipairs(frame.drawablePool[type]) do
            if v:IsVisible() == false then
              v:SetVisible(true)
              return v
            end
          end
          return CreateDrawable(type)
        end
      end
      function frame:ClearUseOfDrawable()
        for k, v in pairs(frame.drawablePool) do
          for i, v2 in ipairs(v) do
            v2:SetVisible(false)
          end
        end
      end
      local function GetBodyWidth(mailType, sender)
        local showSmallWidth = false
        if mailType == MAIL_AUC_BID_WIN or mailType == MAIL_BILLING or mailType == MAIL_SYS_SELL_BACKPACK or mailType == MAIL_HOUSING_REBUILD or mailType == MAIL_AUC_OFF_SUCCESS or mailType == MAIL_BALANCE_RECEIPT or mailType == MAIL_RESIDENT_BALANCE then
          showSmallWidth = true
        elseif mailType == MAIL_HOUSING_SALE and sender ~= ".houseSellCancel" then
          showSmallWidth = true
        end
        if showSmallWidth then
          return scrollWindow.content:GetWidth() - backgroundOffset
        else
          return scrollWindow.content:GetWidth()
        end
      end
      local function UpdateBodyHeight(mailType)
        local curHeight = frame:GetHeight()
        local frameHeight = contentDefaultHeight
        if mailType == MAIL_BILLING or mailType == MAIL_HERO_DROPOUT_COMEBACK_REQUEST then
          frameHeight = 342
        end
        if curHeight == frameHeight then
          return
        end
        frame:SetHeight(frameHeight)
        scrollWindow:SetHeight(frameHeight - MARGIN.WINDOW_SIDE * 2)
      end
      local blueColor = F_COLOR.GetColor("blue", true)
      local redColor = F_COLOR.GetColor("red", true)
      local grayColor = F_COLOR.GetColor("default_gray", true)
      local GetSellBackpackGuideTooltip = function(receiverCase, sellerRatio)
        local str = GetCommonText("mail_actual_gain_tip_crafter_title")
        if receiverCase == 1 then
          str = GetCommonText("mail_actual_gain_tip_seller_title")
        end
        if sellerRatio == nil then
          sellerRatio = X2Store:GetSellerShareRatio()
        end
        str = F_TEXT.SetEnterString(str, GetUIText(COMMON_TEXT, "mail_actual_gain_tip", tostring(100 - sellerRatio), tostring(sellerRatio)))
        return str
      end
      function frame:FillContent(bodyInfo, sender)
        local mailType = bodyInfo.mail_type
        UpdateBodyHeight(mailType)
        defaultText:SetWidth(GetBodyWidth(mailType, sender))
        defaultText:ClearLines()
        self:ClearUseOfDrawable()
        iconModule:Show(false)
        scrollWindow:SetValue(0)
        guideTooltip = nil
        guideIcon:Show(false)
        local height = 0
        local convertedBody = GetMailText(sender, bodyInfo.text)
        if mailType == MAIL_AUC_BID_WIN then
          local money = convertedBody.money
          if money == nil then
            return
          end
          local index = defaultText:AddLine(convertedBody.bodyTitle, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          local background = frame:GetDrawable("background")
          background:SetStartPoint(index)
          index = defaultText:AddLine(locale.mail.bidMoney, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          defaultText:AddAnotherSideLine(index, F_MONEY:GetCostStringByCurrency(F_MONEY.currency.auctionBid, tostring(money)), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
          background:SetEndPoint()
        elseif mailType == MAIL_AUC_OFF_SUCCESS then
          local bidMoney = convertedBody.bidMoney
          local money = convertedBody.money
          local deposit = convertedBody.deposit
          if bidMoney ~= nil then
            local text = string.format("%sx%s", GetUIText(MAIL_TEXT, "sell_backpack_item_name", convertedBody.itemName), convertedBody.count)
            local index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AttachLowerSpaceLine(index, 15)
            local background = frame:GetDrawable("background")
            background:SetStartPoint(index)
            index = defaultText:AddLine(locale.mail.bidMoney, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, F_MONEY:GetCostStringByCurrency(F_MONEY.currency.auctionBid, bidMoney), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "registration_fee"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            text = F_TEXT.SetSignFormat(true, F_MONEY:GetCostStringByCurrency(F_MONEY.currency.auctionFee, deposit))
            defaultText:AddAnotherSideLine(index, text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            local chargePers = convertedBody.chargePers
            if chargePers == nil then
              text = string.format("%s", locale.mail.charge)
            else
              text = string.format("%s (%s)", locale.mail.charge, chargePers)
            end
            index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            text = string.format("- %s", F_MONEY:GetCostStringByCurrency(F_MONEY.currency.auctionBid, convertedBody.charge))
            defaultText:AddAnotherSideLine(index, text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            local advantage = convertedBody.advantage
            if advantage ~= nil and 0 < tonumber(advantage) then
              text = string.format("%s%s", redColor, GetUIText(MAIL_TEXT, "auction_sales_advantage_pcbang", advantage))
              index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            end
            local line = frame:GetDrawable("line")
            line:SetAnchor(index)
            index = defaultText:AddLine(locale.mail.profit, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            if F_MONEY.currency.auctionBid == F_MONEY.currency.auctionFee then
              text = F_MONEY:GetCostStringByCurrency(F_MONEY.currency.auctionBid, money)
            else
              local result = X2Util:NumberToString(tonumber(money) - tonumber(deposit))
              text = F_MONEY:GetCostStringByCurrency(F_MONEY.currency.auctionBid, result)
            end
            defaultText:AddAnotherSideLine(index, text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            if F_MONEY.currency.auctionBid ~= F_MONEY.currency.auctionFee then
              rightText = F_MONEY:GetCostStringByCurrency(F_MONEY.currency.auctionFee, deposit)
              index = defaultText:AddLine(rightText, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "right", ALIGN_RIGHT, 0)
            end
            background:SetEndPoint()
          end
        elseif mailType == MAIL_AUC_OFF_FAIL then
          defaultText:AddLine(convertedBody.bodyTitle, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
        elseif mailType == MAIL_BILLING then
          local text = F_TEXT.SetColonFormat(GetUIText(MAIL_TEXT, "tax_subject"), string.format("%s%s", blueColor, convertedBody.name))
          defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          local period = X2Time:TimeToDate(convertedBody.tax_period_end)
          text = F_TEXT.SetColonFormat(GetUIText(MAIL_TEXT, "tax_period"), string.format("%s%s%s", blueColor, locale.time.GetDateToDateFormat(period), locale.housing.untilTerm))
          defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          local unpaidCount = convertedBody.unpaid_count
          local payPeriod = convertedBody.pay_period
          local period = X2Time:TimeToDate(payPeriod)
          local remainDate = X2Time:PeriodTimeToDate(X2Time:GetLocalTime(), payPeriod)
          local dateFormat = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
          if tonumber(unpaidCount) >= 1 then
            text = F_TEXT.SetColonFormat(locale.housing.demolishDate, string.format("%s%s(%s%s)", redColor, locale.time.GetDateToDateFormat(period, FILTER), locale.time.GetRemainDateToDateFormat(remainDate), locale.housing.left))
          else
            text = F_TEXT.SetColonFormat(X2Locale:LocalizeUiText(MAIL_TEXT, "pay_period"), string.format("%s%s%s(%s%s)", redColor, locale.time.GetDateToDateFormat(period, FILTER), locale.housing.untilTerm, locale.time.GetRemainDateToDateFormat(remainDate), locale.housing.left))
          end
          index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          local background = frame:GetDrawable("background")
          background:SetStartPoint(index)
          local taxType = tonumber(convertedBody.tax_type)
          index = defaultText:AddLine(GetUIText(COMMON_TEXT, "base_tax"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          defaultText:AddAnotherSideLine(index, F_MONEY:GetTaxString(convertedBody.basic_tax, taxType), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
          local isHeavyTaxHouse = convertedBody.isHeavyTaxHouse
          if isHeavyTaxHouse == "true" then
            index = defaultText:AddLine(GetUIText(MAIL_TEXT, "dominion_tax"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, convertedBody.dominion_tax_rate, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
          end
          local hostileTaxRate = convertedBody.hostile_tax_rate
          if hostileTaxRate ~= nil and 0 < tonumber(hostileTaxRate) then
            index = defaultText:AddLine(GetCommonText("housing_hostile_faction_tax"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, hostileTaxRate, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
          end
          local monopolyTaxRate = convertedBody.monopoly_tax_rate
          if monopolyTaxRate ~= nil and 0 < tonumber(monopolyTaxRate) then
            index = defaultText:AddLine(GetCommonText("monopoly_tax_rate"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, monopolyTaxRate, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
          end
          local desc = locale.housing.taxExemptionWarning
          if isHeavyTaxHouse == "true" then
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "housing_possession_count"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, convertedBody.heavyTaxHouseCount, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            desc = locale.housing.tax_warning
          end
          index = defaultText:AddLine(GetUIText(MAIL_TEXT, "unpaid_count"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          defaultText:AddAnotherSideLine(index, tostring(unpaidCount), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
          local totalTax = convertedBody.total_tax
          if taxType == HOUSING_TAX_SEAL then
            background:SetEndPoint()
            iconModule:SetData({
              titleInfo = {
                title = GetUIText(COMMON_TEXT, "housing_tax_item")
              },
              itemIconInfo = {
                itemInfo = X2House:GetTaxItem(),
                stack = {
                  X2House:CountTaxItemInBag(),
                  X2House:CountTaxItemForTax(totalTax, taxType)
                }
              }
            })
            AddAnchorOfIconModule(index)
          else
            local line = frame:GetDrawable("line")
            line:SetAnchor(index)
            text = string.format("%s%s", redColor, GetUIText(MAIL_TEXT, "total_tax"))
            index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            text = string.format("%s%s", redColor, F_MONEY:GetTaxString(totalTax, taxType))
            defaultText:AddAnotherSideLine(index, text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            background:SetEndPoint(5)
            defaultText:AttachLowerSpaceLine(index, 5)
          end
          if tonumber(unpaidCount) >= 1 then
            text = string.format("%s%s", redColor, GetUIText(HOUSING_TEXT, "warning_default"))
            local index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_CENTER, 0)
            defaultText:AttachLowerSpaceLine(index, 5)
          end
          defaultText:AddLine(string.format("%s%s", grayColor, desc), "", FONT_SIZE.MIDDLE, "left", ALIGN_CENTER, 0)
        elseif mailType == MAIL_SYS_SELL_BACKPACK then
          local index = defaultText:AddLine(convertedBody.itemName, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          local background = frame:GetDrawable("background")
          background:SetStartPoint(index)
          local text = ""
          local index
          local receiverCase = convertedBody.receiverCase
          local freshness = tonumber(convertedBody.freshness)
          local numMerchantRatio = tonumber(convertedBody.specialtyMerchantRatio)
          if convertedBody.coinType == 0 then
            index = defaultText:AddLine(locale.store_specialty.prices, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, string.format("%d%%", convertedBody.ratio), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            if freshness > 0 then
              index = defaultText:AddLine(GetCommonText("freshness"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              defaultText:AddAnotherSideLine(index, string.format("%d%%", freshness), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
            index = defaultText:AddLine(locale.mail.interest, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, string.format("%d%%", convertedBody.interest), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            if numMerchantRatio ~= 0 then
              index = defaultText:AddLine(GetCommonText("specialty_merchant_ratio"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              defaultText:AddAnotherSideLine(index, string.format("%d%%", numMerchantRatio), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
            if receiverCase ~= nil and receiverCase ~= 2 and receiverCase ~= 3 then
              local line = frame:GetDrawable("line")
              line:SetAnchor(index)
              index = defaultText:AddLine(locale.mail.totalSellBackpackMoney, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              text = string.format("|u%d;|r", convertedBody.crafterCoinCount + convertedBody.sellerCoinCount)
              defaultText:AddAnotherSideLine(index, text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
              AddAnchorGuideIcon(1)
              text = string.format("%s%s|r", blueColor, GetCommonText("mail_actual_gain"))
              index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, guideIconOffset)
              local value
              if convertedBody.receiverCase == 1 then
                value = convertedBody.sellerCoinCount
              else
                value = convertedBody.crafterCoinCount
              end
              defaultText:AddAnotherSideLine(index, string.format("%s|u%d;", blueColor, value), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
          elseif receiverCase ~= 3 then
            index = defaultText:AddLine(GetCommonText("mail_sell_backpack_early_money"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, convertedBody.earlyMoney, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            local extraRatio = tonumber(convertedBody.extraRatio)
            local extraRatioKind = convertedBody.extraRatioKind
            if extraRatio > 0 then
              if extraRatioKind == 1 then
                index = defaultText:AddLine(GetCommonText("mail_sell_backpack_pcbang_ratio"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
                defaultText:AddAnotherSideLine(index, string.format("%d%%", extraRatio), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
              elseif extraRatioKind == 2 then
                local info = X2Store:GetAccountBuffInfoUsingSpecialityConfig()
                index = defaultText:AddLine(GetCommonText("mail_sell_backpack_account_buff_ratio"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
                defaultText:AddAnotherSideLine(index, string.format("%d%%", extraRatio), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
              end
            end
            index = defaultText:AddLine(locale.store_specialty.prices, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, string.format("%d%%", convertedBody.ratio), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            if 0 < tonumber(convertedBody.bargain) then
              index = defaultText:AddLine(locale.mail.bargainingMoney, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              defaultText:AddAnotherSideLine(index, convertedBody.bargainingMoney, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
            if freshness > 0 then
              index = defaultText:AddLine(GetCommonText("freshness"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              defaultText:AddAnotherSideLine(index, string.format("%d%%", freshness), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
            index = defaultText:AddLine(locale.mail.interest, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, string.format("%d%%", convertedBody.interest), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            if numMerchantRatio ~= 0 then
              index = defaultText:AddLine(GetCommonText("specialty_merchant_ratio"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              defaultText:AddAnotherSideLine(index, string.format("%d%%", numMerchantRatio), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
            local line = frame:GetDrawable("line")
            line:SetAnchor(index)
            index = defaultText:AddLine(locale.mail.totalSellBackpackMoney, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, convertedBody.totalMoney, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            if receiverCase ~= 2 then
              AddAnchorGuideIcon(1)
              text = string.format("%s%s|r", blueColor, GetCommonText("mail_actual_gain"))
              index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, guideIconOffset)
              defaultText:AddAnotherSideLine(index, string.format("%s%s", blueColor, convertedBody.actualGain), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
          end
          background:SetEndPoint()
          SetGuideTooltip(GetSellBackpackGuideTooltip(convertedBody.receiverCase, convertedBody.sellerRatio))
          local offset = 20
          local tradeGood = convertedBody.tradeGood
          if tradeGood == nil or tradeGood == 0 then
            if index ~= nil then
              defaultText:AttachLowerSpaceLine(index, offset)
            end
            text = string.format("%s%s", grayColor, locale.mail.sellBackpackTip)
            index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_CENTER, 0)
            offset = 10
          end
          local revenueSanction = convertedBody.revenueSanction
          if revenueSanction ~= nil and revenueSanction == 1 then
            defaultText:AttachLowerSpaceLine(index, offset)
            text = string.format("%s%s", redColor, GetUIText(COMMON_TEXT, "revenue_sanction_msg"))
            defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_CENTER, 0)
          end
        elseif mailType == MAIL_HOUSING_SALE then
          local text = ""
          local index
          if sender == ".houseSellCancel" then
            defaultText:AddLine(convertedBody, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          elseif sender == ".houseSold" then
            text = F_TEXT.SetColonFormat(GetCommonText("buyerName"), convertedBody.buyerName)
            index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            text = F_TEXT.SetColonFormat(GetUIText(MAIL_TEXT, "tax_subject"), convertedBody.houseName)
            index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            local background = frame:GetDrawable("background")
            background:SetStartPoint(index)
            index = defaultText:AddLine(locale.mail.housePrice, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, F_MONEY:GetCostStringByCurrency(F_MONEY.currency.houseSale, convertedBody.price), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            local tax = tonumber(convertedBody.tax)
            if tax ~= nil and tax > 0 then
              text = string.format("%s(%s%%)", GetUIText(COMMON_TEXT, "housing_trade_tax_rate"), convertedBody.taxRate)
              index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              text = string.format("-%s", F_MONEY:GetCostStringByCurrency(F_MONEY.currency.houseSale, tax))
              defaultText:AddAnotherSideLine(index, text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
            background:SetEndPoint()
          elseif sender == ".houseBought" then
            text = F_TEXT.SetColonFormat(GetCommonText("seller"), convertedBody.sellerName)
            index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            text = F_TEXT.SetColonFormat(GetUIText(MAIL_TEXT, "tax_subject"), convertedBody.houseName)
            index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            local background = frame:GetDrawable("background")
            background:SetStartPoint(index)
            index = defaultText:AddLine(locale.mail.housePrice, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, F_MONEY:GetCostStringByCurrency(F_MONEY.currency.houseSale, convertedBody.price), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            background:SetEndPoint()
          end
        elseif mailType == MAIL_HOUSING_REBUILD then
          local index
          local deposit = convertedBody.deposit
          if deposit ~= -1 then
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "rebuilding_mail_body_include_deposit"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          else
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "rebuilding_mail_body"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          end
          defaultText:AttachLowerSpaceLine(index, 10)
          local str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "existing_housing_name"), string.format("%s%s|r", blueColor, convertedBody.existingHousingName))
          defaultText:AddLine(str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          str = F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "rebuilding_housing_name"), string.format("%s%s|r", blueColor, convertedBody.rebuilngHousingName))
          index = defaultText:AddLine(str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          if deposit ~= -1 then
            local background = frame:GetDrawable("background")
            background:SetStartPoint(index)
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "deposit_item_count"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, string.format("|x%d;", deposit), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            background:SetEndPoint()
          end
        elseif mailType == MAIL_BATTLE_FIELD_REWARD then
          local index = defaultText:AddLine(convertedBody, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          if sender == ".battleFieldReward" or sender == ".battleFieldRewardNew" then
            defaultText:AttachLowerSpaceLine(index, 30)
            defaultText:AddLine(GetUIText(COMMON_TEXT, "mail_body_battle_field_reward"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_CENTER, 0)
          end
        elseif mailType == MAIL_HERO_CANDIDATE_ALARM or mailType == MAIL_HERO_ELECTION_ITEM then
          local text = convertedBody.msg
          local index = defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          defaultText:AttachLowerSpaceLine(index, 50)
          local dfStart = X2Time:TimeToDate(convertedBody.periodStart)
          local dfEnd = X2Time:TimeToDate(convertedBody.periodEnd)
          local DATE_FORMAT = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR
          local DATE_FORMAT2 = FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR
          local endFilter = mailBoxLocale.MakeEndFilter(dfStart, dfEnd, DATE_FORMAT, DATE_FORMAT2)
          text = mailType == MAIL_HERO_CANDIDATE_ALARM and GetUIText(COMMON_TEXT, "abstain_period") or GetUIText(COMMON_TEXT, "activity_period")
          text = F_TEXT.SetColonFormat(text, string.format("%s%s~%s|r", blueColor, locale.time.GetDateToDateFormat(dfStart, DATE_FORMAT), locale.time.GetDateToDateFormat(dfEnd, endFilter)))
          defaultText:AddLine(text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "center", ALIGN_CENTER, 0)
        elseif mailType == MAIL_HERO_DROPOUT_COMEBACK_REQUEST then
          local index = defaultText:AddLine(convertedBody, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          local _, _, rewardInfo = X2Faction:GetHeroDropoutComebackRequestInfo()
          iconModule:SetData({
            titleInfo = {
              title = GetUIText(COMMON_TEXT, "achievement_reward")
            },
            itemIconInfo = {itemInfo = rewardInfo, stack = 1}
          })
          AddAnchorOfIconModule(index)
          defaultText:AddLine(GetUIText(COMMON_TEXT, "faction_change_reward_caption"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_CENTER, 0)
        elseif mailType == MAIL_BALANCE_RECEIPT or mailType == MAIL_RESIDENT_BALANCE then
          local zoneGroup = tonumber(convertedBody.zoneGroupType)
          local zoneName = string.format("%s%s", blueColor, X2Dominion:GetZoneGroupName(zoneGroup))
          local index = defaultText:AddLine(GetUIText(COMMON_TEXT, "resident_balance_receipt_area", zoneName), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          local str = ""
          local background = frame:GetDrawable("background")
          local currency = convertedBody.currency and tonumber(convertedBody.currency) or CURRENCY_GOLD
          local totalServicePoint = convertedBody.totalServicePoint
          if tonumber(totalServicePoint) ~= 0 then
            local ranking = convertedBody.ranking
            if ranking ~= nil and tonumber(ranking) ~= 0 then
              local ranking = string.format("%s%s", blueColor, tostring(ranking))
              index = defaultText:AddLine(GetUIText(COMMON_TEXT, "my_service_point_ranking", ranking), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            end
            local totalPoint = string.format("%s%s", blueColor, tostring(totalServicePoint))
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "resident_balance_receipt_total_service_point", totalPoint), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            local myPoint = string.format("%s%s", blueColor, tostring(convertedBody.myServicePoint))
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "resident_balance_receipt_my_service_point", myPoint), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            background:SetStartPoint(index)
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "resident_balance_receipt_service_point_per"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            defaultText:AddAnotherSideLine(index, F_MONEY:GetCostStringByCurrency(currency, tostring(convertedBody.chargeRate)), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            if mailType == MAIL_RESIDENT_BALANCE then
              str = GetUIText(COMMON_TEXT, "resident_balance_receipt_total_charge")
            else
              str = GetUIText(COMMON_TEXT, "dominion_balance_receipt_total_charge")
            end
            index = defaultText:AddLine(str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            str = F_MONEY:GetCostStringByCurrency(currency, tostring(convertedBody.totalCharge))
            defaultText:AddAnotherSideLine(index, str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            local extortionAll = convertedBody.extortionAll
            if extortionAll ~= nil and tonumber(extortionAll) ~= 0 then
              index = defaultText:AddLine(GetUIText(COMMON_TEXT, "siege_lose_refund"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              str = string.format("%s%s", redColor, F_MONEY:GetCostStringByCurrency(currency, tostring(extortionAll)))
              defaultText:AddAnotherSideLine(index, str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
            if mailType == MAIL_RESIDENT_BALANCE then
              str = GetUIText(COMMON_TEXT, "resident_balance_receipt_local_tax")
            else
              str = GetUIText(COMMON_TEXT, "dominion_balance_receipt_local_tax")
            end
            index = defaultText:AddLine(str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            text = string.format("%d%%", bodyInfo.system_charge / 10)
            defaultText:AddAnotherSideLine(index, text, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            if 0 < X2Dominion:GetTaxRate(zoneGroup) then
              index = defaultText:AddLine(GetUIText(COMMON_TEXT, "hero_tax"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
              local heroTax = convertedBody.heroTax
              if heroTax == nil or tonumber(heroTax) == 0 then
                str = GetUIText(TOOLTIP_TEXT, "nobody")
              else
                str = string.format("%s%%", heroTax)
              end
              defaultText:AddAnotherSideLine(index, str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            end
          else
            background:SetStartPoint(index)
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "siege_win_refund"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            str = F_MONEY:GetCostStringByCurrency(currency, tostring(convertedBody.extortionAll))
            defaultText:AddAnotherSideLine(index, str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "siege_raid_team_memeber_count"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
            str = tostring(convertedBody.extortionMember)
            defaultText:AddAnotherSideLine(index, str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
          end
          local line = frame:GetDrawable("line")
          line:SetAnchor(index)
          index = defaultText:AddLine(GetUIText(COMMON_TEXT, "resident_balance_receipt_dividend"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          str = F_MONEY:GetCostStringByCurrency(currency, tostring(convertedBody.myDividend))
          defaultText:AddAnotherSideLine(index, str, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, ALIGN_RIGHT, 0)
          background:SetEndPoint()
          defaultText:AttachLowerSpaceLine(index, 20)
          if mailType == MAIL_RESIDENT_BALANCE then
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "resident_balance_formula_body"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          elseif tonumber(convertedBody.totalServicePoint) ~= 0 then
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "dominion_balance_formula"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          else
            index = defaultText:AddLine(GetUIText(COMMON_TEXT, "dominion_extortion_formula"), FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
          end
        else
          defaultText:AddLine(convertedBody, FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE, "left", ALIGN_LEFT, 0)
        end
        parent:SelectInformation(mailType, convertedBody)
        scrollWindow:ResetScroll(defaultText:GetHeight())
      end
    end
  end
  return frame
end
function CreateBottomSectionOfReadMail(parent, isCommercialMail)
  local frame = parent:CreateChildWidget("emptywidget", "bottomSection", 0, true)
  frame:Show(true)
  frame:SetExtent(parent:GetWidth() - MARGIN.WINDOW_SIDE * 2, 235)
  local iconGroupData = {
    emptyIconShow = true,
    maxIconCount = MAIL_ATTACHMENT_MAX_COUNT,
    newLineCount = 5,
    [W_MODULE.ATTRIBUTE.ICON_GAP] = 2,
    [W_MODULE.ATTRIBUTE.ICON_SIZE] = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_40),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = isCommercialMail and W_MODULE.ANCHOR_ALIGN_TYPE.CENTER or W_MODULE.ANCHOR_ALIGN_TYPE.LEFT
  }
  if not isCommercialMail then
    iconGroupData[W_MODULE.ATTRIBUTE.ICON_CLICK_FUNC] = function(arg, index, iconInfo)
      if arg == "LeftButton" then
        if X2Mail:GetCurrentMailAttachedItemCount() == 0 then
          return
        end
        local mailItemInfo = X2Mail:GetCurrentMailItem(iconInfo.index)
        if mailItemInfo == nil then
          return
        end
        if parent.isTakeOne == true then
          return
        end
        X2Mail:TakeCurrentMailItem(iconInfo.index)
        F_SOUND.PlayUISound("event_trade_item_recv", true)
      end
    end
  end
  local iconGroup = W_MODULE:Create("iconGroup", frame, W_MODULE.TYPES.ICON_GROUP, iconGroupData)
  iconGroup:AddAnchor("TOP", frame, 0, 0)
  function frame:FillAttachItems(info, isSentMail)
    local data = iconGroup:GetData()
    data.iconInfo = info
    iconGroup:SetData(data)
  end
  local buttonSet = W_MODULE:Create("buttonSet", frame, W_MODULE.TYPES.BUTTON_SET, nil, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = frame:GetWidth()
  })
  if isCommercialMail then
    iconGroup:AddAnchor("TOP", frame, 0, 0)
    buttonSet:AddAnchor("TOP", iconGroup, "BOTTOM", 0, parent:FooterStackGap())
    buttonSet:AddButton("receiveButton", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "goods_receive"),
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
      enable = false
    })
    local _, height = F_LAYOUT.GetExtentWidgets(iconGroup, buttonSet)
    frame:SetHeight(height)
  else
    iconGroup:AddAnchor("TOPLEFT", frame, 0, 0)
    do
      local valueboxWidth = 180
      local moneyModule = W_MODULE:Create("moneyModule", frame, W_MODULE.TYPES.VALUE_BOX, {
        [W_MODULE.ATTRIBUTE.TYPE] = "cost",
        [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
        [W_MODULE.ATTRIBUTE.VALUE] = 0
      }, {
        [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false
      })
      moneyModule:AddAnchor("TOPRIGHT", frame, 0, 0)
      moneyModule:SetWidth(valueboxWidth)
      local offset = 3
      local anchorTarget = moneyModule
      local receiveButtonOffset = 0
      local aaPointModule
      local featureSet = X2Player:GetFeatureSet()
      if featureSet.aaPoint then
        aaPointModule = W_MODULE:Create("aaPointModule", frame, W_MODULE.TYPES.VALUE_BOX, {
          [W_MODULE.ATTRIBUTE.TYPE] = "aa_point",
          [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_AA_POINT,
          [W_MODULE.ATTRIBUTE.VALUE] = 0
        }, {
          [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false
        })
        aaPointModule:AddAnchor("TOP", moneyModule, "BOTTOM", 0, offset)
        aaPointModule:SetWidth(valueboxWidth)
        anchorTarget = aaPointModule
        receiveButtonOffset = 6
      else
        receiveButtonOffset = 3
      end
      local honorPointModule = W_MODULE:Create("honorPointModule", frame, W_MODULE.TYPES.VALUE_BOX, {
        [W_MODULE.ATTRIBUTE.TYPE] = "honor_point",
        [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_HONOR_POINT,
        [W_MODULE.ATTRIBUTE.VALUE] = 0
      }, {
        [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false
      })
      honorPointModule:AddAnchor("TOP", anchorTarget, "BOTTOM", 0, offset)
      honorPointModule:SetWidth(valueboxWidth)
      local attachReceiveButton = frame:CreateChildWidget("button", "attachReceiveButton", 0, true)
      attachReceiveButton:Enable(false)
      attachReceiveButton:AddAnchor("TOPRIGHT", honorPointModule, "BOTTOMRIGHT", 0, receiveButtonOffset)
      attachReceiveButton:SetStyle("mail_receive_all_item")
      local OnEnter = function(self)
        SetTargetAnchorTooltip(locale.mail.attachRecv, "TOPLEFT", self, "BOTTOMRIGHT", -2, -2)
      end
      attachReceiveButton:SetHandler("OnEnter", OnEnter)
      local moneyReceiveButton = frame:CreateChildWidget("button", "moneyReceiveButton", 0, true)
      moneyReceiveButton:Enable(false)
      moneyReceiveButton:AddAnchor("RIGHT", attachReceiveButton, "LEFT", 0, 0)
      moneyReceiveButton:SetStyle("mail_receive_money")
      local OnEnter = function(self)
        SetTargetAnchorTooltip(locale.mail.moneyRece, "TOPLEFT", self, "BOTTOMRIGHT", -2, -2)
      end
      moneyReceiveButton:SetHandler("OnEnter", OnEnter)
      if featureSet.reportSpamMail then
        buttonSet:AddButton("reportButton", {
          skin = "report",
          [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
          tooltip = GetUIText(TOOLTIP_TEXT, "report_bad_mail"),
          enable = false
        })
      end
      buttonSet:AddButton("leftButton", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "return_mail"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
        enable = false
      })
      buttonSet:AddButton("centerButton", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "delete"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
        enable = false
      })
      buttonSet:AddButton("rightButton", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "reply_mail"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
        enable = false
      })
      local GetVisible = function(mailType)
        if mailType == MAIL_BILLING or mailType == MAIL_TAXRATE_CHANGED or mailType == MAIL_HERO_DROPOUT_COMEBACK_REQUEST then
          return false
        else
          return true
        end
      end
      local GetEnableOfAllAttachButton = function(mailType, isReceivedMail, itemCount)
        if not isReceivedMail then
          return false
        end
        if mailType == MAIL_AUC_OFF_SUCCESS then
          return false
        else
          return itemCount ~= 0 and true or false
        end
      end
      local function GetEnableOfMoney(mailType, isReceivedMail, money, aaPoint, honorPoint)
        if not isReceivedMail then
          return false
        end
        if mailType == MAIL_AUC_OFF_CANCEL or mailType == MAIL_AUC_OFF_FAIL or mailType == MAIL_AUC_BID_WIN then
          return false
        end
        local moneyCheck = money ~= "0" or honorPoint ~= "0"
        if featureSet.aaPoint then
          moneyCheck = moneyCheck or aaPoint ~= "0"
        end
        return moneyCheck
      end
      function frame:FillAllAttaches(mailType, isReceivedMail)
        local money = X2Mail:GetCurrentMailMoneyStr()
        local aaPoint = X2Mail:GetCurrentMailAAPointStr()
        local honorPoint = X2Mail:GetCurrentMailHonorPointStr()
        local itemCount = X2Mail:GetCurrentMailAttachedItemCount()
        local visible = GetVisible(mailType)
        if visible then
          local attachEnable = GetEnableOfAllAttachButton(mailType, isReceivedMail, itemCount)
          attachReceiveButton:Enable(attachEnable)
          local moneyEnable = GetEnableOfMoney(mailType, isReceivedMail, money, aaPoint, honorPoint)
          moneyReceiveButton:Enable(moneyEnable)
          attachReceiveButton:Enable(moneyEnable or attachEnable)
          moneyReceiveButton:Show(true)
          attachReceiveButton:Show(true)
          local prevData = moneyModule:GetData()
          prevData[W_MODULE.ATTRIBUTE.VALUE] = money or 0
          moneyModule:SetData(prevData)
          moneyModule:Show(true)
          if aaPointModule ~= nil then
            prevData = aaPointModule:GetData()
            prevData[W_MODULE.ATTRIBUTE.VALUE] = aaPoint or 0
            aaPointModule:SetData(prevData)
            aaPointModule:Show(true)
          end
          prevData = honorPointModule:GetData()
          prevData[W_MODULE.ATTRIBUTE.VALUE] = honorPoint or 0
          honorPointModule:SetData(prevData)
          honorPointModule:Show(true)
          local datas = {}
          if itemCount ~= 0 then
            for i = 1, MAIL_ATTACHMENT_MAX_COUNT do
              local mailItemInfo = X2Mail:GetCurrentMailItem(i)
              if mailItemInfo ~= nil then
                mailItemInfo.index = i
                table.insert(datas, {
                  info = mailItemInfo,
                  stack = GetItemStackCount(mailItemInfo),
                  [W_MODULE.ATTRIBUTE.ENABLE] = isReceivedMail and true or false
                })
              end
            end
          end
          self:FillAttachItems(datas)
          iconGroup:Show(true)
          buttonSet:RemoveAllAnchors()
          buttonSet:AddAnchor("TOPRIGHT", attachReceiveButton, "BOTTOMRIGHT", 0, parent:FooterStackGap())
          local _, height = F_LAYOUT.GetExtentWidgets(iconGroup, buttonSet)
          frame:SetHeight(height)
        else
          moneyReceiveButton:Show(false)
          attachReceiveButton:Show(false)
          moneyModule:Show(false)
          if aaPointModule ~= nil then
            aaPointModule:Show(false)
          end
          honorPointModule:Show(false)
          iconGroup:Show(false)
          buttonSet:RemoveAllAnchors()
          buttonSet:AddAnchor("TOP", frame, 0, 0)
          frame:SetHeight(buttonSet:GetHeight())
        end
      end
    end
  end
  return frame
end
