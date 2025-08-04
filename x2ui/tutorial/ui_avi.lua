if X2Player:GetFeatureSet().ui_avi then
  do
    local CreateUiAviWindow = function(id, parent)
      local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
      local window = CreateWindow(id, parent)
      window:ApplyUIScale(false)
      window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900), 430)
      window:AddAnchor("CENTER", "UIParent", 0, 0)
      window:SetTitle(locale.tutorial.uiAvi)
      local categoryListHeight = FONT_SIZE.MIDDLE
      local categoryList = W_CTRL.CreateScrollListBox("categoryList", window, window)
      categoryList:SetExtent(194, 360)
      categoryList:AddAnchor("TOPLEFT", window, sideMargin + 5, titleMargin)
      categoryList.content:UseChildStyle(true)
      categoryList.content:EnableSelectParent(false)
      categoryList.content:SetInset(5, 5, 8, 5)
      categoryList.content.itemStyle:SetFontSize(FONT_SIZE.LARGE)
      categoryList.content.childStyle:SetFontSize(FONT_SIZE.MIDDLE)
      categoryList.content.itemStyle:SetAlign(ALIGN_LEFT)
      categoryList.content:SetTreeTypeIndent(true, 20, 20)
      categoryList.content:SetHeight(categoryListHeight)
      categoryList.content:ShowTooltip(true)
      local aviTable = X2Tutorial:GetUiAviTable()
      categoryList:SetItemTrees(aviTable)
      categoryList.content.childStyle:SetColorByKey("default")
      categoryList:SetTreeImage()
      local avi = window:CreateChildWidget("avi", "avi", 0, true)
      window.avi:SetExtent(640, 360)
      window.avi:RemoveAllAnchors()
      window.avi:AddAnchor("TOPLEFT", categoryList, "TOPRIGHT", sideMargin, 0)
      window.avi:Show(true)
      function categoryList:OnSelChanged()
        local value = self:GetSelectedValue()
        window.avi:SetAviNum(value)
      end
      function window:ShowProc()
        avi:Show(true)
      end
      function window:OnHide()
        avi:Show(false)
      end
      window:SetHandler("OnHide", window.OnHide)
      return window
    end
    local uiAviWindow
    local function OnToggleUiAvi()
      if uiAviWindow == nil then
        uiAviWindow = CreateUiAviWindow("UiAviWindow", "UIParent")
        uiAviWindow:Show(true)
        uiAviWindow.avi:Show(true)
      else
        uiAviWindow:Show(not uiAviWindow:IsVisible())
      end
    end
    ADDON:RegisterContentTriggerFunc(UIC_UI_AVI, OnToggleUiAvi)
  end
end
