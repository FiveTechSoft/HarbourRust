// FD2e-a1: a float live in a register/slot while a guarded big int*int runs; the big product cancels so the result is small
FUNCTION Id( x )
RETURN x
PROCEDURE Main()
   LOCAL y := 4000000000000001, x := 3, f := 0.5, g := Val( "1.25" ), v, i
   v := f + ( y * x - y * x );  ? v
   v := ( y * x - y * x ) + f;  ? v
   v := f * ( y * x - y * x + 2 );  ? v
   v := g + f + ( y * 3 - y * 3 );  ? v
   v := ( g * f ) + ( y * Id( 3 ) - y * Id( 3 ) ) + ( g - f );  ? v
   v := f + g * ( y * x - y * x + 4 ) - f;  ? v
   FOR i := 1 TO 2
      v := f * i + ( y * x - y * x ) + g;  ? v
   NEXT
RETURN
