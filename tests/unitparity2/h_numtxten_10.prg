#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten(65535)
      ? 10, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 10, "ERR"
   END SEQUENCE
RETURN
