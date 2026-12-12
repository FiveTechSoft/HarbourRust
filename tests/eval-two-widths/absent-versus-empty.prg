PROCEDURE Main() // Omitted and empty string arguments are different values.
   LOCAL render := {| a, b | OutStd("[" + a + ":" + IIf(b == NIL, "missing", b) + "]") }
   Eval(render, "left")
   Eval(render, "left", "")
   Eval(render, "left", "right")
   RETURN
