local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
local labelWidth = GetLayoutSetSlave().WND_WIDTH - sideMargin * 2
local halfSideMargin = sideMargin / 2
function SetViewOfSlaveInfoFrame(id, parent)
  local width = GetLayoutSetSlave().WND_WIDTH
  local leftInset = 10
  local leftInset = 10
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  local labelWidth = width - sideMargin * 2
  local window = CreateWindow(id, parent)
  window:SetWidth(width)
  window:SetTitle(GetUIText(SLAVE_TEXT, "slave_info_title"))
  local slaveInfo = W_MODULE:Create("slaveInfo", window, W_MODULE.TYPES.HEADER_TABLE_BASE, {
    width = GetLayoutSetSlave().WND_WIDTH - sideMargin * 2,
    [W_MODULE.ATTRIBUTE.LEFT_WIDTH_RATIO] = GetLayoutSetSlave().WIDTH_RATIO.TITLE,
    valueAnchor = "LEFT"
  })
  local rowInfo = {
    {
      key = "name",
      body = {
        title = {
          string = GetUIText(COMMON_TEXT, "name")
        },
        value = {string = "-"}
      }
    },
    {
      key = "kind",
      body = {
        title = {
          string = GetUIText(SLAVE_TEXT, "slave_kind")
        },
        value = {string = "-"}
      }
    },
    {
      key = "health",
      body = {
        title = {
          string = locale.attribute("health"),
          [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = "-"
        },
        value = {string = "-"}
      }
    },
    {
      key = "siegeDmgReduce",
      body = {
        title = {
          string = GetUIText(ATTRIBUTE_TEXT, "incoming_siege_damage_mul")
        },
        value = {string = "-"}
      }
    },
    {
      key = "line1",
      body = {
        [W_MODULE.ATTRIBUTE.LINE_ROW] = true
      }
    },
    {
      key = "weight",
      body = {
        title = {
          string = locale.attribute("mass")
        },
        value = {string = "-"}
      }
    },
    {
      key = "collisionDmg",
      body = {
        title = {
          string = GetUIText(COMMON_TEXT, "ship_collision_damage")
        },
        value = {string = "-"}
      }
    },
    {
      key = "collisionAmr",
      body = {
        title = {
          string = GetUIText(COMMON_TEXT, "ship_collision_armor")
        },
        value = {string = "-"}
      }
    },
    {
      key = "moveSpeed",
      body = {
        title = {
          string = GetUIText(SLAVE_TEXT, "slave_move_speed")
        },
        value = {string = "-"}
      }
    },
    {
      key = "turnSpeed",
      body = {
        title = {
          string = GetUIText(SLAVE_TEXT, "slave_turn_speed")
        },
        value = {string = "-"}
      }
    },
    {
      key = "passengers",
      body = {
        title = {
          string = GetUIText(COMMON_TEXT, "passengers")
        },
        value = {string = "-"}
      }
    },
    {
      key = "line2",
      body = {
        [W_MODULE.ATTRIBUTE.LINE_ROW] = true
      }
    },
    {
      key = "gear",
      body = {
        title = {
          string = locale.slave.titleGear
        },
        value = {string = "-"}
      }
    },
    {
      key = "brake",
      body = {
        title = {
          string = locale.slave.titleBrake
        },
        value = {string = "-"}
      }
    },
    {
      key = "tractionCtrl",
      body = {
        title = {
          string = locale.slave.titleTractionCtrl
        },
        value = {string = "-"}
      }
    }
  }
  for i = 1, #rowInfo do
    slaveInfo:AddRow(rowInfo[i].key, rowInfo[i].body)
  end
  window:RegisterStack(slaveInfo)
  window.slaveInfo = slaveInfo
  local buttonSet = W_MODULE:Create("buttonSet", window, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddButton("renameBtn", {
    skin = "write",
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    clickFunc = function()
      local DialogHandler = function(dialog)
        local info = X2SiegeWeapon:GetMountedSiegeWeaponInfo()
        dialog:SetTitle(GetUIText(COMMON_TEXT, "change_name_common"))
        local editboxKey = "editboxFrame"
        dialog:RegisterStack(W_MODULE:Create(editboxKey, dialog, W_MODULE.TYPES.EDITBOX_TITLE_BOX, {
          action = "change",
          name = info.name,
          namePolicy = NRT_SUMMONS
        }))
        dialog:RegisterModuleOkProc(editboxKey, function(inputed)
          X2SiegeWeapon:SetSiegeWeaponName(inputed)
        end)
      end
      X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
    end
  })
  buttonSet:AddButton("toggleBtn", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "equipment_info"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    clickFunc = function()
      window.equipmentWnd:Show(not window.equipmentWnd:IsVisible())
    end
  })
  window:RegisterStack(buttonSet)
  window.toggleBtn = buttonSet:GetButton("toggleBtn")
  local blockRename = X2Player:GetFeatureSet().blockRename
  buttonSet:UpdateButton("renameBtn", {
    enable = not blockRename,
    visible = not blockRename
  })
  local equipmentWnd = CreateSlaveEquipmentWnd("equipmentWnd", window)
  equipmentWnd:AddAnchor("TOPLEFT", window, "TOPRIGHT", 5, 0)
  window.equipmentWnd = equipmentWnd
  function window.equipmentWnd:ShowProc()
    X2Item:EnterSlaveEquipChangeMode()
  end
  function window.equipmentWnd:OnHide()
    X2Item:LeaveSlaveEquipChangeMode()
  end
  window.equipmentWnd:SetHandler("OnHide", equipmentWnd.OnHide)
  window:AddAnchor("CENTER", parent, 0, 0)
  window:ApplyAutoHeightByStack()
  window:Show(false)
  return window
end
