PROCEDURE Main() // An alias observes the first identity after replacement.
   LOCAL fnOut := {| item | OutStd(item + 1) }
   LOCAL firstIdentity := fnOut
   Eval(fnOut, 4)
   fnOut := {| left, right | OutStd(left + right) }
   Eval(fnOut, 6, 7)
   Eval(firstIdentity, 20)
   RETURN
