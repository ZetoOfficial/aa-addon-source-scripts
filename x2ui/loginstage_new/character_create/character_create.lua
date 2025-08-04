local SCREEN_WIDTH = UIParent:GetScreenWidth()
local SCREEN_HEIGHT = UIParent:GetScreenHeight()
local BG_WIDTH = 1920
local BG_HEIGHT = 1200
local titleMargin, sideMargin, bottomMargin = GetWindowMargin()
local background = CreateEmptyWindow("background", "UIParent")
background:SetUILayer("hud")
background:Show(true)
background:EnablePick(false)
local function ReAnchorOnScale()
  background:AddAnchor("TOPLEFT", "UIParent", 0, 0)
  background:AddAnchor("BOTTOMRIGHT", "UIParent", 0, 0)
end
background:SetHandler("OnScale", ReAnchorOnScale)
ReAnchorOnScale()
local prevBtn = background:CreateChildWidget("button", "prevBtn", 0, true)
prevBtn:AddAnchor("BOTTOMLEFT", background, 40, -40)
prevBtn:SetStyle("login_stage_text_default")
local nextBtn = background:CreateChildWidget("button", "nextBtn", 0, true)
nextBtn:AddAnchor("BOTTOMRIGHT", background, -40, -40)
local stageTitle = background:CreateDrawable(LOGIN_STAGE_TEXT_TEXTURE, "race_title", "background")
stageTitle:AddAnchor("TOPLEFT", background, 20, 20)
local stageProgressWnd = CreateStageProgressWnd("stageProgressWnd", background)
stageProgressWnd:AddAnchor("TOPRIGHT", background, -25, 19)
local MakeParamFromUnit = function()
  local unit = X2LoginCharacter:GetCustomizingUnit()
  unit:InitCustomizerControl()
end
local MakeUnitFromParam = function()
  local unit = X2LoginCharacter:GetCustomizingUnit()
  unit:ApplyCustomizerParamToUnit()
  RefreshCustomizingContentUI()
end
local customSaveLoadWnd = CreateCustomSaveLoadWnd("customSaveLoadWnd", "UIParent")
customSaveLoadWnd:AddAnchor("RIGHT", nextBtn, "LEFT", -20, 0)
customSaveLoadWnd:Show(false)
customSaveLoadWnd:SetPreSaveFunc(MakeParamFromUnit)
customSaveLoadWnd:SetPreLoadFunc(MakeParamFromUnit)
customSaveLoadWnd:SetPostLoadFunc(MakeUnitFromParam)
local IsFrozen = function()
  return X2LoginCharacter:IsFrozen()
end
local SetFreeze = function(frozen)
  X2LoginCharacter:SetFreeze(frozen)
end
local freezewnd = CreateCustomFreezeWnd("freezewnd", background)
freezewnd:AddAnchor("TOPRIGHT", background, -(stageProgressWnd:GetWidth() + 20), 10)
freezewnd:Show(false)
freezewnd.getFunc = IsFrozen
freezewnd.setFunc = SetFreeze
local authMessage = CreateAuthMessageWindow("authMessage", background)
authMessage:AddAnchor("TOP", background, 0, 20)
local CreateSystemAlertWindow = function(id, parent)
  local chatWindow = UIParent:CreateWidget("message", id, parent)
  chatWindow.style:SetSnap(true)
  chatWindow.style:SetShadow(true)
  chatWindow.style:SetColorByKey("scarlet_red")
  chatWindow:SetTimeVisible(2)
  chatWindow:SetMaxLines(1)
  return chatWindow
end
local systemAlertMessage = CreateSystemAlertWindow("systemAlertMessage", background)
systemAlertMessage:SetExtent(UIParent:GetScreenWidth(), 50)
systemAlertMessage:AddAnchor("TOP", "UIParent", "TOP", 0, 180)
systemAlertMessage.style:SetFontSize(FONT_SIZE.XLARGE)
systemAlertMessage.style:SetColorByKey("red")
systemAlertMessage:Show(true)
systemAlertMessage:EnablePick(false)
local prevText = {
  GetUIText(CHARACTER_SELECT_TEXT, "cancelCreate"),
  GetCommonText("prev"),
  GetCommonText("prev")
}
local nextText = {
  GetCommonText("next"),
  GetCommonText("next"),
  GetUIText(CHARACTER_CREATE_TEXT, "toCompleteCreation")
}
if X2LoginCharacter:IsRecustomizing() then
  prevText[1] = GetCommonText("modification_cancel")
  nextText[3] = GetCommonText("modification_complete")
end
local function ShowCreateConfirmPopup()
  ShowDialogCreateNameCharacter(background)
  UpdateNextBtnState(true)
end
local stage
function prevBtn:OnClick()
  prevBtn:Enable(false)
  if stage == STAGE_CREATE then
    X2LoginCharacter:GotoCharacterSelect()
  elseif stage == STAGE_ABILITY then
    X2LoginCharacter:EndCharacterAbility(false)
  elseif stage == STAGE_CUSTOMIZE then
    X2LoginCharacter:EndCharacterCustomize(false)
  end
end
prevBtn:SetHandler("OnClick", prevBtn.OnClick)
function nextBtn:OnClick()
  nextBtn:Enable(false)
  if stage == STAGE_CREATE then
    X2LoginCharacter:EndCharacterCreate(true)
  elseif stage == STAGE_ABILITY then
    do
      local lastAbility = X2LoginCharacter:GetLastAbility()
      local ulcValidation, ulcType = X2LoginCharacter:CheckULCAbilityValidation(lastAbility, false)
      if ulcValidation == false then
        local function DialogHandler(wnd)
          local ulcInfo = X2Player:GetULCInfo(ulcType)
          wnd:SetTitle(GetUIText(COMMON_TEXT, "select_ability"))
          local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, {
            [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("need_ulc_activate2", locale.common.abilityNameWithId(lastAbility), ulcInfo and ulcInfo.name or "")
          })
          wnd:RegisterStack(textbox)
        end
        X2DialogManager:RequestDialog(DialogHandler, background:GetId(), {buttonType = DBT_OK})
      elseif ulcValidation == true then
        X2LoginCharacter:EndCharacterAbility(true)
      else
        nextBtn:Enable(true)
      end
    end
  elseif stage == STAGE_CUSTOMIZE then
    ShowCreateConfirmPopup()
  end
end
nextBtn:SetHandler("OnClick", nextBtn.OnClick)
local function SetStage(newStage)
  if stage == newStage then
    return
  end
  stage = newStage
  if stage == STAGE_CREATE then
    prevBtn:SetText(prevText[1])
    nextBtn:SetText(nextText[1])
    nextBtn:SetStyle("login_stage_text_default")
    stageTitle:SetTextureInfo("race_title")
    customSaveLoadWnd:Show(false)
    freezewnd:Show(false)
    stageProgressWnd:SetPage(1)
  elseif stage == STAGE_ABILITY then
    prevBtn:SetText(prevText[2])
    nextBtn:SetText(nextText[2])
    nextBtn:SetStyle("login_stage_text_default")
    stageTitle:SetTextureInfo("ability_title")
    customSaveLoadWnd:Show(false)
    freezewnd:Show(false)
    stageProgressWnd:SetPage(2)
  elseif stage == STAGE_CUSTOMIZE then
    prevBtn:SetText(prevText[3])
    nextBtn:SetText(nextText[3])
    nextBtn:SetStyle("login_stage_character_create")
    stageTitle:SetTextureInfo("customizing_title")
    customSaveLoadWnd:Show(true)
    freezewnd:Show(true)
    stageProgressWnd:SetPage(3)
  end
end
local function UpdateCreateStageUI(newStage, show)
  prevBtn:Enable(show)
  UpdateNextBtnState(show)
  SetStage(newStage)
  if stage == STAGE_CREATE then
    UpdateCreateRaceUI(show)
  elseif stage == STAGE_ABILITY then
    UpdateCreateAbilityUI(show)
  elseif stage == STAGE_CUSTOMIZE then
    UpdateCreateCustomizingUI(show)
  end
end
local eventHandler = {
  SHOW_CHARACTER_CREATE_WINDOW = function(show)
    UpdateCreateStageUI(STAGE_CREATE, show)
  end,
  SHOW_CHARACTER_CUSTOMIZE_WINDOW = function(show)
    UpdateCreateStageUI(STAGE_CUSTOMIZE, show)
  end,
  SHOW_CHARACTER_ABILITY_WINDOW = function(show, byCutscene)
    if byCutscene then
      UpdateUIByCutScene(show)
      prevBtn:Show(show, 500)
      nextBtn:Show(show, 500)
    else
      UpdateCreateStageUI(STAGE_ABILITY, show)
    end
  end,
  SYSMSG = function(msg)
    systemAlertMessage:AddMessageRefresh(msg)
    systemAlertMessage:Raise()
  end,
  CREATE_CHARACTER_FAILED = function(key)
    local function DialogNoticeHandler(wnd)
      wnd:SetTitle(GetUIText(COMMON_TEXT, "failed_create_characer"))
      local textData = {
        [W_MODULE.ATTRIBUTE.TEXT] = locale:GetNameErrorForCharacter(key)
      }
      wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      function wnd:OkProc()
        if msg == "error_forbid_char_creation" then
          X2LoginCharacter:EndCharacterCreate(false)
        else
          ShowDialogCreateNameCharacter(background)
        end
      end
    end
    X2DialogManager:RequestDialog(DialogNoticeHandler, background:GetId(), {buttonType = DBT_OK})
  end,
  CHANGE_PAY_INFO = function(oldPayMethod, newPayMethod, oldPayLocation, newPayLocation)
    if not X2Player:GetFeatureSet().nexonPcRoom and oldPayLocation ~= newPayLocation and string.find(newPayLocation, "pcbang") == nil then
      local DialogHandler = function(wnd)
        wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "error_message"))
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(MSG_BOX_BODY_TEXT, "pcbang_advantage_off")
        }
        wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      end
      X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId(), {buttonType = DBT_OK})
    end
  end
}
background:SetHandler("OnEvent", function(this, event, ...)
  eventHandler[event](...)
end)
background:RegisterEvent("SHOW_CHARACTER_CREATE_WINDOW")
background:RegisterEvent("SHOW_CHARACTER_CUSTOMIZE_WINDOW")
background:RegisterEvent("SYSMSG")
background:RegisterEvent("SHOW_CHARACTER_ABILITY_WINDOW")
background:RegisterEvent("CREATE_CHARACTER_FAILED")
background:RegisterEvent("CHANGE_PAY_INFO")
function UpdateDevWnd()
end
local function Init()
  local currentStage = X2LoginCharacter:GetCurrentStage()
  UpdateCreateStageUI(currentStage, true)
  UpdateDevWnd()
end
function UpdateNextBtnState(enable)
  if X2World:IsPreSelectCharacterPeriod() then
    if X2LoginCharacter:IsRecustomizing() then
      nextBtn:Enable(enable)
    elseif not X2World:CanPreSelectCharacter() then
      nextBtn:Enable(false)
    elseif GetRemainCreatableCharacterCount() <= 0 then
      nextBtn:Enable(false)
    else
      nextBtn:Enable(enable)
    end
  else
    nextBtn:Enable(enable)
  end
end
function AddAnchorToNextBtn(source, sAnchor, tAnchor, offsetX, offsetY)
  source:AddAnchor(sAnchor, nextBtn, tAnchor, offsetX, offsetY)
end
function AddAnchorToNextBtnBetweenPrevBtn(source, checkTarget)
  local prevBtnOffset, _ = prevBtn:GetOffset()
  prevBtnOffset = prevBtnOffset + prevBtn:GetWidth()
  local nextBtnOffset, _ = nextBtn:GetOffset()
  local offset = (prevBtnOffset + nextBtnOffset) / 2
  local calcOffset = offset + source:GetWidth()
  local checkOffset, _ = checkTarget:GetOffset()
  if calcOffset > checkOffset then
    source:AddAnchor("CENTER", prevBtn, "LEFT", offset - checkTarget:GetWidth() / 4609434218613702656, 0)
  else
    source:AddAnchor("CENTER", prevBtn, "LEFT", offset, 0)
  end
end
Init()
