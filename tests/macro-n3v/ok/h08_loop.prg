PROCEDURE Main()
LOCAL i := 0
LOCAL n := 0
PRIVATE c := "'ab'+'cd'"
FOR i := 1 TO 2000000
IF ValType(&c) == "C"
n++
ENDIF
NEXT
? n
RETURN
