local ShowReportCrimeWindow = function(doodadName, locationName)
  local function DialogHandler(wnd)
    wnd:SetTitle(locale.trial.crimeReport)
    local textData = {
      [W_MODULE.ATTRIBUTE.TEXT] = locale.trial.crimeReportByDoodad(doodadName)
    }
    local textbox = W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData)
    wnd:RegisterStack(textbox)
    local headerTable = W_MODULE:Create("table", wnd, W_MODULE.TYPES.HEADER_TABLE_A, {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "middle"
    })
    wnd:RegisterStack(headerTable)
    local curTime = X2Time:GetLocalTime()
    local nowDate = X2Time:TimeToDate(curTime)
    headerTable:AddRow("target", {
      title = {
        string = GetUIText(COMMON_TEXT, "location")
      },
      value = {string = locationName}
    })
    headerTable:AddRow("time", {
      title = {
        string = GetUIText(TOOLTIP_TEXT, "hour")
      },
      value = {
        string = locale.time.GetDateToDateFormat(nowDate, DATE_FORMAT_FILTER1)
      }
    })
    local reportText = W_MODULE:Create("introduceText", wnd, W_MODULE.TYPES.EDITBOX_MULTILINE_TITLE_BOX, {
      titleInfo = {
        title = GetUIText(TRIAL_TEXT, "crime_report_title")
      }
    }, {
      [W_MODULE.ATTRIBUTE.MAX_LETTER] = 50,
      [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_350
    })
    wnd:RegisterStack(reportText)
    function wnd:OkProc()
      local msg = reportText:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT)
      X2Trial:ReportCrime(msg)
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
end
UIParent:SetEventHandler("REPORT_CRIME", ShowReportCrimeWindow)
