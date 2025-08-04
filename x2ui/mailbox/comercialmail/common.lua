function ParsePipeArgFromBody(bodyInfo)
  local args = X2Util:ParsePipeArgsFromText(bodyInfo.text)
  local info = {
    limit_file_time = "0",
    refund = false,
    gift = false
  }
  if args.limit ~= nil then
    local time = args.limit
    local fileTimeTable = {
      year = tonumber(time[1]),
      mon = tonumber(time[2]),
      mday = tonumber(time[3]),
      hour = tonumber(time[4]),
      min = tonumber(time[5]),
      sec = tonumber(time[6])
    }
    info.limit_file_time = X2Util:MakeFileTimeStr(fileTimeTable)
  end
  if args.refund ~= nil then
    local refund = args.refund
    info.refund = refund[1] == "1"
  end
  if args.gift ~= nil then
    local gift = args.gift
    info.gift = gift[1] == "1"
  end
  return info
end
