PROCEDURE Main() // An aborted constructor cannot overwrite the old local.
   LOCAL cells := { "old", "keep" }
   BEGIN SEQUENCE
      cells := { ReportOwned("first"), InterruptBuild(), ReportOwned("third") }
   RECOVER
      OutStd("caught;")
   END SEQUENCE
   ? Len(cells), cells[1], cells[2]
   RETURN

STATIC FUNCTION ReportOwned(label)
   OutStd(label, ";")
   RETURN label + "!"

STATIC FUNCTION InterruptBuild()
   OutStd("second;")
   Break("interrupt")
   RETURN "unused"
