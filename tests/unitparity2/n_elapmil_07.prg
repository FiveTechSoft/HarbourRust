#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(0, 5)
      ? 7, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 7, "ERR"
   END SEQUENCE
RETURN
