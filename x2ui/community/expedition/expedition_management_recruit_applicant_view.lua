function SetViewOfApplicantManagemanet(id, tabWindow)
  local tab = tabWindow:GetParent()
  local windowWidth = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_680)
  local applicantWnd = CreateWindow(id, tabWindow)
  applicantWnd:SetExtent(windowWidth, 700)
  applicantWnd:SetTitle(GetCommonText("expedition_applicant_managemanet"))
  applicantWnd:AddAnchor("CENTER", "UIParent", 0, 0)
  tab:RegisterTabChangedTarget(EXPEDITION_TAB_MENU_IDX.RECRUIT, applicantWnd)
  local contentWidth = windowWidth - MARGIN.WINDOW_SIDE * 2
  local upperSection = applicantWnd:CreateChildWidget("emptywidget", "upperSection", 0, true)
  upperSection:SetExtent(contentWidth, 45)
  local bg = upperSection:CreateDrawable(TEXTURE_PATH.DEFAULT, "type_05", "background")
  bg:SetTextureColor("brown")
  bg:AddAnchor("TOPLEFT", upperSection, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", upperSection, 0, 0)
  local applicantCount = applicantWnd:CreateChildWidget("textbox", "applicantCount", 0, true)
  applicantCount:SetExtent(500, FONT_SIZE.LARGE)
  applicantCount:SetAutoResize(true)
  applicantCount:SetAutoWordwrap(false)
  applicantCount:AddAnchor("LEFT", upperSection, MARGIN.WINDOW_SIDE / 2, 0)
  applicantCount.style:SetFontSize(FONT_SIZE.LARGE)
  applicantCount.style:SetColorByKey("default")
  local memberCount = applicantWnd:CreateChildWidget("textbox", "memberCount", 0, true)
  memberCount:SetExtent(500, FONT_SIZE.LARGE)
  memberCount:SetAutoResize(true)
  memberCount:SetAutoWordwrap(false)
  memberCount:AddAnchor("RIGHT", upperSection, -MARGIN.WINDOW_SIDE / 2, 0)
  memberCount.style:SetFontSize(FONT_SIZE.LARGE)
  memberCount.style:SetColorByKey("default")
  function upperSection:Update(cur)
    local str = F_TEXT.SetColonFormat(GetCommonText("applicant"), string.format("%s%s", F_COLOR.GetColor("blue", true), F_TEXT.SetSlashFormat(cur, 50)))
    applicantCount:SetText(str)
    local _, total = X2Faction:GetExpeditionMemberCount()
    local levelInfo = X2Faction:GetExpeditionLevelInfo(X2Faction:GetMyExpeditionLevel())
    local maxMemberCount = levelInfo.memberLimit
    local str = F_TEXT.SetColonFormat(GetCommonText("current_member"), string.format("%s%s", F_COLOR.GetColor("blue", true), F_TEXT.SetSlashFormat(total, maxMemberCount)))
    memberCount:SetText(str)
  end
  function upperSection:UpdateCurrentMember()
  end
  applicantWnd:RegisterStack(upperSection)
  local buttonSet = W_MODULE:Create("buttonSet", applicantWnd, W_MODULE.TYPES.BUTTON_SET)
  function applicantWnd:EnableButtonSet(enable)
    buttonSet:UpdateButton("accept", {
      [W_MODULE.ATTRIBUTE.ENABLE] = enable
    })
    buttonSet:UpdateButton("reject", {
      [W_MODULE.ATTRIBUTE.ENABLE] = enable
    })
  end
  local applicantList
  applicantList = W_MODULE:Create("applicantList", applicantWnd, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 20,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_small",
    [W_MODULE.ATTRIBUTE.HAS_PAGE] = true,
    [W_MODULE.ATTRIBUTE.USE_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.USE_ALL_CHECKBOX] = true,
    [W_MODULE.ATTRIBUTE.CHECKBOX_CHANGED_PROC] = function()
      local dataCount = applicantList:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA_COUNT, {only_current_page = true})
      applicantWnd:EnableButtonSet(dataCount > 0)
    end,
    [W_MODULE.ATTRIBUTE.PAGE_CHANGED_PROC] = function(pageIndex, countPerPage)
      applicantWnd:EnableButtonSet(false)
    end,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 255,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("name"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local leftOffset = row:GetCheckboxWidth()
          subItem:SetInset(leftOffset, 0, 0, 0)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, leftOffset)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.name)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 60,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("level"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_TEXTBOX,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(GetLevelToString(data.level + data.heirLevel))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 210,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("memo"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
          local offset = 10
          subItem:SetInset(offset, 0, offset, 0)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, offset * 2)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(data.memo)
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 110,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("register_day"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(string.format("%d.%d.%d", data.year, data.month, data.day))
          else
            subItem:SetText("")
          end
        end
      }
    }
  })
  applicantWnd:RegisterStack(applicantList)
  buttonSet:AddButton("accept", {
    [W_MODULE.ATTRIBUTE.TEXT] = expeditionLocale.texts.accept,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local checkedDatas = applicantList:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
      if checkedDatas == nil then
        return
      end
      local charIds = {}
      for i, v in ipairs(checkedDatas) do
        table.insert(charIds, v.charId)
      end
      X2Faction:RequestExpeditionApplicantAccept(#charIds, charIds)
    end
  })
  buttonSet:AddButton("reject", {
    [W_MODULE.ATTRIBUTE.TEXT] = expeditionLocale.texts.reject,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.CENTER,
    clickFunc = function()
      local checkedDatas = applicantList:GetDataPartially(W_MODULE.ATTRIBUTE.CHECKED_DATA)
      if checkedDatas == nil then
        return
      end
      local charIds = {}
      for i, v in ipairs(checkedDatas) do
        table.insert(charIds, v.charId)
      end
      X2Faction:RequestExpeditionApplicantReject(#charIds, charIds)
    end
  })
  applicantWnd:RegisterStack(buttonSet)
  applicantWnd:ApplyAutoHeightByStack()
  return applicantWnd
end
