FUNCTION Main()
   BEGIN SEQUENCE WITH {|e| Break(e)}
      QOut("fine")
   END SEQUENCE
   QOut("end")
RETURN NIL
