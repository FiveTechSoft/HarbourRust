#include "byt2hex.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_byt2hex()
      ? 1, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 1, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_byt2hex("A")
      ? 2, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 2, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_byt2hex("AB")
      ? 3, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 3, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_byt2hex(65)
      ? 4, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 4, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_byt2hex(NIL)
      ? 5, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 5, "ERR"
   END SEQUENCE
RETURN
