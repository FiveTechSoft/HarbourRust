FUNCTION Main()
   LOCAL a := {1}, e, k := 7
   BEGIN SEQUENCE
      BEGIN SEQUENCE
         Break("b1")
      RECOVER USING e
         QOut("in", e)
         Break("b2")
      END SEQUENCE
      QOut("skipped")
   RECOVER USING e
      QOut("out", e)
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      BEGIN SEQUENCE
         QOut(a[k])
      RECOVER
         QOut("plain-rec")
      END SEQUENCE
   RECOVER
      QOut("try-catch")
   END SEQUENCE
   QOut("end")
RETURN NIL
