FUNCTION At3(a, k)
RETURN a[k]
FUNCTION Main()
   LOCAL a := {1,2,3}
   QOut("start")
   BEGIN SEQUENCE
      QOut(At3(a, 5))
   RECOVER
      QOut("rec")
   END SEQUENCE
   QOut("end")
RETURN NIL
