#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(NIL, NIL)
      ? 15, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 15, "ERR"
   END SEQUENCE
RETURN
