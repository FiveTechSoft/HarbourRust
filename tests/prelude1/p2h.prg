PROCEDURE Main()
LOCAL c, s, i
c := AddAscii("A" + Chr(255), 1, 2, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii(Chr(255) + Chr(255), 1, 2, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii(Chr(255) + Chr(255), 1, 2, .F.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii(Chr(255) + Chr(255), 1, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii(Chr(254) + Chr(255), 2, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii(Chr(1) + Chr(0), -1, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii(Chr(1) + Chr(0), -1, NIL, .F.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", 1.9)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", -1.9)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", 1, 1.9)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", 300)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", -300)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", 1, -1)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", NIL)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", 1, "x")
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", 1, 2, "x")
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB", 1, 2, 1)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii(Chr(255) + Chr(255) + Chr(255), 257, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
RETURN
