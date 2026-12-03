#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin(.T., .F.)
      ? 21, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 21, "ERR"
   END SEQUENCE
RETURN
