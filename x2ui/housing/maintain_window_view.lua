local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
function SetViewOfMaintainHousingFrame(id, parent)
  local window = CreateWindow(id, parent)
  window:EnableHidingIsRemove(true)
  window:AddAnchor("CENTER", parent, 0, 0)
  window:SetExtent(F_PREFIX_SIZE:GetWindowWidth(WINDOW_WIDTH_510), 300)
  window.isMyHouse = X2House:IsMyHouse()
  function window:UpdateTitle(name)
    window:SetTitle(name)
  end
  local housingInfo = W_MODULE:Create("housingInfo", window, W_MODULE.TYPES.HEADER_TABLE_B, {
    title = GetCommonText("housing_info"),
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = GetLayoutSetMaterial().maintainWndLeftPresetWidth
  })
  housingInfo:AddRow("owner", {
    title = {
      string = X2House:IsExpeditionHouse() and GetUIText(COMMON_TEXT, "owner_expedition") or GetUIText(TOOLTIP_TEXT, "owner")
    }
  })
  housingInfo:AddRow("housingName", {
    title = {
      string = GetCommonText("housing_name")
    }
  })
  window:RegisterStack(housingInfo)
  if not X2House:IsCastle() and not X2House:IsExpeditionHouse() then
    if window.isMyHouse then
      do
        local permission = W_MODULE:Create("permission", window, W_MODULE.TYPES.BUTTON_SET, {})
        permission.dialogId = nil
        permission:AddButton("permission", {
          [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
          [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "permissionTitle"),
          enable = true,
          clickFunc = function()
            if permission.dialogId ~= nil then
              return
            end
            local function DialogHandler(wnd, infoTable)
              wnd:RemoveAllAnchors()
              wnd:AddAnchor("TOPLEFT", window, "TOPRIGHT", 0, 0)
              wnd:SetTitle(GetCommonText("housing_permission_setting"))
              local radioTitleBox = W_MODULE:Create("radioTitleBox", wnd, W_MODULE.TYPES.RADIO_GROUP_TITLE_BOX, {
                titleInfo = {
                  title = GetUIText(HOUSING_TEXT, "permissionTitle")
                }
              }, {
                [W_MODULE.ATTRIBUTE.RADIO_GROUP_TYPE] = "grid",
                [W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA] = locale.housing.permissions
              })
              wnd:RegisterStack(radioTitleBox)
              local housePermission, alwaysPublic = X2House:GetHousePermission()
              if housePermission == nil then
                housePermission = HOUSE_ALLOW_OWNER
              end
              if alwaysPublic then
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_ENABLE, false)
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_ENABLE_INDEX, {index = 6, enable = true})
                function radioTitleBox:Satisfy()
                  return false
                end
              elseif X2House:IsCastle() then
                local radioTexts = locale.housing.permissions
                radioTexts[3].text = X2Locale:LocalizeUiText(CHARACTER_SUBTITLE_TEXT, "faction")
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA, radioTexts)
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_ENABLE, false)
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_ENABLE_INDEX, {index = 3, enable = true})
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_SHOW_INDEX, {index = 2, show = false})
                function radioTitleBox:Satisfy()
                  return false
                end
              else
                local radioTexts = locale.housing.permissions
                radioTexts[3].text = X2Locale:LocalizeUiText(COMMUNITY_TEXT, "expedition")
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_DATA, radioTexts)
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_GROUP_ENABLE, true)
                radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.RADIO_ENABLE_INDEX, {index = 2, show = true})
                function radioTitleBox:Satisfy()
                  return true
                end
              end
              radioTitleBox:SetDataPartially(W_MODULE.ATTRIBUTE.SELECT_INDEX, radioTitleBox:GetIndexByValue(housePermission))
              if alwaysPublic then
                wnd:RegisterStack(W_MODULE:Create("publicTip", wnd, W_MODULE.TYPES.TEXTBOX, {
                  type = "warning",
                  [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "always_public_tip")
                }))
              end
              function wnd:OnHide()
                permission.dialogId = nil
              end
              wnd:SetHandler("OnHide", wnd.OnHide)
              wnd:SetWindowModal(false)
              function wnd:OkProc()
                if X2House:IsMyHouse() and not alwaysPublic then
                  local permissionData = radioTitleBox:GetCheckedData()
                  X2House:SetHousePermission(permissionData)
                end
              end
            end
            permission.dialogId = X2DialogManager:RequestDialog(DialogHandler, window:GetId())
          end
        })
        window:RegisterStack(permission)
      end
    else
      housingInfo:AddRow("permission", {
        title = {
          string = GetUIText(HOUSING_TEXT, "permission")
        }
      })
    end
  end
  local taxInfo
  if not X2House:IsCastle() or window.isMyHouse then
    taxInfo = W_MODULE:Create("taxInfoModule", window, W_MODULE.TYPES.HEADER_TABLE_C, {
      title = GetCommonText("tax_info")
    })
    taxInfo:AddRow("faction", {
      title = {
        string = GetUIText(HOUSING_TEXT, "faction")
      }
    })
    window:RegisterStack(taxInfo)
  end
  if not X2House:IsCastle() then
    taxInfo:AddRow("taxRate", {
      title = {
        string = GetUIText(HOUSING_TEXT, "tax_rate")
      }
    })
    taxInfo:AddRow("hostileNation", {
      title = {
        string = GetCommonText("housing_tax_hostile_nation")
      }
    })
    taxInfo:AddRow("monopolyTaxRate", {
      title = {
        string = GetCommonText("monopoly_tax_rate")
      }
    })
    taxInfo:AddRow("lineRow", {
      [W_MODULE.ATTRIBUTE.LINE_ROW] = true
    })
  end
  if window.isMyHouse and not X2House:IsCastle() then
    taxInfo:AddRow("paymentTax", {
      title = {
        string = GetUIText(HOUSING_TEXT, "payment_tax")
      }
    })
    taxInfo:AddRow("checkPayment", {
      title = {
        string = GetUIText(HOUSING_TEXT, "check_payment")
      }
    })
  end
  if not X2House:IsCastle() then
    taxInfo:AddRow("dueDate", {
      title = {
        string = GetUIText(HOUSING_TEXT, "due_date")
      }
    })
  end
  local featureSet = X2Player:GetFeatureSet()
  if not X2House:IsCastle() and window.isMyHouse and featureSet.houseTaxPrepay then
    local prepay = W_MODULE:Create("prepay", window, W_MODULE.TYPES.BUTTON_SET, {})
    prepay:AddButton("prepay", {
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
      [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("prepay"),
      enable = true,
      tooltip = GetUIText(COMMON_TEXT, "unable_prepay_for_housing_unpaid_or_overdue"),
      clickFunc = function()
        local featureSet = X2Player:GetFeatureSet()
        if not featureSet.houseTaxPrepay then
          return
        end
        local sellInfos = X2House:GetHouseSaleInfo()
        if sellInfos.onSale then
          return false
        end
        if window.taxInfo.taxString == nil then
          return
        end
        local function DialogHandler(wnd, infoTable)
          wnd:SetTitle(X2Locale:LocalizeUiText(COMMON_TEXT, "prepay"))
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = X2Locale:LocalizeUiText(COMMON_TEXT, "prepay_dialog_content")
          }
          wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
          local requireItemInfo, requireCnt = X2House:GetPrepayRequireItemInfo()
          local requireHaveCnt = X2Bag:GetCountInBag(requireItemInfo.itemType)
          if window.taxInfo.taxType == HOUSING_TAX_SEAL then
            local taxItemInfo = X2House:GetTaxItem()
            local cntTable = {
              X2House:CountTaxItemInBag(),
              X2House:CountTaxItemForTax(window.taxInfo.taxString, window.taxInfo.taxType)
            }
            local itemData = {itemInfo = taxItemInfo, stack = cntTable}
            wnd:RegisterStack(W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, itemData))
          else
            local costData = {
              [W_MODULE.ATTRIBUTE.TYPE] = "cost",
              [W_MODULE.ATTRIBUTE.CURRENCY] = CURRENCY_CONTRIBUTION_POINT,
              [W_MODULE.ATTRIBUTE.VALUE] = X2House:CountTaxItemForTax(window.taxInfo.taxString, window.taxInfo.taxType)
            }
            wnd:RegisterStack(W_MODULE:Create("cost", wnd, W_MODULE.TYPES.VALUE_BOX_DIALOG, costData))
          end
          local prepayTimeStr = locale.time.GetDateToDateFormat(window.taxInfo.prepayTime)
          local textData = {
            type = "period",
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "prepay_time", prepayTimeStr)
          }
          wnd:RegisterStack(W_MODULE:Create("period", wnd, W_MODULE.TYPES.TEXTBOX, textData))
          function wnd:OkProc()
            X2House:PrepayHouseTax()
          end
        end
        X2DialogManager:RequestDialog(DialogHandler, window:GetId())
      end
    })
    window:RegisterStack(prepay)
  end
  if not X2House:IsCastle() then
    do
      local buildedFunitureInfo = W_MODULE:Create("buildedFunitureInfo", window, W_MODULE.TYPES.HEADER_TABLE_C, {
        title = GetCommonText("builded_furniture_info")
      })
      buildedFunitureInfo:AddRow("buildedFunitures", {
        title = {
          string = GetCommonText("builded_furnitures")
        }
      })
      buildedFunitureInfo:AddRow("limitedFunitures", {
        title = {
          string = GetCommonText("limited_furnitures")
        }
      })
      window:RegisterStack(buildedFunitureInfo)
      local decoGroupInfo = X2House:GetDecoActabilityLimitGroup()
      if decoGroupInfo ~= nil or window.isMyHouse then
        do
          local furniture = W_MODULE:Create("furniture", window, W_MODULE.TYPES.BUTTON_SET)
          window:RegisterStack(furniture)
          furniture.dialogId = nil
          if window.isMyHouse then
            furniture:AddButton("furnitureLock", {
              [W_MODULE.ATTRIBUTE.BUTTON_SET_TYPE] = W_MODULE.BUTTON_SET_TYPE.CHECKBOX,
              [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "furniture_lock"),
              tooltip = GetUIText(HOUSING_TEXT, "furniture_lock_tip")
            })
          end
          if decoGroupInfo ~= nil then
            furniture:AddButton("furnitureRecoverInfo", {
              [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
              [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("furniture_recover_info"),
              enable = true,
              clickFunc = function()
                if furniture.dialogId ~= nil then
                  return
                end
                local function DialogHandler(wnd, infoTable)
                  wnd:RemoveAllAnchors()
                  wnd:AddAnchor("BOTTOMLEFT", window, "BOTTOMRIGHT", 0, 0)
                  wnd:SetTitle(GetCommonText("furniture_recover_info"))
                  local recoverables = W_MODULE:Create("recoverables", wnd, W_MODULE.TYPES.HEADER_TABLE_C, {
                    title = GetCommonText("furniture_recoverables")
                  })
                  wnd:RegisterStack(recoverables)
                  local str = ""
                  local info = X2House:GetDecoActabilityLimitGroup()
                  if info == nil then
                    return
                  end
                  local titleTable = {
                    locale.attribute("actability_archemy"),
                    locale.attribute("actability_architecture"),
                    locale.attribute("actability_cook"),
                    locale.attribute("actability_handicraft"),
                    locale.attribute("actability_livestock"),
                    locale.attribute("actability_farm"),
                    locale.attribute("actability_fish"),
                    locale.attribute("actability_lumber"),
                    locale.attribute("actability_collection"),
                    locale.attribute("actability_machinery"),
                    locale.attribute("actability_metal"),
                    locale.attribute("actability_print"),
                    locale.attribute("actability_mine"),
                    locale.attribute("actability_stonemason"),
                    locale.attribute("actability_sewing"),
                    locale.attribute("actability_skin"),
                    locale.attribute("actability_weapon"),
                    locale.attribute("actability_carpentry"),
                    locale.attribute("actability_theft"),
                    locale.attribute("actability_business")
                  }
                  local tipText = ""
                  for i = 1, X2House:GetActabilityDecoCount() do
                    local titleInfo = X2House:GetDecoActabilityPoint(i)
                    local info, info2 = X2House:GetDecoActabilityByType(i)
                    if tipText == "" then
                      tipText = string.format("%s |,%d;(+|,%d;)", titleTable[info.type], info.totalPoint, info.totalDecoPoint)
                    else
                      tipText = F_TEXT.SetEnterString(tipText, string.format("%s |,%d;(+|,%d;)", titleTable[info.type], info.totalPoint, info.totalDecoPoint), 1)
                    end
                    for j = 1, #info2 do
                      tipText = F_TEXT.SetEnterString(tipText, string.format("- %s +|,%d;", info2[j].name, info2[j].decoPoint), 1)
                    end
                  end
                  tipText = F_TEXT.SetEnterString(tipText, GetUIText(HOUSING_TEXT, "furniture_warning"), 2)
                  for i = 1, #info do
                    local data = {
                      title = {
                        string = info[i].name
                      },
                      value = {
                        string = F_TEXT.SetSlashFormat(info[i].arrangeCount, info[i].maxCount)
                      }
                    }
                    if i == 1 then
                      data.title[W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = tipText
                    end
                    recoverables:AddRow(tostring(i), data)
                  end
                  function wnd:OnHide()
                    furniture.dialogId = nil
                  end
                  wnd:SetHandler("OnHide", wnd.OnHide)
                  wnd:SetWindowModal(false)
                end
                furniture.dialogId = X2DialogManager:RequestDialog(DialogHandler, window:GetId(), {buttonType = DBT_OK})
              end
            })
          end
        end
      end
      local saleHeaderTable = W_MODULE:Create("saleHeaderTable", window, W_MODULE.TYPES.HEADER_TABLE_B, {
        title = GetUIText(COMMON_TEXT, "housing_sale_info"),
        [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = "small"
      })
      saleHeaderTable:AddRow("target", {
        title = {
          string = GetUIText(CHAT_FILTERING, "chat_combat_group2_target")
        }
      })
      saleHeaderTable:AddRow("cost", {
        title = {
          string = GetUIText(COMMON_TEXT, "amount_of_money")
        },
        value = {
          [W_MODULE.ATTRIBUTE.CREATE_ROW_FUNC] = function(valueWidgetName, valueMaxWidth, rowFrame)
            local value = W_MODULE:Create(valueWidgetName, rowFrame, W_MODULE.TYPES.VALUE_BOX, {
              [W_MODULE.ATTRIBUTE.TYPE] = "cost",
              [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.houseSale,
              [W_MODULE.ATTRIBUTE.VALUE] = 0
            }, {
              [W_MODULE.ATTRIBUTE.SHOW_TITLE] = false,
              [W_MODULE.ATTRIBUTE.SHOW_BG] = false,
              [W_MODULE.ATTRIBUTE.ALIGN] = ALIGN_LEFT
            })
            value:SetExtent(valueMaxWidth, rowFrame:GetHeight())
            function saleHeaderTable:Satisfy()
              if window.isMyHouse then
                return true
              else
                return value:Satisfy()
              end
            end
            return value
          end
        }
      })
      window:RegisterStack(saleHeaderTable)
      saleHeaderTable:Activate(false)
    end
  end
  if window.isMyHouse then
    local functionButtons = W_MODULE:Create("functionButtons", window, W_MODULE.TYPES.BUTTON_SET)
    window:RegisterStack(functionButtons)
    if featureSet.rebuildHouse then
      functionButtons:AddButton("rebuilding", {
        enable = false,
        [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("rebuild_housing"),
        tooltip = function(self)
          local packInfo = X2House:GetHousingRebuildingPackInfo()
          local str = GetUIText(COMMON_TEXT, "rebuilding_tip")
          if not self:IsEnabled() then
            if packInfo == nil then
              str = GetUIText(COMMON_TEXT, "impossible_to_rebuild_housing")
            else
              str = GetUIText(COMMON_TEXT, "disable_rebuilding_tip")
            end
          end
          SetTooltip(str, self)
        end,
        clickFunc = function()
          if housing.rebuilingWnd == nil then
            housing.rebuilingWnd = CreateRebuildHousingWnd("housing.rebuilingWnd", "UIParent")
            housing.rebuilingWnd:Show(true)
            window:Show(false)
            X2House:RequestHousingRebuildingTaxInfo()
            local OnHide = function()
              if housing.rebuilingWnd.HideProc ~= nil then
                housing.rebuilingWnd:HideProc()
              end
              housing.rebuilingWnd = nil
            end
            housing.rebuilingWnd:SetHandler("OnHide", OnHide)
          else
            housing.rebuilingWnd:Show(false)
          end
        end
      })
    end
    functionButtons:AddButton("changeName", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "change_name_common"),
      enable = true,
      clickFunc = function()
        ShowDialogChangeNameHousing(window)
      end
    })
    functionButtons:AddButton("demolish", {
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
      skin = "housing_remove",
      enable = X2House:IsCastle() and X2House:IsMyHouse(),
      tooltip = function(self)
        if self:IsEnabled() then
          SetTooltip(GetUIText(HOUSING_TEXT, "destroy"), self)
          return
        end
        if X2House:IsCastle() then
          SetTooltip(GetUIText(ERROR_MSG, "NO_PERM"), self)
        else
          SetTooltip(GetUIText(HOUSING_TEXT, "undemolishable_house_overdue"), self)
        end
      end,
      clickFunc = function(self)
        local function DialogHandler(wnd)
          wnd:SetTitle(locale.housing.demolish.title)
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "demolish_description")
          }
          wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
          wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
            titleInfo = {type = "caution"},
            [W_MODULE.ATTRIBUTE.TEXT] = X2House:IsExpeditionHouse() and X2Locale:LocalizeUiText(HOUSING_TEXT, "demolish_caution_description_expedition") or X2Locale:LocalizeUiText(HOUSING_TEXT, "demolish_caution_description")
          }))
          function wnd:OkProc()
            window:Show(false)
            X2House:Demolish(false, 0)
          end
        end
        X2DialogManager:RequestDialog(DialogHandler, window:GetId())
      end
    })
    functionButtons:AddButton("sale", {
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
      skin = "housing_sale",
      enable = true,
      tooltip = function(self)
        local sellInfos = X2House:GetHouseSaleInfo()
        local registeredSell = sellInfos ~= nil and sellInfos.onSale
        if self:IsEnabled() then
          local tip = GetUIText(HOUSING_TEXT, "sell_register")
          if registeredSell then
            tip = GetUIText(HOUSING_TEXT, "sell_cancel")
          end
          SetTooltip(tip, self)
          return
        end
        if not sellInfos.canSell then
          SetTooltip(GetUIText(HOUSING_TEXT, "unsaleable_house"), self)
        else
          SetTooltip(GetUIText(HOUSING_TEXT, "unsaleable_house_overdue"), self)
        end
      end,
      clickFunc = function(self)
        local sellInfos = X2House:GetHouseSaleInfo()
        local registeredSell = sellInfos ~= nil and sellInfos.onSale
        if registeredSell then
          ShowCancelHousingSaleRegistrationDialog(window, sellInfos)
        elseif X2Player:IsAccountRestrictState() == false then
          ShowRegisterHousingSaleDialog(window, sellInfos)
        end
      end
    })
    if featureSet.packageDemolish then
      functionButtons:AddButton("packageDemolish", {
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        skin = "housing_demolish",
        enable = true,
        tooltip = function(self)
          if self:IsEnabled() then
            SetTooltip(GetUIText(HOUSING_TEXT, "package_demolish"), self)
            return
          end
          if X2House:CanPackageDemolish() then
            SetTooltip(GetUIText(HOUSING_TEXT, "undemolishable_house_overdue"), self)
          else
            SetTooltip(GetUIText(HOUSING_TEXT, "not_support_package_demolish"), self)
          end
        end,
        clickFunc = function(self)
          local info, count, discount, total = X2House:GetDemolishSealCount()
          local invenCount = X2Bag:GetCountInBag(info.itemType)
          if info == nil then
            return
          end
          local function DialogHandler(wnd)
            wnd:SetTitle(locale.housing.demolish.title)
            local textData = {
              [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "package_demolish_description")
            }
            wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
            local itemIcon = W_MODULE:Create("itemIcon", wnd, W_MODULE.TYPES.ICON_VERTICAL, {
              itemInfo = info,
              stack = {invenCount, total}
            })
            wnd:RegisterStack(itemIcon)
            local discountModule = W_MODULE:Create("discount", wnd, W_MODULE.TYPES.HEADER_TABLE_C, {
              title = GetUIText(COMMON_TEXT, "discount_info")
            })
            wnd:RegisterStack(discountModule)
            discountModule:AddRow("number", {
              title = {
                string = GetCommonText("the_number_of")
              },
              value = {
                string = tostring(count)
              }
            })
            discountModule:AddRow("sale", {
              title = {
                string = GetCommonText("discount_rate")
              },
              value = {
                string = string.format("%d%%", discount)
              }
            })
            discountModule:AddRow("lineRow", {
              [W_MODULE.ATTRIBUTE.LINE_ROW] = true
            })
            discountModule:AddRow("total", {
              title = {
                string = GetCommonText("total_number_of")
              },
              value = {
                string = tostring(total)
              }
            })
            wnd:RegisterStack(W_MODULE:Create("titleBox", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
              titleInfo = {type = "caution"},
              [W_MODULE.ATTRIBUTE.TEXT] = X2House:IsExpeditionHouse() and X2Locale:LocalizeUiText(HOUSING_TEXT, "demolish_caution_description_expedition") or X2Locale:LocalizeUiText(HOUSING_TEXT, "demolish_caution_description")
            }))
            discountModule:Activate(discount ~= 0)
            wnd:ApplyOkButtonEnablement()
            wnd.count = total
            function wnd:OkProc()
              window:Show(false)
              X2House:Demolish(true, wnd.count)
            end
            X2Player:SetGameSchedule(true)
            function OnHide()
              X2Player:SetGameSchedule(false)
            end
            wnd:SetHandler("OnHide", OnHide)
            function wnd:OnEvent(event)
              local info, count, discount, total = X2House:GetDemolishSealCount()
              local invenCount = X2Bag:GetCountInBag(info.itemType)
              if info == nil then
                return
              end
              itemIcon:SetData({
                itemInfo = info,
                stack = {invenCount, total}
              })
              discountModule:UpdateRow("number", {
                value = {
                  string = tostring(count)
                }
              })
              discountModule:UpdateRow("sale", {
                value = {
                  string = string.format("%d%%", discount)
                }
              })
              discountModule:UpdateRow("total", {
                value = {
                  string = tostring(total)
                }
              })
              discountModule:Activate(discount ~= 0)
              wnd:ApplyAutoHeightByStack()
              wnd:ApplyOkButtonEnablement()
              wnd.count = total
            end
            wnd:SetHandler("OnEvent", wnd.OnEvent)
            wnd:RegisterEvent("GAME_SCHEDULE")
          end
          X2DialogManager:RequestDialog(DialogHandler, window:GetId())
        end
      })
    end
    functionButtons:AddButton("rotate", {
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
      skin = "housing_rotation",
      enable = true,
      tooltip = function(self)
        local info, count, total = X2House:GetRequireItemInfoForRotate()
        local itemname, itemcount
        if info ~= nil then
          itemname = string.format("%s[%s]%s", F_COLOR.GetColor("soft_yellow", true), info.name, F_COLOR.GetColor("soft_brown", true))
          if total <= count then
            itemcount = F_TEXT.SetSlashFormat(count, total)
          else
            itemcount = string.format("%s(%s)%s", F_COLOR.GetColor("rose_pink", true), F_TEXT.SetSlashFormat(count, total), F_COLOR.GetColor("soft_brown", true))
          end
        end
        if itemname ~= nil then
          if self:IsEnabled() then
            SetTooltip(string.format("%s", GetUIText(HOUSING_TEXT, "housing_can_ratete_tooltip", itemname)), self)
          else
            SetTooltip(string.format("%s", GetUIText(HOUSING_TEXT, "housing_cannot_ratete_tooltip", itemname, tostring(total), itemcount)), self)
          end
        else
          SetTooltip(GetUIText(HOUSING_TEXT, "housing_cannot_rotete_tooltip2"), self)
        end
      end,
      clickFunc = function(self)
        X2House:PreviewRotateHouse()
        if window ~= nil and window:IsVisible() then
          window:Show(false)
        end
      end
    })
    if not X2House:IsCastle() and featureSet.housingUcc then
      functionButtons:AddButton("ucc", {
        [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
        skin = "housing_ucc",
        enable = true,
        tooltip = function(self)
          if self:IsEnabled() then
            SetTooltip(GetUIText(HOUSING_TEXT, "housing_ucc_tooltip"), self)
          else
            local infos = X2House:GetHousingUccInfo()
            if #infos > 0 then
              SetTooltip(GetUIText(HOUSING_TEXT, "housing_ucc_delayed_tax_tooltip"), self)
            else
              SetTooltip(GetUIText(HOUSING_TEXT, "housing_ucc_disable_tooltip"), self)
            end
          end
        end,
        clickFunc = function(self)
          if housing.uccRegisterWindow == nil then
            housing.uccRegisterWindow = CreateUccRegisterWindow("housing.uccRegisterWindow", "UIParent")
            housing.uccRegisterWindow:Show(true)
            if window ~= nil and window:IsVisible() then
              window:Show(false)
            end
            local OnHide = function()
              housing.uccRegisterWindow:HideProc()
              housing.uccRegisterWindow = nil
            end
            housing.uccRegisterWindow:SetHandler("OnHide", OnHide)
          else
            housing.uccRegisterWindow:Show(not housing.uccRegisterWindow:IsVisible())
          end
        end
      })
    end
  else
    local buyButtons = W_MODULE:Create("buyButtons", window, W_MODULE.TYPES.BUTTON_SET)
    window:RegisterStack(buyButtons)
    buyButtons:AddButton("buy", {
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "buy"),
      clickFunc = function(self)
        if X2Player:IsAccountRestrictState() then
          return
        end
        local DialogHandler = function(wnd, infoTable)
          wnd:UseExpandWidth()
          local houseType = X2House:GetHouseType()
          local houseTypeName = X2House:GetHousingModelName(houseType) or ""
          wnd:SetTitle(X2Locale:LocalizeUiText(HOUSING_TEXT, "buy_house"))
          local housingInfo = W_MODULE:Create("housingInfo", wnd, W_MODULE.TYPES.HEADER_TABLE_B, {
            title = GetUIText(COMMON_TEXT, "housing_info"),
            [W_MODULE.ATTRIBUTE.LEFT_WIDTH_PRESET] = GetLayoutSetMaterial().buyHouseWndLeftPresetWidth
          })
          housingInfo:AddRow("onwer", {
            title = {
              string = GetUIText(TOOLTIP_TEXT, "owner")
            },
            value = {
              string = X2House:GetHouseOwnerName()
            }
          })
          housingInfo:AddRow("housingName", {
            title = {
              string = GetCommonText("housing_name")
            },
            value = {string = houseTypeName}
          })
          wnd:RegisterStack(housingInfo)
          local buyWarning = W_MODULE:Create("buyWarning", wnd, W_MODULE.TYPES.SCROLL_TITLE_BOX, {
            titleInfo = {
              title = GetUIText(COMMON_TEXT, "caution")
            },
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(HOUSING_TEXT, "buy_house_content")
          })
          wnd:RegisterStack(buyWarning)
          local sellInfos = X2House:GetHouseSaleInfo()
          local buyCost = W_MODULE:Create("buyCost", wnd, W_MODULE.TYPES.VALUE_BOX, {
            [W_MODULE.ATTRIBUTE.TYPE] = "cost",
            [W_MODULE.ATTRIBUTE.CURRENCY] = F_MONEY.currency.houseSale,
            [W_MODULE.ATTRIBUTE.VALUE] = sellInfos.price
          })
          wnd:RegisterStack(buyCost)
          function wnd:OkProc()
            X2House:BuyHouse()
          end
        end
        X2DialogManager:RequestDialog(DialogHandler, window:GetId())
      end
    })
    buyButtons:AddButton("ok", {
      [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
      [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "ok"),
      clickFunc = function(self)
        if window:IsVisible() then
          window:Show(false)
        end
      end
    })
  end
  window:ApplyAutoHeightByStack()
  return window
end
