PROCEDURE Main() // Remove borrowed-string inference from the arity test.
   LOCAL action := {| a | OutStd(a + 1) }
   Eval(action, 4)
   action := {| a, b | OutStd(a * b) }
   Eval(action, 6, 7)
   RETURN
