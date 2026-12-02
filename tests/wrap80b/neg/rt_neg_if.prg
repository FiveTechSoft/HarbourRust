PROCEDURE Main()
LOCAL x := 1
   ? "a"
   ? "b"
   CLS
   IF x == 1
      RETURN F()
   ENDIF
   ? "t"
   RETURN 0

FUNCTION F()
   ?
   RETURN 1
