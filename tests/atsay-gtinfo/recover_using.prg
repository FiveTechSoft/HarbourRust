FUNCTION Main()
   LOCAL e
   ? "start", MaxRow()
   BEGIN SEQUENCE
      Deep( 3 )
      ? "not reached"
   RECOVER USING e
      ? "recovered", e
   END SEQUENCE
   ? "after"
   RETURN NIL
FUNCTION Deep( n )
   ? "deep", n
   IF n == 0
      BREAK "boom"
   ENDIF
   Deep( n - 1 )
   RETURN NIL
