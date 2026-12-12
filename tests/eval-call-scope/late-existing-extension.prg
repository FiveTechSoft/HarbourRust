PROCEDURE Main() // Preserve an already supported late scalar declaration.
   OutStd("before:")
   LOCAL lateScalar := 42
   OutStd(lateScalar)
   RETURN
