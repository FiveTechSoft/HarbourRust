#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin(.F.)
      ? 20, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 20, "ERR"
   END SEQUENCE
RETURN
