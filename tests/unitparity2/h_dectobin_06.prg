#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin(5)
      ? 6, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 6, "ERR"
   END SEQUENCE
RETURN
