#include "elapmil.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_elapmin("00:00", "00:00")
      ? 18, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 18, "ERR"
   END SEQUENCE
RETURN
