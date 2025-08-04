function CreateBlockTabWindow(window)
  SetViewOfBlockTabWindow(window)
  local frame = window.frame
  local inputName = window.inputName
  local addBlockButton = window.addBlockButton
  function inputName:OnTextChanged()
    self:CheckNamePolicy(NRT_CHARACTER, true)
    local name = self:GetText()
    if string.len(name) >= 1 then
      addBlockButton:Enable(true)
    else
      addBlockButton:Enable(false)
    end
  end
  inputName:SetHandler("OnTextChanged", inputName.OnTextChanged)
  function addBlockButton:OnClick()
    local name = inputName:GetText()
    if name == "" then
      X2Chat:DispatchChatMessage(CMF_SYSTEM, "no add block pc name")
    else
      X2Friend:BlockUser(name)
      inputName:SetText("")
    end
  end
  addBlockButton:SetHandler("OnClick", addBlockButton.OnClick)
  function window:OnShow()
    inputName:SetText("")
    addBlockButton:Enable(false)
  end
  window:SetHandler("OnShow", window.OnShow)
  function window:FillMemberData()
    local blockMembers, totalMembers = X2Friend:GetBlockList()
    if totalMembers == nil then
      totalMembers = 0
    end
    local pageMaxCnt = X2Friend:GetFriendsPerPage()
    window.upperSection:UpdateMemberCount(locale.relationship.blockMember, totalMembers, MAX_BLOCK_USER)
    if blockMembers == nil then
      return
    end
    frame:SetData({
      [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
      [W_MODULE.ATTRIBUTE.DATA] = blockMembers,
      [W_MODULE.ATTRIBUTE.MAX_DATA_COUNT] = totalMembers,
      [W_MODULE.ATTRIBUTE.PAGE_PER_DATA_COUNT] = COMMUNITY_MEMBER_PAGE_PER_COUNT,
      [W_MODULE.ATTRIBUTE.CURRENT_PAGE] = 1
    })
  end
  window:FillMemberData()
  local blockEvents = {
    BLOCKED_USER_UPDATE = function()
      window:FillMemberData()
    end
  }
  window:SetHandler("OnEvent", function(this, event, ...)
    blockEvents[event](...)
  end)
  window:RegisterEvent("BLOCKED_USER_UPDATE")
end
