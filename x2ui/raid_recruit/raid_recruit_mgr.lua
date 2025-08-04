function ShowRaidRecruit(parent)
  local wnd = SetViewOfRaidRecruit(parent)
  wnd.typeList = X2Team:GetRaidRecruitTypeList()
  local function RefreshSubTypeList()
    local checkedTypeList = {}
    for i = 1, #wnd.recruitTypeOptWnd.interestChks do
      local check = wnd.recruitTypeOptWnd.interestChks[i]
      if check:GetChecked() then
        table.insert(checkedTypeList, wnd.typeList[i].type)
      end
    end
    local subTypeList = X2Team:GetRaidRecruitSubTypeList(checkedTypeList, false)
    local datas = {}
    local firstData = {
      text = GetCommonText("all"),
      value = 0,
      color = F_COLOR.GetColor("default"),
      disableColor = F_COLOR.GetColor("gray"),
      enable = true,
      useColor = true
    }
    table.insert(datas, firstData)
    for i = 1, #subTypeList do
      local data = {
        text = subTypeList[i].name,
        value = subTypeList[i].subType
      }
      table.insert(datas, data)
    end
    wnd.subTypeComboBox:AppendItems(datas)
  end
  local function RefreshTypeIcon()
    for i = 1, #wnd.recruitTypeOptWnd.interestChks do
      local check = wnd.recruitTypeOptWnd.interestChks[i]
      wnd.typeIcon[i]:SetDisable(not check:GetChecked())
    end
  end
  local function UpdateFilterItems()
    RefreshSubTypeList()
    RefreshTypeIcon()
  end
  local function Init()
    for i = 1, #wnd.recruitTypeOptWnd.interestChks do
      local check = wnd.recruitTypeOptWnd.interestChks[i]
      check:SetChecked(true)
    end
    UpdateFilterItems()
    X2Team:RaidRecruitList()
    wnd.buttonSet:UpdateButton("recruit", {
      [W_MODULE.ATTRIBUTE.ENABLE] = not X2Team:HasMyTeamRecruit() and not X2Team:IsSiegeRaidTeam()
    })
  end
  local function CheckBtnCheckChagnedProc(checked)
    UpdateFilterItems()
  end
  for i = 1, #wnd.recruitTypeOptWnd.interestChks do
    local check = wnd.recruitTypeOptWnd.interestChks[i]
    check.CheckBtnCheckChagnedProc = CheckBtnCheckChagnedProc
  end
  function wnd:ShowProc()
    Init()
  end
  local OnHide = function(self)
    if self.recruitTypeOptWnd then
      self.recruitTypeOptWnd:Show(false)
    end
    if self.applicantListWnd then
      self.applicantListWnd:Show(false)
    end
  end
  wnd:SetHandler("OnHide", OnHide)
  local function OnUpdate()
    local enable = X2Team:CheckCoolTimerByTimerType(RAID_TEAM_RECRUIT_LIST_REQ)
    wnd.searchButton:Enable(enable)
    wnd.initButton:Enable(enable)
    wnd.refreshButton:Enable(enable)
  end
  wnd:SetHandler("OnUpdate", OnUpdate)
  local function UpdateData()
    local recruitSubType = 0
    local checkedTypeList = {}
    for i = 1, #wnd.recruitTypeOptWnd.interestChks do
      local check = wnd.recruitTypeOptWnd.interestChks[i]
      if check:GetChecked() then
        table.insert(checkedTypeList, wnd.typeList[i].type)
      end
    end
    local info = wnd.subTypeComboBox:GetSelectedInfo()
    if info ~= nil then
      recruitSubType = info.value
    end
    local list = wnd.recruitList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = X2Team:RaidRecruitSeachList(checkedTypeList, recruitSubType)
    })
    wnd.buttonSet:UpdateButton("recruit", {
      [W_MODULE.ATTRIBUTE.ENABLE] = not X2Team:HasMyTeamRecruit() and not X2Team:IsSiegeRaidTeam()
    })
  end
  function wnd.searchButton:OnClick()
    UpdateData()
  end
  wnd.searchButton:SetHandler("OnClick", wnd.searchButton.OnClick)
  function wnd.initButton:OnClick()
    Init()
  end
  wnd.initButton:SetHandler("OnClick", wnd.initButton.OnClick)
  function wnd.recruitTypeButton:OnClick()
    wnd.recruitTypeOptWnd:Show(wnd.recruitTypeOptWnd:IsVisible() == false)
  end
  wnd.recruitTypeButton:SetHandler("OnClick", wnd.recruitTypeButton.OnClick)
  function wnd.refreshButton:OnClick()
    Init()
  end
  wnd.refreshButton:SetHandler("OnClick", wnd.refreshButton.OnClick)
  wnd.buttonSet:UpdateButton("applicantList", {
    clickFunc = function()
      if wnd.applicantListWnd == nil then
        wnd.applicantListWnd = CreateRaidApplicantList(wnd)
      end
      wnd.applicantListWnd:Show(true)
    end
  })
  local events = {
    CONVERT_TO_RAID_TEAM = function()
      Init()
    end,
    TEAM_MEMBERS_CHANGED = function()
      Init()
    end,
    LEFT_LOADING = function()
      wnd:Show(false)
    end,
    RAID_RECRUIT_LIST = function(data)
      UpdateData()
      if data.recruiter == true or data.subRecruiter == true then
        wnd.buttonSet:UpdateButton("recruit", {
          [W_MODULE.ATTRIBUTE.ENABLE] = false
        })
        wnd.buttonSet:UpdateButton("applicantList", {
          [W_MODULE.ATTRIBUTE.ENABLE] = true
        })
      else
        wnd.buttonSet:UpdateButton("recruit", {
          [W_MODULE.ATTRIBUTE.ENABLE] = true
        })
        wnd.buttonSet:UpdateButton("applicantList", {
          [W_MODULE.ATTRIBUTE.ENABLE] = false
        })
      end
      if X2Team:HasMyTeamRecruit() then
        wnd.buttonSet:UpdateButton("recruit", {
          [W_MODULE.ATTRIBUTE.ENABLE] = false
        })
      end
    end,
    RAID_RECRUIT_HUD = function(data)
      if #data > 0 then
        ShowRaidRecruitAlarm(true)
      else
        ShowRaidRecruitAlarm(false)
      end
    end,
    RAID_RECRUIT_DETAIL = function(data)
      if X2BattleField:IsInInstantGame() then
        return
      end
      ShowRaidJoiningDialog(wnd, data)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  return wnd
end
RaidRecruit = ShowRaidRecruit("UIParent")
function ToggleRaidRecruit(show)
  if show == nil then
    show = not RaidRecruit:IsVisible()
  end
  RaidRecruit:Show(show)
end
ADDON:RegisterContentTriggerFunc(UIC_RAID_RECRUIT, ToggleRaidRecruit)
