#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(100, 75)
      ? 4, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 4, "ERR"
   END SEQUENCE
RETURN
