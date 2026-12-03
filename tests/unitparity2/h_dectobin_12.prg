#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin(1000000)
      ? 12, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 12, "ERR"
   END SEQUENCE
RETURN
