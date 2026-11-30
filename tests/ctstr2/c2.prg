PROCEDURE Main()
   LOCAL s := "hello world"
   LOCAL t, u := "", i, n := 0
   ? "[" + CharList("hello world") + "]", "[" + CharList("") + "]", "[" + CharList("aabbcc") + "]", "[" + CharList("zyxzyx") + "]"
   ? "[" + CharList(s) + "]", Len(CharList(s)), CharList(s) == "helo wrd"
   ? Len(CharList(Replicate("a", 5000) + "b" + Chr(0) + Chr(255) + Chr(0)))
   t := CharList("ab" + Chr(255) + Chr(0) + "b" + Chr(255))
   ? Len(t), Asc(Left(t, 1)), Asc(SubStr(t, 3, 1)), Asc(Right(t, 1))
   FOR i := 0 TO 255
      u += Chr(i)
   NEXT
   ? Len(CharList(u)), Len(CharList(u + u)), CharList(u + u) == u
   ? Len(CharList(Replicate(u, 40) + "xyz")), CharList(Replicate("q", 100000)) == "q"
   FOR i := 1 TO 3
      n += Len(CharList(Replicate("ab", i) + "c"))
   NEXT
   ? n, CharList(CharList("abcabc")) == "abc", CharList("A" + "a" + "A") == "Aa"
   ? "[" + CharList(Space(3)) + "]", Len(CharList(Space(3)))
   ? CharList("x") + CharList("y") + "|" + Left(CharList("pq"), 1)
   ? Len(CharList(NIL)), "[" + CharList(NIL) + "]", CharList(NIL) == ""
RETURN
