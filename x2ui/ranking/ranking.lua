local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local function CreateRankWindow(id, parent)
  local window = SetViewOfRankWindow(id, parent)
  function window.tab:OnTabChangedProc(selectedIdx)
    window:ActivateContent(selectedIdx)
    F_SOUND.PlayUISound("event_tab_changed_raking", true)
  end
  function window:ShowProc()
    self:ActivateContent()
  end
  local localViewRankKinds = {RK_EXPEDITION_GEAR_SCORE, RK_EXPEDITION_BATTLE_RECORD}
  local function HandleLocalView()
    local toggledIndex
    local allowLocalView = UIParent:GetPermission(UIC_RANK_LOCAL_VIEW)
    for i = 1, #window.contents do
      if window.contents[i]:HasRankKinds(localViewRankKinds) and IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
        window.tab.unselectedButton[i]:Enable(allowLocalView)
        toggledIndex = i
      end
    end
    return allowLocalView, toggledIndex
  end
  function window:ActivateContent(index)
    if index == nil then
      index = self.tab:GetSelectedTab()
    end
    local showLocal, toggledIndex = HandleLocalView()
    if showLocal == false and toggledIndex == index then
      self.tab:SelectTab(1)
      return
    end
    HideRankRewardWindow()
    for i = 1, #self.contents do
      self.contents[i]:Show(i == index)
    end
    self.content = self.contents[index]
    if self.content ~= nil then
      self.content:ActivateRank()
    end
    self:SetHeight(self.content:GetRankTabHeight() + BUTTON_SIZE.TAB_SELECT.HEIGHT + titleMargin + sideMargin + 5)
  end
  function window:LoadContent(loadUpper, loadSnapshot)
    local index = self.tab:GetSelectedTab()
    HideRankRewardWindow()
    for i = 1, #self.contents do
      self.contents[i]:Show(i == index)
    end
    self.content = self.contents[index]
    self.content:LoadRankData(loadUpper, loadSnapshot)
  end
  function window:Lock(lock)
    for i = 1, #window.tab.unselectedButton do
      self.tab.unselectedButton[i]:Enable(not lock)
    end
    window.content:Lock(lock)
  end
  local function OnSeasonButtonClick(self)
    if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
      SetDataMode(constants.RANK_DATA_MODE_PRESEASON)
      self:SetText(GetUIText(COMMON_TEXT, "go_back"))
      window:Lock(true)
    else
      SetDataMode(constants.RANK_DATA_MODE_CURRENT)
      self:SetText(locale.ranking.preseasonRank)
      window:Lock(false)
    end
    window:ActivateContent()
    local function IsEnableAfterSec()
      local info = window.content:GetCurrentRankInfo()
      return X2Rank:HasRankReward(info.rankType, info.divisionId)
    end
    DisableForSeconds(self, 1, IsEnableAfterSec)
  end
  ButtonOnClickHandler(window.seasonButton, OnSeasonButtonClick)
  local events = {
    RANK_SNAPSHOTS = function(rankType, divisionId)
      local info = window.content:GetCurrentRankInfo()
      if info.rankType == rankType and info.divisionId == divisionId and IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
        window:LoadContent(true, true)
      end
    end,
    RANK_REWARD_SNAPSHOTS = function(rankType, divisionId)
      local info = window.content:GetCurrentRankInfo()
      if info.rankType == rankType and info.divisionId == divisionId and IsDataMode(constants.RANK_DATA_MODE_PRESEASON) then
        window:LoadContent(true, true)
      end
    end,
    RANK_PERSONAL_DATA = function()
      if IsDataMode(constants.RANK_DATA_MODE_CURRENT) then
        window:LoadContent(true, false)
      end
    end,
    RANK_RANKER_APPEARANCE = function(charID)
      ShowTargetEquippedItemWnd()
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end, false)
  RegistUIEvent(window, events)
  return window
end
local rankWindow, rewardWnd
if X2Player:GetFeatureSet().ranking then
  rankWindow = CreateRankWindow("rankWindow", "UIParent")
  rankWindow:Show(false)
  rankWindow:AddAnchor("CENTER", "UIParent", 0, 0)
  rewardWnd = CreateRewardWindow("rewardWnd", rankWindow)
  rewardWnd:Show(false)
  rewardWnd:AddAnchor("CENTER", "UIParent", 0, 0)
end
local function ToggleRankWindow(show)
  if rankWindow == nil then
    return
  end
  if show ~= nil then
    rankWindow:Show(show)
  else
    rankWindow:Show(not rankWindow:IsVisible())
  end
end
ADDON:RegisterContentTriggerFunc(UIC_RANK, ToggleRankWindow)
function GetRankRewardWindow()
  return rewardWnd
end
function HideRankRewardWindow()
  rewardWnd:Show(false)
end
function RankDevTest()
  local rankInfo = X2Rank:GetAllRanks()
  UIParent:DevLog(string.format("fisrt %d", #rankInfo))
  UIParent:DevLog(string.format("second %d", #rankInfo[1]))
  UIParent:DevLog(DumpTable(rankInfo))
end
