FUNCTION Main()
   USE ordsrc NEW
   GO TOP
   ? Name
   SET INDEX TO ordsrc_n
   GO TOP
   ? Name
   SKIP
   ? Name
   GO BOTTOM
   ? Name
   SET INDEX TO
   GO TOP
   ? Name
   SET INDEX TO "ordsrc_n"
   SET ORDER TO 0
   GO TOP
   ? Name
   SET ORDER TO 1
   GO TOP
   ? Name
   SET INDEX TO ordsrc_n
   GO TOP
   SKIP
   ? Name
   CLOSE
RETURN NIL
