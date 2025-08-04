local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local webFeatureset = X2Player:GetFeatureSet().eventWebLink
local CreateEventInfoListWnd = function(id, parent)
  local layoutData = {
    title = GetCommonText("events_in_this_month"),
    filter = {
      datas = {
        {
          text = GetCommonText("show_all"),
          value = GEIP_ALL
        },
        {
          text = GetCommonText("period_in_progress"),
          value = GEIP_IN_PROGRESS
        },
        {
          text = GetCommonText("period_scheduled"),
          value = GEIP_SCHEDULED
        },
        {
          text = GetCommonText("period_ended"),
          value = GEIP_ENDED
        }
      }
    },
    inProgress = {
      datas = {
        [GEIP_IN_PROGRESS] = {
          text = GetCommonText("period_in_progress"),
          color = "blue"
        },
        [GEIP_SCHEDULED] = {
          text = GetCommonText("period_scheduled"),
          color = "red"
        },
        [GEIP_ENDED] = {
          text = GetCommonText("period_ended"),
          color = "gray"
        }
      }
    }
  }
  local wnd = CreateEventCenterListWnd(id, parent, layoutData)
  local listWidget = wnd.listWnd.content
  function wnd.filterBtn:SelectedProc(selIdx)
    local info = self:GetSelectedInfo()
    if info == nil then
      return
    end
    wnd:UpdateList()
  end
  function wnd:UpdateInProgressList()
    local data = layoutData.inProgress.datas
    local infos = listWidget:GetViewItemsInfo()
    for i = 1, #infos do
      local indexValue = infos[i].value
      local info = X2EventCenter:GetGameEventInfo(indexValue)
      local targetData = data[info.state]
      if targetData then
        local item = {
          indexing = infos[i].indexing,
          subtext = ""
        }
        item.subtext = string.format("(%s)", targetData.text)
        item.subColor = F_COLOR.GetColor(targetData.color)
        wnd.listWnd.content:UpdateItem(item)
      end
    end
  end
  function wnd:UpdateList()
    local info = wnd.filterBtn:GetSelectedInfo()
    if info == nil then
      return
    end
    local titleList = X2EventCenter:GetGameEventInfoTitleList(info.value)
    local defaultColor = F_COLOR.GetColor("gray")
    for i = 1, #titleList do
      titleList[i].subtext = ""
      titleList[i].subColor = defaultColor
    end
    wnd.listWnd:SetItemTrees(titleList)
    wnd:UpdateInProgressList()
  end
  function wnd.listWnd:ProcSliderChanged()
    wnd.UpdateInProgressList()
  end
  function wnd.listWnd:ProcOnListboxToggled()
    wnd:UpdateInProgressList()
  end
  return wnd
end
local function CreateEventInfoDescWnd(id, parent, listWnd)
  local layoutData = {
    bottom = {
      button = {
        text = GetCommonText("event_info_link_button")
      }
    }
  }
  local wnd = CreateEventCenterDescWnd(id, parent, layoutData, listWnd)
  wnd.indexValue = nil
  function wnd.bottomBtn:OnClick()
    if wnd.bottomBtn.link ~= nil and wnd.bottomBtn.link ~= "" then
      local function DialogHandler(dialog)
        dialog:SetTitle(GetCommonText("web_link_title"))
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("web_link_body")
        }
        dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, textData))
        function dialog:OkProc()
          X2Util:OpenWeb(wnd.bottomBtn.link)
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
    end
  end
  wnd.bottomBtn:SetHandler("OnClick", wnd.bottomBtn.OnClick)
  function wnd:FillBody(indexValue)
    wnd.indexValue = indexValue
    local info = X2EventCenter:GetGameEventInfo(indexValue)
    if info == nil then
      return
    end
    wnd.period:SetPeriodWithCheckProgress(info.startTime, info.endTime)
    wnd.title:SetText(info.title)
    wnd.body:SetText(info.body)
    wnd.body:SetHeight(wnd.body:GetTextHeight())
    wnd.rewardWnd:FillReward(info)
    if info.link == nil or info.link == "" or webFeatureset == false then
      wnd.bottomBtn:Show(false)
      wnd.bottomFrame:UpdateHeight()
      wnd.bottomBtn.link = ""
    else
      wnd.bottomBtn:Show(true)
      wnd.bottomFrame:UpdateHeight()
      wnd.bottomBtn.link = info.link
    end
    wnd:UpdateScrollHeight()
  end
  function wnd:UpdateBody()
    if wnd:IsVisible() ~= true then
      return
    end
    wnd:FillBody(wnd.indexValue)
  end
  return wnd
end
function CreateEventInfoWnd(parent)
  parent.isEventInfoWnd = true
  local listWnd = CreateEventInfoListWnd("listWnd", parent)
  local descWnd = CreateEventInfoDescWnd("descWnd", parent, listWnd)
  local modalLoadingWindow = CreateLoadingTextureSet(parent)
  modalLoadingWindow:AddAnchor("TOPLEFT", parent, 0, 0)
  modalLoadingWindow:AddAnchor("BOTTOMRIGHT", parent, 0, 0)
  local init = false
  local events = {
    GAME_EVENT_INFO_REQUESTED = function()
      parent:WaitPage(true)
    end,
    GAME_EVENT_INFO_LIST_UPDATED = function()
      parent:WaitPage(false)
      listWnd:UpdateList()
      descWnd:UpdateBody()
    end,
    GAME_EVENT_EMPTY = function()
      parent:WaitPage(false)
      listWnd:UpdateList()
    end
  }
  listWnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(listWnd, events)
  local listWidget = listWnd.list.content
  function listWidget:OnSelChanged()
    listWnd:UpdateInProgressList()
    local indexValue = listWidget:GetSelectedValue()
    descWnd:FillBody(indexValue)
    descWnd:Show(true)
  end
  listWidget:SetHandler("OnSelChanged", listWidget.OnSelChanged)
end
