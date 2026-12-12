PROCEDURE Main() // Repeated reassignment releases the previous array.
   RepeatWrites()
#ifdef NATIVE_BALANCE
   ? hb_memcheck()
#endif
   RETURN

STATIC PROCEDURE RepeatWrites()
   LOCAL values := { "initial" }
   LOCAL iter
   FOR iter := 1 TO 1000
      values := { "keep", Replicate(Chr(0), 9), Replicate("", 4), Replicate("q", 7) }
   NEXT
   ? Len(values), Len(values[2]), Len(values[3]), values[4]
   RETURN
