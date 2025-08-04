local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local CreateJournal = function(parent)
  local baseFrame = UIParent:CreateWidget("emptywidget", "jouralFrame", parent)
  baseFrame:SetExtent(371, 418)
  local journal = CreateNormalJournalFrame("journal", baseFrame, "questList")
  journal:SetExtent(371, 323)
  journal:SetContentsWidth()
  journal:MakeDefaultJournalButton(parent:GetId(), 11)
  journal:AddAnchor("TOPLEFT", baseFrame, 0, 50)
  baseFrame.journal = journal
  function journal:JournalProc()
    local questType = self:GetCurQuestType()
    if questType == nil then
      self.mapViewBtn:Enable(false)
      self.questDropBtn:Enable(false)
      return
    end
    self.mapViewBtn:Enable(X2Decal:CanMakeDirectionGuide(questType, false))
    if X2Quest:IsCompleted(questType) == true or X2Quest:GetActiveQuestListStatusByType(questType) == 0 then
      self.mapViewBtn:Enable(false)
      self.questDropBtn:Enable(false)
    else
      self.questDropBtn:Enable(true)
    end
  end
  return baseFrame
end
function SetViewOfMainQuestTabWindow(tabWindow)
  local bg = CreateContentBackground(tabWindow, "TYPE3", "brown")
  bg:AddAnchor("TOPLEFT", tabWindow, -sideMargin, -sideMargin)
  bg:AddAnchor("BOTTOMRIGHT", tabWindow, sideMargin, sideMargin + sideMargin)
  local scrollWnd = CreateScrollWindow(tabWindow, "scrollWnd", 0)
  scrollWnd:Show(true)
  scrollWnd:AddAnchor("TOPLEFT", tabWindow, 0, sideMargin / 2)
  scrollWnd:AddAnchor("BOTTOMRIGHT", tabWindow, 0, -sideMargin + -5)
  tabWindow.scrollWnd = scrollWnd
  local emptyWidget = UIParent:CreateWidget("emptywidget", "emptywidget", scrollWnd.content)
  emptyWidget:Show(false)
  emptyWidget:SetExtent(scrollWnd.content:GetWidth(), scrollWnd.content:GetHeight())
  emptyWidget:AddAnchor("TOPLEFT", scrollWnd.content, 0, 0)
  scrollWnd.emptyWidget = emptyWidget
  local guide = W_ICON.CreateGuideIconWidget(tabWindow)
  guide:AddAnchor("BOTTOMLEFT", tabWindow, 0, 0)
  tabWindow.guide = guide
  local tip = CreateQuestCountGuide("tip", guide)
  guide.tip = tip
  local arrow = DrawArrowMoveAnim(guide)
  arrow:AddAnchor("RIGHT", guide, "LEFT", -30, 0)
  guide.arrow = arrow
  local questCount = tabWindow:CreateChildWidget("textbox", "questCount", 0, true)
  questCount:Show(true)
  questCount:SetHeight(FONT_SIZE.MIDDLE)
  questCount:AddAnchor("LEFT", guide, "RIGHT", 3, 0)
  questCount.style:SetAlign(ALIGN_LEFT)
  questCount.style:SetColorByKey("title")
  local bg = CreateContentBackground(questCount, "TYPE6", "brown")
  bg:SetExtent(120, 32)
  bg:AddAnchor("LEFT", questCount, -8, 0)
  local journalFrame = CreateJournal(tabWindow)
  journalFrame:AddAnchor("TOPLEFT", tabWindow, "TOPRIGHT", 10, -25)
  tabWindow.journalFrame = journalFrame
  tabWindow.journal = journalFrame.journal
end
function CreateMainQuestTabWindow(tabWindow)
  SetViewOfMainQuestTabWindow(tabWindow)
end
