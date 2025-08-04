local CreateSecondPasswordDialog = function(id, parent)
  local window = CreateWindow(id, parent)
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_350))
  window:SetTitle(GetUIText(SECOND_PASSWORD_TEXT, "setting_second_password"))
  window:AddAnchor("CENTER", parent, 0, 0)
  window:EnableHidingIsRemove(true)
  window:RegisterStack(W_MODULE:Create("content", window, W_MODULE.TYPES.TEXTBOX, {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(SECOND_PASSWORD_TEXT, "setting_content")
  }))
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("modify", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(SECOND_PASSWORD_TEXT, "password_modify"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
      X2Security:StartSecondPasswordChange()
    end
  })
  buttonSet:AddButton("clear", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(SECOND_PASSWORD_TEXT, "password_lift"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
      X2Security:StartSecondPasswordClear()
    end
  })
  buttonSet:AddButton("clearOnWeb", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(SECOND_PASSWORD_TEXT, "password_web_lift"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      window:Show(false)
      X2Security:StartSecondPasswordWebClear()
    end
  })
  window:RegisterStack(buttonSet)
  window:ApplyAutoHeightByStack()
  local OnHide = function()
    secondPassword.dialog = nil
  end
  window:SetHandler("OnHide", OnHide)
  return window
end
local function ToggleSecondPasswordDialog(show)
  if show and secondPassword.dialog == nil then
    secondPassword.dialog = CreateSecondPasswordDialog("secondPassword.dialog", "UIParent")
  end
  if secondPassword.dialog ~= nil then
    secondPassword.dialog:Show(show)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_INTERACT_SECOND_PASSWORD, ToggleSecondPasswordDialog)
local ShowRecommentUsingSecondPasswordDialog = function()
  local DecorateFunc = function(wnd)
    wnd:SetTitle(locale.secondPassword.recommendSecondPasswordTitle)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "second_password_content")
    }
    wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
  end
  X2DialogManager:RequestDialog(DecorateFunc, UIParent:GetId(), {buttonType = DBT_OK})
end
UIParent:SetEventHandler("SHOW_RECOMMEND_USING_SECOND_PASSWORD", ShowRecommentUsingSecondPasswordDialog)
