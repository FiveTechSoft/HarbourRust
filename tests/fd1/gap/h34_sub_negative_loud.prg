FUNCTION Id( x )
RETURN x
PROCEDURE Main()
   LOCAL z := -9007199254740993, t, v
   v := Id( 0.5 )
   ? "before"
   t := z - Id( 2 )
   ? t
RETURN
