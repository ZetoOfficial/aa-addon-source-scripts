function SetViewOfRolePolicy(id, wnd)
  local sideMargin, titleMargin, bottomMargin = GetWindowMargin()
  wnd.roles = {}
  ROLE_BUTTON_STYLE_TABLE = {
    BUTTON_CONTENTS.EXPEDITION_ROLE_1,
    BUTTON_CONTENTS.EXPEDITION_ROLE_2,
    BUTTON_CONTENTS.EXPEDITION_ROLE_3,
    BUTTON_CONTENTS.EXPEDITION_ROLE_4,
    BUTTON_CONTENTS.EXPEDITION_ROLE_5
  }
  local MAX_ROLE = 5
  for i = 1, MAX_ROLE do
    local roles = wnd:CreateChildWidget("button", "roles", i, true)
    roles:AddAnchor("TOPLEFT", wnd, 0, sideMargin + (i - 1) * 60)
    ApplyButtonSkinTable(roles, ROLE_BUTTON_STYLE_TABLE[i])
  end
  local innerWnd = wnd:CreateChildWidget("window", "innerWnd", 0, true)
  innerWnd:Show(true)
  innerWnd:AddAnchor("TOPLEFT", wnd, sideMargin * 4617878467915022336, sideMargin)
  innerWnd:AddAnchor("BOTTOMRIGHT", wnd, 0, 0)
  CreateRoleIconDrawable(innerWnd)
  innerWnd.roleIcon:SetExtent(40, 40)
  local innerBg = wnd:CreateDrawable(TEXTURE_PATH.EXPEDITION_AUTHORITY, "bg", "background")
  innerBg:AddAnchor("BOTTOMRIGHT", wnd, -44, -29)
  local roleName = innerWnd:CreateChildWidget("label", "roleName", 0, true)
  roleName:SetHeight(40)
  roleName:SetAutoResize(true)
  roleName:AddAnchor("LEFT", innerWnd.roleIcon, "RIGHT", 3, 0)
  roleName.style:SetAlign(ALIGN_LEFT)
  roleName.style:SetFontSize(FONT_SIZE.XLARGE)
  roleName.style:SetColorByKey("title")
  local underLine_1 = CreateLine(innerWnd, "TYPE1", "artwork")
  underLine_1:SetWidth(400)
  underLine_1:AddAnchor("TOPLEFT", innerWnd, 0, 40)
  local changeRoleName = innerWnd:CreateChildWidget("button", "changeRoleName", 0, true)
  changeRoleName:Show(false)
  changeRoleName:AddAnchor("TOPRIGHT", innerWnd, 0, 0)
  changeRoleName:SetText(locale.expedition.changeName)
  changeRoleName:SetStyle("text_default")
  innerWnd:SetTitleText(locale.expedition.changeRole)
  innerWnd:SetTitleInset(10, 55, 0, 0)
  innerWnd.titleStyle:SetFontSize(FONT_SIZE.LARGE)
  innerWnd.titleStyle:SetAlign(ALIGN_TOP_LEFT)
  innerWnd.titleStyle:SetColorByKey("default")
  local RP = GetRolePolicyList()
  local rolePolicyTexts = {
    {
      locale.expedition.inviteMember,
      RP.INVITE
    },
    {
      locale.expedition.expel,
      RP.EXPEL
    },
    {
      locale.expedition.promote,
      RP.PROMOTE
    },
    {
      locale.expedition.useInstance,
      RP.USE_INSTANCE
    },
    {
      locale.expedition.managerGF,
      RP.MANAGER_GF
    },
    {
      locale.expedition.gfBankView,
      RP.GF_BANK_VIEW
    },
    {
      locale.expedition.gfBankDeposit,
      RP.GF_BANK_DEPOSIT
    },
    {
      locale.expedition.gfBankFetch,
      RP.GF_BANK_FETCH
    },
    {
      locale.expedition.managerContribution,
      RP.MANAGER_CONTRIBUTION
    }
  }
  innerWnd.chks = {}
  for i = 1, #rolePolicyTexts do
    local chk = CreateCheckButton(string.format("%s.chks[%d]", id, i), wnd, {
      textData = {
        text = rolePolicyTexts[i][1]
      }
    })
    chk:AddAnchor("TOPLEFT", innerWnd, 15, (i - 1) * 25 + 80)
    chk.rp = rolePolicyTexts[i][2]
    innerWnd.chks[i] = chk
  end
  local buttonSet = W_MODULE:Create("buttonSet", innerWnd, W_MODULE.TYPES.BUTTON_SET)
  buttonSet:AddAnchor("BOTTOM", innerWnd, 0, 0)
  local RIGHT = 0
  local LEFT = 2
  local LEAVE = 3
  buttonSet:AddButton("cancel", {
    [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "cancel"),
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    [W_MODULE.ATTRIBUTE.LAYER] = RIGHT
  })
  buttonSet:AddButton("apply", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.expedition.apply,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.RIGHT,
    [W_MODULE.ATTRIBUTE.LAYER] = RIGHT
  })
  function innerWnd:ShowRightButtons(visible)
    buttonSet:ShowLayer(RIGHT, visible)
  end
  buttonSet:AddButton("delegate", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.expedition.delegate,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    [W_MODULE.ATTRIBUTE.LAYER] = LEFT,
    clickFunc = function()
      if not X2Player:IsAccountRestrictState() then
        ShowDialogDelegateExpedition(wnd)
      end
    end
  })
  buttonSet:AddButton("dismiss", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.expedition.dismiss,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    [W_MODULE.ATTRIBUTE.LAYER] = LEFT
  })
  function innerWnd:ShowLeftButtons(visible)
    buttonSet:ShowLayer(LEFT, visible)
  end
  buttonSet:AddButton("leave", {
    [W_MODULE.ATTRIBUTE.TEXT] = locale.expedition.leave,
    [W_MODULE.ATTRIBUTE.ANCHOR_ALIGN] = W_MODULE.ANCHOR_ALIGN_TYPE.LEFT,
    [W_MODULE.ATTRIBUTE.LAYER] = LEAVE,
    clickFunc = function()
      X2Faction:LeaveExpedition()
    end
  })
  function innerWnd:ShowLeaveButton(visible)
    buttonSet:ShowLayer(LEAVE, visible)
  end
end
