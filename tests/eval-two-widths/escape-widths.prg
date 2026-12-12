PROCEDURE Main() // The final block leaves the declaring activation.
   LOCAL exported := ExportOutputBlock()
   Eval(exported, 6, 7)
   RETURN

STATIC FUNCTION ExportOutputBlock()
   LOCAL fnOut := {| item | OutStd(item + 1) }
   Eval(fnOut, 4)
   fnOut := {| left, right | OutStd(left + right) }
   Eval(fnOut, 11, 12)
   RETURN fnOut
