#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin("23:00", "01:00")
      ? 17, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 17, "ERR"
   END SEQUENCE
RETURN
