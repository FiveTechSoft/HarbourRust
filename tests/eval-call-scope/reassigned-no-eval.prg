PROCEDURE Main() // Reaching local Eval checks start here.
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   Eval(writer, "a", "b")
   writer := {| left, right | OutStd("never:" + left + right) }
   RETURN
