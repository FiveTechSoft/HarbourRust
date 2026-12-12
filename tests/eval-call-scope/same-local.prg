PROCEDURE Main() // Reaching local Eval checks start here.
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   Eval(writer, "a", "b")
   writer := {| left, right | OutStd("second:" + left + right) }
   Eval(writer, "c", "d")
   RETURN
