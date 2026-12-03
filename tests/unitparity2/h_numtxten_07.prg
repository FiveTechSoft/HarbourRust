#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten(12)
      ? 7, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 7, "ERR"
   END SEQUENCE
RETURN
