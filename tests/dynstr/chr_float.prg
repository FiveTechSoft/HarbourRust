FUNCTION Main()
   LOCAL x0 := 65.7
   LOCAL x1 := 65.2
   LOCAL x2 := -1.5
   LOCAL x3 := 256.9
   LOCAL x4 := 255.99
   LOCAL x5 := -0.5
   LOCAL x6 := 321.5
   LOCAL x7 := -255.5
   LOCAL x8 := 10000000000.5
   LOCAL x9 := 2147483647.5
   LOCAL x10 := 4294967297.9
   LOCAL x11 := -3000000000.5
   LOCAL h := 7 / 2
   ? Asc( Chr( x0 ) )
   ? Asc( Chr( x1 ) )
   ? Asc( Chr( x2 ) )
   ? Asc( Chr( x3 ) )
   ? Asc( Chr( x4 ) )
   ? Asc( Chr( x5 ) )
   ? Asc( Chr( x6 ) )
   ? Asc( Chr( x7 ) )
   ? Asc( Chr( x8 ) )
   ? Asc( Chr( x9 ) )
   ? Asc( Chr( x10 ) )
   ? Asc( Chr( x11 ) )
   ? Asc( Chr( h + 62 ) ), Len( Chr( h ) )
   RETURN NIL
