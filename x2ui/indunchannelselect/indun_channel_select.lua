local channelSelectWnd
local CreateIndunChannelSelect = function(id, parent)
  local window = CreateWindow(id, parent)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430), 430)
  window:AddAnchor("CENTER", parent, 0, 0)
  window:SetTitle(GetCommonText("indun_channel_select"))
  local scrollList
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false,
    clickFunc = function()
      local data = scrollList:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        return
      end
      X2:EnterSystemDungeon(data.instance_id)
      window:Show(false)
    end
  })
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      X2:SystemDungeonStateClear()
      window:Show(false)
    end
  })
  local layoutSet = GetLayoutIndunChannelSelect()
  local titleBox = W_MODULE:Create("titleBox", window, W_MODULE.TYPES.TITLE_BOX, nil, {
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      MARGIN.WINDOW_SIDE,
      5,
      10,
      10
    }
  })
  scrollList = titleBox:AddModule("scrollList", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 10,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      buttonSet:UpdateButton("ok", {enable = true})
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = titleBox:GetContentWidth() - 25,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local badge = W_ICON.CreateTextBadge("badge", subItem, {
            info = {
              low = {
                text = GetUIText(SERVER_TEXT, "popLow"),
                colorKey = "blue"
              },
              normal = {
                text = GetUIText(COMMON_TEXT, "normal"),
                colorKey = "green"
              },
              crowded = {
                text = GetUIText(SERVER_TEXT, "popMiddle"),
                colorKey = "yellow"
              },
              disable = {
                text = GetUIText(COMMON_TEXT, "unable_to_admittance"),
                colorKey = "red"
              }
            },
            fontSize = layoutSet.badgeFontSize
          })
          badge:AddAnchor("RIGHT", subItem, 0, 0)
          subItem.badge = badge
          local offset = 10
          local partyIcon = subItem:CreateDrawable(TEXTURE_PATH.INDUN_CHANNEL_SELECT, "party_state", "background")
          partyIcon:SetVisible(false)
          partyIcon:AddAnchor("RIGHT", badge, "LEFT", -offset, 0)
          subItem.partyIcon = partyIcon
          local name = subItem:CreateChildWidget("label", "name", 0, true)
          name:SetExtent(subItem:GetWidth() - badge:GetWidth() - partyIcon:GetWidth() - offset * 2, subItem:GetHeight())
          name:AddAnchor("LEFT", subItem, 0, 0)
          name.style:SetEllipsis(true)
          name.style:SetAlign(ALIGN_LEFT)
          name.style:SetColorByKey("default")
          local OnEnter = function(self)
            local curText = self:GetText()
            if self:GetWidth() > self.style:GetTextWidth(curText) then
              return
            end
            SetTooltip(curText, self)
          end
          name:SetHandler("OnEnter", OnEnter)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.name:SetText(data.channel_name)
            if data.current ~= nil or data.restrict ~= nil then
              subItem.badge:Show(true)
              local value = data.current / data.restrict
              if value <= 4599075939470750515 then
                subItem.badge:Set("low")
              elseif value <= 4603579539098121011 then
                subItem.badge:Set("normal")
              elseif value <= 4607092346807469998 then
                subItem.badge:Set("crowded")
              else
                subItem.badge:Set("disable")
              end
            else
              subItem.badge:Show(false)
            end
            subItem.partyIcon:SetVisible(data.members ~= nil)
          else
            subItem.name:SetText("")
            subItem.badge:Show(false)
          end
        end
      }
    }
  })
  window:RegisterStack(titleBox)
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  function window:OnClose()
    X2:SystemDungeonStateClear()
  end
  function window:FillData()
    buttonSet:UpdateButton("ok", {enable = false})
    local infos = X2:GetSystemDungeonStateInfo()
    if infos == nil then
      return
    end
    scrollList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      data = infos
    })
    local indunName = X2:GetSystemDungeonName()
    titleBox:SetData({
      title = indunName or ""
    })
  end
  local events = {
    INTERACTION_END = function()
      window:Show(false)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
local function ShowIndunChannelSelectWnd()
  if channelSelectWnd == nil then
    channelSelectWnd = CreateIndunChannelSelect("channelSelectWnd", "UIParent")
  end
  channelSelectWnd:Show(true)
  channelSelectWnd:FillData()
end
UIParent:SetEventHandler("SYS_INDUN_STAT_UPDATED", ShowIndunChannelSelectWnd)
