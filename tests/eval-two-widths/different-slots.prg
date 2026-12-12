PROCEDURE Main() // Static proof control for the two native signatures.
   LOCAL showOne := {| a | OutStd("first:" + a) }
   LOCAL showTwo := {| a, b | OutStd("later:" + a + b) }
   Eval(showOne, "a")
   Eval(showTwo, "b", "c")
   RETURN
