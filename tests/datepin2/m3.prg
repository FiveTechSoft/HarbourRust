PROCEDURE Main()
   ? SpanPlusOne( 0d20261206 )
   RETURN
FUNCTION SpanPlusOne( day )
   LOCAL n
   IF day == NIL
      day := Date()
   ENDIF
   n := day - day + 1
   RETURN n
