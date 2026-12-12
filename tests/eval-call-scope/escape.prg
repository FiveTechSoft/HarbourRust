PROCEDURE Main() // Reaching local Eval checks start here.
   LOCAL shared := KeepTraceWriterForCaller()
   Eval(shared, "e", "f")
   RETURN

STATIC FUNCTION KeepTraceWriterForCaller()
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   Eval(writer, "a", "b")
   writer := {| left, right | OutStd("escaped:" + left + right) }
   RETURN writer
