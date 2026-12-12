PROCEDURE Main() // Count live owners after repeated recovery.
   Exercise()
#ifdef NATIVE_BALANCE
   ? hb_memcheck()
#endif
   RETURN

STATIC PROCEDURE Exercise()
   LOCAL cells := { "stable" }
   LOCAL idx, caught := 0
   FOR idx := 1 TO 100
      BEGIN SEQUENCE
         cells := { "completed", SubStr(Replicate("x", 20), StopCount()) }
      RECOVER
         caught++
      END SEQUENCE
   NEXT
   ? caught, cells[1]
   RETURN

STATIC FUNCTION StopCount()
   Break(7)
   RETURN 2

STATIC FUNCTION StopText()
   Break(7)
   RETURN "ignored"
