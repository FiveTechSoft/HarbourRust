#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten(3.14)
      ? 13, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 13, "ERR"
   END SEQUENCE
RETURN
