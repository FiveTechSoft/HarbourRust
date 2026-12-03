#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin(.T.)
      ? 19, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 19, "ERR"
   END SEQUENCE
RETURN
