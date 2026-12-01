FUNCTION Main()
   LOCAL a := {1,2,3}, k := 5
   QOut("start")
   BEGIN SEQUENCE
      QOut(a[k])
      QOut("after")
   RECOVER
      QOut("rec")
   END SEQUENCE
   QOut("end")
RETURN NIL
