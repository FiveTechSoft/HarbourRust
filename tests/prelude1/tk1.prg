PROCEDURE Main()
LOCAL s := "  Hello, World;;foo bar  ", k
? "num:", NumToken(s), NumToken(s, " "), NumToken(s, ","), NumToken(s, ",", 1), NumToken(s, ",", 2), NumToken(s,";"), NumToken(s,";",2), NumToken("",","), NumToken("abc",""), NumToken("a,b",",",0)
FOR k := 0 TO 7
  ? "tok", k, "[" + Token(s, NIL, k) + "]", "[" + Token(s, " ", k) + "]", "[" + Token(s, ",;", k) + "]", "[" + Token(s, ";", k, 2) + "]", "[" + Token(s, ";", k, 1) + "]", "[" + Token(s, ";", k, 0) + "]"
NEXT
? "tok-neg", "[" + Token(s, ",", -1) + "]", "[" + Token("", ",", 1) + "]", "[" + Token("abc", "", 1) + "]", "[" + Token("abc", "", 2) + "]"
FOR k := 0 TO 6
  ? "att", k, AtToken(s, NIL, k), AtToken(s, " ", k), AtToken(s, ",;", k), AtToken(s, ";", k, 2), AtToken(s, ";", k, 1)
NEXT
FOR k := 0 TO 4
  ? "low", k, "[" + TokenLower("ABC DEF Ghi", " ", k) + "]", "[" + TokenUpper("abc def ghi", NIL, k) + "]", "[" + TokenUpper("abc,def;ghi", ",", k, 1) + "]"
NEXT
? "sep", "[" + TokenSep() + "]", "[" + TokenSep(.T.) + "]"
? Token("a,b;c", ",;", 2), "[" + TokenSep() + "]", "[" + TokenSep(.T.) + "]"
? Token("a,b;c", ",;", 3), "[" + TokenSep() + "]", "[" + TokenSep(.T.) + "]"
? Token("a,b;c", ",;", 1), "[" + TokenSep() + "]", "[" + TokenSep(.T.) + "]"
RETURN
