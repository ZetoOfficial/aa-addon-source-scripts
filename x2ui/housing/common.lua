function CreateStepItemIconFrame(parent, constructionStep, isUseUpdate)
  if parent.materialIcon ~= nil and isUseUpdate ~= true then
    return
  end
  if parent.materialIcon == nil then
    isUseUpdate = false
  end
  local stepLabelHeight = 15
  local stepArrowTextureWidth = 0
  local stepArrowTextureInset = 3
  local SetLaborItemIcon = function(materialIcon)
    materialIcon:SetIconDirectly({
      icon = "Game\\ui\\icon\\labor.dds"
    })
  end
  local SetLaborItemTooltip = function(materialIcon)
    function materialIcon:OnEnter()
      SetTooltip(locale.attribute("labor_power"), materialIcon)
    end
    materialIcon:SetHandler("OnEnter", materialIcon.OnEnter)
  end
  local function GetIconFrameWidth(stepCnt)
    if stepCnt == 1 then
      return ICON_SIZE.DEFAULT
    end
    local arrowCnt = 4
    if stepCnt <= 4 then
      arrowCnt = stepCnt - 1
    else
      stepCnt = 4
    end
    return ICON_SIZE.DEFAULT * stepCnt + (stepArrowTextureWidth + stepArrowTextureInset * 2) * arrowCnt
  end
  local GetRowCount = function(stepCnt)
    if stepCnt % 4 == 0 then
      return stepCnt / 4
    else
      return math.floor(stepCnt / 4 + 1)
    end
  end
  local function GetIconFrameHeight(stepCnt)
    return GetRowCount(stepCnt) * (ICON_SIZE.DEFAULT + stepLabelHeight) + (GetRowCount(stepCnt) - 1) * 8
  end
  local iconFrame
  if isUseUpdate == true then
    iconFrame = parent.iconFrame
    if iconFrame.steps ~= nil then
      for n = 1, #iconFrame.steps do
        if parent.materialIcon[iconFrame.steps[n]] then
          if parent.materialIcon[iconFrame.steps[n]].arrow then
            parent.materialIcon[iconFrame.steps[n]].arrow:Show(false)
          end
          parent.materialIcon[iconFrame.steps[n]]:Show(false)
          parent.materialIcon[iconFrame.steps[n]]:RemoveAllAnchors()
        end
      end
      iconFrame.steps = nil
    end
  else
    iconFrame = parent:CreateChildWidget("emptywidget", "iconFrame", 0, true)
    iconFrame:Show(true)
    parent.materialIcon = {}
  end
  iconFrame.steps = {}
  if constructionStep == nil then
    iconFrame:SetExtent(GetIconFrameWidth(1), GetIconFrameHeight(1))
  else
    for i = 1, #constructionStep do
      local itemInfo = constructionStep[i]
      local materialIcon = parent.materialIcon[itemInfo.step]
      if parent.materialIcon[itemInfo.step] ~= nil then
        materialIcon:Show(true)
        materialIcon.stepLabel:SetText(tostring(itemInfo.needActions))
      else
        materialIcon = CreateIconButton(string.format("materialIcon[%d]", itemInfo.step), parent)
        materialIcon.arrow = nil
        parent.materialIcon[itemInfo.step] = materialIcon
        local stepLabel = W_CTRL.CreateLabel("stepLabel", materialIcon)
        stepLabel:SetExtent(20, stepLabelHeight)
        stepLabel:SetAutoResize(true)
        stepLabel:AddAnchor("TOP", materialIcon, "BOTTOM", 0, 2)
        stepLabel.style:SetFontSize(FONT_SIZE.SMALL)
        stepLabel:SetText(tostring(itemInfo.needActions))
        materialIcon.stepLabel = stepLabel
      end
      if materialIcon ~= nil then
        table.insert(iconFrame.steps, itemInfo.step)
        local index = math.floor((i - 1) % 4)
        local col = index * ICON_SIZE.DEFAULT + index * (stepArrowTextureWidth + stepArrowTextureInset * 2)
        local row = math.floor((i - 1) / 4) * (ICON_SIZE.DEFAULT + stepLabelHeight + 8)
        materialIcon:AddAnchor("TOPLEFT", iconFrame, col, row)
      end
      if itemInfo.isLaborPower == true then
        SetLaborItemIcon(materialIcon)
        SetLaborItemTooltip(materialIcon)
      else
        materialIcon:SetInfo(itemInfo)
        materialIcon:SetStack(itemInfo.consumeItemStack)
      end
      if i < #constructionStep then
        if materialIcon.arrow ~= nil then
          materialIcon.arrow:Show(true)
        else
          local stepArrow = W_ICON.CreateArrowIcon(materialIcon)
          stepArrow:AddAnchor("LEFT", materialIcon, "RIGHT", 1, 2)
          materialIcon.arrow = stepArrow
        end
        if stepArrowTextureWidth == 0 then
          stepArrowTextureWidth = materialIcon.arrow:GetWidth()
        end
      end
    end
    iconFrame:SetExtent(GetIconFrameWidth(#constructionStep), GetIconFrameHeight(#constructionStep))
  end
  if isUseUpdate ~= true then
    parent:AddBody(iconFrame, false, {
      {
        myAnchor = "TOP",
        targetAnchor = "BOTTOM",
        x = 0,
        y = 20
      }
    })
  end
end
