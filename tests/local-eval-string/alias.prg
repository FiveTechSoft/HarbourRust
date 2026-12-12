PROCEDURE Main() // Local Eval result probes start here.
   LOCAL joiner := {| a, b | a + b }
   LOCAL alias := joiner
   ? Eval(joiner, "x", "y")
   ? Eval(alias, "x", "y")
   RETURN
