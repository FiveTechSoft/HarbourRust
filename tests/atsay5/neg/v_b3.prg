PROCEDURE Main()
   @ 3,0 SAY "a"
   SetPos( 10, 0 )
   BEGIN SEQUENCE
      Eval( {|| Break( 1 ) } )
   RECOVER
      @ 12,0 SAY "r"
   END SEQUENCE
RETURN
