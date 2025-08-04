CRAFT_SEARCH_CONDITION = {PRODUCT = 1, MATERIAL = 2}
CRAFT_STEP = {
  MAIN = 1,
  SUB = 2,
  DETAIL = 3
}
local materialLimitCount = X2Craft:GetCraftingMaterialLimitCount()
local materialNeedNewLine = materialLimitCount > 6
local CreateStepFrame = function(id, parent)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
  frame:SetExtent(150, 20)
  local texturePath = TEXTURE_PATH.CRAFT_POSITION_BUTTON
  local favoriteViewButton = frame:CreateChildWidget("button", "favoriteViewButton", 0, true)
  favoriteViewButton:AddAnchor("LEFT", frame, 0, 0)
  ApplyButtonSkin(favoriteViewButton, BUTTON_CONTENTS.CRAFT_FAVORITE_CATEGORY)
  favoriteViewButton.selected = favoriteViewButton:CreateDrawable(texturePath, "bookmark_sel", "artwork")
  favoriteViewButton.selected:SetVisible(false)
  favoriteViewButton.selected:AddAnchor("CENTER", favoriteViewButton, 0, 0)
  local BUTTON_STYLE = {
    {
      drawableType = "drawable",
      path = texturePath,
      coordsKey = "home"
    },
    {
      drawableType = "drawable",
      path = texturePath,
      coordsKey = "category"
    },
    {
      drawableType = "drawable",
      path = texturePath,
      coordsKey = "detail"
    }
  }
  local selectedKeys = {
    "home_selected",
    "category_selected",
    "detail_selected"
  }
  local step = 3
  for i = 1, step do
    local button = frame:CreateChildWidget("button", "stepButton", i, true)
    ApplyButtonSkin(button, BUTTON_STYLE[i])
    local selected = button:CreateDrawable(texturePath, selectedKeys[i], "artwork")
    selected:SetVisible(false)
    selected:AddAnchor("CENTER", button, 0, 0)
    button.selected = selected
  end
  for i = 1, step - 1 do
    local division = frame:CreateChildWidget("label", "division", i, true)
    division:SetExtent(10, 20)
    division:SetText("<")
    division.style:SetColorByKey("default")
  end
  local widgets = {
    frame.stepButton[1],
    frame.division[1],
    frame.stepButton[2],
    frame.division[2],
    frame.stepButton[3]
  }
  local offset = favoriteViewButton:GetWidth() + 12
  for i = 1, #widgets do
    widgets[i]:AddAnchor("LEFT", frame, offset, 0)
    offset = offset + widgets[i]:GetWidth()
  end
  local curStep = CRAFT_STEP.MAIN
  function frame:SetStep(step)
    for i = 1, #widgets do
      widgets[i]:Show(false)
    end
    for i = 1, #self.stepButton do
      self.stepButton[i]:Show(i <= step)
      self.stepButton[i].selected:SetVisible(false)
    end
    for i = 1, #self.division do
      self.division[i]:Show(i <= step - 1)
    end
    curStep = step
    self.stepButton[curStep].selected:SetVisible(true)
  end
  function frame:ExceptionByCategory(a, actabilityGroup)
    self.stepButton[2]:Enable(a ~= 0 or actabilityGroup ~= 0)
  end
  function frame:GetStep()
    return curStep
  end
  return frame
end
local CreateSearchFrame = function(id, parent)
  local inset = 5
  local barFrame = parent:CreateChildWidget("emptywidget", id, 0, true)
  barFrame:SetExtent(parent:GetWidth() - MARGIN.WINDOW_SIDE * 2, 35)
  local bg = barFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg", "background")
  bg:SetTextureColor("bg_01")
  bg:AddAnchor("TOPLEFT", barFrame, -5, 0)
  bg:AddAnchor("BOTTOMRIGHT", barFrame, 5, 0)
  local categoryACombo = W_CTRL.CreateComboBox("categoryACombo", barFrame)
  categoryACombo:AddAnchor("LEFT", barFrame, inset, 0)
  categoryACombo:SetEllipsis(true)
  categoryACombo:ShowDropdownTooltip(true)
  local actCombo = W_CTRL.CreateComboBox("actCombo", barFrame)
  actCombo:AddAnchor("LEFT", categoryACombo, "RIGHT", inset, 0)
  actCombo:SetEllipsis(true)
  actCombo:ShowDropdownTooltip(true)
  local editbox = W_CTRL.CreateAutocomplete("editbox", barFrame)
  editbox:SetHeight(DEFAULT_SIZE.EDIT_HEIGHT)
  editbox:AddAnchor("LEFT", actCombo, "RIGHT", inset, 0)
  editbox:SetAutocomplete("item", "craftProduct")
  editbox:CreateGuideText(locale.auction.guideText, ALIGN_LEFT, EDITBOX_GUIDE_INSET)
  local searchButton = barFrame:CreateChildWidget("button", "searchButton", 0, true)
  searchButton:SetText(GetUIText(COMMON_TEXT, "search"))
  searchButton:SetStyle("text_default")
  searchButton:AddAnchor("LEFT", editbox, "RIGHT", 3, 0)
  local resetBtn = barFrame:CreateChildWidget("button", "resetBtn", 0, true)
  ApplyButtonSkin(resetBtn, BUTTON_STYLE.RESET_BIG)
  resetBtn:AddAnchor("LEFT", searchButton, "RIGHT", 0, 0)
  local radioData = {
    {
      text = GetUIText(COMMON_TEXT, "crafting_product"),
      value = 1
    },
    {
      text = GetUIText(AUCTION_TEXT, "item_group_material"),
      value = 2
    }
  }
  local radioWidth, ridioHeight = 0, 0
  local conditionRadio = CreateRadioGroup("conditionRadio", barFrame, "vertical")
  conditionRadio:AddAnchor("LEFT", resetBtn, "RIGHT", 3, 0)
  conditionRadio:SetAutoWidth(true)
  conditionRadio:SetFontSize(FONT_SIZE.SMALL)
  conditionRadio:SetData(radioData)
  conditionRadio:Check(CRAFT_SEARCH_CONDITION.PRODUCT)
  barFrame.conditionRadio = conditionRadio
  radioWidth = conditionRadio:GetWidth()
  local line = CreateLine(barFrame, "TYPE1")
  line:SetWidth(barFrame:GetWidth())
  line:AddAnchor("BOTTOMLEFT", barFrame, 0, MARGIN.WINDOW_SIDE / 4609434218613702656)
  local leftWidth = barFrame:GetWidth() - resetBtn:GetWidth() - searchButton:GetWidth() - radioWidth - MARGIN.WINDOW_SIDE * 4609434218613702656
  categoryACombo:SetWidth(leftWidth * 4599075939470750515)
  actCombo:SetWidth(leftWidth * 4597814931575086776)
  editbox:SetWidth(leftWidth * 4601958243232267633)
  return barFrame
end
local CreateCategoryAPage = function(id, parent)
  local window = parent:CreateChildWidget("emptywidget", id, 0, true)
  window:SetExtent(parent:GetWidth() - MARGIN.WINDOW_SIDE * 2, parent:GetHeight() * 4605380978949069210)
  local CreateSubCategory = function(id, parent)
    local category = parent:CreateChildWidget("label", id, 0, true)
    category:SetHeight(GetLayoutSetCrafting().APage.descFontSzie + 4)
    category:EnablePick(false)
    category.style:SetFontSize(GetLayoutSetCrafting().APage.descFontSzie)
    category.style:SetColorByKey("default")
    local bg = category:CreateDrawable(TEXTURE_PATH.CRAFT_TEXT_BOX, "text_box", "background")
    bg:AddAnchor("TOPLEFT", category, -2, -2)
    bg:AddAnchor("BOTTOMRIGHT", category, 2, 1)
    return category
  end
  for i = 1, 9 do
    local button = window:CreateChildWidget("button", "button", i, true)
    local deco = button:CreateImageDrawable(INVALID_ICON_PATH, "artwork")
    deco:AddAnchor("LEFT", button, 0, 0)
    button.deco = deco
    local strFrame = button:CreateChildWidget("emptywidget", "strFrame", 0, true)
    strFrame:EnablePick(false)
    local name = button:CreateChildWidget("label", "name", 0, true)
    name:EnablePick(false)
    name:AddAnchor("TOP", strFrame, 0, 0)
    name:SetHeight(GetLayoutSetCrafting().APage.titleFontSize)
    name.style:SetFontSize(GetLayoutSetCrafting().APage.titleFontSize)
    name.style:SetColorByKey("middle_title")
    local category1 = CreateSubCategory("category1", button)
    category1:AddAnchor("TOP", name, "BOTTOM", 0, 10)
    local category2 = CreateSubCategory("category2", button)
    category2:AddAnchor("TOP", category1, "BOTTOM", 0, 5)
    local category3 = CreateSubCategory("category3", button)
    category3:AddAnchor("TOP", category2, "BOTTOM", 0, 5)
  end
  function window:Init()
    for i, v in ipairs(self.button) do
      self.button[i]:Show(false)
      self.button[i].category1:Show(false)
      self.button[i].category2:Show(false)
      self.button[i].category3:Show(false)
    end
  end
  local BUTTON_STYLE = {
    EQUIPMENT = {
      drawableType = "drawable",
      path = TEXTURE_PATH.CRAFT_EQUIPMENT_A_CATEGORY,
      coordsKey = "big_btn"
    },
    DEFAULT = {
      drawableType = "drawable",
      path = TEXTURE_PATH.CRAFT_DEFAULT_A_CATEGORY,
      coordsKey = "middle_btn"
    }
  }
  function window:SetButtonStyle(button, isEquipmentCategory)
    if isEquipmentCategory then
      ApplyButtonSkin(button, BUTTON_STYLE.EQUIPMENT)
      local width = button:GetWidth() - 280
      button.name:SetWidth(width)
      button.deco:RemoveAllAnchors()
      button.deco:SetTexture(TEXTURE_PATH.CRAFT_EQUIPMENT_A_CATEGORY)
      button.deco:AddAnchor("RIGHT", button, 0, 0)
      button.category1:SetWidth(width)
      button.category2:SetWidth(width)
      button.category3:SetWidth(width)
      button.strFrame:SetWidth(width)
      button.strFrame:RemoveAllAnchors()
      button.strFrame:AddAnchor("LEFT", button, GetLayoutSetCrafting().APage.equipmentTitleOffset, 0)
    else
      ApplyButtonSkin(button, BUTTON_STYLE.DEFAULT)
      local width = button:GetWidth() - 100
      button.name:SetWidth(width)
      button.deco:RemoveAllAnchors()
      button.deco:SetTexture(TEXTURE_PATH.CRAFT_DEFAULT_A_CATEGORY)
      button.deco:AddAnchor("LEFT", button, 0, 0)
      button.category1:SetWidth(width)
      button.category2:SetWidth(width)
      button.category3:SetWidth(width)
      button.strFrame:SetWidth(width)
      button.strFrame:RemoveAllAnchors()
      button.strFrame:AddAnchor("RIGHT", button, -10, 0)
    end
  end
  return window
end
local CreateCategoryBPage = function(id, parent)
  local window = parent:CreateChildWidget("emptywidget", id, 0, true)
  window:SetExtent(parent:GetWidth() - MARGIN.WINDOW_SIDE * 2, parent:GetHeight() * 4605380978949069210)
  local function CreateDefaultPage()
    local defaultPage = window:CreateChildWidget("emptywidget", "defaultPage", 0, true)
    defaultPage:AddAnchor("TOPLEFT", window, 0, 0)
    defaultPage:AddAnchor("BOTTOMRIGHT", window, 0, 0)
    local texturePath = TEXTURE_PATH.CRAFT_2ND_CATEGORY
    local bg = defaultPage:CreateDrawable(texturePath, "bg_img", "background")
    bg:AddAnchor("BOTTOMRIGHT", defaultPage, 0, 0)
    local STYLE = {
      drawableType = "drawable",
      path = texturePath,
      coordsKey = "btn"
    }
    local offsetY = 0
    for i = 1, 10 do
      local button = defaultPage:CreateChildWidget("button", "button", i, true)
      ApplyButtonSkin(button, STYLE)
      local offsetX = i % 2 == 0 and button:GetWidth() + 4 or 0
      button:AddAnchor("TOPLEFT", defaultPage, offsetX, offsetY)
      offsetY = offsetY + (i % 2 == 0 and button:GetHeight() + 4 or 0)
      local textWidth = button:GetWidth() - 20
      local name = button:CreateChildWidget("label", "name", 0, true)
      name:SetExtent(textWidth, GetLayoutSetCrafting().BPage.titleFontSize)
      name:EnablePick(false)
      name.style:SetFontSize(FONT_SIZE.XXLARGE)
      name.style:SetColorByKey("middle_title")
      local inset = 10
      local desc = button:CreateChildWidget("textbox", "desc", 0, true)
      desc:SetExtent(textWidth, 50)
      desc:SetLineSpace(TEXTBOX_LINE_SPACE.SMALL)
      desc:EnablePick(false)
      desc:AddAnchor("TOP", name, "BOTTOM", 0, inset)
      desc.style:SetFontSize(GetLayoutSetCrafting().BPage.descFontSzie)
      desc.style:SetColorByKey("default")
      desc:SetAutoResize(true)
      function button:FillData(info)
        self:Show(true)
        self.category = info.type
        self.name:SetText(info.name)
        self.desc:SetText(info.desc)
        self.name:RemoveAllAnchors()
        local offset = self.desc:GetTextLength() > 0 and 0 or -(self.desc:GetHeight() / 2) + -(inset / 2)
        self.name:AddAnchor("CENTER", button, 0, offset)
      end
    end
    function defaultPage:Init()
      for i = 1, #self.button do
        self.button[i]:Show(false)
        self.button[i].category = nil
      end
    end
  end
  local function CreateEquipmentPage()
    local equipmentPage = window:CreateChildWidget("emptywidget", "equipmentPage", 0, true)
    equipmentPage:AddAnchor("TOPLEFT", window, 0, 0)
    equipmentPage:AddAnchor("BOTTOMRIGHT", window, 0, 0)
    local SMALL_EQUIPMENT = {
      drawableType = "drawable",
      path = TEXTURE_PATH.CRAFT_EQUIPMENT_B_CATEGORY,
      coordsKey = "small_btn"
    }
    local deco = equipmentPage:CreateDrawable(TEXTURE_PATH.CRAFT_EQUIPMENT_B_CATEGORY, "char_img", "background")
    deco:AddAnchor("TOP", equipmentPage, 0, 0)
    local guide = equipmentPage:CreateChildWidget("textbox", "guide", 0, true)
    guide:SetExtent(180, FONT_SIZE.MIDDLE)
    guide:SetAutoResize(true)
    guide:SetText(GetUIText(COMMON_TEXT, "select_equipment_to_craft"))
    guide:AddAnchor("BOTTOM", deco, 0, -10)
    guide.style:SetColorByKey("default")
    local intervalIndex = {
      5,
      8,
      10,
      17
    }
    local function CheckIntervel(index)
      for i, v in ipairs(intervalIndex) do
        if v == index then
          return true
        end
      end
      return false
    end
    local offsetY = 0
    local categories = X2Craft:GetEquipmentBCateoryInfo()
    for i = 1, #categories do
      local categoryInfo = categories[i]
      local button = equipmentPage:CreateChildWidget("button", "button", i, true)
      button:Show(true)
      ApplyButtonSkin(button, SMALL_EQUIPMENT)
      button.category = categoryInfo.type
      local deco = button:CreateDrawable(TEXTURE_PATH.CRAFT_EQUIPMENT_B_CATEGORY, categoryInfo.deco_key, "background")
      deco:AddAnchor("LEFT", button, 0, 0)
      button.deco = deco
      local name = button:CreateChildWidget("label", "name", 0, true)
      name:SetExtent(100, FONT_SIZE.MIDDLE)
      name:EnablePick(false)
      name:AddAnchor("RIGHT", button, -26, 0)
      name.style:SetAlign(ALIGN_LEFT)
      name.style:SetColorByKey("middle_title")
      name:SetText(categoryInfo.name)
      if i >= 10 then
        if i == 10 then
          offsetY = 0
        end
        button:AddAnchor("TOPRIGHT", equipmentPage, 0, offsetY)
      else
        button:AddAnchor("TOPLEFT", equipmentPage, 0, offsetY)
      end
      offsetY = offsetY + button:GetHeight() + 4
      if CheckIntervel(i) then
        offsetY = offsetY + 18
      end
      function button:FillData(enable)
        self:Enable(enable)
      end
    end
    function equipmentPage:Init()
      for i, v in ipairs(self.button) do
        self.button[i]:Enable(false)
      end
    end
  end
  CreateDefaultPage()
  CreateEquipmentPage()
  function window:SetPage(categoryA)
    if X2Craft:IsEquipmnetACategory(categoryA) then
      self.defaultPage:Show(false)
      self.equipmentPage:Init()
      self.equipmentPage:Show(true)
    else
      self.defaultPage:Show(true)
      self.defaultPage:Init()
      self.equipmentPage:Show(false)
    end
  end
  function window:GetCurrentPageButtons(categoryA)
    if X2Craft:IsEquipmnetACategory(categoryA) then
      return self.equipmentPage.button
    else
      return self.defaultPage.button
    end
  end
  return window
end
local function CreateDetailPage(id, parent)
  local categoryListFontSize = FONT_SIZE.LARGE
  local countListFontSize = FONT_SIZE.MIDDLE
  local categoryListHeight = FONT_SIZE.MIDDLE
  local detailPage = UIParent:CreateWidget("emptywidget", id, parent)
  detailPage:SetExtent(parent:GetWidth() - MARGIN.WINDOW_SIDE * 2, parent:GetHeight() * 4605380978949069210)
  local detailRightWidth = GetLayoutSetCrafting().DetailPage.rightSectionWidth
  local function CreateCraftStepFrame(id, parent)
    local frame = W_MODULE:Create(id, parent, W_MODULE.TYPES.TITLE_BOX, {
      title = GetUIText(COMMON_TEXT, "craft_step")
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.DEFAULT,
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        MARGIN.WINDOW_SIDE,
        10,
        MARGIN.WINDOW_SIDE,
        17
      },
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = detailRightWidth
    })
    local stepInfo = frame:CreateChildWidget("emptywidget", "stepInfo", 0, true)
    stepInfo:SetWidth(frame:GetWidth() - MARGIN.WINDOW_SIDE * 2)
    local stepName = stepInfo:CreateChildWidget("label", "stepName", 0, true)
    stepName:SetExtent(stepInfo:GetWidth(), FONT_SIZE.MIDDLE)
    stepName.style:SetAlign(ALIGN_LEFT)
    stepName.style:SetColorByKey("default")
    stepName:AddAnchor("TOPLEFT", stepInfo, 0, 0)
    local texturePath = "ui/craft/step_button.dds"
    local STEP = {
      drawableType = "drawable",
      path = texturePath,
      coordsKey = "circle"
    }
    local line = stepInfo:CreateColorDrawableByKey("craft_step_enable", "background")
    line:SetExtent(stepInfo:GetWidth(), 2)
    local offset = 0
    local max = 10
    local buttonGap = 0
    for i = 1, max do
      local button = stepInfo:CreateChildWidget("button", "button", i, true)
      ApplyButtonSkin(button, STEP)
      button:AddAnchor("BOTTOMLEFT", stepInfo, offset, 0)
      if buttonGap == 0 then
        buttonGap = (stepInfo:GetWidth() - button:GetWidth() * max) / (max - 1)
      end
      offset = offset + button:GetWidth() + buttonGap
      local selected = button:CreateDrawable(texturePath, "circle_selected", "background")
      selected:SetVisible(false)
      selected:AddAnchor("CENTER", button, 0, 0)
      button.selected = selected
    end
    local warning = stepInfo:CreateChildWidget("textbox", "warning", 0, true)
    warning:Show(false)
    warning:SetExtent(stepInfo:GetWidth(), FONT_SIZE.MIDDLE)
    warning.style:SetColorByKey("red")
    warning:SetText(GetUIText(COMMON_TEXT, "craft_has_no_step"))
    warning:SetAutoResize(true)
    warning:AddAnchor("CENTER", line, 0, 0)
    function frame:Init()
      stepName:SetText("")
      for i = 1, #frame.button do
        frame.button[i]:Show(false)
        frame.button[i].selected:SetVisible(false)
        frame.button[i]:ReleaseHandler("OnEnter")
        frame.button[i].craftType = 0
      end
      line:SetVisible(false)
      warning:Show(false)
    end
    local function Disable()
      line:SetVisible(true)
      line:RemoveAllAnchors()
      line:AddAnchor("LEFT", frame.button[1], 0, 0)
      line:AddAnchor("RIGHT", frame.button[#frame.button], 0, 0)
      line:SetTextureColor("craft_step_disable")
      warning:Show(GetLayoutSetCrafting().DetailPage.showNoStepWarning)
      for i = 1, #frame.button do
        frame.button[i]:Show(true)
        frame.button[i]:Enable(false)
      end
    end
    local function SetStep(info, current)
      line:SetVisible(true)
      line:RemoveAllAnchors()
      line:AddAnchor("LEFT", frame.button[1], 0, 0)
      line:AddAnchor("RIGHT", frame.button[#info], 0, 0)
      line:SetTextureColor("craft_step_enable")
      for i, v in ipairs(info) do
        local button = frame.button[i]
        button:Show(true)
        button:Enable(true)
        button.selected:SetVisible(i == current)
        button.craftType = v
        local function OnEnter(self)
          SetTooltip(X2Craft:GetCraftName(v), self)
        end
        button:SetHandler("OnEnter", OnEnter)
      end
    end
    function frame:FillData(info)
      self:Init()
      if info == nil then
        Disable()
        return
      end
      local str = string.format("%s %s", info.name, GetUIText(TOOLTIP_TEXT, "skill_level", tostring(info.currentStep)))
      stepName:SetText(str)
      SetStep(info.component, info.currentStep)
    end
    stepInfo:SetHeight(stepName:GetHeight() + 7 + stepInfo.button[1]:GetHeight())
    frame:AddBody(stepInfo)
    frame.button = stepInfo.button
    return frame
  end
  local stepFrame = CreateCraftStepFrame("stepFrame", detailPage)
  stepFrame:AddAnchor("TOPRIGHT", detailPage, 0, 0)
  local CreateLabel = function(id, parent, text)
    local label = parent:CreateChildWidget("label", id, 0, true)
    label:SetExtent(parent:GetWidth(), FONT_SIZE.MIDDLE)
    label.style:SetAlign(ALIGN_LEFT)
    label.style:SetColorByKey("default")
    label.style:SetEllipsis(true)
    F_TEXT.ApplyAutoEllipsisTooltipText(label)
    function label:UpdateText(add)
      self:Show(add ~= "")
      self:SetText(F_TEXT.SetColonFormat(text, add))
    end
    return label
  end
  local function CreateProductInfoFrame(id, parent, window)
    local frame = W_MODULE:Create(id, parent, W_MODULE.TYPES.TITLE_BOX, {
      title = GetUIText(COMMON_TEXT, "craft_info"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "craft_guide_tooltip")
    }, {
      [W_MODULE.ATTRIBUTE.LAYOUT_PRESET] = W_MODULE.LAYOUT_PRESET_TYPE.DEFAULT,
      [W_MODULE.ATTRIBUTE.BODY_INSET] = {
        MARGIN.WINDOW_SIDE,
        10,
        MARGIN.WINDOW_SIDE,
        10
      },
      [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = detailRightWidth
    })
    local width = frame:GetWidth() - MARGIN.WINDOW_SIDE * 2
    local productInfo = frame:CreateChildWidget("emptywidget", "productInfo", 0, true)
    productInfo:SetExtent(width, 305)
    local item = CreateIconButton("item", productInfo)
    item:SetExtent(ICON_SIZE.SLAVE, ICON_SIZE.SLAVE)
    item:AddAnchor("TOPLEFT", productInfo, 0, 0)
    frame.item = item
    local inset = 5
    local name = productInfo:CreateChildWidget("textbox", "name", 0, true)
    name:SetExtent(productInfo:GetWidth() - item:GetWidth() - inset, FONT_SIZE.LARGE)
    name:SetAutoResize(true)
    name:AddAnchor("LEFT", item, "RIGHT", inset, 0)
    name.style:SetAlign(ALIGN_LEFT)
    local doodad = CreateLabel("doodad", productInfo, GetUIText(CRAFT_TEXT, "require_doodad"))
    doodad:AddAnchor("TOPLEFT", item, "BOTTOMLEFT", 0, 10)
    local actability = CreateLabel("actability", productInfo, GetUIText(COMMON_TEXT, "require_actability"))
    actability:AddAnchor("TOPLEFT", doodad, "BOTTOMLEFT", 0, 5)
    frame.actability = actability
    local statusBarFrame = W_BAR.CreateStatusBar("statusBar", productInfo, "craft")
    statusBarFrame:SetWidth(width)
    statusBarFrame:AddAnchor("TOPLEFT", actability, "BOTTOMLEFT", 0, 8)
    frame.statusBarFrame = statusBarFrame
    local shadowDeco = statusBarFrame:CreateDrawable(TEXTURE_PATH.DEFAULT, "gage_shadow", "artwork")
    statusBarFrame.statusBar:AddAnchorChildToBar(shadowDeco, "TOPLEFT", "TOPRIGHT", 0, 0)
    statusBarFrame.shadowDeco = shadowDeco
    local valueStr = statusBarFrame:CreateChildWidget("textbox", "valueStr", 0, true)
    valueStr:SetExtent(width, statusBarFrame:GetHeight())
    valueStr:AddAnchor("CENTER", statusBarFrame, 0, 0)
    valueStr.style:SetFontSize(FONT_SIZE.SMALL)
    local OnEnter = function(self)
      if self.tip == "" then
        return
      end
      SetTooltip(self.tip, self)
    end
    valueStr:SetHandler("OnEnter", OnEnter)
    local line = CreateLine(productInfo, "TYPE1")
    line:SetWidth(productInfo:GetWidth())
    line:AddAnchor("TOPLEFT", statusBarFrame, "BOTTOMLEFT", 0, 10)
    local resourcesTitle = productInfo:CreateChildWidget("label", "resourcesTitle", 0, false)
    resourcesTitle:SetAutoResize(true)
    resourcesTitle:SetHeight(FONT_SIZE.MIDDLE)
    resourcesTitle.style:SetColorByKey("default")
    resourcesTitle:SetText(GetUIText(COMMON_TEXT, "require_resources"))
    resourcesTitle:AddAnchor("TOPLEFT", line, "BOTTOMLEFT", 0, 10)
    local data = {
      maxIconCount = materialLimitCount,
      iconType = "constant",
      [W_MODULE.ATTRIBUTE.ICON_SIZE] = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_40),
      handlerFunc = {
        {
          handler = "OnContentUpdated",
          func = function(self, arg1, arg2, arg3)
            if arg1 ~= "stack_count_changed" then
              return
            end
            window:ResourceButtonContentUpdated()
            local prevStack = self:GetStack()
            self:SetStack(arg2, prevStack[2])
          end
        }
      }
    }
    local iconGroup = W_MODULE:Create("iconGroup", productInfo, W_MODULE.TYPES.ICON_GROUP, data)
    iconGroup:SetWidth(productInfo:GetWidth())
    iconGroup:AddAnchor("TOPLEFT", resourcesTitle, "BOTTOMLEFT", 0, 5)
    frame.iconGroup = iconGroup
    local laborPower = W_MODULE:Create("laborPower", productInfo, W_MODULE.TYPES.VALUE_BOX, {
      [W_MODULE.ATTRIBUTE.TYPE] = "labor_power",
      [W_MODULE.ATTRIBUTE.VALUE] = 0
    }, {
      [W_MODULE.ATTRIBUTE.SHOW_BG] = false
    })
    laborPower:SetWidth(productInfo:GetWidth())
    laborPower:AddAnchor("BOTTOMLEFT", productInfo, "BOTTOMLEFT", 0, 0)
    frame.laborPower = laborPower
    local cost = W_MODULE:Create("cost", productInfo, W_MODULE.TYPES.VALUE_BOX, {
      [W_MODULE.ATTRIBUTE.TYPE] = "cost",
      [W_MODULE.ATTRIBUTE.VALUE] = 0
    }, {
      [W_MODULE.ATTRIBUTE.SHOW_BG] = false
    })
    cost:SetWidth(productInfo:GetWidth())
    cost:AddAnchor("BOTTOMLEFT", laborPower, "TOPLEFT", 0, 0)
    function frame:Init()
      item:Init()
      name:SetText("")
      doodad:SetText("")
      actability:SetText("")
      statusBarFrame:Show(false)
      statusBarFrame.valueStr.tip = ""
      iconGroup:Clear()
      laborPower:Show(false)
      cost:Show(false)
    end
    function frame:FillProductData(info, stack, nameStr)
      item:SetInfo(info)
      item:SetStack(stack)
      name:SetText(nameStr)
      local gradeColor = F_COLOR.Hex2Dec(info.gradeColor)
      F_COLOR.ApplyTextColor(name, gradeColor)
      name:SetHeight(name:GetTextHeight())
    end
    function frame:FillConditionData(info)
      if info.doodad_name ~= nil then
        doodad:UpdateText(info.doodad_name)
      end
    end
    function frame:FillResourcesData(money, discount, moneySatisfied, materialItemInfo)
      local colorKey = "default"
      local additionalText
      if discount ~= nil and discount > 0 then
        additionalText = string.format("(%s)", GetUIText(COMMON_TEXT, "house_package_demolish_discount", tostring(math.floor(discount / 10))))
        colorKey = "green"
      end
      if not moneySatisfied then
        colorKey = "red"
      end
      local data = {
        [W_MODULE.ATTRIBUTE.TYPE] = "cost",
        [W_MODULE.ATTRIBUTE.TEXT] = additionalText,
        [W_MODULE.ATTRIBUTE.VALUE] = money,
        colorKey = colorKey
      }
      cost:SetData(data)
      cost:Show(true)
      local iconGroupData = iconGroup:GetData()
      local info = {}
      for i, v in ipairs(materialItemInfo) do
        local data = {
          info = materialItemInfo[i].item_info,
          stack = {
            materialItemInfo[i].count,
            materialItemInfo[i].amount
          }
        }
        table.insert(info, data)
      end
      iconGroupData.iconInfo = info
      iconGroup:SetData(iconGroupData)
    end
    frame:AddBody(productInfo)
    return frame
  end
  local productInfoFrame = CreateProductInfoFrame("productInfoFrame", detailPage, parent)
  productInfoFrame:AddAnchor("TOPRIGHT", stepFrame, "BOTTOMRIGHT", 0, 0)
  local function CreateButtonFrame(id, parent)
    local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
    frame:SetWidth(detailRightWidth)
    local buttonSet = W_MODULE:Create("buttonSet", frame, W_MODULE.TYPES.BUTTON_SET)
    buttonSet:AddAnchor("RIGHT", frame, 0, 0)
    buttonSet:AddButton("cancelBtn", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
      enable = false
    })
    buttonSet:AddButton("craftBtn", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
      enable = false
    })
    local spinner = W_ETC.CreateSpinner("spinner", buttonSet)
    spinner:AddAnchor("LEFT", frame, 0, 0)
    frame.spinner = spinner
    function frame:Init()
      self:EnableFrame(false, false)
      spinner:SetMinMaxValues(1, 1)
    end
    function frame:EnableFrame(craftable, cancelable)
      if spinner:IsEnabled() ~= craftable then
        spinner:SetEnable(craftable)
      end
      buttonSet:UpdateButton("craftBtn", {enable = craftable})
      buttonSet:UpdateButton("cancelBtn", {enable = cancelable})
    end
    frame:SetHeight(spinner:GetHeight())
    frame:Show(false)
    return frame
  end
  local buttonFrame = CreateButtonFrame("buttonFrame", detailPage)
  buttonFrame:AddAnchor("BOTTOMRIGHT", detailPage, 0, 0)
  detailPage.buttonFrame = buttonFrame
  local function CreateCraftOrderFrame(id, parent)
    local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
    frame:SetWidth(detailRightWidth)
    local buttonSet = W_MODULE:Create("buttonSet", frame, W_MODULE.TYPES.BUTTON_SET)
    buttonSet:AddAnchor("RIGHT", frame, 0, 0)
    if X2Player:GetFeatureSet().useCraftOrder then
      buttonSet:AddButton("showBoardBtn", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "toggle_craft_order_board"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT
      })
      buttonSet:AddButton("makeOrderBtn", {
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "make_craft_order_sheet"),
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT
      })
    end
    buttonSet:AddButton("linkBtn", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "share"),
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT
    })
    function frame:Init()
      self:EnableFrame(false, false)
    end
    function frame:EnableFrame(enable, linkEnable)
      if X2Player:GetFeatureSet().useCraftOrder then
        buttonSet:UpdateButton("makeOrderBtn", {
          enable = enable and UIParent:GetPermission(UIC_MAKE_CRAFT_ORDER)
        })
        buttonSet:UpdateButton("showBoardBtn", {
          enable = UIParent:GetPermission(UIC_CRAFT_ORDER)
        })
      end
      buttonSet:UpdateButton("linkBtn", {enable = linkEnable})
    end
    frame:SetHeight(buttonSet:GetHeight())
    frame:Show(false)
    return frame
  end
  local craftOrderFrame = CreateCraftOrderFrame("craftOrderFrame", detailPage)
  craftOrderFrame:AddAnchor("BOTTOMRIGHT", detailPage, 0, 0)
  detailPage.craftOrderFrame = craftOrderFrame
  local leftWidth = detailPage:GetWidth() - detailRightWidth - MARGIN.WINDOW_SIDE / 4609434218613702656
  local checkBgHeight = 23
  local categoryList = W_CTRL.CreateScrollListBox("categoryList", detailPage, parent, "TYPE11")
  categoryList:SetExtent(leftWidth, detailPage:GetHeight() - checkBgHeight - 35)
  categoryList:AddAnchor("TOPLEFT", detailPage, 0, checkBgHeight)
  categoryList.content:UseChildStyle(true)
  categoryList.content:EnableSelectParent(false)
  categoryList.content.itemStyle:SetFontSize(FONT_SIZE.LARGE)
  categoryList.content.childStyle:SetFontSize(FONT_SIZE.MIDDLE)
  categoryList.content.itemStyle:SetAlign(ALIGN_LEFT)
  categoryList.content:SetTreeTypeIndent(true, 20, 20)
  categoryList.content:SetHeight(categoryListHeight)
  categoryList.content:ShowTooltip(true)
  categoryList.content:SetSubTextOffset(20, 0, true)
  categoryList.content.childStyle:SetColorByKey("default")
  categoryList:SetTreeImage()
  local bg = detailPage:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg", "artwork")
  bg:SetTextureColor("bg_01")
  bg:SetExtent(leftWidth, checkBgHeight)
  bg:AddAnchor("TOPLEFT", detailPage, 0, 0)
  categoryList.bg:RemoveAllAnchors()
  categoryList.bg:AddAnchor("TOPLEFT", detailPage, 0, 0)
  categoryList.bg:AddAnchor("BOTTOMRIGHT", categoryList, 0, 0)
  local initData = {
    textData = {
      text = GetUIText(COMMON_TEXT, "show_craftable_list"),
      fixedWidth = categoryList:GetWidth() - 25,
      ellipsis = true
    }
  }
  local craftableCheck = CreateCheckButton("craftableCheck", detailPage, initData)
  craftableCheck:AddAnchor("LEFT", bg, 5, 0)
  detailPage.craftableCheck = craftableCheck
  function detailPage:Init()
    stepFrame:Init()
    productInfoFrame:Init()
    buttonFrame:Init()
    craftOrderFrame:Init()
  end
  return detailPage
end
function SetViewOfCraftingWindow(id, parent)
  local windowWidth = GetLayoutSetCrafting().windowWidth
  local window = CreateWindow(id, parent, "craft_book")
  window:SetTitle(locale.craft.craftBook)
  local height = 630
  function window:MakeOriginWindowPos()
    if window == nil then
      return
    end
    window:RemoveAllAnchors()
    window:SetExtent(windowWidth, height)
    window:AddAnchor("CENTER", "UIParent", 0, 0)
  end
  window:SetExtent(windowWidth, height)
  window:SetSounds("craft")
  local stepFrame = CreateStepFrame("stetFrame", window)
  window.stepFrame = stepFrame
  local searchBar = CreateSearchFrame("searchBar", window)
  searchBar:AddAnchor("TOP", window, 0, MARGIN.WINDOW_TITLE)
  window.searchBar = searchBar
  stepFrame:AddAnchor("BOTTOMLEFT", searchBar, "TOPLEFT", 5, 0)
  local offset = MARGIN.WINDOW_SIDE * 4608083138725491507
  local CategoryAPage = CreateCategoryAPage("CategoryAPage", window)
  CategoryAPage:Show(true)
  CategoryAPage:AddAnchor("TOP", searchBar, "BOTTOM", 0, offset)
  window.CategoryAPage = CategoryAPage
  local CategoryBPage = CreateCategoryBPage("CategoryBPage", window)
  CategoryBPage:AddAnchor("TOP", searchBar, "BOTTOM", 0, offset)
  CategoryBPage:Show(false)
  window.CategoryBPage = CategoryBPage
  local detailPage = CreateDetailPage("detailPage", window)
  detailPage:Show(false)
  detailPage:AddAnchor("TOP", searchBar, "BOTTOM", 0, offset)
  window.detailPage = detailPage
  return window
end
