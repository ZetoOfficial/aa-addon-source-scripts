local interfaceAddonOptions = {
  {id = OIT_OPTION_CUSTOM_ADDON_FONTs_DESCRIBE_TEXT},
  {id = OIT_OPTION_CUSTOM_ADDON_UI_DESCRIBE_TEXT}
}
RegisterOptionItem(interfaceAddonOptions)
function CreateInterfaceAddonOptionFrame(parent, subFrameIndex)
  local localePath = optionTexts.addon
  local frame = CreateOptionSubFrame(parent, subFrameIndex)
  frame:InsertNewOption("checkbox", localePath.useKrFonts, nil, OIT_OPTION_USE_KR_FONTS)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  frame:InsertNewOption("checkbox", localePath.customAddonFonts, nil, OIT_OPTION_CUSTOM_ADDON_FONTS)
  frame:InsertNewOption("textbox", localePath.customAddonFontsDescribe, nil, OIT_OPTION_CUSTOM_ADDON_FONTs_DESCRIBE_TEXT, nil)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  frame:InsertNewOption("checkbox", localePath.customAddonUi, nil, OIT_OPTION_CUSTOM_ADDON_UI)
  frame:InsertNewOption("textbox", localePath.customAddonUiDescribe, nil, OIT_OPTION_CUSTOM_ADDON_UI_DESCRIBE_TEXT, nil)
  return frame
end
