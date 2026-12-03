#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin("1010")
      ? 22, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 22, "ERR"
   END SEQUENCE
RETURN
