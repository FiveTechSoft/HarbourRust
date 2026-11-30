FUNCTION Id( x )
RETURN x
PROCEDURE Main()
   LOCAL y := 4000000000000001, t, v
   t := y * Id( 3 );  ? t
   v := Id( 0.5 );  ? v
RETURN
