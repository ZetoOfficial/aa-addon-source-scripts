local applicantWnd
function ShowApplicantManagemanet(id, parent)
  if applicantWnd == nil then
    applicantWnd = SetViewOfApplicantManagemanet(id, parent)
    function applicantWnd:ShowProc()
      self.applicantList:SetData({
        [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
        [W_MODULE.ATTRIBUTE.DATA] = nil
      })
      self.buttonSet:UpdateButton("accept", {
        [W_MODULE.ATTRIBUTE.ENABLE] = false
      })
      self.buttonSet:UpdateButton("reject", {
        [W_MODULE.ATTRIBUTE.ENABLE] = false
      })
      X2Faction:RequestExpeditionApplicantsGet()
    end
    do
      local events = {
        EXPEDITION_MANAGEMENT_APPLICANTS = function(infos)
          applicantWnd:EnableButtonSet(false)
          applicantWnd.applicantList:SetData({
            [W_MODULE.ATTRIBUTE.DELETE_ALL_DATAS] = true,
            [W_MODULE.ATTRIBUTE.DATA] = infos
          })
          applicantWnd.upperSection:Update(#infos)
        end,
        EXPEDITION_MANAGEMENT_APPLICANT_ACCEPT = function(charId)
          X2Faction:RequestExpeditionApplicantsGet()
        end,
        EXPEDITION_MANAGEMENT_APPLICANT_REJECT = function(charId)
          X2Faction:RequestExpeditionApplicantsGet()
        end
      }
      applicantWnd:SetHandler("OnEvent", function(this, event, ...)
        events[event](...)
      end)
      RegistUIEvent(applicantWnd, events)
    end
  end
  applicantWnd:Show(true)
  return applicantWnd
end
