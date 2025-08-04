function ShowInventoryTabMaker(parent, tabIndex, adapter)
  local function DialogHandler(dialog)
    local title = tabIndex ~= nil and GetUIText(INVEN_TEXT, "editGroup") or GetUIText(INVEN_TEXT, "addGroup")
    dialog:SetTitle(title)
    dialog:UseExpandWidth()
    local MAX_DESC_TEXT = 24
    local descModified = tabIndex ~= nil
    local selectCategory = W_MODULE:Create("selectCategory", dialog, W_MODULE.TYPES.TITLE_BOX, {
      title = GetUIText(INVEN_TEXT, "itemGroupSelectorTitle")
    })
    local contentWidth = selectCategory:GetContentWidth()
    local categoryGroup = selectCategory:CreateChildWidget("emptywidget", "categoryGroup", 0, false)
    local inset = 5
    local startOffset = 19
    local numberToDivide = 3
    local lineMaxCount = 8
    local checkLimitWidth = contentWidth / numberToDivide - (inset + startOffset + (numberToDivide - 1))
    local xOffset = 0
    local yOffset = 0
    local checkBtns = {}
    local groupTypes = X2Item:GroupTypes()
    for i, v in ipairs(groupTypes) do
      local name = X2Item:GroupName(v)
      local checkBtn = CreateCheckButton(string.format("checkBtn[%d]", i), categoryGroup, {
        textData = {
          text = name,
          fixedWidth = checkLimitWidth,
          ellipsis = true
        }
      })
      checkBtn:AddAnchor("TOPLEFT", categoryGroup, xOffset, yOffset)
      checkBtn.groupType = v
      checkBtn.groupName = name
      if i % numberToDivide == 0 then
        xOffset = 0
        yOffset = yOffset + checkBtn:GetHeight() + 5
      else
        xOffset = xOffset + checkLimitWidth + inset * 2 + startOffset
      end
      local function OnEnter(self)
        SetTooltip(X2Item:GroupDescription(v), self)
      end
      checkBtn.textButton:SetHandler("OnEnter", OnEnter)
      checkBtns[i] = checkBtn
    end
    if #checkBtns > 1 then
      yOffset = yOffset + checkBtns[1]:GetHeight()
    end
    categoryGroup:SetExtent(contentWidth, yOffset)
    selectCategory:AddBody(categoryGroup)
    dialog:RegisterStack(selectCategory)
    local CreateIconButton = function(id, parent, index)
      local iconButton = parent:CreateChildWidget("button", id, index, true)
      ApplyButtonSkin(iconButton, BUTTON_CONTENTS.BAG_ICON)
      local icon = iconButton:CreateDrawable(TEXTURE_PATH.INVENTORY_DEFAULT, GetInventoryTabIconKey(index), "background")
      icon:AddAnchor("CENTER", iconButton, 0, 0)
      iconButton.icon = icon
      return iconButton
    end
    local selectIcon = W_MODULE:Create("selectIcon", dialog, W_MODULE.TYPES.TITLE_BOX, {
      title = GetUIText(INVEN_TEXT, "iconSelectorTitle")
    })
    local iconGroup = selectIcon:CreateChildWidget("emptywidget", "iconGroup", 0, false)
    xOffset = 0
    yOffset = 0
    local icons = {}
    local iconMaxCount = GetInventoryTabIconMaxCount()
    local prevIconIndex = 0
    local curIconIndex = 0
    local function SelectIcon(index)
      if icons[index] == nil then
        return
      end
      prevIconIndex = curIconIndex
      curIconIndex = index
      local icon = icons[index]
      SetBGPushed(icon, true)
      if prevIconIndex ~= 0 then
        local prevIcon = icons[prevIconIndex]
        SetBGPushed(prevIcon, false)
      end
    end
    for i = 1, iconMaxCount do
      local button = CreateIconButton("iconButton", iconGroup, i)
      button:AddAnchor("TOPLEFT", iconGroup, xOffset, yOffset)
      table.insert(icons, button)
      button.index = i
      xOffset = xOffset + button:GetWidth() + 1
      if i == iconMaxCount / 2 then
        xOffset = 0
        yOffset = button:GetHeight() + 3
      end
      local function OnClick()
        SelectIcon(i)
      end
      ButtonOnClickHandler(button, OnClick)
      local function OnEnableChanged(self, enabled)
        local key = enabled and "default" or "alpha_30"
        button.icon:SetTextureColor(key)
      end
      button:SetHandler("OnEnableChanged", OnEnableChanged)
    end
    yOffset = yOffset + icons[1]:GetHeight()
    iconGroup:SetExtent(xOffset, yOffset)
    selectIcon:AddBody(iconGroup, false, {
      {
        myAnchor = "TOP",
        targetAnchor = "BOTTOM",
        x = 0,
        y = 15
      }
    })
    dialog:RegisterStack(selectIcon)
    local descEdit = W_MODULE:Create("descEdit", dialog, W_MODULE.TYPES.EDITBOX_MULTILINE_TITLE_BOX, {
      titleInfo = {
        title = GetUIText(INVEN_TEXT, "groupDescInputTitle")
      }
    }, {
      [W_MODULE.ATTRIBUTE.MAX_LETTER] = MAX_DESC_TEXT,
      [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_450,
      [W_MODULE.ATTRIBUTE.ON_KEY_DOWN_PROC] = function()
        descModified = true
      end
    })
    dialog:RegisterStack(descEdit)
    local function IsChecked()
      for i, v in ipairs(checkBtns) do
        if v:GetChecked() then
          return true
        end
      end
      return false
    end
    local function GetSelectedCategoryGroupTypes()
      local types = {}
      for i, v in ipairs(checkBtns) do
        if v:GetChecked() then
          table.insert(types, v.groupType)
        end
      end
      return types
    end
    function descEdit:Satisfy()
      return IsChecked() == true
    end
    local selectedGroupNames = {}
    local function UpdateSelectedGroupNames(name, insert)
      if insert then
        table.insert(selectedGroupNames, name)
      else
        local findIndex = 0
        for i, v in ipairs(selectedGroupNames) do
          if name == v then
            findIndex = i
          end
        end
        if findIndex ~= nil then
          table.remove(selectedGroupNames, findIndex)
        end
      end
    end
    local function GetSelectedCategoryNames()
      local str = ""
      for i, v in ipairs(selectedGroupNames) do
        if str == "" then
          str = v
        else
          str = string.format("%s, %s", str, v)
        end
      end
      str = X2Util:UTF8StringLimit(str, MAX_DESC_TEXT, "")
      return str
    end
    local function Init()
      local filterGroups = {}
      local descStr = ""
      if tabIndex ~= nil then
        descStr, _, filterGroups = adapter:TabInfo(tabIndex)
        descEdit:SetData({
          [W_MODULE.ATTRIBUTE.TEXT] = descStr
        })
      end
      local function CheckedGroup(groupType)
        if filterGroups == nil then
          return false
        end
        for i, v in ipairs(filterGroups) do
          if v == groupType then
            return true
          end
        end
        return false
      end
      for i, v in ipairs(checkBtns) do
        local checked = CheckedGroup(v.groupType)
        v:SetChecked(checked)
        function v:CheckBtnCheckChagnedProc(checked)
          dialog:ApplyOkButtonEnablement()
          if descModified then
            return
          end
          UpdateSelectedGroupNames(v.groupName, checked)
          descEdit:SetData({
            [W_MODULE.ATTRIBUTE.TEXT] = GetSelectedCategoryNames()
          })
        end
      end
      local _, iconInfos = adapter:TabInfos()
      for i, v in ipairs(iconInfos) do
        local target = icons[v]
        if i + 1 ~= tabIndex then
          target:Enable(false)
        else
          SelectIcon(target.index)
        end
      end
      if tabIndex == nil then
        for i, v in ipairs(icons) do
          if v:IsEnabled() then
            SelectIcon(v.index)
            break
          end
        end
      end
    end
    Init()
    function dialog:OkProc()
      local descStr = descEdit:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT)
      local selectedGroups = GetSelectedCategoryGroupTypes()
      if tabIndex ~= nil then
        adapter:EditTab(tabIndex, curIconIndex, descStr, selectedGroups)
      else
        local newIndex = adapter:CreateTab(curIconIndex, descStr, selectedGroups)
        adapter:SwitchTab(newIndex)
      end
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
end
