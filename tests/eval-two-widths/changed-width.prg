PROCEDURE Main() // Same local holds two output blocks with different widths.
   LOCAL show := {| a | OutStd("first:" + a) }
   Eval(show, "a")
   show := {| a, b | OutStd("later:" + a + b) }
   Eval(show, "b", "c")
   RETURN
