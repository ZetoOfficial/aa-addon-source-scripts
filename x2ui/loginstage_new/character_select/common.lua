function CreatePreSelectPeriodWnd(id, parent)
  local wnd = parent:CreateChildWidget("textbox", id, 0, true)
  wnd:SetWidth(330)
  wnd:SetAutoResize(true)
  wnd.style:SetFontSize(FONT_SIZE.LARGE)
  wnd.style:SetAlign(ALIGN_LEFT)
  local bg = wnd:CreateDrawable(TEXTURE_PATH.DEFAULT_NEW, "bg", "background")
  bg:SetTextureColor("black")
  bg:AddAnchor("TOPLEFT", wnd, -20, -5)
  bg:AddAnchor("BOTTOMRIGHT", wnd, 20, 5)
  local colorHex = F_COLOR.GetColor("default_gray", true)
  local str = ""
  if X2World:IsPreSelectCharacterPeriodForPcbang() then
    str = string.format([[
%s%s
%s]], colorHex, GetCommonText("pre_select_period_part1"), GetCommonText("pre_select_period_for_pcbang"))
    str = string.format([[
%s
%s]], str, GetCommonText("pre_select_period_for_pcbang_but_not"))
  else
    str = string.format([[
%s%s
%s]], colorHex, GetCommonText("pre_select_period_part2"), GetCommonText("pre_select_period_for_all"))
  end
  wnd:SetText(str)
  return wnd
end
function GetRemainTimeString(time)
  local tipText = locale.tooltip
  if time <= 0 then
    return ""
  end
  local sec = time % 60
  local totalMinute = math.floor(time / 60)
  local minute = totalMinute % 60
  local totalHour = math.floor(totalMinute / 60)
  local minute = totalMinute % 60
  local totalHour = math.floor(totalMinute / 60)
  local hour = totalHour % 24
  local day = math.floor(totalHour / 24)
  local str = ""
  if sec ~= 0 then
    str = string.format("%d%s", sec, tipText.second)
  end
  if minute ~= 0 then
    if 0 < string.len(str) then
      str = string.format(" %s", str)
    end
    str = string.format("%d%s%s", minute, tipText.minute, str)
  end
  if hour ~= 0 then
    if 0 < string.len(str) then
      str = string.format(" %s", str)
    end
    str = string.format("%d%s%s", hour, tipText.hour, str)
  end
  if day ~= 0 then
    if 0 < string.len(str) then
      str = string.format(" %s", str)
    end
    str = string.format("%d%s%s", day, tipText.day, str)
  end
  return str
end
function CreateStaffWidnow()
  local wnd = CreateEmptyWindow("staffWindow", "UIParent")
  wnd:Show(false)
  local bg = wnd:CreateDrawable(TEXTURE_PATH.CREDIT, "credit_bg", "background")
  bg:AddAnchor("TOPLEFT", wnd, 0, 0)
  bg:AddAnchor("BOTTOMRIGHT", wnd, 0, 0)
  bg:Show(true)
  local imgPath = "ui/login_stage/html/credit"
  local imgWnds = {}
  local imgCount = 0
  while true do
    local imgWnd = wnd:CreateChildWidget("emptywidget", "imgWnd", imgCount + 1, true)
    imgWnd:AddAnchor("TOPLEFT", wnd, 0, 0)
    imgWnd:AddAnchor("BOTTOMRIGHT", wnd, 0, 0)
    imgWnd:Show(false)
    local path = string.format("%s%02d.dds", imgPath, imgCount + 1)
    local isValid = X2:IsExistFileInAFS(path)
    if isValid == false then
      break
    end
    local img = imgWnd:CreateImageDrawable(path, "background")
    img:AddAnchor("TOPLEFT", imgWnd, 0, 0)
    img:AddAnchor("BOTTOMRIGHT", imgWnd, 0, 0)
    local x, y = img:GetTextureSize()
    if x > 100 and y > 100 then
      imgCount = imgCount + 1
      imgWnds[imgCount] = imgWnd
    else
      break
    end
  end
  local returnButton = wnd:CreateChildWidget("button", "returnButton", 0, true)
  returnButton:SetText(locale.login.returnBtn)
  returnButton:AddAnchor("BOTTOMLEFT", wnd, 40, -40)
  returnButton:SetStyle("login_stage_text_default")
  returnButton:Enable(false)
  local step = 0
  local status = "idle"
  local delay = 0
  function wnd:OnShow()
    wnd:RemoveAllAnchors()
    wnd:AddAnchor("TOPLEFT", "UIParent", 0, 0)
    wnd:AddAnchor("BOTTOMRIGHT", "UIParent", 0, 0)
    returnButton:Enable(true)
    X2LoginCharacter:ShowStaffWindow()
    local width = UIParent:GetScreenWidth()
    local height = UIParent:GetScreenHeight()
    for i = 1, #imgWnds do
      local imgWnd = imgWnds[i]
      imgWnd:Show(false)
      imgWnd:RemoveAllAnchors()
      if width / height > 4609884578576439706 then
        width = 1920 * height / 1200
      else
        height = 1200 * width / 1920
      end
      imgWnd:SetExtent(F_LAYOUT.CalcDontApplyUIScale(width), F_LAYOUT.CalcDontApplyUIScale(height))
      imgWnd:AddAnchor("CENTER", wnd, 0, 0)
    end
  end
  wnd:SetHandler("OnShow", wnd.OnShow)
  local FADE_DELAY = 2000
  local SHOW_DELAY = 10000
  function wnd:OnUpdate(dt)
    if status == "idle" then
      if step ~= 0 then
        imgWnds[step]:Show(false, FADE_DELAY)
      end
      step = step % imgCount + 1
      imgWnds[step]:Show(true, FADE_DELAY)
      status = "fade"
    elseif status == "fade" then
      if delay < FADE_DELAY then
        delay = delay + dt
      else
        delay = 0
        status = "show"
      end
    elseif status == "show" then
      if delay < SHOW_DELAY then
        delay = delay + dt
      else
        delay = 0
        status = "idle"
      end
    elseif status == "stop" then
      if delay < 500 then
        delay = delay + dt
      else
        wnd:Show(false, 500)
      end
    end
  end
  function wnd:OnEndFadeIn()
    step = 0
    delay = 0
    status = "idle"
    wnd:SetHandler("OnUpdate", wnd.OnUpdate)
  end
  wnd:SetHandler("OnEndFadeIn", wnd.OnEndFadeIn)
  function wnd:OnHide()
    X2LoginCharacter:HideStaffWindow()
    wnd:ReleaseHandler("OnUpdate")
  end
  wnd:SetHandler("OnHide", wnd.OnHide)
  function returnButton:OnClick(arg)
    status = "stop"
    delay = 0
    imgWnds[step]:Show(false, 500)
    returnButton:Enable(false)
  end
  returnButton:SetHandler("OnClick", returnButton.OnClick)
  return wnd
end
function IsHeirChar(index)
  if index == nil then
    return false
  end
  local heirLevel = X2LoginCharacter:GetLoginCharacterHeirLevel(index)
  if heirLevel ~= nil and heirLevel > 0 then
    return true
  else
    return false
  end
end
