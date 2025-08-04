local visualRaceWnd
local function ToggleVisualRace(show, data)
  if visualRaceWnd == nil then
    show = visualRaceWnd == nil
  end
  if show then
    if visualRaceWnd == nil then
      visualRaceWnd = ShowVisualRaceFrame("UIParent", data)
      if visualRaceWnd == nil then
        return
      end
      visualRaceWnd:Show(true)
    else
      visualRaceWnd:Show(false)
    end
  elseif visualRaceWnd ~= nil then
    visualRaceWnd:Show(false)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_CHANGE_VISUAL_RACE, ToggleVisualRace)
function ShowVisualRaceFrame(parent, infoTable)
  local wnd = CreateWindow("visual_race", parent)
  wnd:EnableHidingIsRemove(true)
  wnd:AddAnchor("CENTER", parent, 0, 0)
  wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  wnd:SetWindowModal(true)
  wnd:SetTitle(GetCommonText("visual_race_title"))
  if infoTable == nil then
    return
  end
  local raceRadioData = {}
  local raceList = infoTable.raceList
  if raceList == nil then
    return
  end
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("visual_race_comment")
  }
  wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  for i = 1, #raceList do
    local race = raceList[i]
    raceRadioData[i] = {
      text = locale.raceText[race],
      value = race
    }
  end
  local isSelectable = #raceList ~= 1
  local raceInfoBox
  if isSelectable == true then
    raceInfoBox = W_MODULE:Create("raceInfo", wnd, W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX, {
      titleInfo = {
        title = GetCommonText("visual_race_selectable_race")
      },
      [W_MODULE.ATTRIBUTE.RADIO_CHANGED_PROC] = function(radioGroup, index, value)
        X2Unit:StopChangeVisualRaceSkill()
        wnd:ApplyOkButtonEnablement()
      end
    }, {
      [W_MODULE.ATTRIBUTE.SELECT_INDEX] = 1,
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_TYPE] = "grid",
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = raceRadioData
    })
    wnd:RegisterStack(raceInfoBox)
    function raceInfoBox:Satisfy()
      return raceInfoBox:GetCheckedData() ~= X2Unit:GetRace()
    end
  end
  local scrollTitleBox = W_MODULE:Create("scrollTitleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX)
  wnd:RegisterStack(scrollTitleBox)
  local scrollData = {
    titleInfo = {type = "caution"},
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("visual_race_select_caution")
  }
  scrollTitleBox:SetData(scrollData)
  function wnd:OnHide()
    X2Unit:StopChangeVisualRaceSkill()
  end
  wnd:SetHandler("OnHide", wnd.OnHide)
  function wnd:OnDeleted()
    visualRaceWnd = nil
  end
  wnd:SetDeletedHandler(wnd.OnDeleted)
  local functionButtons = W_MODULE:Create("functionButtons", wnd, W_MODULE.TYPES.BUTTON_SET)
  wnd:RegisterStack(functionButtons)
  functionButtons:AddButton("okButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = true,
    clickFunc = function()
      local selectedRace = isSelectable and raceInfoBox:GetCheckedData() or raceList[1]
      X2Unit:RequestChangeVisualRace(selectedRace, infoTable.skillType, infoTable.itemId)
    end
  })
  wnd:RegisterOkButton(functionButtons:GetButton("okButton"))
  function wnd:ShowProc()
    wnd:ApplyOkButtonEnablement()
  end
  functionButtons:AddButton("cancelButton", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = true,
    clickFunc = function()
      wnd:Show(false)
    end
  })
  local events = {
    LEFT_LOADING = function()
      wnd:Show(false)
    end,
    UPDATE_CHANGE_VISUAL_RACE_WND = function(fired)
      if fired then
        functionButtons:UpdateButton("okButton", {enable = false})
      elseif wnd:IsVisible() then
        functionButtons:UpdateButton("okButton", {enable = true})
      end
    end,
    CHANGE_VISUAL_RACE_ENDED = function()
      wnd:Show(false)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  wnd:ApplyAutoHeightByStack()
  return wnd
end
local OnToggleVisualRace = function(data)
  ADDON:ShowContent(UIC_CHANGE_VISUAL_RACE, true, data)
end
UIParent:SetEventHandler("TOGGLE_CHANGE_VISUAL_RACE", OnToggleVisualRace)
