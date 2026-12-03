#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten({})
      ? 21, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 21, "ERR"
   END SEQUENCE
RETURN
