local STATE = {BUILD = 1, REBUILD = 2}
local build_guide
local function CreateBuildGuide(state)
  if state == nil then
    state = STATE.BUILD
  end
  local hudLayoutSet = GetLayoutSetHud()
  local frame = CreateHudCommonWindow("housing_build_guide", "UIParent")
  frame:Raise()
  frame:AddAnchor("BOTTOM", "UIParent", 0, -100)
  frame:EnablePick(true, true)
  local COMMON_PATH = "ui/housing/build_guide.dds"
  local datas = {
    [STATE.BUILD] = {
      {
        text = GetUIText(COMMON_TEXT, "build_guide_2"),
        image = {
          {key = "mouse"}
        }
      },
      {
        text = GetUIText(COMMON_TEXT, "build_guide_3"),
        image = {
          {key = "alt"},
          {key = "mouse_plus"}
        },
        yOffset = 1
      },
      {
        text = GetUIText(COMMON_TEXT, "build_guide_4"),
        image = {
          {key = "shift"},
          {key = "mouse_plus"}
        },
        yOffset = 1
      },
      {
        text = GetUIText(COMMON_TEXT, "build_guide_1"),
        image = {
          {key = "ctrl"},
          {key = "mouse_plus"}
        },
        yOffset = 1
      }
    },
    [STATE.REBUILD] = {
      {
        path = "ui/housing/keyboard.dds",
        text = GetUIText(COMMON_TEXT, "rebuilding_camera_tip"),
        image = {
          {key = "keys"}
        }
      },
      {
        text = GetUIText(COMMON_TEXT, "build_guide_3"),
        image = {
          {key = "alt"},
          {key = "mouse_plus"}
        },
        yOffset = 5
      },
      {
        text = GetUIText(COMMON_TEXT, "build_guide_4"),
        image = {
          {key = "shift"},
          {key = "mouse_plus"}
        },
        yOffset = 16
      }
    }
  }
  local inset = 40
  local upperOffset = state == STATE.BUILD and 10 or 19
  local lowerOffset = state == STATE.BUILD and 10 or 15
  local offset = frame:GetUpperOffset() + upperOffset
  local imageFrameMaxWidth = 0
  local prevImageFrame
  for i = 1, #datas[state] do
    local info = datas[state][i]
    local imageFrame = frame:CreateChildWidget("emptywidget", "imageFrame", i, true)
    local imageCount = #info.image
    local prevImage
    local imageWidthTotal = 0
    for j = imageCount, 1, -1 do
      local imageInfo = info.image[j]
      local path = COMMON_PATH
      if info.path ~= nil then
        path = info.path
      end
      local image = imageFrame:CreateDrawable(path, imageInfo.key, "background")
      if imageCount == 1 then
        image:AddAnchor("CENTER", imageFrame, 0, 0)
        imageFrame:SetHeight(image:GetHeight())
      else
        if prevImage == nil then
          image:AddAnchor("RIGHT", imageFrame, 0, 0)
        else
          image:AddAnchor("RIGHT", prevImage, "LEFT", 0, 0)
        end
        local frameHeight = imageFrame:GetHeight()
        local imageHeight = image:GetHeight()
        if frameHeight < imageHeight then
          imageFrame:SetHeight(imageHeight)
        end
        prevImage = image
      end
      imageWidthTotal = imageWidthTotal + image:GetWidth()
    end
    if imageFrameMaxWidth < imageWidthTotal then
      imageFrameMaxWidth = imageWidthTotal
    end
    if i == 1 then
      imageFrame:AddAnchor("TOPLEFT", frame, inset, offset)
    else
      local yOffset = 0
      if info.yOffset ~= nil then
        yOffset = info.yOffset
      end
      imageFrame:AddAnchor("TOPLEFT", prevImageFrame, "BOTTOMLEFT", 0, yOffset)
    end
    prevImageFrame = imageFrame
  end
  local textInset = 7
  for i = 1, #frame.imageFrame do
    frame.imageFrame[i]:SetWidth(imageFrameMaxWidth)
    local info = datas[state][i]
    local textbox = frame:CreateChildWidget("textbox", "textbox", i, false)
    textbox:SetExtent(hudLayoutSet.buildGuideTextWidth, FONT_SIZE.MIDDLE)
    textbox.style:SetAlign(ALIGN_LEFT)
    textbox.style:SetColorByKey("white")
    textbox:SetAutoResize(true)
    textbox:SetText(info.text)
    textbox:AddAnchor("LEFT", frame.imageFrame[i], "RIGHT", textInset, 0)
  end
  local width = hudLayoutSet.buildGuideTextWidth + imageFrameMaxWidth + textInset + inset * 2
  local _, height = F_LAYOUT.GetExtentWidgets(frame.imageFrame[1], frame.imageFrame[#frame.imageFrame])
  height = height + frame:GetUpperOffset() + frame:GetLowerOffset() + upperOffset + lowerOffset
  frame:SetExtent(width, height)
  return frame
end
local function ShowBuildGuide(show, state)
  if show and build_guide == nil then
    build_guide = CreateBuildGuide(state)
    build_guide:EnableHidingIsRemove(true)
    do
      local events = {
        BUILDER_END = function()
          ShowBuildGuide(false)
        end,
        CANCEL_REBUILD_HOUSE_CAMERA_MODE = function()
          ShowBuildGuide(false)
        end
      }
      build_guide:SetHandler("OnEvent", function(this, event, ...)
        events[event](...)
      end)
      RegistUIEvent(build_guide, events)
      function build_guide:OnHide()
        build_guide = nil
      end
      build_guide:SetHandler("OnHide", build_guide.OnHide)
    end
  end
  if build_guide ~= nil then
    build_guide:Show(show)
  end
end
local function BuilderStep(step)
  if step == "rotation" then
    ShowBuildGuide(true, STATE.BUILD)
  else
    ShowBuildGuide(false)
  end
end
UIParent:SetEventHandler("BUILDER_STEP", BuilderStep)
local function SetRebuildMode()
  ShowBuildGuide(true, STATE.REBUILD)
end
UIParent:SetEventHandler("SET_REBUILD_HOUSE_CAMERA_MODE", SetRebuildMode)
