local tutorialToggleIcons = {
  ["2594_2_1"] = {
    toggle = "toggle_bag",
    text = locale.inven.bagTitle
  },
  ["2595_1_1"] = {
    toggle = "toggle_bag",
    text = locale.inven.bagTitle
  },
  ["2598_1_1"] = {
    toggle = "toggle_spellbook",
    text = locale.skill.titleText
  },
  ["2600_1_1"] = {
    toggle = "toggle_spellbook",
    text = locale.skill.titleText
  },
  ["2605_1_1"] = {
    toggle = "toggle_quest",
    text = locale.questContext.list
  },
  ["2606_1_1"] = {
    toggle = "toggle_spellbook",
    text = locale.skill.titleText
  },
  ["2609_1_1"] = {
    toggle = "toggle_bag",
    text = locale.inven.bagTitle
  },
  ["2621_1_1"] = {
    toggle = "toggle_worldmap",
    text = locale.map.title
  },
  ["2622_1_1"] = {
    toggle = "toggle_bag",
    text = locale.inven.bagTitle
  },
  ["2623_1_1"] = {
    toggle = "toggle_worldmap",
    text = locale.map.title
  },
  ["2629_1_1"] = {
    toggle = "toggle_bag",
    text = locale.inven.bagTitle
  },
  ["2631_1_1"] = {
    toggle = "toggle_option",
    text = locale.menu.option
  },
  ["2644_1_1"] = {
    toggle = "toggle_bag",
    text = locale.inven.bagTitle
  }
}
local GetTutorialAnchorInfos = function(key)
  local playerFrame = ADDON:GetContent(UIC_PLAYER_UNITFRAME)
  local clockBar = GetIndicators().clockBar
  local tutorialAnchorInfos = {
    ["2586"] = {
      "TOPRIGHT",
      GetNotifierWnd(),
      "TOPLEFT",
      30,
      15
    },
    ["2590"] = {
      "BOTTOM",
      actionBar_renewal[2],
      "TOPRIGHT",
      0,
      20
    },
    ["2595"] = {
      "BOTTOM",
      "UIParent",
      "BOTTOM",
      0,
      -150
    },
    ["2597"] = {
      "BOTTOMLEFT",
      main_menu_bar.laborpower_bar_set.laborPowerText,
      "TOPLEFT",
      -15,
      5
    },
    ["2598"] = {
      "BOTTOM",
      "UIParent",
      "BOTTOM",
      0,
      -150
    },
    ["2601"] = {
      "BOTTOM",
      actionBar_renewal[2],
      "TOPRIGHT",
      0,
      20
    },
    ["2602"] = {
      "TOPRIGHT",
      GetNotifierWnd(),
      "TOPLEFT",
      30,
      15
    },
    ["2603"] = {
      "BOTTOM",
      actionBar_renewal[2],
      "TOPRIGHT",
      0,
      20
    },
    ["2604"] = {
      "BOTTOM",
      actionBar_renewal[2],
      "TOPRIGHT",
      0,
      20
    },
    ["2605"] = {
      "BOTTOM",
      "UIParent",
      "BOTTOM",
      0,
      -150
    },
    ["2621"] = {
      "TOPLEFT",
      playerFrame.eventWindow,
      "TOPRIGHT",
      0,
      0
    },
    ["2622"] = {
      "BOTTOM",
      "UIParent",
      "BOTTOM",
      0,
      -150
    },
    ["2624"] = {
      "BOTTOM",
      "UIParent",
      "BOTTOM",
      0,
      -150
    },
    ["2626"] = {
      "TOPLEFT",
      chatTabWindow[1],
      "BOTTOMRIGHT",
      0,
      -50
    },
    ["2627"] = {
      "TOPRIGHT",
      clockBar,
      "BOTTOMRIGHT",
      0,
      200
    },
    ["2631"] = {
      "BOTTOM",
      actionBar_renewal[2],
      "TOPRIGHT",
      0,
      20
    },
    ["2632"] = {
      "TOPRIGHT",
      GetNotifierWnd(),
      "TOPLEFT",
      30,
      15
    },
    ["2633"] = {
      "BOTTOMLEFT",
      main_menu_bar.laborpower_bar_set.laborPowerText,
      "TOPLEFT",
      -15,
      5
    }
  }
  return tutorialAnchorInfos[key]
end
local MakeTutorialKey = function(key, page, index)
  if not (key and page) or not index then
    UIParent:DevLog(string.format("[ERROR] GetTutorialIconInfo() invalid arg key[%s], page[%s], index[%s]", tostring(key), tostring(page), tostring(index)))
    return nil
  end
  return string.format("%d_%d_%d", key, page, index)
end
function SetViewofTutorialWindow(id)
  local wnd = CreateHudCommonWindow(id, "UIParent", true)
  wnd:SetExtent(610, 132)
  wnd:SetSounds("tutorial")
  wnd:SetCloseOnEscape(true)
  wnd:EnableHidingIsRemove(true)
  local MAX_CONTENT_WIDTH = 410
  local contentFrame = wnd:CreateChildWidget("emptywidget", "contentFrame", 0, false)
  contentFrame:AddAnchor("TOP", wnd.titleBar, "BOTTOM", 0, 15)
  local lineFrame = wnd:CreateChildWidget("emptywidget", "lineFrame", 0, false)
  local line = CreateLine(lineFrame, "TYPE1")
  lineFrame:SetExtent(MAX_CONTENT_WIDTH, line:GetHeight())
  line:AddAnchor("TOPLEFT", lineFrame, 0, 0)
  line:AddAnchor("BOTTOMRIGHT", lineFrame, 0, 0)
  lineFrame:AddAnchor("TOP", contentFrame, "BOTTOM", 0, 25)
  local pageControl = W_CTRL.CreatePageControl("pageControl", wnd, {
    useFirstPageButton = false,
    useLastPageButton = false,
    usePageLabel = true,
    pageFontColorKey = "white",
    buttonStyle = {
      prevPage = "prev_page_tutorial",
      nextPage = "next_page_tutorial"
    }
  })
  pageControl:AddAnchor("TOP", lineFrame, "BOTTOM", 0, 8)
  local contentDetail = {}
  local function Init()
    pageControl:Show(false)
    lineFrame:Show(false)
  end
  local function CreateContent(pageIndex, contentIndex)
    local detail = wnd:CreateChildWidget("emptywidget", string.format("[%d_%d]", pageIndex, contentIndex), 0, false)
    detail:SetWidth(MAX_CONTENT_WIDTH)
    local textbox = detail:CreateChildWidget("textbox", "textbox", 0, false)
    textbox:AddAnchor("LEFT", detail, 0, 0)
    textbox:SetAutoResize(true)
    local button = detail:CreateChildWidget("button", "button", 0, false)
    button:AddAnchor("RIGHT", detail, 0, 0)
    button:SetStyle("text_default")
    local img = detail:CreateImageDrawable(INVALID_ICON_PATH, "background")
    img:AddAnchor("RIGHT", detail, 0, 0)
    function detail:Fill(textKey, iconInfo, texturePath, keyStr)
      button:Show(false)
      img:SetVisible(false)
      local width = MAX_CONTENT_WIDTH
      local compareTarget
      local inset = 10
      if iconInfo ~= nil and iconInfo.text ~= nil then
        textbox.style:SetAlign(ALIGN_LEFT)
        button:SetText(iconInfo.text)
        button:Show(true)
        local function OnClick()
          if iconInfo.toggle == "toggle_option" then
            ToggleOptionFrame()
          else
            X2Hotkey:ExcuteActionHandler(iconInfo.toggle)
          end
        end
        button:SetHandler("OnClick", OnClick)
        width = width - button:GetWidth() - inset
        compareTarget = button
      elseif texturePath ~= nil then
        textbox.style:SetAlign(ALIGN_LEFT)
        img:SetTexture(texturePath)
        img:SetTextureInfo(keyStr)
        img:SetVisible(true)
        width = width - img:GetWidth() - inset
        compareTarget = img
      else
        textbox.style:SetAlign(ALIGN_CENTER)
      end
      textbox:SetWidth(width)
      textbox:SetText(GetUIText(TUTORIAL_TEXT, textKey) or "")
      local height = textbox:GetHeight()
      local targetHeight = compareTarget == nil and 0 or compareTarget:GetHeight()
      if height < targetHeight then
        height = targetHeight
      end
      self:SetHeight(height)
    end
    contentDetail[pageIndex][contentIndex] = detail
  end
  local function GetContent(pageIndex, contentIndex, needCreate)
    if contentDetail[pageIndex] == nil then
      if not needCreate then
        return
      end
      contentDetail[pageIndex] = {}
    end
    if contentDetail[pageIndex][contentIndex] == nil then
      if not needCreate then
        return
      end
      CreateContent(pageIndex, contentIndex)
    end
    return contentDetail[pageIndex][contentIndex]
  end
  function wnd:FillTitle(info, page)
    if info == nil then
      self.titleBar:SetTitleText("")
      return
    end
    if info.pageInfos[page] == nil then
      self.titleBar:SetTitleText("")
      return
    end
    self.titleBar:SetTitleText(info.pageInfos[page].title)
  end
  function wnd:Fill(info)
    Init()
    if info == nil then
      return
    end
    local totalPage = #info.pageInfos
    if totalPage < 1 then
      return
    end
    local height = 0
    for pageIndex = 1, totalPage do
      local count = #info.pageInfos[pageIndex]
      for contentsIndex = 1, count do
        local contentsInfo = info.pageInfos[pageIndex][contentsIndex]
        local prevFrame
        if contentsIndex > 1 then
          prevFrame = GetContent(pageIndex, contentsIndex - 1, false)
        end
        local detailFrame = GetContent(pageIndex, contentsIndex, true)
        if prevFrame == nil then
          detailFrame:AddAnchor("TOP", contentFrame, 0, 0)
        else
          detailFrame:AddAnchor("TOP", prevFrame, "BOTTOM", 0, 0)
        end
        detailFrame:Show(pageIndex == 1)
        local keyStr = MakeTutorialKey(info.id, pageIndex, contentsIndex)
        local iconInfo = tutorialToggleIcons[keyStr]
        local texPath
        if iconInfo == nil then
          texPath = string.format("ui/tutorials/%s.dds", keyStr)
          if not X2:IsExistFileInAFS(texPath) then
            texPath = nil
          end
        end
        detailFrame:Fill(contentsInfo.explanation, iconInfo, texPath, keyStr)
      end
      local _, y = F_LAYOUT.GetExtentWidgets(GetContent(pageIndex, 1), GetContent(pageIndex, count))
      if height < y then
        height = y
      end
    end
    contentFrame:SetExtent(MAX_CONTENT_WIDTH, height)
    local target = contentFrame
    if totalPage ~= 1 then
      pageControl:Show(true)
      pageControl:SetPageByItemCount(totalPage, 1)
      pageControl:SetCurrentPage(1, false)
      lineFrame:Show(true)
      target = pageControl
    end
    local _, y = F_LAYOUT.GetExtentWidgets(self.titleBar, target)
    wnd:SetHeight(y + wnd:BottomInset())
  end
  function wnd:UpdateWindowAnchor(tutorialId)
    local keyStr = tostring(tutorialId)
    local wndAnchorInfo = GetTutorialAnchorInfos(keyStr)
    if wndAnchorInfo then
      wnd:RemoveAllAnchors()
      wnd:AddAnchor(wndAnchorInfo[1], wndAnchorInfo[2], wndAnchorInfo[3], wndAnchorInfo[4], wndAnchorInfo[5])
    else
      wnd:RemoveAllAnchors()
      wnd:AddAnchor("BOTTOM", "UIParent", 0, -80)
    end
  end
  function wnd:ChangedPage(info, nowPage)
    self:FillTitle(info, nowPage)
    for pageIndex = 1, #contentDetail do
      for contentsIndex = 1, #contentDetail[pageIndex] do
        local frame = contentDetail[pageIndex][contentsIndex]
        frame:Show(nowPage == pageIndex)
      end
    end
  end
  return wnd
end
