local DialogDefaultHandler = function(wnd, infoTable)
  function wnd:GetOkSound()
    return "event_message_box_default_onok"
  end
  local function OnOk()
    if wnd.OkProc ~= nil then
      wnd:OkProc()
    end
    wnd:ApplyModuleOkProc()
    F_SOUND.PlayUISound(wnd:GetOkSound(), true)
    X2DialogManager:OnOK(wnd:GetId())
  end
  local function OnCancel()
    if infoTable.buttonType == DBT_OK then
      OnOk()
      return
    end
    if wnd.CancelProc ~= nil then
      wnd:CancelProc()
    end
    X2DialogManager:OnCancel(wnd:GetId())
  end
  local function OnTimeOut()
    if wnd.TimeOutProc ~= nil then
      wnd:TimeOutProc()
    end
    X2DialogManager:OnTimeOut(wnd:GetId())
  end
  local function SetButtonLayout()
    if infoTable.buttonType == DBT_NONE then
    elseif infoTable.buttonType == DBT_OK_CANCEL or infoTable.buttonType == DBT_OK then
      wnd.btnOk:SetStyle("text_default")
      if infoTable.buttonType == DBT_OK then
        wnd.btnOk:AddAnchor("CENTER", wnd.buttonFrame, 0, 0)
      else
        wnd.btnCancel:SetStyle("text_default")
        local buttonTable = {
          wnd.btnOk,
          wnd.btnCancel
        }
        ReanchorDefaultTextButtonSet(buttonTable, wnd.buttonFrame, 0)
      end
      wnd.buttonFrame:SetHeight(wnd.btnOk:GetHeight())
    else
      LuaAssert(string.format("error - wrong type : %d", infoTable.type))
      return
    end
    wnd:RegisterStack(wnd.buttonFrame, wnd:FooterStackGap())
  end
  local function SetLayoutWindow(window)
    SetWindowUIAnimation(window)
    window.titleBar = CreateTitleBar("titleBar", window)
    window:SetUILayer("dialog")
    window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
    window:AddAnchor("CENTER", "UIParent", 0, 0)
    window:SetCloseOnEscape(true)
    local buttonFrame = window:CreateChildWidget("emptywidget", "buttonFrame", 0, true)
    buttonFrame:Show(true)
    function window:SetTitle(text)
      self.titleBar:SetTitleText(text)
    end
    local function OnShow()
      if window.ShowProc ~= nil then
        window:ShowProc()
      end
      SetButtonLayout()
      window:ApplyOkButtonEnablement()
      window:ApplyAutoHeightByStack()
      SettingWindowSkin(window)
      window:SetStartAnimation(true, true)
    end
    window:SetHandler("OnShow", OnShow)
    function window:OnClose()
      OnCancel()
    end
    window:SetHandler("OnCloseByEsc", OnCancel)
    function window:OnTimeOut()
      OnTimeOut()
    end
  end
  local SetLayoutDefaultButton = function(btn, func, text)
    btn:SetText(text)
    btn:SetHandler("OnClick", function(_, arg)
      if arg == "LeftButton" then
        func()
      end
    end)
  end
  function wnd:UnuseButton()
    if wnd.btnOk ~= nil then
      wnd.btnOk:Show(false)
    end
    if wnd.btnCancel ~= nil then
      wnd.btnCancel:Show(false)
    end
    wnd.titleBar:HideCloseButton()
  end
  SetLayoutWindow(wnd)
  if wnd.btnOk ~= nil then
    SetLayoutDefaultButton(wnd.btnOk, OnOk, locale.messageBoxBtnText.ok)
  end
  if infoTable.buttonType == DBT_OK_CANCEL then
    SetLayoutDefaultButton(wnd.btnCancel, OnCancel, locale.messageBoxBtnText.cancel)
  end
  InitForStackInWindow(wnd)
  W_MODULE:InitForManagement(wnd)
  if wnd.btnOk ~= nil then
    wnd:RegisterOkButton(wnd.btnOk)
  end
  function wnd:SetOkButtonString(str)
    wnd.btnOk:SetText(str)
    if infoTable.buttonType == DBT_OK_CANCEL then
      local buttonTable = {
        wnd.btnOk,
        wnd.btnCancel
      }
      ReanchorDefaultTextButtonSet(buttonTable, wnd.buttonFrame, 0)
    end
  end
  function wnd:UseExpandWidth()
    self:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450))
  end
  function wnd:ExecuteOk()
    if not self.btnOk:IsEnabled() then
      return
    end
    OnOk()
  end
  wnd:SetSounds("dialog_common")
  if infoTable.isModal == true then
    wnd:SetWindowModal(true)
  end
  wnd:SetTitle(infoTable.title or "")
  if infoTable.content ~= nil and infoTable.content ~= "" then
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = infoTable.content
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
end
X2DialogManager:SetHandler(DLG_TASK_DEFAULT, DialogDefaultHandler)
