local SetUIScale = function(value)
  if value ~= nil then
    UIParent:SetUIScale(tonumber(value), false)
  end
end
local GetDefaultUIScaleByResolution = function(screenWidth, screenHeight)
  if screenWidth < 1280 or screenHeight < 864 then
    return 4605831338911806259
  else
    return 1
  end
end
function SetDefaultUIScaleByResolution(screenWidth, screenHeight, immediatlyeApply)
  UIParent:SetUIScale(GetDefaultUIScaleByResolution(screenWidth, screenHeight), immediatlyeApply)
end
local MakeResolutionControl = function(frame)
  frame.resolutionOption = {}
  frame.resolutionOption[1] = OIT_R_DESIREWIDTH
  frame.resolutionOption[2] = OIT_R_DESIREHEIGHT
  local resolutionControl = frame:InsertNewOption("combobox", optionTexts.graphic.resolution, true, OIT_R_DESIREWIDTH)
  frame.resolutionControl = resolutionControl
  function resolutionControl:Init()
    local curWidth = GetOptionItemValue(frame.resolutionOption[1])
    local curHeight = GetOptionItemValue(frame.resolutionOption[2])
    self:Clear()
    self:SetVisibleItemCount(MAX_COMBOBOX_LIMIT_COUNT)
    local datas = {}
    local resolutionListCount = X2Option:GetResolutionCount()
    local selected = 0
    for i = 1, resolutionListCount do
      local width, height, bpp = X2Option:GetResolution(i)
      local data = {
        text = string.format("%d x %d", width, height),
        value = i
      }
      table.insert(datas, data)
      if width == curWidth and height == curHeight then
        selected = i
      end
    end
    self:AppendItems(datas, false)
    self:Select(selected)
  end
  function resolutionControl:Save()
    local resolutionIndex = self:GetSelectedIndex()
    if resolutionIndex == nil then
      return
    end
    local width, height, bpp = X2Option:GetResolution(resolutionIndex)
    local curWidth = GetOptionItemValue(frame.resolutionOption[1])
    local curHeight = GetOptionItemValue(frame.resolutionOption[2])
    if curWidth == width and curHeight == height then
      return
    end
    SetOptionItemValue(frame.resolutionOption[1], width)
    SetOptionItemValue(frame.resolutionOption[2], height)
    local selectedFullScreenWindowMode = frame.screenModeControl:GetChecked() == 3
    if selectedFullScreenWindowMode then
      width, height, bpp = X2Option:GetResolution(X2Option:GetResolutionCount())
    end
    SetDefaultUIScaleByResolution(width, height, true)
  end
end
local MakeScreenModeControl = function(frame)
  local screenModeControl = frame:InsertNewOption("radiobuttonV", optionTexts.graphic.screenMode, true, OIT_R_FULLSCREEN)
  function screenModeControl:Init()
    local optionIndex = self:GetIndexByValue(GetOptionItemValue(OIT_R_FULLSCREEN))
    self:Check(optionIndex, false)
  end
  function screenModeControl:Save()
    local screenMode = self:GetCheckedData()
    SetOptionItemValue(OIT_R_FULLSCREEN, screenMode)
  end
  frame.screenModeControl = screenModeControl
end
local GammaValToControlVal = function(val)
  if val == nil or val < 4602678819172646912 or val > 4609434218613702656 then
    return 0
  end
  return (val - 4602678819172646912) * 100
end
local MakeRenderThreadControl = function(frame)
  local isSupported = UIParent:IsRenderThreadSupported()
  local checkRenderThread = frame:InsertNewOption("checkbox", optionTexts.graphic.renderThread, nil, OIT_NEXT_R_MULTITHREADED)
  checkRenderThread:Enable(isSupported)
  function checkRenderThread:Init()
    if isSupported then
      local enable = GetOptionItemValue(OIT_NEXT_R_MULTITHREADED)
      self:SetChecked(enable, false)
    else
      self:SetChecked(0, false)
    end
  end
  function checkRenderThread:Save()
    local value = self:GetChecked() and 1 or 0
    SetOptionItemValue(OIT_NEXT_R_MULTITHREADED, value)
  end
end
local MakeDirectXControl = function(frame)
  local IsDX11Supported = UIParent:IsDX11Supported()
  local directXControl = frame:InsertNewOption("radiobuttonH", optionTexts.graphic.directX, true, OIT_NEXT_R_DRIVER)
  directXControl:Enable(IsDX11Supported)
  local function CheckRadioButton(dxMode)
    if IsDX11Supported then
      if dxMode == "DX9" then
        directXControl:Check(1, false)
      else
        directXControl:Check(2, false)
      end
    else
      directXControl:Check(1, false)
    end
  end
  function directXControl:UpdateValue(dataValue)
    if dataValue == nil then
      return
    end
    CheckRadioButton(dataValue)
  end
  function directXControl:Init()
    local dxMode = GetOptionItemValue(OIT_NEXT_R_DRIVER)
    CheckRadioButton(dxMode)
  end
  function directXControl:Save()
    local value = self:GetChecked()
    if value == 1 then
      SetOptionItemValue(OIT_NEXT_R_DRIVER, "DX9")
    else
      SetOptionItemValue(OIT_NEXT_R_DRIVER, "DX10")
    end
  end
end
local MakePixelSyncControl = function(frame)
  local pixelSyncControl = frame:InsertNewOption("checkbox", optionTexts.graphic.pixelSync, nil, OIT_R_PIXELSYNC)
  function pixelSyncControl:Init()
    local pixelSyncValue = GetOptionItemValue(OIT_R_PIXELSYNC)
    if pixelSyncValue == 6 then
      self:SetChecked(1, false)
    else
      self:SetChecked(0, false)
    end
  end
  function pixelSyncControl:Save()
    if self:GetChecked() then
      SetOptionItemValue(OIT_R_PIXELSYNC, 6)
    else
      SetOptionItemValue(OIT_R_PIXELSYNC, 0)
    end
  end
end
local ControlValToGammaVal = function(val)
  if val < 0 or val > 100 or val == nil then
    return nil
  end
  return val / 100 + 4602678819172646912
end
local FormatVal = function(val, useFloat)
  if useFloat then
    val = string.format("%.1f", val)
  else
    val = tostring(math.floor(val))
  end
  return val
end
local function CreateSliderWithValue(frame, textInfo, optionType, min, max, useFloat)
  local slider = frame:InsertNewOption("sliderbar", textInfo, nil, optionType, nil, true)
  slider:SetMinMaxValues(min, max)
  slider:SetValue(min, false)
  local width = slider:GetExtent()
  slider:SetWidth(width - 37)
  if useFloat then
    slider:SetValueStep(4591870180066957722)
  end
  local valLabel = W_CTRL.CreateLabel("valLabel", slider)
  valLabel:SetExtent(30, 20)
  valLabel:AddAnchor("LEFT", slider, "RIGHT", 5, 0)
  valLabel.style:SetColorByKey("blue")
  valLabel.style:SetFontSize(FONT_SIZE.LARGE)
  slider.valLabel = valLabel
  local function OnSliderChanged(self, arg)
    local value = self:GetValue() or min
    valLabel:SetText(FormatVal(value, useFloat))
  end
  slider:SetHandler("OnSliderChanged", OnSliderChanged)
  function slider:Init()
    local val = GetOptionItemValue(optionType)
    if val < min then
      val = min
    end
    if val > max then
      val = max
    end
    valLabel:SetText(FormatVal(val, useFloat))
    self:SetValue(val, false)
  end
  function slider:Save()
    SetOptionItemValue(optionType, self:GetValue())
  end
  return slider
end
local function MakeGammaControl(frame)
  local gammaControl = frame:InsertNewOption("sliderbar", optionTexts.graphic.gamma, nil, OIT_R_GAMMA, nil, true)
  gammaControl:SetMinMaxValues(0, 100)
  gammaControl:SetValue(50, false)
  local width = gammaControl:GetExtent()
  gammaControl:SetWidth(width - 37)
  local gammaValLabel = W_CTRL.CreateLabel(".gammaValLabel", gammaControl)
  gammaValLabel:SetExtent(30, 20)
  gammaValLabel:AddAnchor("LEFT", gammaControl, "RIGHT", 5, 0)
  gammaValLabel.style:SetColorByKey("blue")
  gammaValLabel.style:SetFontSize(FONT_SIZE.LARGE)
  gammaControl.gammaValLabel = gammaValLabel
  function gammaControl:OnSliderChanged(arg)
    local controlValue = self:GetValue() or 0
    gammaValLabel:SetText(tostring(math.floor(controlValue - 50)))
  end
  gammaControl:SetHandler("OnSliderChanged", gammaControl.OnSliderChanged)
  function gammaControl:Init()
    local controlValue = GammaValToControlVal(GetOptionItemValue(OIT_R_GAMMA))
    controlValue = controlValue + 4547007122018943789
    if controlValue ~= nil then
      gammaValLabel:SetText(tostring(math.floor(controlValue - 50)))
      self:SetValue(controlValue, false)
    end
  end
  function gammaControl:Save()
    local gammaValue = ControlValToGammaVal(math.floor(self:GetValue()))
    SetOptionItemValue(OIT_R_GAMMA, gammaValue)
  end
end
local minFpsLimit = 30
local maxFpsLimit = 150
local function LimitMaxFpsVal(val)
  if val < minFpsLimit then
    return minFpsLimit
  end
  if val > maxFpsLimit then
    return maxFpsLimit
  end
  return val
end
local function MakeMaxFpsControl(frame)
  local maxfpsControl = frame:InsertNewOption("sliderbar", optionTexts.graphic.maxfps, nil, OIT_SYS_MAX_FPS, nil, true)
  maxfpsControl:SetMinMaxValues(minFpsLimit, maxFpsLimit)
  maxfpsControl:SetValue(120, false)
  local width = maxfpsControl:GetExtent()
  maxfpsControl:SetWidth(width - 37)
  local maxfpsValLabel = W_CTRL.CreateLabel(".maxfpsValLabel", maxfpsControl)
  maxfpsValLabel:SetExtent(30, 20)
  maxfpsValLabel:AddAnchor("LEFT", maxfpsControl, "RIGHT", 5, 0)
  maxfpsValLabel.style:SetColorByKey("blue")
  maxfpsValLabel.style:SetFontSize(FONT_SIZE.LARGE)
  local maxfpsChk = CreateCheckButton(".maxfpsChk", maxfpsControl, {
    textData = {
      text = GetUIText(OPTION_TEXT, "option_window_full_screen")
    }
  })
  maxfpsChk:AddAnchor("CENTER", maxfpsControl, "TOP", 0, -12)
  function maxfpsControl:OnSliderChanged(arg)
    local controlValue = self:GetValue() or 0
    maxfpsValLabel:SetText(tostring(math.floor(controlValue)))
  end
  maxfpsControl:SetHandler("OnSliderChanged", maxfpsControl.OnSliderChanged)
  function maxfpsControl:Init()
    local controlValue = LimitMaxFpsVal(GetOptionItemValue(OIT_SYS_MAX_FPS))
    if controlValue ~= nil then
      self:SetValue(controlValue, false)
      maxfpsValLabel:SetText(tostring(math.floor(controlValue)))
    end
    maxfpsChk:SetChecked(GetOptionItemValue(OIT_SYS_USE_LIMIT_FPS))
  end
  function maxfpsControl:Save()
    local maxfpsValue = self:GetValue()
    SetOptionItemValue(OIT_SYS_MAX_FPS, maxfpsValue)
    if maxfpsChk:GetChecked() == false then
      SetOptionItemValue(OIT_SYS_USE_LIMIT_FPS, 0)
    else
      SetOptionItemValue(OIT_SYS_USE_LIMIT_FPS, 1)
    end
  end
end
local MakeUiScaleControl = function(frame)
  local uiScaleControl = frame:InsertNewOption("sliderbar", optionTexts.graphic.uiScale, nil, OIT_UI_SCALE, nil, true)
  uiScaleControl:SetMinMaxValues(70, 240)
  uiScaleControl:SetValueStep(10)
  uiScaleControl:SetValue(100, false)
  local width = uiScaleControl:GetExtent()
  uiScaleControl:SetWidth(width - 37)
  local uiScaleValLabel = W_CTRL.CreateLabel(".uiScaleValLabel", uiScaleControl)
  uiScaleValLabel:SetExtent(30, 20)
  uiScaleValLabel:AddAnchor("LEFT", uiScaleControl, "RIGHT", 5, 0)
  uiScaleValLabel.style:SetAlign(ALIGN_CENTER)
  uiScaleValLabel.style:SetColorByKey("blue")
  uiScaleControl.uiScaleValLabel = uiScaleValLabel
  uiScaleValLabel.style:SetFontSize(FONT_SIZE.LARGE)
  function uiScaleControl:OnSliderChanged(arg)
    local scaleValue = self:GetValue() or 100
    uiScaleValLabel:SetText(string.format("%d", scaleValue))
  end
  uiScaleControl:SetHandler("OnSliderChanged", uiScaleControl.OnSliderChanged)
  function uiScaleControl:Init()
    self.initValue = UIParent:GetUIScale()
    local scaleValue = F_LAYOUT.GetUIScaleValueByRealValue(self.initValue)
    self:SetValue(scaleValue, false)
    uiScaleValLabel:SetText(string.format("%d", scaleValue))
    if X2:IsInClientDrivenZone() == true then
      self:Enable(false)
    end
  end
  function uiScaleControl:Save()
    local selectedValue = F_LAYOUT.GetUIScaleValueByOptionWindowValue(self:GetValue())
    if self.initValue ~= selectedValue then
      UIParent:SetUIScale(selectedValue, true)
    end
  end
end
local MakeUiRelocateControl = function(frame)
  local uiRelocateControl = frame:InsertNewOption("textAndButton", optionTexts.graphic.uiRelocate)
  function uiRelocateControl:OnClick()
    uiRelocateControl.execute = true
    AddMessageToSysMsgWindow(GetUIText(COMMON_TEXT, "ui_relocate_apply_msg"))
  end
  uiRelocateControl:SetHandler("OnClick", uiRelocateControl.OnClick)
  function uiRelocateControl:Init()
    uiRelocateControl.execute = false
  end
  function uiRelocateControl:Save()
    if uiRelocateControl.execute then
      ClearUISaveHandlers()
    end
  end
end
function CreateBasicScreenOptionFrame(parent, subFrameIndex)
  local frame = CreateOptionSubFrame(parent, subFrameIndex)
  local tooltips = {}
  local orgTooltipDataIdx = 1
  MakeResolutionControl(frame)
  MakeScreenModeControl(frame)
  frame:InsertNewOption("checkbox", optionTexts.graphic.sycVertical, nil, OIT_R_VSYNC)
  MakeRenderThreadControl(frame)
  MakeDirectXControl(frame)
  if X2Option:IsPixelSyncSupported() then
    MakePixelSyncControl(frame)
  end
  MakeGammaControl(frame)
  MakeMaxFpsControl(frame)
  if X2:IsEnteredWorld() then
    frame:InsertNewOption(OPTION_PARTITION_LINE)
    do
      local cameraMode = frame:InsertNewOption("radiobuttonV", optionTexts.graphic.cameraMode, nil, OIT_OPTION_CAMERA_FOV_SET)
      local customFov = CreateSliderWithValue(frame, optionTexts.graphic.setFieldOfView, OIT_CUSTOM_FOV, 30, 150, false)
      local customCameraMaxDist = CreateSliderWithValue(frame, optionTexts.graphic.setCameraMaxDistance, OIT_CUSTOM_CAMERA_MAX_DIST, 10, 200, false)
      local customZoomSensitivity = CreateSliderWithValue(frame, optionTexts.graphic.setZoomSensitivity, OIT_CUSTOM_ZOOM_SENSITIVITY, 4602678819172646912, 5, true)
      local function OnRadioChanged(self, index, dataValue)
        local enable = dataValue == 4
        customFov:SetEnable(enable)
        customCameraMaxDist:SetEnable(enable)
        customZoomSensitivity:SetEnable(enable)
      end
      cameraMode:SetHandler("OnRadioChanged", OnRadioChanged)
      cameraMode.InitProc = OnRadioChanged
    end
  end
  MakeUiScaleControl(frame)
  local featureSet = X2Player:GetFeatureSet()
  if featureSet ~= nil and featureSet.mateTypeSummon then
    MakeUiRelocateControl(frame)
  end
  function frame:SliderChangedProc()
    if frame.resolutionControl.HideDropDown ~= nil then
      frame.resolutionControl:HideDropDown()
    end
  end
  return frame
end
