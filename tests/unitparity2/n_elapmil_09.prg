#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(1000000, 999999)
      ? 9, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 9, "ERR"
   END SEQUENCE
RETURN
