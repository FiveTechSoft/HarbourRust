#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(7, 0)
      ? 8, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 8, "ERR"
   END SEQUENCE
RETURN
