#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin(255)
      ? 9, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 9, "ERR"
   END SEQUENCE
RETURN
