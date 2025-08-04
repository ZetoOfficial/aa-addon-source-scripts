function CreateAuthMessageWindow(id, parent)
  local authMessage = parent:CreateChildWidget("textbox", id, 0, true)
  authMessage:Show(false)
  authMessage:SetWidth(370)
  authMessage:SetInset(0, 0, 0, 0)
  authMessage.style:SetFontSize(FONT_SIZE.LARGE)
  authMessage.style:SetColorByKey("customizing_df")
  local bg = authMessage:CreateDrawable(TEXTURE_PATH.DEFAULT_NEW, "bg", "background")
  bg:SetTextureColor("black")
  bg:AddAnchor("TOPLEFT", authMessage, -20, -5)
  bg:AddAnchor("BOTTOMRIGHT", authMessage, 20, 5)
  local fadeInTime = 1000
  local fadeOutTime = 1000
  function authMessage:Clear()
    authMessage:Show(false)
  end
  function authMessage:SetMessage(msg, remainTime)
    authMessage:SetText(msg)
    authMessage:SetHeight(authMessage:GetTextHeight() + 10)
    if remainTime > 0 then
      authMessage:Show(true, fadeInTime)
      authMessage:Raise()
    else
      authMessage:Show(false, fadeOutTime)
    end
  end
  local evnets = {
    NOTIFY_AUTH_FATIGUE_MESSAGE = function(msg, remainTime)
      authMessage:SetMessage(msg, remainTime)
    end,
    NOTIFY_AUTH_BILLING_MESSAGE = function(msg, remainTime)
      authMessage:SetMessage(msg, remainTime)
    end,
    NOTIFY_AUTH_ADVERTISING_MESSAGE = function(msg, remainTime)
      authMessage:SetMessage(msg, remainTime)
    end,
    NOTIFY_AUTH_NOTICE_MESSAGE = function(msg, remainTime, needCountdown)
      if not needCountdown then
        authMessage:SetMessage(msg, remainTime)
      end
    end,
    NOTIFY_AUTH_DISCONNECTION_MESSAGE = function(msg, remainTime)
      if remainTime <= 0 then
        return
      end
      function DisconnectDialogHandler(wnd, infoTable)
        function wnd:OkProc()
          X2World:LeaveWorld(EXIT_CLIENT)
        end
        wnd:SetTitle(GetUIText(MSG_BOX_TITLE_TEXT, "error_message"))
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = msg
        }
        wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
      end
      X2DialogManager:RequestDialog(DisconnectDialogHandler, UIParent:GetId(), {buttonType = DBT_OK})
    end
  }
  authMessage:SetHandler("OnEvent", function(this, event, ...)
    evnets[event](...)
  end)
  RegistUIEvent(authMessage, evnets)
  return authMessage
end
