STATIC first, second
PROCEDURE Main() // Scoped persistence regression

   first := "alpha"
   second := GetFirst()
   first := "beta"
   ? second, first
   RETURN
FUNCTION GetFirst()
   RETURN first
