STATIC first, second
PROCEDURE Main() // Scoped persistence regression

   first := 27
   second := first
   first := 42
   ? second, first
   RETURN
