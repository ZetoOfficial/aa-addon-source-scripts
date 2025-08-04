local EXPEDITION_GUILDFUNCTIONS_WIDTH = 430
local EXPEDITION_GUILDFUNCTIONS_HEIGHT = 600
local MAX_GUILD_FUNCTION_LEVELS = 8
function SetViewOfExpeditionGuildFunctions(parent)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local max_width = EXPEDITION_GUILDFUNCTIONS_WIDTH - sideMargin * 2
  local windowHeight = 0
  local midHeight = 0
  local expedMgrWnd = parent:GetParent():GetParent()
  local window = CreateWindow("guildFunctionsWindow", expedMgrWnd)
  window:SetExtent(EXPEDITION_GUILDFUNCTIONS_WIDTH, EXPEDITION_GUILDFUNCTIONS_HEIGHT)
  window:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_title"))
  local okButton = window:CreateChildWidget("button", "okButton", 0, false)
  okButton:SetText(GetUIText(COMMON_TEXT, "ok"))
  okButton:SetStyle("text_default")
  okButton:AddAnchor("BOTTOM", window, 0, -20)
  window.okButton = okButton
  local scrollWnd = CreateScrollWindow(window, "guildFunctionsScrollWnd", 0)
  scrollWnd:AddAnchor("TOPLEFT", window, sideMargin, titleMargin)
  scrollWnd:AddAnchor("BOTTOMRIGHT", window, -sideMargin, bottomMargin)
  scrollWnd.contentHeight = 0
  window.scrollWnd = scrollWnd
  local gfTitle1 = scrollWnd.content:CreateChildWidget("label", "gfTitle1", 0, true)
  gfTitle1:SetAutoResize(true)
  gfTitle1:SetHeight(FONT_SIZE.LARGE)
  gfTitle1.style:SetFontSize(FONT_SIZE.LARGE)
  gfTitle1:AddAnchor("TOP", scrollWnd.content, 0, 10)
  gfTitle1.style:SetAlign(ALIGN_CENTER)
  gfTitle1.style:SetColorByKey("default")
  gfTitle1:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_bank_title"))
  windowHeight = 50 + gfTitle1:GetHeight()
  local gfMidWin1 = scrollWnd.content:CreateChildWidget("emptywidget", "gfMidWin1", 0, true)
  gfMidWin1:SetWidth(316)
  gfMidWin1:AddAnchor("TOP", gfTitle1, "BOTTOM", 0, 5)
  local gfMidBg1 = CreateContentBackground(gfMidWin1, "TYPE2", "orange")
  gfMidBg1:AddAnchor("TOPLEFT", gfMidWin1, 0, 0)
  gfMidBg1:AddAnchor("BOTTOMRIGHT", gfMidWin1, 0, 0)
  windowHeight = windowHeight + 15
  local gfBankStatus = gfMidWin1:CreateChildWidget("textbox", "gfBankStatus", 0, true)
  gfBankStatus:SetExtent(300, FONT_SIZE.MIDDLE)
  gfBankStatus.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfBankStatus:AddAnchor("TOPLEFT", gfMidBg1, 12, 10)
  gfBankStatus:SetAutoResize(true)
  gfBankStatus.style:SetAlign(ALIGN_LEFT)
  gfBankStatus.style:SetColorByKey("default")
  gfBankStatus:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_status"))
  window.gfBankStatus = gfBankStatus
  midHeight = 60
  local gfLabel1 = gfMidWin1:CreateChildWidget("label", "gfLabel1", 0, true)
  gfLabel1:SetAutoResize(true)
  gfLabel1:SetHeight(FONT_SIZE.MIDDLE)
  gfLabel1.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfLabel1:AddAnchor("TOPLEFT", gfBankStatus, "BOTTOMLEFT", 0, 20)
  gfLabel1.style:SetAlign(ALIGN_LEFT)
  gfLabel1.style:SetColorByKey("default")
  gfLabel1:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_manage"))
  local levelListBankCombo = W_CTRL.CreateComboBox("levelListBankCombo", gfMidWin1)
  levelListBankCombo:SetExtent(198, 21)
  levelListBankCombo:AddAnchor("TOPLEFT", gfLabel1, "BOTTOMLEFT", 0, 5)
  levelListBankCombo:SetEllipsis(true, {
    "LEFT",
    levelListBankCombo,
    "RIGHT",
    0,
    levelListBankCombo:GetHeight() + 8
  })
  levelListBankCombo:ShowDropdownTooltip(true)
  levelListBankCombo.limitItemCount = 4
  window.levelListBankCombo = levelListBankCombo
  midHeight = midHeight + 13 + 60
  gfMidWin1.midHeight = midHeight
  gfMidWin1:SetHeight(midHeight)
  local gfBankAPCButton = gfMidWin1:CreateChildWidget("button", "gfBankAPCButton", 0, false)
  gfBankAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_btn"))
  gfBankAPCButton:SetStyle("text_default")
  gfBankAPCButton:AddAnchor("LEFT", levelListBankCombo, "RIGHT", 5, 0)
  window.gfBankAPCButton = gfBankAPCButton
  local guildBankInfoButton = gfMidWin1:CreateChildWidget("button", "guildBankInfoButton", 0, true)
  guildBankInfoButton:SetStyle("question_mark")
  guildBankInfoButton:AddAnchor("TOPRIGHT", gfMidBg1, -10, 10)
  guildBankInfoButton:Enable(true)
  window.guildBankInfoButton = guildBankInfoButton
  local function GetInfo()
    local newInfo = {}
    local info = X2Faction:GetGuildFunctionBuffInfo(EGFT_BUFF)
    local counter = 1
    for i = 1, MAX_GUILD_FUNCTION_LEVELS do
      for j = 1, MAX_GUILD_FUNCTION_BUFF_TYPE do
        local buff = X2Ability:GetBuffTooltip(info[i * MAX_GUILD_FUNCTION_BUFF_TYPE + j], 1)
        if buff ~= nil then
          newInfo[counter] = {}
          newInfo[counter].level = i
          newInfo[counter].levelName = buff.name
          newInfo[counter].buffInfo = buff
          counter = counter + 1
        end
      end
    end
    return newInfo
  end
  local guildBuffWindow = CreateInfoByGradeOrLevel("guildBuffWindow", {
    title = GetCommonText("expedition_func_buff_title"),
    info = GetInfo(),
    gradeIcon = {
      path = "ui/expedition/gradeinfo.dds",
      defaultKey = "level_01",
      keyGetter = function(data)
        return string.format("level_0%d", data.level)
      end
    }
  })
  guildBuffWindow:Show(false)
  guildBuffWindow:AddAnchor("TOPRIGHT", window, 0, 10)
  window.guildBuffWindow = guildBuffWindow
  local gfTitle2 = scrollWnd.content:CreateChildWidget("label", "gfTitle2", 0, true)
  gfTitle2:SetAutoResize(true)
  gfTitle2:SetHeight(FONT_SIZE.LARGE)
  gfTitle2.style:SetFontSize(FONT_SIZE.LARGE)
  gfTitle2:AddAnchor("BOTTOM", gfMidWin1, 0, 30)
  gfTitle2.style:SetAlign(ALIGN_CENTER)
  gfTitle2.style:SetColorByKey("default")
  gfTitle2:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buff_title"))
  windowHeight = windowHeight + 10 + gfTitle2:GetHeight()
  local gfMidWin2 = scrollWnd.content:CreateChildWidget("emptywidget", "gfMidWin2", 0, true)
  gfMidWin2:SetWidth(316)
  gfMidWin2:AddAnchor("TOP", gfTitle2, "BOTTOM", 0, 5)
  local gfMidBg2 = CreateContentBackground(gfMidWin2, "TYPE2", "orange")
  gfMidBg2:AddAnchor("TOPLEFT", gfMidWin2, 0, 0)
  gfMidBg2:AddAnchor("BOTTOMRIGHT", gfMidWin2, 0, 0)
  windowHeight = windowHeight + 15
  local gfBuffStatus = gfMidWin2:CreateChildWidget("textbox", "gfBuffStatus", 0, true)
  gfBuffStatus:SetExtent(300, FONT_SIZE.MIDDLE)
  gfBuffStatus.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfBuffStatus:AddAnchor("TOPLEFT", gfMidBg2, 12, 10)
  gfBuffStatus:SetAutoResize(true)
  gfBuffStatus.style:SetAlign(ALIGN_LEFT)
  gfBuffStatus.style:SetColorByKey("default")
  gfBuffStatus:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_status"))
  window.gfBuffStatus = gfBuffStatus
  local midHeight2 = 60
  local gfLabel2 = gfMidWin2:CreateChildWidget("label", "gfLabel2", 0, true)
  gfLabel2:SetAutoResize(true)
  gfLabel2:SetHeight(FONT_SIZE.MIDDLE)
  gfLabel2.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfLabel2:AddAnchor("TOPLEFT", gfBuffStatus, "BOTTOMLEFT", 0, 20)
  gfLabel2.style:SetAlign(ALIGN_LEFT)
  gfLabel2.style:SetColorByKey("default")
  gfLabel2:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_manage"))
  local levelListBuffCombo = W_CTRL.CreateComboBox("levelListBuffCombo", gfMidWin2)
  levelListBuffCombo:SetExtent(198, 21)
  levelListBuffCombo:AddAnchor("TOPLEFT", gfLabel2, "BOTTOMLEFT", 0, 5)
  levelListBuffCombo:SetEllipsis(true, {
    "LEFT",
    levelListBuffCombo,
    "RIGHT",
    0,
    levelListBuffCombo:GetHeight() + 8
  })
  levelListBuffCombo:ShowDropdownTooltip(true)
  levelListBuffCombo.limitItemCount = 4
  window.levelListBuffCombo = levelListBuffCombo
  midHeight2 = midHeight2 + 13 + 60
  gfMidWin2.midHeight = midHeight2
  gfMidWin2:SetHeight(midHeight2)
  local gfBuffAPCButton = gfMidWin2:CreateChildWidget("button", "gfBuffAPCButton", 0, false)
  gfBuffAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_btn"))
  gfBuffAPCButton:SetStyle("text_default")
  gfBuffAPCButton:AddAnchor("LEFT", levelListBuffCombo, "RIGHT", 5, 0)
  window.gfBuffAPCButton = gfBuffAPCButton
  midHeight = midHeight + midHeight2
  local guildEffectInfoButton = gfMidWin2:CreateChildWidget("button", "guildEffectInfoButton", 0, true)
  guildEffectInfoButton:SetStyle("question_mark")
  guildEffectInfoButton:AddAnchor("TOPRIGHT", gfMidBg2, -10, 10)
  guildEffectInfoButton:Enable(true)
  window.guildEffectInfoButton = guildEffectInfoButton
  local gfTitle3 = scrollWnd.content:CreateChildWidget("label", "gfTitle3", 0, true)
  gfTitle3:SetAutoResize(true)
  gfTitle3:SetHeight(FONT_SIZE.LARGE)
  gfTitle3.style:SetFontSize(FONT_SIZE.LARGE)
  gfTitle3:AddAnchor("BOTTOM", gfMidWin2, 0, 30)
  gfTitle3.style:SetAlign(ALIGN_CENTER)
  gfTitle3.style:SetColorByKey("default")
  gfTitle3:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_shop_title"))
  windowHeight = windowHeight + 10 + gfTitle3:GetHeight()
  local gfMidWin3 = scrollWnd.content:CreateChildWidget("emptywidget", "gfMidWin3", 0, true)
  gfMidWin3:SetWidth(316)
  gfMidWin3:AddAnchor("TOP", gfTitle3, "BOTTOM", 0, 5)
  local gfMidBg3 = CreateContentBackground(gfMidWin3, "TYPE2", "orange")
  gfMidBg3:AddAnchor("TOPLEFT", gfMidWin3, 0, 0)
  gfMidBg3:AddAnchor("BOTTOMRIGHT", gfMidWin3, 0, 0)
  windowHeight = windowHeight + 15
  local gfShopStatus = gfMidWin3:CreateChildWidget("textbox", "gfShopStatus", 0, true)
  gfShopStatus:SetExtent(300, FONT_SIZE.MIDDLE)
  gfShopStatus.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfShopStatus:AddAnchor("TOPLEFT", gfMidBg3, 12, 10)
  gfShopStatus:SetAutoResize(true)
  gfShopStatus.style:SetAlign(ALIGN_LEFT)
  gfShopStatus.style:SetColorByKey("default")
  gfShopStatus:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_status"))
  window.gfShopStatus = gfShopStatus
  local midHeight2 = 60
  local gfLabel3 = gfMidWin3:CreateChildWidget("label", "gfLabel3", 0, true)
  gfLabel3:SetAutoResize(true)
  gfLabel3:SetHeight(FONT_SIZE.MIDDLE)
  gfLabel3.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfLabel3:AddAnchor("TOPLEFT", gfShopStatus, "BOTTOMLEFT", 0, 20)
  gfLabel3.style:SetAlign(ALIGN_LEFT)
  gfLabel3.style:SetColorByKey("default")
  gfLabel3:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_manage"))
  local levelListShopCombo = W_CTRL.CreateComboBox("levelListShopCombo", gfMidWin3)
  levelListShopCombo:SetExtent(198, 21)
  levelListShopCombo:AddAnchor("TOPLEFT", gfLabel3, "BOTTOMLEFT", 0, 5)
  levelListShopCombo:SetEllipsis(true, {
    "LEFT",
    levelListShopCombo,
    "RIGHT",
    0,
    levelListShopCombo:GetHeight() + 8
  })
  levelListShopCombo:ShowDropdownTooltip(true)
  levelListShopCombo.limitItemCount = 4
  window.levelListShopCombo = levelListShopCombo
  midHeight2 = midHeight2 + 13 + 60
  gfMidWin3.midHeight = midHeight2
  gfMidWin3:SetHeight(midHeight2)
  local gfShopAPCButton = gfMidWin3:CreateChildWidget("button", "gfShopAPCButton", 0, false)
  gfShopAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_btn"))
  gfShopAPCButton:SetStyle("text_default")
  gfShopAPCButton:AddAnchor("LEFT", levelListShopCombo, "RIGHT", 5, 0)
  window.gfShopAPCButton = gfShopAPCButton
  midHeight = midHeight + midHeight2
  local guildShopInfoButton = gfMidWin3:CreateChildWidget("button", "guildShopInfoButton", 0, true)
  guildShopInfoButton:SetStyle("question_mark")
  guildShopInfoButton:AddAnchor("TOPRIGHT", gfMidBg3, -10, 10)
  guildShopInfoButton:Enable(true)
  window.guildShopInfoButton = guildShopInfoButton
  local gfTitle4 = scrollWnd.content:CreateChildWidget("label", "gfTitle4", 0, true)
  gfTitle4:SetAutoResize(true)
  gfTitle4:SetHeight(FONT_SIZE.LARGE)
  gfTitle4.style:SetFontSize(FONT_SIZE.LARGE)
  gfTitle4:AddAnchor("BOTTOM", gfMidWin3, 0, 30)
  gfTitle4.style:SetAlign(ALIGN_CENTER)
  gfTitle4.style:SetColorByKey("default")
  gfTitle4:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_quest_title"))
  windowHeight = windowHeight + 10 + gfTitle4:GetHeight()
  local gfMidWin4 = scrollWnd.content:CreateChildWidget("emptywidget", "gfMidWin4", 0, true)
  gfMidWin4:SetWidth(316)
  gfMidWin4:AddAnchor("TOP", gfTitle4, "BOTTOM", 0, 5)
  local gfMidBg4 = CreateContentBackground(gfMidWin4, "TYPE2", "orange")
  gfMidBg4:AddAnchor("TOPLEFT", gfMidWin4, 0, 0)
  gfMidBg4:AddAnchor("BOTTOMRIGHT", gfMidWin4, 0, 0)
  windowHeight = windowHeight + 15
  local gfQuestStatus = gfMidWin4:CreateChildWidget("textbox", "gfQuestStatus", 0, true)
  gfQuestStatus:SetExtent(300, FONT_SIZE.MIDDLE)
  gfQuestStatus.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfQuestStatus:AddAnchor("TOPLEFT", gfMidBg4, 12, 10)
  gfQuestStatus:SetAutoResize(true)
  gfQuestStatus.style:SetAlign(ALIGN_LEFT)
  gfQuestStatus.style:SetColorByKey("default")
  gfQuestStatus:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_status"))
  window.gfQuestStatus = gfQuestStatus
  local midHeight2 = 60
  local gfLabel4 = gfMidWin4:CreateChildWidget("label", "gfLabel4", 0, true)
  gfLabel4:SetAutoResize(true)
  gfLabel4:SetHeight(FONT_SIZE.MIDDLE)
  gfLabel4.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfLabel4:AddAnchor("TOPLEFT", gfQuestStatus, "BOTTOMLEFT", 0, 20)
  gfLabel4.style:SetAlign(ALIGN_LEFT)
  gfLabel4.style:SetColorByKey("default")
  gfLabel4:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_manage"))
  local levelListQuestCombo = W_CTRL.CreateComboBox("levelListQuestCombo", gfMidWin4)
  levelListQuestCombo:SetExtent(198, 21)
  levelListQuestCombo:AddAnchor("TOPLEFT", gfLabel4, "BOTTOMLEFT", 0, 5)
  levelListQuestCombo:SetEllipsis(true, {
    "LEFT",
    levelListQuestCombo,
    "RIGHT",
    0,
    levelListQuestCombo:GetHeight() + 8
  })
  levelListQuestCombo:ShowDropdownTooltip(true)
  levelListQuestCombo.limitItemCount = 4
  window.levelListQuestCombo = levelListQuestCombo
  midHeight2 = midHeight2 + 13 + 60
  gfMidWin4.midHeight = midHeight2
  gfMidWin4:SetHeight(midHeight2)
  local gfQuestAPCButton = gfMidWin4:CreateChildWidget("button", "gfQuestAPCButton", 0, false)
  gfQuestAPCButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_activate_btn"))
  gfQuestAPCButton:SetStyle("text_default")
  gfQuestAPCButton:AddAnchor("LEFT", levelListQuestCombo, "RIGHT", 5, 0)
  window.gfQuestAPCButton = gfQuestAPCButton
  midHeight = midHeight + midHeight2
  local guildQuestInfoButton = gfMidWin4:CreateChildWidget("button", "guildQuestInfoButton", 0, true)
  guildQuestInfoButton:SetStyle("question_mark")
  guildQuestInfoButton:AddAnchor("TOPRIGHT", gfMidBg4, -10, 10)
  guildQuestInfoButton:Enable(true)
  window.guildQuestInfoButton = guildQuestInfoButton
  local gfLabelBuy = scrollWnd.content:CreateChildWidget("label", "gfLabelBuy", 0, true)
  gfLabelBuy:SetAutoResize(true)
  gfLabelBuy:SetHeight(FONT_SIZE.MIDDLE)
  gfLabelBuy.style:SetFontSize(FONT_SIZE.MIDDLE)
  gfLabelBuy:AddAnchor("TOPLEFT", gfMidWin4, "BOTTOMLEFT", 12, 30)
  gfLabelBuy.style:SetAlign(ALIGN_LEFT)
  gfLabelBuy.style:SetColorByKey("default")
  gfLabelBuy:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buy_label"))
  local levelListGFCombo = W_CTRL.CreateComboBox("levelListGFCombo", scrollWnd.content)
  levelListGFCombo:SetExtent(138, 21)
  levelListGFCombo:AddAnchor("TOPLEFT", gfLabelBuy, "BOTTOMLEFT", 0, 5)
  levelListGFCombo:SetEllipsis(true, {
    "LEFT",
    levelListGFCombo,
    "RIGHT",
    0,
    levelListGFCombo:GetHeight() + 8
  })
  levelListGFCombo:ShowDropdownTooltip(true)
  levelListGFCombo.limitItemCount = 4
  window.levelListGFCombo = levelListGFCombo
  local amountListGFCombo = W_CTRL.CreateComboBox("amountListGFCombo", scrollWnd.content)
  amountListGFCombo:SetExtent(60, 21)
  amountListGFCombo:AddAnchor("LEFT", levelListGFCombo, "RIGHT", 0, 0)
  amountListGFCombo:SetEllipsis(true, {
    "LEFT",
    amountListGFCombo,
    "RIGHT",
    0,
    amountListGFCombo:GetHeight() + 8
  })
  amountListGFCombo:ShowDropdownTooltip(true)
  amountListGFCombo.limitItemCount = 4
  local amountList = {}
  local BUY_AMOUNTS = {
    1,
    5,
    10,
    20
  }
  for i = 1, #BUY_AMOUNTS do
    local data = {
      color = F_COLOR.GetColor("default"),
      disableColor = F_COLOR.GetColor("gray"),
      value = BUY_AMOUNTS[i],
      useColor = true,
      enable = true
    }
    data.text = string.format("x%d", BUY_AMOUNTS[i])
    table.insert(amountList, data)
  end
  amountListGFCombo:AppendItems(amountList, false)
  amountListGFCombo:Select(1)
  window.amountListGFCombo = amountListGFCombo
  local gfBuyButton = scrollWnd.content:CreateChildWidget("button", "gfBuyButton", 0, false)
  gfBuyButton:SetText(GetUIText(COMMON_TEXT, "expedition_func_buy_btn"))
  gfBuyButton:SetStyle("text_default")
  gfBuyButton:AddAnchor("LEFT", amountListGFCombo, "RIGHT", 5, 0)
  window.gfBuyButton = gfBuyButton
  local function GetLeveListComboStringList(currentLevel, msgKey)
    local levelList = {}
    for i = 1, MAX_GUILD_FUNCTION_LEVELS do
      local data = {
        color = F_COLOR.GetColor("default"),
        disableColor = F_COLOR.GetColor("gray"),
        value = i,
        useColor = true,
        enable = true
      }
      if i == currentLevel then
        data.color = F_COLOR.GetColor("black")
      end
      local myMsgKey = string.format("%s%d", msgKey, i)
      local emptyStr = string.format("%d. %s", i, GetCommonText(myMsgKey))
      data.text = emptyStr
      table.insert(levelList, data)
    end
    return levelList
  end
  function scrollWnd:UpdateLeveListBankCombo(currentLevel)
    local selectList = GetLeveListComboStringList(currentLevel, "expedition_func_bank")
    levelListBankCombo:AppendItems(selectList, false)
    levelListBankCombo:Select(currentLevel)
  end
  function scrollWnd:UpdateLeveListBuffCombo(currentLevel)
    local selectList = GetLeveListComboStringList(currentLevel, "expedition_func_buff")
    levelListBuffCombo:AppendItems(selectList, false)
    levelListBuffCombo:Select(currentLevel)
  end
  function scrollWnd:UpdateLeveListShopCombo(currentLevel)
    local selectList = GetLeveListComboStringList(currentLevel, "expedition_func_shop")
    levelListShopCombo:AppendItems(selectList, false)
    levelListShopCombo:Select(currentLevel)
  end
  function scrollWnd:UpdateLeveListQuestCombo(currentLevel)
    local selectList = GetLeveListComboStringList(currentLevel, "expedition_func_quest")
    levelListQuestCombo:AppendItems(selectList, false)
    levelListQuestCombo:Select(currentLevel)
  end
  local function GetLeveListBuyComboStringList(currentLevel)
    local levelList = {}
    for i = 1, MAX_GUILD_FUNCTION_LEVELS do
      local data = {
        color = F_COLOR.GetColor("default"),
        disableColor = F_COLOR.GetColor("gray"),
        value = i,
        useColor = true,
        enable = true
      }
      local myMsgKey
      if currentLevel < i then
        myMsgKey = "expedition_func_buy_unvailable"
        data.enable = false
      else
        myMsgKey = string.format("expedition_func_buy%d", i)
      end
      local emptyStr = string.format("%d. %s", i, GetCommonText(myMsgKey))
      data.text = emptyStr
      table.insert(levelList, data)
    end
    return levelList
  end
  function scrollWnd:UpdateLeveListBuyCombo(expedLevel)
    local selectList = GetLeveListBuyComboStringList(expedLevel)
    levelListGFCombo:AppendItems(selectList, false)
    levelListGFCombo:Select(expedLevel)
  end
  windowHeight = windowHeight + midHeight + 30
  scrollWnd.contentHeight = windowHeight
  scrollWnd:ResetScroll(scrollWnd.contentHeight)
  return window
end
function DrawGuildFunctionBuffTypeBackground(parent, titleStr)
  local titleBg = parent:CreateDrawable(TEXTURE_PATH.DEFAULT, "type_05", "artwork")
  titleBg:SetTextureColor("brown")
  titleBg:SetExtent(parent:GetWidth(), 40)
  titleBg:AddAnchor("TOP", parent, 0, 0)
  parent.titleBg = titleBg
  local offset = 20
  local leftDeco = parent:CreateDrawable(TEXTURE_PATH.SKILL_ABILITY, "select_bg_deco_left", "artwork")
  leftDeco:AddAnchor("LEFT", titleBg, 0, 0)
  local rightDeco = parent:CreateDrawable(TEXTURE_PATH.SKILL_ABILITY, "select_bg_deco_right", "artwork")
  rightDeco:AddAnchor("RIGHT", titleBg, 0, 0)
  local title = parent:CreateChildWidget("label", "title", 0, false)
  title.style:SetColorByKey("middle_title")
  title.style:SetFontSize(FONT_SIZE.LARGE)
  title:SetText(titleStr)
  title:AddAnchor("CENTER", titleBg, 0, 0)
  function parent:ShowBackgroundAndTitle(visible)
    titleBg:SetVisible(visible)
    leftDeco:SetVisible(visible)
    rightDeco:SetVisible(visible)
    title:Show(visible)
  end
  function parent:ChangeTitle(str)
    title:SetText(str)
  end
  function parent:GetTitleBg()
    return titleBg:GetHeight()
  end
end
local GF_BUFF_CATEGORY_TEXT = {
  X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buff_type1"),
  X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buff_type2"),
  X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buff_type3"),
  X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buff_type4"),
  X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buff_type5"),
  X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_buff_type6")
}
local function CreateGeneralGuildFunctionBuffWidget(id, parent, kind, yOffset)
  local width = (parent:GetWidth() - (MAX_GUILD_FUNCTION_BUFF_TYPE - 1) * 5) / MAX_GUILD_FUNCTION_BUFF_TYPE
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:Show(true)
  wnd:SetWidth(width)
  wnd:SetExtent(width, parent:GetHeight() - yOffset)
  DrawGuildFunctionBuffTypeBackground(wnd, GF_BUFF_CATEGORY_TEXT[kind])
  local kindIcon = parent:CreateDrawable("ui/expedition/icon_buff_custom.dds", string.format("icon_expedition_custom_%d", kind), "artwork")
  kindIcon:AddAnchor("TOP", wnd, 0, wnd.titleBg:GetHeight() + 5)
  local listCtrl = W_MODULE:Create("listCtrl", wnd, W_MODULE.TYPES.LISTCTRL, {
    [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
    [W_MODULE.ATTRIBUTE.DATA] = desc
  }, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.SHOW_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 8,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_buff",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_large",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 170,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl, rowIndex)
          local buffIconBtn = CreateIconButton("buffIconBtn", subItem, "buff")
          local size = F_PREFIX_SIZE:GetIconButtonSize(ICON_SIZE_42)
          buffIconBtn:SetExtent(size, size)
          buffIconBtn:AddAnchor("CENTER", subItem, 0, 0)
          subItem.buffIconBtn = buffIconBtn
          local inset = buffIconBtn:GetWidth() + 5
          subItem:SetInset(inset, 0, 0, 0)
          subItem.style:SetEllipsis(true)
          subItem.style:SetFontSize(FONT_SIZE.LARGE)
          subItem.style:SetAlign(ALIGN_LEFT)
          subItem.style:SetColorByKey("default")
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText("")
            if data.buffInfo ~= nil then
              subItem.buffIconBtn:SetInfo(data.buffInfo)
              subItem.buffIconBtn:Show(true)
            end
          else
            subItem.buffIconBtn:Show(false)
          end
        end
      }
    }
  })
  listCtrl:AddAnchor("TOP", wnd, 0, kindIcon:GetHeight() + wnd.titleBg:GetHeight() + 10)
  local changeButton = wnd:CreateChildWidget("button", "changeButton", 0, false)
  changeButton:SetText(X2Locale:LocalizeUiText(COMMON_TEXT, "expedition_func_change_btn"))
  changeButton:SetStyle("text_default")
  changeButton:AddAnchor("BOTTOM", wnd, 0, -10)
  wnd.changeButton = changeButton
  function wnd:Update(kindArg)
    local datas = {}
    local info = X2Faction:GetGuildFunctionBuffInfo(EGFT_BUFF)
    local counter = 1
    for i = 1, MAX_GUILD_FUNCTION_LEVELS do
      local buff = X2Ability:GetBuffTooltip(info[i * MAX_GUILD_FUNCTION_BUFF_TYPE + kindArg], 1)
      if buff ~= nil then
        datas[counter] = {}
        datas[counter].level = i
        datas[counter].levelName = buff.name
        datas[counter].buffInfo = buff
        counter = counter + 1
      end
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
    changeButton:Enable(false)
    local infoBF = X2Faction:GetGuildFunctionStatus(EGFT_BUFF)
    local infoBuffType = X2Faction:GetGuildFunctionBuffType()
    if infoBF.remaintime > 0 and infoBuffType ~= kindArg then
      changeButton:Enable(true)
    end
  end
  wnd:Update(kind)
  return wnd
end
function CreateGuildFunctionBuffWindow(id, parent)
  local window = CreateWindow(id, parent)
  window:SetWidth(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_900))
  window:SetTitle(GetUIText(COMMON_TEXT, "expedition_func_buff_type_select_title"))
  window:SetSounds("ability_change")
  window:SetExtent(window:GetWidth(), 600)
  local contentWidth = window:GetWidth() - MARGIN.WINDOW_SIDE
  local wnd = window:CreateChildWidget("emptywidget", id, 0, true)
  wnd:SetWidth(contentWidth)
  wnd:SetExtent(contentWidth, window:GetHeight())
  wnd:AddAnchor("TOPLEFT", window, 0, 0)
  wnd.child = {}
  local x = MARGIN.WINDOW_SIDE / 2
  local yOffset = MARGIN.WINDOW_TITLE
  for i = 1, MAX_GUILD_FUNCTION_BUFF_TYPE do
    local child = CreateGeneralGuildFunctionBuffWidget(string.format("child[%d]", i), window, i, yOffset)
    child:AddAnchor("TOPLEFT", wnd, x, yOffset)
    x = x + child:GetWidth()
    wnd.child[i] = child
    function child.changeButton:OnClick()
      local function DialogHandler(wnd)
        local infoBuffType = X2Faction:GetGuildFunctionBuffType()
        local changeCost = X2Ability:CanBuyAbilityChange()
        local changeData = {
          titleInfo = {
            title = GetUIText(COMMON_TEXT, "expedition_func_buff_type_select_title")
          },
          left = {
            UpdateValueFunc = function(leftValueWidget)
              leftValueWidget:SetText(GF_BUFF_CATEGORY_TEXT[infoBuffType])
            end
          },
          right = {
            UpdateValueFunc = function(rightValueWidget)
              rightValueWidget:SetText(GF_BUFF_CATEGORY_TEXT[i])
            end
          }
        }
        local abilityExchange = W_MODULE:Create("abilityExchange", wnd, W_MODULE.TYPES.CHANGE_BOX_A, changeData)
        wnd:RegisterStack(abilityExchange)
        local data = {
          [W_MODULE.ATTRIBUTE.TYPE] = "cost",
          [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.abilityChange,
          [W_MODULE.ATTRIBUTE.VALUE] = changeCost
        }
        local cost = W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, data)
        wnd:RegisterStack(cost)
        function wnd:OkProc()
          X2Faction:SelectGuildFunctionBuffType(i)
          window:Show(false)
        end
        function wnd:GetOkSound()
          return "event_message_box_ability_change_onok"
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, window:GetId())
    end
    child.changeButton:SetHandler("OnClick", child.changeButton.OnClick)
  end
  window:RegisterStack(wnd)
  window:ApplyAutoHeightByStack()
  function window:ShowProc()
    for i = 1, MAX_GUILD_FUNCTION_BUFF_TYPE do
      wnd.child[i]:Update(i)
    end
  end
  return window
end
