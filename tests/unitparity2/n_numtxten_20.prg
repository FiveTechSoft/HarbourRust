#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten(.F.)
      ? 20, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 20, "ERR"
   END SEQUENCE
RETURN
