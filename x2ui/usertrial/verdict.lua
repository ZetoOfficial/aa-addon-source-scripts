local verdictWnd
local function CreateVerdictWindow(id, parent)
  local wnd = CreateWindow(id, parent)
  wnd:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350), 250)
  wnd:AddAnchor("CENTER", parent, 0, 0)
  wnd:EnableHidingIsRemove(true)
  wnd:SetCloseOnEscape(false)
  wnd:SetTitle(locale.trial.verdictTitle)
  wnd.titleBar:HideCloseButton()
  local scrollList
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false,
    clickFunc = function()
      if scrollList == nil then
        return
      end
      local data = scrollList:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        return
      end
      X2Trial:ChooseVerdict(data.type)
      wnd:Show(false)
    end
  })
  local titleBox = W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.TITLE_BOX, {
    title = locale.trial.verdictGuilyTitle
  })
  scrollList = titleBox:AddModule("scrollList", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 6,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = false,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      buttonSet:UpdateButton("ok", {enable = true})
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = titleBox:GetContentWidth() - 25,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            if data.type == SENTENCE_NOT_GUILTY then
              subItem:SetText(locale.trial.verdictNotGuilty)
            else
              subItem:SetText(locale.trial.verdictGuilty(data.value))
            end
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  wnd:RegisterStack(titleBox)
  local verdictTime = X2Trial:GetTrialVerdictRemainTime() * 1000
  wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = verdictTime
  }))
  wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, {
    type = "warning",
    [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.verdictWarning
  }))
  wnd:RegisterStack(buttonSet)
  wnd:ApplyAutoHeightByStack()
  function wnd:SetVerdictAmount(p1, p2, p3, p4, p5)
    if scrollList then
      scrollList:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = {
          {type = SENTENCE_NOT_GUILTY, value = 0},
          {type = SENTENCE_GUILTY_1, value = p1},
          {type = SENTENCE_GUILTY_2, value = p2},
          {type = SENTENCE_GUILTY_3, value = p3},
          {type = SENTENCE_GUILTY_4, value = p4},
          {type = SENTENCE_GUILTY_5, value = p5}
        }
      })
    end
  end
  local function OnHide()
    verdictWnd = nil
  end
  wnd:SetHandler("OnHide", OnHide)
  local events = {
    RULING_STATUS = function()
      wnd:Show(false)
    end,
    RULING_CLOSED = function()
      wnd:Show(false)
    end,
    TRIAL_CLOSED = function()
      wnd:Show(false)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  return wnd
end
local function ShowVerdictWindow(p1, p2, p3, p4, p5)
  if verdictWnd == nil then
    verdictWnd = CreateVerdictWindow("verdictWnd", "UIParent")
  end
  verdictWnd:SetVerdictAmount(p1, p2, p3, p4, p5)
  verdictWnd:Show(true)
end
UIParent:SetEventHandler("SHOW_VERDICTS", ShowVerdictWindow)
