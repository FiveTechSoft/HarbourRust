FUNCTION Boom(a, k)
   BEGIN SEQUENCE
      QOut(a[k])
   RECOVER
      QOut("boom-rec")
   END SEQUENCE
   QOut("boom-after")
RETURN 1
FUNCTION Main()
   LOCAL a := {1}
   BEGIN SEQUENCE WITH {|x| Break(x)}
      Boom(a, 9)
      QOut("main-after")
   RECOVER
      QOut("main-catch")
   END SEQUENCE
   QOut("end")
RETURN NIL
