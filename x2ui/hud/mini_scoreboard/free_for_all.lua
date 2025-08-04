function ShowMiniScoreboardFreeForAll(miniScoreboard)
  local visibleDialog = false
  local function ShowCharRankList()
    local function DialogHandler(dialog)
      dialog:SetTitle(GetUIText(COMMON_TEXT, "battlefield_char_rank_list_title"))
      dialog:UseExpandWidth()
      dialog:SetWindowModal(false)
      local listCtrl = W_MODULE:Create("listCtrl", dialog, W_MODULE.TYPES.LISTCTRL, nil, {
        [W_MODULE.ATTRIBUTE.HAS_SCROLL] = true,
        [W_MODULE.ATTRIBUTE.LAYOUT_COLUMN_BG_TYPE] = "type_1",
        [W_MODULE.ATTRIBUTE.LAYOUT_BG_TYPE] = "type_1",
        [W_MODULE.ATTRIBUTE.COLUMN_HEIGHT_TYPE] = "large",
        [W_MODULE.ATTRIBUTE.ROW_BACKGROUND_TYPE] = "type_1",
        [W_MODULE.ATTRIBUTE.ROW_COUNT] = 12,
        [W_MODULE.ATTRIBUTE.HAS_ROW_LINE] = true,
        [W_MODULE.ATTRIBUTE.ROW_HEIGHT_TYPE] = "text_middle",
        [W_MODULE.ATTRIBUTE.COLUMN_INFO] = {
          {
            [W_MODULE.ATTRIBUTE.WIDTH] = 65,
            [W_MODULE.ATTRIBUTE.TEXT] = locale.ranking.placing,
            [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
            [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
              if data then
                local row = subItem:GetParent()
                row:ShowRowBackground(X2Unit:UnitName("player") == data.name)
                subItem:SetText(tostring(data.rank))
              else
                subItem:SetText("")
              end
            end
          },
          {
            [W_MODULE.ATTRIBUTE.WIDTH] = 230,
            [W_MODULE.ATTRIBUTE.TEXT] = locale.common.name,
            [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_WINDOW,
            [W_MODULE.ATTRIBUTE.COLUMN_LAYOUT_FUNC] = function(subItem, row, listCtrl)
              local name = CreateCacheCharacterNameLabel("name", subItem)
              name:SetExtent(subItem:GetWidth(), FONT_SIZE.MIDDLE)
              name.style:SetAlign(ALIGN_CENTER)
              name:AddAnchor("CENTER", subItem, 0, 0)
              subItem.name = name
            end,
            [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
              if data then
                subItem.name:SetValue(data.cacheQueryId, data.name)
              else
                subItem.name:ClearValue()
              end
            end
          },
          {
            [W_MODULE.ATTRIBUTE.WIDTH] = 75,
            [W_MODULE.ATTRIBUTE.TEXT] = GetUIText(COMMON_TEXT, "score"),
            [W_MODULE.ATTRIBUTE.LCCIT] = LCCIT_STRING,
            [W_MODULE.ATTRIBUTE.COLUMN_DATA_SET_FUNC] = function(subItem, data)
              if data then
                subItem:SetText(tostring(data.score))
              else
                subItem:SetText("")
              end
            end
          }
        }
      })
      dialog:RegisterStack(listCtrl)
      function dialog:FillRankInfos()
        listCtrl:SetData({
          [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = false,
          [W_MODULE.ATTRIBUTE.DATA] = X2BattleField:GetProgressRankInfo()
        })
      end
      dialog:FillRankInfos()
      function dialog:ShowProc()
        visibleDialog = true
      end
      local function OnHide()
        visibleDialog = false
      end
      dialog:SetHandler("OnHide", OnHide)
      local events = {
        INSTANT_GAME_END = function()
          dialog:Show(false)
        end,
        INSTANT_GAME_RETIRE = function()
          dialog:Show(false)
        end,
        UPDATE_INSTANT_GAME_SCORES = function()
          dialog:FillRankInfos()
        end
      }
      dialog:SetHandler("OnEvent", function(this, event, ...)
        events[event](...)
      end)
      RegistUIEvent(dialog, events)
    end
    X2DialogManager:RequestDialog(DialogHandler, miniScoreboard:GetId(), {buttonType = DBT_OK})
  end
  local function ToggleCharRankListFunc()
    if not visibleDialog then
      ShowCharRankList()
    else
      X2DialogManager:DeleteByOwnerWindow(miniScoreboard:GetId())
    end
  end
  local conditionTitle = miniScoreboard:CreateModule(MS_MODULE.TITLE, "conditionTitle", {
    type = "victory_condition"
  })
  local timeModule = miniScoreboard:CreateModule(MS_MODULE.TIME, "remainTime", {type = "end"})
  local scoreColumnInfo = X2BattleField:GetScoreColumnInfo(true)
  if scoreColumnInfo ~= nil and scoreColumnInfo.showMyRecord then
    miniScoreboard:CreateModule(MS_MODULE.TITLE, "myRecord", {type = "my_record"})
    miniScoreboard:CreateModule(MS_MODULE.VALUE, "killCharacter", {
      title = GetUIText(INSTANT_GAME_TEXT, "kill")
    })
    miniScoreboard:CreateModule(MS_MODULE.VALUE, "killNpc", {
      title = GetUIText(INSTANT_GAME_TEXT, "elimination")
    })
    miniScoreboard:CreateModule(MS_MODULE.VALUE, "killSlave", {
      title = GetUIText(INSTANT_GAME_TEXT, "destruction")
    })
  end
  local killCharacter = miniScoreboard:GetModule("killCharacter")
  local killNpc = miniScoreboard:GetModule("killNpc")
  local killSlave = miniScoreboard:GetModule("killSlave")
  local rankListBtn = miniScoreboard:CreateChildWidget("button", "rankListBtn", 0, true)
  rankListBtn:AddAnchor("RIGHT", conditionTitle, -5, 0)
  rankListBtn:SetStyle("search_mini")
  ButtonOnClickHandler(rankListBtn, ToggleCharRankListFunc)
  miniScoreboard:RegisterRaiseModules(rankListBtn)
  local function Reset()
    timeModule:InitValue()
    if scoreColumnInfo.showMyRecord then
      killCharacter:InitValue()
      killNpc:InitValue()
      killSlave:InitValue()
    end
  end
  Reset()
  local function FillInstantTimeInfo()
    local timeInfo = X2BattleField:GetProgressTimeInfo()
    if timeInfo == nil then
      return
    end
    local timeData = timeModule:GetData()
    timeData.time = tonumber(timeInfo.remainTime)
    timeModule:SetData(timeData)
  end
  FillInstantTimeInfo()
  local function FillInstantScoreInfo()
    if not scoreColumnInfo.showMyRecord then
      return
    end
    local info = X2BattleField:GetProgressScoreInfo(true)
    if info == nil then
      return
    end
    local characterScore = killCharacter:GetData()
    characterScore.value = info.myCharScore
    killCharacter:SetData(characterScore)
    local npcScore = killNpc:GetData()
    npcScore.value = info.myNpcScore
    killNpc:SetData(npcScore)
    local slaveScore = killSlave:GetData()
    slaveScore.value = info.mySlaveScore
    killSlave:SetData(slaveScore)
  end
  FillInstantScoreInfo()
  local events = {
    UPDATE_INSTANT_GAME_SCORES = function()
      FillInstantScoreInfo()
    end,
    UPDATE_INSTANT_GAME_TIME = function()
      FillInstantTimeInfo()
    end
  }
  miniScoreboard:SetHandler("OnEvent", function(this, event, ...)
    events[event](...)
  end)
  RegistUIEvent(miniScoreboard, events)
end
