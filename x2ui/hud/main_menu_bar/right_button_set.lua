local buttons = {}
local function CreateRightButtonMenuSet()
  local frame = UIParent:CreateWidget("emptywidget", "rightButtonSetFrame", "UIParent")
  frame:Show(true)
  local featureSet = X2Player:GetFeatureSet()
  local infos = {
    [UIC_RAID_RECRUIT] = {
      name = GetUIText(COMMON_TEXT, "raid_recruit_and_search")
    },
    [UIC_REQUEST_BATTLEFIELD] = {
      name = GetUIText(COMMON_TEXT, "instance_entrance_title"),
      enable = {
        checker = function()
          return X2Player:IsInSeamlessZone() and UIParent:GetPermission(UIC_REQUEST_BATTLEFIELD)
        end,
        events = {
          "LEFT_LOADING"
        }
      },
      disableTooltip = GetUIText(COMMON_TEXT, "instant_game_hud_button_disable_tooltip")
    },
    [UIC_EVENT_CENTER] = {
      name = GetUIText(COMMON_TEXT, "event_center"),
      alarm = {
        checker = function()
          local visible = false
          local rewardInfos = X2EventCenter:GetAttendanceRewardInfos()
          local activated = {
            AttendanceActived() and featureSet.account_attendance and #rewardInfos > 0,
            TodayAssignmentActived() and featureSet.event_center_today_assignment,
            ShowEventInfoNewIcon() and featureSet.event_center_event_info,
            ArchePassActived() and featureSet.arche_pass,
            SurveyFormActived() and featureSet.survey_form
          }
          for i = 1, #activated do
            visible = visible or activated[i]
          end
          return visible
        end,
        events = {
          QUEST_CONTEXT_UPDATED = function(_, qType, status)
            if not X2Quest:IsTodayQuest(qType) then
              return false
            end
            if status ~= "updated" then
              return false
            end
            return true
          end,
          LEVEL_CHANGED = function(_, stringId)
            if not W_UNIT.IsMyUnitId(stringId) then
              return false
            end
            return true
          end,
          SURVEY_FORM_UPDATE = nil,
          ACCOUNT_ATTENDANCE_LOADED = nil,
          ACCOUNT_ATTENDANCE_ADDED = nil,
          UPDATE_TODAY_ASSIGNMENT = nil,
          START_TODAY_ASSIGNMENT = nil,
          GAME_EVENT_INFO_LIST_UPDATED = nil,
          ARCHE_PASS_LOADED = nil
        }
      }
    },
    [UIC_INGAME_SHOP] = {
      name = GetUIText(WINDOW_TITLE_TEXT, "ingameshop")
    },
    [UIC_PREMIUM] = {
      name = GetUIText(PREMIUM_TEXT, "premium_service"),
      activated = {
        imageCreater = function(target)
          local onImage = target:CreateDrawable(TEXTURE_PATH.HUD, "archelife_highlight", "overlay")
          onImage:AddAnchor("CENTER", target, 0, 0)
          return onImage
        end,
        checker = function()
          return X2PremiumService:IsPremiumService()
        end,
        events = {
          "PREMIUM_GRADE_CHANGE",
          "CHANGE_PAY_INFO"
        }
      }
    },
    [UIC_STORE] = {
      name = GetUIText(TOOLTIP_TEXT, "random_shop_toggle_button"),
      toggleArgs = {openType = SHOP_OPEN_DIRECT_RANDOM_SHOP},
      enable = {
        checker = function()
          return X2Store:IsActiveDirectRandomShop()
        end,
        events = {
          "RANDOM_SHOP_INFO",
          "LEFT_LOADING"
        }
      },
      disableTooltip = GetUIText(COMMON_TEXT, "random_shop_hud_button_disable_tooltip")
    },
    [UIC_SYSTEM_CONFIG_FRAME] = {
      name = GetUIText(KEY_BINDING_TEXT, "config_menu"),
      alarm = {}
    }
  }
  local menus = X2:GetHudRightIconMenus()
  for i, v in ipairs(menus) do
    local creatable = v.creatableWhenFeatureSetAllOn and true or false
    if featureSet ~= nil then
      if v.featureSet ~= nil then
        for i, v2 in ipairs(v.featureSet) do
          if v.creatableWhenFeatureSetAllOn then
            if not featureSet[v2] then
              creatable = false
              break
            end
          elseif featureSet[v2] then
            creatable = true
            break
          end
        end
      else
        creatable = true
      end
    end
    if creatable then
      do
        local uiContentType = v.uiContentType
        local additionalInfo = infos[uiContentType]
        local events = {}
        local button = frame:CreateChildWidget("button", "button", #buttons + 1, false)
        button.uiContentType = uiContentType
        local activatedInfo = additionalInfo.activated
        if activatedInfo ~= nil then
          do
            local onImage = activatedInfo.imageCreater(button)
            local function UpdateActivated()
              onImage:SetVisible(activatedInfo.checker())
            end
            UpdateActivated()
            for i, v in ipairs(activatedInfo.events) do
              events[v] = UpdateActivated
            end
          end
        end
        button:SetStyle(v.buttonStyle)
        local alarmInfo = additionalInfo.alarm
        if alarmInfo ~= nil then
          do
            local alarmIcon = button:CreateDrawable(TEXTURE_PATH.HUD_TEXT, "up_alarm", "overlay")
            alarmIcon:AddAnchor("TOPLEFT", button, -2, 0)
            function button:UpdateAlarm(visible)
              if alarmInfo.checker ~= nil then
                visible = alarmInfo.checker()
              end
              alarmIcon:SetVisible(visible)
            end
            if alarmInfo.events ~= nil then
              for k, v in pairs(alarmInfo.events) do
                if v ~= nil and type(v) == "function" then
                  events[k] = function(...)
                    local result = v(...)
                    if not result then
                      return
                    end
                    button:UpdateAlarm()
                  end
                else
                  events[k] = function()
                    button:UpdateAlarm()
                  end
                end
              end
            end
          end
        end
        local enableInfo = additionalInfo.enable
        local function UpdateEnable()
          local enable = UIParent:GetPermission(uiContentType)
          if enableInfo ~= nil then
            local checker = enableInfo.checker
            if checker ~= nil and type(checker) == "function" then
              enable = checker()
            end
          end
          button:Enable(enable)
        end
        UpdateEnable()
        if enableInfo ~= nil and enableInfo.events ~= nil then
          for i, v in ipairs(enableInfo.events) do
            events[v] = UpdateEnable
          end
        end
        events.UI_PERMISSION_UPDATE = UpdateEnable
        button:SetHandler("OnEvent", function(this, event, ...)
          events[event](event, ...)
        end)
        RegistUIEvent(button, events)
        if #buttons == 0 then
          button:AddAnchor("LEFT", frame, 0, 0)
        else
          button:AddAnchor("LEFT", buttons[#buttons], "RIGHT", 4, 0)
        end
        local hotkey = v.hotkey
        local function OnEnter(self)
          local curHotKey = ""
          if hotkey ~= nil then
            curHotKey = X2Hotkey:GetBinding(hotkey, 1)
          end
          local tooltip = additionalInfo.name
          if additionalInfo.disableTooltip ~= nil and not self:IsEnabled() then
            tooltip = additionalInfo.disableTooltip
          elseif curHotKey ~= "" then
            tooltip = string.format("%s (%s)", additionalInfo.name, string.upper(curHotKey))
          end
          SetVerticalTooltip(tooltip, self)
        end
        button:SetHandler("OnEnter", OnEnter)
        local function LeftClickFunc(self)
          local data = additionalInfo.toggleArgs
          if data ~= nil then
            ADDON:ToggleContent(uiContentType, data)
          else
            ADDON:ToggleContent(uiContentType)
          end
        end
        ButtonOnClickHandler(button, LeftClickFunc)
        table.insert(buttons, button)
      end
    end
  end
  local lastButton = buttons[#buttons]
  local w, _ = F_LAYOUT.GetExtentWidgets(buttons[1], lastButton)
  frame:SetExtent(w, lastButton:GetHeight())
  return frame
end
local frame = CreateRightButtonMenuSet()
frame:AddAnchor("BOTTOMRIGHT", "UIParent", -5, -10)
local eventCenterButton, escMenuButton
for i, v in ipairs(buttons) do
  if v.uiContentType == UIC_EVENT_CENTER then
    eventCenterButton = v
  elseif v.uiContentType == UIC_SYSTEM_CONFIG_FRAME then
    escMenuButton = v
  end
end
function UpdateEventCenterToggleButton()
  if eventCenterButton == nil then
    return
  end
  eventCenterButton:UpdateAlarm()
end
function UpdateEscMenuToggleButton(alarm)
  if escMenuButton == nil then
    return
  end
  escMenuButton:UpdateAlarm(alarm)
end
function GetRightIconMenuFrame()
  return frame
end
