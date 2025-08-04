local GUIDE_WIDTH = F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_430)
local GUIDE_HEIGHT = 548
local CONTENT_MAX_SIZE = 13
function CreateInfomationGuideContext(widget, margin)
  local scrollWnd = CreateScrollWindow(widget, "guideContext", 0)
  if widget:GetObjectType() == "window" then
    local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
    scrollWnd:AddAnchor("TOPLEFT", widget, margin and margin[1] or sideMargin, margin and margin[2] or titleMargin)
    scrollWnd:AddAnchor("BOTTOMRIGHT", widget, margin and margin[3] or -sideMargin, margin and margin[4] or bottomMargin)
  end
  local titleLabel = {}
  local contentLabel = {}
  local subContentLabel = {}
  local lineContainer = {}
  local imageContainer = {}
  local titleCount = 0
  local contentCount = 0
  local subContentCount = 0
  local lineCount = 0
  local imageCount = 0
  scrollWnd.contentHeight = 0
  scrollWnd.imageAutoResize = false
  function widget:Clear(data)
    for i = 1, #titleLabel do
      if titleLabel[i] ~= nil then
        titleLabel[i]:Show(false)
        titleLabel[i]:RemoveAllAnchors()
      end
    end
    for i = 1, #contentLabel do
      if contentLabel[i] ~= nil then
        contentLabel[i]:Show(false)
        contentLabel[i]:RemoveAllAnchors()
      end
    end
    for i = 1, #subContentLabel do
      if subContentLabel[i] ~= nil then
        subContentLabel[i]:Show(false)
        subContentLabel[i]:RemoveAllAnchors()
      end
    end
    for i = 1, #lineContainer do
      if lineContainer[i] ~= nil then
        lineContainer[i]:Show(false)
        lineContainer[i]:RemoveAllAnchors()
      end
    end
    for i = 1, #imageContainer do
      if imageContainer[i] ~= nil then
        imageContainer[i]:Show(false)
        imageContainer[i]:RemoveAllAnchors()
        if imageContainer[i].bg ~= nil then
          imageContainer[i].bg:Show(false)
        end
      end
    end
    titleCount = 0
    contentCount = 0
    subContentCount = 0
    lineCount = 0
    imageCount = 0
    scrollWnd.contentHeight = 0
  end
  function scrollWnd:UseImageContentAutoResize(active)
    self.imageAutoResize = false
    if active == true then
      self.imageAutoResize = true
    end
  end
  local function GetApplyAutoReisize(targetWidget)
    if scrollWnd.imageAutoResize and scrollWnd.content:GetWidth() < targetWidget:GetWidth() then
      local rate = scrollWnd.content:GetWidth() / targetWidget:GetWidth()
      targetWidget:SetExtent(math.floor(targetWidget:GetWidth() * rate), math.floor(targetWidget:GetHeight() * rate))
    end
  end
  local function FillOneContent(data, prev, target, height, labelWidthGap)
    local title, mainContent, line
    if labelWidthGap == nil then
      labelWidthGap = 0
    end
    if data.line == true and contentCount > 0 then
      lineCount = lineCount + 1
      if lineContainer[lineCount] == nil then
        lineContainer[lineCount] = CreateLine(scrollWnd.content, "TYPE1")
      else
        lineContainer[lineCount]:Show(true)
      end
      lineContainer[lineCount]:AddAnchor("TOPLEFT", contentLabel[contentCount], "BOTTOMLEFT", -labelWidthGap / 2, 12)
      lineContainer[lineCount]:AddAnchor("TOPRIGHT", contentLabel[contentCount], "BOTTOMRIGHT", labelWidthGap / 2, 12)
      scrollWnd.contentHeight = scrollWnd.contentHeight + 12 + lineContainer[lineCount]:GetHeight()
      prev = lineContainer[lineCount]
      height = 12
      target = "BOTTOM"
    end
    if data.raw ~= true then
      title = data.title and GetCommonText(data.title) or nil
      mainContent = ""
      if data.content ~= nil then
        mainContent = GetCommonText(data.content)
      end
    else
      title = data.title
      mainContent = ""
      if data.content ~= nil then
        mainContent = data.content
      end
    end
    local align = ALIGN_LEFT
    if data.align then
      align = data.align
    end
    if title ~= nil then
      titleCount = titleCount + 1
      if titleLabel[titleCount] == nil then
        titleLabel[titleCount] = scrollWnd.content:CreateChildWidget("textbox", string.format("title%d", titleCount), 0, true)
      else
        titleLabel[titleCount]:Show(true)
      end
      titleLabel[titleCount]:SetHeight(FONT_SIZE.LARGE)
      titleLabel[titleCount]:SetWidth(scrollWnd.content:GetWidth() - labelWidthGap)
      titleLabel[titleCount].style:SetFontSize(FONT_SIZE.LARGE)
      titleLabel[titleCount].style:SetAlign(align)
      titleLabel[titleCount]:AddAnchor("TOP", prev, target, 0, height)
      titleLabel[titleCount].style:SetColorByKey("middle_title")
      titleLabel[titleCount]:SetText(title)
      scrollWnd.contentHeight = scrollWnd.contentHeight + titleLabel[titleCount]:GetHeight() + height
      prev = titleLabel[titleCount]
      height = 8
      target = "BOTTOM"
    end
    contentCount = contentCount + 1
    if contentLabel[contentCount] == nil then
      contentLabel[contentCount] = scrollWnd.content:CreateChildWidget("textbox", string.format("content%d", contentCount), 0, true)
    else
      contentLabel[contentCount]:Show(true)
    end
    if data.subcontent ~= nil then
      local subContent
      if data.raw ~= true then
        subContent = GetCommonText(data.subcontent)
      else
        subContent = data.subcontent
      end
      subContentCount = subContentCount + 1
      if subContentLabel[subContentCount] == nil then
        subContentLabel[subContentCount] = scrollWnd.content:CreateChildWidget("textbox", string.format("content%da", subContentCount), 0, true)
      else
        subContentLabel[subContentCount]:Show(true)
      end
      subContentLabel[subContentCount]:SetAutoResize(true)
      subContentLabel[subContentCount]:SetHeight(FONT_SIZE.MIDDLE)
      subContentLabel[subContentCount]:SetWidth(scrollWnd.content:GetWidth() - labelWidthGap)
      subContentLabel[subContentCount].style:SetFontSize(FONT_SIZE.MIDDLE)
      subContentLabel[subContentCount].style:SetAlign(align)
      subContentLabel[subContentCount]:AddAnchor("TOP", prev, target, 0, height)
      subContentLabel[subContentCount].style:SetColorByKey("default")
      subContentLabel[subContentCount]:SetText(mainContent)
      scrollWnd.contentHeight = scrollWnd.contentHeight + subContentLabel[subContentCount]:GetHeight() + 5
      contentLabel[contentCount]:AddAnchor("TOP", subContentLabel[subContentCount], "BOTTOM", 0, 5)
      mainContent = subContent
    else
      contentLabel[contentCount]:AddAnchor("TOP", prev, target, 0, height)
    end
    contentLabel[contentCount]:SetAutoResize(true)
    contentLabel[contentCount]:SetHeight(FONT_SIZE.MIDDLE)
    contentLabel[contentCount]:SetWidth(scrollWnd.content:GetWidth() - labelWidthGap)
    contentLabel[contentCount].style:SetFontSize(FONT_SIZE.MIDDLE)
    contentLabel[contentCount].style:SetAlign(align)
    contentLabel[contentCount].style:SetColorByKey("default")
    contentLabel[contentCount]:SetText(mainContent)
    scrollWnd.contentHeight = scrollWnd.contentHeight + contentLabel[contentCount]:GetHeight() + height
    height = 8
  end
  function widget:FillData(data, contentMargin, layoutGaps)
    scrollWnd:SetValue(0)
    local prev = scrollWnd.content
    local target = "TOP"
    local height = 0
    for i = 1, #data do
      if data[i].image ~= nil then
        imageCount = imageCount + 1
        if imageContainer[imageCount] == nil then
          imageContainer[imageCount] = scrollWnd.content:CreateChildWidget("emptyWidget", string.format("imgWidget%d", imageCount), 0, true)
          imageContainer[imageCount].bg = scrollWnd.content:CreateDrawable(string.format("ui/books/images/%s.dds", data[i].image), data[i].image, "overlay")
          imageContainer[imageCount].bg:AddAnchor("TOP", imageContainer[imageCount], 0, 0)
        else
          imageContainer[imageCount]:Show(true)
          imageContainer[imageCount].bg:SetTexture(string.format("ui/books/images/%s.dds", data[i].image))
          imageContainer[imageCount].bg:SetTextureInfo(data[i].image)
          imageContainer[imageCount].bg:Show(true)
        end
        GetApplyAutoReisize(imageContainer[imageCount].bg)
        if height > 0 and layoutGaps and height < layoutGaps[1] then
          height = layoutGaps[1]
        end
        imageContainer[imageCount]:AddAnchor("TOP", prev, target, 0, height)
        imageContainer[imageCount]:SetExtent(scrollWnd.content:GetWidth(), imageContainer[imageCount].bg:GetHeight())
        scrollWnd.contentHeight = scrollWnd.contentHeight + imageContainer[imageCount]:GetHeight() + height
        prev = imageContainer[imageCount]
        height = layoutGaps and layoutGaps[1] or 8
        target = "BOTTOM"
      else
        FillOneContent(data[i], prev, target, height, layoutGaps and layoutGaps[2] or nil)
        prev = contentLabel[contentCount]
        height = contentMargin and contentMargin or 23
        target = "BOTTOM"
      end
    end
    scrollWnd:ResetScroll(scrollWnd.contentHeight)
  end
  return scrollWnd
end
function CreateInfomationGuideWindow(id, parent, title, data, width, height)
  local window = CreateWindow(id, parent)
  if width == nil then
    width = GUIDE_WIDTH
  end
  if height == nil then
    height = GUIDE_HEIGHT
  end
  window:SetExtent(width, height)
  if title ~= nil then
    window:SetTitle(GetCommonText(title))
  end
  local okButton = window:CreateChildWidget("button", "okButton", 0, false)
  okButton:SetText(GetUIText(COMMON_TEXT, "ok"))
  okButton:SetStyle("text_default")
  okButton:AddAnchor("BOTTOM", window, 0, -20)
  window.okButton = okButton
  CreateInfomationGuideContext(window)
  if data ~= nil then
    window:FillData(data)
  end
  function window.okButton:OnClick()
    window:Show(false)
  end
  window.okButton:SetHandler("OnClick", window.okButton.OnClick)
  return window
end
function CreateGuideBookBaseFrame(parent, anchorMG, pageMG)
  local window = UIParent:CreateWidget("emptywidget", "guideBookWindow", parent)
  window:AddAnchor("TOPLEFT", parent, anchorMG and anchorMG[1] or 0, anchorMG and anchorMG[2] or 0)
  window:AddAnchor("BOTTOMRIGHT", parent, anchorMG and anchorMG[3] or 0, anchorMG and anchorMG[4] or 0)
  local guideWindow = CreateInfomationGuideContext(window)
  guideWindow:AddAnchor("TOPLEFT", window, 0, 0)
  guideWindow:AddAnchor("BOTTOMRIGHT", window, 0, 0)
  guideWindow:UseImageContentAutoResize(true)
  guideWindow:Show(true)
  local pageControl = W_CTRL.CreatePageControl("pageControl", window)
  pageControl:AddAnchor("TOP", guideWindow, "BOTTOM", 0, anchorMG and anchorMG[5] or 9)
  pageControl.prevPageButton:Show(true)
  pageControl.nextPageButton:Show(true)
  pageControl.pageLabel.style:SetFont(FONT_PATH.DEFAULT, FONT_SIZE.MIDDLE)
  pageControl:Show(true)
  window.guideWindow = guideWindow
  window.pageControl = pageControl
  window.ExtendSetPageFunc = nil
  window.pageMargin = {}
  table.insert(window.pageMargin, pageMG and pageMG[1] or 0)
  table.insert(window.pageMargin, pageMG and pageMG[2] or 0)
  local BookPageGuideFormatter = function(pageType)
    local pageInfo = X2Book:GetPageInfo(pageType)
    context = {}
    contentStr = ""
    for i = 1, #pageInfo.contents do
      local content = pageInfo.contents[i].text
      if content == "" then
        if contentStr ~= "" then
          table.insert(context, {content = contentStr, raw = true})
          contentStr = ""
        end
        table.insert(context, {
          image = pageInfo.contents[i].illust
        })
      else
        contentStr = string.format("%s%s", contentStr, content)
      end
    end
    if contentStr ~= "" then
      table.insert(context, {content = contentStr, raw = true})
      contentStr = ""
    end
    return context
  end
  local function SetPage(nowPage)
    window:Clear()
    window.guideWindow:Show(true)
    if window.useContent then
      if nowPage <= window.contentPageCount then
        window.guideWindow:Show(false)
      else
        window:FillData(BookPageGuideFormatter(window.bookPages[nowPage - window.contentPageCount].page), 5, window.pageMargin)
      end
    else
      window:FillData(BookPageGuideFormatter(window.bookPages[nowPage].page), 5, window.pageMargin)
    end
    if window.ExtendSetPageFunc ~= nil then
      window.ExtendSetPageFunc(window.useContent, window.contents, window.bookPages, window.contentPageCount, nowPage)
    end
  end
  local function InitBookInfo()
    window:Clear()
    window.guideWindow:Show(false)
    window.pageControl:Init()
    window.pageControl:Show(false)
  end
  function window:GetContentMaxSize()
    return CONTENT_MAX_SIZE
  end
  function window:SetExtendSetPageFunc(func)
    self.ExtendSetPageFunc = func
  end
  function window:ShowPage()
    self.pageControl:Show(true)
    SetPage(1)
  end
  function window:SetBookInfo(bookInfo)
    InitBookInfo()
    self.useContent = bookInfo.useContent
    self.contents = {}
    self.bookPages = {}
    self.contentPageCount = 0
    if self.useContent then
      self.contentPageCount = math.floor(#bookInfo.contents / CONTENT_MAX_SIZE) + 1
    end
    local startPos = self.contentPageCount + 1
    for i = 1, #bookInfo.contents do
      for j = 1, #bookInfo.contents[i].pages do
        table.insert(self.bookPages, {
          title = bookInfo.contents[i].name,
          page = bookInfo.contents[i].pages[j]
        })
      end
      if self.useContent then
        table.insert(self.contents, {
          title = string.format("%d. %s", i, bookInfo.contents[i].name),
          startPage = startPos
        })
        startPos = startPos + #bookInfo.contents[i].pages
      end
    end
    self.pageControl:SetPageByItemCount(#self.bookPages + self.contentPageCount, 1)
  end
  function pageControl:ProcOnPageChanged(pageIndex, countPerPage)
    if pageIndex == 1 then
      pageIndex = 1
    end
    SetPage(pageIndex)
  end
  return window
end
