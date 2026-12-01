PROCEDURE Main()
   LOCAL s := "xy"
   LOCAL n := 3
   DevOut( s + "z" )
   DispOut( n * 2 )
   DispOutAt( n, n, s )
   ? Row(), Col()
   ? PRow(), PCol()
RETURN
