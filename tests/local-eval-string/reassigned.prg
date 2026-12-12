PROCEDURE Main() // Local Eval result probes start here.
   LOCAL joiner := {| a, b | a + b }
   ? Eval(joiner, "x", "y")
   joiner := {| a, b | a + b + "later" }
   ? Eval(joiner, "p", "q")
   RETURN
