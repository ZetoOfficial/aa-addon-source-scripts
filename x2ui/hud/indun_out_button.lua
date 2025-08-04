local zoneNameInformer = GetIndicators().zoneNameInformer
local indunOutBtn
local function SetViewIndunOutButton()
  local indunOutBtn = UIParent:CreateWidget("button", "indunOutBtn", "UIParent")
  indunOutBtn:SetStyle("instance_out")
  indunOutBtn:EnableHidingIsRemove(true)
  indunOutBtn.ancherOffset = {0, 5}
  zoneNameInformer:Attach(indunOutBtn)
  indunOutBtn:Show(true)
  return indunOutBtn
end
local function ShowIndunOutButton()
  if not X2Indun:IsEntranceIndunMatch() then
    if indunOutBtn ~= nil then
      indunOutBtn:Show(false)
    end
    return
  end
  if zoneNameInformer == nil then
    return
  end
  if indunOutBtn == nil then
    indunOutBtn = SetViewIndunOutButton()
    local function OnHide()
      indunOutBtn = nil
      zoneNameInformer:Detach()
    end
    indunOutBtn:SetHandler("OnHide", OnHide)
    local LeftClickFunc = function()
      local DialogHandler = function(wnd)
        wnd:SetTitle(GetCommonText("exit_indun_dlg_title"))
        local textData = {
          [W_MODULE.ATTRIBUTE.TEXT] = GetCommonText("exit_indun_dlg_desc")
        }
        wnd:RegisterStack(W_MODULE:Create("textbox", wnd, W_MODULE.TYPES.TEXTBOX, textData))
        function wnd:OkProc()
          X2Indun:AskLeaveInstantGame()
        end
      end
      X2DialogManager:RequestDialog(DialogHandler, UIParent:GetId())
    end
    ButtonOnClickHandler(indunOutBtn, LeftClickFunc)
    local OnEnter = function(self)
      SetTargetAnchorTooltip(GetCommonText("indun_out_btn_tooltip"), "TOPRIGHT", self, "TOPLEFT", 0, 0)
    end
    indunOutBtn:SetHandler("OnEnter", OnEnter)
  end
end
UIParent:SetEventHandler("LEFT_LOADING", ShowIndunOutButton)
UIParent:SetEventHandler("ENTERED_WORLD", ShowIndunOutButton)
