#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten("10")
      ? 17, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 17, "ERR"
   END SEQUENCE
RETURN
