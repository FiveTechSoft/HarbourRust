PROCEDURE Main() // Reaching local Eval checks start here.
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   Eval(writer, "a", "b")
   IF Len("enable") == 6
      writer := {| left, right | OutStd("joined:" + left + right) }
   ENDIF
   Eval(writer, "c", "d")
   RETURN
