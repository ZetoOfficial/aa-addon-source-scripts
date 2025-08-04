local uccWindow, uccDoodad
local function CreateUccWindow(id, parent)
  local window = SetViewOfUCCWindow(id, parent)
  window:EnableHidingIsRemove(true)
  local initCategory
  local emblemInfo = {}
  local function InitUccCategory()
    local categoryInfo = X2Ucc:GetUccCategoryInfo()
    if categoryInfo ~= nil then
      local info = {}
      for i = 1, #categoryInfo do
        local mInfo = categoryInfo[i]
        info[i] = {}
        info[i].text = mInfo.name
        if mInfo.subCategories == nil then
        elseif #mInfo.subCategories == 1 and mInfo.subCategories[1].isMain then
          local sInfo = mInfo.subCategories[1]
          info[i].text = sInfo.names
          info[i].value = sInfo.categoryId
          if initCategory == nil then
            initCategory = sInfo.categoryId
          end
          emblemInfo[sInfo.categoryId] = {
            desc = sInfo.desc,
            designs = sInfo.designs
          }
        else
          info[i].opened = true
          info[i].child = {}
          for j = 1, #mInfo.subCategories do
            local sInfo = mInfo.subCategories[j]
            info[i].child[j] = {}
            info[i].child[j].text = sInfo.name
            info[i].child[j].value = sInfo.categoryId
            if initCategory == nil then
              initCategory = sInfo.categoryId
            end
            emblemInfo[sInfo.categoryId] = {
              desc = sInfo.desc,
              designs = sInfo.designs
            }
          end
        end
      end
      window.category.content:SetItemTrees(info)
    end
    function window.category:OnSelChanged()
      local value = self.content:GetSelectedValue()
      if emblemInfo[value] ~= nil then
        window:ChangeDescription(emblemInfo[value].desc)
        local processDesigns = {}
        for i, v in ipairs(emblemInfo[value].designs) do
          table.insert(processDesigns, {info = v})
        end
        window:UpdateDesigns(processDesigns)
      else
        window:ChangeDescription("")
        window:UpdateDesigns(nil)
      end
    end
    function window:ResetCategory()
      window.category.content:SelectWithValue(initCategory)
    end
  end
  InitUccCategory()
  window.buttonSet:UpdateButton("ok", {
    clickFunc = function()
      local types = window:GetTypes()
      if types == nil then
        return
      end
      local uccFrame, moneyString, consumeInfo = X2Ucc:GetMakeUccConsumeInfo(uccDoodad, types.userSampleIndex ~= 0)
      local function DialogHandler(dialog)
        dialog:SetTitle(locale.common.warning)
        local costData
        if consumeInfo ~= nil and itemCount ~= 0 then
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(UCC_TEXT, "check_subscription_consumption", uccFrame.itemInfo.gradeColor, uccFrame.itemInfo.name)
          }
          dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, textData))
          local cautionData = {
            titleInfo = {type = "caution"},
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "confirm_ucc_upload_body")
          }
          dialog:RegisterStack(W_MODULE:Create("titleBox", dialog, W_MODULE.TYPES.SCROLL_TITLE_BOX, cautionData))
          local itemData = {
            itemInfo = consumeInfo.itemInfo,
            stack = {
              X2Bag:CountBagItemByItemType(consumeInfo.itemInfo.itemType),
              consumeInfo.requiredCount
            }
          }
          dialog:RegisterStack(W_MODULE:Create("itemIcon", dialog, W_MODULE.TYPES.ICON_VERTICAL, itemData))
          if moneyString ~= "0" then
            local costData = {
              [W_MODULE.ATTRIBUTE.TYPE] = "cost",
              [W_MODULE.ATTRIBUTE.VALUE] = moneyString
            }
            dialog:RegisterStack(W_MODULE:Create("cost", dialog, W_MODULE.TYPES.VALUE_BOX_DIALOG, costData))
          end
        else
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(UCC_TEXT, "check_consumption", uccFrame.itemInfo.gradeColor, uccFrame.itemInfo.name)
          }
          dialog:RegisterStack(W_MODULE:Create("textbox", dialog, W_MODULE.TYPES.TEXTBOX, textData))
          local costData = {
            [W_MODULE.ATTRIBUTE.TYPE] = "cost",
            [W_MODULE.ATTRIBUTE.VALUE] = moneyString
          }
          dialog:RegisterStack(W_MODULE:Create("cost", dialog, W_MODULE.TYPES.VALUE_BOX_DIALOG, costData))
        end
        function dialog:OkProc()
          local colors = window:GetPatternColors()
          if colors == nil then
            return
          end
          local types = window:GetTypes()
          if types == nil then
            return
          end
          local patternType = types.pattern
          if patternType ~= nil then
            X2Ucc:UploadColors(colors[1].r, colors[1].g, colors[1].b, colors[2].r, colors[2].g, colors[2].b, colors[3].r, colors[3].g, colors[3].b)
          end
          X2Ucc:UploadEmblem(uccDoodad, patternType, types.design, types.userSampleIndex)
          window:Show(false)
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, window:GetId())
    end
  })
  local function OnHide()
    uccWindow = nil
  end
  window:SetHandler("OnHide", OnHide)
  local events = {
    CREATE_ORIGIN_UCC_ITEM = function()
      F_SOUND.PlayUISound("event_gain_ucc_item", true)
    end,
    INTERACTION_END = function()
      window:Show(false)
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(window, events)
  return window
end
local function OpenEmblemUploadUI(doodad)
  if uccWindow == nil then
    uccWindow = CreateUccWindow("uccWindow", "UIParent")
  end
  uccWindow:ResetCategory()
  uccWindow:InitUserSample()
  uccWindow:EnablePatternColors(0)
  uccWindow:Show(true)
  uccDoodad = doodad
end
UIParent:SetEventHandler("OPEN_EMBLEM_UPLOAD_UI", OpenEmblemUploadUI)
