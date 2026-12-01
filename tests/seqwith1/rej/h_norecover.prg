FUNCTION Main()
   LOCAL z := 0
   BEGIN SEQUENCE WITH {|e| QOut("H"), Break(e) }
      QOut(1 / z)
   END SEQUENCE
   QOut("end")
RETURN NIL
