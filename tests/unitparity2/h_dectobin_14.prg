#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin(-2.5)
      ? 14, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 14, "ERR"
   END SEQUENCE
RETURN
