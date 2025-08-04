local wonderlandOutBtn
local function ShowWonderlandOutButton()
  if not X2World:CanExitWonderland() then
    if wonderlandOutBtn ~= nil then
      wonderlandOutBtn:Show(false)
    end
    return
  end
  local zoneNameInformer = GetIndicators().zoneNameInformer
  if zoneNameInformer == nil then
    return
  end
  if wonderlandOutBtn == nil then
    wonderlandOutBtn = UIParent:CreateWidget("button", "wonderlandOutBtn", "UIParent")
    wonderlandOutBtn:SetStyle("instance_out")
    wonderlandOutBtn:EnableHidingIsRemove(true)
    local function OnHide()
      wonderlandOutBtn = nil
      zoneNameInformer:Detach()
    end
    wonderlandOutBtn:SetHandler("OnHide", OnHide)
    local LeftClickFunc = function()
      local DialogHandler = function(wnd)
        wnd:SetTitle(GetCommonText("dialog_wonderland_out_title"))
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("dialog_wonderland_out_content")
        }
        wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        function wnd:OkProc()
          X2World:ExitWonderland()
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
    end
    ButtonOnClickHandler(wonderlandOutBtn, LeftClickFunc)
    local OnEnter = function(self)
      SetTargetAnchorTooltip(GetCommonText("wonderland_out_btn_tooltip"), "TOPRIGHT", self, "TOPLEFT", 0, 0)
    end
    wonderlandOutBtn:SetHandler("OnEnter", OnEnter)
  end
  wonderlandOutBtn:Show(true)
  wonderlandOutBtn.ancherOffset = {0, 5}
  zoneNameInformer:Attach(wonderlandOutBtn)
end
UIParent:SetEventHandler("LEFT_LOADING", ShowWonderlandOutButton)
UIParent:SetEventHandler("ENTERED_WORLD", ShowWonderlandOutButton)
