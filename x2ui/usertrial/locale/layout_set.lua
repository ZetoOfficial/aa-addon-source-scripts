local layoutSet = {
  default = {trialStatusFirstStepTextFixWidth = nil, trialStatusThirdStepTextFixWidth = nil},
  [KAKAONA] = {trialStatusFirstStepTextFixWidth = 110, trialStatusThirdStepTextFixWidth = nil},
  [MAILRU] = {trialStatusFirstStepTextFixWidth = 70, trialStatusThirdStepTextFixWidth = 105},
  [XLGAMES_TH] = {trialStatusFirstStepTextFixWidth = 70, trialStatusThirdStepTextFixWidth = nil}
}
function GetLayoutSetTrialStatus()
  return L_HELPER.Get(layoutSet)
end
