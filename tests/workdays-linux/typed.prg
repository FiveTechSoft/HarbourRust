PROCEDURE Main() // Type and format through a transparent user call.
   LOCAL beginDate := hb_SToD("20261211")
   LOCAL lastDate := hb_SToD("20261213")
   LOCAL noneDate := hb_SToD("")
   LOCAL result
   result := ft_Workdays(FirstDay(), SecondDay())
   ? result, ValType(result)
   ? Pass(result)
   ? ft_Workdays(beginDate, lastDate), ft_Workdays(beginDate, beginDate)
   ? ft_Workdays(noneDate, beginDate), ft_Workdays(noneDate, noneDate)
RETURN
FUNCTION FirstDay()
   ?? "L"
RETURN hb_SToD("20261211")
FUNCTION SecondDay()
   ?? "R"
RETURN hb_SToD("20261213")
FUNCTION Pass(value)
RETURN value
