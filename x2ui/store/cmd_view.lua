local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
function SetViewOfCMDWindow(id, parent)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, true)
  frame:Show(true)
  frame:AddAnchor("BOTTOM", parent, 0, -MARGIN.WINDOW_SIDE)
  local submitButton = frame:CreateChildWidget("button", "submitButton", 0, true)
  submitButton:SetText(locale.common.buy)
  submitButton:AddAnchor("RIGHT", frame, 0, 0)
  submitButton:SetStyle("text_default")
  local width = parent:GetWidth() - MARGIN.WINDOW_SIDE * 2
  local costDetail = W_MODULE:Create("costDetail", frame, W_MODULE.TYPES.COST_DETAIL, nil, {
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 2,
    [W_MODULE.ATTRIBUTE.FIXED_WIDTH] = width - submitButton:GetWidth() - 10,
    [W_MODULE.ATTRIBUTE.TITLE_WIDTH_RATIO] = 4598715651500560876,
    [W_MODULE.ATTRIBUTE.USE_ITEM_POINT] = true
  })
  costDetail:AddAnchor("BOTTOMLEFT", frame, 0, 0)
  frame:SetExtent(width, costDetail:GetHeight())
  return frame
end
