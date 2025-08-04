local localeLayoutSet = GetLayoutSetRaidRecruiment()
local GetRecruitTypeIconKey = function(type)
  local recruitTypeList = X2Team:GetRaidRecruitTypeList()
  if type == nil then
    if #recruitTypeList > 0 then
      return string.format("icon_%s", recruitTypeList[1].iconKey)
    end
  else
    for i = 1, #recruitTypeList do
      if recruitTypeList[i].type == type then
        return string.format("icon_%s", recruitTypeList[i].iconKey)
      end
    end
  end
  return ""
end
local CreateDescriptionScrollWindow = function(valueWidgetName, valueMaxWidth, rowFrame, isJoning)
  local inset = 5
  local scrollWindow = CreateScrollWindow(rowFrame, valueWidgetName, 0)
  scrollWindow:SetExtent(valueMaxWidth, 50)
  scrollWindow:SetMiniThumbSkin(10)
  local bg = CreateContentBackground(scrollWindow, "TYPE2", "orange")
  local textbox = scrollWindow.content:CreateChildWidget("textbox", "textbox", 0, false)
  textbox:SetAutoResize(true)
  textbox.style:SetAlign(ALIGN_LEFT)
  textbox.style:SetColorByKey("default")
  if isJoning then
    textbox:SetWidth(scrollWindow.content:GetWidth())
    bg:AddAnchor("TOPLEFT", scrollWindow, -(inset * 2), -(inset * 2))
    bg:AddAnchor("BOTTOMRIGHT", scrollWindow, inset, inset * 2)
    textbox:AddAnchor("TOPLEFT", scrollWindow.content, 0, 0)
  else
    textbox:SetWidth(scrollWindow.content:GetWidth() - 5)
    bg:AddAnchor("TOPLEFT", scrollWindow, -inset, -(inset * 2))
    bg:AddAnchor("BOTTOMRIGHT", scrollWindow, inset, inset * 2)
    textbox:AddAnchor("TOPLEFT", scrollWindow.content, inset, 0)
  end
  function scrollWindow:SetText(string)
    textbox:SetText(string)
    scrollWindow:ResetScroll(textbox:GetHeight())
  end
  return scrollWindow
end
function ShowRaidJoiningDialog(parent, info)
  local subTypeInfo = X2Team:GetRaidRecruitSubType(info.type, info.subType)
  if subTypeInfo == nil then
    return
  end
  local function DialogHandler(dialog)
    dialog:UseExpandWidth()
    local siegeRaid = X2Team:IsSiegeRaidRecruitType(info.type, info.subType)
    if siegeRaid then
      dialog:SetTitle(GetUIText(COMMON_TEXT, "siege_raid_join"))
    else
      dialog:SetTitle(GetUIText(COMMON_TEXT, "raid_join"))
    end
    local contentStr = GetUIText(COMMON_TEXT, "raid_joining_dialog_body")
    if siegeRaid then
      contentStr = GetUIText(COMMON_TEXT, "siege_raid_applicant_question", tostring(X2Player:GetForceAttackLimitLevel()))
    end
    local content = W_MODULE:Create("content", dialog, W_MODULE.TYPES.TEXTBOX, {
      [W_MODULE.ATTRIBUTE.TEXT] = contentStr
    })
    dialog:RegisterStack(content)
    local headerTableRowInset = 15
    local raidInfoTable = W_MODULE:Create("raidInfo", dialog, W_MODULE.TYPES.HEADER_TABLE_B, {
      title = GetUIText(RAID_TEXT, "raid_title"),
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = localeLayoutSet.raidJoiningDialogLeftPresetWidth,
      [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = headerTableRowInset
    })
    dialog:RegisterStack(raidInfoTable)
    raidInfoTable:AddRow("category", {
      title = {
        string = GetUIText(MAIL_TEXT, "goods_category")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
          frame:SetHeight(rowFrame:GetHeight())
          local icon = frame:CreateDrawable(TEXTURE_PATH.RAID_RECRUIT, GetRecruitTypeIconKey(info.type), "background")
          icon:AddAnchor("LEFT", frame, 0, 0)
          local categoryStr = frame:CreateChildWidget("label", "categoryStr", 0, true)
          categoryStr:AddAnchor("LEFT", icon, "RIGHT", 5, 0)
          categoryStr:SetAutoResize(true)
          categoryStr:SetHeight(FONT_SIZE.MIDDLE)
          categoryStr:SetText(info.subTypeName)
          categoryStr.style:SetColorByKey("default")
          return frame
        end
      }
    })
    raidInfoTable:AddRow("desc", {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_description"),
        [W_MODULE.ATTRIBUTE.ANCHOR_POINT] = "TOPLEFT"
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local scrollWindow = CreateDescriptionScrollWindow(valueWidgetName, valueMaxWidth, rowFrame, true)
          scrollWindow:SetText(subTypeInfo.comment)
          return scrollWindow
        end
      }
    })
    raidInfoTable:AddRow("limitLevel", {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_level_limit")
      },
      value = {
        string = GetLevelToString(info.limitLevel, nil, nil, true)
      }
    })
    raidInfoTable:AddRow("limitGearPoint", {
      title = {
        string = GetUIText(COMMON_TEXT, "gear_score_limit")
      },
      value = {
        string = string.format(info.limitGearPoint)
      }
    })
    raidInfoTable:AddRow("departureTime", {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_departure_time")
      },
      value = {
        string = locale.time.GetDateToDateFormat(info, FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE):match("^%s*(.-)%s*$")
      }
    })
    local raidOwnerInfoable = W_MODULE:Create("raidOwnerInfo", dialog, W_MODULE.TYPES.HEADER_TABLE_B, {
      title = GetUIText(COMMON_TEXT, "raid_owner_info"),
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = localeLayoutSet.raidJoiningDialogLeftPresetWidth,
      [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = headerTableRowInset
    })
    dialog:RegisterStack(raidOwnerInfoable)
    raidOwnerInfoable:AddRow("name", {
      title = {
        string = GetUIText(COMMON_TEXT, "name")
      },
      value = {
        string = info.ownerName
      }
    })
    raidOwnerInfoable:AddRow("level", {
      title = {
        string = GetUIText(COMMON_TEXT, "level")
      },
      value = {
        string = GetLevelToString(info.ownerLevel, nil, nil, true)
      }
    })
    raidOwnerInfoable:AddRow("expedition", {
      title = {
        string = GetUIText(COMMON_TEXT, "expedition")
      },
      value = {
        string = info.ownerExpedition == "" and X2Locale:LocalizeUiText(TOOLTIP_TEXT, "nobody") or info.ownerExpedition
      }
    })
    raidOwnerInfoable:AddRow("guide", {
      title = {
        string = GetUIText(COMMON_TEXT, "guide_explanation"),
        [W_MODULE.ATTRIBUTE.ANCHOR_POINT] = "TOPLEFT"
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
          frame:SetWidth(valueMaxWidth)
          local inset = 5
          local string = siegeRaid and GetUIText(COMMON_TEXT, "siege_raid_recruit_msg") or info.msg
          local textbox = frame:CreateChildWidget("textbox", valueWidgetName, 0, true)
          textbox:AddAnchor("TOPLEFT", frame, 0, 0)
          textbox:SetInset(0, 0, inset, 0)
          textbox:SetWidth(frame:GetWidth() - inset)
          textbox:SetAutoResize(true)
          textbox.style:SetAlign(ALIGN_LEFT)
          textbox.style:SetColorByKey("default")
          textbox:SetText(string)
          local bg = CreateContentBackground(textbox, "TYPE2", "orange")
          if string == "" then
            bg:AddAnchor("TOPLEFT", frame, -inset, -inset)
            bg:AddAnchor("BOTTOMRIGHT", frame, inset, inset)
            frame:SetHeight(inset * 3)
          else
            bg:AddAnchor("TOPLEFT", frame, -inset * 2, -inset * 2)
            bg:AddAnchor("BOTTOMRIGHT", frame, inset, inset)
            frame:SetHeight(textbox:GetHeight() + inset)
          end
          return frame
        end
      }
    })
    local roleInfoTitleBox = W_MODULE:Create("roleInfo", dialog, W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX, {
      titleInfo = {
        title = GetUIText(RAID_TEXT, "set_my_role")
      }
    }, {
      [W_MODULE.ATTRIBUTE.SELECT_INDEX] = 5,
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_TYPE] = "grid",
      [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = W_MODULE:GetRoleInfo()
    })
    dialog:RegisterStack(roleInfoTitleBox)
    function dialog:OkProc()
      X2Team:RaidApplicantAdd(info.ownerId, roleInfoTitleBox:GetCheckedData(), info.createTime)
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
end
local levelList = X2Team:GetRaidRecruitLimitLevelList()
local gearPointList = X2Team:GetRaidRecruitLimitGearPointList()
function ShowRecruitmentOfRaidDialog(parent)
  if X2Team:IsSiegeRaidTeam() then
    return
  end
  local function DialogHandler(dialog)
    dialog:UseExpandWidth()
    dialog:SetTitle(GetUIText(COMMON_TEXT, "raid_recruit"))
    local raidInfoTable = W_MODULE:Create("raidInfo", dialog, W_MODULE.TYPES.HEADER_TABLE_B, {
      title = GetUIText(COMMON_TEXT, "raid_type"),
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = localeLayoutSet.recruitmentOfRaidDialogLeftPresetWidth
    })
    dialog:RegisterStack(raidInfoTable)
    local detailInfoTable = W_MODULE:Create("detailInfoTable", dialog, W_MODULE.TYPES.HEADER_TABLE_B, {
      title = GetUIText(COMMON_TEXT, "set_detail"),
      [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = localeLayoutSet.recruitmentOfRaidDialogLeftPresetWidth
    })
    dialog:RegisterStack(detailInfoTable)
    local dataManager = {}
    local descRowKey = "desc"
    local limitLevelRowKey = "limitLevel"
    local limitGearPointRowKey = "limitGearPoint"
    local function FillDescription(type, subType)
      local info = X2Team:GetRaidRecruitSubType(type, subType)
      if info == nil then
        return
      end
      raidInfoTable:UpdateRow(descRowKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            valueWidget:SetText(info.comment)
          end
        }
      })
      detailInfoTable:UpdateRow(limitLevelRowKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            local levelDatas = {}
            for i = 1, #levelList do
              local current = levelList[i]
              if current >= info.level then
                local data = {value = current}
                if IsHeirLevel(current) then
                  local heirLevel = current - X2Player:GetMinHeirLevel()
                  data.text = GetCommonText("heir_level_with_value", heirLevel)
                else
                  data.text = GetCommonText("level_with_value", current)
                end
                table.insert(levelDatas, data)
              end
            end
            valueWidget:Clear()
            valueWidget:AppendItems(levelDatas, true)
          end
        }
      })
      detailInfoTable:UpdateRow(limitGearPointRowKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            local gearPointDatas = {}
            for i = 1, #gearPointList do
              local current = gearPointList[i]
              local data = {
                value = current,
                text = tostring(current)
              }
              table.insert(gearPointDatas, data)
            end
            valueWidget:Clear()
            valueWidget:AppendItems(gearPointDatas, true)
          end
        }
      })
    end
    local firstCategoryRowKey = "firstCategory"
    local secondCategoryRowKey = "secondCategory"
    raidInfoTable:AddRow(firstCategoryRowKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_type_1")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
          frame:SetHeight(rowFrame:GetHeight())
          local icon = frame:CreateDrawable(TEXTURE_PATH.RAID_RECRUIT, GetRecruitTypeIconKey(), "background")
          icon:AddAnchor("LEFT", frame, 0, 0)
          frame.icon = icon
          local typeComboBox = W_CTRL.CreateComboBox("typeComboBox", frame)
          typeComboBox:SetWidth(145)
          typeComboBox:AddAnchor("LEFT", icon, "RIGHT", 3, 0)
          frame.typeComboBox = typeComboBox
          frame:SetHeight(typeComboBox:GetHeight())
          return frame
        end
      }
    })
    raidInfoTable:AddRow(secondCategoryRowKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_type_2")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local subTypeComboBox = W_CTRL.CreateComboBox(valueWidgetName, rowFrame)
          subTypeComboBox:SetWidth(valueMaxWidth)
          function subTypeComboBox:SelectedProc()
            local info = self:GetSelectedInfo()
            if info == nil then
              return
            end
            dataManager[secondCategoryRowKey] = info.value
            FillDescription(dataManager[firstCategoryRowKey], info.value)
          end
          return subTypeComboBox
        end
      }
    })
    raidInfoTable:AddRow(descRowKey, {
      [W_MODULE.ATTRIBUTE.SPECIAL_INSET_BETWEEN_ROW] = 15,
      title = {
        string = GetUIText(COMMON_TEXT, "raid_description"),
        [W_MODULE.ATTRIBUTE.ANCHOR_POINT] = "TOPLEFT"
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          return CreateDescriptionScrollWindow(valueWidgetName, valueMaxWidth, rowFrame, false)
        end
      }
    })
    local function FillSubType(type)
      if type == nil then
        return
      end
      raidInfoTable:UpdateRow(secondCategoryRowKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            local subTypeList = X2Team:GetRaidRecruitSubTypeList({type}, true)
            local subDatas = {}
            for i = 1, #subTypeList do
              local data = {
                text = subTypeList[i].name,
                value = subTypeList[i].subType
              }
              table.insert(subDatas, data)
            end
            valueWidget:Clear()
            valueWidget:AppendItems(subDatas, true)
          end
        }
      })
    end
    local comboboxWidth = 175
    detailInfoTable:AddRow(limitLevelRowKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_level_limit")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local limitLevelComboBox = W_CTRL.CreateComboBox(valueWidgetName, rowFrame)
          limitLevelComboBox:SetWidth(comboboxWidth)
          function limitLevelComboBox:SelectedProc(index)
            local info = self:GetSelectedInfo()
            if info == nil then
              return
            end
            dataManager[limitLevelRowKey] = info.value
          end
          return limitLevelComboBox
        end
      }
    })
    detailInfoTable:AddRow(limitGearPointRowKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_gear_point_limit")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local limitGearPointComboBox = W_CTRL.CreateComboBox(valueWidgetName, rowFrame)
          limitGearPointComboBox:SetWidth(comboboxWidth)
          function limitGearPointComboBox:SelectedProc(index)
            local info = self:GetSelectedInfo()
            if info == nil then
              return
            end
            dataManager[limitGearPointRowKey] = info.value
          end
          return limitGearPointComboBox
        end
      }
    })
    local peopleCountRowKey = "peopleCount"
    detailInfoTable:AddRow(peopleCountRowKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_volume_recruitment")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, true)
          frame:SetWidth(valueMaxWidth)
          local inset = 5
          local fixedCount = frame:CreateChildWidget("label", "fixedCount", 0, true)
          fixedCount:AddAnchor("LEFT", frame, 0, 0)
          fixedCount:SetExtent(comboboxWidth / 2 - inset, FONT_SIZE.MIDDLE)
          fixedCount.style:SetColorByKey("default")
          fixedCount.style:SetAlign(ALIGN_RIGHT)
          local memberCount = X2Team:CountTeamMembers(X2Team:GetMyTeamJointOrder())
          if memberCount == 0 or X2Team:IsTeamOwner(X2Team:GetMyTeamJointOrder(), X2Team:GetTeamPlayerIndex()) == false then
            memberCount = 1
          end
          fixedCount:SetText(F_TEXT.SetSlashFormat(memberCount, ""))
          local headcountList = X2Team:GetRaidRecruitHeadcountList()
          local headcountDatas = {}
          for i = 1, #headcountList do
            local data = {
              text = tostring(headcountList[i]),
              value = headcountList[i]
            }
            table.insert(headcountDatas, data)
          end
          local peopleCountComboBox = W_CTRL.CreateComboBox("peopleCountComboBox", frame)
          peopleCountComboBox:SetWidth(comboboxWidth / 2)
          peopleCountComboBox:AddAnchor("LEFT", fixedCount, "RIGHT", inset, 0)
          function peopleCountComboBox:SelectedProc(index)
            local info = self:GetSelectedInfo()
            if info == nil then
              return
            end
            dataManager[peopleCountRowKey] = info.value
          end
          peopleCountComboBox:AppendItems(headcountDatas)
          frame:SetHeight(peopleCountComboBox:GetHeight())
          return frame
        end
      }
    })
    local RAID_RECRUIT_PER_MINUTE = 10
    local departureTimeRowKey = "departureTime"
    detailInfoTable:AddRow(departureTimeRowKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_departure_time")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local timeComboBox = W_CTRL.CreateComboBox(valueWidgetName, rowFrame)
          timeComboBox:SetWidth(comboboxWidth)
          timeComboBox:SetVisibleItemCount(60 / RAID_RECRUIT_PER_MINUTE)
          return timeComboBox
        end
      }
    })
    local joiningMethodRowKey = "joiningMethod"
    detailInfoTable:AddRow(joiningMethodRowKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_join_type")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local joinTexts = GetRiadJoinTextList(true)
          local joinRadioBoxes = CreateRadioGroup(valueWidgetName, rowFrame, "horizen")
          joinRadioBoxes:SetWidth(valueMaxWidth)
          joinRadioBoxes:SetData(joinTexts)
          joinRadioBoxes:Check(1, false)
          dataManager[joiningMethodRowKey] = true
          local function OnRadioChanged(self, index, dataValue)
            dataManager[joiningMethodRowKey] = dataValue == 1 and true or false
          end
          joinRadioBoxes:SetHandler("OnRadioChanged", OnRadioChanged)
          return joinRadioBoxes
        end
      }
    })
    local expenseRowKey = "expense"
    detailInfoTable:AddRow(expenseRowKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "raid_promotional_expenses")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, false)
          frame:SetExtent(valueMaxWidth, DEFAULT_SIZE.COMBOBOX_HEIGHT - 5)
          local value = W_MODULE:Create("expense", frame, W_MODULE.TYPES.VALUE_BOX, nil, {
            [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false,
            [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
            [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT
          })
          value:SetWidth(valueMaxWidth)
          value:AddAnchor("LEFT", frame, 0, 0)
          frame.value = value
          function detailInfoTable:Satisfy()
            return value:Satisfy()
          end
          return frame
        end
      }
    })
    raidInfoTable:UpdateRow(firstCategoryRowKey, {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          local typeList = X2Team:GetRaidRecruitTypeList()
          local recruitDatas = {}
          for i = 1, #typeList do
            local data = {
              text = typeList[i].name,
              value = typeList[i].type
            }
            table.insert(recruitDatas, data)
          end
          function valueWidget.typeComboBox:SelectedProc(index)
            local info = self:GetSelectedInfo()
            if info == nil then
              return
            end
            dataManager[firstCategoryRowKey] = info.value
            FillSubType(info.value)
            valueWidget.icon:SetTextureInfo(GetRecruitTypeIconKey(info.value))
          end
          valueWidget.typeComboBox:AppendItems(recruitDatas)
        end
      }
    })
    local function FillExpense(cost)
      detailInfoTable:UpdateRow(expenseRowKey, {
        value = {
          [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
            local data = {
              [W_MODULE.ATTRIBUTE.TYPE] = "cost",
              [W_MODULE.ATTRIBUTE.VALUE] = cost
            }
            valueWidget.value:SetData(data)
          end
        }
      })
    end
    detailInfoTable:UpdateRow(departureTimeRowKey, {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          local DEFAULT_FORMAT_FILTER = FORMAT_FILTER.HOUR + FORMAT_FILTER.MINUTE
          local timeDatas = {}
          local timeMap = {}
          for hour = 0, 23 do
            for minute = 0, 59, RAID_RECRUIT_PER_MINUTE do
              local info = {}
              info.hour = hour
              info.minute = minute
              timeMap[#timeMap + 1] = info
              local data = {
                value = #timeMap,
                text = locale.time.GetDateToDateFormat(info, DEFAULT_FORMAT_FILTER)
              }
              table.insert(timeDatas, data)
            end
          end
          function valueWidget:SelectedProc(index)
            local info = self:GetSelectedInfo()
            if info == nil then
              return
            end
            local expense = 0
            local timeInfo = timeMap[index]
            if timeInfo ~= nil then
              dataManager[departureTimeRowKey] = timeInfo
              expense, _ = X2Team:GetRaidRecruitExpense(timeInfo.hour, timeInfo.minute)
            end
            FillExpense(expense)
          end
          valueWidget:AppendItems(timeDatas)
        end
      }
    })
    local editboxMultiline = W_MODULE:Create("editboxMultiline", dialog, W_MODULE.TYPES.EDITBOX_MULTILINE_TITLE_BOX, {
      titleInfo = {
        title = GetUIText(COMMON_TEXT, "guide_explanation")
      }
    }, {
      [W_MODULE.ATTRIBUTE.MAX_LETTER] = 50,
      [W_MODULE.ATTRIBUTE.WINDOW_WIDTH_PRESET] = WINDOW_WIDTH_450
    })
    dialog:RegisterStack(editboxMultiline)
    function dialog:OkProc()
      X2Team:RaidRecruitAdd(dataManager[firstCategoryRowKey], dataManager[secondCategoryRowKey], dataManager[peopleCountRowKey], dataManager[limitLevelRowKey], dataManager[joiningMethodRowKey], editboxMultiline:GetDataPartially(W_MODULE.ATTRIBUTE.TEXT), dataManager[departureTimeRowKey].hour, dataManager[departureTimeRowKey].minute, dataManager[limitGearPointRowKey])
    end
  end
  X2DialogManager:RequestDialog(DialogHandler, parent:GetId())
end
