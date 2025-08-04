ARCHE_PASS_LIST_INFO = {LIST_ROW_COUNT = 5, COLUMN_HEIGHT = 33}
local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local LIST_ROW_COUNT = ARCHE_PASS_LIST_INFO.LIST_ROW_COUNT
local COLUMN_HEIGHT = ARCHE_PASS_LIST_INFO.COLUMN_HEIGHT
function CreateArchePassWnd(parent)
  parent.isArchePassWnd = true
  local CreateMyArchePassFrame = function(parent)
    local myPassInfoWnd = parent:CreateChildWidget("emptyWidget", "myPassInfoWnd", 0, true)
    myPassInfoWnd:Show(true)
    myPassInfoWnd:SetExtent(860, 61)
    myPassInfoWnd:AddAnchor("TOP", parent, "TOP", 0, 5)
    parent.myPassInfoWnd = myPassInfoWnd
    local myPassInfoBg = CreateContentBackground(myPassInfoWnd, "TYPE2", "brown")
    myPassInfoBg:AddAnchor("TOPLEFT", myPassInfoWnd, 0, 0)
    myPassInfoBg:AddAnchor("BOTTOMRIGHT", myPassInfoWnd, 0, 0)
    local myPassItemIconFrame = CreateIconButton("myPassItemIconFrame", parent)
    myPassItemIconFrame:SetExtent(44, 44)
    myPassItemIconFrame:AddAnchor("LEFT", myPassInfoWnd, 15, 0)
    local myPassItemIcon = parent:CreateIconDrawable("overlay")
    myPassItemIcon:SetExtent(40, 40)
    myPassItemIcon:AddAnchor("TOPLEFT", myPassItemIconFrame, 2, 2)
    parent.myPassItemIcon = myPassItemIcon
    local function CreateBadgeFunc(id)
      local badge = W_ICON.CreateTextBadge(id, parent, {
        info = {
          name = {
            text = GetUIText(INSTANT_GAME_TEXT, "name"),
            colorKey = "default"
          },
          period = {
            text = GetUIText(COMMON_TEXT, "due_date"),
            colorKey = "default"
          }
        },
        minWidth = 56,
        textureKey = "icon_text_bg"
      })
      return badge
    end
    local myPassNameImg = CreateBadgeFunc("name")
    myPassNameImg:Set("name")
    myPassNameImg:AddAnchor("TOPLEFT", myPassItemIcon, 65, -3)
    local myPassPeroidImg = CreateBadgeFunc("period")
    myPassPeroidImg:Set("period")
    myPassPeroidImg:AddAnchor("TOPLEFT", myPassItemIcon, 65, 21)
    local myPassNameLabel = parent:CreateChildWidget("textbox", "myPassNameLabel", 0, true)
    myPassNameLabel:AddAnchor("LEFT", myPassNameImg, "RIGHT", 10, 0)
    myPassNameLabel:SetExtent(600 - myPassNameImg:GetWidth() - 20, FONT_SIZE.MIDDLE)
    myPassNameLabel.style:SetColorByKey("default")
    myPassNameLabel.style:SetAlign(ALIGN_LEFT)
    myPassNameLabel.style:SetEllipsis(true)
    parent.myPassNameLabel = myPassNameLabel
    local myPassPeriodLabel = parent:CreateChildWidget("textbox", "myPassPeriodLabel", 0, true)
    myPassPeriodLabel:AddAnchor("LEFT", myPassPeroidImg, "RIGHT", 10, 0)
    myPassPeriodLabel:SetExtent(600 - myPassPeroidImg:GetWidth() - 20, FONT_SIZE.MIDDLE)
    myPassPeriodLabel.style:SetColorByKey("default")
    myPassPeriodLabel.style:SetAlign(ALIGN_LEFT)
    myPassPeriodLabel.style:SetEllipsis(true)
    parent.myPassPeriodLabel = myPassPeriodLabel
    local myPassEmptyLabel = parent:CreateChildWidget("textbox", "myPassEmptyLabel", 0, true)
    myPassEmptyLabel:AddAnchor("LEFT", myPassPeroidImg, "RIGHT", 10, -13)
    myPassEmptyLabel:SetExtent(600 - myPassPeroidImg:GetWidth() - 7, FONT_SIZE.MIDDLE)
    myPassEmptyLabel.style:SetColorByKey("default")
    myPassEmptyLabel.style:SetAlign(ALIGN_LEFT)
    myPassEmptyLabel.style:SetEllipsis(true)
    myPassEmptyLabel:SetText(GetCommonText("arche_pass_empty_pass"))
    parent.myPassEmptyLabel = myPassEmptyLabel
    local myPassRemoveButton = parent:CreateChildWidget("button", "myPassRemoveButton", 0, true)
    myPassRemoveButton:SetText(GetUIText(COMMON_TEXT, "arche_pass_remove"))
    myPassRemoveButton:SetStyle("text_default")
    myPassRemoveButton:AddAnchor("RIGHT", myPassInfoWnd, -15, 0)
    parent.myPassRemoveButton = myPassRemoveButton
    myPassRemoveButton:Show(false)
    local myPassChangeButton = parent:CreateChildWidget("button", "myPassChangeButton", 0, true)
    myPassChangeButton:SetText(GetUIText(COMMON_TEXT, "arche_pass_add_change"))
    myPassChangeButton:SetStyle("text_default")
    myPassChangeButton:AddAnchor("RIGHT", myPassInfoWnd, -15, 0)
    local tierDeco = parent:CreateDrawable("ui/eventcenter/archepass.dds", "bg_level", "artwork")
    tierDeco:AddAnchor("TOPLEFT", myPassInfoWnd, 0, myPassInfoWnd:GetHeight())
    local myTierLabel = parent:CreateChildWidget("label", "myTierLabel", 0, true)
    myTierLabel:AddAnchor("TOPLEFT", tierDeco, 14, 11)
    myTierLabel:SetExtent(50, 33)
    myTierLabel.style:SetFontSize(33)
    myTierLabel.style:SetColorByKey("default")
    parent.myTierLabel = myTierLabel
    local myPassPointBar = W_BAR.CreateArchePassBar("myPassPointBar", parent)
    myPassPointBar:AddAnchor("LEFT", myTierLabel, myTierLabel:GetWidth() + 15, 0)
    myPassPointBar:SetExtent(760, 14)
    parent.myPassPointBar = myPassPointBar
    local line = CreateLine(myPassInfoWnd, "TYPE1")
    line:AddAnchor("TOPLEFT", myPassInfoWnd, "BOTTOMLEFT", 0, 55)
    line:AddAnchor("TOPRIGHT", myPassInfoWnd, "BOTTOMRIGHT", 0, 50)
    function myPassChangeButton:OnClick(arg)
      if arg == "LeftButton" then
        if parent.archePassRegistryWnd == nil then
          CreateArchePassRegistryWnd(parent)
        end
        if parent.archePassRegistryWnd:IsVisible() == false then
          parent.archePassRegistryWnd:Show(true)
        else
          parent.archePassRegistryWnd:Show(false)
        end
      end
    end
    myPassChangeButton:SetHandler("OnClick", myPassChangeButton.OnClick)
  end
  local function CreateMyArchePassRewardFrame(parent)
    local myPassRewardWnd = parent:CreateChildWidget("emptyWidget", "myPassRewardWnd", 0, true)
    myPassRewardWnd:Show(true)
    myPassRewardWnd:SetExtent(413, 325)
    myPassRewardWnd:AddAnchor("TOPLEFT", parent, 0, 133)
    parent.myPassRewardWnd = myPassRewardWnd
    local myPassEmptyRewardBg = CreateContentBackground(parent, "TYPE2", "brown")
    myPassEmptyRewardBg:AddAnchor("TOPLEFT", myPassRewardWnd, 0, 0)
    myPassEmptyRewardBg:AddAnchor("BOTTOMRIGHT", myPassRewardWnd, 0, 0)
    parent.myPassEmptyRewardBg = myPassEmptyRewardBg
    local myPassEmptyRewardLabel = parent:CreateChildWidget("textbox", "myPassEmptyRewardLabel", 0, true)
    myPassEmptyRewardLabel:AddAnchor("TOPLEFT", myPassRewardWnd, 0, 0)
    myPassEmptyRewardLabel:AddAnchor("BOTTOMRIGHT", myPassRewardWnd, 0, 0)
    myPassEmptyRewardLabel.style:SetColorByKey("default")
    myPassEmptyRewardLabel:SetText(GetCommonText("arche_pass_empty_pass_message"))
    parent.myPassEmptyRewardLabel = myPassEmptyRewardLabel
    local myPassRewardListWnd = W_CTRL.CreateScrollListCtrl("listWnd", parent)
    myPassRewardListWnd:SetExtent(405, 272)
    myPassRewardListWnd:AddAnchor("TOPLEFT", myPassRewardWnd, 0, 0)
    parent.myPassRewardListWnd = myPassRewardListWnd
    local TierLayoutSetFunc = function(frame, rowIndex, colIndex, subItem)
      local tier = subItem:CreateChildWidget("label", "tier", 0, true)
      tier.style:SetColorByKey("default")
      tier:AddAnchor("CENTER", subItem, -1, 1)
      local line = DrawItemUnderLine(subItem, "overlay")
      line:AddAnchor("TOPLEFT", subItem, "BOTTOMLEFT", 5, 0)
      line:AddAnchor("TOPRIGHT", subItem, "BOTTOMRIGHT", 285, 0)
      line:SetVisible(false)
      subItem.line = line
    end
    local TierDataSetFunc = function(subItem, data, setValue)
      if setValue then
        subItem.tier:SetText(tostring(data.tier))
        if subItem.line ~= nil then
          subItem.line:Show(true)
        end
      else
        subItem.tier:SetText("")
        if subItem.line ~= nil then
          subItem.line:Show(false)
        end
      end
    end
    local RewardItemLayoutSetFunc = function(frame, rowIndex, colIndex, subItem)
      local rewardItemButton = CreateIconButton("rewardItemButton", subItem)
      rewardItemButton:AddAnchor("CENTER", subItem, -1, 1)
    end
    local RewardItemDataSetFunc = function(subItem, data, setValue)
      if setValue then
        subItem.rewardItemButton:SetInfo(data.rewardItemInfo)
        subItem.rewardItemButton:SetStack(data.rewardItemCount)
        subItem.rewardItemButton:Show(true)
        if data.tier <= data.lastRewardTier then
          subItem.rewardItemButton:SetAlpha(4603579539098121011)
          subItem.rewardItemButton:Enable(false)
        else
          subItem.rewardItemButton:SetAlpha(1)
          subItem.rewardItemButton:Enable(data.tier == data.nextRewardTier)
        end
        local function RewardButtonOnClick()
          if subItem.rewardItemButton:GetAlpha() == 1 and subItem.rewardItemButton:IsEnabled() == true then
            X2ArchePass:GetMyArchePassReward(data.tier, false)
          end
        end
        ButtonOnClickHandler(subItem.rewardItemButton, RewardButtonOnClick)
      else
        subItem.rewardItemButton:Init()
        subItem.rewardItemButton:Show(false)
      end
    end
    local PremiumRewardItemLayoutSetFunc = function(frame, rowIndex, colIndex, subItem)
      local rewardItemButton = CreateIconButton("rewardItemButton", subItem)
      rewardItemButton:AddAnchor("CENTER", subItem, -1, 1)
    end
    local PremiumRewardItemDataSetFunc = function(subItem, data, setValue)
      if setValue then
        subItem.rewardItemButton:SetInfo(data.premiumRewardItemInfo)
        subItem.rewardItemButton:SetStack(data.premiumRewardItemCount)
        subItem.rewardItemButton:Show(true)
        if data.tier <= data.lastPrimiumRewardTier then
          subItem.rewardItemButton:SetAlpha(4603579539098121011)
          subItem.rewardItemButton:Enable(false)
        else
          subItem.rewardItemButton:SetAlpha(1)
          subItem.rewardItemButton:Enable(data.premium and data.tier == data.nextPremiumRewardTier)
        end
        local function RewardButtonOnClick()
          if subItem.rewardItemButton:GetAlpha() == 1 and subItem.rewardItemButton:IsEnabled() == true then
            X2ArchePass:GetMyArchePassReward(data.tier, true)
          end
        end
        ButtonOnClickHandler(subItem.rewardItemButton, RewardButtonOnClick)
      else
        subItem.rewardItemButton:Init()
        subItem.rewardItemButton:Show(false)
      end
    end
    myPassRewardListWnd:InsertColumn(GetCommonText("arche_pass_tier_info"), 95, LCCIT_STRING, TierDataSetFunc, nil, nil, TierLayoutSetFunc)
    myPassRewardListWnd:InsertColumn(GetCommonText("arche_pass_normal_reward"), 145, LCCIT_WINDOW, RewardItemDataSetFunc, nil, nil, RewardItemLayoutSetFunc)
    myPassRewardListWnd:InsertColumn(GetCommonText("arche_pass_premium_reward"), 145, LCCIT_WINDOW, PremiumRewardItemDataSetFunc, nil, nil, PremiumRewardItemLayoutSetFunc)
    myPassRewardListWnd:InsertRows(LIST_ROW_COUNT, false)
    myPassRewardListWnd.listCtrl:DisuseSorting()
    DrawListCtrlUnderLine(myPassRewardListWnd.listCtrl, COLUMN_HEIGHT - 2)
    local columnBg = myPassRewardListWnd:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg", "background")
    columnBg:SetTextureColor("alpha40")
    columnBg:AddAnchor("TOPLEFT", myPassRewardListWnd.listCtrl.column[1], 0, 0)
    columnBg:AddAnchor("BOTTOMRIGHT", myPassRewardListWnd.listCtrl.column[3], 27, 0)
    local listBg = myPassRewardListWnd:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg", "background")
    listBg:SetTextureColor("bg_02")
    listBg:AddAnchor("TOPLEFT", myPassRewardListWnd.listCtrl, 0, myPassRewardListWnd.listCtrl.column[1]:GetHeight())
    listBg:AddAnchor("BOTTOMRIGHT", myPassRewardListWnd.listCtrl.column[3], 25, myPassRewardListWnd:GetHeight() - myPassRewardListWnd.listCtrl.column[1]:GetHeight())
    local premiumListBg = myPassRewardListWnd:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg_crop", "background")
    premiumListBg:SetTextureColor("alpha10")
    premiumListBg:AddAnchor("TOPLEFT", myPassRewardListWnd.listCtrl.column[3], 0, myPassRewardListWnd.listCtrl.column[1]:GetHeight())
    premiumListBg:AddAnchor("BOTTOMRIGHT", myPassRewardListWnd.listCtrl.column[3], 25, myPassRewardListWnd:GetHeight() - myPassRewardListWnd.listCtrl.column[1]:GetHeight())
    local premiumListEffectBg = myPassRewardListWnd:CreateDrawable("ui/eventcenter/archepass.dds", "bg_effect", "background")
    premiumListEffectBg:AddAnchor("TOPLEFT", myPassRewardListWnd.listCtrl.column[3], 0, myPassRewardListWnd.listCtrl.column[1]:GetHeight() + 5)
    premiumListEffectBg:AddAnchor("BOTTOMRIGHT", myPassRewardListWnd.listCtrl.column[3], 0, myPassRewardListWnd.listCtrl:GetHeight() - myPassRewardListWnd.listCtrl.column[1]:GetHeight() - 5)
    for i = 1, #myPassRewardListWnd.listCtrl.column do
      DrawListCtrlColumnSperatorLine(myPassRewardListWnd.listCtrl.column[i], #myPassRewardListWnd.listCtrl.column, i)
    end
    local lastRewardBg = myPassRewardWnd:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg", "background")
    lastRewardBg:SetTextureColor("orange")
    lastRewardBg:AddAnchor("TOPLEFT", myPassRewardListWnd, 0, myPassRewardListWnd:GetHeight() + 5)
    lastRewardBg:AddAnchor("BOTTOMRIGHT", myPassRewardWnd, 0, 0)
    local lastPremiumRewardBg = myPassRewardWnd:CreateDrawable("ui/eventcenter/archepass.dds", "bg_effect_final", "background")
    lastPremiumRewardBg:AddAnchor("TOPLEFT", myPassRewardListWnd, 239, myPassRewardListWnd:GetHeight() + 5)
    lastPremiumRewardBg:AddAnchor("BOTTOMRIGHT", myPassRewardWnd, 0, 0)
    local lastRewardLabel = myPassRewardWnd:CreateChildWidget("label", "lastRewardLabel", 0, true)
    lastRewardLabel:AddAnchor("LEFT", lastRewardBg, 10, 0)
    lastRewardLabel:SetExtent(100, FONT_SIZE.MIDDLE)
    lastRewardLabel.style:SetColorByKey("default")
    lastRewardLabel:SetText(GetUIText(COMMON_TEXT, "arche_pass_last_reward"))
    local lastRewardButton = CreateIconButton("lastRewardButton", myPassRewardWnd)
    lastRewardButton:AddAnchor("TOPLEFT", lastRewardBg, 146, 2)
    parent.lastRewardButton = lastRewardButton
    local lastPremiumRewardButton = CreateIconButton("lastPremiumRewardButton", myPassRewardWnd)
    lastPremiumRewardButton:AddAnchor("TOPLEFT", lastPremiumRewardBg, 53, 2)
    parent.lastPremiumRewardButton = lastPremiumRewardButton
    local changePremiumButton = parent:CreateChildWidget("button", "changePremiumButton", 0, true)
    changePremiumButton:SetText(GetCommonText("arche_pass_premium"))
    changePremiumButton:SetStyle("text_default")
    changePremiumButton:AddAnchor("TOP", lastPremiumRewardButton, "BOTTOM", 0, 10)
    parent.changePremiumButton = changePremiumButton
    local completeButton = parent:CreateChildWidget("button", "completeButton", 0, true)
    completeButton:SetText(GetCommonText("complete"))
    completeButton:SetStyle("text_default")
    completeButton:AddAnchor("TOP", lastRewardButton, "BOTTOM", 0, 10)
    parent.completeButton = completeButton
    local buttonTable = {changePremiumButton, completeButton}
    AdjustBtnLongestTextWidth(buttonTable)
  end
  local CreateMyArchePassMissionFrame = function(parent)
    local missionWnd = parent:CreateChildWidget("emptyWidget", "missionWnd", 0, true)
    missionWnd:Show(true)
    missionWnd:SetExtent(433, 325)
    missionWnd:AddAnchor("TOPRIGHT", parent, 0, 133)
    parent.missionWnd = missionWnd
    local assignList = CreateCommonTodayAssignmentListWnd("assignList", parent, parent.myPassRewardWnd, TADT_ARCHE_PASS)
    local function UpdateBottomFunc(todayType)
      local updateInfo = {
        changeStr = "",
        completeStr = "",
        changeBtnState = false,
        autoAcceptBtnState = false
      }
      local curCompleteCnt, maxCompleteCnt = X2ArchePass:GetMissionCompleteCount()
      local curChangeCnt, maxChangeCnt = X2ArchePass:GetMissionChangeCount()
      updateInfo.changeStr = GetCommonText("today_assignment_reset_count", curChangeCnt, maxChangeCnt)
      updateInfo.completeStr = GetCommonText("arche_pass_daily_complete_count", curCompleteCnt, maxCompleteCnt)
      updateInfo.changeBtnState = curChangeCnt < maxChangeCnt and true or false
      updateInfo.autoAcceptBtnState = X2Achievement:IsPossibleTodayAssignmentAllAccept(todayType)
      assignList:UpdateBottomInfo(updateInfo)
    end
    assignList.listWnd:RegistBottomUpdateFunc(UpdateBottomFunc)
    local function ChangeButtonFunc(todayType)
      if parent.changeObjectWnd == nil then
        parent.changeObjectWnd = CreateChangeObjectWnd("changeObjectWnd", parent, todayType)
        function parent.changeObjectWnd:OnDeleted()
          parent.changeObjectWnd = nil
        end
        parent.changeObjectWnd:SetDeletedHandler(parent.changeObjectWnd.OnDeleted)
      end
      parent.changeObjectWnd:Show(true)
    end
    assignList.listWnd:RegistButtonSetFunc(ChangeButtonFunc, nil)
    function parent:ToggleWithQuest(qType)
      assignList:ToggleWithQuest(qType, TADT_ARCHE_PASS)
    end
    function parent:Update(force)
      if force == true or parent:IsVisible() == true then
        assignList:Update()
      end
    end
  end
  CreateMyArchePassFrame(parent)
  CreateMyArchePassRewardFrame(parent)
  CreateMyArchePassMissionFrame(parent)
  SetArchePassEventFunction(parent)
  parent:Update()
end
