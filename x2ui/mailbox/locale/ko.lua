mailBoxLocale = {}
function mailBoxLocale.MakeEndFilter(startDate, endDate, filter1, filter2)
  return startDate.year == endDate.year and filter2 or filter1
end
