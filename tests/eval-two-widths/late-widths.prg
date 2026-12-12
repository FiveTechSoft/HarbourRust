PROCEDURE Main() // Do not admit a late declaration by rewriting it.
   OutStd("before:")
   LOCAL fnOut := {| item | OutStd(item + 1) }
   Eval(fnOut, 4)
   fnOut := {| left, right | OutStd(left + right) }
   Eval(fnOut, 6, 7)
   RETURN
