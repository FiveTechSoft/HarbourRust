#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin("FF")
      ? 23, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 23, "ERR"
   END SEQUENCE
RETURN
