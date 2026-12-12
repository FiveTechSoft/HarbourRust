PROCEDURE Main() // More than one possible width reaches Eval after a branch.
   LOCAL fnOut := {| item | OutStd(item + 1) }
   Eval(fnOut, 4)
   IF Len("flag") == 4
      fnOut := {| left, right | OutStd(left + right) }
   ENDIF
   Eval(fnOut, 6, 7)
   RETURN
