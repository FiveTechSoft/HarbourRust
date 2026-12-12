PROCEDURE Main() // The reaching version can also have fewer parameters.
   LOCAL fnOut := {| left, right | OutStd("[" + left + right + "]") }
   Eval(fnOut, "a", "b")
   fnOut := {| item | OutStd("[" + item + "]") }
   Eval(fnOut, "c")
   Eval(fnOut, "d")
   RETURN
