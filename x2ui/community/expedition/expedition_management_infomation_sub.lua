function AssignInfomationSubHandler(parent)
  local IR = GetInterestList()
  function parent:SetViewOffInfomationInterestHandler()
    local wnd = self.interestWindow
    function wnd:OnExit()
      wnd:Show(false)
      local value = {}
      for i = 1, #IR do
        if wnd.interestChks[i]:GetChecked() then
          value[i] = 1
        else
          value[i] = 0
        end
      end
      if parent.SetInterest ~= nil then
        parent:SetInterest(value)
      end
    end
    wnd:SetHandler("OnHide", wnd.OnExit)
    function wnd:SetInterest(value)
      for i = 1, #IR do
        if value[i] == 1 then
          self.interestChks[i]:SetChecked(true, false)
        else
          self.interestChks[i]:SetChecked(false, false)
        end
      end
    end
  end
  function parent:SetViewOffMemoHandler()
    local wnd = self.memoWindow
    function wnd.okButton:OnClick()
      wnd:Show(false)
    end
    wnd.okButton:SetHandler("OnClick", wnd.okButton.OnClick)
    function wnd.writeButton:OnClick()
      if wnd.memoContentLabel:IsVisible() then
        wnd.memoContentLabel:Show(false)
        wnd.memoContent.editbox:SetReadOnly(true)
        wnd.memoContent.editbox:Enable(false)
        wnd.memoContent.editbox.bg:Show(false)
        X2Faction:SetExpeditionMemo(wnd.memoContent.editbox:GetText())
        wnd.memoContent.editbox:SetText("")
        self.time = 0
        self.waiting = true
        self:Enable(false)
        function self:OnUpdate(dt)
          self.time = self.time + dt
          local TIME_OUT = 2000
          if not self.waiting or TIME_OUT < self.time then
            self.time = 0
            self.waiting = false
            self:Enable(true)
            self:ReleaseHandler("OnUpdate")
          end
        end
        self:SetHandler("OnUpdate", self.OnUpdate)
      else
        wnd.memoContentLabel:Show(true)
        wnd.memoContent.editbox:SetReadOnly(false)
        wnd.memoContent.editbox:Enable(true)
        wnd.memoContent.editbox.bg:Show(true)
      end
    end
    wnd.writeButton.waiting = false
    wnd.writeButton:SetHandler("OnClick", wnd.writeButton.OnClick)
    function wnd.memoContent:OnTextChangedProc()
      local len = wnd.memoContent.editbox:GetTextLength()
      local color
      if len >= wnd.memoContent.editbox.textLength then
        color = F_COLOR.GetColor("default", true)
      else
        color = F_COLOR.GetColor("dark_gray", true)
      end
      local str = string.format("%s%d|r/%d", color, len, wnd.memoContent.editbox.textLength)
      wnd.memoContentLabel:SetText(str)
    end
  end
  parent:SetViewOffInfomationInterestHandler()
  parent:SetViewOffMemoHandler()
end
function CreateInfomationSub(wnd)
  local expedMgrWnd = wnd:GetParent():GetParent()
  local interestWindow = CreateExpeditionInterestWnd("interestWindow", expedMgrWnd)
  interestWindow:Show(false)
  interestWindow:AddAnchor("TOPLEFT", wnd.frame.controlButton, "TOPRIGHT", 0, 10)
  wnd.interestWindow = interestWindow
  local portalWindow = SetViewOfExpeditionPortal("portalWindow", expedMgrWnd)
  portalWindow:Show(false)
  wnd.portalWindow = portalWindow
  local buffWindow = SetViewOfExpeditionBuff("expeditionBuff", expedMgrWnd)
  buffWindow:Show(false)
  local function InfoButtonOnClick()
    wnd.buffGuideWindow:Show(not wnd.buffGuideWindow:IsVisible())
  end
  buffWindow.infoButton:SetHandler("OnClick", InfoButtonOnClick)
  local function ToggleSelectImageByBuffType(buffType, show)
    if buffType and buffWindow.iconCache then
      local selObj = buffWindow.iconCache[buffType]
      if selObj and selObj.icon then
        selObj.icon.selectImage:Show(show)
      end
    end
  end
  function buffWindow:CacheRefresh(expeditionBuffs)
    buffWindow.gradeCache = {}
    buffWindow.learnedGradeCache = {}
    for i = 1, #expeditionBuffs do
      buffWindow.gradeCache[expeditionBuffs[i].buffType] = expeditionBuffs[i].grade
      buffWindow.learnedGradeCache[expeditionBuffs[i].buffType] = expeditionBuffs[i].learnedGrade
    end
  end
  function buffWindow:SetRightList(buffType, name)
    buffWindow.nameText:SetText(name)
    local buffGrades = X2Faction:GetExpeditionBuffAllGradeDesc(buffType)
    buffWindow.upButton.grade = 0
    if buffWindow.iconCache ~= nil and buffWindow.rightList.buffType ~= buffType then
      ToggleSelectImageByBuffType(buffWindow.rightList.buffType, false)
      ToggleSelectImageByBuffType(buffType, true)
    end
    buffWindow.rightList.buffType = buffType
    buffWindow.rightList.name = name
    buffWindow.rightList.grade = buffWindow.gradeCache[buffType]
    buffWindow.rightList.learnedGrade = buffWindow.learnedGradeCache[buffType]
    buffWindow.rightList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = buffGrades
    })
    local level = X2Faction:GetMyExpeditionLevel()
    local buffDesc = X2Faction:GetExpeditionBuffAndGrade(buffType, buffWindow.rightList.grade + 1)
    if not buffDesc then
      buffWindow.upButton:Show(false)
    else
      do
        local errKey = ""
        if buffDesc.gradeReqLevel and level < buffDesc.gradeReqLevel or level < buffDesc.buffReqLevel then
          errKey = "NOT_ENOUGH_EXPEDITION_LEVEL"
        elseif buffWindow.rightList.grade < buffWindow.rightList.learnedGrade then
          errKey = "EXPEDITION_HOUSE_NOT_EXIST"
        end
        if errKey ~= "" then
          buffWindow.upButton:Show(true)
          buffWindow.upButton:Enable(false)
          local function OnEnterUpButton()
            SetTooltip(GetUIText(ERROR_MSG, errKey), buffWindow.upButton)
          end
          buffWindow.upButton:SetHandler("OnEnter", OnEnterUpButton)
        else
          buffWindow.upButton:Show(true)
          buffWindow.upButton:Enable(true)
          buffWindow.upButton:ReleaseHandler("OnEnter")
        end
      end
    end
  end
  function buffWindow:SetLeftList()
    local expeditionBuffs = X2Faction:GetExpeditionBuffs(X2Faction:GetMyExpeditionId())
    if expeditionBuffs == nil then
      return
    end
    buffWindow.iconCache = {}
    self.leftList:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = expeditionBuffs
    })
    buffWindow:CacheRefresh(expeditionBuffs)
    local buffType = expeditionBuffs[1].buffType
    local name = expeditionBuffs[1].name
    if buffWindow.rightList.buffType then
      buffType = buffWindow.rightList.buffType
      name = buffWindow.rightList.name
    end
    buffWindow:SetRightList(buffType, name)
  end
  function buffWindow:RefreshLeftList()
    local expeditionBuffs = X2Faction:GetExpeditionBuffs(X2Faction:GetMyExpeditionId())
    if expeditionBuffs == nil then
      return
    end
    self.leftList:SetData({
      [W_MODULE.ATTRIBUTE.NO_REFRESH] = true,
      [W_MODULE.ATTRIBUTE.DATA] = expeditionBuffs
    })
    for _, v in ipairs(expeditionBuffs) do
      local selObj = buffWindow.iconCache[v.buffType]
      if selObj and selObj.count then
        selObj.count:SetText(F_TEXT.SetSlashFormat(tostring(v.grade), tostring(v.maxGrade)))
      end
    end
    buffWindow:CacheRefresh(expeditionBuffs)
    if buffWindow.rightList.buffType then
      buffWindow:SetRightList(buffWindow.rightList.buffType, buffWindow.rightList.name)
    end
  end
  buffWindow:SetLeftList()
  local function BuffWindowOnShowAndHide()
    ToggleSelectImageByBuffType(buffWindow.rightList.buffType, false)
    buffWindow.rightList.buffType = nil
    buffWindow.rightList.name = nil
    buffWindow.rightList.grade = nil
    buffWindow.rightList.learnedGrade = nil
    buffWindow:SetLeftList()
  end
  function buffWindow:ShowProc()
    BuffWindowOnShowAndHide()
  end
  buffWindow:SetHandler("OnHide", BuffWindowOnShowAndHide)
  local function UpButtonOnClick()
    local currentGrade = X2Faction:GetExpeditionBuffAndGrade(buffWindow.rightList.buffType, buffWindow.upButton.grade)
    local nextGrade = X2Faction:GetExpeditionBuffAndGrade(buffWindow.rightList.buffType, buffWindow.upButton.grade + 1)
    if not (currentGrade and nextGrade) or not nextGrade.tooltipText then
      return
    end
    local level = X2Faction:GetMyExpeditionLevel()
    if level < nextGrade.gradeReqLevel and level < nextGrade.buffReqLevel then
      return
    end
    local function DialogHandler(dialog)
      dialog:UseExpandWidth()
      dialog:SetTitle(GetCommonText("expedition_buff_up_title"))
      local textBox = W_MODULE:Create("textBox", dialog, W_MODULE.TYPES.TEXTBOX, {
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("expedition_buff_up_explain")
      })
      dialog:RegisterStack(textBox)
      local headerTable = W_MODULE:Create("headerTable", dialog, W_MODULE.TYPES.HEADER_TABLE_A, {
        [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
      })
      dialog:RegisterStack(headerTable)
      headerTable:AddOrUpdateRow("before", {
        title = {
          string = GetCommonText("expedition_buff_up_before")
        },
        value = {
          string = currentGrade.tooltipText and GetCommonText("expedition_buff_step_template", currentGrade.grade, currentGrade.tooltipText) or "-"
        }
      })
      headerTable:AddOrUpdateRow("after", {
        title = {
          string = GetCommonText("expedition_buff_up_after")
        },
        value = {
          string = GetCommonText("expedition_buff_step_template", nextGrade.grade, nextGrade.tooltipText)
        }
      })
      if nextGrade.needItem ~= 0 and nextGrade.needItemCount ~= 0 then
        local itemBox = W_MODULE:Create("itemBox", dialog, W_MODULE.TYPES.ICON_VERTICAL_TITLE_BOX, {
          titleInfo = {
            title = GetCommonText("material_item")
          },
          itemIconInfo = {
            itemInfo = X2Item:GetItemInfoByType(nextGrade.needItem),
            stack = {
              X2Bag:CountBagItemByItemType(nextGrade.needItem),
              nextGrade.needItemCount
            }
          }
        })
        dialog:RegisterStack(itemBox)
      end
      local discount = X2Faction:GetGuildFunctionShopDiscount()
      if discount > 0 then
        nextGrade.contribution = nextGrade.contribution - math.floor(nextGrade.contribution * discount / 100)
      end
      local valueBox = W_MODULE:Create("valueBox", dialog, W_MODULE.TYPES.VALUE_BOX, {
        [W_MODULE.ATTRIBUTE.TYPE] = "cost",
        [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_CONTRIBUTION_POINT,
        [W_MODULE.ATTRIBUTE.VALUE] = nextGrade.contribution
      })
      dialog:RegisterStack(valueBox)
      function dialog:OkProc()
        X2Faction:RequestExpeditionBuffUp(nextGrade.buffType, nextGrade.grade)
      end
    end
    X2DialogManager:DeleteByOwnerWindow(buffWindow:GetId(), "expedition_buff_change_dlg")
    X2DialogManager:RequestDialog(DialogHandler, buffWindow:GetId(), {buttonType = DBT_OK_CANCEL})
  end
  buffWindow.upButton:SetHandler("OnClick", UpButtonOnClick)
  wnd.buffWindow = buffWindow
  local buffGuideWindow = SetViewOfExpeditionBuffGuide("buffGuideWindow", buffWindow)
  buffGuideWindow:Show(false)
  buffGuideWindow:AddAnchor("TOPRIGHT", wnd, 0, 10)
  wnd.buffGuideWindow = buffGuideWindow
  local memoWindow = SetViewOfExpeditionMemo("expeditionMemoWindow", wnd)
  memoWindow:Show(false)
  memoWindow:AddAnchor("TOPCENTER", wnd, 10, 10)
  wnd.memoWindow = memoWindow
  local guildFunctionsWindow = SetViewOfExpeditionGuildFunctions(wnd)
  guildFunctionsWindow:Show(false)
  guildFunctionsWindow:AddAnchor("CENTER", wnd, "CENTER", 0, 0)
  wnd.guildFunctionsWindow = guildFunctionsWindow
  AssignGuildFunctionsHandler(guildFunctionsWindow)
  AssignInfomationSubHandler(wnd)
end
function SetExpeditionPortalEventFunction(window)
  window.interactionDoodad = false
  window.expeditionOwner = false
  function window:FillPortalList()
    local listCtrl = window.listCtrl
    local expeditionPortals = X2Faction:GetExpeditionPortals(X2Faction:GetMyExpeditionId())
    if expeditionPortals == nil then
      return
    end
    window.maxReturnTextBox:SetText(GetCommonText("max_return_district_msg", #expeditionPortals, X2Faction:GetExpeditionPortalLimit()))
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = expeditionPortals
    })
  end
  function window:Init()
    window.renameButton:Enable(false)
    window.deleteButton:Enable(false)
    window.spawnButton:Enable(false)
    window.spawnButton:Show(window.interactionDoodad)
    window.spawnButton:Enable(false)
    window.listCtrl:SetDataPartially(W_MODULE.ATTRIBUTE.CLEAR_SECTION)
  end
  function window:Update()
    self:FillPortalList()
  end
  function window:ShowProc()
    self:Init()
    self:Update()
  end
  function window.renameButton:OnClick()
    local index = window.listCtrl:GetSelectedIdx()
    local expeditionPortals = X2Faction:GetExpeditionPortals(X2Faction:GetMyExpeditionId())
    if expeditionPortals == nil then
      return
    end
    if index < 1 or index > #expeditionPortals then
      return
    end
    ShowDialogChangeNameExpeditionPortal(window, expeditionPortals[index].name, expeditionPortals[index].portal_id)
  end
  window.renameButton:SetHandler("OnClick", window.renameButton.OnClick)
  function window.deleteButton:OnClick(arg)
    if arg == "LeftButton" then
      do
        local index = window.listCtrl:GetSelectedIdx()
        local expeditionPortals = X2Faction:GetExpeditionPortals(X2Faction:GetMyExpeditionId())
        if expeditionPortals == nil then
          return
        end
        if index < 1 or index > #expeditionPortals then
          return
        end
        local function DialogDeletePortalHandler(wnd, infoTable)
          wnd:SetTitle(locale.portal.title)
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = locale.portal.ask_delete(expeditionPortals[index].name)
          }
          wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
          function wnd:OkProc()
            X2Faction:DeleteExpeditionPortal(expeditionPortals[index].portal_id)
            window:Init()
          end
        end
        X2DialogManager:RequestDialog(DialogDeletePortalHandler, window:GetId())
      end
    end
  end
  window.deleteButton:SetHandler("OnClick", window.deleteButton.OnClick)
  function window.spawnButton:OnClick(arg)
    if arg == "LeftButton" then
      local index = window.listCtrl:GetSelectedIdx()
      local expeditionPortals = X2Faction:GetExpeditionPortals(X2Faction:GetMyExpeditionId())
      if expeditionPortals == nil then
        return
      end
      if index < 1 or index > #expeditionPortals then
        return
      end
      X2Faction:TeleportExpeditionPortal(expeditionPortals[index].portal_id)
    end
  end
  window.spawnButton:SetHandler("OnClick", window.spawnButton.OnClick)
  local Events = {
    OPEN_EXPEDITION_PORTAL_LIST = function(addPortal, interactionDoodad, expeditionOwner)
      window.interactionDoodad = interactionDoodad
      window.expeditionOwner = expeditionOwner
      window:Show(true)
      window:Raise()
      if addPortal == true then
        ShowDialogCreateNameExpeditionPortal(window)
      end
    end,
    UPDATE_EXPEDITION_PORTAL = function()
      if window:IsVisible() then
        window:Update()
        window:Raise()
      end
    end,
    INTERACTION_END = function()
      if window:IsVisible() then
        window:Show(false)
      end
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    Events[event](...)
  end)
  RegistUIEvent(window, Events)
end
