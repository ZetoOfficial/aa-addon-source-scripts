ARCHE_PASS_LIST_INFO = {LIST_ROW_COUNT = 5, COLUMN_HEIGHT = 33}
local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local LIST_ROW_COUNT = ARCHE_PASS_LIST_INFO.LIST_ROW_COUNT
local COLUMN_HEIGHT = ARCHE_PASS_LIST_INFO.COLUMN_HEIGHT
function CreateArchePassRegistryWnd(parent)
  local archePassRegistryWnd = CreateWindow("archePassRegistryWnd", "UIParent")
  archePassRegistryWnd:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_800), 715)
  archePassRegistryWnd:SetTitle(GetCommonText("arche_pass_registry_title"))
  archePassRegistryWnd:EnableHidingIsRemove(true)
  parent.archePassRegistryWnd = archePassRegistryWnd
  function archePassRegistryWnd:OnDeleted()
    parent.archePassRegistryWnd = nil
  end
  archePassRegistryWnd:SetDeletedHandler(archePassRegistryWnd.OnDeleted)
  local function CreateArchePassListFrame()
    local passListWidget = W_MODULE:Create("passListWidget", archePassRegistryWnd, W_MODULE.TYPES.TITLE_BOX, {
      title = GetUIText(COMMON_TEXT, "arche_pass_list_title")
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = 325,
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        10,
        10,
        10,
        10
      },
      [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT
    })
    local scrollListBox = W_CTRL.CreateScrollListBox("scrollListBox", passListWidget, passListWidget)
    scrollListBox:SetExtent(320, 482)
    scrollListBox:HideBackground()
    scrollListBox.content:TurnoffOverParent()
    scrollListBox.content:SetTreeTypeIndent(true, 20, 20)
    scrollListBox.content:SetHeight(FONT_SIZE.MIDDLE)
    scrollListBox.content.itemStyle:SetFontSize(FONT_SIZE.LARGE)
    scrollListBox.content:UseChildStyle(true)
    scrollListBox.content.childStyle:SetEllipsis(true)
    scrollListBox.content.childStyle:SetFontSize(FONT_SIZE.MIDDLE)
    scrollListBox.content.childStyle:SetColorByKey("default")
    archePassRegistryWnd.scrollListBox = scrollListBox
    local line = scrollListBox.content:CreateSeparatorImageDrawable(TEXTURE_PATH.DEFAULT, "background")
    line:SetTextureInfo("line_01", "default")
    line:SetWidth(170)
    scrollListBox:SetTreeImage()
    passListWidget:AddBody(scrollListBox)
    return passListWidget
  end
  local rightSectionWidth = 430
  local function CreateArchePassInfoFrame()
    local passInfoWidget = W_MODULE:Create("passInfoWidget", archePassRegistryWnd, W_MODULE.TYPES.TITLE_BOX, {
      title = GetUIText(COMMON_TEXT, "arche_pass_info_title")
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = rightSectionWidth
    })
    function passInfoWidget:OnDeleted()
      archePassRegistryWnd.passInfoWidget = nil
    end
    passInfoWidget:SetDeletedHandler(passInfoWidget.OnDeleted)
    local width = passInfoWidget:GetContentWidth()
    local header = passInfoWidget:CreateChildWidget("emptywidget", "header", 0, false)
    header:SetExtent(width, 80)
    local line = CreateLine(header, "TYPE1")
    line:AddAnchor("BOTTOMLEFT", header, 0, 0)
    line:AddAnchor("BOTTOMRIGHT", header, 0, 0)
    local icon = CreateIconButton("passItemIconFrame", header)
    icon:SetExtent(54, 54)
    icon:AddAnchor("TOPLEFT", header, 0, 10)
    icon:Clickable(false)
    local inset = 10
    local function CreateBadgeFunc(id)
      local badge = W_ICON.CreateTextBadge(id, header, {
        info = {
          name = {
            text = GetUIText(INSTANT_GAME_TEXT, "name"),
            colorKey = "default"
          },
          period = {
            text = GetUIText(COMMON_TEXT, "due_date"),
            colorKey = "default"
          },
          cost = {
            text = GetUIText(STABLER_TEXT, "cost"),
            colorKey = "default"
          }
        },
        minWidth = 56,
        textureKey = "icon_text_bg"
      })
      return badge
    end
    local passNameImg = CreateBadgeFunc("passNameBadge", header)
    passNameImg:Set("name")
    passNameImg:AddAnchor("TOPLEFT", header, icon:GetWidth() + inset, 0)
    local textWidth = width - icon:GetWidth() - passNameImg:GetWidth() - inset * 2
    local passNameLabel = header:CreateChildWidget("label", "passNameLabel", 0, true)
    passNameLabel:AddAnchor("LEFT", passNameImg, "RIGHT", 10, -1)
    passNameLabel:SetExtent(textWidth, FONT_SIZE.MIDDLE)
    passNameLabel.style:SetColorByKey("default")
    passNameLabel.style:SetAlign(ALIGN_LEFT)
    passNameLabel.style:SetEllipsis(true)
    local passPeroidImg = CreateBadgeFunc("passPeroidBadge", header)
    passPeroidImg:Set("period")
    passPeroidImg:AddAnchor("TOPLEFT", passNameImg, "BOTTOMLEFT", 0, 3)
    local passPeriodLabel = header:CreateChildWidget("label", "passPeriodLabel", 0, true)
    passPeriodLabel:AddAnchor("LEFT", passPeroidImg, "RIGHT", 10, 0)
    passPeriodLabel:SetExtent(textWidth, FONT_SIZE.MIDDLE)
    passPeriodLabel.style:SetColorByKey("default")
    passPeriodLabel.style:SetAlign(ALIGN_LEFT)
    passPeriodLabel.style:SetEllipsis(true)
    local passCostImg = CreateBadgeFunc("passCostBadge", header)
    passCostImg:Set("cost")
    passCostImg:AddAnchor("TOPLEFT", passPeroidImg, "BOTTOMLEFT", 0, 3)
    local passCostLabel = header:CreateChildWidget("textbox", "passCostLabel", 0, true)
    passCostLabel:AddAnchor("LEFT", passCostImg, "RIGHT", 10, 0)
    passCostLabel:SetExtent(textWidth, FONT_SIZE.MIDDLE)
    passCostLabel.style:SetColorByKey("default")
    passCostLabel.style:SetAlign(ALIGN_LEFT)
    passCostLabel.style:SetEllipsis(true)
    passInfoWidget:AddBody(header)
    local passDescriptionLabel = passInfoWidget:CreateChildWidget("label", "passDescriptionLabel", 0, true)
    passDescriptionLabel:SetExtent(width, FONT_SIZE.MIDDLE)
    passDescriptionLabel:AddAnchor("TOPLEFT", line, "BOTTOMLEFT", 0, 10)
    passDescriptionLabel.style:SetColorByKey("default")
    passDescriptionLabel.style:SetAlign(ALIGN_LEFT)
    passDescriptionLabel.style:SetEllipsis(true)
    local OnEnter = function(self)
      local str = self:GetText()
      if self.style:GetTextWidth(str) < self:GetWidth() then
        return
      end
      SetTooltip(str, self)
    end
    passDescriptionLabel:SetHandler("OnEnter", OnEnter)
    passInfoWidget:AddBody(passDescriptionLabel)
    function passInfoWidget:SetInfo(info, status)
      if info == nil then
        passNameLabel:SetText("")
        passPeriodLabel:SetText("")
        passCostLabel:SetText("")
        passDescriptionLabel:SetText("")
        icon:SetIconDirectly({icon = nil})
      else
        passNameLabel:SetText(info.name)
        passPeriodLabel:SetText(string.format("%s %02d:%02d", baselibLocale:GetDefaultDateString(info.edYear, info.edMonty, info.edDay), info.edHour, info.edMin))
        passCostLabel:SetText(F_MONEY:GetCostStringByCurrency(info.currencyType, info.currencyValue))
        if status == APS_EXPIRED then
          passDescriptionLabel.style:SetColorByKey("red")
          passDescriptionLabel:SetText(GetCommonText("arche_pass_expired"))
        else
          passDescriptionLabel.style:SetColorByKey("default")
          passDescriptionLabel:SetText(info.description)
        end
        icon:SetIconDirectly({
          icon = info.iconPath
        })
      end
    end
    return passInfoWidget
  end
  local function CreateArchePassRewardFrame()
    local passRewardWidget = W_MODULE:Create("passRewardWidget", archePassRegistryWnd, W_MODULE.TYPES.TITLE_BOX, {
      title = GetUIText(COMMON_TEXT, "arche_pass_reward_info_title")
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.VARIETY_1,
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = rightSectionWidth,
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        10,
        0,
        10,
        0
      }
    })
    local listCtrl = CreateArchePassRewardList("listCtrl", passRewardWidget, false)
    passRewardWidget:AddBody(listCtrl)
    local lastReward = CreateArchePassLastReward("lastReward", passRewardWidget, rightSectionWidth, 55)
    passRewardWidget:AddBody(lastReward, false, {
      {
        myAnchor = "TOP",
        targetAnchor = "BOTTOM",
        x = 0,
        y = 0
      }
    })
    function passRewardWidget:SetInfo(data)
      if data == nil then
        listCtrl:SetInfo(nil)
        lastReward:SetInfo(nil)
      else
        local lastData = data[#data]
        local listCtrlData = data
        table.remove(listCtrlData, #listCtrlData)
        listCtrl:SetInfo(listCtrlData)
        lastReward:SetInfo(lastData)
      end
    end
    return passRewardWidget
  end
  local passListWidget = CreateArchePassListFrame()
  passListWidget:AddAnchor("TOPLEFT", archePassRegistryWnd.titleBar, "BOTTOMLEFT", sideMargin, 0)
  archePassRegistryWnd.passListWidget = passListWidget
  local passInfoWidget = CreateArchePassInfoFrame()
  passInfoWidget:AddAnchor("TOPLEFT", passListWidget, "TOPRIGHT", 5, 0)
  archePassRegistryWnd.passInfoWidget = passInfoWidget
  local passRewardWidget = CreateArchePassRewardFrame()
  passRewardWidget:AddAnchor("TOPLEFT", passInfoWidget, "BOTTOMLEFT", 0, 5)
  archePassRegistryWnd.passRewardWidget = passRewardWidget
  local descriptionLabel = archePassRegistryWnd:CreateChildWidget("textbox", "descriptionLabel", 0, true)
  descriptionLabel:AddAnchor("TOPLEFT", archePassRegistryWnd.passListWidget, "BOTTOMLEFT", 0, 15)
  descriptionLabel:SetExtent(archePassRegistryWnd:GetWidth() - sideMargin * 2, 30)
  descriptionLabel:SetAutoResize(true)
  descriptionLabel.style:SetColorByKey("default")
  descriptionLabel:SetText(GetCommonText("arche_pass_registry_description"))
  local startButton = archePassRegistryWnd:CreateChildWidget("button", "startButton", 0, true)
  startButton:SetText(GetCommonText("squad_info_apply_matching"))
  startButton:SetStyle("text_default")
  startButton:AddAnchor("TOP", descriptionLabel, "BOTTOM", 0, 15)
  parent.startButton = startButton
  local _, height = F_LAYOUT.GetExtentWidgets(archePassRegistryWnd.titleBar, startButton)
  archePassRegistryWnd:SetHeight(height + sideMargin)
  SetArchePassListEventFunction(archePassRegistryWnd)
  return parent
end
