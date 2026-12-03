#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten("FF")
      ? 23, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 23, "ERR"
   END SEQUENCE
RETURN
