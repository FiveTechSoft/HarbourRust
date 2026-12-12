PROCEDURE Main() // Local Eval result probes start here.
   LOCAL prefix := "before"
   LOCAL joiner := {| a, b | prefix + a + b }
   ? Eval(joiner, "x", "y")
   RETURN
