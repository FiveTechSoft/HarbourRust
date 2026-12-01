FUNCTION Main()
   LOCAL z := 0
   BEGIN SEQUENCE WITH {|e| QOut("H"), Break(e) }
      QOut("fine")
   RECOVER
      QOut("rec")
   END SEQUENCE
   QOut("end")
RETURN NIL
