local infos = {
  [TADT_HERO] = {
    image = {
      path = TEXTURE_PATH.HERO_QUEST_IMAGE,
      key = "hero"
    },
    title = GetCommonText("hero"),
    desc = GetCommonText("hero_quest_explain")
  },
  [TADT_FAMILY] = {
    image = {
      path = TEXTURE_PATH.FAMILY_HAPPY_LIFE,
      key = "image"
    },
    title = GetCommonText("family_happy_life"),
    desc = GetCommonText("family_happy_life_content")
  },
  [TADT_TODAY] = {
    image = {
      path = TEXTURE_PATH.EVENT_CENTER_COMMON,
      key = "image"
    },
    title = GetCommonText("today_assignment"),
    desc = GetCommonText("today_assign_update")
  }
}
function CreateTodayAssignDescWnd(id, parent, type)
  local info = infos[type]
  if info == nil then
    return
  end
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  local leftBg = wnd:CreateDrawable(info.image.path, info.image.key, "background")
  leftBg:AddAnchor("TOPLEFT", wnd, 0, 0)
  local WINDOW_WIDTH = leftBg:GetWidth()
  local WINDOW_HEIGHT = leftBg:GetHeight()
  local title = wnd:CreateChildWidget("label", "title", 0, true)
  title:SetAutoResize(true)
  title:SetHeight(FONT_SIZE.XLARGE)
  title.style:SetFont(FONT_PATH.SUB, FONT_SIZE.XLARGE)
  title.style:SetColorByKey("title")
  title:SetText(info.title)
  title:AddAnchor("TOP", wnd, 0, 40)
  local desc = wnd:CreateChildWidget("textbox", "desc", 0, true)
  desc:SetAutoResize(true)
  desc:SetWidth(WINDOW_WIDTH - MARGIN.WINDOW_SIDE * 2)
  desc.style:SetColorByKey("brown")
  desc:SetText(info.desc)
  desc:AddAnchor("TOP", wnd, 0, 80)
  wnd:SetExtent(WINDOW_WIDTH, WINDOW_HEIGHT)
  return wnd
end
