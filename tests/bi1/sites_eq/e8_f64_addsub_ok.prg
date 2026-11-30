// FD2e-a3: + and - on the F64 route in a float program; results below 2^53 stay exact, both routes, negatives, a loop for the stack
FUNCTION Id( x )
RETURN x
FUNCTION Deep( n, acc )
   IF n == 0
      RETURN acc
   ENDIF
RETURN Deep( n - 1, acc + 1 )
PROCEDURE Main()
   LOCAL y := 4000000000000001, z := -4000000000000001, w := 9007199254740991, t, v, i, s := Id( 0 )
   v := Id( 0.5 );  ? v
   // generic route (rhs is a call)
   t := y + Id( 3 );  ? t
   t := y - Id( 2 );  ? t
   t := z + Id( 3 );  ? t
   t := z - Id( 2 );  ? t
   t := w - Id( 1 );  ? t
   // fast route (rhs is a variable)
   t := Id( 3 ) + y;  ? t
   t := Id( 2 ) - y;  ? t
   t := Id( 3 ) + z;  ? t
   t := Id( 2 ) - z;  ? t
   // mixed with a real double (dec > 0 is never touched)
   t := y + Id( 0.5 );  ? t
   t := Id( 0.25 ) - z;  ? t
   // stack balance on the generic route: many iterations and a deep recursion
   FOR i := 1 TO 20000
      s := s + Id( 1 ) + Id( 2 )
   NEXT
   ? s
   ? Deep( 200, 0 )
RETURN
