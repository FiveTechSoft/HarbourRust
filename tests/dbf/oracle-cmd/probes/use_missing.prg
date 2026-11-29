FUNCTION Main()
   LOCAL e
   BEGIN SEQUENCE WITH {|x| Break(x)}
      USE nosuchfile
   RECOVER USING e
      ? "ERR", e:genCode, e:subSystem, e:description
   END SEQUENCE
   ? Used(), Alias()
RETURN NIL
