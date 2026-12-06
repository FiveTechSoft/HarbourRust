PROCEDURE Main()
   LOCAL s, d, w, n, k
   FOR k := 1 TO 3
   IF k == 1
      s := ".,.This.,.is"; d := ".,!"; w := 1
   ELSEIF k == 2
      s := ".,.This"; d := ".,!"; w := 0
   ELSE
      s := "..;This.,x"; d := ".;"; w := 2
   ENDIF
   FOR n := 1 TO 5
      ? k, n, "[" + Token(s, d, n, w) + "]", "[" + TokenSep() + "]", "[" + TokenSep(.T.) + "]", AtToken(s, d, n, w)
   NEXT
   NEXT
RETURN
