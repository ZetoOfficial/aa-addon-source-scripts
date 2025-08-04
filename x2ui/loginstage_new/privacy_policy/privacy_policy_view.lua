local CreateTextBoxScrollWnd = function(parent, id)
  local scrollWnd = CreateScrollWindow(parent, id, 0)
  scrollWnd:SetHeight(90)
  scrollWnd:AddAnchor("TOPLEFT", parent, "BOTTOMLEFT", 0, 0)
  scrollWnd:AddAnchor("TOPRIGHT", parent, "BOTTOMRIGHT", -10, 0)
  scrollWnd:ResetScroll(0)
  return scrollWnd
end
local CreateTextBodyWidget = function(parent, id, str, height)
  local bodyWidget = parent:CreateChildWidget("textbox", id, 0, true)
  bodyWidget:AddAnchor("TOPLEFT", parent, 0, height)
  bodyWidget:SetExtent(parent:GetWidth(), FONT_SIZE.MIDDLE)
  bodyWidget:SetAutoResize(true)
  bodyWidget.style:SetAlign(ALIGN_LEFT)
  bodyWidget.style:SetColorByKey("default")
  bodyWidget:SetText(str)
  return bodyWidget
end
local function SetTextBoxScrollBody(scrollWnd, termsType)
  local texts = X2World:GetTermsText(termsType)
  if texts == nil then
    scrollWnd:ResetScroll(0)
    return
  end
  if scrollWnd.content ~= nil then
    local size = 0
    local str
    for i = 1, #texts do
      if str == nil then
        str = texts[i]
      else
        str = F_TEXT.SetEnterString(str, texts[i])
      end
      if i % 20 == 0 then
        local textBodyWidget = CreateTextBodyWidget(scrollWnd.content, tostring(i), str, size)
        size = size + textBodyWidget:GetHeight()
        str = nil
      end
    end
    if str ~= nil then
      local textBodyWidget = CreateTextBodyWidget(scrollWnd.content, tostring(#texts), str, size)
      size = size + textBodyWidget:GetHeight()
    end
    scrollWnd:ResetScroll(size)
  end
end
function CreatePrivacyPolicytWnd(id)
  local wnd = CreateWindow(id, "UIParent")
  wnd:SetWindowModal(true)
  wnd:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680), 540)
  wnd:AddAnchor("CENTER", "UIParent", 0, 0)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "service_terms_agree_title"))
  wnd.titleBar:EnableDrag(false)
  local termsData = {
    title = GetUIText(COMMON_TEXT, "terms_title")
  }
  local termsTitleBox = W_MODULE:Create("termsTitleBox", wnd, W_MODULE.TYPES.TITLE_BOX, termsData)
  wnd:RegisterStack(termsTitleBox)
  local termsScrollWnd = CreateTextBoxScrollWnd(termsTitleBox, "termsScrollWnd")
  termsTitleBox:AddBody(termsScrollWnd)
  termsTitleBox.isInit = false
  local termsCheckData = {
    text = GetUIText(COMMON_TEXT, "terms_agree_check_box")
  }
  local termsAgreeCheckbox = W_MODULE:Create("termsAgreeCheck", wnd, W_MODULE.TYPES.CHECKBOX, termsCheckData)
  wnd:RegisterStack(termsAgreeCheckbox, 0)
  local privacyData = {
    title = GetUIText(COMMON_TEXT, "privacy_policy_title")
  }
  local privacyTitleBox = W_MODULE:Create("privacyTitleBox", wnd, W_MODULE.TYPES.TITLE_BOX, privacyData)
  wnd:RegisterStack(privacyTitleBox, 0)
  local privacyScrollWnd = CreateTextBoxScrollWnd(privacyTitleBox, "privacyScrollWnd")
  privacyTitleBox:AddBody(privacyScrollWnd)
  privacyTitleBox.isInit = false
  local privacyCheckData = {
    text = GetUIText(COMMON_TEXT, "terms_agree_check_box")
  }
  local privacyAgreeCheckbox = W_MODULE:Create("privacyAgreeCheck", wnd, W_MODULE.TYPES.CHECKBOX, privacyCheckData)
  wnd:RegisterStack(privacyAgreeCheckbox, 0)
  local provideInformData = {
    title = GetUIText(COMMON_TEXT, "provide_information_title")
  }
  local provideInformTitleBox = W_MODULE:Create("provideInformTitleBox", wnd, W_MODULE.TYPES.TITLE_BOX, provideInformData)
  wnd:RegisterStack(provideInformTitleBox, 0)
  local provideInformScrollWnd = CreateTextBoxScrollWnd(provideInformTitleBox, "provideInformScrollWnd")
  provideInformTitleBox:AddBody(provideInformScrollWnd)
  provideInformTitleBox.isInit = false
  local provideInformCheckData = {
    text = GetUIText(COMMON_TEXT, "terms_agree_check_box")
  }
  local provideInformAgreeCheckbox = W_MODULE:Create("provideInformAgreeCheck", wnd, W_MODULE.TYPES.CHECKBOX, provideInformCheckData)
  wnd:RegisterStack(provideInformAgreeCheckbox, 0)
  local allAgreeBtn = wnd:CreateChildWidget("button", "allAgreeBtn", 0, true)
  allAgreeBtn:SetText(GetUIText(COMMON_TEXT, "terms_all_agree_btn"))
  allAgreeBtn:SetStyle("text_default")
  allAgreeBtn:AddAnchor("TOP", provideInformAgreeCheckbox, "BOTTOM", 0, 25)
  wnd.allAgreeBtn = allAgreeBtn
  function wnd.titleBar.closeButton:OnClick()
    local DialogHandler = function(wnd)
      wnd:SetTitle(GetUIText(COMMON_TEXT, "terms_not_agree_title"))
      local msgData = {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "terms_not_agree_msg")
      }
      wnd:RegisterStack(W_MODULE:Create("topTextbox", wnd, W_MODULE.TYPES.TEXTBOX, msgData))
      function wnd:OkProc()
        X2World:LeaveWorld(EXIT_CLIENT)
      end
    end
    X2DialogManager:RequestDialog(DialogHandler, wnd:GetId())
  end
  wnd.titleBar.closeButton:SetHandler("OnClick", wnd.titleBar.closeButton.OnClick)
  local function UpdateAllAgreeButtonText(text)
    if text ~= nil and allAgreeBtn:IsEnabled() == true then
      allAgreeBtn:SetText(text)
    end
  end
  local function OnClickAgreeCheckBox()
    if termsAgreeCheckbox ~= nil and privacyAgreeCheckbox ~= nil then
      if termsAgreeCheckbox:GetData() == true and privacyAgreeCheckbox:GetData() == true and provideInformAgreeCheckbox:GetData() == true then
        UpdateAllAgreeButtonText(GetUIText(COMMON_TEXT, "ok"))
      else
        UpdateAllAgreeButtonText(GetUIText(COMMON_TEXT, "terms_all_agree_btn"))
      end
    end
  end
  local termsCheckBox = {
    text = GetUIText(COMMON_TEXT, "terms_agree_check_box"),
    checkChangedProc = OnClickAgreeCheckBox
  }
  termsAgreeCheckbox:SetData(termsCheckBox)
  local privacyCheckBox = {
    text = GetUIText(COMMON_TEXT, "terms_agree_check_box"),
    checkChangedProc = OnClickAgreeCheckBox
  }
  privacyAgreeCheckbox:SetData(privacyCheckBox)
  local provideInformCheckBox = {
    text = GetUIText(COMMON_TEXT, "terms_agree_check_box"),
    checkChangedProc = OnClickAgreeCheckBox
  }
  provideInformAgreeCheckbox:SetData(provideInformCheckBox)
  local function AllAgreeBtnFunc()
    if termsAgreeCheckbox == nil or privacyAgreeCheckbox == nil or provideInformAgreeCheckbox == nil then
      return
    end
    if termsAgreeCheckbox:GetData() == false then
      termsAgreeCheckbox:SetChecked(true, false)
    end
    if privacyAgreeCheckbox:GetData() == false then
      privacyAgreeCheckbox:SetChecked(true, false)
    end
    if provideInformAgreeCheckbox:GetData() == false then
      provideInformAgreeCheckbox:SetChecked(true, false)
    end
    local result = X2World:PrivacyPolicyAgree()
    if result == true then
      termsAgreeCheckbox:SetEnableModule(false)
      privacyAgreeCheckbox:SetEnableModule(false)
      provideInformAgreeCheckbox:SetEnableModule(false)
      if allAgreeBtn then
        allAgreeBtn:Enable(false)
      end
    end
  end
  ButtonOnClickHandler(allAgreeBtn, AllAgreeBtnFunc)
  local function SetUseTermText()
    if wnd.termsTitleBox.isInit == true then
      return
    end
    SetTextBoxScrollBody(termsScrollWnd, TERMS_TYPE_USE)
    wnd.termsTitleBox.isInit = true
  end
  local function SetPrivacyPolicyText()
    if wnd.privacyTitleBox.isInit == true then
      return
    end
    SetTextBoxScrollBody(privacyScrollWnd, TERMS_TYPE_PRIVACY_POLICY)
    wnd.privacyTitleBox.isInit = true
  end
  local function SetProvideInformationText()
    if wnd.provideInformTitleBox.isInit == true then
      return
    end
    SetTextBoxScrollBody(provideInformScrollWnd, TERMS_TYPE_PROVIDE_INFORMATION)
    wnd.provideInformTitleBox.isInit = true
  end
  function wnd:ResetButton()
    if allAgreeBtn then
      allAgreeBtn:Enable(true)
    end
    if termsAgreeCheckbox then
      termsAgreeCheckbox:SetChecked(false, false)
      termsAgreeCheckbox:SetEnableModule(true)
    end
    if privacyAgreeCheckbox then
      privacyAgreeCheckbox:SetChecked(false, false)
      privacyAgreeCheckbox:SetEnableModule(true)
    end
    if provideInformAgreeCheckbox then
      provideInformAgreeCheckbox:SetChecked(false, false)
      provideInformAgreeCheckbox:SetEnableModule(true)
    end
  end
  function wnd:ReloadTermsText()
    SetUseTermText()
    SetPrivacyPolicyText()
    SetProvideInformationText()
  end
  local _, yOffset = F_LAYOUT.GetExtentWidgets(wnd.titleBar, allAgreeBtn)
  wnd:SetHeight(10 + yOffset + allAgreeBtn:GetHeight() / 2)
  return wnd
end
