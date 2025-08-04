function ShowRecruitmentDlg(parent)
  local DialogHandler = function(wnd)
    wnd:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_450))
    wnd:SetTitle(GetUIText(COMMON_TEXT, "expedition_recruitment_notice"))
    local recruitTableData = {
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = GetLayoutSetExpedition().recruitTablePreset,
      title = GetUIText(COMMON_TEXT, "detail_option"),
      valueAnchor = "TOPLEFT"
    }
    local recruitInfo = W_MODULE:Create("recruitInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_B, recruitTableData)
    wnd:RegisterStack(recruitInfo)
    local interestChks = {}
    local promotionPeriods = {}
    local promotionPeriod = 1
    local promotionCost = X2Faction:GetExpeditionRecruitmentPeriodCost()
    recruitInfo:AddRow("interestList", {
      title = {
        string = GetUIText(COMMON_TEXT, "expedition_interest"),
        [W_MODULE.ATTRIBUTE.ANCHOR_POINT] = "TOPLEFT"
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          interestFrame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
          local offset_x = 0
          local offset_y = 0
          local IR = GetInterestList()
          for i = 1, #IR do
            local checkbox = CreateCheckButton(string.format("checkbox[%d]", i), interestFrame, {
              textData = {
                text = GetCommonText(string.format("expedition_interest_%s", IR[i]))
              },
              imageData = {
                path = TEXTURE_PATH.RAID_RECRUIT,
                key = string.format("icon_%s", IR[i])
              }
            })
            checkbox:AddAnchor("TOPLEFT", interestFrame, offset_x, offset_y)
            if i % 2 == 1 then
              offset_x = valueMaxWidth / 2
            else
              offset_x = 0
              offset_y = offset_y + 22
            end
            checkbox:SetChecked(true)
            interestChks[i] = checkbox
          end
          interestFrame:SetHeight(offset_y)
          interestFrame:AddAnchor("RIGHT", rowFrame, "RIGHT", 0, 0)
          return interestFrame
        end
      }
    })
    recruitInfo:AddRow("promotional_period", {
      title = {
        string = GetUIText(COMMON_TEXT, "expedition_promotional_period"),
        [W_MODULE.ATTRIBUTE.ANCHOR_POINT] = "TOPLEFT"
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local times = X2Faction:GetExpeditionRecruitmentPeriod()
          local radioDatas = {}
          for i = 1, #times do
            local day = 86400000
            local data = {
              text = FormatTime(times[i] * day, false),
              value = times[i]
            }
            table.insert(radioDatas, data)
          end
          radioBoxes = CreateRadioGroup(valueWidgetName, rowFrame, "grid")
          radioBoxes:SetExtent(valueMaxWidth, 15)
          radioBoxes:SetData(radioDatas)
          radioBoxes:Check(1, false)
          radioBoxes:AddAnchor("RIGHT", rowFrame, "RIGHT", 0, 0)
          promotionPeriods = radioBoxes
          local function OnRadioChanged(self, index, dataValue)
            promotionPeriod = index
            recruitInfo.changePeriod()
          end
          radioBoxes:SetHandler("OnRadioChanged", OnRadioChanged)
          return radioBoxes
        end
      }
    })
    recruitInfo:AddRow("promotional_expenses", {
      title = {
        string = GetUIText(COMMON_TEXT, "expedition_Promotional_expenses")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local value = W_MODULE:Create(valueWidgetName, rowFrame, W_MODULE.TYPES.VALUE_BOX, {
            [W_MODULE.ATTRIBUTE.TYPE] = "cost",
            [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_GOLD,
            [W_MODULE.ATTRIBUTE.VALUE] = promotionCost[promotionPeriod]
          }, {
            [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false,
            [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
            [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT
          })
          value:SetWidth(valueMaxWidth)
          function recruitInfo:Satisfy()
            return value:Satisfy()
          end
          function value:UpdateCost()
            local data = value:GetData()
            data[W_MODULE.ATTRIBUTE.VALUE] = promotionCost[promotionPeriod]
            self:SetData(data)
          end
          return value
        end
      }
    })
    local introduceText = W_MODULE:Create("introduceText", wnd, W_MODULE.TYPES.EDITBOX_MULTILINE_TITLE_BOX, {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "expedition_introduce")
      }
    }, {
      [W_MODULE.ATTRIBUTE.MAX_LETTER] = 100,
      [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_450
    })
    wnd:RegisterStack(introduceText)
    wnd:SetOkButtonString(GetCommonText("register"))
    function recruitInfo:changePeriod()
      recruitInfo:UpdateRow("promotional_expenses", {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            valueWidget:UpdateCost()
          end
        }
      })
    end
    function wnd:OkProc()
      local value = {}
      for i = 1, #interestChks do
        if interestChks[i]:GetChecked() then
          value[i] = 1
        else
          value[i] = 0
        end
      end
      X2Faction:RequestExpeditionRecruitmentAdd(value, promotionPeriods:GetCheckedData(), introduceText:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT))
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
end
