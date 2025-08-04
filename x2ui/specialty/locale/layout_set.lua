local layoutSet = {
  default = {windowWidth = WINDOW_WIDTH_300},
  [MAILRU] = {windowWidth = WINDOW_WIDTH_430}
}
function GetLayoutSetSpecialty()
  return L_HELPER.Get(layoutSet)
end
