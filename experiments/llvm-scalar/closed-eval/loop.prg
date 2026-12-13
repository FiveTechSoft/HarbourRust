PROCEDURE Main()
 LOCAL i := 0
 LOCAL effect := {|| OutStd("b") }
 FOR i := 1 TO 4
  IF i == 3
   EXIT
  ENDIF
  Eval(effect)
 NEXT
 RETURN
