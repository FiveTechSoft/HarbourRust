PROCEDURE Main()
   dbCreate( "t2.dbf", { { "name", "c", 3, 0 }, { "d", "D", 10, 0 }, { "L", "L", 4, 0 }, { "n", "N", 5, 3 } } )
   dbCreate( "T3", { { "A", "C", 300, 0 } } )
RETURN
