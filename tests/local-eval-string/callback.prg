PROCEDURE Main() // Local Eval result probes start here.
   LOCAL joiner := {| a, b | a + b }
   LOCAL items := { 1, 2 }
   ? Eval(joiner, "x", "y")
   ? AScan(items, joiner)
   RETURN
