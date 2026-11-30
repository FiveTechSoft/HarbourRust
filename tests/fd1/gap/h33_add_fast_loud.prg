FUNCTION Id( x )
RETURN x
PROCEDURE Main()
   LOCAL z := 9007199254740993, t, v
   v := Id( 0.5 )
   ? "before"
   t := Id( 2 ) + z
   ? t
RETURN
