PROCEDURE Main()
 LOCAL effect := {|| OutStd("x"), OutErr("y") }
 LOCAL i := 0
 IF i == 1
  Eval(effect)
 ELSE
  OutStd("A")
  Eval(effect)
 ENDIF
 Eval(effect)
 RETURN
