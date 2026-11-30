PROCEDURE Main()
   LOCAL i, s := "", k, r
   FOR i := 0 TO 255
      IF NumToken("a" + Chr(i) + "b") == 2
         s += hb_ntos(i) + " "
      ENDIF
   NEXT
   ? "DEFAULT DELIMS:", s
   ? "L1", NumToken(",a", ",", 1), NumToken("a,", ",", 1), NumToken(",a,", ",", 1), NumToken(",,a", ",", 1), NumToken("a,,", ",", 1), NumToken(",", ",", 1), NumToken(",,", ",", 1)
   ? "L2", NumToken(",a", ",", 2), NumToken("a,", ",", 2), NumToken(",,a", ",", 2), NumToken(",,,a", ",", 2), NumToken("a,,,", ",", 2), NumToken(",,", ",", 2), NumToken(",,,", ",", 2)
   ? "K1", NumToken("a,b", ",", 1), NumToken("a,,b", ",", 1), NumToken("a,,,b", ",", 1), NumToken("a,,,,b", ",", 1), NumToken("a,,,,,b", ",", 1)
   ? "K2", NumToken("a,b", ",", 2), NumToken("a,,b", ",", 2), NumToken("a,,,b", ",", 2), NumToken("a,,,,b", ",", 2), NumToken("a,,,,,b", ",", 2)
   ? "K3", NumToken("a,b", ",", 3), NumToken("a,,b", ",", 3), NumToken("a,,,b", ",", 3), NumToken("a,,,,b", ",", 3), NumToken("a,,,,,b", ",", 3)
   ? "K0", NumToken("a,b", ",", 0), NumToken("a,,b", ",", 0), NumToken("a,,,b", ",", 0), NumToken("a,,,,b", ",", 0), NumToken("a,,,,,b", ",", 0)
   ? "KN", NumToken("a,b", ","), NumToken("a,,b", ","), NumToken("a,,,b", ","), NumToken("a,,,,b", ","), NumToken("a,,,,,b", ",")
   ? "M", NumToken("a,b;c", ",;", 1), NumToken("a,;b", ",;", 1), NumToken("a,;b", ",;", 2), NumToken("a,;;b", ",;", 2), NumToken("a;,b,", ",;", 1)
   ? "N", NumToken("a,b", ",", -1), NumToken("a,,b", ",", -1), NumToken("a,,,b", ",", -5)
   ? "O", NumToken("ab", ",", 1), NumToken("", ",", 1), NumToken(",,,,", ",", 1), NumToken("a", ",", 1), NumToken("a,,,,,,,,,,,,,,,b", ",", 7), NumToken("a,,,,,,,,,,,,,,,b", ",", 20)
   ? "A", NumToken(""), NumToken("a"), NumToken("a b"), NumToken("a b c"), NumToken(" a b "), NumToken("a  b"), NumToken("   ")
   ? "B", NumToken("a,b;c", ",;"), NumToken("a,b;c", ","), NumToken("a,,b", ","), NumToken(",a,b,", ","), NumToken(",,,", ","), NumToken("abc", "")
   ? "C", NumToken("a b c", " ", 1), NumToken("a b c", " ", 2), NumToken("a b c", " ", 3), NumToken("a  b  c", " ", 2), NumToken("a  b  c", " ", 1), NumToken("a b c", " ", 0)
   ? "D", NumToken("one" + Chr(9) + "two" + Chr(10) + "three"), NumToken("a.b-c_d"), NumToken("a!b?c"), NumToken("a" + Chr(0) + "b"), NumToken("a:b;c,d(e)f")
   ? "E", NumToken("a b c d e f g", " "), NumToken("hello world this is a test"), NumToken("x" + Chr(255) + "y", Chr(255)), NumToken("aXbXc", "X"), NumToken("aXbxc", "X")
   ? "F", NumToken(NIL), NumToken("a b", NIL), NumToken("a b", NIL, NIL), NumToken("a b c", " ", NIL)
   ? "G", NumToken("a b c", "", 1), NumToken("a b", " ", 5), NumToken("abc", "abc"), NumToken("ab cd", "ab"), NumToken("a  b", " ", 2), NumToken("a   b", " ", 2), NumToken("a  b", " ", 3)
   ? "H", NumToken(Replicate("a ", 1000)), NumToken(Replicate("ab", 5000)), NumToken(Replicate(" ", 70000) + "a")
   FOR k := 1 TO 4
      r := NumToken("a,,,,b,,c", ",", k)
      s := hb_ntos(r) + " " + hb_ntos(NumToken("x" + Replicate(",", k + 2) + "y", ",", k))
      ? "V", k, s
   NEXT
RETURN
