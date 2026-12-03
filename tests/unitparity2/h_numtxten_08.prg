#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten(100)
      ? 8, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 8, "ERR"
   END SEQUENCE
RETURN
