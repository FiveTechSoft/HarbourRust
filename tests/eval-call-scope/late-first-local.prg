PROCEDURE Main() // The first LOCAL occurs after executable output.
   OutStd("header:")
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   Eval(writer, "a", "b")
   writer := {| left, right | OutStd("later:" + left + right) }
   Eval(writer, "c", "d")
   RETURN
