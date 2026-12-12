PROCEDURE Main() // Local Eval result probes start here.
   LOCAL lhs := "x"
   LOCAL joiner := {| a, b | a + b }
   ? Eval(joiner, lhs, "y")
   RETURN
