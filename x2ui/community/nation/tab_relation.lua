local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local CreateNationList = function(id, parent)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
  local sliderList = W_CTRL.CreateScrollListBox("sliderList", frame, parent)
  sliderList:AddAnchor("TOPLEFT", frame, 0, 0)
  sliderList:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  sliderList.content.itemStyle:SetFontSize(FONT_SIZE.LARGE)
  sliderList.content:SetTextLimit(10)
  frame.sliderList = sliderList
  frame.NationFactionIds = {}
  function frame:Init(list)
    self.sliderList.content:ClearItem()
    self.NationFactionIds = {}
    local nationList = X2Nation:GetNationList()
    if nationList == nil then
      self:SetMinMaxValues(0, 0)
      return
    end
    for i = 1, #nationList do
      if nationList[i].powerSuperior then
        self.sliderList:AppendItemTailIcon(nationList[i].name, nationList[i].factionId, "ui/nation/icon_peace.dds", "icon_blue")
      elseif nationList[i].powerInferior then
        self.sliderList:AppendItemTailIcon(nationList[i].name, nationList[i].factionId, "ui/nation/icon_peace.dds", "icon_red")
      else
        self.sliderList:AppendItem(nationList[i].name, nationList[i].factionId)
      end
      self.NationFactionIds[i] = nationList[i].factionId
    end
    self.sliderList.content:Select(0)
  end
end
local CreateRelationNationList = function(id, parent, isFrendly)
  local width = parent:GetWidth() - 45
  local columnInfo = {}
  if isFrendly then
    local CommonLayoutFunc = function(subItem, row, listCtrl)
      subItem:SetInset(5, 0, 5, 0)
      subItem.style:SetAlign(ALIGN_LEFT)
      subItem.style:SetColorByKey("blue")
      subItem.style:SetEllipsis(true)
      local OnEnter = function(self)
        local text = self:GetText()
        if self:GetWidth() > self.style:GetTextWidth(text) then
          return
        end
        SetTooltip(text, self)
      end
      subItem:SetHandler("OnEnter", OnEnter)
    end
    table.insert(columnInfo, {
      [W_MODULE.ATTRIBUTE.WIDTH] = width * 4600877379321698714,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("faction_relation_changed_target"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = CommonLayoutFunc,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          subItem:SetText(data.name)
        else
          subItem:SetText("")
        end
      end
    })
    table.insert(columnInfo, {
      [W_MODULE.ATTRIBUTE.WIDTH] = width * 4603579539098121011,
      [W_MODULE.ATTRIBUTE.TEXT] = locale.nationMgr.remain_period,
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          local period = ""
          if data.period == nil then
            period = X2Locale:LocalizeUiText(NATION_TEXT, "out_period")
          else
            period = locale.time.GetRemainDateToDateFormat(data.period)
          end
          subItem:SetText(period)
        else
          subItem:SetText("")
        end
      end
    })
  else
    table.insert(columnInfo, {
      [W_MODULE.ATTRIBUTE.WIDTH] = width * 4603579539098121011,
      [W_MODULE.ATTRIBUTE.TEXT] = locale.nationMgr.hostileNation,
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
        subItem:SetInset(5, 0, 5, 0)
        subItem.style:SetAlign(ALIGN_LEFT)
        subItem.style:SetColorByKey("red")
        subItem.style:SetEllipsis(true)
        local OnEnter = function(self)
          local text = self:GetText()
          if self:GetWidth() > self.style:GetTextWidth(text) then
            return
          end
          SetTooltip(text, self)
        end
        subItem:SetHandler("OnEnter", OnEnter)
      end,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          subItem:SetText(data.name)
        else
          subItem:SetText("")
        end
      end
    })
    table.insert(columnInfo, {
      [W_MODULE.ATTRIBUTE.WIDTH] = width * 4600877379321698714,
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "faction_relation_agreement"),
      [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
      [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
        if data then
          if data.target then
            subItem:SetText(GetUIText(COMMON_TEXT, "faction_relation_agreement_possible"))
          else
            subItem:SetText("")
          end
        else
          subItem:SetText("")
        end
      end
    })
  end
  local listCtrl = W_MODULE:Create(id, parent, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 4,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = columnInfo
  })
  local bg = CreateContentBackground(listCtrl, "TYPE2", "brown")
  bg:AddAnchor("TOPLEFT", listCtrl, -10, -5)
  bg:AddAnchor("BOTTOMRIGHT", listCtrl, 10, 10)
  if isFrendly then
    bg:SetTextureColor("blue")
    local guide = W_ICON.CreateGuideIconWidget(listCtrl)
    guide:AddAnchor("TOPRIGHT", listCtrl, 0, 5)
    local OnEnter = function(self)
      SetTooltip(GetUIText(NATION_TEXT, "hostile_setting_tip"), self)
    end
    guide:SetHandler("OnEnter", OnEnter)
  else
    bg:SetTextureColor("red")
  end
end
local function CreateInfoFrame(id, parent)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
  frame:SetExtent(parent:GetWidth() - parent.otherNaitonList:GetWidth() - 10, parent:GetHeight() + bottomMargin)
  CreateNationMap("nationMap", frame, false)
  frame.nationMap:AddAnchor("TOPLEFT", frame, 0, 0)
  local upperFrame = CreateNationInfos("InfoUpperFrame", frame, false)
  upperFrame:AddAnchor("TOPLEFT", frame.nationMap, "TOPRIGHT", 0, 0)
  frame.upperFrame = upperFrame
  CreateRelationNationList("friendlyList", frame, true)
  frame.friendlyList:AddAnchor("TOPLEFT", frame.nationMap, "BOTTOMLEFT", 10, 15)
  CreateRelationNationList("hostileList", frame, false)
  frame.hostileList:AddAnchor("TOPLEFT", frame.friendlyList, "BOTTOMLEFT", 0, 20)
  local nationRelationButton = frame:CreateChildWidget("button", "nationRelationButton", 0, true)
  nationRelationButton:SetText(GetUIText(NATION_TEXT, "friendly_setting"))
  nationRelationButton:AddAnchor("TOPRIGHT", parent, "BOTTOMRIGHT", 0, bottomMargin * 4602678819172646912)
  nationRelationButton:SetStyle("text_default")
  local NationRelationButtonClickFunc = function()
    if relationRequest ~= nil then
      relationRequest:Show(not relationRequest:IsVisible())
    else
      relationRequest = CreateRelationRequestWindow("relationRequest")
      relationRequest:AddAnchor("CENTER", "UIParent", 0, 0)
      relationRequest:Show(true)
    end
  end
  ButtonOnClickHandler(nationRelationButton, NationRelationButtonClickFunc)
  local nationHistoryButton = frame:CreateChildWidget("button", "nationHistoryButton", 0, true)
  nationHistoryButton:SetText(GetCommonText("faction_relation_history_title"))
  nationHistoryButton:AddAnchor("TOPRIGHT", nationRelationButton, "TOPLEFT", 0, 0)
  nationHistoryButton:SetStyle("text_default")
  local buttonTable = {nationRelationButton, nationHistoryButton}
  AdjustBtnLongestTextWidth(buttonTable)
  local NationHistoryButtonClickFunc = function()
    if relationHistory ~= nil then
      relationHistory:Show(not relationHistory:IsVisible())
    else
      relationHistory = CreateRelationHistoryWindow("relationHistory")
      relationHistory:AddAnchor("CENTER", "UIParent", 0, 0)
    end
    local list = X2Nation:GetRelationHistoryList(true)
    if list ~= nil then
      relationHistory:FillResult(list)
    end
  end
  ButtonOnClickHandler(nationHistoryButton, NationHistoryButtonClickFunc)
  function frame:FillData()
    self.friendlyList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = nil
    })
    self.hostileList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = nil
    })
    if CUR_FACTION_ID == nil then
      return
    end
    local relationList = X2Nation:GetRelationList(CUR_FACTION_ID)
    if relationList == nil then
      return
    end
    local friendlyNationInfos = {}
    local hostileNationInfos = {}
    for i = 1, #relationList do
      if relationList[i].relation == UR_HOSTILE then
        table.insert(hostileNationInfos, relationList[i])
      else
        local infos = relationList[i]
        table.insert(friendlyNationInfos, relationList[i])
      end
    end
    self.friendlyList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = friendlyNationInfos
    })
    self.hostileList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = hostileNationInfos
    })
    nationRelationButton:Enable(X2Nation:CanDiplomacy())
  end
end
function CreateRelationTabOfNationMgr(window)
  CreateNationList("otherNaitonList", window)
  window.otherNaitonList:SetExtent(230, window:GetHeight() + bottomMargin)
  window.otherNaitonList:AddAnchor("TOPLEFT", window, 0, sideMargin)
  CreateInfoFrame("infoFrame", window)
  window.infoFrame:AddAnchor("TOPLEFT", window.otherNaitonList, "TOPRIGHT", sideMargin / 2, 0)
  function window.otherNaitonList.sliderList:OnSelChanged()
    local index = self.content:GetSelectedIndex() + 1
    local factionId = window.otherNaitonList.NationFactionIds[index]
    if factionId == nil then
      return
    end
    local info = X2Nation:GetNationBaseInfo(factionId)
    if info == nil then
      return
    end
    CUR_FACTION_ID = factionId
    window.infoFrame.upperFrame:Init(info, factionId)
    window.infoFrame.nationMap:FillMapInfo(factionId)
    window.infoFrame:FillData()
  end
  function window:Init()
    self.otherNaitonList:Init()
  end
  local events = {
    FACTION_RELATION_CHANGED = function()
      window.infoFrame:FillData()
    end,
    FACTION_RELATION_HISTORY = function()
      if relationHistory ~= nil then
        local list = X2Nation:GetRelationHistoryList(false)
        if list ~= nil then
          relationHistory:FillResult(list)
        end
      end
    end,
    FACTION_RELATION_COUNT = function()
      if relationRequest ~= nil then
        relationRequest:FillData()
      end
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
end
