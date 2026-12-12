STATIC first
PROCEDURE Main() // Scoped persistence regression
   LOCAL copied
   STATIC second
   first := "alpha"
   copied := first
   second := copied
   first := "beta"
   ? second, first
   RETURN
FUNCTION CopySource()
   RETURN first
