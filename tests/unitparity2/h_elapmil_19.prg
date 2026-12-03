#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin("12:30", "12:15")
      ? 19, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 19, "ERR"
   END SEQUENCE
RETURN
