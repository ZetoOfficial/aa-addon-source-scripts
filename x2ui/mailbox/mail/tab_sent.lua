function CreateSentMailList(mailWindow, tab, tabWindow, tabIndex)
  local ChangeColor = function(textTarget, isRead)
    local colorKey = isRead and "gray" or "default"
    textTarget.style:SetColorByKey(colorKey)
  end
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
        mailWindow:SetEnableButtons(false)
        return
      end
      mailWindow:SetEnableButtons(true, nil, true)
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
      GetReadMailWindow():SetIsReceivedMail(false)
      X2Mail:ReadPostedMailById(data.mail_id)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 240,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.mail.title,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local xOffset = row:GetCheckboxWidth()
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetEllipsis(true)
          local offset = 10
          subItem:SetInset(xOffset, 0, offset, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, xOffset + offset)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            ChangeColor(subItem, data.is_read)
            subItem:SetText(data.title or "")
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 150,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.mail.receiver,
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
            ChangeColor(subItem, data.is_read)
            subItem:SetText(data.receiver or "")
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  tab:RegisterStack(tabIndex, listCtrl)
  function tabWindow:FillMailList(mailListKind)
    local mailCount = X2Mail:GetPostedMailCount()
    if mailCount == 0 then
      listCtrl:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
      mailWindow:SetEnableButtons(false, false)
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
    local anyChecked = false
    for i = 1, PAGE_PER_MAIL_MAX_COUNT do
      local mailIndex = GetMailIdx(pageCurrentIndex, PAGE_PER_MAIL_MAX_COUNT, i)
      if mailCount < mailIndex then
        break
      end
      if mailIndex <= 0 then
        break
      end
      local mailInfo = X2Mail:GetPostedMailTitleInfo(mailIndex)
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
        if anyChecked == false and checked then
          anyChecked = true
        end
        local receiver = mailInfo.receiver
        if receiver == "" then
          receiver = locale.mail.deletedCharacter
        end
        local data = {
          title = GetMailText(mailInfo.sender, mailInfo.title),
          is_read = mailInfo.is_read,
          has_item = mailInfo.hasItem,
          checked = checked,
          mail_type = mailInfo.mail_type,
          error = mailInfo.failToLoadItems,
          receiver = receiver,
          mail_id = mailInfo.mail_id
        }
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
        X2Mail:RequestMailList(MLK_OUTBOX, mailIndex, mailLastIndex - mailIndex + 1)
        mailWindow:ShowReadWindow(false)
        break
      end
    end
    mailWindow:SetEnableButtons(anyChecked, true)
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas,
      [W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] = mailCount,
      [W_MODULE.ATTRIBUTE.CURRENT_PAGE] = pageCurrentIndex,
      [W_MODULE.ATTRIBUTE.CHECK_DATA] = checkedDatas
    })
    if mailListKind == MAIL_LIST_END then
      X2Mail:CompleteMailList()
    end
    return mailListKind
  end
  function tabWindow:GetMailCount()
    return X2Mail:GetPostedMailCount()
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
    for i = 1, mailCount do
      local mailInfo = X2Mail:GetPostedMailTitleInfo(i)
      table.insert(mailIds, mailInfo.mail_id)
    end
    return mailIds
  end
end
