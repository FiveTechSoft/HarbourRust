#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten(0)
      ? 3, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 3, "ERR"
   END SEQUENCE
RETURN
