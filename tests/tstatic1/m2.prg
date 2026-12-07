PROCEDURE Main()
   ? Acc( "a" )
   ? Acc( "b" )
RETURN
FUNCTION Acc( piece )
   THREAD STATIC bag := ""
   bag := bag + piece
RETURN bag
