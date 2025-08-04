local ShowRelationAccept = function(name, factionName)
  local function DialogNoticeHandler(wnd, infoTable)
    wnd:SetTitle(GetCommonText("faction_dialog_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_dialog_body2", name, factionName)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(DialogNoticeHandler, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("FACTION_RELATION_ACCEPTED", ShowRelationAccept)
local ShowRelationDeny = function(name)
  local function DialogNoticeHandler(wnd, infoTable)
    wnd:SetTitle(GetCommonText("faction_dialog_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_dialog_body3", name)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(DialogNoticeHandler, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("FACTION_RELATION_DENIED", ShowRelationDeny)
local layoutSet = GetLayoutSetCommunity()
local function ShowRelationResponse(name, factionName)
  local function DialogDefaultHandler(wnd)
    wnd:UseExpandWidth()
    wnd:SetTitle(GetCommonText("faction_dialog_title"))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_dialog_body4", name)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local gettedHeaderTable = W_MODULE:Create("table", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = layoutSet.factionRelationDiaglogLeftWidthPreset
    })
    wnd:RegisterStack(gettedHeaderTable)
    gettedHeaderTable:AddRow("target", {
      title = {
        string = GetCommonText("faction_dialog_title_target")
      },
      value = {string = factionName}
    })
    gettedHeaderTable:AddRow("time", {
      title = {
        string = GetCommonText("faction_dialog_title_time")
      },
      value = {
        string = GetCommonText("faction_dialog_content_time")
      }
    })
    local showTime = 60000
    wnd:RegisterStack(W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
      [W_MODULE.ATTRIBUTE.TIME] = showTime
    }))
    local textData = {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_dialog_warning4")
    }
    wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    function wnd:OkProc()
      X2Nation:ResponseDiplomacy(true)
    end
    function wnd:CancelProc()
      X2Nation:ResponseDiplomacy(false)
    end
    function wnd:TimeOutPoc()
      wnd:CancelProc()
    end
  end
  X2DialogManager:RequestDialog(DialogDefaultHandler, UIParent:GetId())
end
function ShowRelationRequest(name, nameCacheQueryId, charId, factionName, factionId)
  local function DialogDefaultHandler(wnd)
    wnd:UseExpandWidth()
    wnd:SetTitle(GetCommonText("faction_dialog_title"))
    wnd:RegisterStack(W_MODULE:Create("characterName", wnd, W_MODULE.TYPES.CHARACTER_NAME_LABEL, {
      name = string.format("[%s]", name),
      nameCacheQueryId = nameCacheQueryId
    }))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_dialog_body1", name)
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    local gettedHeaderTable = W_MODULE:Create("table", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = layoutSet.factionRelationDiaglogLeftWidthPreset
    })
    wnd:RegisterStack(gettedHeaderTable)
    gettedHeaderTable:AddRow("target", {
      title = {
        string = GetCommonText("faction_dialog_title_target")
      },
      value = {string = factionName}
    })
    gettedHeaderTable:AddRow("time", {
      title = {
        string = GetCommonText("faction_dialog_title_time")
      },
      value = {
        string = GetCommonText("faction_dialog_content_time")
      }
    })
    local textData = {
      type = "warning",
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_dialog_warning1")
    }
    wnd:RegisterStack(W_MODULE:Create("warning", wnd, W_MODULE.TYPES.TEXTBOX, textData))
    function wnd:OkProc()
      X2Nation:RequestDiplomacy(charId, factionId)
    end
  end
  X2DialogManager:RequestDialog(DialogDefaultHandler, UIParent:GetId())
end
UIParent:SetEventHandler("FACTION_RELATION_REQUESTED", ShowRelationResponse)
function CreateRelationHistoryWindow(id)
  local window = CreateWindow(id, "UIParent")
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680))
  window:SetTitle(GetCommonText("faction_relation_history_title"))
  local listCtrl = W_MODULE:Create("listCtrl", window, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 10,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_multiline",
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 165,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_relation_history_factions"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(F_TEXT.SetEnterString(X2Faction:GetFactionName(data.f1, true), X2Faction:GetFactionName(data.f2, true)))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 235,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(TOOLTIP_TEXT, "hour"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(string.format("%s ~ %s", locale.time.GetDateToSimpleDateFormat(data.update), locale.time.GetDateToSimpleDateFormat(data.change)))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 220,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_relation_history_heroes"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local offset = 10
          local width = subItem:GetWidth() - offset * 2
          local upperName = subItem:CreateChildWidget("label", "upperName", 0, true)
          upperName:SetExtent(width, FONT_SIZE.MIDDLE)
          upperName:AddAnchor("TOPLEFT", subItem, offset, 10)
          upperName.style:SetAlign(ALIGN_LEFT)
          upperName.style:SetColorByKey("default")
          upperName.style:SetEllipsis(true)
          local lowerName = subItem:CreateChildWidget("label", "lowerName", 0, true)
          lowerName:SetExtent(width, FONT_SIZE.MIDDLE)
          lowerName:AddAnchor("TOPLEFT", upperName, "BOTTOMLEFT", 0, 5)
          lowerName.style:SetAlign(ALIGN_LEFT)
          lowerName.style:SetColorByKey("default")
          lowerName.style:SetEllipsis(true)
          local OnEnter = function(self)
            local curString = self:GetText()
            if self:GetWidth() > self.style:GetTextWidth(curString) then
              return
            end
            SetTooltip(curString, self)
          end
          upperName:SetHandler("OnEnter", OnEnter)
          lowerName:SetHandler("OnEnter", OnEnter)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.upperName:SetText(data.name1)
            subItem.lowerName:SetText(data.name2)
          else
            subItem.upperName:SetText("")
            subItem.lowerName:SetText("")
          end
        end
      }
    }
  })
  window:RegisterStack(listCtrl)
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("okBtn", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
    end
  })
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  function window:FillResult(result)
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
      [W_MODULE.ATTRIBUTE.DATA] = result
    })
    self:Show(true)
  end
  return window
end
function CreateRelationRequestWindow(id)
  local window = CreateWindow(id, "UIParent")
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800), 411)
  window:SetTitle(GetCommonText("faction_relation_request_title"))
  local guide = W_ICON.CreateGuideIconWidget(window)
  guide:AddAnchor("TOPRIGHT", window, -MARGIN.WINDOW_SIDE - 5, 3)
  local function OnEnterGuide()
    SetTooltip(GetCommonText("faction_relation_request_tooltip"), guide)
  end
  guide:SetHandler("OnEnter", OnEnterGuide)
  local body = W_MODULE:Create("body", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_relation_request_body")
  })
  window:RegisterStack(body)
  local contentWidth = window:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local bottomFrame = window:CreateChildWidget("emptywidget", "bottomFrame", 0, false)
  local okButton = bottomFrame:CreateChildWidget("button", "okButton", 0, true)
  okButton:SetText(GetUIText(NATION_TEXT, "friendly_setting"))
  okButton:AddAnchor("RIGHT", bottomFrame, 0, 0)
  okButton:SetStyle("text_default")
  okButton:Enable(false)
  window.okButton = okButton
  local function ButtonClickFunc()
    local fname = X2Faction:GetFactionName(okButton.factionId, true)
    ShowRelationRequest(okButton.charName, okButton.nameCacheQueryId, okButton.charId, fname, okButton.factionId)
    window:Show(false)
  end
  ButtonOnClickHandler(okButton, ButtonClickFunc)
  local offset = 10
  local stringWidth = contentWidth - okButton:GetWidth() - offset
  local comment = bottomFrame:CreateChildWidget("label", "comment", 0, true)
  comment:SetExtent(stringWidth, FONT_SIZE.SMALL)
  comment:AddAnchor("BOTTOMRIGHT", okButton, "BOTTOMLEFT", -offset, -3)
  comment.style:SetFontSize(FONT_SIZE.SMALL)
  comment.style:SetAlign(ALIGN_RIGHT)
  comment.style:SetColorByKey("red")
  comment:SetText(GetCommonText("faction_relation_request_apply_explain"))
  local count = bottomFrame:CreateChildWidget("label", "count", 0, true)
  count:SetExtent(stringWidth, FONT_SIZE.MIDDLE)
  count:AddAnchor("BOTTOMRIGHT", comment, "TOPRIGHT", 0, -5)
  count.style:SetAlign(ALIGN_RIGHT)
  count.style:SetColorByKey("default")
  count:SetText(GetCommonText("faction_relation_request_apply_count"))
  bottomFrame:SetExtent(contentWidth, okButton:GetHeight())
  bottomFrame:Show(true)
  local middleFrame = window:CreateChildWidget("emptywidget", "middleFrame", 0, false)
  local leftInfoWnd = W_MODULE:Create("leftInfoWnd", middleFrame, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("faction_relation_request_factions")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 270,
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      3,
      0,
      5,
      0
    }
  })
  leftInfoWnd:AddAnchor("TOPLEFT", middleFrame, 0, 0)
  local factions = leftInfoWnd:CreateChildWidget("emptywidget", "factions", 0, true)
  local content = W_CTRL.CreateList("content", factions)
  content.itemStyle:SetFontSize(FONT_SIZE.LARGE)
  content.itemStyle:SetAlign(ALIGN_LEFT)
  content.itemStyleSub:SetFontSize(FONT_SIZE.MIDDLE)
  content:SetHeight(FONT_SIZE.MIDDLE)
  content:ShowTooltip(false)
  content:SetTreeTypeIndent(true, 20, 10)
  content:SetSubTextOffset(20, 0, false)
  content:AddAnchor("TOPLEFT", factions, 0, 0)
  content:AddAnchor("BOTTOMRIGHT", factions, 0, 0)
  content:SetStyle("use_texture")
  factions:SetExtent(260, 192)
  leftInfoWnd:AddBody(factions)
  local rightInfoWnd = W_MODULE:Create("rightInfoWnd", middleFrame, W_MODULE.TYPES.TITLE_BOX, {
    title = GetCommonText("faction_relation_request_heros")
  }, {
    [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 485,
    [W_MODULE.ATTRIBUTE.BODY_INSET] = {
      10,
      0,
      10,
      0
    }
  })
  rightInfoWnd:AddAnchor("TOPLEFT", leftInfoWnd, "TOPRIGHT", 5, 0)
  local grades = {
    "grade_01",
    "grade_02",
    "grade_02",
    "grade_03",
    "grade_03",
    "grade_03"
  }
  local columnInfo = {
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 145,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_relation_request_degree"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
      [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
        local badge = W_ICON.CreateHeroGradeTextBadge("badge", subItem)
        badge:AddAnchor("CENTER", subItem, 0, 0)
        subItem.badge = badge
      end,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          local gradeKey = grades[data.grade]
          if gradeKey == nil then
            subItem.icon:Show(false)
            return
          end
          if data.curCnt == data.maxCnt then
            gradeKey = string.format("%s%s", gradeKey, "_gray")
          end
          subItem.badge:Set(gradeKey)
          subItem.badge:Show(true)
        else
          subItem.badge:Show(false)
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 205,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_relation_request_name"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
      [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
        local name = CreateCacheCharacterNameLabel("name", subItem)
        name:SetWidth(subItem:GetWidth())
        name:AddAnchor("CENTER", subItem, 0, 0)
        subItem.name = name
      end,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          subItem.name:SetValue(data.nameCacheQueryId, data.name)
          local color = data.curCnt == data.maxCnt and "gray" or "default"
          subItem.name.style:SetColorByKey(color)
        else
          subItem.name:ClearValue()
        end
      end
    },
    {
      [W_MODULE.ATTRIBUTE.WIDTH] = 110,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_relation_request_deny_count"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          subItem:SetText(F_TEXT.SetSlashFormat(data.curCnt, data.maxCnt))
          local color = data.curCnt == data.maxCnt and "gray" or "default"
          subItem.style:SetColorByKey(color)
        else
          subItem:SetText("")
        end
      end
    }
  }
  local heroes = rightInfoWnd:AddModule("heroes", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 6,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = columnInfo,
    [W_MODULE.ATTRIBUTE.OVER_SELECT_IMAGE_TYPE] = "type_1",
    [W_MODULE.ATTRIBUTE.ONSELCHANGED_PROC] = function(index, doubleClick, moduleFrame)
      local data = moduleFrame:GetDataPartially(W_MODULE.ATTRIBUTE.SELECTED_DATA)
      if data == nil then
        return
      end
      if data.curCnt < data.maxCnt and data.charId > 0 then
        okButton.charId = data.charId
        okButton.nameCacheQueryId = data.nameCacheQueryId
        okButton.charName = data.name
        okButton:Enable(true)
      else
        okButton:Enable(false)
      end
    end
  })
  middleFrame:SetExtent(contentWidth, rightInfoWnd:GetHeight())
  middleFrame:Show(true)
  window:RegisterStack(middleFrame, 15)
  window:RegisterStack(bottomFrame, 10)
  window:ApplyAutoHeightByStack()
  local function OnHide()
    heroes:SetData()
  end
  window:SetHandler("OnHide", OnHide)
  function factions:OnSelChanged()
    local value = self:GetSelectedValue()
    heroes:FillData(value)
    if value == nil or value == 0 then
      factions:ClearAllSelected()
    end
    okButton.factionId = value
    okButton:Enable(false)
  end
  function heroes:FillData(value)
    if value == nil or value == 0 then
      return
    end
    local heroList = X2Hero:GetHeroList(value)
    if heroList == nil or #heroList == 0 then
      return
    end
    local listData = {}
    for k, v in pairs(heroList) do
      if v.name ~= nil then
        local curCnt, maxCnt = X2Nation:GetRelationCount(v.charId)
        local data = {}
        data.grade = k
        data.charId = v.charId
        data.name = v.name
        data.curCnt = curCnt
        data.maxCnt = maxCnt
        data.nameCacheQueryId = v.nameCacheQueryId
        table.insert(listData, data)
      end
    end
    heroes:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = listData
    })
  end
  local defaultColor = F_COLOR.GetColor("default")
  local blueColor = F_COLOR.GetColor("blue")
  local grayColor = F_COLOR.GetColor("gray")
  function window:FillData(checkData)
    if checkData and not X2Nation:CanGetRelationCount() then
      return
    end
    content:ClearItem()
    local relationList = X2Nation:GetRelationList(X2Faction:GetMyTopLevelFaction())
    if relationList ~= nil then
      local infos = {}
      for i = 1, #relationList do
        infos[i] = {}
        infos[i].text = relationList[i].name
        infos[i].value = relationList[i].factionId
        if relationList[i].relation == UR_HOSTILE and relationList[i].target then
          infos[i].defaultColor = defaultColor
          infos[i].selectColor = blueColor
          infos[i].overColor = blueColor
        else
          infos[i].value = 0
          infos[i].defaultColor = grayColor
          infos[i].selectColor = grayColor
          infos[i].overColor = grayColor
        end
        infos[i].useColor = true
      end
      content:SetItemTrees(infos)
    end
    local myCnt, myMax = X2Nation:GetRelationCount(0)
    count:SetText(GetCommonText("faction_relation_request_apply_count", myCnt, myMax))
    heroes:FillData()
  end
  function window:ShowProc()
    window:FillData(true)
    okButton:Enable(false)
  end
  return window
end
