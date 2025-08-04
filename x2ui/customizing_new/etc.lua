local CreateSystemAlertWindow = function(id, parent)
  local wnd = parent:CreateChildWidget("message", id, 0, true)
  wnd.style:SetSnap(true)
  wnd.style:SetFontSize(FONT_SIZE.XLARGE)
  wnd:SetExtent(UIParent:GetScreenWidth(), 50)
  wnd:EnablePick(false)
  wnd:SetTimeVisible(2)
  wnd:SetMaxLines(2)
  function wnd:HandleResult(result, arg)
    local msg = ""
    if arg ~= nil then
      if type(arg) == "number" then
        local fileInfo = X2Customizer:GetCustomDataInfoByIndex(arg)
        msg = F_TEXT.SetSlashFormat(fileInfo.filepath, fileInfo.fullname)
      else
        msg = arg
      end
    end
    wnd.style:SetColorByKey("red")
    if result == CDR_INVALID_RESULT then
    elseif result == CDR_LOAD_SUCCESS then
      wnd.style:SetColorByKey("customizing_df")
      self:AddMessage(locale.customSaveLoad.customLoadOkMsg(msg))
    elseif result == CDR_SAVE_SUCCESS then
      wnd.style:SetColorByKey("customizing_df")
      self:AddMessage(locale.customSaveLoad.customSaveMsg(msg))
    elseif result == CDR_DELETE_SUCCESS then
      wnd.style:SetColorByKey("customizing_df")
      self:AddMessage(locale.customSaveLoad.customDeleteMsg(msg))
    elseif result == CDR_ERROR_AS_NO_PATH then
      self:AddMessage(locale.customSaveLoad.customNoPath)
    elseif result == CDR_ERROR_AS_NO_FILE then
      self:AddMessage(locale.customSaveLoad.customNoFile)
    elseif result == CDR_ERROR_AS_SAME_FILE then
      local CustomSameFile = function(dlg, infoTable)
        function dlg:OkProc()
          local result = X2Customizer:SaveCustomData(fileName)
          systemAlertWindow:HandleResult(result, selectIndex)
        end
        dlg:SetTitle(locale.customSaveLoad.customSave)
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(CUSTOMIZING_TEXT, "custom_same_file")
        }
        dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
      end
      X2DialogManager:RequestDialog(CustomSameFile, UIParent:GetId())
    elseif result == CDR_ERROR_AS_INVALID_DATA then
      self:AddMessage(locale.customSaveLoad.customInvalidData)
    elseif result == CDR_ERROR_AS_NOT_SELECT then
      self:AddMessage(locale.customSaveLoad.customSelectMsg)
    elseif result == CDR_ERROR_AS_NO_FILE_NAME then
      self:AddMessage(locale.customSaveLoad.customNoNameMsg)
    elseif result == CDR_ERROR_UNSERVICEABILITY_WORD then
      self:AddMessage(GetUIText(ERROR_MSG, "INVALID_NAME"))
    end
  end
  return wnd
end
local CreateCustomLoadWindow = function(id, parent, alertWnd)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local wnd = CreateWindow(id, "UIParent")
  wnd:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_300), 440)
  wnd:SetUILayer("dialog")
  wnd:SetWindowModal(true)
  wnd:Show(false)
  wnd:SetTitle(locale.customSaveLoad.customLoad)
  local selectIndex = 0
  local pageCtrl = W_CTRL.CreatePageControl("pageCtrl", wnd)
  pageCtrl:AddAnchor("TOPLEFT", wnd, 0, 310)
  pageCtrl:AddAnchor("BOTTOMRIGHT", wnd, 0, -60)
  local fileBtns = {}
  for i = 1, 5 do
    local fileBtn = wnd:CreateChildWidget("button", "fileBtn", i, true)
    fileBtn:AddAnchor("TOPLEFT", wnd, 6, (i - 1) * 50 + 55)
    ApplyButtonSkin(fileBtn, BUTTON_LOGINSTAGE.CUSTOM_SAVE_LOAD)
    function fileBtn:OnClick(arg)
      if arg == "LeftButton" then
        wnd:Select(i)
      end
    end
    fileBtn:SetHandler("OnClick", fileBtn.OnClick)
    fileBtns[i] = fileBtn
  end
  local overWrite = wnd:CreateChildWidget("button", "overWrite", 0, true)
  overWrite:AddAnchor("BOTTOMLEFT", wnd, sideMargin / 4609434218613702656, -sideMargin)
  overWrite:SetText(locale.customSaveLoad.customOverWrite)
  overWrite:SetStyle("text_default")
  local delete = wnd:CreateChildWidget("button", "delete", 0, true)
  delete:AddAnchor("BOTTOMRIGHT", wnd, -sideMargin / 4609434218613702656, -sideMargin)
  delete:SetText(locale.customSaveLoad.customDelete)
  delete:SetStyle("text_default")
  local loadOk = wnd:CreateChildWidget("button", "loadOk", 0, true)
  loadOk:AddAnchor("BOTTOMRIGHT", delete, "BOTTOMLEFT", 0, 0)
  loadOk:SetText(locale.customSaveLoad.customLoadOk)
  loadOk:SetStyle("text_default")
  local buttonTable = {loadOk, delete}
  AdjustBtnLongestTextWidth(buttonTable)
  function wnd:UpdateFilePage(page)
    local count = X2Customizer:GetSavedCustomDataCount()
    local pageIndex = (page - 1) * 5
    for i = 1, 5 do
      if count >= pageIndex + i then
        local fileInfo = X2Customizer:GetCustomDataInfoByIndex((page - 1) * 5 + i)
        fileBtns[i]:SetText(fileInfo.name)
        fileBtns[i]:Enable(true)
      else
        fileBtns[i]:SetText("")
        fileBtns[i]:Enable(false)
      end
    end
  end
  function wnd:Select(index)
    selectIndex = (pageCtrl.currentPage - 1) * 5 + index
    for i = 1, 5 do
      SetBGPushed(fileBtns[i], i == index, GetButtonDefaultFontColor())
    end
    loadOk:Enable(index ~= 0)
    overWrite:Enable(index ~= 0)
    delete:Enable(index ~= 0)
  end
  function pageCtrl:OnPageChanged()
    wnd:Select(0)
    wnd:UpdateFilePage(pageCtrl.currentPage)
  end
  pageCtrl:SetHandler("OnPageChanged", pageCtrl.OnPageChanged)
  function loadOk:OnClick(arg)
    if arg == "LeftButton" then
      if selectIndex > 0 then
        local function CustomLoadOkFile(dlg, infoTable)
          function dlg:OkProc()
            local result = X2Customizer:LoadCustomData(selectIndex)
            alertWnd:HandleResult(result, selectIndex)
            if result == CDR_LOAD_SUCCESS and parent.postLoadFunc ~= nil then
              parent.postLoadFunc()
            end
          end
          dlg:SetTitle(locale.customSaveLoad.customLoadOk)
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = locale.customSaveLoad.customLoadOkContent
          }
          dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
        end
        X2DialogManager:RequestDialog(CustomLoadOkFile, wnd:GetId())
      else
        alertWnd:HandleResult(CDR_ERROR_AS_NOT_SELECT)
      end
    end
  end
  loadOk:SetHandler("OnClick", loadOk.OnClick)
  function overWrite:OnClick(arg)
    if arg == "LeftButton" then
      if selectIndex > 0 then
        local function CustomOverWriteFile(dlg, infoTable)
          function dlg:OkProc()
            local result = X2Customizer:OverWriteCustomData(selectIndex)
            alertWnd:HandleResult(result, selectIndex)
          end
          dlg:SetTitle(locale.customSaveLoad.customOverWrite)
          if selectIndex > 0 then
            local fileInfo = X2Customizer:GetCustomDataInfoByIndex(selectIndex)
            local textData = {
              [W_MODULE.ATTRIBUTE.TEXT] = locale.customSaveLoad.customOverWriteContent(fileInfo.name)
            }
            dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
          end
        end
        X2DialogManager:RequestDialog(CustomOverWriteFile, wnd:GetId())
      else
        alertWnd:HandleResult(CDR_ERROR_AS_NOT_SELECT)
      end
    end
  end
  overWrite:SetHandler("OnClick", overWrite.OnClick)
  function delete:OnClick(arg)
    if arg == "LeftButton" then
      if selectIndex > 0 then
        local function CustomDeleteFile(dlg, infoTable)
          dlg:SetTitle(locale.customSaveLoad.customDelete)
          if selectIndex > 0 then
            local fileInfo = X2Customizer:GetCustomDataInfoByIndex(selectIndex)
            local textData = {
              [W_MODULE.ATTRIBUTE.TEXT] = locale.customSaveLoad.customDeleteContent(fileInfo.name)
            }
            dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
          end
          function dlg:OkProc()
            local result = X2Customizer:DeleteCustomData(selectIndex)
            alertWnd:HandleResult(result)
            if result == CDR_DELETE_SUCCESS then
              X2Customizer:LoadCustomFile()
              local count = X2Customizer:GetSavedCustomDataCount()
              local maxPage = math.ceil(count / 5)
              if maxPage == 0 then
                maxPage = 1
              end
              pageCtrl:SetPageByItemCount(maxPage, 1)
              pageCtrl:MoveFirstPage(1)
            end
          end
        end
        X2DialogManager:RequestDialog(CustomDeleteFile, wnd:GetId())
      else
        alertWnd:HandleResult(CDR_ERROR_AS_NOT_SELECT)
      end
    end
  end
  delete:SetHandler("OnClick", delete.OnClick)
  function wnd:ShowProc()
    local count = X2Customizer:GetSavedCustomDataCount()
    local maxPage = math.ceil(count / 5)
    if maxPage == 0 then
      maxPage = 1
    end
    pageCtrl:SetPageByItemCount(maxPage, 1)
    pageCtrl:MoveFirstPage()
    wnd:UpdateFilePage(1)
    wnd:Select(0)
  end
  return wnd
end
function CreateCustomSaveLoadWnd(id, parent)
  local wnd = CreateEmptyWindow(id, parent)
  wnd:EnablePick(false)
  local label = wnd:CreateChildWidget("label", "label", 0, true)
  label:SetHeight(FONT_SIZE.LARGE)
  label:SetAutoResize(true)
  label:AddAnchor("LEFT", wnd, 10, 0)
  label.style:SetColorByKey("light_gray")
  label.style:SetFontSize(FONT_SIZE.LARGE)
  label:SetText(locale.customSaveLoad.customSave)
  local saveBtn = wnd:CreateChildWidget("button", "saveBtn", 0, true)
  saveBtn:AddAnchor("LEFT", label, "RIGHT", 15, 0)
  saveBtn:SetStyle("customizing_save")
  local SaveBtnOnEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "custom_save_btn_tooltip"), self)
  end
  saveBtn:SetHandler("OnEnter", SaveBtnOnEnter)
  local loadBtn = wnd:CreateChildWidget("button", "loadBtn", 0, true)
  loadBtn:AddAnchor("LEFT", saveBtn, "RIGHT", 5, 0)
  loadBtn:SetStyle("customizing_load")
  local LoadBtnOnEnter = function(self)
    SetTooltip(GetUIText(COMMON_TEXT, "custom_load_btn_tooltip"), self)
  end
  loadBtn:SetHandler("OnEnter", LoadBtnOnEnter)
  local bg = wnd:CreateDrawable(TEXTURE_PATH.CUSTOMIZING, "tod_bg", "background")
  bg:AddAnchor("TOPLEFT", wnd, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", wnd, 0, 0)
  local width = label:GetWidth() + saveBtn:GetWidth() + loadBtn:GetWidth() + 40
  local height = saveBtn:GetHeight() + 10
  wnd:SetExtent(width, height)
  local resultWnd = CreateSystemAlertWindow("resultWnd", wnd)
  resultWnd:AddAnchor("TOP", "UIParent", 0, 60)
  function saveBtn:OnClick()
    if wnd.preSaveFunc ~= nil then
      wnd.preSaveFunc()
    end
    ShowDialogCreateNameCustom(wnd, resultWnd)
  end
  saveBtn:SetHandler("OnClick", saveBtn.OnClick)
  local loadWnd = CreateCustomLoadWindow("loadWnd", wnd, resultWnd)
  loadWnd:AddAnchor("BOTTOM", wnd, "TOP", 0, -50)
  loadWnd:Show(false)
  function loadBtn:OnClick()
    if wnd.preLoadFunc ~= nil then
      wnd.preLoadFunc()
    end
    X2Customizer:LoadCustomFile()
    loadWnd:Show(true)
  end
  loadBtn:SetHandler("OnClick", loadBtn.OnClick)
  function wnd:SetPreSaveFunc(func)
    wnd.preSaveFunc = func
  end
  function wnd:SetPreLoadFunc(func)
    wnd.preLoadFunc = func
  end
  function wnd:SetPostLoadFunc(func)
    wnd.postLoadFunc = func
  end
  return wnd
end
function CreateCustomFreezeWnd(id, parent)
  local wnd
  if parent == "UIParent" then
    wnd = CreateEmptyWindow(id, "UIParent")
  else
    wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  end
  wnd:EnablePick(false)
  local label = wnd:CreateChildWidget("label", "label", 0, true)
  label:SetHeight(FONT_SIZE.LARGE)
  label:SetAutoResize(true)
  label:AddAnchor("LEFT", wnd, 10, 0)
  label.style:SetColorByKey("light_gray")
  label.style:SetFontSize(FONT_SIZE.LARGE)
  label:SetText(GetCommonText("setting_motion"))
  local freezeBtn = wnd:CreateChildWidget("button", "freezeBtn", 0, true)
  freezeBtn:AddAnchor("LEFT", label, "RIGHT", 15, 0)
  freezeBtn:SetStyle("customizing_freeze")
  local bg = wnd:CreateDrawable(TEXTURE_PATH.CUSTOMIZING, "tod_bg", "background")
  bg:AddAnchor("TOPLEFT", wnd, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", wnd, 0, 0)
  local width = label:GetWidth() + freezeBtn:GetWidth() + 40
  local height = freezeBtn:GetHeight() + 10
  wnd:SetExtent(width, height)
  local frozen = false
  function freezeBtn:Update()
    if frozen then
      freezeBtn:SetStyle("play")
    else
      freezeBtn:SetStyle("customizing_freeze")
    end
  end
  function freezeBtn:OnClick()
    frozen = not frozen
    if wnd.setFunc ~= nil then
      wnd.setFunc(frozen)
    end
    freezeBtn:Update()
  end
  freezeBtn:SetHandler("OnClick", freezeBtn.OnClick)
  function wnd:OnShow()
    if wnd.getFunc ~= nil then
      frozen = wnd.getFunc()
    end
    freezeBtn:Update()
  end
  wnd:SetHandler("OnShow", wnd.OnShow)
  return wnd
end
