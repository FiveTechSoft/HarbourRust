FUNCTION Thrower()
   Break("from-func")
RETURN 1
FUNCTION Main()
   LOCAL e, i, n := 0
   FOR i := 1 TO 300
      BEGIN SEQUENCE
         Thrower()
      RECOVER USING e
         n++
      END SEQUENCE
   NEXT
   QOut(n, e)
   BEGIN SEQUENCE
      QOut("no break")
   END SEQUENCE
   QOut("end")
RETURN NIL
