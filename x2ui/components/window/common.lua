function SetWindowUIAnimation(window)
  local time = 4591870180066957722
  window:SetAlphaAnimation(0, 1, time, time)
end
function CreateBaseWindow(id, parent, category, useTitleBar, showInHud)
  if category == nil then
    category = ""
  end
  local window = UIParent:CreateWidget("window", id, parent, category)
  window:Show(false)
  if useTitleBar then
    do
      local titleBar = CreateTitleBar("titleBar", window, showInHud)
      window.titleBar = titleBar
      function window:SetTitle(text)
        titleBar:SetTitleText(text)
      end
    end
  end
  InitForStackInWindow(window)
  local persmissionHandler = {
    system_message = function(v)
      AddMessageToSysMsgWindow(v)
    end
  }
  local function OnPermissionChanged(self, infos)
    for k, v in pairs(infos) do
      if persmissionHandler[k] ~= nil then
        persmissionHandler[k](v)
      end
    end
  end
  window:SetHandler("OnPermissionChanged", OnPermissionChanged)
  return window
end
