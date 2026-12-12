PROCEDURE Main() // Initial declarations include their own initializers.
   LOCAL title := MakeHeading()
   LOCAL writer := {| left, right | OutStd("first:" + left + right) }
   OutStd(title)
   Eval(writer, "a", "b")
   writer := {| left, right | OutStd("later:" + left + right) }
   Eval(writer, "c", "d")
   RETURN

STATIC FUNCTION MakeHeading()
   RETURN "header:"
