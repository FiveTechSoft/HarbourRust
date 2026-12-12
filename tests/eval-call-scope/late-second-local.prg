PROCEDURE Main() // A valid earlier LOCAL does not admit the later one.
   LOCAL title := "header:"
   OutStd(title)
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   Eval(writer, "a", "b")
   writer := {| left, right | OutStd("later:" + left + right) }
   Eval(writer, "c", "d")
   RETURN
