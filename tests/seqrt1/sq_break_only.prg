FUNCTION Main()
   LOCAL z := 0, a := {1,2,3}, c := "a", n := NIL
   QOut("start")
   BEGIN SEQUENCE
      Break(1)
      QOut("after")
   RECOVER
      QOut("rec")
   END SEQUENCE
   QOut("end")
RETURN NIL
