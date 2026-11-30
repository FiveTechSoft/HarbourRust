PROCEDURE Main()
   LOCAL c := "AB" + Chr(0) + Chr(255) + Chr(128)
   LOCAL n := 0
   LOCAL i
   ? AsciiSum("ABC"), AsciiSum(""), AsciiSum("a"), AsciiSum(c), AsciiSum(Replicate(Chr(255), 100000))
   ? AsciiSum(Replicate("A", 70000)), AsciiSum(Chr(0))
   n := AsciiSum("x")
   ? ValType(n)
   FOR i := 1 TO 3
      n += AsciiSum(Replicate("z", i))
   NEXT
   ? n
   ? Asc(CharNot("A")), Asc(CharNot(Chr(0))), Asc(CharNot(Chr(255))), Len(CharNot(c)), Len(CharNot(""))
   ? Asc(SubStr(CharNot(c), 1, 1)), Asc(SubStr(CharNot(c), 3, 1)), Asc(SubStr(CharNot(c), 4, 1)), Asc(SubStr(CharNot(c), 5, 1))
   ? CharNot(CharNot("hello")) == "hello", CharNot("") == "", Len(CharNot(Replicate("q", 100000)))
   ? CharNot("ab") + "|", "|" + CharNot(Chr(190) + Chr(158))
   ? AsciiSum(NIL), AsciiSum(NIL) + 1
   ? AsciiSum("xy") + AsciiSum("z"), AsciiSum(CharNot("a")), AsciiSum(CharNot("")), AsciiSum(Left("hello", 2) + "!")
   ? Len(CharNot(Space(0))), CharNot(CharNot(c)) == c, CharNot(c) == c
RETURN
