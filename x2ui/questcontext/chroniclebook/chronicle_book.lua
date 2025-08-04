local chronicleBookWnd
local featureSet = X2Player:GetFeatureSet()
if featureSet ~= nil and featureSet.chronicle_info == true then
  chronicleBookWnd = CreateChronicleBook("chronicleBookWnd", "UIParent")
end
function ToggleChronicleBookWindow(show, info)
  if chronicleBookWnd == nil then
    return
  end
  if show == nil then
    show = not chronicleBookWnd:IsVisible()
  end
  if show == true and info ~= nil then
    chronicleBookWnd:OpenChronicleTabList(info.main, info.depth, info.key)
  end
  chronicleBookWnd:Show(show)
end
ADDON:RegisterContentTriggerFunc(UIC_CHRONICLE_BOOK_WND, ToggleChronicleBookWindow)
