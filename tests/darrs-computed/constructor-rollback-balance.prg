PROCEDURE Main() // Recover repeatedly and check the number of live owners.
   Worker()
#ifdef NATIVE_BALANCE
   ? hb_memcheck()
#endif
   RETURN

STATIC PROCEDURE Worker()
   LOCAL cells := { "old", "keep" }
   LOCAL iter, caught := 0
   FOR iter := 1 TO 1000
      BEGIN SEQUENCE
         cells := { Replicate(Chr(0), 40), CutOff(), "never" }
      RECOVER
         caught++
      END SEQUENCE
   NEXT
   ? caught, cells[1], cells[2]
   RETURN

STATIC FUNCTION CutOff()
   Break(5)
   RETURN "unused"
