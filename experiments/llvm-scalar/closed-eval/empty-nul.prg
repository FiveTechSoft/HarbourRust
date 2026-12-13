PROCEDURE Main()
 LOCAL action := {|| OutStd(e"a\000b", ""), OutErr(NIL), QQOut("q") }
 Eval(action)
 RETURN
