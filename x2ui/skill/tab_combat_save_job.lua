local savedAbilList, selectedIndex
local usableCount = 0
local controls = {}
local GetAbilCategoryName = function(name)
  if name == "predator" or name == "trooper" then
    return nil
  end
  return locale.common.abilityNameWithStr(name)
end
local IsValidAbil = function(abilNum)
  return abilNum > ABILITY_GENERAL and abilNum < COMBAT_ABILITY_MAX
end
local function IsExistSavedJob(index)
  if index < MAX_ABILITY_SET_SLOTS + 1 and index > usableCount then
    return nil
  end
  if savedAbilList then
    local savedAbility = savedAbilList[index]
    return savedAbility and (IsValidAbil(savedAbility[1]) or IsValidAbil(savedAbility[2]) or IsValidAbil(savedAbility[3]))
  end
  return false
end
local function GetNowUseSlotCount()
  local validJobCnt = 0
  for i = 1, usableCount do
    if IsExistSavedJob(i) then
      validJobCnt = validJobCnt + 1
    end
  end
  return validJobCnt
end
local function UseAllMaxSaveSlot()
  return GetNowUseSlotCount() == MAX_ABILITY_SET_SLOTS
end
local function UseAllUsableSlot()
  return usableCount > 0 and MAX_ABILITY_SET_SLOTS > usableCount and GetNowUseSlotCount() == usableCount
end
local function GetValidAbilCount(abils)
  local total = 0
  for i = 1, 3 do
    if IsValidAbil(abils[i]) then
      total = total + 1
    end
  end
  return total
end
local function GetJobName(abils)
  local newJobName = F_UNIT.GetCombinedAbilityName(abils[1], abils[2], abils[3])
  local abilName = GetAbilCategoryName(X2Ability:GetAbilityStr(abils[1])) or ""
  local abil2Name = GetAbilCategoryName(X2Ability:GetAbilityStr(abils[2])) or ""
  local abil3Name = GetAbilCategoryName(X2Ability:GetAbilityStr(abils[3])) or ""
  if abil2Name then
    abilName = string.format("%s, %s", abilName, abil2Name)
  end
  if abil3Name then
    abilName = string.format("%s, %s", abilName, abil3Name)
  end
  abilName = string.format("%s - %s", newJobName, abilName)
  return abilName
end
local function ActiveSavedAbilitiesDialogHandler(dialogWnd)
  dialogWnd:SetTitle(GetCommonText("change_abilities"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "change_saved_job_confirm_msg", GetJobName(savedAbilList[selectedIndex]))
  }
  dialogWnd:RegisterStack(W_MODULE:Create("textbox", dialogWnd, W_MODULE.TYPES.TEXTBOX, textData))
  local usedFreeCnt, maxFreeCnt = X2Ability:GetAbilitySetFreeActivationCountInfo()
  local isRemainFreeCount = not (maxFreeCnt <= usedFreeCnt)
  if isRemainFreeCount then
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ability_set_free_count", tostring(usedFreeCnt), tostring(maxFreeCnt))
    }
    dialogWnd:RegisterStack(W_MODULE:Create("freeCount", dialogWnd, W_MODULE.TYPES.TEXTBOX, textData))
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("ability_set_free_count_info")
    }
    dialogWnd:RegisterStack(W_MODULE:Create("warning", dialogWnd, W_MODULE.TYPES.TEXTBOX, textData))
  else
    local data = {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.abilitySetChange,
      [W_MODULE.ATTRIBUTE.VALUE] = X2Ability:GetAbilitySetChangeCost()
    }
    dialogWnd:RegisterStack(W_MODULE:Create("cost", dialogWnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data))
  end
  function dialogWnd:OkProc()
    X2Ability:ActiveAbilitySet(selectedIndex - 1)
  end
end
local function DeleteSavedAbilitiesDialogHandler(dialogWnd)
  dialogWnd:SetTitle(GetCommonText("delete_saved_job_title"))
  local textData = {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "delete_saved_job_confirm_msg", GetJobName(savedAbilList[selectedIndex]))
  }
  dialogWnd:RegisterStack(W_MODULE:Create("textbox", dialogWnd, W_MODULE.TYPES.TEXTBOX, textData))
  function dialogWnd:OkProc()
    X2Ability:DeleteAbilitySet(selectedIndex - 1)
  end
end
local function UpdatePreviewSkillSlots(skillWnd, abils, isSelectCurrentJob)
  if not isSelectCurrentJob then
    skillWnd.savedSkills = X2Ability:GetSavedSkillSet(selectedIndex)
    skillWnd.savedPassiveBuffs = X2Ability:GetSavedPassiveBuffSet(selectedIndex)
  else
    skillWnd.savedSkills = nil
    skillWnd.savedPassiveBuffs = nil
  end
  for i = 1, 3 do
    local combatSkillList = skillWnd.children[i]
    if IsValidAbil(abils[i]) then
      X2Ability:SetAbilityToView(i, abils[i])
      if isSelectCurrentJob then
        combatSkillList:Update()
      else
        combatSkillList:UpdateSavedSkillSetPreview(selectedIndex)
      end
    else
      X2Ability:SetAbilityToView(i, ABILITY_MAX)
      combatSkillList:Update(selectedIndex)
    end
  end
  if skillWnd.UpdateJobName then
    skillWnd:UpdateJobName()
    if isSelectCurrentJob then
      skillWnd:UpdateSkillPoint()
    else
      skillWnd:UpdateSkillPoint(selectedIndex)
    end
  end
end
local function SetEventHandlersBottomPannel(pannel, infoPreviewLabel)
  local jobListCombo = pannel.jobListCombo
  local saveDeleteBtn = pannel.saveDeleteBtn
  local applyBtn = pannel.applyBtn
  local guide = pannel.guide
  local expandBtn = pannel.expandBtn
  local saveDeleteBtnTooltipMsg
  function jobListCombo:SelectedProc(selIndex)
    selectedIndex = selIndex
    local selectedAbils
    local currentJobIndex = X2Ability:GetIndexCurrentJobInSavedJobList()
    if currentJobIndex == nil then
      currentJobIndex = -1
    end
    X2Ability:SelectAbilitySetIndex(selectedIndex, currentJobIndex)
    local info = self:GetSelectedInfo()
    local selectedString = info.text
    local selectedJobNotInJobList = selectedString == GetCommonText("current_use")
    local selectedEmptySlot = not IsExistSavedJob(selectedIndex)
    local curMyAbilInfo = X2Unit:GetTargetAbilityTemplates("player")
    local curMyAbilIndexes = {
      curMyAbilInfo[1].index,
      curMyAbilInfo[2].index,
      curMyAbilInfo[3].index
    }
    if selectedJobNotInJobList then
      selectedAbils = curMyAbilIndexes
      jobListCombo:SetText(GetJobName(selectedAbils))
    else
      jobListCombo:SetText(selectedString)
    end
    if selectedEmptySlot or selectedJobNotInJobList then
      selectedAbils = curMyAbilIndexes
    else
      selectedAbils = savedAbilList[selectedIndex]
    end
    local isSelectCurrentJob = currentJobIndex + 1 == selectedIndex or selectedJobNotInJobList or selectedEmptySlot
    UpdatePreviewSkillSlots(pannel:GetParent(), selectedAbils, isSelectCurrentJob)
    local isAllExpand = usableCount == MAX_ABILITY_SET_SLOTS
    infoPreviewLabel:Show(not isSelectCurrentJob)
    applyBtn:Enable(not isSelectCurrentJob)
    expandBtn:Enable(not isAllExpand and UIParent:GetPermission(UIC_EXPAND_JOB))
    if selectedEmptySlot or selectedJobNotInJobList then
      saveDeleteBtn:SetStyle("save")
      if UseAllMaxSaveSlot() then
        saveDeleteBtn:Enable(false)
        saveDeleteBtnTooltipMsg = GetCommonText("warning_max_saved_job", MAX_ABILITY_SET_SLOTS)
      elseif UseAllUsableSlot() then
        saveDeleteBtn:Enable(false)
        saveDeleteBtnTooltipMsg = GetCommonText("lack_of_saved_job_slot")
      else
        local canSave = selectedIndex == MAX_ABILITY_SET_SLOTS + 1 or not (selectedIndex > usableCount)
        canSave = canSave and X2Ability:GetNumSkills() > 0 and GetNowUseSlotCount() < usableCount and GetValidAbilCount(selectedAbils) == 3
        saveDeleteBtn:Enable(canSave)
        saveDeleteBtnTooltipMsg = GetCommonText("save_job")
      end
    else
      saveDeleteBtn:SetStyle("wastebasket_shape_small")
      saveDeleteBtn:Enable(true)
      saveDeleteBtnTooltipMsg = GetCommonText("delete")
    end
  end
  local function ProcSaveDeleteBtn()
    if IsExistSavedJob(selectedIndex) then
      X2DialogManager:RequestDialog(DeleteSavedAbilitiesDialogHandler, pannel:GetParent():GetId())
    else
      X2Ability:SaveAbilitySet(selectedIndex - 1)
    end
  end
  saveDeleteBtn:SetHandler("OnClick", ProcSaveDeleteBtn)
  local function ProcApply()
    X2DialogManager:RequestDialog(ActiveSavedAbilitiesDialogHandler, pannel:GetParent():GetId())
  end
  applyBtn:SetHandler("OnClick", ProcApply)
  local function ProcExpand()
    local function DialogHandler(wnd)
      wnd:SetTitle(GetCommonText("expand_slot_count"))
      local info = X2Ability:GetExpandAbilitySetSlotInfo()
      local data = {
        titleInfo = {
          title = GetUIText(COMMON_TEXT, "add_slot_count")
        },
        left = {
          UpdateValueFunc = function(leftValueWidget)
            leftValueWidget:SetText(GetUIText(COMMON_TEXT, "amount", tostring(usableCount)))
          end
        },
        right = {
          UpdateValueFunc = function(rightValueWidget)
            rightValueWidget:SetText(GetUIText(COMMON_TEXT, "amount", tostring(usableCount + 1)))
          end
        }
      }
      wnd:RegisterStack(W_MODULE:Create("changeBox", wnd, W_MODULE.TYPES.CHANGE_BOX_A, data))
      local itemData = {
        itemInfo = X2Item:GetItemInfoByType(info.itemType),
        stack = {
          info.curCount,
          info.needCount
        }
      }
      wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
      local textData = {
        type = "default",
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "expandable_count", tostring(usableCount), tostring(MAX_ABILITY_SET_SLOTS))
      }
      wnd:RegisterStack(W_MODULE:Create("count", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      function wnd:OkProc()
        X2Ability:RequestExpandAbilitySetSlot()
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
  end
  expandBtn:SetHandler("OnClick", ProcExpand)
  local OnGuideEnter = function(self)
    local title = GetCommonText("tooltip_save_job_info_title")
    local msg1 = GetCommonText("tooltip_save_job_info_msg1")
    local msg2 = GetCommonText("tooltip_save_job_info_msg4")
    local msg3 = GetCommonText("tooltip_save_job_info_msg2")
    local msg4 = GetCommonText("tooltip_save_job_info_msg3")
    local resultMsg = string.format([[
%s
%s
%s
%s
%s]], title, msg1, msg2, msg3, msg4)
    SetTooltip(resultMsg, self, false, 500)
  end
  guide:SetHandler("OnEnter", OnGuideEnter)
  local OnExpandBtnEnter = function(self)
    SetTooltip(GetCommonText("expand_slot_count"), self)
  end
  expandBtn:SetHandler("OnEnter", OnExpandBtnEnter)
  local function OnSaveDeleteBtnEnter(self)
    SetTooltip(saveDeleteBtnTooltipMsg, self)
  end
  saveDeleteBtn:SetHandler("OnEnter", OnSaveDeleteBtnEnter)
  local OnApplyBtnEnter = function(self)
    SetTooltip(GetCommonText("activation"), self)
  end
  applyBtn:SetHandler("OnEnter", OnApplyBtnEnter)
end
function CreateSaveAbilitiesWidget(wnd)
  local bgWidth = wnd:GetParent():GetWidth()
  local bottomPannel = wnd:CreateChildWidget("emptyWidget", "bottomPannel", 0, true)
  bottomPannel:SetExtent(bgWidth, 50)
  bottomPannel:AddAnchor("BOTTOM", wnd, 0, 0)
  wnd.bottomPannel = bottomPannel
  if X2Player:GetFeatureSet().ui_avi then
    local uiAviBtn = wnd:CreateChildWidget("button", "uiAviBtn", 0, true)
    uiAviBtn:AddAnchor("BOTTOMRIGHT", wnd, 0, -9)
    if BUTTON_CONTENTS.CUTSCENE_PLAY ~= nil then
      ApplyButtonSkin(uiAviBtn, BUTTON_CONTENTS.CUTSCENE_PLAY)
    end
    local OnClickUiAviBtn = function()
      ADDON:ToggleContent(UIC_UI_AVI)
    end
    uiAviBtn:SetHandler("OnClick", OnClickUiAviBtn)
    local OnEnterUiAviBtn = function(self)
      SetTooltip(GetUIText(TUTORIAL_TEXT, "ui_avi"), self)
    end
    uiAviBtn:SetHandler("OnEnter", OnEnterUiAviBtn)
  else
    local bottomPannelBg = CreateContentBackground(bottomPannel, "TYPE10", "brown_4")
    bottomPannelBg:SetExtent(bgWidth, 36)
    bottomPannelBg:AddAnchor("TOPLEFT", bottomPannel, 0, -5)
  end
  local guide = W_ICON.CreateGuideIconWidget(bottomPannel)
  guide:AddAnchor("LEFT", bottomPannel, 10, -1)
  bottomPannel.guide = guide
  local saveJobTitle = bottomPannel:CreateChildWidget("label", "saveJobTitle", 0, true)
  saveJobTitle:SetAutoResize(true)
  saveJobTitle:SetHeight(FONT_SIZE.LARGE)
  saveJobTitle:AddAnchor("LEFT", guide, "RIGHT", 3, -1)
  saveJobTitle.style:SetFontSize(FONT_SIZE.LARGE)
  saveJobTitle.style:SetColorByKey("title")
  saveJobTitle:SetText(GetCommonText("tooltip_save_job_info_title"))
  local jobListCombo = W_CTRL.CreateComboBox("jobListCombo", bottomPannel)
  jobListCombo:SetWidth(200)
  jobListCombo:AddAnchor("CENTER", bottomPannel, 0, 0)
  jobListCombo:SetEllipsis(true, {
    "LEFT",
    jobListCombo,
    "RIGHT",
    0,
    jobListCombo:GetHeight() + 8
  })
  jobListCombo:ShowDropdownTooltip(true)
  jobListCombo.limitItemCount = 4
  table.insert(controls, bottomPannel.jobListCombo)
  local expandBtn = bottomPannel:CreateChildWidget("button", "expandBtn", 0, true)
  expandBtn:AddAnchor("RIGHT", jobListCombo, "LEFT", -5, 0)
  expandBtn:SetStyle("expansion_small")
  bottomPannel.expandBtn = expandBtn
  table.insert(controls, bottomPannel.expandBtn)
  local saveDeleteBtn = bottomPannel:CreateChildWidget("button", "saveDelete", 0, true)
  saveDeleteBtn:AddAnchor("LEFT", jobListCombo, "RIGHT", 5, 0)
  saveDeleteBtn:SetStyle("save")
  bottomPannel.saveDeleteBtn = saveDeleteBtn
  table.insert(controls, bottomPannel.saveDeleteBtn)
  local applyBtn = bottomPannel:CreateChildWidget("button", "applyBtn", 0, true)
  applyBtn:AddAnchor("LEFT", saveDeleteBtn, "RIGHT", 5, 0)
  bottomPannel.applyBtn = applyBtn
  applyBtn:SetStyle("accept_v")
  table.insert(controls, bottomPannel.applyBtn)
  local infoPreviewLabel = bottomPannel:CreateChildWidget("label", "infoPreviewLabel", 0, true)
  infoPreviewLabel:SetExtent(120, FONT_SIZE.LARGE)
  infoPreviewLabel:AddAnchor("RIGHT", bottomPannel, -15, 0)
  infoPreviewLabel.style:SetAlign(ALIGN_RIGHT)
  infoPreviewLabel.style:SetFontSize(FONT_SIZE.LARGE)
  infoPreviewLabel.style:SetColorByKey("blue")
  infoPreviewLabel:SetText(GetCommonText("preview_saved_job"))
  infoPreviewLabel:Show(false)
  SetEventHandlersBottomPannel(bottomPannel, infoPreviewLabel)
  local function GetJobComboStringList(currentJobNotInList)
    local jobList = {}
    for i = 1, MAX_ABILITY_SET_SLOTS do
      local data = {value = i}
      if IsExistSavedJob(i) then
        local savedAbilItem = savedAbilList[i]
        jobName = string.format("%d. %s", i, GetJobName(savedAbilItem))
        data.text = jobName
        data.enable = true
      else
        local msgKey
        if i > usableCount then
          msgKey = "disable_job_slot"
          data.enable = false
        else
          msgKey = "savable_abilities"
          data.enable = true
        end
        data.text = string.format("%d. %s", i, GetCommonText(msgKey))
      end
      table.insert(jobList, data)
    end
    if currentJobNotInList then
      local data = {
        text = GetCommonText("current_use"),
        color = F_COLOR.GetColor("default"),
        disableColor = F_COLOR.GetColor("gray"),
        value = #jobList + 1,
        useColor = true,
        enable = true
      }
      table.insert(jobList, data)
    end
    return jobList
  end
  function wnd:UpdateJobComboList()
    savedAbilList, usableCount = X2Ability:GetSavedAbilitySets()
    local currentJobIndex = X2Ability:GetIndexCurrentJobInSavedJobList()
    if currentJobIndex == nil then
      currentJobIndex = -1
    end
    local currentJobNotInList = currentJobIndex < 0
    local jobList = GetJobComboStringList(currentJobNotInList)
    jobListCombo:AppendItems(jobList, false)
    if currentJobNotInList then
      currentJobIndex = #jobList
      jobListCombo:Select(currentJobIndex)
    else
      jobListCombo:Select(currentJobIndex + 1)
    end
  end
  function wnd:UpdateControlsEnable(caster, enable)
    if caster ~= "player" then
      return
    end
    for i = 1, #controls do
      if i == 1 then
        controls[i]:SetEnable(enable)
      else
        controls[i]:Enable(enable)
      end
    end
    if enable then
      controls[1]:Select(selectedIndex)
    end
  end
  function wnd:UpdateByInstantGame()
    if not UIParent:GetPermission(UIC_EXPAND_JOB) then
      controls[1]:Enable(false)
    else
      controls[1]:Enable(usableCount < MAX_ABILITY_SET_SLOTS)
    end
  end
  wnd:UpdateJobComboList()
end
