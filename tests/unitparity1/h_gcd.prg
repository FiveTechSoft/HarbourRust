#include "gcd.prg"
PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(0, 0)
      ? 1, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 1, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(1, 2)
      ? 2, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 2, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(12, 18)
      ? 3, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 3, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(100, 75)
      ? 4, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 4, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(17, 5)
      ? 5, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 5, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(-4, 6)
      ? 6, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 6, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(0, 5)
      ? 7, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 7, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(7, 0)
      ? 8, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 8, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(1000000, 999999)
      ? 9, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 9, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(2.5, 1.5)
      ? 10, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 10, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd("A", "B")
      ? 11, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 11, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(5, "x")
      ? 12, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 12, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(NIL, 1)
      ? 13, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 13, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(1, NIL)
      ? 14, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 14, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(NIL, NIL)
      ? 15, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 15, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd("10:00", "11:30")
      ? 16, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 16, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd("23:00", "01:00")
      ? 17, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 17, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd("00:00", "00:00")
      ? 18, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 18, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd("12:30", "12:15")
      ? 19, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 19, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd("abc", "abd")
      ? 20, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 20, "ERR"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|x| Break(x)}
      r := ft_gcd(.T., .F.)
      ? 21, ValType(r), IIF(ValType(r) $ "CNLD", r, "-")
   RECOVER
      ? 21, "ERR"
   END SEQUENCE
RETURN
