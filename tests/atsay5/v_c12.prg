PROCEDURE Main()
   SetPos( 5, 7 )
   @ 2,3 SAY Str( Row(), 2 ) + "," + Str( Col(), 2 )
   @ 4,0 SAY Row()
   ?? Col()
RETURN
