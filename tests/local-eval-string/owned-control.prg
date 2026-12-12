PROCEDURE Main() // Local Eval result probes start here.
   HoldTwo()
#ifdef NATIVE_BALANCE
   ? hb_memcheck()
#endif
   RETURN

STATIC PROCEDURE HoldTwo()
   LOCAL joiner := {| left, right | left + ":" + right }
   LOCAL first := Eval(joiner, "alive", "one")
   LOCAL second := Eval(joiner, "", "second")
   Eval(joiner, "ignore", "third")
   ? second
   ? first
   ? Eval(joiner, "again", "last")
   RETURN
