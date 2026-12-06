FUNCTION Main()
   USE ordsrc INDEX ordsrc_n NEW ALIAS pp
   GO TOP
   ? Alias(), Name
   SEEK "kilo"
   ? Found(), RecNo()
   CLOSE
   USE ordsrc NEW INDEX ordsrc_n READONLY
   GO BOTTOM
   ? Name
   CLOSE
   USE ordsrc INDEX ordsrc_n
   GO TOP
   ? Alias(), Name
   USE
RETURN NIL
