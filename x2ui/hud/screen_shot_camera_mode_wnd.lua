function CreateScreenShotModeFrame(id)
  local frame = CreateHudCommonWindow(id, "UIParent", true)
  frame:SetExtent(610, 310)
  frame:AddAnchor("BOTTOMRIGHT", -10, -20)
  frame:SetTitle(GetUIText(COMMON_TEXT, "screen_shot_mode_title"))
  local headerTableBase = W_MODULE:Create("headerTableBase", frame, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = 410,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = 4602678819172646912,
    valueAnchor = "LEFT"
  })
  frame:RegisterStack(headerTableBase)
  local titleColorKey = "white"
  local valueColorKey = "tutorial_screenshot_point"
  local keys = {}
  local screenShotModeToggleKey = "screenshotcamera"
  table.insert(keys, screenShotModeToggleKey)
  headerTableBase:AddRow(screenShotModeToggleKey, {
    title = {
      string = GetUIText(COMMON_TEXT, "screen_shot_mode_title"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local rotateKey = "rotate"
  local rotateKeys = {
    "moveforward",
    "moveback",
    "turnleft",
    "turnright"
  }
  table.insert(keys, {rotateKey, rotateKeys})
  headerTableBase:AddRow(rotateKey, {
    title = {
      string = GetUIText(COMMON_TEXT, "camera_move_rotate"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  headerTableBase:AddRow("wheel", {
    title = {
      string = GetUIText(COMMON_TEXT, "camera_angle"),
      colorKey = titleColorKey
    },
    value = {
      string = GetUIText(COMMON_TEXT, "mouse_wheel"),
      colorKey = valueColorKey
    }
  })
  headerTableBase:AddRow("firstLine", {
    [W_MODULE.ATTRIBUTE.LINE_ROW] = true
  })
  local dofTogglekey = "dof_toggle"
  table.insert(keys, dofTogglekey)
  headerTableBase:AddRow(dofTogglekey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "dof_toggle"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofAutoFocusKey = "dof_auto_focus"
  table.insert(keys, dofAutoFocusKey)
  headerTableBase:AddRow(dofAutoFocusKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "dof_auto_focus"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofAddDistKey = "dof_add_dist"
  table.insert(keys, dofAddDistKey)
  headerTableBase:AddRow(dofAddDistKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "dof_add_dist"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofSubDistKey = "dof_sub_dist"
  table.insert(keys, dofSubDistKey)
  headerTableBase:AddRow(dofSubDistKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "dof_sub_dist"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofAddRangeKey = "dof_add_range"
  table.insert(keys, dofAddRangeKey)
  headerTableBase:AddRow(dofAddRangeKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "dof_add_range"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofSubRangeKey = "dof_sub_range"
  table.insert(keys, dofSubRangeKey)
  headerTableBase:AddRow(dofSubRangeKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "dof_sub_range"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  headerTableBase:AddRow("firstTip", {
    title = {
      string = GetUIText(COMMON_TEXT, "dof_tip"),
      colorKey = "tutorial_guide",
      [W_MODULE.ATTRIBUTE.FONT_SIZE] = FONT_SIZE.SMALL,
      [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_CENTER
    },
    [W_MODULE.ATTRIBUTE.USE_ONLY_ONE_ITEM] = W_MODULE.ATTRIBUTE.TITLE,
    [W_MODULE.ATTRIBUTE.SPECIAL_INSET_BETWEEN_ROW] = 10
  })
  headerTableBase:AddRow("secondLine", {
    [W_MODULE.ATTRIBUTE.LINE_ROW] = true
  })
  local dofBokehToggleKey = "dof_bokeh_toggle"
  table.insert(keys, dofBokehToggleKey)
  headerTableBase:AddRow(dofBokehToggleKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_toggle"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofBokehAddSizeKey = "dof_bokeh_add_size"
  table.insert(keys, dofBokehAddSizeKey)
  headerTableBase:AddRow(dofBokehAddSizeKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_big"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofBokehSubSizeKey = "dof_bokeh_sub_size"
  table.insert(keys, dofBokehSubSizeKey)
  headerTableBase:AddRow(dofBokehSubSizeKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_small"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofBokehAddIntensityKey = "dof_bokeh_add_intensity"
  table.insert(keys, dofBokehAddIntensityKey)
  headerTableBase:AddRow(dofBokehAddIntensityKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_add_intensity"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofBokehSubIntensityKey = "dof_bokeh_sub_intensity"
  table.insert(keys, dofBokehSubIntensityKey)
  headerTableBase:AddRow(dofBokehSubIntensityKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_sub_intensity"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofBokehCircleKey = "dof_bokeh_circle"
  table.insert(keys, dofBokehCircleKey)
  headerTableBase:AddRow(dofBokehCircleKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_circle"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofBokehHexagonKey = "dof_bokeh_hexagon"
  table.insert(keys, dofBokehHexagonKey)
  headerTableBase:AddRow(dofBokehHexagonKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_hexagon"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofBokehHeartKey = "dof_bokeh_heart"
  table.insert(keys, dofBokehHeartKey)
  headerTableBase:AddRow(dofBokehHeartKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_heart"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  local dofBokehStarKey = "dof_bokeh_star"
  table.insert(keys, dofBokehStarKey)
  headerTableBase:AddRow(dofBokehStarKey, {
    title = {
      string = GetUIText(KEY_BINDING_TEXT, "bokeh_star"),
      colorKey = titleColorKey
    },
    value = {string = "-", colorKey = valueColorKey}
  })
  headerTableBase:AddRow("secondTip", {
    title = {
      string = GetUIText(COMMON_TEXT, "bokeh_tip"),
      colorKey = "tutorial_guide",
      [W_MODULE.ATTRIBUTE.FONT_SIZE] = FONT_SIZE.SMALL,
      [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_CENTER
    },
    [W_MODULE.ATTRIBUTE.USE_ONLY_ONE_ITEM] = W_MODULE.ATTRIBUTE.TITLE,
    [W_MODULE.ATTRIBUTE.SPECIAL_INSET_BETWEEN_ROW] = 10
  })
  frame:ApplyAutoHeightByStack()
  function frame:UpdateBinding()
    local PRIMARY_HOTKEY_MANAGER = 1
    for i, v in ipairs(keys) do
      local str = ""
      local key = v
      if type(v) == "table" then
        key = v[1]
        for i2, v2 in ipairs(v[2]) do
          str = string.format("%s[%s]", str, string.upper(X2Hotkey:GetBinding(v2, PRIMARY_HOTKEY_MANAGER) or ""))
        end
      else
        str = string.upper(X2Hotkey:GetBinding(v, PRIMARY_HOTKEY_MANAGER) or "")
      end
      headerTableBase:UpdateRow(key, {
        value = {string = str}
      })
    end
  end
  return frame
end
local screenShotCameraModeFrame = CreateScreenShotModeFrame("screenShotCameraModeFrame")
local function ShowScreenShotCameraModeWnd()
  screenShotCameraModeFrame:Show(true)
  screenShotCameraModeFrame:UpdateBinding()
end
local events = {
  ENTERED_SCREEN_SHOT_CAMERA_MODE = function()
    ShowScreenShotCameraModeWnd()
  end,
  LEFT_SCREEN_SHOT_CAMERA_MODE = function()
    screenShotCameraModeFrame:Show(false)
  end,
  ENTERED_WORLD = function()
    if X2Camera:IsScreenShotCameraMode() == true then
      ShowScreenShotCameraModeWnd()
    end
  end,
  UPDATE_BINDINGS = function()
    screenShotCameraModeFrame:UpdateBinding()
  end
}
screenShotCameraModeFrame:SetHandler("OnEvent", function(this, event, ...)
  events[event](...)
end)
RegistUIEvent(screenShotCameraModeFrame, events)
