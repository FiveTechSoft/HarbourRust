#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin(65535)
      ? 10, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 10, "ERR"
   END SEQUENCE
RETURN
