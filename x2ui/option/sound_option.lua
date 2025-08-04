local MakeBackgroundImg = function(startCtrl, lastCtrl)
  local bg = CreateContentBackground(startCtrl:GetParent(), "TYPE2", "brown")
  bg:AddAnchor("TOPLEFT", startCtrl, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", lastCtrl, 0, 0)
  startCtrl.bg = bg
end
function CreateSoundOptionFrame(parent, subFrameIndex)
  local frame = CreateOptionSubFrame(parent, subFrameIndex)
  local volume = {}
  volume[1] = "0"
  volume[2] = "10"
  local function CreateSoundSlider(titleText, optionId, drawBackground)
    local volumeControl = frame:InsertNewOption("sliderbar", titleText, volume, optionId, nil, true)
    volumeControl:SetMinMaxValues(0, 10)
    volumeControl:SetValue(10, false)
    local target = volumeControl:GetParent()
    target.optionTitle.style:SetFontSize(FONT_SIZE.LARGE)
    if drawBackground then
      local bg = CreateContentBackground(target, "TYPE2", "brown")
      bg:AddAnchor("TOPLEFT", target, 0, 0)
      bg:AddAnchor("BOTTOMRIGHT", target, 0, 0)
    end
    function volumeControl:SetVolume(value)
      value = math.floor(value)
      SetOptionItemValue(optionId, value * 4591870180066957722)
      self:SetValue(value, false)
      local str = string.format("%d", value)
      self.percentLabel:SetText(str)
    end
    function volumeControl:Init()
      if optionId ~= nil then
        self.originalValue = GetOptionItemValue(optionId)
        if self.originalValue == nil then
          self.originalValue = 0
        end
        local value = math.floor((self.originalValue + 4547007122018943789) * 10)
        self:SetValue(value, true)
        local str = string.format("%d", value)
        self.percentLabel:SetText(str)
      end
    end
    function volumeControl:Save()
      local value = math.floor(self:GetValue()) / 10
      SetOptionItemValue(optionId, value)
    end
    function volumeControl:Cancel()
      self:SetVolume(math.floor((self.originalValue + 4547007122018943789) * 10))
    end
    local width = volumeControl:GetExtent()
    volumeControl:SetWidth(width - 37)
    local percentLabel = W_CTRL.CreateLabel(".percentLabel", volumeControl)
    percentLabel:SetExtent(30, 20)
    percentLabel:AddAnchor("LEFT", volumeControl, "RIGHT", 5, 0)
    percentLabel.style:SetColorByKey("blue")
    percentLabel.style:SetFontSize(FONT_SIZE.LARGE)
    volumeControl.percentLabel = percentLabel
    return volumeControl
  end
  local function CreateSoundQualitySlider()
    local sound_quality_slider = frame:InsertNewOption("sliderbar", optionTexts.sound.quality, nil, OIT_NEXT_OPTION_SOUND)
    sound_quality_slider:SetMinMaxValues(1, #optionTexts.sound.quality.controlStr)
    sound_quality_slider:SetValueStep(1)
    sound_quality_slider:SetPageStep(1)
    local target = sound_quality_slider:GetParent()
    MakeBackgroundImg(target, target)
    target.bg:SetTextureColor("blue_3")
    target.optionTitle.style:SetFontSize(FONT_SIZE.LARGE)
  end
  local function CreateCheckboxSlider(sliderText, sliderValue, firstCheckboxInfo, secondCheckboxInfo)
    local slider = CreateSoundSlider(sliderText, sliderValue)
    local checkbox = frame:InsertNewOption("checkbox", firstCheckboxInfo.text, nil, firstCheckboxInfo.value)
    local secondCheckbox
    if secondCheckboxInfo ~= nil then
      secondCheckbox = frame:InsertNewOption("checkbox", secondCheckboxInfo.text, nil, secondCheckboxInfo.value)
    end
    MakeBackgroundImg(slider:GetParent(), secondCheckbox == nil and checkbox:GetParent() or secondCheckbox:GetParent())
    return slider, checkbox, secondCheckbox
  end
  CreateSoundQualitySlider()
  local master_volume_slider = CreateSoundSlider(optionTexts.sound.masterVolume, OIT_S_GAMEMASTERVOLUME, true)
  local bgm_volume_slider, use_combat_bgm_checkbox = CreateCheckboxSlider(optionTexts.sound.bgmVolume, OIT_S_MUSICVOLUME, {
    text = optionTexts.sound.useCombatSound,
    value = OIT_SOUND_MOOD_COMBAT_ENABLE
  })
  local sfx_volume_slider = CreateSoundSlider(optionTexts.sound.sfxVolume, OIT_S_SFXVOLUME, true)
  local cinema_volume_slider = CreateSoundSlider(optionTexts.sound.cinemaVolume, OIT_S_CINEMAVOLUME, true)
  local userMusicVolumeSlider, userMusicOthersChkbox, userMusicSelfChkbox = CreateCheckboxSlider(optionTexts.sound.userMusicVolume, OIT_S_MIDIVOLUME, {
    text = optionTexts.sound.useUserMusicSelf,
    value = OIT_USER_MUSIC_DISABLE_SELF
  }, {
    text = optionTexts.sound.useUserMusicOthers,
    value = OIT_USER_MUSIC_DISABLE_OTHERS
  })
  local slave_music_volume_slider = CreateSoundSlider(optionTexts.sound.slaveMusicVolume, OIT_S_VEHCLEMUSICVOLUME, true)
  local function UpdateCheckboxEnable(slider, firstCheckbox, secondCheckbox)
    local disable = master_volume_slider:GetValue() == 0 or slider:GetValue() == 0
    firstCheckbox:Enable(not disable)
    firstCheckbox.textButton:Enable(not disable)
    if secondCheckbox ~= nil then
      secondCheckbox:Enable(not disable)
      secondCheckbox.textButton:Enable(not disable)
    end
  end
  local function MasterVolumeSliderOnSliderChanged(self)
    local value = math.floor(self:GetValue() or 0)
    self:SetVolume(value)
    bgm_volume_slider:SetEnable(value ~= 0)
    UpdateCheckboxEnable(bgm_volume_slider, use_combat_bgm_checkbox)
    sfx_volume_slider:SetEnable(value ~= 0)
    cinema_volume_slider:SetEnable(value ~= 0)
    userMusicVolumeSlider:SetEnable(value ~= 0)
    slave_music_volume_slider:SetEnable(value ~= 0)
    UpdateCheckboxEnable(userMusicVolumeSlider, userMusicOthersChkbox, userMusicSelfChkbox)
  end
  local function BgmVolumeSliderOnSliderChanged(self)
    local value = math.floor(self:GetValue() or 0)
    self:SetVolume(value)
    UpdateCheckboxEnable(self, use_combat_bgm_checkbox)
  end
  local SfxVolumeSliderOnSliderChanged = function(self)
    local value = self:GetValue() or 0
    self:SetVolume(value)
  end
  local CinemaVolumeSliderOnSliderChanged = function(self)
    local value = self:GetValue() or 0
    self:SetVolume(value)
  end
  local function UserMusicVolumeSliderOnSliderChanged(self)
    local value = math.floor(self:GetValue() or 0)
    self:SetVolume(value)
    UpdateCheckboxEnable(self, userMusicOthersChkbox, userMusicSelfChkbox)
  end
  local SlaveMusicVolumeSliderOnSliderChanged = function(self)
    local value = self:GetValue() or 0
    self:SetVolume(value)
  end
  master_volume_slider:SetHandler("OnSliderChanged", MasterVolumeSliderOnSliderChanged)
  bgm_volume_slider:SetHandler("OnSliderChanged", BgmVolumeSliderOnSliderChanged)
  sfx_volume_slider:SetHandler("OnSliderChanged", SfxVolumeSliderOnSliderChanged)
  cinema_volume_slider:SetHandler("OnSliderChanged", CinemaVolumeSliderOnSliderChanged)
  userMusicVolumeSlider:SetHandler("OnSliderChanged", UserMusicVolumeSliderOnSliderChanged)
  slave_music_volume_slider:SetHandler("OnSliderChanged", SlaveMusicVolumeSliderOnSliderChanged)
  frame:InsertNewOption(OPTION_PARTITION_LINE)
  frame:InsertNewOption("checkbox", optionTexts.sound.disablePrivateMessageMusic, nil, OIT_OPTION_DISABLE_PRIVATE_MESSAGE_MUSIC)
  return frame
end
