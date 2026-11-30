PROCEDURE Main()
   LOCAL a := Replicate("a", 4096), b := Replicate("b", 4096), c := "b", w := 65535
   ? StrDiff(a, b, w, w, w)
   ? StrDiff(a, c, w, w, w)
   ? StrDiff(c, a, w, w, w)
   ? StrDiff(a, a, w, w, w)
   ? StrDiff(a, b)
   ? StrDiff("abcd", "wxyz", w, w, w), StrDiff("abcd", "wxyz", 0, 0, 0), StrDiff("abcd", "a", 1, w), StrDiff("a", "abcd", 1, 1, w)
RETURN
