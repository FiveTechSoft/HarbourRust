#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(1, NIL)
      ? 14, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 14, "ERR"
   END SEQUENCE
RETURN
