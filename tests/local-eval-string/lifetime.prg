PROCEDURE Main() // Local Eval result probes start here.
   DoWork()
#ifdef NATIVE_BALANCE
   ? hb_memcheck()
#endif
   RETURN

STATIC PROCEDURE DoWork()
   LOCAL compose := {| a, b | a + b }
   LOCAL idx, total := 0
   FOR idx := 1 TO 1000
      Eval(compose, "discard", " me")
      total += Len(Eval(compose, "read", " me"))
   NEXT
   ? total
   ? Eval(compose, "", "")
   ? Len(Eval(compose, "", "x"))
   RETURN
