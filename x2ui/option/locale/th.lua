if X2Util:GetGameProvider() == XLGAMES_TH then
  function optionLocale:CreatTitleWidget(parent)
    local textbox = parent:CreateChildWidget("textbox", "titleTextbox", 0, true)
    textbox:SetAutoResize(true)
    return textbox
  end
  function optionLocale:SetTitleExtent(controlType, titleWidget, width, leftInset)
    if controlType == "sliderbar" or controlType == "radiobuttonH" or controlType == "radiobuttonV" or controlType == "subBigTitle" or controlType == "subNormalTitle" then
      titleWidget:SetExtent(width - leftInset * 2, 13)
    else
      titleWidget:SetExtent(170, 13)
    end
  end
  optionLocale.useWebWiki = true
end
