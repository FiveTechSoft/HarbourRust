FUNCTION Id( x )
RETURN x
PROCEDURE Main()
   LOCAL z := -4000000000000001, t, v
   v := Id( 0.5 )
   ? "before"
   t := z * Id( 3 )
   ? t
RETURN
