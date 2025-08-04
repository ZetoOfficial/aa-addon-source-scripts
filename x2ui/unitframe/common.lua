UNIT_FRAME_TYPE = {
  PLAYER = 1,
  TARGET = 2,
  TARGET_TO_TARGET = 3,
  WATCH = 4,
  PARTY = 5,
  PET = 6,
  SLAVE = 7
}
UNIT_FRAME_TEXTURE_KEY = {
  "player",
  "target",
  "target_to_target",
  "watch",
  "party",
  "pet",
  "slave"
}
UNIT_FRAME_WIDGET = {
  HEIR_WING = 1,
  HEIR_FRAME = 2,
  LEVEL = 3,
  LEADER_MARK = 4,
  MARKER = 5,
  GRADE_STAR = 6,
  DISTANCE = 7,
  ABILITY = 8,
  REPORTER = 9,
  MAIL = 10
}
UNIT_FRAME_COMBAT_ICON_OFFSET = 8
function GetUnitGrade(target)
  local unitId = X2Unit:GetUnitId(target)
  local unitType, detail = X2Unit:GetUnitTypeString(target)
  if unitId == nil then
    return nil
  end
  if unitType ~= "npc" or detail ~= "npc" then
    return "normal"
  end
  return X2Unit:GetUnitGradeById(unitId)
end
