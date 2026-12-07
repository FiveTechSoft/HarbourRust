PROCEDURE Main()
   dbCreate( "t1", { { "NAME", "C", 5, 0 }, { "QTY", "N", 4, 0 }, { "PRICE", "N", 8, 2 }, { "OK", "L", 1, 0 }, { "DAY", "D", 8, 0 } } )
   ? File( "t1.dbf" )
RETURN
