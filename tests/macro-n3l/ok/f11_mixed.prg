PROCEDURE Main()
LOCAL i := 1
MEMVAR a1
PRIVATE a1 := 0
PRIVATE s := "a"
IF .T.
&(s+"1") := i + 2
ENDIF
? a1
&("a1") := Len("abc") * 2
? a1
&("a1") := 2.5
? a1
&("a1") := .T.
? a1
RETURN
