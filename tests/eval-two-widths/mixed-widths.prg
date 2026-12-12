PROCEDURE Main() // Mixing parameter families remains outside the proof.
   LOCAL fnOut := {| item | OutStd("first:" + item) }
   Eval(fnOut, "x")
   fnOut := {| left, right | OutStd(left + right) }
   Eval(fnOut, 6, 7)
   RETURN
