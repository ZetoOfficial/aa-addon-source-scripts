squadMiniView = nil
if X2Player:GetFeatureSet().squad then
  do
    local SQAUD_MINI_VIEW_TEXTURE_PATH = "ui/battlefield/team_hud.dds"
    local SQAUD_MINI_VIEW_IMG_INFO = {
      BTN_READY = {
        drawableType = "threePart",
        path = SQAUD_MINI_VIEW_TEXTURE_PATH,
        coordsKey = "text_btn",
        fontColor = {
          normal = F_COLOR.GetColor("team_hud_btn_text_df"),
          highlight = F_COLOR.GetColor("team_hud_btn_text_ov"),
          pushed = F_COLOR.GetColor("team_hud_btn_text_on"),
          disabled = F_COLOR.GetColor("team_hud_btn_text_dis")
        },
        fontInset = {
          left = 8,
          right = 8,
          top = 0,
          bottom = 0
        },
        autoResize = true
      }
    }
    local squadVisible = true
    local function CreateSquadFrameInHud()
      local frame = UIParent:CreateWidget("emptywidget", "squadMiniView", "UIParent")
      frame:Show(false)
      local closeBtn = frame:CreateChildWidget("button", "closeBtn", 0, true)
      closeBtn:Show(true)
      closeBtn:AddAnchor("TOPRIGHT", frame, 0, 0)
      closeBtn:SetStyle("squad_mini_view_close")
      local CloseBtnLeftClickFunc = function()
        local data = {byButton = true}
        ADDON:ShowContent(UIC_SQUAD_MINIVIEW, false, data)
      end
      ButtonOnClickHandler(closeBtn, CloseBtnLeftClickFunc)
      local openBtn = frame:CreateChildWidget("button", "openBtn", 0, true)
      openBtn:Show(false)
      openBtn:AddAnchor("TOPRIGHT", frame, 0, 0)
      openBtn:SetStyle("squad_mini_view_open")
      local OpenBtnLeftClickFunc = function()
        local data = {byButton = true}
        ADDON:ShowContent(UIC_SQUAD_MINIVIEW, true, data)
      end
      ButtonOnClickHandler(openBtn, OpenBtnLeftClickFunc)
      frame:SetExtent(closeBtn:GetExtent())
      local listFrame = frame:CreateChildWidget("window", "listFrame", 0, true)
      listFrame:Show(false)
      listFrame:AddAnchor("TOPRIGHT", frame, "BOTTOMRIGHT", 0, 0)
      local bg = listFrame:CreateDrawable(TEXTURE_PATH.HUD, "team_bg", "background")
      bg:SetTextureColor("team_alpha75")
      bg:AddAnchor("TOPLEFT", listFrame, 0, 0)
      bg:AddAnchor("BOTTOMRIGHT", listFrame, 0, 0)
      local toggleSquadViewBtn = listFrame:CreateChildWidget("button", "toggleSquadViewBtn", 0, false)
      toggleSquadViewBtn:AddAnchor("TOPLEFT", listFrame, 4, 3)
      toggleSquadViewBtn:SetStyle("open_battlefield")
      local LeftClickFuncToggleSquadViewBtn = function()
        ADDON:ToggleContent(UIC_SQUAD)
      end
      ButtonOnClickHandler(toggleSquadViewBtn, LeftClickFuncToggleSquadViewBtn)
      local OnEnter = function(self)
        SetTooltip(GetUIText(COMMON_TEXT, "squad_info_view"), self)
      end
      toggleSquadViewBtn:SetHandler("OnEnter", OnEnter)
      local inMatchingIcon = listFrame:CreateChildWidget("emptywidget", "inMatchingIcon", 0, false)
      inMatchingIcon:AddAnchor("TOPRIGHT", listFrame, -7, 8)
      local icon = inMatchingIcon:CreateDrawable(SQAUD_MINI_VIEW_TEXTURE_PATH, "sandglass", "background")
      icon:AddAnchor("CENTER", inMatchingIcon, 0, 0)
      inMatchingIcon:SetExtent(icon:GetExtent())
      local OnEnter = function(self)
        SetTooltip(GetUIText(COMMON_TEXT, "waiting"), self)
      end
      inMatchingIcon:SetHandler("OnEnter", OnEnter)
      local titleLabel = listFrame:CreateChildWidget("label", "titleLabel", 0, false)
      titleLabel:SetHeight(FONT_SIZE.LARGE)
      titleLabel.style:SetFontSize(FONT_SIZE.LARGE)
      titleLabel.style:SetEllipsis(true)
      titleLabel:AddAnchor("LEFT", toggleSquadViewBtn, "RIGHT", 5, 0)
      titleLabel:AddAnchor("RIGHT", inMatchingIcon, "LEFT", -5, 0)
      titleLabel.style:SetColorByKey("soft_yellow")
      local line = titleLabel:CreateDrawable(SQAUD_MINI_VIEW_TEXTURE_PATH, "line", "artwork")
      line:SetTextureColor("alpha_30")
      line:AddAnchor("TOPLEFT", toggleSquadViewBtn, "BOTTOMLEFT", 0, 1)
      line:AddAnchor("RIGHT", listFrame, 0, 0)
      local listCtrl = W_MODULE:Create("listCtrl", listFrame, W_MODULE.TYPES.LISTCTRL, nil, {
        [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = nil,
        [W_MODULE.ATTRIBUTE.ROW_COUNT] = 10,
        [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
        [W_MODULE.ATTRIBUTE.ROW_LINE_TYPE] = "type_2",
        [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 20,
        [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
          {
            [W_MODULE.ATTRIBUTE.WIDTH] = 230,
            [W_MODULE.ATTRIBUTE.TEXT] = "",
            [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
            [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
              local nameLabel = CreateCacheCharacterNameLabel("nameLabel", subItem)
              nameLabel.style:SetColorByKey("white")
              local leaderMark = W_ICON.CreateLeaderMark("leaderMark", subItem)
              leaderMark:AddAnchor("LEFT", subItem, 3, 0)
              leaderMark:SetMarkTexture("leader")
              subItem.leaderMark = leaderMark
              local readyIcon = subItem:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_v", "background")
              readyIcon:AddAnchor("RIGHT", subItem, 0, 0)
              readyIcon:SetTextureColor("green")
              subItem.readyIcon = readyIcon
              nameLabel:AddAnchor("LEFT", subItem, 0, 0)
              nameLabel:AddAnchor("RIGHT", subItem, 0, 0)
            end,
            [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
              if data then
                subItem.readyIcon:SetVisible(data.ready)
                local leftInset = 0
                if data.leader then
                  subItem.leaderMark:SetMarkTexture("leader")
                  leftInset = subItem.leaderMark:GetWidth() + 5
                else
                  subItem.leaderMark:SetMarkTexture("")
                end
                local rightInset = subItem.readyIcon:IsVisible() and subItem.readyIcon:GetWidth() + 5 or 0
                subItem.nameLabel:SetInset(leftInset, 0, -rightInset, 0)
                subItem.nameLabel:SetValue(data.nameCacheQueryId, data.name)
                F_TEXT.ApplyAutoEllipsisTooltipText(subItem.nameLabel, leftInset + rightInset)
                local fontColor = "team_hud_blue"
                if data.offline then
                  fontColor = "off_gray"
                else
                end
                subItem.nameLabel.style:SetColorByKey(fontColor)
                subItem:Show(true)
              else
                subItem.nameLabel:ClearValue()
                subItem:Show(false)
              end
            end
          }
        }
      })
      listCtrl:AddAnchor("TOP", listFrame, 0, toggleSquadViewBtn:GetHeight() + 5)
      local readyBtn = listFrame:CreateChildWidget("button", "readyBtn", 0, false)
      readyBtn:AddAnchor("TOPRIGHT", listCtrl, "BOTTOMRIGHT", 0, 5)
      readyBtn:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "squad_ready"))
      ApplyButtonSkin(readyBtn, SQAUD_MINI_VIEW_IMG_INFO.BTN_READY)
      local function ReadyBtnLeftClickFunc()
        if readyBtn.buttonType == SQUAD_EVENT_BUTTON_TYPE.APPLY then
          X2Squad:ApplySquadMatching()
        elseif readyBtn.buttonType == SQUAD_EVENT_BUTTON_TYPE.READY then
          X2Squad:ReadySquad()
        elseif readyBtn.buttonType == SQUAD_EVENT_BUTTON_TYPE.READY_CANCEL then
          X2Squad:ReadySquad()
        elseif readyBtn.buttonType == SQUAD_EVENT_BUTTON_TYPE.ENTER then
          X2Squad:EnterSquadMatching()
        end
      end
      ButtonOnClickHandler(readyBtn, ReadyBtnLeftClickFunc)
      local _, height = F_LAYOUT.GetExtentWidgets(toggleSquadViewBtn, readyBtn)
      listFrame:SetExtent(listCtrl:GetWidth() + 16, height + 13)
      local EnableSquad = function()
        return X2Player:GetFeatureSet().squad and X2Squad:HasMySquad()
      end
      local function UpdateMiniViewVisible()
        if not EnableSquad() then
          return
        end
        if X2Squad:HasMySquad() then
          ADDON:ShowContent(UIC_SQUAD_MINIVIEW, squadVisible)
        else
          ADDON:ShowContent(UIC_SQUAD_MINIVIEW, false)
        end
      end
      function frame:Update()
        listCtrl:SetData({
          [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
          [W_MODULE.ATTRIBUTE.DATA] = nil
        })
        if not EnableSquad() then
          return
        end
        local info = X2Squad:GetMySquadInfo()
        if info == nil then
          return
        end
        listCtrl:SetData({
          [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
          [W_MODULE.ATTRIBUTE.DATA] = info.memberInfo
        })
        titleLabel:SetText(info.fieldName)
        if info.isJoining then
          readyBtn.buttonType = SQUAD_EVENT_BUTTON_TYPE.ENTER
          readyBtn:SetText(GetCommonText("indun_entrance"))
        elseif info.isReady then
          readyBtn.buttonType = SQUAD_EVENT_BUTTON_TYPE.READY_CANCEL
          readyBtn:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "cancel"))
        elseif info.isLeader then
          readyBtn.buttonType = SQUAD_EVENT_BUTTON_TYPE.APPLY
          readyBtn:SetText(GetCommonText("squad_info_apply_matching"))
          readyBtn:Enable(info.isAllReady and info.applyAvailble)
        else
          readyBtn.buttonType = SQUAD_EVENT_BUTTON_TYPE.READY
          readyBtn:SetText(GetCommonText("squad_info_ready"))
        end
        ApplyButtonSkin(readyBtn, SQAUD_MINI_VIEW_IMG_INFO.BTN_READY)
        inMatchingIcon:Show(info.matchingApplied)
      end
      local events = {
        UPDATE_SQUAD = function()
          frame:Update()
          UpdateMiniViewVisible()
        end,
        LEFT_LOADING = function()
          UpdateMiniViewVisible()
        end
      }
      frame:SetHandler("OnEvent", function(this, event, ...)
        events[event](...)
      end)
      RegistUIEvent(frame, events)
      local function OnShow()
        frame:Update()
      end
      listFrame:SetHandler("OnShow", OnShow)
      local function ToggleSquadView(show, data)
        listFrame:Show(show)
        closeBtn:Show(show)
        if data ~= nil and data.byButton ~= nil then
          frame:Show(true)
          openBtn:Show(not show)
        else
          frame:Show(show)
          if show then
            openBtn:Show(not show)
          else
            openBtn:Show(show)
          end
        end
        squadVisible = show
      end
      ADDON:RegisterContentTriggerFunc(UIC_SQUAD_MINIVIEW, ToggleSquadView)
      UpdateMiniViewVisible()
      return frame
    end
    squadMiniView = CreateSquadFrameInHud()
    function squadMiniViewAnchoerChange(show)
      squadMiniView:RemoveAllAnchors()
      if show then
        squadMiniView:AddAnchor("TOPRIGHT", GetIndicators().roadMapFrame, "TOPLEFT", -47, 0)
      else
        squadMiniView:AddAnchor("TOPRIGHT", GetIndicators().roadMapOnFrame, "TOPLEFT", -12, 0)
      end
    end
  end
end
