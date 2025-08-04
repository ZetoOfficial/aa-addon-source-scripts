local diaryInstantWindow
local WIDTH = 434
local HEIGHT = 380
local OFFSET = 0
function ClearWebDiaryInstant()
  diaryInstantWindow = nil
end
local function CreateDiaryInstantWindow(id, parent)
  local window = SetViewOfWebbrowserWindow(id, parent, WIDTH, HEIGHT, OFFSET)
  window:SetSounds("web_play_diary")
  window.clearProc = ClearWebDiaryInstant
  return window
end
local function OnToggleWebDiaryInstant(show, data)
  if not X2:IsWebEnable() or not X2Player:GetFeatureSet().use_web_diary then
    return
  end
  if diaryInstantWindow == nil and data ~= nil then
    diaryInstantWindow = CreateDiaryInstantWindow("diaryInstantWindow", "UIParent")
    diaryInstantWindow.webBrowser:RequestPlayDiaryInstant(data.filename)
  end
  if diaryInstantWindow ~= nil then
    diaryInstantWindow:Show(show)
  end
end
ADDON:RegisterContentTriggerFunc(UIC_WEB_PLAY_DIARY_INSTANCE, OnToggleWebDiaryInstant)
