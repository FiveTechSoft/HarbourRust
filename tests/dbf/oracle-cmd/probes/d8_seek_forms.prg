FUNCTION Main()
   LOCAL k := "golf"
   USE ordsrc NEW
   SET INDEX TO ordsrc_n
   SEEK "echo"
   ? Found(), RecNo(), Eof(), Name
   SEEK "zzz"
   ? Found(), RecNo(), Eof()
   SEEK "ec"
   ? Found(), RecNo(), Name
   SEEK k
   ? Found(), RecNo(), Name
   SEEK Left(k, 2) + "lf"
   ? Found(), RecNo()
   SEEK "f" SOFTSEEK
   ? Found(), RecNo(), Eof(), Name
   SEEK "zzz" SOFTSEEK
   ? Found(), RecNo(), Eof()
   SEEK "delta"
   ? Found(), RecNo(), Deleted()
   SEEK ""
   ? Found(), RecNo(), Eof()
   CLOSE
RETURN NIL
