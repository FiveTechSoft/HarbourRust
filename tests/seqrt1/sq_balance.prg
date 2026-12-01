FUNCTION At3(a, k)
RETURN a[k]
FUNCTION Main()
   LOCAL a := {1,2,3}, k := 9, i, n := 0, m := 0
   FOR i := 1 TO 600
      BEGIN SEQUENCE WITH {|x| Break(x)}
         BEGIN SEQUENCE
            At3(a, k)
         RECOVER
            n++
         END SEQUENCE
      RECOVER
         m++
      END SEQUENCE
   NEXT
   BEGIN SEQUENCE WITH {|x| Break(x)}
      At3(a, k)
   RECOVER
      m++
   END SEQUENCE
   QOut(n, m)
RETURN NIL
