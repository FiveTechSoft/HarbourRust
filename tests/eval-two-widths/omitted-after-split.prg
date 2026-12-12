PROCEDURE Main() // A missing second argument must stay NIL in Harbour.
   LOCAL fnOut := {| item | OutStd("first:" + item) }
   Eval(fnOut, "a")
   fnOut := {| left, right | OutStd("later:" + left) }
   Eval(fnOut, "b")
   RETURN
