STATIC first, second
PROCEDURE Main() // Scoped persistence regression

   first := "alpha"
   second := first
   first := "beta"
   ? second, first
   RETURN
