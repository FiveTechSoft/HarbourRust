PROCEDURE Main() // Constructor expressions run left-to-right, once each.
   LOCAL cells := { ReportText("first", ""), SecondText(), "last" }
   ? Len(cells[1]), Len(cells[2]), Asc(SubStr(cells[2], 1, 1)), cells[3]
   RETURN

STATIC FUNCTION ReportText(label, value)
   OutStd(label, ";")
   RETURN value
STATIC FUNCTION SecondText()
   OutStd("second", ";")
   RETURN Chr(0) + "x"
