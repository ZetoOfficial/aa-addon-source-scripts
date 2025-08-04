if rankLocale == nil then
  rankLocale = {}
end
rankLocale.timeFilter = {
  periodStart = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR,
  periodEnd = FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR,
  reward = FORMAT_FILTER.YEAR + FORMAT_FILTER.MONTH + FORMAT_FILTER.DAY + FORMAT_FILTER.HOUR,
  record = function(timeInfo)
    return string.format("%s %02d:%02d:%02d", baselibLocale:GetDefaultDateString(nil, timeInfo.month, timeInfo.day), timeInfo.hour, timeInfo.minute, timeInfo.second)
  end
}
function rankLocale:GetStringBySpace(str1, str2)
  return string.format("%s%s", str1, str2)
end
