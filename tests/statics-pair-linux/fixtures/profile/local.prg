STATIC first, second
PROCEDURE Main() // Scoped persistence regression
   LOCAL copied
   first := "alpha"
   copied := first
   second := copied
   first := "beta"
   ? second, first
   RETURN
