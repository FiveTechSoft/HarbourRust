#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(2.5, 1.5)
      ? 10, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 10, "ERR"
   END SEQUENCE
RETURN
