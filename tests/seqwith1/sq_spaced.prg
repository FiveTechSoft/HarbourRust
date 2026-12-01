FUNCTION Main()
   BEGIN SEQUENCE WITH {| q | Break( q ) }
      Break(3)
      QOut("after")
   RECOVER USING x
      QOut("rec", x)
   END SEQUENCE
   QOut("end")
RETURN NIL
