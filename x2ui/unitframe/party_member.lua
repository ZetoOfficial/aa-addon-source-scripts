function CreatePartyMemberFrame(id, parent)
  local w = CreateUnitFrame(id, parent, UNIT_FRAME_TYPE.PARTY)
  local UpdateOffline = function(wnd, isOffline)
    if isOffline == true then
      wnd.level.label.style:SetColorByKey("gray")
      wnd.name.style:SetColorByKey("gray")
      wnd.hpBar:ApplyBarStyle(STATUSBAR_STYLE.S_HP_OFFLINE)
      wnd.mpBar:ApplyBarStyle(STATUSBAR_STYLE.S_MP_OFFLINE)
      wnd:SetHp("0", "0", "0")
      wnd:SetMp("0", "0", "0")
      wnd.buffWindow:Show(false)
      wnd.debuffWindow:Show(false)
    else
      wnd:UpdateLevel()
      wnd.name.style:SetColorByKey("white")
      wnd.hpBar:ApplyBarStyle(STATUSBAR_STYLE.HP_PARTY)
      wnd.mpBar:ApplyBarStyle(STATUSBAR_STYLE.MP_PARTY)
      wnd.buffWindow:Show(true)
      wnd.debuffWindow:Show(true)
    end
    wnd.offlineLabel:Show(isOffline)
    wnd.hpBar.hpLabel:Show(not isOffline and GetOptionItemValue(OIT_SHOWHEATLTHNUMBER) == 1)
    wnd.mpBar.mpLabel:Show(not isOffline and GetOptionItemValue(OIT_SHOWMAGICPOINTNUMBER) == 1)
  end
  function w:Set(index, target)
    self.target = target
    self.unitId = X2Unit:GetUnitId(target)
    self.index = index
    self.unableGageAni = true
    self:SetTarget(target)
    local isOffline = X2Unit:UnitIsOffline(target) or false
    UpdateOffline(self, isOffline)
    self:SetHandler("OnUpdate", self.OnUpdate)
    self:Show(true)
  end
  function w:Release()
    self.target = ""
    self.unitId = ""
    self.index = 0
    self:ReleaseHandler("OnUpdate")
    self:Show(false)
  end
  function w:SetOffline()
    UpdateOffline(self, true)
  end
  function w:ApplyFrameStyle()
    self.buffWindow:AddAnchor("TOPLEFT", self.mpBar, "BOTTOMLEFT", 2, 4)
    self.buffWindow:SetLayout(6, 26)
    self.debuffWindow:SetLayout(6, 26)
    if self.offlineLabel == nil then
      local offlineLabel = self:CreateChildWidget("label", "offlineLabel", 0, true)
    end
    self.offlineLabel:Show(false)
    self.offlineLabel:SetHeight(FONT_SIZE.SMALL)
    self.offlineLabel:SetAutoResize(true)
    self.offlineLabel:SetText(locale.unitFrame.offline)
    self.offlineLabel:AddAnchor("RIGHT", self.hpBar, -5, 0)
    self.offlineLabel.style:SetAlign(ALIGN_LEFT)
    self.offlineLabel.style:SetFontSize(FONT_SIZE.SMALL)
    self.offlineLabel.style:SetColorByKey("white")
  end
  local accumTime = 0
  local INTERVAL = 100
  function w:Update(dt)
    accumTime = accumTime + dt
    if accumTime < INTERVAL then
      return false
    end
    accumTime = 0
    if X2Unit:UnitIsOffline(self.target) then
      self:SetAlpha(1)
      return
    end
    local info = X2Unit:UnitDistance(self.target)
    if info == nil then
      return
    end
    if info.distance >= UNIT_VISIBLE_MAX_DISTANCE then
      self:SetAlpha(4602678819172646912)
    else
      self:SetAlpha(1)
    end
    return true
  end
  function w:Click(arg)
    if arg == "RightButton" then
      local data = {
        jointOrder = 0,
        memberIndex = self.index
      }
      ActivatePopupMenu(w, "team", data)
    end
  end
  w:ApplyFrameStyle()
  return w
end
