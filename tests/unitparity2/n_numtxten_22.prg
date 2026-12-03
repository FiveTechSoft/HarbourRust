#include "numtxten.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := numtotxten("1010")
      ? 22, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 22, "ERR"
   END SEQUENCE
RETURN
