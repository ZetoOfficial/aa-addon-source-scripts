local ShowCriminalInfoWnd = function(parent)
  local DialogHandler = function(wnd)
    wnd:UseExpandWidth()
    wnd:SetWindowModal(false)
    wnd:SetTitle(GetUIText(COMMON_TEXT, "trial_crime_info_list_title"))
    local crimeData = X2Trial:GetCrimeData()
    if crimeData.total == -1 then
      return
    end
    local criminalInfo = W_MODULE:Create("criminalInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_C, {
      title = GetUIText(COMMON_TEXT, "trial_crime_info_list")
    })
    criminalInfo:AddRow("crimeList", {
      title = {
        string = GetUIText(COMMON_TEXT, "trial_crime_info_total_history")
      }
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("crimeTotalRecords", {
      title = {
        string = locale.trial.totalRecords
      },
      value = {
        string = tostring(crimeData.totalRecords)
      }
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("totalImprisonmentTime", {
      title = {
        string = locale.trial.jailTotal
      },
      value = {
        string = locale.time.GetRemainDateToDateFormat(crimeData.totalSeconds)
      }
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("lineRow", {
      [W_MODULE.ATTRIBUTE.LINE_ROW] = true
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("arrestHistory", {
      title = {
        string = locale.trial.arrestHistory
      }
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("acceptTrial", {
      title = {
        string = GetUIText(COMMON_TEXT, "trial_crime_info_accept_trial")
      },
      value = {
        string = tostring(crimeData.acceptTrial)
      }
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("acceptGuilty", {
      title = {
        string = GetUIText(COMMON_TEXT, "trial_crime_info_accept_guilty")
      },
      value = {
        string = tostring(crimeData.acceptGuilty)
      }
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("rulingHistory", {
      title = {
        string = locale.trial.rulingHistory
      }
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("guilty", {
      title = {
        string = GetUIText(COMMON_TEXT, "trial_crime_info_rulling_guilty")
      },
      value = {
        string = tostring(crimeData.guilty)
      }
    })
    wnd:RegisterStack(criminalInfo)
    criminalInfo:AddRow("notGuilty", {
      title = {
        string = GetUIText(COMMON_TEXT, "trial_crime_info_rulling_not_guilty")
      },
      value = {
        string = tostring(crimeData.notGuilty)
      }
    })
    wnd:RegisterStack(criminalInfo)
  end
  X2DialogManager:DeleteByOwnerWindow(parent:GetId())
  X2DialogManager:RequestDialog(DialogHandler, parent:GetId(), {buttonType = DBT_OK})
end
local crimeRecordsWindow
local function CreateCrimeRecordsWindow(id, parent, crimeData)
  local wnd = CreateWindow(id, parent)
  wnd:SetCloseOnEscape(false)
  wnd:SetExtent(600, 670)
  wnd:SetTitle(GetUIText(COMMON_TEXT, "trial_crime_info"))
  wnd:EnableHidingIsRemove(true)
  wnd.titleBar:HideCloseButton()
  wnd:SetSounds("crime_records")
  local bindInfo = W_MODULE:Create("bindInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_B, {
    title = GetUIText(COMMON_TEXT, "trial_criminal_info")
  })
  wnd:RegisterStack(bindInfo)
  bindInfo:AddRow("name", {
    title = {
      string = GetUIText(COMMON_TEXT, "name")
    },
    value = {
      string = crimeData.defendant
    }
  })
  bindInfo:AddRow("faction", {
    title = {
      string = GetUIText(COMMON_TEXT, "trial_crime_top_level_faction")
    },
    value = {
      string = crimeData.topFaction
    }
  })
  bindInfo:AddRow("faction_info", {
    title = {
      string = GetUIText(FACTION_TEXT, "infomation")
    },
    value = {
      string = crimeData.faction
    }
  })
  local sideMargin = GetWindowMargin()
  local criminalInfoButton = wnd:CreateChildWidget("button", "criminalInfoButton", 0, true)
  criminalInfoButton:AddAnchor("TOPRIGHT", bindInfo, "TOPRIGHT", -10, 8)
  criminalInfoButton:SetStyle("list")
  local OnCriminalInfoEnter = function(self)
    SetTooltip(GetCommonText("trial_crime_info_list_title"), self)
  end
  criminalInfoButton:SetHandler("OnEnter", OnCriminalInfoEnter)
  local function CriminalInfoButtonLeftClickFunc(self)
    ShowCriminalInfoWnd(wnd)
  end
  ButtonOnClickHandler(criminalInfoButton, CriminalInfoButtonLeftClickFunc)
  local crimeRecordsTitleBox = W_MODULE:Create("crimeRecordsTitleBox", wnd, W_MODULE.TYPES.TITLE_BOX, {
    title = GetUIText(COMMON_TEXT, "trial_crime_records_title"),
    [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = locale.trial.crimeRecordGuideText
  })
  wnd:RegisterStack(crimeRecordsTitleBox)
  local GetCrimeTypeString = function(crimeType)
    if crimeType == 2 then
      return locale.trial.crimeTypeAssault
    elseif crimeType == 3 then
      return locale.trial.crimeTypeMurder
    elseif crimeType == 4 then
      return locale.trial.crimeTypeTheft
    else
      return locale.trial.crimeTypeEtc
    end
  end
  local ColumnLayoutFunc = function(subItem, row, listCtrl)
    subItem.style:SetColorByKey("default")
    subItem.style:SetEllipsis(true)
    subItem:SetInset(5, 0, 5, 0)
    local OnEnter = function(self)
      if self.tooltip == nil then
        return
      end
      SetTooltip(self.tooltip, self)
    end
    subItem:SetHandler("OnEnter", OnEnter)
  end
  local crimeRecordsListCtrl = crimeRecordsTitleBox:AddModule("crimeRecordsListCtrl", W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 10,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 120,
        [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(TRIAL_TEXT, "crime_record_reported_by"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = ColumnLayoutFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.reportedByName)
            local detailReportInfo = F_TEXT.SetColonFormat(locale.trial.crimeRecordReportedBy, data.reportedByName)
            detailReportInfo = F_TEXT.SetEnterString(detailReportInfo, string.format("%s: %s", GetUIText(COMMON_TEXT, "trial_crime_info_reported_location"), data.locationName))
            detailReportInfo = F_TEXT.SetEnterString(detailReportInfo, string.format("%s: %s", GetUIText(COMMON_TEXT, "trial_crime_info_reported_time"), data.repotedTime))
            subItem.tooltip = detailReportInfo
          else
            subItem:SetText("")
            subItem.tooltip = nil
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 132,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.crimeRecordType,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = ColumnLayoutFunc,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(GetCrimeTypeString(data.crimeKind))
            local crimeTypeTooltip
            if data.crimeKind == 4 then
              crimeTypeTooltip = locale.trial.theft_tip(data.doodadName, data.skillName)
            end
            subItem.tooltip = crimeTypeTooltip
          else
            subItem:SetText("")
            subItem.tooltip = nil
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 120,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.crimeRecordVictim,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.victimName)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 145,
        [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.crimeRecordMemo,
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.descString)
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  local stepInfoTitleBox = W_MODULE:Create("stepInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_C, {
    title = GetUIText(COMMON_TEXT, "trial_step_info")
  })
  stepInfoTitleBox:AddRow("stepInfoCount", {
    title = {string = ""},
    value = {string = ""}
  })
  wnd:RegisterStack(stepInfoTitleBox)
  local remainTime = W_MODULE:Create("remainTime", wnd, W_MODULE.TYPES.REMAIN_TIME, {
    [W_MODULE.ATTRIBUTE.TIME] = 0
  })
  wnd:RegisterStack(remainTime)
  function wnd:FillData()
    local info = X2Trial:GetCrimeRecords()
    crimeRecordsListCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = info
    })
  end
  function wnd:UpdateTrialStatus()
    local status = X2Trial:GetTrialStatus()
    local finishedFinalStatement = status.trialState >= TRIAL_SENTENCE
    remainTime:SetData({
      [W_MODULE.ATTRIBUTE.LIMIT] = finishedFinalStatement and 0 or status.limitTime,
      [W_MODULE.ATTRIBUTE.TIME] = finishedFinalStatement and 0 or status.remainTime
    })
    local countString = ""
    if status.trialState == TRIAL_TESTIMONY then
      countString = F_TEXT.SetSlashFormat(tostring(status.countOk), tostring(status.countJury))
    end
    local GetTrialStateString = function(trialState)
      if trialState == TRIAL_WAITING_JURY then
        return GetUIText(COMMON_TEXT, "trial_step_info_waiting_jury")
      elseif trialState == TRIAL_TESTIMONY then
        return GetUIText(COMMON_TEXT, "trial_step_info_testimony")
      elseif trialState == TRIAL_FINAL_STATEMENT then
        return GetUIText(COMMON_TEXT, "trial_step_info_final_statement")
      elseif trialState == TRIAL_SENTENCE then
        return GetUIText(COMMON_TEXT, "trial_step_info_sentence")
      else
        return ""
      end
    end
    stepInfoTitleBox:UpdateRow("stepInfoCount", {
      title = {
        string = GetTrialStateString(status.trialState)
      },
      value = {string = countString}
    })
  end
  local buttonSet = W_MODULE:Create("buttonSet", wnd, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("ok", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.crimeRecordOk,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    enable = false,
    clickFunc = function()
      X2Trial:ConfirmCrimeRecords()
      buttonSet:UpdateButton("ok", {enable = false})
    end
  })
  wnd:RegisterStack(buttonSet)
  wnd:ApplyAutoHeightByStack()
  local function OnHide()
    crimeRecordsWindow = nil
  end
  wnd:SetHandler("OnHide", OnHide)
  local events = {
    TRIAL_STATUS = function(state, juryCount, remainTime)
      wnd:UpdateTrialStatus()
    end,
    JURY_OK_COUNT = function(count, total)
      wnd:UpdateTrialStatus()
    end,
    RULING_STATUS = function()
      wnd:Show(false)
    end,
    RULING_CLOSED = function()
      wnd:Show(false)
    end,
    TRIAL_CLOSED = function()
      wnd:Show(false)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  return wnd
end
local function ShowCrimeRecordsWindow(trialState)
  local trialType = X2Trial:GetTrialType()
  if trialType ~= 0 then
    return
  end
  local crimeData = X2Trial:GetCrimeData()
  if crimeData.total == -1 then
    return
  end
  if crimeRecordsWindow == nil then
    crimeRecordsWindow = CreateCrimeRecordsWindow("crimeRecordsWndRenewal", "UIParent", crimeData)
    crimeRecordsWindow:AddAnchor("TOP", "UIParent", 0, 160)
  end
  local enable = false
  if trialState == TRIAL_TESTIMONY then
    enable = crimeData.isJury and true or false
  end
  crimeRecordsWindow.buttonSet:UpdateButton("ok", {enable = enable})
  crimeRecordsWindow:FillData()
  crimeRecordsWindow:UpdateTrialStatus()
  crimeRecordsWindow:Show(true)
end
UIParent:SetEventHandler("SHOW_CRIME_RECORDS", ShowCrimeRecordsWindow)
