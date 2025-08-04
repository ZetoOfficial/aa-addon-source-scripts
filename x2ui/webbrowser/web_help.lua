local helpWindow
local OFFSET = 84
local TYPE = "NONE"
function ClearWebHelp()
  helpWindow = nil
  TYPE = "NONE"
end
local function CreateHelpWindow(id, parent)
  local window = SetViewOfWebbrowserWindow(id, parent, webbrowserLocale.wiki.width, webbrowserLocale.wiki.height, OFFSET)
  window:SetSounds("web_play_diary")
  window.clearProc = ClearWebHelp
  return window
end
local featureSet = X2Player:GetFeatureSet()
local function OnToggleWebHelp(show)
  if not X2:IsWebEnable() or not featureSet.use_web_help then
    return
  end
  if show == nil then
    show = helpWindow == nil and true or not helpWindow:IsVisible()
  end
  if show then
    if webbrowserLocale.help.useEmbededWebBrowser then
      if helpWindow == nil then
        helpWindow = CreateHelpWindow("helpWindow", "UIParent")
        X2Player:RequestHelp(helpWindow.webBrowser:GetId())
      end
      helpWindow:Show(show)
    else
      X2Player:RequestHelp("")
    end
  elseif helpWindow ~= nil then
    helpWindow:Show(show)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_WEB_HELP, OnToggleWebHelp)
