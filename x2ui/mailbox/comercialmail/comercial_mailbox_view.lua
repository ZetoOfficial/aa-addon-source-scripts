function SetViewOfComercialMailFrame(id, parent)
  local window = CreateWindow(id, parent, "commercial_mail")
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430), 505)
  window:AddAnchor("LEFT", "UIParent", 25, 0)
  window:SetTitle(GetUIText(WINDOW_TITLE_TEXT, "commercial_mail"))
  window:SetSounds("mail")
  local ChangeColor = function(target, isRead)
    local color = isRead and "gray" or "default"
    target.style:SetColorByKey(color)
  end
  local RecvDateStrFromBody = function(recvDate)
    if recvDate == nil then
      return "unknown"
    end
    return baselibLocale:GetDefaultDateString(recvDate.year, recvDate.month, recvDate.day)
  end
  local listCtrl
  listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = PAGE_PER_MAIL_MAX_COUNT,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.USE_DOUBLE_CLICK] = true,
    [W_MODULE.ATTRIBUTE.PAGE_CHANGED_PROC] = function(pageIndex, countPerPage)
      window:FillMailList(pageIndex)
    end,
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      if not doubleClick then
        return
      end
      local data = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        return
      end
      X2GoodsMail:ReadReceivedMailById(data.mail_id)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 100,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "goods_category"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local mailTypeBadge = CreateCommercialMailTypeTextBadge(subItem)
          mailTypeBadge:AddAnchor("CENTER", subItem, 0, 0)
          subItem.mailTypeBadge = mailTypeBadge
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.mailTypeBadge:SetMailType(data.mail_type, data.is_gift)
            subItem.mailTypeBadge:Show(true)
          else
            subItem.mailTypeBadge:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 160,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "goods_title"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          local inset = 10
          subItem:SetInset(inset, 0, inset, 0)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, inset * 2)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            ChangeColor(subItem, data.is_read)
            subItem:SetText(data.title)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 130,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MAIL_TEXT, "goods_remain"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            ChangeColor(subItem, data.is_read)
            subItem:SetText(RecvDateStrFromBody(data.recv_date))
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  window:RegisterStack(listCtrl)
  window:ApplyAutoHeightByStack()
  local modalLoadingWindow = CreateLoadingTextureSet(window)
  modalLoadingWindow:AddAnchor("TOPLEFT", window, 0, MARGIN.WINDOW_TITLE)
  modalLoadingWindow:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  local guide = W_ICON.CreateGuideIconWidget(window)
  guide:AddAnchor("BOTTOMRIGHT", listCtrl, "TOPRIGHT", 0, 0)
  local OnEnter = function(self)
    SetTooltip(locale.comercialMail.guide, self)
  end
  guide:SetHandler("OnEnter", OnEnter)
  local countLabel = F_TEXT.CreateCountingText("countLabel", window, GetUIText(MAIL_TEXT, "unconfirmed_goods_mail"))
  countLabel:AddAnchor("RIGHT", guide, "LEFT", -5, 0)
  window.countLabel = countLabel
  local takeAllAttachmentsButton = window:CreateChildWidget("button", "takeAllAttachmentsButton", 0, true)
  takeAllAttachmentsButton:SetStyle("mail_take")
  takeAllAttachmentsButton:AddAnchor("BOTTOMRIGHT", listCtrl, 0, 0)
  takeAllAttachmentsButton:Enable(false)
  window.takeAllAttachmentsButton = takeAllAttachmentsButton
  local readWindow = CreateReadGoodsMailWindow("readWindow", window)
  readWindow:AddAnchor("TOPLEFT", window, "TOPRIGHT", 0, 0)
  window.readWindow = readWindow
  return window
end
