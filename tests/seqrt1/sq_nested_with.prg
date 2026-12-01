FUNCTION Main()
   LOCAL a := {1,2,3}, e, k := 5
   QOut("start")
   BEGIN SEQUENCE WITH {|x| Break(x)}
      BEGIN SEQUENCE
         QOut(a[k])
         QOut("inner-after")
      RECOVER
         QOut("inner-rec")
      END SEQUENCE
      QOut("mid-after")
   RECOVER USING e
      QOut("outer-rec")
   END SEQUENCE
   QOut("end")
RETURN NIL
