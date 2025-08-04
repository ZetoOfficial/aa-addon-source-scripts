local FADE_DELAY = 500
function CreateLoginWnd(id)
  local wnd = CreateEmptyWindow(id, "UIParent")
  wnd:AddAnchor("TOPLEFT", "UIParent", 0, 0)
  wnd:AddAnchor("BOTTOMRIGHT", "UIParent", 0, 0)
  wnd:EnablePick(false)
  wnd:Show(false)
  local versionLabel = wnd:CreateChildWidget("label", "versionLabel", 0, true)
  versionLabel:SetExtent(10, FONT_SIZE.MIDDLE)
  versionLabel:SetAutoResize(true)
  versionLabel:AddAnchor("TOPLEFT", wnd, 10, 10)
  versionLabel:SetText(X2Util:GetVersionInfo())
  versionLabel.style:SetColorByKey("version_info")
  local biImg = wnd:CreateDrawable(BI_TEXTURE, "logo", "background")
  biImg:AddAnchor("BOTTOM", wnd, 0, -80)
  biImg:SetVisible(true)
  local bottomMenuWnd = CreateBottomMenuWnd("bottomMenuWnd", wnd)
  bottomMenuWnd:AddAnchor("BOTTOM", wnd, 0, -5)
  bottomMenuWnd:Show(not connectLocale.loginHide)
  local offset = -100
  local idPassWnd = CreateIdPassWnd("idPassWnd", wnd)
  idPassWnd:AddAnchor("BOTTOM", biImg, "TOP", 0, offset)
  idPassWnd:Show(false)
  local otpPcCertWnd = CreateOtpPcCertWnd("otpPcCertWnd", wnd)
  otpPcCertWnd:AddAnchor("BOTTOM", biImg, "TOP", 0, offset)
  otpPcCertWnd:Show(false)
  local arsCertWnd = CreateARSCertWnd("arsCertWnd", wnd)
  arsCertWnd:AddAnchor("BOTTOM", biImg, "TOP", 0, offset)
  arsCertWnd:Show(false)
  local secureCardWnd = CreateSecureCardWnd("secureCardWnd", wnd)
  secureCardWnd:AddAnchor("BOTTOM", biImg, "TOP", 0, offset)
  secureCardWnd:Show(false)
  function wnd:ReAnchorOnScale()
    wnd:AddAnchor("TOPLEFT", "UIParent", 0, 0)
    wnd:AddAnchor("BOTTOMRIGHT", "UIParent", 0, 0)
  end
  wnd:SetHandler("OnScale", wnd.ReAnchorOnScale)
  local eventHandler = {
    SHOW_LOGIN_WINDOW = function(show)
      if not connectLocale.loginHide then
        idPassWnd:Show(show, FADE_DELAY)
      end
      local delay = show and 0 or FADE_DELAY
      arsCertWnd:Show(false, delay)
      otpPcCertWnd:Show(false, delay)
      secureCardWnd:Show(false, delay)
    end,
    OPEN_OTP = function(currentTry, maxTry, onTime)
      if onTime == true and currentTry > 1 then
        local function DialogNoticeHandler(dlg)
          dlg:SetTitle(locale.login.error_title_otp)
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = locale.login.GetErrorContentOtp(maxTry)
          }
          dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
          local remainCountData = {
            [W_MODULE.ATTRIBUTE.TEXT] = locale.login.GetErrorContentRemainCount(currentTry, maxTry)
          }
          dlg:RegisterStack(W_MODULE:Create("remainCountText", dlg, W_MODULE.TYPES.TEXTBOX, remainCountData))
          otpPcCertWnd:Clear()
          function dlg:OkProc()
            otpPcCertWnd:SetOtpMode()
          end
        end
        X2DialogManager:RequestDialog(DialogNoticeHandler, UIParent:GetId(), {buttonType = DBT_OK})
      else
        idPassWnd:Show(false)
        arsCertWnd:Show(false)
        otpPcCertWnd:SetOtpMode()
        otpPcCertWnd:Show(true)
        secureCardWnd:Show(false)
      end
    end,
    OPEN_ARS = function(number, timeout)
      idPassWnd:Show(false)
      otpPcCertWnd:Show(false)
      arsCertWnd:SetInfo(number, timeout)
      arsCertWnd:Show(true)
      secureCardWnd:Show(false)
    end,
    OPEN_PCCERT = function(currentTry, maxTry, onTime)
      if onTime == true and currentTry > 1 then
        local function DialogNoticeHandler(dlg)
          dlg:SetTitle(locale.login.error_title_pc_cert)
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = locale.login.GetErrorContentPcCert(maxTry)
          }
          dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
          local remainCountData = {
            [W_MODULE.ATTRIBUTE.TEXT] = locale.login.GetErrorContentRemainCount(currentTry, maxTry)
          }
          dlg:RegisterStack(W_MODULE:Create("remainCountText", dlg, W_MODULE.TYPES.TEXTBOX, remainCountData))
          otpPcCertWnd:Clear()
          function dlg:OkProc()
            otpPcCertWnd:SetPcCertMode()
          end
        end
        X2DialogManager:RequestDialog(DialogNoticeHandler, UIParent:GetId(), {buttonType = DBT_OK})
      else
        idPassWnd:Show(false)
        arsCertWnd:Show(false)
        otpPcCertWnd:SetPcCertMode()
        otpPcCertWnd:Show(true)
        secureCardWnd:Show(false)
      end
    end,
    OPEN_SECURE_CARD = function(secureCardIndex, currentTry, onTime)
      if onTime == true and currentTry > 0 then
        local function DialogNoticeHandler(dlg)
          dlg:SetTitle(locale.login.error_title_secure_card)
          local textData = {
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(LOGIN_TEXT, "error_content_secure_card")
          }
          dlg:RegisterStack(W_MODULE:Create("textbox", dlg, W_MODULE.TYPES.TEXTBOX, textData))
          secureCardWnd:Clear()
          function dlg:OkProc()
            secureCardWnd:SetInfo(secureCardIndex)
          end
        end
        X2DialogManager:RequestDialog(DialogNoticeHandler, UIParent:GetId(), {buttonType = DBT_OK})
      else
        idPassWnd:Show(false)
        arsCertWnd:Show(false)
        otpPcCertWnd:Show(false)
        secureCardWnd:SetInfo(secureCardIndex)
        secureCardWnd:Show(true)
      end
    end,
    LOGIN_DENIED = function()
      idPassWnd:Show(not connectLocale.loginHide, FADE_DELAY)
      arsCertWnd:Show(false)
      otpPcCertWnd:Show(false)
      secureCardWnd:Show(false)
    end
  }
  wnd:SetHandler("OnEvent", function(this, event, ...)
    eventHandler[event](...)
  end)
  RegistUIEvent(wnd, eventHandler)
  return wnd
end
