local firstColumnWidth = 95
local path = "ui/eventcenter/archepass.dds"
function CreateArchePassRewardList(id, parent, hasBg)
  local LayoutItemIcon = function(subItem, row, listCtrl)
    local rewardItemButton = CreateIconButton("rewardItemButton", subItem)
    rewardItemButton:AddAnchor("CENTER", subItem, 0, 0)
    subItem.rewardItemButton = rewardItemButton
  end
  local frame = parent:CreateChildWidget("emptywidget", id, 0, false)
  local listCtrl = W_MODULE:Create("scrollListCtrl", frame, W_MODULE.TYPES.LISTCTRL, nil, {
    [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
    [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = hasBg and "type_1" or nil,
    [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "small",
    [W_MODULE.ATTRIBUTE.ROW_COUNT] = 5,
    [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
    [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "icon_middle",
    [W_MODULE.ATTRIBUTE.ROW_INSET_TYPE] = "icon_small",
    [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = firstColumnWidth,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("arche_pass_tier_info"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem:SetText(tostring(data.tier))
          else
            subItem:SetText("")
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 145,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("arche_pass_normal_reward"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = LayoutItemIcon,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.rewardItemButton:SetInfo(data.rewardItemInfo)
            subItem.rewardItemButton:SetStack(data.rewardItemCount)
            subItem.rewardItemButton:Show(true)
          else
            subItem.rewardItemButton:Show(false)
          end
        end
      },
      {
        [W_MODULE.ATTRIBUTE.WIDTH] = 145,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("arche_pass_premium_reward"),
        [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
        [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = LayoutItemIcon,
        [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
          if data then
            subItem.rewardItemButton:SetInfo(data.premiumRewardItemInfo)
            subItem.rewardItemButton:SetStack(data.premiumRewardItemCount)
            subItem.rewardItemButton:Show(true)
          else
            subItem.rewardItemButton:Show(false)
          end
        end
      }
    }
  })
  local premiumListEffectBg = listCtrl:CreateDrawable(path, "bg_effect", "background")
  premiumListEffectBg:SetVisible(false)
  premiumListEffectBg:AddAnchor("TOPLEFT", listCtrl:GetColumn(3), "BOTTOMLEFT", 2, 5)
  premiumListEffectBg:AddAnchor("TOPRIGHT", listCtrl:GetColumn(3), "BOTTOMRIGHT", 0, 0)
  function listCtrl:SetInfo(data)
    premiumListEffectBg:SetVisible(data ~= nil)
    self:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = data
    })
  end
  return listCtrl
end
function CreateArchePassLastReward(id, parent, width, height)
  local frame = parent:CreateChildWidget("emptywidget", id, 0, false)
  frame:SetExtent(width, height)
  local bg = frame:CreateDrawable(TEXTURE_PATH.DEFAULT, "common_bg", "background")
  bg:SetTextureColor("orange")
  bg:AddAnchor("TOPLEFT", frame, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", frame, 0, 0)
  local lastPremiumRewardBg = frame:CreateDrawable(path, "bg_effect_final", "background")
  local lastRewardLabel = frame:CreateChildWidget("label", "lastRewardLabel", 0, true)
  lastRewardLabel:AddAnchor("LEFT", frame, 10, 0)
  lastRewardLabel:SetExtent(firstColumnWidth, FONT_SIZE.MIDDLE)
  lastRewardLabel.style:SetColorByKey("default")
  lastRewardLabel:SetText(GetUIText(COMMON_TEXT, "arche_pass_last_reward"))
  lastRewardLabel.style:SetEllipsis(true)
  local lastRewardButton = CreateIconButton("lastRewardButton", frame)
  lastRewardButton:AddAnchor("LEFT", lastRewardLabel, "RIGHT", 52, 0)
  local lastPremiumRewardButton = CreateIconButton("lastPremiumRewardButton", frame)
  lastPremiumRewardButton:AddAnchor("LEFT", lastRewardButton, "RIGHT", 103, 0)
  lastPremiumRewardBg:AddAnchor("CENTER", lastPremiumRewardButton, 0, 0)
  function frame:SetInfo(data)
    if data == nil then
      lastRewardButton:Show(false)
      lastPremiumRewardButton:Show(false)
      lastPremiumRewardBg:SetVisible(false)
    else
      lastRewardButton:SetInfo(data.rewardItemInfo)
      lastRewardButton:SetStack(data.rewardItemCount)
      lastRewardButton:Show(true)
      lastPremiumRewardButton:SetInfo(data.premiumRewardItemInfo)
      lastPremiumRewardButton:SetStack(data.premiumRewardItemCount)
      lastPremiumRewardButton:Show(true)
      lastPremiumRewardBg:SetVisible(true)
    end
  end
  return frame
end
