PROCEDURE Main()
LOCAL k
FOR k := 0 TO 4
  ? "" + "~" + N(k) + "~" + N(NumToken("", ";", k)) + "~" + Token("", ";", 1, k) + "|" + Token("", ";", 2, k) + "|" + Token("", ";", 3, k) + "|" + Token("", ";", 4, k) + "|" + Token("", ";", 0, k) + "~" + N(AtToken("", ";", 0, k)) + "," + N(AtToken("", ";", 1, k)) + "," + N(AtToken("", ";", 2, k)) + "," + N(AtToken("", ";", 3, k)) + "," + N(AtToken("", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a" + "~" + N(k) + "~" + N(NumToken("a", ";", k)) + "~" + Token("a", ";", 1, k) + "|" + Token("a", ";", 2, k) + "|" + Token("a", ";", 3, k) + "|" + Token("a", ";", 4, k) + "|" + Token("a", ";", 0, k) + "~" + N(AtToken("a", ";", 0, k)) + "," + N(AtToken("a", ";", 1, k)) + "," + N(AtToken("a", ";", 2, k)) + "," + N(AtToken("a", ";", 3, k)) + "," + N(AtToken("a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";" + "~" + N(k) + "~" + N(NumToken(";", ";", k)) + "~" + Token(";", ";", 1, k) + "|" + Token(";", ";", 2, k) + "|" + Token(";", ";", 3, k) + "|" + Token(";", ";", 4, k) + "|" + Token(";", ";", 0, k) + "~" + N(AtToken(";", ";", 0, k)) + "," + N(AtToken(";", ";", 1, k)) + "," + N(AtToken(";", ";", 2, k)) + "," + N(AtToken(";", ";", 3, k)) + "," + N(AtToken(";", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa" + "~" + N(k) + "~" + N(NumToken("aa", ";", k)) + "~" + Token("aa", ";", 1, k) + "|" + Token("aa", ";", 2, k) + "|" + Token("aa", ";", 3, k) + "|" + Token("aa", ";", 4, k) + "|" + Token("aa", ";", 0, k) + "~" + N(AtToken("aa", ";", 0, k)) + "," + N(AtToken("aa", ";", 1, k)) + "," + N(AtToken("aa", ";", 2, k)) + "," + N(AtToken("aa", ";", 3, k)) + "," + N(AtToken("aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;" + "~" + N(k) + "~" + N(NumToken("a;", ";", k)) + "~" + Token("a;", ";", 1, k) + "|" + Token("a;", ";", 2, k) + "|" + Token("a;", ";", 3, k) + "|" + Token("a;", ";", 4, k) + "|" + Token("a;", ";", 0, k) + "~" + N(AtToken("a;", ";", 0, k)) + "," + N(AtToken("a;", ";", 1, k)) + "," + N(AtToken("a;", ";", 2, k)) + "," + N(AtToken("a;", ";", 3, k)) + "," + N(AtToken("a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a" + "~" + N(k) + "~" + N(NumToken(";a", ";", k)) + "~" + Token(";a", ";", 1, k) + "|" + Token(";a", ";", 2, k) + "|" + Token(";a", ";", 3, k) + "|" + Token(";a", ";", 4, k) + "|" + Token(";a", ";", 0, k) + "~" + N(AtToken(";a", ";", 0, k)) + "," + N(AtToken(";a", ";", 1, k)) + "," + N(AtToken(";a", ";", 2, k)) + "," + N(AtToken(";a", ";", 3, k)) + "," + N(AtToken(";a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;" + "~" + N(k) + "~" + N(NumToken(";;", ";", k)) + "~" + Token(";;", ";", 1, k) + "|" + Token(";;", ";", 2, k) + "|" + Token(";;", ";", 3, k) + "|" + Token(";;", ";", 4, k) + "|" + Token(";;", ";", 0, k) + "~" + N(AtToken(";;", ";", 0, k)) + "," + N(AtToken(";;", ";", 1, k)) + "," + N(AtToken(";;", ";", 2, k)) + "," + N(AtToken(";;", ";", 3, k)) + "," + N(AtToken(";;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaa" + "~" + N(k) + "~" + N(NumToken("aaa", ";", k)) + "~" + Token("aaa", ";", 1, k) + "|" + Token("aaa", ";", 2, k) + "|" + Token("aaa", ";", 3, k) + "|" + Token("aaa", ";", 4, k) + "|" + Token("aaa", ";", 0, k) + "~" + N(AtToken("aaa", ";", 0, k)) + "," + N(AtToken("aaa", ";", 1, k)) + "," + N(AtToken("aaa", ";", 2, k)) + "," + N(AtToken("aaa", ";", 3, k)) + "," + N(AtToken("aaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;" + "~" + N(k) + "~" + N(NumToken("aa;", ";", k)) + "~" + Token("aa;", ";", 1, k) + "|" + Token("aa;", ";", 2, k) + "|" + Token("aa;", ";", 3, k) + "|" + Token("aa;", ";", 4, k) + "|" + Token("aa;", ";", 0, k) + "~" + N(AtToken("aa;", ";", 0, k)) + "," + N(AtToken("aa;", ";", 1, k)) + "," + N(AtToken("aa;", ";", 2, k)) + "," + N(AtToken("aa;", ";", 3, k)) + "," + N(AtToken("aa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;a" + "~" + N(k) + "~" + N(NumToken("a;a", ";", k)) + "~" + Token("a;a", ";", 1, k) + "|" + Token("a;a", ";", 2, k) + "|" + Token("a;a", ";", 3, k) + "|" + Token("a;a", ";", 4, k) + "|" + Token("a;a", ";", 0, k) + "~" + N(AtToken("a;a", ";", 0, k)) + "," + N(AtToken("a;a", ";", 1, k)) + "," + N(AtToken("a;a", ";", 2, k)) + "," + N(AtToken("a;a", ";", 3, k)) + "," + N(AtToken("a;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;" + "~" + N(k) + "~" + N(NumToken("a;;", ";", k)) + "~" + Token("a;;", ";", 1, k) + "|" + Token("a;;", ";", 2, k) + "|" + Token("a;;", ";", 3, k) + "|" + Token("a;;", ";", 4, k) + "|" + Token("a;;", ";", 0, k) + "~" + N(AtToken("a;;", ";", 0, k)) + "," + N(AtToken("a;;", ";", 1, k)) + "," + N(AtToken("a;;", ";", 2, k)) + "," + N(AtToken("a;;", ";", 3, k)) + "," + N(AtToken("a;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aa" + "~" + N(k) + "~" + N(NumToken(";aa", ";", k)) + "~" + Token(";aa", ";", 1, k) + "|" + Token(";aa", ";", 2, k) + "|" + Token(";aa", ";", 3, k) + "|" + Token(";aa", ";", 4, k) + "|" + Token(";aa", ";", 0, k) + "~" + N(AtToken(";aa", ";", 0, k)) + "," + N(AtToken(";aa", ";", 1, k)) + "," + N(AtToken(";aa", ";", 2, k)) + "," + N(AtToken(";aa", ";", 3, k)) + "," + N(AtToken(";aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;" + "~" + N(k) + "~" + N(NumToken(";a;", ";", k)) + "~" + Token(";a;", ";", 1, k) + "|" + Token(";a;", ";", 2, k) + "|" + Token(";a;", ";", 3, k) + "|" + Token(";a;", ";", 4, k) + "|" + Token(";a;", ";", 0, k) + "~" + N(AtToken(";a;", ";", 0, k)) + "," + N(AtToken(";a;", ";", 1, k)) + "," + N(AtToken(";a;", ";", 2, k)) + "," + N(AtToken(";a;", ";", 3, k)) + "," + N(AtToken(";a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;a" + "~" + N(k) + "~" + N(NumToken(";;a", ";", k)) + "~" + Token(";;a", ";", 1, k) + "|" + Token(";;a", ";", 2, k) + "|" + Token(";;a", ";", 3, k) + "|" + Token(";;a", ";", 4, k) + "|" + Token(";;a", ";", 0, k) + "~" + N(AtToken(";;a", ";", 0, k)) + "," + N(AtToken(";;a", ";", 1, k)) + "," + N(AtToken(";;a", ";", 2, k)) + "," + N(AtToken(";;a", ";", 3, k)) + "," + N(AtToken(";;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;" + "~" + N(k) + "~" + N(NumToken(";;;", ";", k)) + "~" + Token(";;;", ";", 1, k) + "|" + Token(";;;", ";", 2, k) + "|" + Token(";;;", ";", 3, k) + "|" + Token(";;;", ";", 4, k) + "|" + Token(";;;", ";", 0, k) + "~" + N(AtToken(";;;", ";", 0, k)) + "," + N(AtToken(";;;", ";", 1, k)) + "," + N(AtToken(";;;", ";", 2, k)) + "," + N(AtToken(";;;", ";", 3, k)) + "," + N(AtToken(";;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaaa" + "~" + N(k) + "~" + N(NumToken("aaaa", ";", k)) + "~" + Token("aaaa", ";", 1, k) + "|" + Token("aaaa", ";", 2, k) + "|" + Token("aaaa", ";", 3, k) + "|" + Token("aaaa", ";", 4, k) + "|" + Token("aaaa", ";", 0, k) + "~" + N(AtToken("aaaa", ";", 0, k)) + "," + N(AtToken("aaaa", ";", 1, k)) + "," + N(AtToken("aaaa", ";", 2, k)) + "," + N(AtToken("aaaa", ";", 3, k)) + "," + N(AtToken("aaaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaa;" + "~" + N(k) + "~" + N(NumToken("aaa;", ";", k)) + "~" + Token("aaa;", ";", 1, k) + "|" + Token("aaa;", ";", 2, k) + "|" + Token("aaa;", ";", 3, k) + "|" + Token("aaa;", ";", 4, k) + "|" + Token("aaa;", ";", 0, k) + "~" + N(AtToken("aaa;", ";", 0, k)) + "," + N(AtToken("aaa;", ";", 1, k)) + "," + N(AtToken("aaa;", ";", 2, k)) + "," + N(AtToken("aaa;", ";", 3, k)) + "," + N(AtToken("aaa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;a" + "~" + N(k) + "~" + N(NumToken("aa;a", ";", k)) + "~" + Token("aa;a", ";", 1, k) + "|" + Token("aa;a", ";", 2, k) + "|" + Token("aa;a", ";", 3, k) + "|" + Token("aa;a", ";", 4, k) + "|" + Token("aa;a", ";", 0, k) + "~" + N(AtToken("aa;a", ";", 0, k)) + "," + N(AtToken("aa;a", ";", 1, k)) + "," + N(AtToken("aa;a", ";", 2, k)) + "," + N(AtToken("aa;a", ";", 3, k)) + "," + N(AtToken("aa;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;;" + "~" + N(k) + "~" + N(NumToken("aa;;", ";", k)) + "~" + Token("aa;;", ";", 1, k) + "|" + Token("aa;;", ";", 2, k) + "|" + Token("aa;;", ";", 3, k) + "|" + Token("aa;;", ";", 4, k) + "|" + Token("aa;;", ";", 0, k) + "~" + N(AtToken("aa;;", ";", 0, k)) + "," + N(AtToken("aa;;", ";", 1, k)) + "," + N(AtToken("aa;;", ";", 2, k)) + "," + N(AtToken("aa;;", ";", 3, k)) + "," + N(AtToken("aa;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;aa" + "~" + N(k) + "~" + N(NumToken("a;aa", ";", k)) + "~" + Token("a;aa", ";", 1, k) + "|" + Token("a;aa", ";", 2, k) + "|" + Token("a;aa", ";", 3, k) + "|" + Token("a;aa", ";", 4, k) + "|" + Token("a;aa", ";", 0, k) + "~" + N(AtToken("a;aa", ";", 0, k)) + "," + N(AtToken("a;aa", ";", 1, k)) + "," + N(AtToken("a;aa", ";", 2, k)) + "," + N(AtToken("a;aa", ";", 3, k)) + "," + N(AtToken("a;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;a;" + "~" + N(k) + "~" + N(NumToken("a;a;", ";", k)) + "~" + Token("a;a;", ";", 1, k) + "|" + Token("a;a;", ";", 2, k) + "|" + Token("a;a;", ";", 3, k) + "|" + Token("a;a;", ";", 4, k) + "|" + Token("a;a;", ";", 0, k) + "~" + N(AtToken("a;a;", ";", 0, k)) + "," + N(AtToken("a;a;", ";", 1, k)) + "," + N(AtToken("a;a;", ";", 2, k)) + "," + N(AtToken("a;a;", ";", 3, k)) + "," + N(AtToken("a;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;a" + "~" + N(k) + "~" + N(NumToken("a;;a", ";", k)) + "~" + Token("a;;a", ";", 1, k) + "|" + Token("a;;a", ";", 2, k) + "|" + Token("a;;a", ";", 3, k) + "|" + Token("a;;a", ";", 4, k) + "|" + Token("a;;a", ";", 0, k) + "~" + N(AtToken("a;;a", ";", 0, k)) + "," + N(AtToken("a;;a", ";", 1, k)) + "," + N(AtToken("a;;a", ";", 2, k)) + "," + N(AtToken("a;;a", ";", 3, k)) + "," + N(AtToken("a;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;;" + "~" + N(k) + "~" + N(NumToken("a;;;", ";", k)) + "~" + Token("a;;;", ";", 1, k) + "|" + Token("a;;;", ";", 2, k) + "|" + Token("a;;;", ";", 3, k) + "|" + Token("a;;;", ";", 4, k) + "|" + Token("a;;;", ";", 0, k) + "~" + N(AtToken("a;;;", ";", 0, k)) + "," + N(AtToken("a;;;", ";", 1, k)) + "," + N(AtToken("a;;;", ";", 2, k)) + "," + N(AtToken("a;;;", ";", 3, k)) + "," + N(AtToken("a;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aaa" + "~" + N(k) + "~" + N(NumToken(";aaa", ";", k)) + "~" + Token(";aaa", ";", 1, k) + "|" + Token(";aaa", ";", 2, k) + "|" + Token(";aaa", ";", 3, k) + "|" + Token(";aaa", ";", 4, k) + "|" + Token(";aaa", ";", 0, k) + "~" + N(AtToken(";aaa", ";", 0, k)) + "," + N(AtToken(";aaa", ";", 1, k)) + "," + N(AtToken(";aaa", ";", 2, k)) + "," + N(AtToken(";aaa", ";", 3, k)) + "," + N(AtToken(";aaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aa;" + "~" + N(k) + "~" + N(NumToken(";aa;", ";", k)) + "~" + Token(";aa;", ";", 1, k) + "|" + Token(";aa;", ";", 2, k) + "|" + Token(";aa;", ";", 3, k) + "|" + Token(";aa;", ";", 4, k) + "|" + Token(";aa;", ";", 0, k) + "~" + N(AtToken(";aa;", ";", 0, k)) + "," + N(AtToken(";aa;", ";", 1, k)) + "," + N(AtToken(";aa;", ";", 2, k)) + "," + N(AtToken(";aa;", ";", 3, k)) + "," + N(AtToken(";aa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;a" + "~" + N(k) + "~" + N(NumToken(";a;a", ";", k)) + "~" + Token(";a;a", ";", 1, k) + "|" + Token(";a;a", ";", 2, k) + "|" + Token(";a;a", ";", 3, k) + "|" + Token(";a;a", ";", 4, k) + "|" + Token(";a;a", ";", 0, k) + "~" + N(AtToken(";a;a", ";", 0, k)) + "," + N(AtToken(";a;a", ";", 1, k)) + "," + N(AtToken(";a;a", ";", 2, k)) + "," + N(AtToken(";a;a", ";", 3, k)) + "," + N(AtToken(";a;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;;" + "~" + N(k) + "~" + N(NumToken(";a;;", ";", k)) + "~" + Token(";a;;", ";", 1, k) + "|" + Token(";a;;", ";", 2, k) + "|" + Token(";a;;", ";", 3, k) + "|" + Token(";a;;", ";", 4, k) + "|" + Token(";a;;", ";", 0, k) + "~" + N(AtToken(";a;;", ";", 0, k)) + "," + N(AtToken(";a;;", ";", 1, k)) + "," + N(AtToken(";a;;", ";", 2, k)) + "," + N(AtToken(";a;;", ";", 3, k)) + "," + N(AtToken(";a;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;aa" + "~" + N(k) + "~" + N(NumToken(";;aa", ";", k)) + "~" + Token(";;aa", ";", 1, k) + "|" + Token(";;aa", ";", 2, k) + "|" + Token(";;aa", ";", 3, k) + "|" + Token(";;aa", ";", 4, k) + "|" + Token(";;aa", ";", 0, k) + "~" + N(AtToken(";;aa", ";", 0, k)) + "," + N(AtToken(";;aa", ";", 1, k)) + "," + N(AtToken(";;aa", ";", 2, k)) + "," + N(AtToken(";;aa", ";", 3, k)) + "," + N(AtToken(";;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;a;" + "~" + N(k) + "~" + N(NumToken(";;a;", ";", k)) + "~" + Token(";;a;", ";", 1, k) + "|" + Token(";;a;", ";", 2, k) + "|" + Token(";;a;", ";", 3, k) + "|" + Token(";;a;", ";", 4, k) + "|" + Token(";;a;", ";", 0, k) + "~" + N(AtToken(";;a;", ";", 0, k)) + "," + N(AtToken(";;a;", ";", 1, k)) + "," + N(AtToken(";;a;", ";", 2, k)) + "," + N(AtToken(";;a;", ";", 3, k)) + "," + N(AtToken(";;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;a" + "~" + N(k) + "~" + N(NumToken(";;;a", ";", k)) + "~" + Token(";;;a", ";", 1, k) + "|" + Token(";;;a", ";", 2, k) + "|" + Token(";;;a", ";", 3, k) + "|" + Token(";;;a", ";", 4, k) + "|" + Token(";;;a", ";", 0, k) + "~" + N(AtToken(";;;a", ";", 0, k)) + "," + N(AtToken(";;;a", ";", 1, k)) + "," + N(AtToken(";;;a", ";", 2, k)) + "," + N(AtToken(";;;a", ";", 3, k)) + "," + N(AtToken(";;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;;" + "~" + N(k) + "~" + N(NumToken(";;;;", ";", k)) + "~" + Token(";;;;", ";", 1, k) + "|" + Token(";;;;", ";", 2, k) + "|" + Token(";;;;", ";", 3, k) + "|" + Token(";;;;", ";", 4, k) + "|" + Token(";;;;", ";", 0, k) + "~" + N(AtToken(";;;;", ";", 0, k)) + "," + N(AtToken(";;;;", ";", 1, k)) + "," + N(AtToken(";;;;", ";", 2, k)) + "," + N(AtToken(";;;;", ";", 3, k)) + "," + N(AtToken(";;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaaaa" + "~" + N(k) + "~" + N(NumToken("aaaaa", ";", k)) + "~" + Token("aaaaa", ";", 1, k) + "|" + Token("aaaaa", ";", 2, k) + "|" + Token("aaaaa", ";", 3, k) + "|" + Token("aaaaa", ";", 4, k) + "|" + Token("aaaaa", ";", 0, k) + "~" + N(AtToken("aaaaa", ";", 0, k)) + "," + N(AtToken("aaaaa", ";", 1, k)) + "," + N(AtToken("aaaaa", ";", 2, k)) + "," + N(AtToken("aaaaa", ";", 3, k)) + "," + N(AtToken("aaaaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaaa;" + "~" + N(k) + "~" + N(NumToken("aaaa;", ";", k)) + "~" + Token("aaaa;", ";", 1, k) + "|" + Token("aaaa;", ";", 2, k) + "|" + Token("aaaa;", ";", 3, k) + "|" + Token("aaaa;", ";", 4, k) + "|" + Token("aaaa;", ";", 0, k) + "~" + N(AtToken("aaaa;", ";", 0, k)) + "," + N(AtToken("aaaa;", ";", 1, k)) + "," + N(AtToken("aaaa;", ";", 2, k)) + "," + N(AtToken("aaaa;", ";", 3, k)) + "," + N(AtToken("aaaa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaa;a" + "~" + N(k) + "~" + N(NumToken("aaa;a", ";", k)) + "~" + Token("aaa;a", ";", 1, k) + "|" + Token("aaa;a", ";", 2, k) + "|" + Token("aaa;a", ";", 3, k) + "|" + Token("aaa;a", ";", 4, k) + "|" + Token("aaa;a", ";", 0, k) + "~" + N(AtToken("aaa;a", ";", 0, k)) + "," + N(AtToken("aaa;a", ";", 1, k)) + "," + N(AtToken("aaa;a", ";", 2, k)) + "," + N(AtToken("aaa;a", ";", 3, k)) + "," + N(AtToken("aaa;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaa;;" + "~" + N(k) + "~" + N(NumToken("aaa;;", ";", k)) + "~" + Token("aaa;;", ";", 1, k) + "|" + Token("aaa;;", ";", 2, k) + "|" + Token("aaa;;", ";", 3, k) + "|" + Token("aaa;;", ";", 4, k) + "|" + Token("aaa;;", ";", 0, k) + "~" + N(AtToken("aaa;;", ";", 0, k)) + "," + N(AtToken("aaa;;", ";", 1, k)) + "," + N(AtToken("aaa;;", ";", 2, k)) + "," + N(AtToken("aaa;;", ";", 3, k)) + "," + N(AtToken("aaa;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;aa" + "~" + N(k) + "~" + N(NumToken("aa;aa", ";", k)) + "~" + Token("aa;aa", ";", 1, k) + "|" + Token("aa;aa", ";", 2, k) + "|" + Token("aa;aa", ";", 3, k) + "|" + Token("aa;aa", ";", 4, k) + "|" + Token("aa;aa", ";", 0, k) + "~" + N(AtToken("aa;aa", ";", 0, k)) + "," + N(AtToken("aa;aa", ";", 1, k)) + "," + N(AtToken("aa;aa", ";", 2, k)) + "," + N(AtToken("aa;aa", ";", 3, k)) + "," + N(AtToken("aa;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;a;" + "~" + N(k) + "~" + N(NumToken("aa;a;", ";", k)) + "~" + Token("aa;a;", ";", 1, k) + "|" + Token("aa;a;", ";", 2, k) + "|" + Token("aa;a;", ";", 3, k) + "|" + Token("aa;a;", ";", 4, k) + "|" + Token("aa;a;", ";", 0, k) + "~" + N(AtToken("aa;a;", ";", 0, k)) + "," + N(AtToken("aa;a;", ";", 1, k)) + "," + N(AtToken("aa;a;", ";", 2, k)) + "," + N(AtToken("aa;a;", ";", 3, k)) + "," + N(AtToken("aa;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;;a" + "~" + N(k) + "~" + N(NumToken("aa;;a", ";", k)) + "~" + Token("aa;;a", ";", 1, k) + "|" + Token("aa;;a", ";", 2, k) + "|" + Token("aa;;a", ";", 3, k) + "|" + Token("aa;;a", ";", 4, k) + "|" + Token("aa;;a", ";", 0, k) + "~" + N(AtToken("aa;;a", ";", 0, k)) + "," + N(AtToken("aa;;a", ";", 1, k)) + "," + N(AtToken("aa;;a", ";", 2, k)) + "," + N(AtToken("aa;;a", ";", 3, k)) + "," + N(AtToken("aa;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;;;" + "~" + N(k) + "~" + N(NumToken("aa;;;", ";", k)) + "~" + Token("aa;;;", ";", 1, k) + "|" + Token("aa;;;", ";", 2, k) + "|" + Token("aa;;;", ";", 3, k) + "|" + Token("aa;;;", ";", 4, k) + "|" + Token("aa;;;", ";", 0, k) + "~" + N(AtToken("aa;;;", ";", 0, k)) + "," + N(AtToken("aa;;;", ";", 1, k)) + "," + N(AtToken("aa;;;", ";", 2, k)) + "," + N(AtToken("aa;;;", ";", 3, k)) + "," + N(AtToken("aa;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;aaa" + "~" + N(k) + "~" + N(NumToken("a;aaa", ";", k)) + "~" + Token("a;aaa", ";", 1, k) + "|" + Token("a;aaa", ";", 2, k) + "|" + Token("a;aaa", ";", 3, k) + "|" + Token("a;aaa", ";", 4, k) + "|" + Token("a;aaa", ";", 0, k) + "~" + N(AtToken("a;aaa", ";", 0, k)) + "," + N(AtToken("a;aaa", ";", 1, k)) + "," + N(AtToken("a;aaa", ";", 2, k)) + "," + N(AtToken("a;aaa", ";", 3, k)) + "," + N(AtToken("a;aaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;aa;" + "~" + N(k) + "~" + N(NumToken("a;aa;", ";", k)) + "~" + Token("a;aa;", ";", 1, k) + "|" + Token("a;aa;", ";", 2, k) + "|" + Token("a;aa;", ";", 3, k) + "|" + Token("a;aa;", ";", 4, k) + "|" + Token("a;aa;", ";", 0, k) + "~" + N(AtToken("a;aa;", ";", 0, k)) + "," + N(AtToken("a;aa;", ";", 1, k)) + "," + N(AtToken("a;aa;", ";", 2, k)) + "," + N(AtToken("a;aa;", ";", 3, k)) + "," + N(AtToken("a;aa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;a;a" + "~" + N(k) + "~" + N(NumToken("a;a;a", ";", k)) + "~" + Token("a;a;a", ";", 1, k) + "|" + Token("a;a;a", ";", 2, k) + "|" + Token("a;a;a", ";", 3, k) + "|" + Token("a;a;a", ";", 4, k) + "|" + Token("a;a;a", ";", 0, k) + "~" + N(AtToken("a;a;a", ";", 0, k)) + "," + N(AtToken("a;a;a", ";", 1, k)) + "," + N(AtToken("a;a;a", ";", 2, k)) + "," + N(AtToken("a;a;a", ";", 3, k)) + "," + N(AtToken("a;a;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;a;;" + "~" + N(k) + "~" + N(NumToken("a;a;;", ";", k)) + "~" + Token("a;a;;", ";", 1, k) + "|" + Token("a;a;;", ";", 2, k) + "|" + Token("a;a;;", ";", 3, k) + "|" + Token("a;a;;", ";", 4, k) + "|" + Token("a;a;;", ";", 0, k) + "~" + N(AtToken("a;a;;", ";", 0, k)) + "," + N(AtToken("a;a;;", ";", 1, k)) + "," + N(AtToken("a;a;;", ";", 2, k)) + "," + N(AtToken("a;a;;", ";", 3, k)) + "," + N(AtToken("a;a;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;aa" + "~" + N(k) + "~" + N(NumToken("a;;aa", ";", k)) + "~" + Token("a;;aa", ";", 1, k) + "|" + Token("a;;aa", ";", 2, k) + "|" + Token("a;;aa", ";", 3, k) + "|" + Token("a;;aa", ";", 4, k) + "|" + Token("a;;aa", ";", 0, k) + "~" + N(AtToken("a;;aa", ";", 0, k)) + "," + N(AtToken("a;;aa", ";", 1, k)) + "," + N(AtToken("a;;aa", ";", 2, k)) + "," + N(AtToken("a;;aa", ";", 3, k)) + "," + N(AtToken("a;;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;a;" + "~" + N(k) + "~" + N(NumToken("a;;a;", ";", k)) + "~" + Token("a;;a;", ";", 1, k) + "|" + Token("a;;a;", ";", 2, k) + "|" + Token("a;;a;", ";", 3, k) + "|" + Token("a;;a;", ";", 4, k) + "|" + Token("a;;a;", ";", 0, k) + "~" + N(AtToken("a;;a;", ";", 0, k)) + "," + N(AtToken("a;;a;", ";", 1, k)) + "," + N(AtToken("a;;a;", ";", 2, k)) + "," + N(AtToken("a;;a;", ";", 3, k)) + "," + N(AtToken("a;;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;;a" + "~" + N(k) + "~" + N(NumToken("a;;;a", ";", k)) + "~" + Token("a;;;a", ";", 1, k) + "|" + Token("a;;;a", ";", 2, k) + "|" + Token("a;;;a", ";", 3, k) + "|" + Token("a;;;a", ";", 4, k) + "|" + Token("a;;;a", ";", 0, k) + "~" + N(AtToken("a;;;a", ";", 0, k)) + "," + N(AtToken("a;;;a", ";", 1, k)) + "," + N(AtToken("a;;;a", ";", 2, k)) + "," + N(AtToken("a;;;a", ";", 3, k)) + "," + N(AtToken("a;;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;;;" + "~" + N(k) + "~" + N(NumToken("a;;;;", ";", k)) + "~" + Token("a;;;;", ";", 1, k) + "|" + Token("a;;;;", ";", 2, k) + "|" + Token("a;;;;", ";", 3, k) + "|" + Token("a;;;;", ";", 4, k) + "|" + Token("a;;;;", ";", 0, k) + "~" + N(AtToken("a;;;;", ";", 0, k)) + "," + N(AtToken("a;;;;", ";", 1, k)) + "," + N(AtToken("a;;;;", ";", 2, k)) + "," + N(AtToken("a;;;;", ";", 3, k)) + "," + N(AtToken("a;;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aaaa" + "~" + N(k) + "~" + N(NumToken(";aaaa", ";", k)) + "~" + Token(";aaaa", ";", 1, k) + "|" + Token(";aaaa", ";", 2, k) + "|" + Token(";aaaa", ";", 3, k) + "|" + Token(";aaaa", ";", 4, k) + "|" + Token(";aaaa", ";", 0, k) + "~" + N(AtToken(";aaaa", ";", 0, k)) + "," + N(AtToken(";aaaa", ";", 1, k)) + "," + N(AtToken(";aaaa", ";", 2, k)) + "," + N(AtToken(";aaaa", ";", 3, k)) + "," + N(AtToken(";aaaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aaa;" + "~" + N(k) + "~" + N(NumToken(";aaa;", ";", k)) + "~" + Token(";aaa;", ";", 1, k) + "|" + Token(";aaa;", ";", 2, k) + "|" + Token(";aaa;", ";", 3, k) + "|" + Token(";aaa;", ";", 4, k) + "|" + Token(";aaa;", ";", 0, k) + "~" + N(AtToken(";aaa;", ";", 0, k)) + "," + N(AtToken(";aaa;", ";", 1, k)) + "," + N(AtToken(";aaa;", ";", 2, k)) + "," + N(AtToken(";aaa;", ";", 3, k)) + "," + N(AtToken(";aaa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aa;a" + "~" + N(k) + "~" + N(NumToken(";aa;a", ";", k)) + "~" + Token(";aa;a", ";", 1, k) + "|" + Token(";aa;a", ";", 2, k) + "|" + Token(";aa;a", ";", 3, k) + "|" + Token(";aa;a", ";", 4, k) + "|" + Token(";aa;a", ";", 0, k) + "~" + N(AtToken(";aa;a", ";", 0, k)) + "," + N(AtToken(";aa;a", ";", 1, k)) + "," + N(AtToken(";aa;a", ";", 2, k)) + "," + N(AtToken(";aa;a", ";", 3, k)) + "," + N(AtToken(";aa;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aa;;" + "~" + N(k) + "~" + N(NumToken(";aa;;", ";", k)) + "~" + Token(";aa;;", ";", 1, k) + "|" + Token(";aa;;", ";", 2, k) + "|" + Token(";aa;;", ";", 3, k) + "|" + Token(";aa;;", ";", 4, k) + "|" + Token(";aa;;", ";", 0, k) + "~" + N(AtToken(";aa;;", ";", 0, k)) + "," + N(AtToken(";aa;;", ";", 1, k)) + "," + N(AtToken(";aa;;", ";", 2, k)) + "," + N(AtToken(";aa;;", ";", 3, k)) + "," + N(AtToken(";aa;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;aa" + "~" + N(k) + "~" + N(NumToken(";a;aa", ";", k)) + "~" + Token(";a;aa", ";", 1, k) + "|" + Token(";a;aa", ";", 2, k) + "|" + Token(";a;aa", ";", 3, k) + "|" + Token(";a;aa", ";", 4, k) + "|" + Token(";a;aa", ";", 0, k) + "~" + N(AtToken(";a;aa", ";", 0, k)) + "," + N(AtToken(";a;aa", ";", 1, k)) + "," + N(AtToken(";a;aa", ";", 2, k)) + "," + N(AtToken(";a;aa", ";", 3, k)) + "," + N(AtToken(";a;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;a;" + "~" + N(k) + "~" + N(NumToken(";a;a;", ";", k)) + "~" + Token(";a;a;", ";", 1, k) + "|" + Token(";a;a;", ";", 2, k) + "|" + Token(";a;a;", ";", 3, k) + "|" + Token(";a;a;", ";", 4, k) + "|" + Token(";a;a;", ";", 0, k) + "~" + N(AtToken(";a;a;", ";", 0, k)) + "," + N(AtToken(";a;a;", ";", 1, k)) + "," + N(AtToken(";a;a;", ";", 2, k)) + "," + N(AtToken(";a;a;", ";", 3, k)) + "," + N(AtToken(";a;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;;a" + "~" + N(k) + "~" + N(NumToken(";a;;a", ";", k)) + "~" + Token(";a;;a", ";", 1, k) + "|" + Token(";a;;a", ";", 2, k) + "|" + Token(";a;;a", ";", 3, k) + "|" + Token(";a;;a", ";", 4, k) + "|" + Token(";a;;a", ";", 0, k) + "~" + N(AtToken(";a;;a", ";", 0, k)) + "," + N(AtToken(";a;;a", ";", 1, k)) + "," + N(AtToken(";a;;a", ";", 2, k)) + "," + N(AtToken(";a;;a", ";", 3, k)) + "," + N(AtToken(";a;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;;;" + "~" + N(k) + "~" + N(NumToken(";a;;;", ";", k)) + "~" + Token(";a;;;", ";", 1, k) + "|" + Token(";a;;;", ";", 2, k) + "|" + Token(";a;;;", ";", 3, k) + "|" + Token(";a;;;", ";", 4, k) + "|" + Token(";a;;;", ";", 0, k) + "~" + N(AtToken(";a;;;", ";", 0, k)) + "," + N(AtToken(";a;;;", ";", 1, k)) + "," + N(AtToken(";a;;;", ";", 2, k)) + "," + N(AtToken(";a;;;", ";", 3, k)) + "," + N(AtToken(";a;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;aaa" + "~" + N(k) + "~" + N(NumToken(";;aaa", ";", k)) + "~" + Token(";;aaa", ";", 1, k) + "|" + Token(";;aaa", ";", 2, k) + "|" + Token(";;aaa", ";", 3, k) + "|" + Token(";;aaa", ";", 4, k) + "|" + Token(";;aaa", ";", 0, k) + "~" + N(AtToken(";;aaa", ";", 0, k)) + "," + N(AtToken(";;aaa", ";", 1, k)) + "," + N(AtToken(";;aaa", ";", 2, k)) + "," + N(AtToken(";;aaa", ";", 3, k)) + "," + N(AtToken(";;aaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;aa;" + "~" + N(k) + "~" + N(NumToken(";;aa;", ";", k)) + "~" + Token(";;aa;", ";", 1, k) + "|" + Token(";;aa;", ";", 2, k) + "|" + Token(";;aa;", ";", 3, k) + "|" + Token(";;aa;", ";", 4, k) + "|" + Token(";;aa;", ";", 0, k) + "~" + N(AtToken(";;aa;", ";", 0, k)) + "," + N(AtToken(";;aa;", ";", 1, k)) + "," + N(AtToken(";;aa;", ";", 2, k)) + "," + N(AtToken(";;aa;", ";", 3, k)) + "," + N(AtToken(";;aa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;a;a" + "~" + N(k) + "~" + N(NumToken(";;a;a", ";", k)) + "~" + Token(";;a;a", ";", 1, k) + "|" + Token(";;a;a", ";", 2, k) + "|" + Token(";;a;a", ";", 3, k) + "|" + Token(";;a;a", ";", 4, k) + "|" + Token(";;a;a", ";", 0, k) + "~" + N(AtToken(";;a;a", ";", 0, k)) + "," + N(AtToken(";;a;a", ";", 1, k)) + "," + N(AtToken(";;a;a", ";", 2, k)) + "," + N(AtToken(";;a;a", ";", 3, k)) + "," + N(AtToken(";;a;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;a;;" + "~" + N(k) + "~" + N(NumToken(";;a;;", ";", k)) + "~" + Token(";;a;;", ";", 1, k) + "|" + Token(";;a;;", ";", 2, k) + "|" + Token(";;a;;", ";", 3, k) + "|" + Token(";;a;;", ";", 4, k) + "|" + Token(";;a;;", ";", 0, k) + "~" + N(AtToken(";;a;;", ";", 0, k)) + "," + N(AtToken(";;a;;", ";", 1, k)) + "," + N(AtToken(";;a;;", ";", 2, k)) + "," + N(AtToken(";;a;;", ";", 3, k)) + "," + N(AtToken(";;a;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;aa" + "~" + N(k) + "~" + N(NumToken(";;;aa", ";", k)) + "~" + Token(";;;aa", ";", 1, k) + "|" + Token(";;;aa", ";", 2, k) + "|" + Token(";;;aa", ";", 3, k) + "|" + Token(";;;aa", ";", 4, k) + "|" + Token(";;;aa", ";", 0, k) + "~" + N(AtToken(";;;aa", ";", 0, k)) + "," + N(AtToken(";;;aa", ";", 1, k)) + "," + N(AtToken(";;;aa", ";", 2, k)) + "," + N(AtToken(";;;aa", ";", 3, k)) + "," + N(AtToken(";;;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;a;" + "~" + N(k) + "~" + N(NumToken(";;;a;", ";", k)) + "~" + Token(";;;a;", ";", 1, k) + "|" + Token(";;;a;", ";", 2, k) + "|" + Token(";;;a;", ";", 3, k) + "|" + Token(";;;a;", ";", 4, k) + "|" + Token(";;;a;", ";", 0, k) + "~" + N(AtToken(";;;a;", ";", 0, k)) + "," + N(AtToken(";;;a;", ";", 1, k)) + "," + N(AtToken(";;;a;", ";", 2, k)) + "," + N(AtToken(";;;a;", ";", 3, k)) + "," + N(AtToken(";;;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;;a" + "~" + N(k) + "~" + N(NumToken(";;;;a", ";", k)) + "~" + Token(";;;;a", ";", 1, k) + "|" + Token(";;;;a", ";", 2, k) + "|" + Token(";;;;a", ";", 3, k) + "|" + Token(";;;;a", ";", 4, k) + "|" + Token(";;;;a", ";", 0, k) + "~" + N(AtToken(";;;;a", ";", 0, k)) + "," + N(AtToken(";;;;a", ";", 1, k)) + "," + N(AtToken(";;;;a", ";", 2, k)) + "," + N(AtToken(";;;;a", ";", 3, k)) + "," + N(AtToken(";;;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;;;" + "~" + N(k) + "~" + N(NumToken(";;;;;", ";", k)) + "~" + Token(";;;;;", ";", 1, k) + "|" + Token(";;;;;", ";", 2, k) + "|" + Token(";;;;;", ";", 3, k) + "|" + Token(";;;;;", ";", 4, k) + "|" + Token(";;;;;", ";", 0, k) + "~" + N(AtToken(";;;;;", ";", 0, k)) + "," + N(AtToken(";;;;;", ";", 1, k)) + "," + N(AtToken(";;;;;", ";", 2, k)) + "," + N(AtToken(";;;;;", ";", 3, k)) + "," + N(AtToken(";;;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaaaaa" + "~" + N(k) + "~" + N(NumToken("aaaaaa", ";", k)) + "~" + Token("aaaaaa", ";", 1, k) + "|" + Token("aaaaaa", ";", 2, k) + "|" + Token("aaaaaa", ";", 3, k) + "|" + Token("aaaaaa", ";", 4, k) + "|" + Token("aaaaaa", ";", 0, k) + "~" + N(AtToken("aaaaaa", ";", 0, k)) + "," + N(AtToken("aaaaaa", ";", 1, k)) + "," + N(AtToken("aaaaaa", ";", 2, k)) + "," + N(AtToken("aaaaaa", ";", 3, k)) + "," + N(AtToken("aaaaaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaaaa;" + "~" + N(k) + "~" + N(NumToken("aaaaa;", ";", k)) + "~" + Token("aaaaa;", ";", 1, k) + "|" + Token("aaaaa;", ";", 2, k) + "|" + Token("aaaaa;", ";", 3, k) + "|" + Token("aaaaa;", ";", 4, k) + "|" + Token("aaaaa;", ";", 0, k) + "~" + N(AtToken("aaaaa;", ";", 0, k)) + "," + N(AtToken("aaaaa;", ";", 1, k)) + "," + N(AtToken("aaaaa;", ";", 2, k)) + "," + N(AtToken("aaaaa;", ";", 3, k)) + "," + N(AtToken("aaaaa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaaa;a" + "~" + N(k) + "~" + N(NumToken("aaaa;a", ";", k)) + "~" + Token("aaaa;a", ";", 1, k) + "|" + Token("aaaa;a", ";", 2, k) + "|" + Token("aaaa;a", ";", 3, k) + "|" + Token("aaaa;a", ";", 4, k) + "|" + Token("aaaa;a", ";", 0, k) + "~" + N(AtToken("aaaa;a", ";", 0, k)) + "," + N(AtToken("aaaa;a", ";", 1, k)) + "," + N(AtToken("aaaa;a", ";", 2, k)) + "," + N(AtToken("aaaa;a", ";", 3, k)) + "," + N(AtToken("aaaa;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaaa;;" + "~" + N(k) + "~" + N(NumToken("aaaa;;", ";", k)) + "~" + Token("aaaa;;", ";", 1, k) + "|" + Token("aaaa;;", ";", 2, k) + "|" + Token("aaaa;;", ";", 3, k) + "|" + Token("aaaa;;", ";", 4, k) + "|" + Token("aaaa;;", ";", 0, k) + "~" + N(AtToken("aaaa;;", ";", 0, k)) + "," + N(AtToken("aaaa;;", ";", 1, k)) + "," + N(AtToken("aaaa;;", ";", 2, k)) + "," + N(AtToken("aaaa;;", ";", 3, k)) + "," + N(AtToken("aaaa;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaa;aa" + "~" + N(k) + "~" + N(NumToken("aaa;aa", ";", k)) + "~" + Token("aaa;aa", ";", 1, k) + "|" + Token("aaa;aa", ";", 2, k) + "|" + Token("aaa;aa", ";", 3, k) + "|" + Token("aaa;aa", ";", 4, k) + "|" + Token("aaa;aa", ";", 0, k) + "~" + N(AtToken("aaa;aa", ";", 0, k)) + "," + N(AtToken("aaa;aa", ";", 1, k)) + "," + N(AtToken("aaa;aa", ";", 2, k)) + "," + N(AtToken("aaa;aa", ";", 3, k)) + "," + N(AtToken("aaa;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaa;a;" + "~" + N(k) + "~" + N(NumToken("aaa;a;", ";", k)) + "~" + Token("aaa;a;", ";", 1, k) + "|" + Token("aaa;a;", ";", 2, k) + "|" + Token("aaa;a;", ";", 3, k) + "|" + Token("aaa;a;", ";", 4, k) + "|" + Token("aaa;a;", ";", 0, k) + "~" + N(AtToken("aaa;a;", ";", 0, k)) + "," + N(AtToken("aaa;a;", ";", 1, k)) + "," + N(AtToken("aaa;a;", ";", 2, k)) + "," + N(AtToken("aaa;a;", ";", 3, k)) + "," + N(AtToken("aaa;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaa;;a" + "~" + N(k) + "~" + N(NumToken("aaa;;a", ";", k)) + "~" + Token("aaa;;a", ";", 1, k) + "|" + Token("aaa;;a", ";", 2, k) + "|" + Token("aaa;;a", ";", 3, k) + "|" + Token("aaa;;a", ";", 4, k) + "|" + Token("aaa;;a", ";", 0, k) + "~" + N(AtToken("aaa;;a", ";", 0, k)) + "," + N(AtToken("aaa;;a", ";", 1, k)) + "," + N(AtToken("aaa;;a", ";", 2, k)) + "," + N(AtToken("aaa;;a", ";", 3, k)) + "," + N(AtToken("aaa;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aaa;;;" + "~" + N(k) + "~" + N(NumToken("aaa;;;", ";", k)) + "~" + Token("aaa;;;", ";", 1, k) + "|" + Token("aaa;;;", ";", 2, k) + "|" + Token("aaa;;;", ";", 3, k) + "|" + Token("aaa;;;", ";", 4, k) + "|" + Token("aaa;;;", ";", 0, k) + "~" + N(AtToken("aaa;;;", ";", 0, k)) + "," + N(AtToken("aaa;;;", ";", 1, k)) + "," + N(AtToken("aaa;;;", ";", 2, k)) + "," + N(AtToken("aaa;;;", ";", 3, k)) + "," + N(AtToken("aaa;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;aaa" + "~" + N(k) + "~" + N(NumToken("aa;aaa", ";", k)) + "~" + Token("aa;aaa", ";", 1, k) + "|" + Token("aa;aaa", ";", 2, k) + "|" + Token("aa;aaa", ";", 3, k) + "|" + Token("aa;aaa", ";", 4, k) + "|" + Token("aa;aaa", ";", 0, k) + "~" + N(AtToken("aa;aaa", ";", 0, k)) + "," + N(AtToken("aa;aaa", ";", 1, k)) + "," + N(AtToken("aa;aaa", ";", 2, k)) + "," + N(AtToken("aa;aaa", ";", 3, k)) + "," + N(AtToken("aa;aaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;aa;" + "~" + N(k) + "~" + N(NumToken("aa;aa;", ";", k)) + "~" + Token("aa;aa;", ";", 1, k) + "|" + Token("aa;aa;", ";", 2, k) + "|" + Token("aa;aa;", ";", 3, k) + "|" + Token("aa;aa;", ";", 4, k) + "|" + Token("aa;aa;", ";", 0, k) + "~" + N(AtToken("aa;aa;", ";", 0, k)) + "," + N(AtToken("aa;aa;", ";", 1, k)) + "," + N(AtToken("aa;aa;", ";", 2, k)) + "," + N(AtToken("aa;aa;", ";", 3, k)) + "," + N(AtToken("aa;aa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;a;a" + "~" + N(k) + "~" + N(NumToken("aa;a;a", ";", k)) + "~" + Token("aa;a;a", ";", 1, k) + "|" + Token("aa;a;a", ";", 2, k) + "|" + Token("aa;a;a", ";", 3, k) + "|" + Token("aa;a;a", ";", 4, k) + "|" + Token("aa;a;a", ";", 0, k) + "~" + N(AtToken("aa;a;a", ";", 0, k)) + "," + N(AtToken("aa;a;a", ";", 1, k)) + "," + N(AtToken("aa;a;a", ";", 2, k)) + "," + N(AtToken("aa;a;a", ";", 3, k)) + "," + N(AtToken("aa;a;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;a;;" + "~" + N(k) + "~" + N(NumToken("aa;a;;", ";", k)) + "~" + Token("aa;a;;", ";", 1, k) + "|" + Token("aa;a;;", ";", 2, k) + "|" + Token("aa;a;;", ";", 3, k) + "|" + Token("aa;a;;", ";", 4, k) + "|" + Token("aa;a;;", ";", 0, k) + "~" + N(AtToken("aa;a;;", ";", 0, k)) + "," + N(AtToken("aa;a;;", ";", 1, k)) + "," + N(AtToken("aa;a;;", ";", 2, k)) + "," + N(AtToken("aa;a;;", ";", 3, k)) + "," + N(AtToken("aa;a;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;;aa" + "~" + N(k) + "~" + N(NumToken("aa;;aa", ";", k)) + "~" + Token("aa;;aa", ";", 1, k) + "|" + Token("aa;;aa", ";", 2, k) + "|" + Token("aa;;aa", ";", 3, k) + "|" + Token("aa;;aa", ";", 4, k) + "|" + Token("aa;;aa", ";", 0, k) + "~" + N(AtToken("aa;;aa", ";", 0, k)) + "," + N(AtToken("aa;;aa", ";", 1, k)) + "," + N(AtToken("aa;;aa", ";", 2, k)) + "," + N(AtToken("aa;;aa", ";", 3, k)) + "," + N(AtToken("aa;;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;;a;" + "~" + N(k) + "~" + N(NumToken("aa;;a;", ";", k)) + "~" + Token("aa;;a;", ";", 1, k) + "|" + Token("aa;;a;", ";", 2, k) + "|" + Token("aa;;a;", ";", 3, k) + "|" + Token("aa;;a;", ";", 4, k) + "|" + Token("aa;;a;", ";", 0, k) + "~" + N(AtToken("aa;;a;", ";", 0, k)) + "," + N(AtToken("aa;;a;", ";", 1, k)) + "," + N(AtToken("aa;;a;", ";", 2, k)) + "," + N(AtToken("aa;;a;", ";", 3, k)) + "," + N(AtToken("aa;;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;;;a" + "~" + N(k) + "~" + N(NumToken("aa;;;a", ";", k)) + "~" + Token("aa;;;a", ";", 1, k) + "|" + Token("aa;;;a", ";", 2, k) + "|" + Token("aa;;;a", ";", 3, k) + "|" + Token("aa;;;a", ";", 4, k) + "|" + Token("aa;;;a", ";", 0, k) + "~" + N(AtToken("aa;;;a", ";", 0, k)) + "," + N(AtToken("aa;;;a", ";", 1, k)) + "," + N(AtToken("aa;;;a", ";", 2, k)) + "," + N(AtToken("aa;;;a", ";", 3, k)) + "," + N(AtToken("aa;;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "aa;;;;" + "~" + N(k) + "~" + N(NumToken("aa;;;;", ";", k)) + "~" + Token("aa;;;;", ";", 1, k) + "|" + Token("aa;;;;", ";", 2, k) + "|" + Token("aa;;;;", ";", 3, k) + "|" + Token("aa;;;;", ";", 4, k) + "|" + Token("aa;;;;", ";", 0, k) + "~" + N(AtToken("aa;;;;", ";", 0, k)) + "," + N(AtToken("aa;;;;", ";", 1, k)) + "," + N(AtToken("aa;;;;", ";", 2, k)) + "," + N(AtToken("aa;;;;", ";", 3, k)) + "," + N(AtToken("aa;;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;aaaa" + "~" + N(k) + "~" + N(NumToken("a;aaaa", ";", k)) + "~" + Token("a;aaaa", ";", 1, k) + "|" + Token("a;aaaa", ";", 2, k) + "|" + Token("a;aaaa", ";", 3, k) + "|" + Token("a;aaaa", ";", 4, k) + "|" + Token("a;aaaa", ";", 0, k) + "~" + N(AtToken("a;aaaa", ";", 0, k)) + "," + N(AtToken("a;aaaa", ";", 1, k)) + "," + N(AtToken("a;aaaa", ";", 2, k)) + "," + N(AtToken("a;aaaa", ";", 3, k)) + "," + N(AtToken("a;aaaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;aaa;" + "~" + N(k) + "~" + N(NumToken("a;aaa;", ";", k)) + "~" + Token("a;aaa;", ";", 1, k) + "|" + Token("a;aaa;", ";", 2, k) + "|" + Token("a;aaa;", ";", 3, k) + "|" + Token("a;aaa;", ";", 4, k) + "|" + Token("a;aaa;", ";", 0, k) + "~" + N(AtToken("a;aaa;", ";", 0, k)) + "," + N(AtToken("a;aaa;", ";", 1, k)) + "," + N(AtToken("a;aaa;", ";", 2, k)) + "," + N(AtToken("a;aaa;", ";", 3, k)) + "," + N(AtToken("a;aaa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;aa;a" + "~" + N(k) + "~" + N(NumToken("a;aa;a", ";", k)) + "~" + Token("a;aa;a", ";", 1, k) + "|" + Token("a;aa;a", ";", 2, k) + "|" + Token("a;aa;a", ";", 3, k) + "|" + Token("a;aa;a", ";", 4, k) + "|" + Token("a;aa;a", ";", 0, k) + "~" + N(AtToken("a;aa;a", ";", 0, k)) + "," + N(AtToken("a;aa;a", ";", 1, k)) + "," + N(AtToken("a;aa;a", ";", 2, k)) + "," + N(AtToken("a;aa;a", ";", 3, k)) + "," + N(AtToken("a;aa;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;aa;;" + "~" + N(k) + "~" + N(NumToken("a;aa;;", ";", k)) + "~" + Token("a;aa;;", ";", 1, k) + "|" + Token("a;aa;;", ";", 2, k) + "|" + Token("a;aa;;", ";", 3, k) + "|" + Token("a;aa;;", ";", 4, k) + "|" + Token("a;aa;;", ";", 0, k) + "~" + N(AtToken("a;aa;;", ";", 0, k)) + "," + N(AtToken("a;aa;;", ";", 1, k)) + "," + N(AtToken("a;aa;;", ";", 2, k)) + "," + N(AtToken("a;aa;;", ";", 3, k)) + "," + N(AtToken("a;aa;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;a;aa" + "~" + N(k) + "~" + N(NumToken("a;a;aa", ";", k)) + "~" + Token("a;a;aa", ";", 1, k) + "|" + Token("a;a;aa", ";", 2, k) + "|" + Token("a;a;aa", ";", 3, k) + "|" + Token("a;a;aa", ";", 4, k) + "|" + Token("a;a;aa", ";", 0, k) + "~" + N(AtToken("a;a;aa", ";", 0, k)) + "," + N(AtToken("a;a;aa", ";", 1, k)) + "," + N(AtToken("a;a;aa", ";", 2, k)) + "," + N(AtToken("a;a;aa", ";", 3, k)) + "," + N(AtToken("a;a;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;a;a;" + "~" + N(k) + "~" + N(NumToken("a;a;a;", ";", k)) + "~" + Token("a;a;a;", ";", 1, k) + "|" + Token("a;a;a;", ";", 2, k) + "|" + Token("a;a;a;", ";", 3, k) + "|" + Token("a;a;a;", ";", 4, k) + "|" + Token("a;a;a;", ";", 0, k) + "~" + N(AtToken("a;a;a;", ";", 0, k)) + "," + N(AtToken("a;a;a;", ";", 1, k)) + "," + N(AtToken("a;a;a;", ";", 2, k)) + "," + N(AtToken("a;a;a;", ";", 3, k)) + "," + N(AtToken("a;a;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;a;;a" + "~" + N(k) + "~" + N(NumToken("a;a;;a", ";", k)) + "~" + Token("a;a;;a", ";", 1, k) + "|" + Token("a;a;;a", ";", 2, k) + "|" + Token("a;a;;a", ";", 3, k) + "|" + Token("a;a;;a", ";", 4, k) + "|" + Token("a;a;;a", ";", 0, k) + "~" + N(AtToken("a;a;;a", ";", 0, k)) + "," + N(AtToken("a;a;;a", ";", 1, k)) + "," + N(AtToken("a;a;;a", ";", 2, k)) + "," + N(AtToken("a;a;;a", ";", 3, k)) + "," + N(AtToken("a;a;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;a;;;" + "~" + N(k) + "~" + N(NumToken("a;a;;;", ";", k)) + "~" + Token("a;a;;;", ";", 1, k) + "|" + Token("a;a;;;", ";", 2, k) + "|" + Token("a;a;;;", ";", 3, k) + "|" + Token("a;a;;;", ";", 4, k) + "|" + Token("a;a;;;", ";", 0, k) + "~" + N(AtToken("a;a;;;", ";", 0, k)) + "," + N(AtToken("a;a;;;", ";", 1, k)) + "," + N(AtToken("a;a;;;", ";", 2, k)) + "," + N(AtToken("a;a;;;", ";", 3, k)) + "," + N(AtToken("a;a;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;aaa" + "~" + N(k) + "~" + N(NumToken("a;;aaa", ";", k)) + "~" + Token("a;;aaa", ";", 1, k) + "|" + Token("a;;aaa", ";", 2, k) + "|" + Token("a;;aaa", ";", 3, k) + "|" + Token("a;;aaa", ";", 4, k) + "|" + Token("a;;aaa", ";", 0, k) + "~" + N(AtToken("a;;aaa", ";", 0, k)) + "," + N(AtToken("a;;aaa", ";", 1, k)) + "," + N(AtToken("a;;aaa", ";", 2, k)) + "," + N(AtToken("a;;aaa", ";", 3, k)) + "," + N(AtToken("a;;aaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;aa;" + "~" + N(k) + "~" + N(NumToken("a;;aa;", ";", k)) + "~" + Token("a;;aa;", ";", 1, k) + "|" + Token("a;;aa;", ";", 2, k) + "|" + Token("a;;aa;", ";", 3, k) + "|" + Token("a;;aa;", ";", 4, k) + "|" + Token("a;;aa;", ";", 0, k) + "~" + N(AtToken("a;;aa;", ";", 0, k)) + "," + N(AtToken("a;;aa;", ";", 1, k)) + "," + N(AtToken("a;;aa;", ";", 2, k)) + "," + N(AtToken("a;;aa;", ";", 3, k)) + "," + N(AtToken("a;;aa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;a;a" + "~" + N(k) + "~" + N(NumToken("a;;a;a", ";", k)) + "~" + Token("a;;a;a", ";", 1, k) + "|" + Token("a;;a;a", ";", 2, k) + "|" + Token("a;;a;a", ";", 3, k) + "|" + Token("a;;a;a", ";", 4, k) + "|" + Token("a;;a;a", ";", 0, k) + "~" + N(AtToken("a;;a;a", ";", 0, k)) + "," + N(AtToken("a;;a;a", ";", 1, k)) + "," + N(AtToken("a;;a;a", ";", 2, k)) + "," + N(AtToken("a;;a;a", ";", 3, k)) + "," + N(AtToken("a;;a;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;a;;" + "~" + N(k) + "~" + N(NumToken("a;;a;;", ";", k)) + "~" + Token("a;;a;;", ";", 1, k) + "|" + Token("a;;a;;", ";", 2, k) + "|" + Token("a;;a;;", ";", 3, k) + "|" + Token("a;;a;;", ";", 4, k) + "|" + Token("a;;a;;", ";", 0, k) + "~" + N(AtToken("a;;a;;", ";", 0, k)) + "," + N(AtToken("a;;a;;", ";", 1, k)) + "," + N(AtToken("a;;a;;", ";", 2, k)) + "," + N(AtToken("a;;a;;", ";", 3, k)) + "," + N(AtToken("a;;a;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;;aa" + "~" + N(k) + "~" + N(NumToken("a;;;aa", ";", k)) + "~" + Token("a;;;aa", ";", 1, k) + "|" + Token("a;;;aa", ";", 2, k) + "|" + Token("a;;;aa", ";", 3, k) + "|" + Token("a;;;aa", ";", 4, k) + "|" + Token("a;;;aa", ";", 0, k) + "~" + N(AtToken("a;;;aa", ";", 0, k)) + "," + N(AtToken("a;;;aa", ";", 1, k)) + "," + N(AtToken("a;;;aa", ";", 2, k)) + "," + N(AtToken("a;;;aa", ";", 3, k)) + "," + N(AtToken("a;;;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;;a;" + "~" + N(k) + "~" + N(NumToken("a;;;a;", ";", k)) + "~" + Token("a;;;a;", ";", 1, k) + "|" + Token("a;;;a;", ";", 2, k) + "|" + Token("a;;;a;", ";", 3, k) + "|" + Token("a;;;a;", ";", 4, k) + "|" + Token("a;;;a;", ";", 0, k) + "~" + N(AtToken("a;;;a;", ";", 0, k)) + "," + N(AtToken("a;;;a;", ";", 1, k)) + "," + N(AtToken("a;;;a;", ";", 2, k)) + "," + N(AtToken("a;;;a;", ";", 3, k)) + "," + N(AtToken("a;;;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;;;a" + "~" + N(k) + "~" + N(NumToken("a;;;;a", ";", k)) + "~" + Token("a;;;;a", ";", 1, k) + "|" + Token("a;;;;a", ";", 2, k) + "|" + Token("a;;;;a", ";", 3, k) + "|" + Token("a;;;;a", ";", 4, k) + "|" + Token("a;;;;a", ";", 0, k) + "~" + N(AtToken("a;;;;a", ";", 0, k)) + "," + N(AtToken("a;;;;a", ";", 1, k)) + "," + N(AtToken("a;;;;a", ";", 2, k)) + "," + N(AtToken("a;;;;a", ";", 3, k)) + "," + N(AtToken("a;;;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? "a;;;;;" + "~" + N(k) + "~" + N(NumToken("a;;;;;", ";", k)) + "~" + Token("a;;;;;", ";", 1, k) + "|" + Token("a;;;;;", ";", 2, k) + "|" + Token("a;;;;;", ";", 3, k) + "|" + Token("a;;;;;", ";", 4, k) + "|" + Token("a;;;;;", ";", 0, k) + "~" + N(AtToken("a;;;;;", ";", 0, k)) + "," + N(AtToken("a;;;;;", ";", 1, k)) + "," + N(AtToken("a;;;;;", ";", 2, k)) + "," + N(AtToken("a;;;;;", ";", 3, k)) + "," + N(AtToken("a;;;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aaaaa" + "~" + N(k) + "~" + N(NumToken(";aaaaa", ";", k)) + "~" + Token(";aaaaa", ";", 1, k) + "|" + Token(";aaaaa", ";", 2, k) + "|" + Token(";aaaaa", ";", 3, k) + "|" + Token(";aaaaa", ";", 4, k) + "|" + Token(";aaaaa", ";", 0, k) + "~" + N(AtToken(";aaaaa", ";", 0, k)) + "," + N(AtToken(";aaaaa", ";", 1, k)) + "," + N(AtToken(";aaaaa", ";", 2, k)) + "," + N(AtToken(";aaaaa", ";", 3, k)) + "," + N(AtToken(";aaaaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aaaa;" + "~" + N(k) + "~" + N(NumToken(";aaaa;", ";", k)) + "~" + Token(";aaaa;", ";", 1, k) + "|" + Token(";aaaa;", ";", 2, k) + "|" + Token(";aaaa;", ";", 3, k) + "|" + Token(";aaaa;", ";", 4, k) + "|" + Token(";aaaa;", ";", 0, k) + "~" + N(AtToken(";aaaa;", ";", 0, k)) + "," + N(AtToken(";aaaa;", ";", 1, k)) + "," + N(AtToken(";aaaa;", ";", 2, k)) + "," + N(AtToken(";aaaa;", ";", 3, k)) + "," + N(AtToken(";aaaa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aaa;a" + "~" + N(k) + "~" + N(NumToken(";aaa;a", ";", k)) + "~" + Token(";aaa;a", ";", 1, k) + "|" + Token(";aaa;a", ";", 2, k) + "|" + Token(";aaa;a", ";", 3, k) + "|" + Token(";aaa;a", ";", 4, k) + "|" + Token(";aaa;a", ";", 0, k) + "~" + N(AtToken(";aaa;a", ";", 0, k)) + "," + N(AtToken(";aaa;a", ";", 1, k)) + "," + N(AtToken(";aaa;a", ";", 2, k)) + "," + N(AtToken(";aaa;a", ";", 3, k)) + "," + N(AtToken(";aaa;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aaa;;" + "~" + N(k) + "~" + N(NumToken(";aaa;;", ";", k)) + "~" + Token(";aaa;;", ";", 1, k) + "|" + Token(";aaa;;", ";", 2, k) + "|" + Token(";aaa;;", ";", 3, k) + "|" + Token(";aaa;;", ";", 4, k) + "|" + Token(";aaa;;", ";", 0, k) + "~" + N(AtToken(";aaa;;", ";", 0, k)) + "," + N(AtToken(";aaa;;", ";", 1, k)) + "," + N(AtToken(";aaa;;", ";", 2, k)) + "," + N(AtToken(";aaa;;", ";", 3, k)) + "," + N(AtToken(";aaa;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aa;aa" + "~" + N(k) + "~" + N(NumToken(";aa;aa", ";", k)) + "~" + Token(";aa;aa", ";", 1, k) + "|" + Token(";aa;aa", ";", 2, k) + "|" + Token(";aa;aa", ";", 3, k) + "|" + Token(";aa;aa", ";", 4, k) + "|" + Token(";aa;aa", ";", 0, k) + "~" + N(AtToken(";aa;aa", ";", 0, k)) + "," + N(AtToken(";aa;aa", ";", 1, k)) + "," + N(AtToken(";aa;aa", ";", 2, k)) + "," + N(AtToken(";aa;aa", ";", 3, k)) + "," + N(AtToken(";aa;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aa;a;" + "~" + N(k) + "~" + N(NumToken(";aa;a;", ";", k)) + "~" + Token(";aa;a;", ";", 1, k) + "|" + Token(";aa;a;", ";", 2, k) + "|" + Token(";aa;a;", ";", 3, k) + "|" + Token(";aa;a;", ";", 4, k) + "|" + Token(";aa;a;", ";", 0, k) + "~" + N(AtToken(";aa;a;", ";", 0, k)) + "," + N(AtToken(";aa;a;", ";", 1, k)) + "," + N(AtToken(";aa;a;", ";", 2, k)) + "," + N(AtToken(";aa;a;", ";", 3, k)) + "," + N(AtToken(";aa;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aa;;a" + "~" + N(k) + "~" + N(NumToken(";aa;;a", ";", k)) + "~" + Token(";aa;;a", ";", 1, k) + "|" + Token(";aa;;a", ";", 2, k) + "|" + Token(";aa;;a", ";", 3, k) + "|" + Token(";aa;;a", ";", 4, k) + "|" + Token(";aa;;a", ";", 0, k) + "~" + N(AtToken(";aa;;a", ";", 0, k)) + "," + N(AtToken(";aa;;a", ";", 1, k)) + "," + N(AtToken(";aa;;a", ";", 2, k)) + "," + N(AtToken(";aa;;a", ";", 3, k)) + "," + N(AtToken(";aa;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";aa;;;" + "~" + N(k) + "~" + N(NumToken(";aa;;;", ";", k)) + "~" + Token(";aa;;;", ";", 1, k) + "|" + Token(";aa;;;", ";", 2, k) + "|" + Token(";aa;;;", ";", 3, k) + "|" + Token(";aa;;;", ";", 4, k) + "|" + Token(";aa;;;", ";", 0, k) + "~" + N(AtToken(";aa;;;", ";", 0, k)) + "," + N(AtToken(";aa;;;", ";", 1, k)) + "," + N(AtToken(";aa;;;", ";", 2, k)) + "," + N(AtToken(";aa;;;", ";", 3, k)) + "," + N(AtToken(";aa;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;aaa" + "~" + N(k) + "~" + N(NumToken(";a;aaa", ";", k)) + "~" + Token(";a;aaa", ";", 1, k) + "|" + Token(";a;aaa", ";", 2, k) + "|" + Token(";a;aaa", ";", 3, k) + "|" + Token(";a;aaa", ";", 4, k) + "|" + Token(";a;aaa", ";", 0, k) + "~" + N(AtToken(";a;aaa", ";", 0, k)) + "," + N(AtToken(";a;aaa", ";", 1, k)) + "," + N(AtToken(";a;aaa", ";", 2, k)) + "," + N(AtToken(";a;aaa", ";", 3, k)) + "," + N(AtToken(";a;aaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;aa;" + "~" + N(k) + "~" + N(NumToken(";a;aa;", ";", k)) + "~" + Token(";a;aa;", ";", 1, k) + "|" + Token(";a;aa;", ";", 2, k) + "|" + Token(";a;aa;", ";", 3, k) + "|" + Token(";a;aa;", ";", 4, k) + "|" + Token(";a;aa;", ";", 0, k) + "~" + N(AtToken(";a;aa;", ";", 0, k)) + "," + N(AtToken(";a;aa;", ";", 1, k)) + "," + N(AtToken(";a;aa;", ";", 2, k)) + "," + N(AtToken(";a;aa;", ";", 3, k)) + "," + N(AtToken(";a;aa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;a;a" + "~" + N(k) + "~" + N(NumToken(";a;a;a", ";", k)) + "~" + Token(";a;a;a", ";", 1, k) + "|" + Token(";a;a;a", ";", 2, k) + "|" + Token(";a;a;a", ";", 3, k) + "|" + Token(";a;a;a", ";", 4, k) + "|" + Token(";a;a;a", ";", 0, k) + "~" + N(AtToken(";a;a;a", ";", 0, k)) + "," + N(AtToken(";a;a;a", ";", 1, k)) + "," + N(AtToken(";a;a;a", ";", 2, k)) + "," + N(AtToken(";a;a;a", ";", 3, k)) + "," + N(AtToken(";a;a;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;a;;" + "~" + N(k) + "~" + N(NumToken(";a;a;;", ";", k)) + "~" + Token(";a;a;;", ";", 1, k) + "|" + Token(";a;a;;", ";", 2, k) + "|" + Token(";a;a;;", ";", 3, k) + "|" + Token(";a;a;;", ";", 4, k) + "|" + Token(";a;a;;", ";", 0, k) + "~" + N(AtToken(";a;a;;", ";", 0, k)) + "," + N(AtToken(";a;a;;", ";", 1, k)) + "," + N(AtToken(";a;a;;", ";", 2, k)) + "," + N(AtToken(";a;a;;", ";", 3, k)) + "," + N(AtToken(";a;a;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;;aa" + "~" + N(k) + "~" + N(NumToken(";a;;aa", ";", k)) + "~" + Token(";a;;aa", ";", 1, k) + "|" + Token(";a;;aa", ";", 2, k) + "|" + Token(";a;;aa", ";", 3, k) + "|" + Token(";a;;aa", ";", 4, k) + "|" + Token(";a;;aa", ";", 0, k) + "~" + N(AtToken(";a;;aa", ";", 0, k)) + "," + N(AtToken(";a;;aa", ";", 1, k)) + "," + N(AtToken(";a;;aa", ";", 2, k)) + "," + N(AtToken(";a;;aa", ";", 3, k)) + "," + N(AtToken(";a;;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;;a;" + "~" + N(k) + "~" + N(NumToken(";a;;a;", ";", k)) + "~" + Token(";a;;a;", ";", 1, k) + "|" + Token(";a;;a;", ";", 2, k) + "|" + Token(";a;;a;", ";", 3, k) + "|" + Token(";a;;a;", ";", 4, k) + "|" + Token(";a;;a;", ";", 0, k) + "~" + N(AtToken(";a;;a;", ";", 0, k)) + "," + N(AtToken(";a;;a;", ";", 1, k)) + "," + N(AtToken(";a;;a;", ";", 2, k)) + "," + N(AtToken(";a;;a;", ";", 3, k)) + "," + N(AtToken(";a;;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;;;a" + "~" + N(k) + "~" + N(NumToken(";a;;;a", ";", k)) + "~" + Token(";a;;;a", ";", 1, k) + "|" + Token(";a;;;a", ";", 2, k) + "|" + Token(";a;;;a", ";", 3, k) + "|" + Token(";a;;;a", ";", 4, k) + "|" + Token(";a;;;a", ";", 0, k) + "~" + N(AtToken(";a;;;a", ";", 0, k)) + "," + N(AtToken(";a;;;a", ";", 1, k)) + "," + N(AtToken(";a;;;a", ";", 2, k)) + "," + N(AtToken(";a;;;a", ";", 3, k)) + "," + N(AtToken(";a;;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";a;;;;" + "~" + N(k) + "~" + N(NumToken(";a;;;;", ";", k)) + "~" + Token(";a;;;;", ";", 1, k) + "|" + Token(";a;;;;", ";", 2, k) + "|" + Token(";a;;;;", ";", 3, k) + "|" + Token(";a;;;;", ";", 4, k) + "|" + Token(";a;;;;", ";", 0, k) + "~" + N(AtToken(";a;;;;", ";", 0, k)) + "," + N(AtToken(";a;;;;", ";", 1, k)) + "," + N(AtToken(";a;;;;", ";", 2, k)) + "," + N(AtToken(";a;;;;", ";", 3, k)) + "," + N(AtToken(";a;;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;aaaa" + "~" + N(k) + "~" + N(NumToken(";;aaaa", ";", k)) + "~" + Token(";;aaaa", ";", 1, k) + "|" + Token(";;aaaa", ";", 2, k) + "|" + Token(";;aaaa", ";", 3, k) + "|" + Token(";;aaaa", ";", 4, k) + "|" + Token(";;aaaa", ";", 0, k) + "~" + N(AtToken(";;aaaa", ";", 0, k)) + "," + N(AtToken(";;aaaa", ";", 1, k)) + "," + N(AtToken(";;aaaa", ";", 2, k)) + "," + N(AtToken(";;aaaa", ";", 3, k)) + "," + N(AtToken(";;aaaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;aaa;" + "~" + N(k) + "~" + N(NumToken(";;aaa;", ";", k)) + "~" + Token(";;aaa;", ";", 1, k) + "|" + Token(";;aaa;", ";", 2, k) + "|" + Token(";;aaa;", ";", 3, k) + "|" + Token(";;aaa;", ";", 4, k) + "|" + Token(";;aaa;", ";", 0, k) + "~" + N(AtToken(";;aaa;", ";", 0, k)) + "," + N(AtToken(";;aaa;", ";", 1, k)) + "," + N(AtToken(";;aaa;", ";", 2, k)) + "," + N(AtToken(";;aaa;", ";", 3, k)) + "," + N(AtToken(";;aaa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;aa;a" + "~" + N(k) + "~" + N(NumToken(";;aa;a", ";", k)) + "~" + Token(";;aa;a", ";", 1, k) + "|" + Token(";;aa;a", ";", 2, k) + "|" + Token(";;aa;a", ";", 3, k) + "|" + Token(";;aa;a", ";", 4, k) + "|" + Token(";;aa;a", ";", 0, k) + "~" + N(AtToken(";;aa;a", ";", 0, k)) + "," + N(AtToken(";;aa;a", ";", 1, k)) + "," + N(AtToken(";;aa;a", ";", 2, k)) + "," + N(AtToken(";;aa;a", ";", 3, k)) + "," + N(AtToken(";;aa;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;aa;;" + "~" + N(k) + "~" + N(NumToken(";;aa;;", ";", k)) + "~" + Token(";;aa;;", ";", 1, k) + "|" + Token(";;aa;;", ";", 2, k) + "|" + Token(";;aa;;", ";", 3, k) + "|" + Token(";;aa;;", ";", 4, k) + "|" + Token(";;aa;;", ";", 0, k) + "~" + N(AtToken(";;aa;;", ";", 0, k)) + "," + N(AtToken(";;aa;;", ";", 1, k)) + "," + N(AtToken(";;aa;;", ";", 2, k)) + "," + N(AtToken(";;aa;;", ";", 3, k)) + "," + N(AtToken(";;aa;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;a;aa" + "~" + N(k) + "~" + N(NumToken(";;a;aa", ";", k)) + "~" + Token(";;a;aa", ";", 1, k) + "|" + Token(";;a;aa", ";", 2, k) + "|" + Token(";;a;aa", ";", 3, k) + "|" + Token(";;a;aa", ";", 4, k) + "|" + Token(";;a;aa", ";", 0, k) + "~" + N(AtToken(";;a;aa", ";", 0, k)) + "," + N(AtToken(";;a;aa", ";", 1, k)) + "," + N(AtToken(";;a;aa", ";", 2, k)) + "," + N(AtToken(";;a;aa", ";", 3, k)) + "," + N(AtToken(";;a;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;a;a;" + "~" + N(k) + "~" + N(NumToken(";;a;a;", ";", k)) + "~" + Token(";;a;a;", ";", 1, k) + "|" + Token(";;a;a;", ";", 2, k) + "|" + Token(";;a;a;", ";", 3, k) + "|" + Token(";;a;a;", ";", 4, k) + "|" + Token(";;a;a;", ";", 0, k) + "~" + N(AtToken(";;a;a;", ";", 0, k)) + "," + N(AtToken(";;a;a;", ";", 1, k)) + "," + N(AtToken(";;a;a;", ";", 2, k)) + "," + N(AtToken(";;a;a;", ";", 3, k)) + "," + N(AtToken(";;a;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;a;;a" + "~" + N(k) + "~" + N(NumToken(";;a;;a", ";", k)) + "~" + Token(";;a;;a", ";", 1, k) + "|" + Token(";;a;;a", ";", 2, k) + "|" + Token(";;a;;a", ";", 3, k) + "|" + Token(";;a;;a", ";", 4, k) + "|" + Token(";;a;;a", ";", 0, k) + "~" + N(AtToken(";;a;;a", ";", 0, k)) + "," + N(AtToken(";;a;;a", ";", 1, k)) + "," + N(AtToken(";;a;;a", ";", 2, k)) + "," + N(AtToken(";;a;;a", ";", 3, k)) + "," + N(AtToken(";;a;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;a;;;" + "~" + N(k) + "~" + N(NumToken(";;a;;;", ";", k)) + "~" + Token(";;a;;;", ";", 1, k) + "|" + Token(";;a;;;", ";", 2, k) + "|" + Token(";;a;;;", ";", 3, k) + "|" + Token(";;a;;;", ";", 4, k) + "|" + Token(";;a;;;", ";", 0, k) + "~" + N(AtToken(";;a;;;", ";", 0, k)) + "," + N(AtToken(";;a;;;", ";", 1, k)) + "," + N(AtToken(";;a;;;", ";", 2, k)) + "," + N(AtToken(";;a;;;", ";", 3, k)) + "," + N(AtToken(";;a;;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;aaa" + "~" + N(k) + "~" + N(NumToken(";;;aaa", ";", k)) + "~" + Token(";;;aaa", ";", 1, k) + "|" + Token(";;;aaa", ";", 2, k) + "|" + Token(";;;aaa", ";", 3, k) + "|" + Token(";;;aaa", ";", 4, k) + "|" + Token(";;;aaa", ";", 0, k) + "~" + N(AtToken(";;;aaa", ";", 0, k)) + "," + N(AtToken(";;;aaa", ";", 1, k)) + "," + N(AtToken(";;;aaa", ";", 2, k)) + "," + N(AtToken(";;;aaa", ";", 3, k)) + "," + N(AtToken(";;;aaa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;aa;" + "~" + N(k) + "~" + N(NumToken(";;;aa;", ";", k)) + "~" + Token(";;;aa;", ";", 1, k) + "|" + Token(";;;aa;", ";", 2, k) + "|" + Token(";;;aa;", ";", 3, k) + "|" + Token(";;;aa;", ";", 4, k) + "|" + Token(";;;aa;", ";", 0, k) + "~" + N(AtToken(";;;aa;", ";", 0, k)) + "," + N(AtToken(";;;aa;", ";", 1, k)) + "," + N(AtToken(";;;aa;", ";", 2, k)) + "," + N(AtToken(";;;aa;", ";", 3, k)) + "," + N(AtToken(";;;aa;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;a;a" + "~" + N(k) + "~" + N(NumToken(";;;a;a", ";", k)) + "~" + Token(";;;a;a", ";", 1, k) + "|" + Token(";;;a;a", ";", 2, k) + "|" + Token(";;;a;a", ";", 3, k) + "|" + Token(";;;a;a", ";", 4, k) + "|" + Token(";;;a;a", ";", 0, k) + "~" + N(AtToken(";;;a;a", ";", 0, k)) + "," + N(AtToken(";;;a;a", ";", 1, k)) + "," + N(AtToken(";;;a;a", ";", 2, k)) + "," + N(AtToken(";;;a;a", ";", 3, k)) + "," + N(AtToken(";;;a;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;a;;" + "~" + N(k) + "~" + N(NumToken(";;;a;;", ";", k)) + "~" + Token(";;;a;;", ";", 1, k) + "|" + Token(";;;a;;", ";", 2, k) + "|" + Token(";;;a;;", ";", 3, k) + "|" + Token(";;;a;;", ";", 4, k) + "|" + Token(";;;a;;", ";", 0, k) + "~" + N(AtToken(";;;a;;", ";", 0, k)) + "," + N(AtToken(";;;a;;", ";", 1, k)) + "," + N(AtToken(";;;a;;", ";", 2, k)) + "," + N(AtToken(";;;a;;", ";", 3, k)) + "," + N(AtToken(";;;a;;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;;aa" + "~" + N(k) + "~" + N(NumToken(";;;;aa", ";", k)) + "~" + Token(";;;;aa", ";", 1, k) + "|" + Token(";;;;aa", ";", 2, k) + "|" + Token(";;;;aa", ";", 3, k) + "|" + Token(";;;;aa", ";", 4, k) + "|" + Token(";;;;aa", ";", 0, k) + "~" + N(AtToken(";;;;aa", ";", 0, k)) + "," + N(AtToken(";;;;aa", ";", 1, k)) + "," + N(AtToken(";;;;aa", ";", 2, k)) + "," + N(AtToken(";;;;aa", ";", 3, k)) + "," + N(AtToken(";;;;aa", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;;a;" + "~" + N(k) + "~" + N(NumToken(";;;;a;", ";", k)) + "~" + Token(";;;;a;", ";", 1, k) + "|" + Token(";;;;a;", ";", 2, k) + "|" + Token(";;;;a;", ";", 3, k) + "|" + Token(";;;;a;", ";", 4, k) + "|" + Token(";;;;a;", ";", 0, k) + "~" + N(AtToken(";;;;a;", ";", 0, k)) + "," + N(AtToken(";;;;a;", ";", 1, k)) + "," + N(AtToken(";;;;a;", ";", 2, k)) + "," + N(AtToken(";;;;a;", ";", 3, k)) + "," + N(AtToken(";;;;a;", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;;;a" + "~" + N(k) + "~" + N(NumToken(";;;;;a", ";", k)) + "~" + Token(";;;;;a", ";", 1, k) + "|" + Token(";;;;;a", ";", 2, k) + "|" + Token(";;;;;a", ";", 3, k) + "|" + Token(";;;;;a", ";", 4, k) + "|" + Token(";;;;;a", ";", 0, k) + "~" + N(AtToken(";;;;;a", ";", 0, k)) + "," + N(AtToken(";;;;;a", ";", 1, k)) + "," + N(AtToken(";;;;;a", ";", 2, k)) + "," + N(AtToken(";;;;;a", ";", 3, k)) + "," + N(AtToken(";;;;;a", ";", 4, k))
NEXT
FOR k := 0 TO 4
  ? ";;;;;;" + "~" + N(k) + "~" + N(NumToken(";;;;;;", ";", k)) + "~" + Token(";;;;;;", ";", 1, k) + "|" + Token(";;;;;;", ";", 2, k) + "|" + Token(";;;;;;", ";", 3, k) + "|" + Token(";;;;;;", ";", 4, k) + "|" + Token(";;;;;;", ";", 0, k) + "~" + N(AtToken(";;;;;;", ";", 0, k)) + "," + N(AtToken(";;;;;;", ";", 1, k)) + "," + N(AtToken(";;;;;;", ";", 2, k)) + "," + N(AtToken(";;;;;;", ";", 3, k)) + "," + N(AtToken(";;;;;;", ";", 4, k))
NEXT
RETURN
FUNCTION N(x)
RETURN LTrim(Str(x))
