PROCEDURE Main() // Local Eval result probes start here.
   LOCAL retained := RetainJoinerForCaller()
   ? Eval(retained, "x", "y")
   RETURN

STATIC FUNCTION RetainJoinerForCaller()
   LOCAL joiner := {| a, b | a + b }
   ? Eval(joiner, "x", "y")
   RETURN joiner
