#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten(NIL)
      ? 2, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 2, "ERR"
   END SEQUENCE
RETURN
