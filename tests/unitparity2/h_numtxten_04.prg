#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten(1)
      ? 4, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 4, "ERR"
   END SEQUENCE
RETURN
