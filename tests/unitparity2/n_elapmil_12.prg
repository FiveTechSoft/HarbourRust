#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(5, "x")
      ? 12, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 12, "ERR"
   END SEQUENCE
RETURN
