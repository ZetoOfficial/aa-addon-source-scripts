function CreateReceivedMailList(mailWindow, tab, tabWindow, tabIndex)
  local countLabel = F_TEXT.CreateCountingText("countLabel", tabWindow, GetUIText(MAIL_TEXT, "unread_mail_count"))
  countLabel:AddAnchor("RIGHT", mailWindow.guide, "LEFT", -5, 0)
  local listCtrl = W_MODULE:Create("listCtrl", tabWindow, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = PAGE_PER_MAIL_MAX_COUNT,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.USE_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.USE_ALL_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.USE_DOUBLE_CLICK] = true,
    [W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC] = function()
      local data = tabWindow.listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
      if data == nil or #data == 0 then
        mailWindow:SetEnableButtons(false, nil, false)
        return
      end
      local anyHasItem = false
      local anyNotHasItem = false
      for i, v in ipairs(data) do
        if v.has_item then
          if not anyHasItem then
            anyHasItem = true
          end
        else
          anyNotHasItem = anyNotHasItem or true
        end
      end
      mailWindow:SetEnableButtons(anyNotHasItem, nil, anyHasItem)
    end,
    [W_MODULE.ATTRIBUTE.PAGE_CHANGED_PROC] = function(pageIndex, countPerPage)
      tabWindow:FillMailList()
    end,
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      if not doubleClick then
        return
      end
      local data = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        return
      end
      GetReadMailWindow():SetIsReceivedMail(true)
      X2Mail:ReadReceivedMailById(data.mail_id)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 240,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.mail.title,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local xOffset = row:GetCheckboxWidth()
          local CreateAttachItemIcon = function(id, widget)
            local icon = widget:CreateChildWidget("emptywidget", id, 0, true)
            local texture = icon:CreateDrawable(TEXTURE_PATH.MONEY_WINDOW, "pouch", "background")
            texture:AddAnchor("CENTER", icon, 0, 0)
            icon:SetExtent(texture:GetExtent())
            local OnEnter = function(self)
              SetTooltip(locale.mail.haveAttachItem, self)
            end
            icon:SetHandler("OnEnter", OnEnter)
            return icon
          end
          local attachItemIcon = CreateAttachItemIcon("attachItemIcon", subItem)
          attachItemIcon:Show(false)
          attachItemIcon:AddAnchor("LEFT", subItem, xOffset, 0)
          subItem.attachItemIcon = attachItemIcon
          local mailTypeIcon = CreateMailTypeIconWidget("mailTypeIcon", subItem)
          mailTypeIcon:Show(false)
          subItem.mailTypeIcon = mailTypeIcon
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetEllipsis(true)
          subItem.checkboxOffset = xOffset
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local inset = subItem.checkboxOffset
            if data.has_item then
              subItem.attachItemIcon:Show(true)
              inset = inset + subItem.attachItemIcon:GetWidth() + 3
            else
              subItem.attachItemIcon:Show(false)
            end
            subItem.mailTypeIcon:SetType(data.mail_type)
            if subItem.mailTypeIcon:IsVisible() then
              if subItem.attachItemIcon:IsVisible() then
                subItem.mailTypeIcon:AddAnchor("LEFT", subItem.attachItemIcon, "RIGHT", 2, 0)
              else
                subItem.mailTypeIcon:AddAnchor("LEFT", subItem, subItem.checkboxOffset, 0)
              end
              inset = inset + subItem.mailTypeIcon:GetWidth() + 2
            end
            ChangeColorInMailTitle(subItem, subItem.mailTypeIcon, data.is_read, data.is_error, data.mail_type)
            subItem:SetInset(inset, 0, 10, 0)
            subItem:SetText(data.title or "")
            subItem:Show(true)
          else
            subItem:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 150,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.mail.sender,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetEllipsis(true)
          local offset = 10
          subItem:SetInset(offset, 0, offset, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, offset * 2)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            ChangeColorInMailTitle(subItem, nil, data.is_read, data.is_error, data.mail_type)
            subItem:SetText(data.sender or "")
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  tab:RegisterStack(tabIndex, listCtrl)
  local GetMailTitle = function(mailInfo)
    if mailInfo.mail_type == MAIL_BILLING or mailInfo.mail_type == MAIL_BALANCE_RECEIPT or mailInfo.mail_type == MAIL_TAXRATE_CHANGED or mailInfo.mail_type == MAIL_RESIDENT_BALANCE then
      local text = string.format("title(\"%s\")", mailInfo.zone_group_name)
      return GetMailText(mailInfo.sender, text)
    elseif mailInfo.mail_type == MAIL_TAX_IN_KIND_RECEIPT then
      local text = string.format("title(\"%s\", %s)", mailInfo.zone_group_name, tostring(mailInfo.is_nation))
      return GetMailText(mailInfo.sender, text)
    elseif mailInfo.mail_type == MAIL_HOUSING_SALE then
      local saleInfo = GetMailText(mailInfo.sender, mailInfo.title)
      return saleInfo.title
    else
      return GetMailText(mailInfo.sender, mailInfo.title)
    end
  end
  local GetMailSender = function(mailInfo)
    local senderName = ""
    if mailInfo.sender == "" then
      UIParent:Log(string.format("[FillMailPageList] no sender name. id(%s), type(%d)", mailInfo.mail_id, mailInfo.mail_type))
      senderName = locale.mail.deletedCharacter
    elseif mailInfo.mail_type == MAIL_BILLING then
      local text = string.format("sender(\"%s\")", mailInfo.zone_group_name)
      senderName = GetMailText(mailInfo.sender, text)
    elseif mailInfo.mail_type == MAIL_HOUSING_SALE then
      local saleInfo = GetMailText(mailInfo.sender, mailInfo.title)
      senderName = saleInfo.sender
    elseif mailInfo.mail_type == MAIL_BATTLE_FIELD_REWARD then
      local findPos = string.find(mailInfo.title, "title")
      if findPos == nil then
        senderName = GetMailText(mailInfo.sender, "sender")
      else
        local titleTemp = mailInfo.title
        local l = string.find(titleTemp, "%(")
        if l == nil then
          senderName = GetMailText(mailInfo.sender, "sender")
        else
          local optionText = string.format("sender%s", string.sub(titleTemp, l, string.len(titleTemp)))
          senderName = GetMailText(mailInfo.sender, optionText)
        end
      end
    else
      senderName = GetMailText(mailInfo.sender, "sender")
    end
    if senderName == "__QUEST__" then
      local questMailSender = X2Mail:GetQuestMailSender(mailInfo.extra)
      if questMailSender ~= nil then
        senderName = questMailSender
      end
    end
    return senderName
  end
  function tabWindow:FillMailList(mailListKind)
    local mailCount = X2Mail:GetReceivedMailCount()
    countLabel:UpdateCount(X2Mail:GetCountUnreadMail(), mailCount)
    if mailCount == 0 then
      listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
      mailWindow:SetEnableButtons(false, false, false)
      return mailListKind
    end
    mailListKind = MAIL_LIST_END
    local prevDatas
    if mailListKind == MAIL_LIST_END or mailListKind == MAIL_LIST_INVALID or mailListKind == nil then
      prevDatas = listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.ALL_DATA)
    end
    local datas = {}
    local pageCurrentIndex = listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CURRENT_PAGE)
    local checkedDatas = {}
    local anyHasItem = false
    local anyChecked = false
    for i = 1, PAGE_PER_MAIL_MAX_COUNT do
      local mailIndex = GetMailIdx(pageCurrentIndex, PAGE_PER_MAIL_MAX_COUNT, i)
      if mailCount < mailIndex then
        break
      end
      if mailIndex <= 0 then
        break
      end
      local mailInfo = X2Mail:GetReceivedMailTitleInfo(mailIndex)
      if mailInfo ~= nil then
        local checked = false
        local enable = true
        if prevDatas ~= nil and #prevDatas > 0 then
          for j = 1, #prevDatas do
            if mailInfo.mail_id == prevDatas[j][LISTCTRL_DATA_FORMAT.DATA].mail_id then
              local prevCheckData = prevDatas[j][LISTCTRL_DATA_FORMAT.CHECK_DATA]
              if prevCheckData ~= nil then
                checked = prevCheckData[W_MODULE.ATTRIBUTE.CHECKED]
                enable = prevCheckData[W_MODULE.ATTRIBUTE.ENABLE]
              end
            end
          end
        end
        if not IsCanCheckMail(mailInfo.mail_type, mailInfo.failToLoadItems) then
          checked = false
          enable = false
          mailInfo.hasItem = false
        end
        if checked then
          if anyChecked == false then
            anyChecked = true
          end
          if anyHasItem == false and mailInfo.hasItem then
            anyHasItem = true
          end
        end
        local data = {
          title = GetMailTitle(mailInfo),
          is_read = mailInfo.is_read,
          has_item = mailInfo.hasItem,
          checked = checked,
          mail_type = mailInfo.mail_type,
          error = mailInfo.failToLoadItems,
          sender = GetMailSender(mailInfo),
          mail_id = mailInfo.mail_id
        }
        if X2Friend:IsBlockedUser(data.sender) then
          data.title = "***"
        end
        table.insert(datas, data)
        table.insert(checkedDatas, {
          [W_MODULE.ATTRIBUTE.CHECKED] = checked,
          [W_MODULE.ATTRIBUTE.ENABLE] = enable
        })
      else
        mailListKind = MAIL_LIST_CONTINUE
        local mailLastIndex = GetMailIdx(pageCurrentIndex, PAGE_PER_MAIL_MAX_COUNT, PAGE_PER_MAIL_MAX_COUNT)
        if mailCount < mailLastIndex then
          mailLastIndex = mailCount
        end
        X2Mail:RequestMailList(MLK_INBOX, mailIndex, mailLastIndex - mailIndex + 1)
        mailWindow:ShowReadWindow(false)
        break
      end
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas,
      [W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] = mailCount,
      [W_MODULE.ATTRIBUTE.CURRENT_PAGE] = pageCurrentIndex,
      [W_MODULE.ATTRIBUTE.CHECK_DATA] = checkedDatas
    })
    mailWindow:SetEnableButtons(anyChecked, nil, anyHasItem)
    if mailListKind == MAIL_LIST_END then
      X2Mail:CompleteMailList()
    end
    return mailListKind
  end
  function tabWindow:GetMailCount()
    return X2Mail:GetReceivedMailCount()
  end
  function tabWindow:GetSelectedMailIds()
    local datas = listCtrl:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
    if datas == nil or #datas == 0 then
      return
    end
    local mailIds = {}
    for i, v in ipairs(datas) do
      table.insert(mailIds, v.mail_id)
    end
    return mailIds
  end
  function tabWindow:AllMailInfos()
    local mailCount = self:GetMailCount()
    local mailIds = {}
    local unreadMailCount = 0
    local allUnread = false
    local hasItem = false
    local hasItemMailCount = 0
    local allHasItem = false
    for i = 1, mailCount do
      local mailInfo = X2Mail:GetReceivedMailTitleInfo(i)
      if mailInfo == nil then
        break
      end
      if mailInfo.is_read then
        if not mailInfo.hasItem then
          table.insert(mailIds, mailInfo.mail_id)
        else
          hasItem = true
          hasItemMailCount = hasItemMailCount + 1
        end
      else
        unreadMailCount = unreadMailCount + 1
      end
    end
    if unreadMailCount == mailCount then
      allUnread = true
    end
    if hasItemMailCount == mailCount - unreadMailCount then
      allHasItem = true
    end
    return mailIds, allUnread, allHasItem, hasItem
  end
end
