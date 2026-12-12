STATIC first
PROCEDURE Main() // Scoped persistence regression
   STATIC arr
   first := "alpha"
   arr := { CopySource(), 13 }
   first := "beta"
   ? arr[1], arr[2], first
   RETURN
FUNCTION CopySource()
   RETURN first
