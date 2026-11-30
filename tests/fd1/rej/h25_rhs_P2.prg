PROCEDURE Main()
   PRIVATE d
   d := iif( .T., 0.5, 2 )
   ? Left( "abcdef", d + 2 )
RETURN
