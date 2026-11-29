FUNCTION Main()
   LOCAL e
   USE people READONLY
   GO 2
   BEGIN SEQUENCE WITH {|x| Break(x)}
      REPLACE qty WITH 5
   RECOVER USING e
      ? "ERR", e:genCode, e:subSystem, e:description, e:subCode
   END SEQUENCE
   ? qty
   USE people
   REPLACE qty WITH 5
   ? qty
   USE
RETURN NIL
