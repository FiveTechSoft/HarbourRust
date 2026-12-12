PROCEDURE Main() // Local Eval result probes start here.
   LOCAL writer := {| a, b | OutStd("called:"), "[" + a + b + "]" }
   LOCAL result := Eval(writer, "one", "two")
   OutStd(result, "|", ValType(result))
   RETURN
