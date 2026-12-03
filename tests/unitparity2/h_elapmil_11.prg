#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin("A", "B")
      ? 11, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 11, "ERR"
   END SEQUENCE
RETURN
