#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten("ff")
      ? 24, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 24, "ERR"
   END SEQUENCE
RETURN
