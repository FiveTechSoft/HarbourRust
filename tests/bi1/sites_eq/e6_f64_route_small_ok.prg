FUNCTION Id( x )
RETURN x
PROCEDURE Main()
   LOCAL y := 40000001, t, f := 0.5, v
   t := y * Id( 3 );  ? t
   t := y * Id( 300000 );  ? t
   v := Id( 0.5 );  ? v
   v := y * Id( 4000000000.5 );  ? v
   v := y * Id( 0.25 ) * 1000000000;  ? v
RETURN
