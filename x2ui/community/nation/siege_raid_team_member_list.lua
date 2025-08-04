local SiegeRaidTeamMemberListWnd
local SetViewOfTeamMemberListWnd = function(parent)
  local wnd = CreateWindow("siegeRaidTeamMemberListWnd", parent)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680))
  wnd:AddAnchor("CENTER", parent, 0, 0)
  wnd:SetTitle(locale.nationMgr.siegeRaidTeamMemberList)
  local teamMemberListCtrl = W_MODULE:Create("teamMemberListCtrl", wnd, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 20,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 190,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "name"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.name)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 87,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "level"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local level = data.level + data.heirLevel
            subItem:SetText(GetLevelToString(level))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 145,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "gear_score"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(F_TEXT.SetCommaFormat(data.gearScore, true))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 175,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMUNITY_TEXT, "job"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            local job = F_UNIT.GetCombinedAbilityName(data.ability[1], data.ability[2], data.ability[3])
            subItem:SetText(job)
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  wnd:RegisterStack(teamMemberListCtrl)
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("okBtn", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      wnd:Show(false)
    end
  })
  wnd:RegisterStack(buttonSet)
  wnd:ApplyAutoHeightByStack()
  local refreshButton = wnd:CreateChildWidget("button", "refreshButton", 0, true)
  ApplyButtonSkin(refreshButton, BUTTON_BASIC.RESET)
  refreshButton:AddAnchor("TOPRIGHT", teamMemberListCtrl, "TOPRIGHT", -5, 6)
  function wnd:UpdateSiegeRaidTeamMembers(siegeRaidTeamInfo)
    if siegeRaidTeamInfo == nil or siegeRaidTeamInfo.memberInfo == nil then
      teamMemberListCtrl:SetData(nil)
      return
    end
    teamMemberListCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
      [W_MODULE.ATTRIBUTE.DATA] = siegeRaidTeamInfo.memberInfo
    })
  end
  return wnd
end
function HideMemberListWindow()
  if SiegeRaidTeamMemberListWnd and SiegeRaidTeamMemberListWnd:IsVisible() then
    SiegeRaidTeamMemberListWnd:Show(false)
  end
end
function ShowSiegeRaidTeamMemberListWnd(parent)
  local wnd = SetViewOfTeamMemberListWnd(parent)
  local OnRefresh = function()
    X2Team:RequestSiegeRaidTeamInfo(SIEGE_RAID_TEAM_INFO_BY_FACTION)
    coolTimeGroup.SetGlobalCoolTime()
  end
  wnd.refreshButton:SetHandler("OnClick", OnRefresh)
  coolTimeGroup.RegisterCoolTimeGroupBtn(wnd.refreshButton)
  function wnd:ShowProc()
    wnd:UpdateSiegeRaidTeamMembers(GetTeamInfo())
    if GetTeamInfo() == nil then
      OnRefresh()
    end
  end
  local events = {
    SIEGE_RAID_TEAM_INFO = function(info)
      if wnd:IsVisible() then
        wnd:UpdateSiegeRaidTeamMembers(info)
      end
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  return wnd
end
function ToggleSiegeRaidTeamMemberListWnd()
  if SiegeRaidTeamMemberListWnd == nil then
    SiegeRaidTeamMemberListWnd = ShowSiegeRaidTeamMemberListWnd("UIParent")
  end
  SiegeRaidTeamMemberListWnd:Show(not SiegeRaidTeamMemberListWnd:IsVisible())
end
ADDON:RegisterContentTriggerFunc(UIC_SIEGE_RAID_TEAM_MEMBER_LIST_WND, ToggleSiegeRaidTeamMemberListWnd)
