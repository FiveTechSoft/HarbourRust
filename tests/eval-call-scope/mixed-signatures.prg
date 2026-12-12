PROCEDURE Main() // Reaching local Eval checks start here.
   LOCAL action := {| left, right | OutStd("first:" + left + right) }
   Eval(action, "a", "b")
   action := {| left, right | OutStd(left * right) }
   Eval(action, 5, 6)
   RETURN
