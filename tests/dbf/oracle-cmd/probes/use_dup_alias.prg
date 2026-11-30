FUNCTION Main()
   LOCAL e
   USE people ALIAS aa NEW
   BEGIN SEQUENCE WITH {|x| Break(x)}
      USE empty ALIAS aa NEW
   RECOVER USING e
      ? "ERR", e:genCode, e:subSystem, e:description, e:subCode
   END SEQUENCE
   ? Select(), Alias()
   USE empty ALIAS bb
   ? Select(), Alias()
   USE
RETURN NIL
