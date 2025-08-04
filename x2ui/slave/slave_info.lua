function CreateSlaveInfoFrame(id, parent)
  local w = SetViewOfSlaveInfoFrame(id, parent)
  w.unitId = nil
  function w:UpdateSlaveDefaultInfo()
    w.slaveInfo:ShowRowAll()
    local hideRow = {}
    local info = X2SiegeWeapon:GetMountedSiegeWeaponInfo()
    local isShip = false
    if info ~= nil then
      w.slaveInfo:UpdateRow("name", {
        value = {
          string = info.name
        }
      })
      w.slaveInfo:UpdateRow("kind", {
        value = {
          string = locale.map.slaveKind(info.kind)
        }
      })
      w.slaveInfo:UpdateRow("health", {
        value = {
          string = F_TEXT.SetSlashFormat(math.min(info.health, info.maxHealth), info.maxHealth)
        }
      })
      isShip = info.isShip
      w.unitId = info.unitId
    end
    local vehicleInfo = X2SiegeWeapon:GetVehicleInfo()
    w.customizingType = X2SiegeWeapon:GetSlaveCustomizingType()
    if vehicleInfo ~= nil then
      hideRow = {
        "siegeDmgReduce",
        "weight",
        "collisionDmg",
        "collisionAmr",
        "turnSpeed",
        "passengers"
      }
      w.slaveInfo:UpdateRow("health", {
        title = {
          [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = ""
        }
      })
    elseif isShip then
      hideRow = {
        "line2",
        "gear",
        "brake",
        "tractionCtrl"
      }
      w.slaveInfo:UpdateRow("health", {
        title = {
          [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = GetUIText(COMMON_TEXT, "ship_collision_tooltip")
        }
      })
    else
      hideRow = {
        "siegeDmgReduce",
        "weight",
        "collisionDmg",
        "collisionAmr",
        "passengers",
        "line2",
        "gear",
        "brake",
        "tractionCtrl"
      }
      w.slaveInfo:UpdateRow("health", {
        title = {
          [W_MODULE.ATTRIBUTE.GUIDE_TOOLTIP] = ""
        }
      })
    end
    for i = 1, #hideRow do
      w.slaveInfo:ShowRow(hideRow[i], false)
    end
    if w.customizingType ~= nil then
      w.equipmentWnd:InitEquipment(w.customizingType)
      w.toggleBtn:Show(true)
    else
      w.toggleBtn:Show(false)
    end
    w:ApplyAutoHeightByStack()
  end
  function w:OnHide()
    w.unitId = nil
    w.equipmentWnd:Show(false)
  end
  w:SetHandler("OnHide", w.OnHide)
  function w:UpdateInfo()
    local info
    local moveSpeed = X2SiegeWeapon:GetSiegeWeaponSpeed()
    local turnSpeed = X2SiegeWeapon:GetSiegeWeaponTurnSpeed()
    moveSpeed = math.abs(math.floor(moveSpeed * 10 + 4602678819172646912) / 10)
    turnSpeed = math.abs(math.floor(turnSpeed * 10 + 4602678819172646912) / 10)
    w.slaveInfo:UpdateRow("moveSpeed", {
      value = {
        string = string.format("%s %s", tostring(moveSpeed), locale.util.speed_unit)
      }
    })
    w.slaveInfo:UpdateRow("turnSpeed", {
      value = {
        string = string.format("%s %s", tostring(turnSpeed), locale.util.rotation_unit)
      }
    })
    info = X2SiegeWeapon:GetVehicleInfo()
    if info ~= nil then
      local gear = info.gear
      local handbrake = info.handbrake
      local tractionCtrl = info.tractionCtrl
      local str = ""
      if gear > 1 then
        str = X2Locale:LocalizeUiText(SLAVE_TEXT, "foward_movement", locale.slave.gearGrade[gear - 1])
      else
        str = locale.slave.gearValue[gear + 1]
      end
      if str ~= "" then
        w.slaveInfo:UpdateRow("gear", {
          value = {string = str, colorKey = "blue"}
        })
      end
      if handbrake then
        w.slaveInfo:UpdateRow("brake", {
          value = {
            string = locale.slave.on,
            colorKey = "blue"
          }
        })
      else
        w.slaveInfo:UpdateRow("brake", {
          value = {
            string = locale.slave.off,
            colorKey = "default"
          }
        })
      end
      if tractionCtrl then
        w.slaveInfo:UpdateRow("tractionCtrl", {
          value = {
            string = locale.slave.on,
            colorKey = "blue"
          }
        })
      else
        w.slaveInfo:UpdateRow("tractionCtrl", {
          value = {
            string = locale.slave.off,
            colorKey = "default"
          }
        })
      end
      w.equipmentWnd:CheckPossibleToChange()
    end
    info = X2SiegeWeapon:GetShipInfo()
    if info ~= nil then
      w.slaveInfo:UpdateRow("siegeDmgReduce", {
        value = {
          string = string.format("%0.1f %%", info.siege_incoming_dmg_mul)
        }
      })
      w.slaveInfo:UpdateRow("weight", {
        value = {
          string = string.format("%d kg", info.mass)
        }
      })
      w.slaveInfo:UpdateRow("collisionDmg", {
        value = {
          string = string.format("%d", info.collisionDmg)
        }
      })
      w.slaveInfo:UpdateRow("collisionAmr", {
        value = {
          string = string.format("%d", info.collisionAmr)
        }
      })
      local resultValue = 100
      local colorKey = "default"
      if info.now and info.max and info.max > 0 and info.now > info.max then
        local maxExceed = info.sinkingMax - info.max
        local nowExceed = info.now - info.max
        if maxExceed > 0 and nowExceed > 0 then
          local tmp = nowExceed / maxExceed * 100
          resultValue = 100 - tmp
        else
          UIParent:Warning(string.format("[Lua Error] invalid values (%s)", F_TEXT.SetSlashFormat(maxExceed, nowExceed)))
        end
        colorKey = "red"
      end
      w.slaveInfo:UpdateRow("passengers", {
        value = {
          string = string.format("%d", resultValue),
          colorKey = colorKey
        }
      })
      w.equipmentWnd:CheckPossibleToChange()
    end
  end
  local updateDelay = 0
  function w:OnUpdate(dt)
    updateDelay = updateDelay + dt
    if updateDelay < 300 then
      return
    end
    updateDelay = 0
    self.UpdateInfo()
  end
  w:SetHandler("OnUpdate", w.OnUpdate)
  w:Show(false)
  return w
end
slaveInfoFrame = CreateSlaveInfoFrame("slaveInfo", "UIParent")
local slaveFrameEvents = {
  UNIT_NAME_CHANGED = function(unitId)
    if unitId == slaveInfoFrame.unitId and slaveInfoFrame:IsVisible() then
      slaveInfoFrame:UpdateSlaveDefaultInfo()
    end
  end
}
slaveInfoFrame:SetHandler("OnEvent", function(this, event, ...)
  slaveFrameEvents[event](...)
end)
RegistUIEvent(slaveInfoFrame, slaveFrameEvents)
