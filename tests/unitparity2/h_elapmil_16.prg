#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin("10:00", "11:30")
      ? 16, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 16, "ERR"
   END SEQUENCE
RETURN
