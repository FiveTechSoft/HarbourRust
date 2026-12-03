#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin(-1)
      ? 5, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 5, "ERR"
   END SEQUENCE
RETURN
