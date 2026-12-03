#include "sleep.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_sleep()
      ? 1, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 1, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_sleep(0)
      ? 2, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 2, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_sleep(0, 0)
      ? 3, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 3, "ERR"
   END SEQUENCE
RETURN
