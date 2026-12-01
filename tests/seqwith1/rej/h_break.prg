FUNCTION Main()
   LOCAL z := 0
   BEGIN SEQUENCE WITH {|e| QOut("H", e:description), Break(e) }
      QOut(1 / z)
      QOut("after")
   RECOVER
      QOut("rec")
   END SEQUENCE
   QOut("end")
RETURN NIL
