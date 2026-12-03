#include "dectobin.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_dec2bin("AB")
      ? 16, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 16, "ERR"
   END SEQUENCE
RETURN
