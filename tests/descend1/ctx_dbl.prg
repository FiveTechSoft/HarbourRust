PROCEDURE Main()
   LOCAL a := 1234567890123, h := 1234567890, x := 1.5
   ? h * 1.5
   ? a * 1.5
   ? -(h * 1.5)
   ? x * 1000000000
   ? x * 10000000000
   ? Val( "1234567890" ) * 1.0
   ? Descend( h )
   ? Descend( x * 1000000000 )
   ? Descend( 123456789 )
   ? Descend( 1234567890 )
   ? Descend( 12345.5 )
   ? Descend( 123456789.5 )
   ? Descend( 1234567890.5 )
   ? Descend( -1234567890 )
RETURN
