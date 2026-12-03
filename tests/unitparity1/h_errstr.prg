#include "errstr.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := hb_sqlite3_errstr_short()
      ? 1, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 1, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := hb_sqlite3_errstr_short(0)
      ? 2, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 2, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := hb_sqlite3_errstr_short(1)
      ? 3, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 3, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := hb_sqlite3_errstr_short(5)
      ? 4, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 4, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := hb_sqlite3_errstr_short(100)
      ? 5, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 5, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := hb_sqlite3_errstr_short("x")
      ? 6, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 6, "ERR"
   END SEQUENCE
RETURN
