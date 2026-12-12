PROCEDURE Main() // Reaching local Eval checks start here.
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   LOCAL other := writer
   Eval(writer, "a", "b")
   writer := {| left, right | OutStd("later:" + left + right) }
   Eval(writer, "c", "d")
   Eval(other, "e", "f")
   RETURN
