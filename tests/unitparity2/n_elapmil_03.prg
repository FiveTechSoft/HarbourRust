#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(12, 18)
      ? 3, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 3, "ERR"
   END SEQUENCE
RETURN
