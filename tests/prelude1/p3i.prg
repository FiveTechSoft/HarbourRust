PROCEDURE Main()
LOCAL c, s, i
c := AddAscii("AB" + Chr(10), 300, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB" + Chr(10), -300, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("AB" + Chr(10), -300, NIL, .F.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("ABC", 70000, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("ABC", 513, 2, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("ABC", -513, 2, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("ABC", 513, 1, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("ABC", 1, 5, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("", 5, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
c := AddAscii("A", 513, NIL, .T.)
s := ""
FOR i := 1 TO Len(c)
s += Str(Asc(SubStr(c, i, 1)), 4)
NEXT
? "[" + s + " ]"
? Len(AddAscii("ABC", 3))
RETURN
