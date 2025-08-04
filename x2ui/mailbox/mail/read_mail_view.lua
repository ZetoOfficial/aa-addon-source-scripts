function SetViewOfReadMailWindow(id, parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430), 575)
  window:SetTitle(locale.mail.readMail)
  local upperSection = CreateUpperSectionOfReadMail(window, false)
  local contentSection = CreateContentSectionOfReadMail(window, false)
  local bottomSection = CreateBottomSectionOfReadMail(window, false)
  window:RegisterStack(bottomSection, 10)
  local taxType, totalTax
  local function GetReplyMailInfos()
    local info = {}
    info.sender = upperSection:GetSender()
    info.title = X2Util:UTF8StringLimit(string.format("%s%s", locale.mail.reply, upperSection:GetTitle()), WRITE_MAIL_TITLE_MAX_LENGTH, F_TEXT.GetEllipsisStr())
    return info
  end
  local featureSet = X2Player:GetFeatureSet()
  if featureSet.reportSpamMail then
    bottomSection.buttonSet:UpdateButton("reportButton", {
      clickFunc = function()
        if featureSet.reportBadUser then
          X2Trial:StartReportBadUserUI(upperSection:GetSender())
        else
          X2Mail:ReportSpam(window.mailId)
          window:Show(false)
        end
      end
    })
  end
  bottomSection.buttonSet:UpdateButton("rightButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "reply_mail"),
    clickFunc = function()
      local info = GetReplyMailInfos()
      parent:ShowWriteWindow(true)
      GetWriteMailWindow():FillReplyInfos(info)
    end
  })
  local CENTER_BUTTON_TYPE = {DELETE = 1, PAY_TAX = 2}
  local LEFT_BUTTON_TYPE = {RETURN = 1, COMEBACK = 2}
  local centerButtonType, leftButtonType
  function window:SetDeleteFundOnCenterButton()
    bottomSection.buttonSet:UpdateButton("centerButton", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "delete"),
      clickFunc = function()
        X2Mail:DeleteCurrentMail()
        window:Show(false)
        F_SOUND.PlayUISound("event_current_mail_delete", true)
      end
    })
  end
  function window:SetPayTaxFuncOnCenterButton()
    bottomSection.buttonSet:UpdateButton("centerButton", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "pay_tax"),
      clickFunc = function()
        if window.mailId == nil then
          return
        end
        local function DialogHandler(wnd)
          wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "pay_tax"))
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "pay_tax")
          }
          wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
          if tonumber(taxType) == HOUSING_TAX_SEAL then
            local itemData = {
              itemInfo = X2House:GetTaxItem(),
              stack = {
                X2House:CountTaxItemInBag(),
                X2House:CountTaxItemForTax(tostring(totalTax), tonumber(taxType))
              }
            }
            wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
          else
            local costData = {
              [W_MODULE.ATTRIBUTE.TYPE] = "cost",
              [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_CONTRIBUTION_POINT,
              [W_MODULE.ATTRIBUTE.VALUE] = X2House:CountTaxItemForTax(tostring(totalTax), tonumber(taxType))
            }
            wnd:RegisterStack(W_MODULE:Create("taxString", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, costData))
          end
          function wnd:OkProc()
            X2Mail:PayCurrentMailChargeMoney()
            bottomSection.buttonSet:UpdateButton("centerButton", {enable = false})
          end
        end
        X2DialogManager:RequestDialog(DialogHandler, window:GetId())
      end
    })
  end
  function window:SetReturnFuncOnLeftButton()
    bottomSection.buttonSet:UpdateButton("leftButton", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "return_mail"),
      clickFunc = function()
        if window.mailId == nil then
          return
        end
        local function DialogHandler(wnd, infoTable)
          function wnd:OkProc()
            X2Mail:ReturnMailById(window.mailId)
            window:Show(false)
          end
          wnd:SetTitle(GetUIText(MAIL_TEXT, "return_title"))
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "return_content")
          }
          wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        end
        X2DialogManager:RequestDialog(DialogHandler, window:GetId())
      end
    })
  end
  function window:SetComebackFuncOnLeftButton()
    bottomSection.buttonSet:UpdateButton("leftButton", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "accept"),
      clickFunc = function()
        X2Mail:ComebackRequestAccept()
        window:Show(false)
      end
    })
  end
  local function GetVisibleReportButton(mailId, isReceivedMail)
    if not isReceivedMail then
      return false
    end
    if mailId == nil then
      return false
    end
    if not featureSet.reportSpamMail then
      return false
    end
    if not X2Mail:IsUserMail(mailId) then
      return false
    end
    return true
  end
  local function GetEnableReportButton(mailId, isReceivedMail)
    if not isReceivedMail then
      return false
    end
    if not featureSet.reportSpamMail then
      return false
    end
    if mailId == nil then
      return false
    end
    if not X2Mail:IsUserMail(mailId) then
      return false
    end
    if X2Player:IsForeigner() then
      return false
    end
    if featureSet.reportBadUser then
      return true
    end
    return X2Mail:IsReportedSpamMail(mailId)
  end
  local function GeVisibleLeftButton(mailId, isReceivedMail)
    if X2Mail:IsHeroDropoutComebackRequestMail(mailId) then
      leftButtonType = LEFT_BUTTON_TYPE.COMEBACK
    else
      leftButtonType = LEFT_BUTTON_TYPE.RETURN
    end
    if X2Mail:IsBillingMail(mailId) or X2Mail:IsTaxRateChangedMail(mailId) or X2Mail:IsTaxInKindReceiptMail(mailId) then
      return false
    end
    return true
  end
  local function GetEnableLeftButton(mailId, isReceivedMail, sender)
    if leftButtonType == LEFT_BUTTON_TYPE.RETURN then
      if not isReceivedMail then
        return false
      end
      if not X2Mail:IsUserMail(mailId) then
        return false
      end
      return sender ~= X2Unit:UnitName("player")
    else
      if X2Player:IsForeigner() then
        return false
      end
      if not X2Mail:IsHeroDropoutComebackRequestMail(mailId) then
        return false
      end
      local enable, _, _ = X2Faction:GetHeroDropoutComebackRequestInfo()
      if not enable then
        return false
      end
      return true
    end
  end
  local function GeVisibleCenterButton(mailId)
    if X2Mail:IsBillingMail(mailId) then
      centerButtonType = CENTER_BUTTON_TYPE.PAY_TAX
    else
      centerButtonType = CENTER_BUTTON_TYPE.DELETE
    end
    return true
  end
  local function GetEnableCenterButton(mailId)
    if centerButtonType == CENTER_BUTTON_TYPE.DELETE then
      if X2Mail:GetCurrentMailMoneyStr() ~= "0" or X2Mail:GetCurrentMailAAPointStr() ~= "0" or X2Mail:GetCurrentMailHonorPointStr() ~= "0" or X2Mail:GetCurrentMailAttachedItemCount() ~= 0 then
        return false
      end
      if X2Mail:IsBillingMail(mailId) then
        return false
      end
      return true
    else
      if X2Player:IsForeigner() then
        return false
      end
      if X2Mail:IsBillingMail(mailId) then
        return true
      end
      return false
    end
  end
  local GeVisibleRightButton = function(mailId)
    if X2Mail:IsBillingMail(mailId) or X2Mail:IsTaxRateChangedMail(mailId) or X2Mail:IsTaxInKindReceiptMail(mailId) or X2Mail:IsHeroDropoutComebackRequestMail(mailId) then
      return false
    end
    return true
  end
  local GetEnableRightButton = function(mailId, isReceivedMail, sender)
    if not isReceivedMail then
      return false
    end
    if not X2Mail:IsUserMail(mailId) then
      return false
    end
    return sender ~= X2Unit:UnitName("player")
  end
  function window:UpdateCenterButton()
    bottomSection.buttonSet:UpdateButton("centerButton", {
      visible = GeVisibleCenterButton(self.mailId, self.isReceivedMail),
      enable = GetEnableCenterButton(self.mailId, self.isReceivedMail)
    })
    if centerButtonType == CENTER_BUTTON_TYPE.DELETE then
      self:SetDeleteFundOnCenterButton()
    else
      self:SetPayTaxFuncOnCenterButton()
    end
    local centerButton = bottomSection.buttonSet:GetButton("centerButton")
    centerButton:RemoveAllAnchors()
    if leftButtonType == LEFT_BUTTON_TYPE.COMEBACK then
      centerButton:AddAnchor("BOTTOM", bottomSection.buttonSet, centerButton:GetWidth() / 2, 0)
    else
      centerButton:AddAnchor("BOTTOM", bottomSection.buttonSet, 0, 0)
    end
    local leftButton = bottomSection.buttonSet:GetButton("leftButton")
    leftButton:RemoveAllAnchors()
    leftButton:AddAnchor("RIGHT", centerButton, "LEFT", 0, 0)
  end
  function window:UpdateBottomButtons(receiveNow)
    if featureSet.reportSpamMail then
      bottomSection.buttonSet:UpdateButton("reportButton", {
        visible = GetVisibleReportButton(self.mailId, self.isReceivedMail),
        enable = GetEnableReportButton(self.mailId, self.isReceivedMail)
      })
    end
    bottomSection.buttonSet:UpdateButton("leftButton", {
      visible = GeVisibleLeftButton(self.mailId, self.isReceivedMail),
      enable = GetEnableLeftButton(self.mailId, self.isReceivedMail, self.sender)
    })
    if leftButtonType == LEFT_BUTTON_TYPE.RETURN then
      self:SetReturnFuncOnLeftButton()
    else
      self:SetComebackFuncOnLeftButton()
    end
    self:UpdateCenterButton()
    bottomSection.buttonSet:UpdateButton("rightButton", {
      visible = GeVisibleRightButton(self.mailId, self.isReceivedMail),
      enable = GetEnableRightButton(self.mailId, self.isReceivedMail, self.cender)
    })
  end
  function window:SelectInformation(mailType, convertedBody)
    if mailType == MAIL_BILLING then
      taxType = convertedBody.tax_type
      totalTax = convertedBody.total_tax
    else
      taxType = nil
      totalTax = nil
    end
  end
  return window
end
