PROCEDURE Main() // Reaching local Eval checks start here.
   WriteFirstPair()
   WriteSecondPair()
   RETURN

STATIC PROCEDURE WriteFirstPair()
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   Eval(writer, "a", "b")
   writer := {| left, right | OutStd("second:" + left + right) }
   Eval(writer, "c", "d")
   RETURN

STATIC PROCEDURE WriteSecondPair()
   LOCAL writer := {| left, right | OutStd("third:" + left + right) }
   Eval(writer, "e", "f")
   writer := {| left, right | OutStd("fourth:" + left + right) }
   Eval(writer, "g", "h")
   RETURN
