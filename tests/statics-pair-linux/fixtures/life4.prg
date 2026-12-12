STATIC s
PROCEDURE Main() // STATIC lifetime and compilation-unit probe
   LOCAL i
   FOR i := 1 TO 20000
      IF i % 2 == 0
         s := "abcd"
      ELSE
         s := "ab"
      ENDIF
   NEXT
   ? ValType( s ), Len( s ), "[" + s + "]"
   RETURN
