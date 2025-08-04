function SetViewOfWaitFriendTabWindow(window)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local receiveWnd, requestWnd
  local function RunWaitPage(action)
    if action ~= true then
      return
    end
    if receiveWnd then
      receiveWnd:WaitPage(true)
    end
    if requestWnd then
      requestWnd:WaitPage(true)
    end
  end
  local CreateListBaseFrame = function(id, parent, titleName)
    local baseFrame = parent:CreateChildWidget("emptywidget", id, 0, true)
    baseFrame:SetExtent(430, 496)
    local baseModule = W_MODULE:Create("baseModule", baseFrame, W_MODULE.TYPES.TITLE_BOX, {title = titleName}, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
      [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = baseFrame:GetWidth()
    })
    baseModule:AddAnchor("TOP", baseFrame, 0, 0)
    baseModule:SetHeight(baseFrame:GetHeight())
    local memberCntLabel = baseFrame:CreateChildWidget("label", "memberCntLabel", 0, false)
    memberCntLabel:SetHeight(FONT_SIZE.MIDDLE)
    memberCntLabel:SetAutoResize(true)
    memberCntLabel.style:SetColorByKey("default")
    memberCntLabel.style:SetFontSize(FONT_SIZE.MIDDLE)
    memberCntLabel:AddAnchor("TOPRIGHT", baseModule, -18, 9)
    memberCntLabel:SetText("")
    baseFrame.memberCntLabel = memberCntLabel
    local pageCtrl = W_CTRL.CreatePageControl("pageControl", baseFrame)
    pageCtrl:Show(true)
    pageCtrl:AddAnchor("TOP", baseFrame, "BOTTOM", 0, 6)
    baseFrame.pageCtrl = pageCtrl
    local modalLoadingWindow = CreateLoadingTextureSet(baseFrame)
    modalLoadingWindow:AddAnchor("TOPLEFT", baseModule, 0, 0)
    modalLoadingWindow:AddAnchor("BOTTOMRIGHT", baseModule, 0, 0)
    baseFrame:WaitPage(false)
    return baseFrame
  end
  local function AddModuleReceiveListCtrl(parent)
    local friendlistCtrl = parent:AddModule("friendlistCtrl", W_MODULE.TYPES.LISTCTRL, {
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = nil
    }, {
      [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
      [W_MODULE.ATTRIBUTE.SHOW_SCROLL] = false,
      [W_MODULE.ATTRIBUTE.ROW_COUNT] = 10,
      [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 44,
      [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 140,
          [W_MODULE.ATTRIBUTE.TEXT] = "",
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            subItem.style:SetAlign(ALIGN_LEFT)
            subItem.style:SetEllipsis(true)
            subItem.style:SetColorByKey("default")
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data then
              subItem:SetText(data.name)
            else
              subItem:SetText(GetCommonText("invalid_sextant"))
            end
          end
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 170,
          [W_MODULE.ATTRIBUTE.TEXT] = "",
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            subItem.style:SetEllipsis(true)
            subItem.style:SetColorByKey("default")
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data then
              subItem:SetText(tostring(data.faction))
            else
              subItem:SetText(GetCommonText("invalid_sextant"))
            end
          end
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 80,
          [W_MODULE.ATTRIBUTE.TEXT] = "",
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            local rejectBtn = subItem:CreateChildWidget("button", "rejectBtn", 0, true)
            rejectBtn:SetStyle("reject_x")
            rejectBtn:AddAnchor("RIGHT", subItem, 0, 0)
            local acceptBtn = subItem:CreateChildWidget("button", "acceptBtn", 0, true)
            acceptBtn:SetStyle("accept_v")
            acceptBtn:AddAnchor("RIGHT", rejectBtn, "LEFT", -4, 0)
            local function rejectBtnFunc()
              RunWaitPage(X2Friend:RejectFriend(subItem.charId))
            end
            ButtonOnClickHandler(rejectBtn, rejectBtnFunc)
            local function acceptBtnFunc()
              RunWaitPage(X2Friend:AcceptFriend(subItem.charId))
            end
            ButtonOnClickHandler(acceptBtn, acceptBtnFunc)
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            subItem.charId = nil
            if data then
              subItem.charId = data.id
              subItem.acceptBtn:Enable(true)
              subItem.rejectBtn:Enable(true)
            else
              subItem.acceptBtn:Enable(false)
              subItem.rejectBtn:Enable(false)
            end
          end
        }
      }
    })
  end
  receiveWnd = CreateListBaseFrame("receiveWnd", window, GetCommonText("receive_friend_title"))
  receiveWnd:AddAnchor("TOPLEFT", window, 0, 20)
  AddModuleReceiveListCtrl(receiveWnd.baseModule)
  local function AddModuleRequestListCtrl(parent)
    local friendlistCtrl = parent:AddModule("friendlistCtrl", W_MODULE.TYPES.LISTCTRL, {
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = nil
    }, {
      [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
      [W_MODULE.ATTRIBUTE.SHOW_SCROLL] = false,
      [W_MODULE.ATTRIBUTE.ROW_COUNT] = 10,
      [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 44,
      [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 140,
          [W_MODULE.ATTRIBUTE.TEXT] = "",
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            subItem.style:SetAlign(ALIGN_LEFT)
            subItem.style:SetEllipsis(true)
            subItem.style:SetColorByKey("default")
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data then
              subItem:SetText(data.name)
            else
              subItem:SetText(GetCommonText("invalid_sextant"))
            end
          end
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 213,
          [W_MODULE.ATTRIBUTE.TEXT] = "",
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            subItem.style:SetEllipsis(true)
            subItem.style:SetColorByKey("default")
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            if data then
              subItem:SetText(tostring(data.faction))
            else
              subItem:SetText(GetCommonText("invalid_sextant"))
            end
          end
        },
        {
          [W_MODULE.ATTRIBUTE.WIDTH] = 37,
          [W_MODULE.ATTRIBUTE.TEXT] = "",
          [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
          [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
            local cancelBtn = subItem:CreateChildWidget("button", "cancelBtn", 0, true)
            cancelBtn:SetStyle("reject_x")
            cancelBtn:AddAnchor("RIGHT", subItem, 0, 0)
            local function cancelBtnFunc()
              RunWaitPage(X2Friend:CancelFriend(subItem.charId))
            end
            ButtonOnClickHandler(cancelBtn, cancelBtnFunc)
          end,
          [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
            subItem.charId = nil
            if data then
              subItem.charId = data.id
              subItem.cancelBtn:Enable(true)
            else
              subItem.cancelBtn:Enable(false)
            end
          end
        }
      }
    })
  end
  requestWnd = CreateListBaseFrame("requestWnd", window, GetCommonText("request_friend_title"))
  requestWnd:AddAnchor("TOPRIGHT", window, 0, 20)
  AddModuleRequestListCtrl(requestWnd.baseModule)
  local namePolicyInfo = X2Util:GetNamePolicyInfo(NRT_CHARACTER)
  local inputName = W_CTRL.CreateEdit("inputName", window)
  inputName:SetWidth(400)
  inputName:AddAnchor("BOTTOMLEFT", window, 0, 0)
  inputName:SetMaxTextLength(namePolicyInfo.max)
  inputName:CreateGuideText(locale.common.input_name_guide, ALIGN_LEFT, EDITBOX_GUIDE_INSET)
  local addFriendButton = window:CreateChildWidget("button", "addFriendButton", 0, true)
  addFriendButton:Enable(false)
  addFriendButton:SetText(locale.friend.addFriend)
  addFriendButton:AddAnchor("BOTTOMLEFT", inputName, "BOTTOMRIGHT", 3, 1)
  addFriendButton:SetStyle("text_default")
end
