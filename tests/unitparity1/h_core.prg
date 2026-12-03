#include "core.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := hbtpl_mypublicfunction()
      ? 1, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 1, "ERR"
   END SEQUENCE
RETURN
