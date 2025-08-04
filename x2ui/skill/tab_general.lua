local GENERAL_VIEW_KIND = {
  ATTACK_SKILL,
  GENERAL_SKILL,
  JOB_SKILL
}
local CATEGORY_TEXT = {
  locale.skill.attackSkill,
  locale.skill.generalSkill,
  locale.skill.jobRaceSkill
}
local GENERAL_VIEW_COUNT = #GENERAL_VIEW_KIND
local function CreateGeneralSkillWidget(id, parent, index, yOffset)
  local width = (parent:GetWidth() - (GENERAL_VIEW_COUNT - 1) * 5) / GENERAL_VIEW_COUNT
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:Show(true)
  wnd:SetExtent(width, parent:GetHeight() - yOffset)
  DrawSkillCommonBackground(wnd, CATEGORY_TEXT[index])
  local kind = GENERAL_VIEW_KIND[index]
  local listCtrl = W_MODULE:Create("listCtrl", wnd, W_MODULE.TYPES.LISTCTRL, {
    [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
    [W_MODULE.ATTRIBUTE.DATA] = desc
  }, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.SHOW_SCROLL] = false,
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 11,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = 49,
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 170,
        [W_MODULE.ATTRIBUTE.TEXT] = "",
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl, rowIndex)
          local slot = CreateActionSlot(subItem, "skill", ISLOT_ABILITY_VIEW, kind + rowIndex)
          slot.onlyView = true
          slot:AddAnchor("LEFT", subItem, 0, 0)
          subItem.slot = slot
          local inset = slot:GetWidth() + 5
          subItem:SetInset(inset, 0, 0, 0)
          subItem.style:SetColorByKey("default")
          subItem.style:SetAlign(ALIGN_LEFT)
          F_TEXT.ApplyAutoEllipsisTooltipText(subItem, inset)
        end,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.slot:EstablishSlot(ISLOT_ABILITY_VIEW, data.index)
            subItem:SetText(data.name)
            subItem:Show(true)
          else
            subItem:Show(false)
          end
        end
      }
    }
  })
  listCtrl:AddAnchor("TOP", wnd, 0, wnd.titleBg:GetHeight() + 5)
  function wnd:Update(kindArg)
    local datas = {}
    local count = X2Ability:GetAbilitySlotCount(kindArg)
    for i = 1, count do
      local index = kindArg + i
      local visible = X2Ability:GetAbilitySlotActiveType(index)
      if visible ~= SAT_HIDE then
        local data = {
          index = index,
          name = X2Ability:GetAbilitySlotName(index)
        }
        table.insert(datas, data)
      end
    end
    listCtrl:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = datas
    })
  end
  wnd:Update(kind)
  return wnd
end
function CreateGeneralSkillWindow(id, parent)
  local wnd = parent:CreateChildWidget("emptywidget", id, 0, true)
  wnd:SetExtent(parent:GetExtent())
  wnd:AddAnchor("TOPLEFT", parent, 0, 0)
  wnd.child = {}
  local x = 0
  local yOffset = MARGIN.WINDOW_SIDE / 2
  for i = 1, GENERAL_VIEW_COUNT do
    local child = CreateGeneralSkillWidget(string.format("child[%d]", i), parent, i, yOffset)
    child:AddAnchor("TOPLEFT", wnd, x, yOffset)
    x = x + child:GetWidth() + 5
    wnd.child[i] = child
  end
  local events = {
    UPDATE_SKILL_ACTIVE_TYPE = function()
      for i = 1, GENERAL_VIEW_COUNT do
        wnd.child[i]:Update(GENERAL_VIEW_KIND[i])
      end
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(wnd, events)
  return wnd
end
