PROCEDURE Main()
   LOCAL s := "", q := "", r := "", t := "", m := .F.
   LOCAL n := 0, g := 0, c := 0, w := 0
   FOR c := 1 TO 7
      IF c == 1
         s := "xabyabzab"
         q := "ab"
         r := "Q"
      ELSEIF c == 2
         s := "aaaaaa"
         q := "aa"
         r := "bbb"
      ELSEIF c == 3
         s := "abcabcabc"
         q := "abc"
         r := ""
      ELSEIF c == 4
         s := "hello world"
         q := "o"
         r := "00"
      ELSEIF c == 5
         s := "ab"
         q := "abc"
         r := "Z"
      ELSEIF c == 6
         s := ""
         q := "a"
         r := "Z"
      ELSE
         s := "abab"
         q := ""
         r := "Z"
      ENDIF
      FOR w := 0 TO 1
         IF w == 0
            m := .F.
         ELSE
            m := .T.
         ENDIF
         FOR n := -2 TO 5
            FOR g := -1 TO 10
               t := AtRepl(q, s, r, n, m, g)
               ? c, w, n, g, "[" + t + "]"
            NEXT
         NEXT
      NEXT
      ? "[" + AtRepl(q, s, r) + "]", "[" + AtRepl(q, s, r, NIL) + "]", "[" + AtRepl(q, s, r, 2) + "]"
      ? "[" + AtRepl(q, s, r, NIL, m) + "]", "[" + AtRepl(q, s, r, NIL, NIL, 1) + "]", "[" + AtRepl(q, s, r, 1, NIL, 2) + "]"
   NEXT
   ? "[" + AtRepl("ab", "xabyabzab", "Q") + "]"
RETURN
