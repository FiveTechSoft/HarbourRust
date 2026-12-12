PROCEDURE Main() // Local Eval result probes start here.
   LOCAL joiner := {| a, b | a + b }
   ? Eval(joiner, "x", "y", 7)
   RETURN
