memberCount = 0
incMemberCount = 0
maxMemberCount = 0
maxIncMemberCount = 0
local SetViewOfFamilyInfoTab = function(tabWnd)
  local tab = tabWnd:GetParent()
  local featureSet = X2Player:GetFeatureSet()
  local guideWindowBody = {
    {
      title = "family_guide_title",
      content = "family_guide_content"
    }
  }
  if not featureSet.blockFamilyContents then
    table.insert(guideWindowBody, {
      title = "family_guide_title_1",
      content = "family_guide_content_1"
    })
  end
  table.insert(guideWindowBody, {
    title = "family_guide_title_2",
    content = "family_guide_content_2"
  })
  local noticeSection = CreateCommunityNoticeSection("noticeSection", tabWnd, FAMILY_TAB.INFO, {
    guideWindow = {
      title = "family_introduce",
      body = guideWindowBody
    },
    editButton = {
      updateFunc = function()
        return X2Family:IsOwner()
      end,
      editWindow = {
        title = GetUIText(COMMON_TEXT, "family_notice"),
        getter = function()
          local info = X2Family:GetInfo()
          return info == nil and "" or info.notice
        end,
        okFunc = function(text)
          X2Family:SetNotice(text)
        end
      }
    }
  })
  tab:RegisterStack(FAMILY_TAB.INFO, noticeSection)
  function tabWnd:UpdateNoticeSection(data)
    noticeSection:UpdateEditButton()
    noticeSection:FillNotice(data)
  end
  local texturePath = "ui/family/deco_family.dds"
  local familyLevelInfoWnd
  local infoSection = CreateCommunityInfoSection("infoSection", tabWnd, {
    levelCreater = not featureSet.blockFamilyContents and function(id, parent)
      local levelWidget = parent:CreateChildWidget("emptywidget", id, 0, false)
      local icon = levelWidget:CreateDrawable(texturePath, "lvl_01", "background")
      icon:AddAnchor("CENTER", levelWidget, 0, 0)
      levelWidget:SetExtent(icon:GetExtent())
      function levelWidget:SetLevel(level)
        icon:SetTextureInfo(string.format("lvl_0%d", level))
      end
      return levelWidget
    end or nil,
    levelUpdater = not featureSet.blockFamilyContents and function(levelWidget, data)
      levelWidget:SetLevel(data.level or 1)
    end or nil,
    nameCreater = function(id, parent)
      local nameWidget = parent:CreateChildWidget("label", id, 0, false)
      nameWidget:SetHeight(FONT_SIZE.XLARGE)
      nameWidget.style:SetColorByKey("default")
      nameWidget.style:SetFontSize(FONT_SIZE.XLARGE)
      nameWidget:SetAutoResize(true)
      local levelName
      if not featureSet.blockFamilyContents then
        levelName = nameWidget:CreateChildWidget("label", "levelName", 0, false)
        levelName.style:SetColorByKey("blue")
        levelName:SetHeight(FONT_SIZE.MIDDLE)
        levelName:SetAutoResize(true)
        levelName:AddAnchor("LEFT", nameWidget, "RIGHT", 10, 0)
      end
      function nameWidget:SetName(name, extra)
        nameWidget:SetText(name)
        if levelName ~= nil then
          levelName:SetText(extra)
        end
      end
      return nameWidget
    end,
    nameUpdater = function(nameWidget, data)
      nameWidget:SetName(data.name, data.gradeName)
    end,
    expBarCreater = not featureSet.blockFamilyContents and function(id, parent)
      local expBarWidget = W_BAR.CreateStatusBar(id, parent, "item_evolving_material")
      expBarWidget:SetBarColorByKey("expedition_exp_status")
      return expBarWidget
    end or nil,
    expBarUpdater = not featureSet.blockFamilyContents and function(expBarWidget, data)
      expBarWidget:SetMinMaxValues(0, data.maxExp)
      expBarWidget:SetValue(data.exp)
      expBarWidget.tooltipStr = string.format(F_TEXT.SetColonFormat(GetUIText(COMMON_TEXT, "current_exp"), F_TEXT.SetSlashFormat(F_TEXT.SetCommaFormat(data.exp), F_TEXT.SetCommaFormat(data.maxExp))))
    end or nil,
    expBarSideButtonStyle = not featureSet.blockFamilyContents and "question_mark" or nil,
    expBarSideButtonClickFunc = not featureSet.blockFamilyContents and function(button)
      if familyLevelInfoWnd == nil then
        familyLevelInfoWnd = CreateInfoByGradeOrLevel("familyLevelInfoWnd", {
          title = GetCommonText("family_level_effect"),
          info = X2Family:GetEffect(),
          gradeIcon = {
            path = texturePath,
            defaultKey = "lvl_01",
            keyGetter = function(data)
              return string.format("lvl_0%d", data.level)
            end
          }
        })
        tab:RegisterTabChangedTarget(FAMILY_TAB.INFO, familyLevelInfoWnd)
      end
      familyLevelInfoWnd:Show(not familyLevelInfoWnd:IsVisible())
    end or nil
  })
  tab:RegisterStack(FAMILY_TAB.INFO, infoSection)
  local changeNameButton = tabWnd:CreateChildWidget("button", "changeNameButton", 0, true)
  changeNameButton:SetText(GetCommonText("change_name_family"))
  local offset = -30
  if not featureSet.blockFamilyContents then
    changeNameButton:AddAnchor("TOPRIGHT", infoSection, offset, 15)
  else
    changeNameButton:AddAnchor("RIGHT", infoSection, offset, 0)
  end
  changeNameButton:SetStyle("text_default")
  function tabWnd:UpdateInfoSection(data, isOwner)
    infoSection:Fill(data)
    changeNameButton:Show(isOwner)
  end
  local headerTableWidth = tabWnd:GetWidth() / 2
  local headerTableHeight = 145
  local rowInset = 15
  local familyInfoHeaderTable = W_MODULE:Create("familyInfoHeaderTable", tabWnd, W_MODULE.TYPES.HEADER_TABLE_B, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "extra_large",
    title = GetUIText(COMMON_TEXT, "family_info"),
    [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = rowInset,
    valueAnchor = "LEFT"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = headerTableWidth,
    [W_MODULE.ATTRIBUTE.FIXED_HEIGHT] = headerTableHeight
  })
  familyInfoHeaderTable:AddAnchor("TOPLEFT", infoSection, "BOTTOMLEFT", 0, 0)
  local leaderKey = "leader"
  familyInfoHeaderTable:AddRow(leaderKey, {
    title = {
      string = GetUIText(COMMUNITY_TEXT, "family_leader")
    }
  })
  local memberCountKey = "memberCount"
  local guideInfo = X2Family:GetFamilyGuideInfo()
  familyInfoHeaderTable:AddRow(memberCountKey, {
    title = {
      string = GetUIText(COMMON_TEXT, "family_member_count"),
      [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(TOOLTIP_TEXT, "family_extend_info", guideInfo.increaseItemName or "", tostring(guideInfo.maxMemberCount or 0))
    }
  })
  local myInfoHeaderTable = W_MODULE:Create("myInfoHeaderTable", tabWnd, W_MODULE.TYPES.HEADER_TABLE_B, {
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "extra_large",
    title = GetUIText(OPTION_TEXT, "option_item_my_name_nametag"),
    [W_MODULE.ATTRIBUTE.INSET_BETWEEN_ROWS] = rowInset,
    valueAnchor = "LEFT"
  }, {
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = headerTableWidth,
    [W_MODULE.ATTRIBUTE.FIXED_HEIGHT] = headerTableHeight
  })
  myInfoHeaderTable:AddAnchor("TOPRIGHT", infoSection, "BOTTOMRIGHT", 0, 0)
  local roleKey = "role"
  myInfoHeaderTable:AddRow(roleKey, {
    title = {
      string = GetUIText(COMMON_TEXT, "role")
    },
    value = {
      [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
        local size = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_30) - 2
        local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, true)
        frame:SetExtent(valueMaxWidth, FONT_SIZE.MIDDLE)
        local roleName = frame:CreateChildWidget("label", "roleName", 0, false)
        roleName:SetHeight(FONT_SIZE.MIDDLE)
        roleName:SetAutoResize(true)
        roleName.style:SetColorByKey("default")
        roleName:AddAnchor("LEFT", frame, 0, 0)
        local icon = tabWnd:CreateIconDrawable("background")
        icon:AddAnchor("LEFT", roleName, "RIGHT", 5, 0)
        icon:SetExtent(size, size)
        function frame:UpdateRole(name, iconPath)
          roleName:SetText(name)
          if iconPath == nil then
            icon:SetVisible(false)
          else
            icon:ClearAllTextures()
            icon:AddTexture(iconPath)
            icon:SetVisible(true)
          end
        end
        return frame
      end
    }
  })
  local titleKey = "title"
  myInfoHeaderTable:AddRow(titleKey, {
    title = {
      string = GetUIText(COMMON_TEXT, "family_title")
    }
  })
  local livingPointKey = "livingPoint"
  if not featureSet.blockSpendableGamePoint then
    myInfoHeaderTable:AddRow(livingPointKey, {
      title = {
        string = GetUIText(COMMON_TEXT, "living_point")
      },
      value = {
        [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
          local frame = rowFrame:CreateChildWidget("emptywidget", valueWidgetName, 0, true)
          local shopButton = frame:CreateChildWidget("button", "shopButton", 0, false)
          shopButton:AddAnchor("RIGHT", frame, 0, 0)
          shopButton:SetStyle("character_info_btn_shop")
          frame:SetExtent(valueMaxWidth, FONT_SIZE.MIDDLE)
          local LeftClickFunc = function()
            DirectOpenStore(SHOP_OPEN_LIVINGPOINT)
          end
          ButtonOnClickHandler(shopButton, LeftClickFunc)
          local point = F_UNIT.CreatePlayerLivingPoint("point", frame)
          point:SetExtent(valueMaxWidth - shopButton:GetWidth() - 5, FONT_SIZE.MIDDLE)
          point:AddAnchor("LEFT", frame, 0, 0)
          return frame
        end
      }
    })
  end
  function tabWnd:UpdateHeaderTable(data)
    familyInfoHeaderTable:UpdateRow(leaderKey, {
      value = {
        string = data.ownerName
      }
    })
    familyInfoHeaderTable:UpdateRow(memberCountKey, {
      value = {
        string = F_TEXT.SetSlashFormat(data.memberCount, data.maxMemberCount)
      }
    })
    myInfoHeaderTable:UpdateRow(roleKey, {
      value = {
        [W_MODULE.ATTRIBUTE.UPDATE_ROW_FUNC] = function(valueWidget)
          valueWidget:UpdateRole(data.myRoleName or "", data.myRoleIcon)
        end
      }
    })
    myInfoHeaderTable:UpdateRow(titleKey, {
      value = {
        string = data.myTitle
      }
    })
  end
  local decoImage = tabWnd:CreateDrawable(texturePath, "img", "background")
  decoImage:AddAnchor("TOP", infoSection, "BOTTOM", 0, headerTableHeight + 10)
end
function CreateFamilyInfoTab(tabWnd)
  SetViewOfFamilyInfoTab(tabWnd)
  local curName = ""
  local function LeftClickFuncChangeNameButton()
    if curName == "" then
      return
    end
    ShowDialogChangeNameFamily(tabWnd, curName)
  end
  ButtonOnClickHandler(tabWnd.changeNameButton, LeftClickFuncChangeNameButton)
  function tabWnd:Refresh()
    local info = X2Family:GetInfo()
    if info == nil then
      return
    end
    if info.name == "" then
      info.name = GetCommonText("family_no_name", info.ownerName)
    end
    curName = info.name
    memberCount = info.memberCount
    incMemberCount = info.incMemberCount
    maxMemberCount = info.maxMemberCount
    maxIncMemberCount = info.maxIncMemberCount
    tabWnd:UpdateNoticeSection(info.notice)
    tabWnd:UpdateInfoSection(info, X2Family:IsOwner())
    tabWnd:UpdateHeaderTable(info)
  end
  tabWnd:Refresh()
  local OnShow = function(self)
    self:Refresh()
  end
  tabWnd:SetHandler("OnShow", OnShow)
end
